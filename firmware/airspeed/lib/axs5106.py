# AXS5106L capacitive touch controller (Waveshare ESP32-C6-Touch-LCD-1.47).
#
# Register map is trivial: write the register address, then read. Touch data
# lives at 0x01 as a 14-byte block:
#   [0] gesture, [1] number of points, then 6 bytes per point:
#   [status/x_hi, x_lo, y_hi, y_lo, pressure, area]
# X and Y are 12-bit, with the high nibble in the top byte.
#
# Waveshare's wiki says the address is 0x51; the chip datasheet and third
# party drivers say 0x63. Boards in the wild have shipped as both, so this
# probes for either - run i2c_scan.py to see which one you have.
#
# INT (GPIO21) is left unused: polling a 2-point controller over I2C is
# cheap and avoids an ISR fighting the display SPI for time.

import time
from machine import Pin

_ADDRS = (0x63, 0x51)
_REG_ID = 0x08
_REG_TOUCH = 0x01

# Set these if the axes come out mirrored - touch_test.py will tell you.
FLIP_X = True
FLIP_Y = False


class AXS5106:
    def __init__(self, i2c, rst=20, rotation=0):
        if rotation not in (0, 90, 180, 270):
            raise ValueError("rotation must be 0, 90, 180 or 270")
        self.i2c = i2c
        self.rotation = rotation
        # Display size after rotation; the panel itself is always 172x320.
        self.width = 320 if rotation in (90, 270) else 172
        self.height = 172 if rotation in (90, 270) else 320
        self._buf = bytearray(14)

        self._rst = Pin(rst, Pin.OUT, value=1)
        self._rst(0)
        time.sleep_ms(20)
        self._rst(1)
        time.sleep_ms(200)

        self.addr = None
        found = self.i2c.scan()
        for a in _ADDRS:
            if a in found:
                self.addr = a
                break
        if self.addr is None:
            raise OSError("AXS5106L not found (looked for 0x63 / 0x51)")

        # Any non-zero ID byte means the controller is awake and answering.
        ident = self._read(_REG_ID, 3)
        if not ident[0]:
            raise OSError("AXS5106L did not report an ID")

    def _read(self, reg, n):
        self.i2c.writeto(self.addr, bytes((reg,)))
        return self.i2c.readfrom(self.addr, n)

    def raw(self):
        """Return (x, y) of the first touch point in panel coords, or None."""
        try:
            self.i2c.writeto(self.addr, bytes((_REG_TOUCH,)))
            self.i2c.readfrom_into(self.addr, self._buf)
        except OSError:
            return None
        d = self._buf
        if d[1] == 0 or d[1] > 2:
            return None
        x = ((d[2] & 0x0F) << 8) | d[3]
        y = ((d[4] & 0x0F) << 8) | d[5]
        return x, y

    def point(self):
        """Touch point mapped to display coordinates, or None.

        The controller always reports in the panel's native portrait frame
        (0..171, 0..319), so correct that first, then apply the same rotation
        the display is using. Because both come from one rotation value, the
        touch follows the screen automatically.
        """
        p = self.raw()
        if p is None:
            return None
        px, py = p
        if FLIP_X:
            px = 171 - px
        if FLIP_Y:
            py = 319 - py

        r = self.rotation
        if r == 90:
            x, y = 319 - py, px
        elif r == 180:
            x, y = 171 - px, 319 - py
        elif r == 270:
            x, y = py, 171 - px
        else:
            x, y = px, py

        if 0 <= x < self.width and 0 <= y < self.height:
            return x, y
        return None
