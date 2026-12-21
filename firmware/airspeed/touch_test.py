# Touch bring-up / orientation check.
#
#   mpremote connect <port> run touch_test.py
#
# Touch each corner in turn and watch the printed coordinates.
# The mapped values should read:
#     top-left  ~ (0, 0)        top-right    ~ (171, 0)
#     bottom-left ~ (0, 319)    bottom-right ~ (171, 319)
# If X counts backwards, flip FLIP_X in lib/axs5106.py.
# If Y counts backwards, flip FLIP_Y.
#
# A dot is also drawn where the touch is mapped to - once the dot lands
# under your finger, the settings are right.

import sys
import time
from machine import Pin, SoftI2C

sys.path.append('/lib')

from jd9853 import JD9853, rgb, make_spi
import axs5106

Pin(4, Pin.OUT, value=1)
spi = make_spi()
lcd = JD9853(spi, cs=14, dc=15, rst=22, bl=23)

BG = rgb(10, 12, 18)
lcd.fill(BG)
lcd.text("TOUCH TEST", 6, 6, rgb(236, 240, 248), BG, 2)
lcd.text("touch the corners", 6, 30, rgb(122, 134, 156), BG, 1)
lcd.text("FLIP_X=%s FLIP_Y=%s" % (axs5106.FLIP_X, axs5106.FLIP_Y),
         6, 42, rgb(122, 134, 156), BG, 1)

i2c = SoftI2C(scl=Pin(19), sda=Pin(18), freq=100000)
touch = axs5106.AXS5106(i2c, rst=20)
print("touch controller at", hex(touch.addr))

last = None
while True:
    raw = touch.raw()
    if raw is None:
        last = None
    else:
        mapped = touch.point()
        if mapped != last:
            last = mapped
            print("raw", raw, "-> mapped", mapped)
            if mapped:
                lcd.fill_rect(mapped[0] - 3, mapped[1] - 3, 7, 7,
                              rgb(64, 220, 128))
    time.sleep_ms(50)
