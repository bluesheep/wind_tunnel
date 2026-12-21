# JD9853 172x320 SPI LCD driver for MicroPython (ESP32-C6).
#
# This is the panel on the Waveshare ESP32-C6-Touch-LCD-1.47. Note that the
# NON-touch ESP32-C6-LCD-1.47 uses an ST7789 instead - the drivers are not
# interchangeable (different init sequence, different column offset).
#
# The 172-pixel-wide panel sits at columns 34..205 of the controller's
# 240-wide frame memory, hence _COLSTART = 34. Getting this wrong shifts
# everything sideways and wraps.
#
# No framebuffer: 172x320 at 16bpp would be 110 kB, most of the C6's usable
# heap. Everything is drawn straight to the panel as filled rectangles and
# small blitted text bitmaps, which is plenty for a numeric instrument.

import framebuf
import time
from machine import Pin, PWM

# The 172-wide panel is centred in the controller's 240-wide frame memory:
# (240 - 172) / 2 = 34. Being centred means the offset is the same whichever
# way the axes are mirrored, so every rotation uses the same 34.
_PANEL_OFFSET = 34

# rotation -> (MADCTL, width, height, x offset, y offset)
# MV (0x20) exchanges rows and columns, which is what makes landscape work;
# MX (0x40) and MY (0x80) mirror each axis.
_ROTATIONS = {
    0:   (0x00, 172, 320, _PANEL_OFFSET, 0),
    90:  (0x60, 320, 172, 0, _PANEL_OFFSET),
    180: (0xC0, 172, 320, _PANEL_OFFSET, 0),
    270: (0xA0, 320, 172, 0, _PANEL_OFFSET),
}

# Pixels per SPI burst when filling. 256 px = 512 byte writes.
_CHUNK = 256

# This panel needs display inversion - verified on the board, where black
# renders as white without it. It is a property of the glass rather than of
# any layout, so it is the driver default.
INVERT_DEFAULT = True

# Bit 3 of MADCTL selects BGR instead of RGB. If red and blue come out
# swapped on your panel, change this to 0x08. It is OR'd into the rotation.
_BGR = 0x00

# (command, data or None, delay_ms) - converted from the Waveshare Arduino
# example for this panel via the CircuitPython board port.
_INIT = (
    (0x11, None, 120),
    (0xDF, b'\x98\x53', 0),
    (0xB2, b'\x23', 0),
    (0xB7, b'\x00\x47\x00\x6F', 0),
    (0xBB, b'\x1C\x1A\x55\x73\x63\xF0', 0),
    (0xC0, b'\x44\xA4', 0),
    (0xC1, b'\x16', 0),
    (0xC3, b'\x7D\x07\x14\x06\xCF\x71\x72\x77', 0),
    (0xC4, b'\x00\x00\xA0\x79\x0B\x0A\x16\x79\x0B\x0A\x16\x82', 0),
    (0xC8, b'\x3F\x32\x29\x29\x27\x2B\x27\x28\x28\x26\x25\x17\x12\x0D\x04\x00'
           b'\x3F\x32\x29\x29\x27\x2B\x27\x28\x28\x26\x25\x17\x12\x0D\x04\x00', 0),
    (0xD0, b'\x04\x06\x6B\x0F\x00', 0),
    (0xD7, b'\x00\x30', 0),
    (0xE6, b'\x14', 0),
    (0xDE, b'\x01', 0),
    (0xB7, b'\x03\x13\xEF\x35\x35', 0),
    (0xC1, b'\x14\x15\xC0', 0),
    (0xC2, b'\x06\x3A', 0),
    (0xC4, b'\x72\x12', 0),
    (0xBE, b'\x00', 0),
    (0xDE, b'\x02', 0),
    (0xE5, b'\x00\x02\x00', 0),
    (0xE5, b'\x01\x02\x00', 0),
    (0xDE, b'\x00', 0),
    (0x35, b'\x00', 0),          # TEON
    (0x3A, b'\x05', 0),          # COLMOD: 16 bit/px RGB565
    (0x2A, b'\x00\x22\x00\xCD', 0),
    (0x2B, b'\x00\x00\x01\x3F', 0),
    (0xDE, b'\x02', 0),
    (0xE5, b'\x00\x02\x00', 0),
    (0xDE, b'\x00', 0),
    (0x29, None, 20),            # DISPON
)


def make_spi(sck=1, mosi=2, miso=3, baudrate=40_000_000):
    """SPI bus for the panel.

    The C6 exposes one general-purpose SPI host, which MicroPython numbers 1;
    try 2 as well so a differently-configured build still comes up.
    """
    from machine import SPI
    last = None
    for bus_id in (1, 2):
        try:
            return SPI(bus_id, baudrate=baudrate, polarity=0, phase=0,
                       sck=Pin(sck), mosi=Pin(mosi), miso=Pin(miso))
        except (ValueError, OSError) as e:
            last = e
    raise OSError("no usable SPI host: %s" % last)


def rgb(r, g, b):
    """8-bit RGB to RGB565."""
    return ((r & 0xF8) << 8) | ((g & 0xFC) << 3) | (b >> 3)


class JD9853:
    def __init__(self, spi, cs, dc, rst, bl=None, brightness=100, rotation=0,
                 invert=INVERT_DEFAULT):
        if rotation not in _ROTATIONS:
            raise ValueError("rotation must be 0, 90, 180 or 270")
        madctl, self.width, self.height, self._xoff, self._yoff = \
            _ROTATIONS[rotation]
        self.rotation = rotation
        self._spi = spi
        self._cs = Pin(cs, Pin.OUT, value=1)
        self._dc = Pin(dc, Pin.OUT, value=0)
        self._rst = Pin(rst, Pin.OUT, value=1)
        self._win = bytearray(4)
        self._cb = bytearray(1)
        self._buf = bytearray(_CHUNK * 2)
        self._buf_colour = None
        self._luts = {}
        self._bl = None

        self._reset()
        for cmd, data, delay in _INIT:
            self._write_cmd(cmd, data)
            if delay:
                time.sleep_ms(delay)
        self._write_cmd(0x36, bytes((madctl | _BGR,)))    # MADCTL
        self.invert(invert)

        if bl is not None:
            self._bl = PWM(Pin(bl), freq=2000)
            self.brightness(brightness)

    # ── low level ────────────────────────────────────────────────────────────
    def _reset(self):
        self._rst(1)
        time.sleep_ms(10)
        self._rst(0)
        time.sleep_ms(20)
        self._rst(1)
        time.sleep_ms(120)

    def _write_cmd(self, cmd, data=None):
        self._cb[0] = cmd
        self._dc(0)
        self._cs(0)
        self._spi.write(self._cb)
        if data:
            self._dc(1)
            self._spi.write(data)
        self._cs(1)

    def _window(self, x, y, w, h):
        """Set the drawing window and leave the bus ready for pixel data."""
        win = self._win
        x0 = x + self._xoff
        x1 = x0 + w - 1
        win[0] = x0 >> 8
        win[1] = x0 & 0xFF
        win[2] = x1 >> 8
        win[3] = x1 & 0xFF
        self._write_cmd(0x2A, win)
        y0 = y + self._yoff
        y1 = y0 + h - 1
        win[0] = y0 >> 8
        win[1] = y0 & 0xFF
        win[2] = y1 >> 8
        win[3] = y1 & 0xFF
        self._write_cmd(0x2B, win)
        self._dc(0)
        self._cs(0)
        self._spi.write(b'\x2c')          # RAMWR
        self._dc(1)                       # caller writes pixels, then _end()

    def _end(self):
        self._cs(1)

    # ── drawing ──────────────────────────────────────────────────────────────
    def invert(self, on):
        """Display inversion (0x21 INVON / 0x20 INVOFF).

        Whether a panel needs this is a property of the glass, not the
        controller. The JD9853 init sequence this driver came from left it
        off, but this panel needs it on - see INVERT_DEFAULT above. Run
        invert_test.py if black ever renders as white.
        """
        self._write_cmd(0x21 if on else 0x20)

    def brightness(self, percent):
        if self._bl is not None:
            self._bl.duty_u16(int(65535 * max(0, min(100, percent)) / 100))

    def fill_rect(self, x, y, w, h, colour):
        if w <= 0 or h <= 0:
            return
        # Clip - callers occasionally run a field off the right edge.
        if x < 0:
            w += x
            x = 0
        if y < 0:
            h += y
            y = 0
        if x + w > self.width:
            w = self.width - x
        if y + h > self.height:
            h = self.height - y
        if w <= 0 or h <= 0:
            return

        n = w * h
        chunk = _CHUNK if n > _CHUNK else n
        buf = self._buf
        if self._buf_colour != colour:
            hi = (colour >> 8) & 0xFF
            lo = colour & 0xFF
            for i in range(_CHUNK):
                buf[2 * i] = hi
                buf[2 * i + 1] = lo
            self._buf_colour = colour
        mv = memoryview(buf)[:chunk * 2]

        self._window(x, y, w, h)
        while n > 0:
            if n >= chunk:
                self._spi.write(mv)
                n -= chunk
            else:
                self._spi.write(mv[:n * 2])
                n = 0
        self._end()

    def fill(self, colour):
        self.fill_rect(0, 0, self.width, self.height, colour)

    def _text_lut(self, fg, bg, scale):
        """Byte -> 8 expanded pixels, so text() loops once per byte not per pixel.

        Rendering a 36-character line pixel by pixel in Python cost ~52 ms;
        this drops it to a slice-copy per source byte, taking it to ~11 ms.

        Cached per (fg, bg, scale). Measured on device a table costs 13 kB at
        scale 1 and 17 kB at scale 2 - the 256 small bytes objects carry more
        overhead than their contents - and takes ~28 ms to build. The cap is
        set above the number of colour/scale combinations either layout uses,
        so the steady state never rebuilds; exceeding it is correct but shows
        up as an occasional hitch.
        """
        key = (fg, bg, scale)
        lut = self._luts.get(key)
        if lut is not None:
            return lut
        if len(self._luts) >= 8:
            self._luts.clear()
        fpx = bytes(((fg >> 8) & 0xFF, fg & 0xFF)) * scale
        bpx = bytes(((bg >> 8) & 0xFF, bg & 0xFF)) * scale
        lut = []
        for b in range(256):
            row = b''
            for bit in range(7, -1, -1):
                row += fpx if (b >> bit) & 1 else bpx
            lut.append(row)
        self._luts[key] = lut
        return lut

    def text(self, s, x, y, fg, bg, scale=1):
        """8x8 built-in font, integer-scaled. Returns the width drawn."""
        n = len(s)
        if n == 0:
            return 0
        cw = 8 * n
        mono = bytearray(n * 8)                       # MONO_HLSB, stride = n bytes
        fb = framebuf.FrameBuffer(mono, cw, 8, framebuf.MONO_HLSB)
        fb.text(s, 0, 0, 1)

        lut = self._text_lut(fg, bg, scale)
        step = 16 * scale
        ow = cw * scale
        row = bytearray(ow * 2)

        self._window(x, y, ow, 8 * scale)
        for sy in range(8):
            base = sy * n
            o = 0
            for i in range(n):
                row[o:o + step] = lut[mono[base + i]]
                o += step
            for _ in range(scale):
                self._spi.write(row)
        self._end()
        return ow
