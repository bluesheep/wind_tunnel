# Settles whether this panel needs display inversion.
#
#   mpremote connect <port> run invert_test.py
#
# It alternates between the two states, holding each for 8 seconds and
# labelling it in large text on screen. Exactly one of them will show WHITE TEXT ON A BLACK
# BACKGROUND - that is the correct setting. In the other, black and white
# swap and the colour swatches read as their opposites.
#
# Then set INVERT in main.py (and portrait.py) to match.

import sys
import time
from machine import Pin

sys.path.append('/lib')

from jd9853 import JD9853, rgb, make_spi

Pin(4, Pin.OUT, value=1)
lcd = JD9853(make_spi(), cs=14, dc=15, rst=22, bl=23, rotation=90)

BLACK = 0x0000
WHITE = 0xFFFF

HOLD = 8

for cycle in range(2):
    for on in (False, True):
        lcd.invert(on)
        lcd.fill(BLACK)
        lcd.text("TRUE" if on else "FALSE", 10, 10, WHITE, BLACK, 4)
        lcd.text("INVERT", 150, 22, WHITE, BLACK, 2)
        lcd.text("this bg should be BLACK", 10, 60, WHITE, BLACK, 1)
        for i, c in enumerate((rgb(255, 0, 0), rgb(0, 255, 0), rgb(0, 0, 255))):
            lcd.fill_rect(10 + i * 70, 78, 60, 44, c)
        lcd.text("RED", 25, 128, WHITE, BLACK, 1)
        lcd.text("GREEN", 79, 128, WHITE, BLACK, 1)
        lcd.text("BLUE", 156, 128, WHITE, BLACK, 1)
        lcd.text("cycle %d of 2" % (cycle + 1), 10, 152, WHITE, BLACK, 1)
        print("  INVERT = %-5s  holding %ds" % (on, HOLD))
        time.sleep(HOLD)

lcd.invert(False)
lcd.fill(BLACK)
lcd.text("done", 10, 70, WHITE, BLACK, 3)
print("done - tell me which setting looked right")
