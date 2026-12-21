# Sensirion SDP810-500Pa differential pressure sensor driver
# for MicroPython. Fixed I2C address 0x25.
#
# IMPORTANT: 3.3V device. On the ESP32-C6-Touch-LCD-1.47 the header 3V3 pin
# is a regulated 3.3V rail, so the sensor connects directly - no 1117 needed
# (unlike the Core2 rig, whose Grove port only offers 5V).
#
# The sensor uses I2C clock stretching, which the ESP32 hardware I2C
# handles poorly. Two mitigations used here:
#   1. Drive it from machine.SoftI2C, which bit-bangs and waits for SCL
#      release properly. (The Core2 build used hardware I2C at 50kHz as a
#      workaround instead - both approaches are in the tree.)
#   2. Use *continuous* measurement mode with "average until read" -
#      after start-up a result is always ready, so the sensor never
#      needs to stretch the clock during a read.
#
# Data format (9-byte read): dp_msb, dp_lsb, crc, t_msb, t_lsb, crc,
# scale_msb, scale_lsb, crc. All words CRC-8 (poly 0x31, init 0xFF).
#   dp [Pa]   = raw_dp / scale   (scale = 60 counts/Pa for the 500Pa part)
#   temp [C]  = raw_t / 200

import time

_CMD_START_DP_AVG = b'\x36\x15'   # continuous, diff pressure, avg till read
_CMD_STOP         = b'\x3F\xF9'


def _crc8(buf):
    crc = 0xFF
    for b in buf:
        crc ^= b
        for _ in range(8):
            if crc & 0x80:
                crc = ((crc << 1) ^ 0x31) & 0xFF
            else:
                crc = (crc << 1) & 0xFF
    return crc


def _s16(msb, lsb):
    v = (msb << 8) | lsb
    return v - 0x10000 if v >= 0x8000 else v


class SDP810:
    def __init__(self, i2c, addr=0x25):
        self.i2c = i2c
        self.addr = addr
        self._offset = 0.0        # tare offset in Pa
        self._scale = 60.0        # counts per Pa, updated from the sensor
        # If the sensor was left in continuous mode (e.g. the app was
        # restarted), it NACKs every command except stop - so stop first.
        # NOTE: no general-call reset here. The ESP32 i2c.master driver
        # (MicroPython 1.27+) rejects writes to address 0x00 and leaves
        # the port in an invalid state (OSError 259 on the next write).
        try:
            self.stop()
        except OSError:
            pass
        time.sleep_ms(3)
        try:
            self.start()
        except OSError:
            time.sleep_ms(20)     # one retry: stop again, then start
            try:
                self.stop()
            except OSError:
                pass
            time.sleep_ms(3)
            self.start()

    def start(self):
        """Start continuous differential-pressure measurement."""
        self.i2c.writeto(self.addr, _CMD_START_DP_AVG)
        time.sleep_ms(20)         # first result ready after ~8 ms

    def stop(self):
        self.i2c.writeto(self.addr, _CMD_STOP)
        time.sleep_ms(1)

    def read(self):
        """Return (dp_pa, temp_c). Raises OSError on bad CRC or bus error.

        dp_pa is raw (no tare applied) - use dp() for the tared value.
        """
        buf = self.i2c.readfrom(self.addr, 9)
        for i in (0, 3, 6):
            if _crc8(buf[i:i + 2]) != buf[i + 2]:
                raise OSError("SDP810 CRC error")
        scale = _s16(buf[6], buf[7])
        if scale:
            self._scale = float(scale)
        dp = _s16(buf[0], buf[1]) / self._scale
        temp = _s16(buf[3], buf[4]) / 200.0
        return dp, temp

    def dp(self):
        """Tared differential pressure in Pa."""
        p, _ = self.read()
        return p - self._offset

    def tare(self, n=50):
        """Average n readings (flow OFF) and store as the zero offset."""
        acc = 0.0
        for _ in range(n):
            p, _ = self.read()
            acc += p
            time.sleep_ms(5)
        self._offset = acc / n
        return self._offset
