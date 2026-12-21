# Seven-segment digit renderer.
#
# Drawn as filled rectangles straight to the panel - no font data, no
# framebuffer, and it scales to any size. Each cell remembers the segments
# currently lit and only repaints the ones that change, so the big number
# updates without flicker or a visible wipe.
#
#      aaaa
#     f    b
#     f    b
#      gggg
#     e    c
#     e    c
#      dddd

_SEGS = {
    '0': 0x3F, '1': 0x06, '2': 0x5B, '3': 0x4F, '4': 0x66,
    '5': 0x6D, '6': 0x7D, '7': 0x07, '8': 0x7F, '9': 0x6F,
    '-': 0x40, ' ': 0x00,
}


class Digit:
    """One seven-segment cell at a fixed position."""

    def __init__(self, lcd, x, y, w, h, t):
        self.lcd = lcd
        self.mask = None                      # None = nothing drawn yet
        half = (h - t) // 2
        vh = half - t                         # height of each vertical segment
        # (x, y, w, h) for segments a b c d e f g
        self.rects = (
            (x + t,     y,            w - 2 * t, t),   # a  top
            (x + w - t, y + t,        t,         vh),  # b  top right
            (x + w - t, y + half + t, t,         vh),  # c  bottom right
            (x + t,     y + h - t,    w - 2 * t, t),   # d  bottom
            (x,         y + half + t, t,         vh),  # e  bottom left
            (x,         y + t,        t,         vh),  # f  top left
            (x + t,     y + half,     w - 2 * t, t),   # g  middle
        )

    def draw(self, ch, fg, bg):
        want = _SEGS.get(ch, 0x00)
        have = self.mask
        if have == want:
            return
        changed = 0x7F if have is None else (have ^ want)
        for i in range(7):
            bit = 1 << i
            if changed & bit:
                r = self.rects[i]
                self.lcd.fill_rect(r[0], r[1], r[2], r[3],
                                   fg if (want & bit) else bg)
        self.mask = want

    def clear(self):
        """Forget state so the next draw() repaints unconditionally."""
        self.mask = None


class Number:
    """Fixed-layout NNN.N readout that auto-fits a given width.

    Give it the total width available and how many digits either side of the
    point; it works out cell width, gap, stroke and point size to fill it.
    More decimals means narrower digits in the same space.
    """

    def __init__(self, lcd, x, y, w, h, intdigits=3, decimals=1,
                 gap=None, dot=None, t=None):
        n = intdigits + decimals
        if gap is None:
            gap = max(3, h // 18)
        if dot is None:
            dot = max(6, h // 8)
        if t is None:
            t = max(3, h // 9)
        cell = (w - (n - 1) * gap - dot) // n
        if cell < 3 * t:
            raise ValueError("not enough width for %d digits" % n)

        self.lcd = lcd
        self.intdigits = intdigits
        self.decimals = decimals
        self.cell = cell
        self._fmt = '%.' + str(decimals) + 'f'   # MicroPython has no %.*f
        self._max = float(10 ** intdigits - 1)
        self._min = -float(10 ** (intdigits - 1) - 1)

        self.digits = []
        cx = x
        for i in range(intdigits):
            self.digits.append(Digit(lcd, cx, y, cell, h, t))
            cx += cell + gap
        cx -= gap                                # the point replaces one gap
        self.dot = (cx + (dot - t) // 2, y + h - t, t, t)
        cx += dot
        for i in range(decimals):
            self.digits.append(Digit(lcd, cx, y, cell, h, t))
            cx += cell + gap
        self.right = cx - gap
        self._dot_drawn = False

    def show(self, value, fg, bg):
        """Render the value, blanking leading zeros."""
        if value > self._max:
            value = self._max
        elif value < self._min:
            value = self._min
        s = self._fmt % value
        whole, frac = s.split('.')
        # MicroPython's str has no rjust/ljust/center - pad by hand.
        n = self.intdigits
        if len(whole) < n:
            whole = ' ' * (n - len(whole)) + whole
        else:
            whole = whole[-n:]
        for i in range(n):
            self.digits[i].draw(whole[i], fg, bg)
        for i in range(self.decimals):
            self.digits[n + i].draw(frac[i], fg, bg)
        if not self._dot_drawn:
            d = self.dot
            self.lcd.fill_rect(d[0], d[1], d[2], d[3], fg)
            self._dot_drawn = True

    def recolour(self, value, fg, bg):
        """Repaint everything - use after changing fg (e.g. warning colour)."""
        for d in self.digits:
            d.clear()
        self._dot_drawn = False
        self.show(value, fg, bg)
