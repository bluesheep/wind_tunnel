# Display bring-up test. Run this before main.py on a fresh board.
#
#   mpremote connect <port> run lcd_test.py
#
# What to check, in order:
#   1. Colour bars fill the whole panel with no black stripe down either
#      edge and nothing wrapping around. A stripe means _COLSTART in
#      lib/jd9853.py is wrong for your panel (it should be 34).
#   2. The bars read RED, GREEN, BLUE left to right. If red and blue are
#      swapped, set _MADCTL = 0x08 in lib/jd9853.py.
#   3. Text is upright and reads left to right, top to bottom.
#   4. The seven-segment counter animates cleanly with no flicker.

import sys
import time
from machine import Pin

sys.path.append('/lib')

from jd9853 import JD9853, rgb, make_spi
from sevenseg import Number

Pin(4, Pin.OUT, value=1)                      # TF card off the shared SPI bus
spi = make_spi()
lcd = JD9853(spi, cs=14, dc=15, rst=22, bl=23)
print("SPI baudrate:", spi)

BG = rgb(10, 12, 18)

print("1: colour bars")
w = lcd.width // 3
lcd.fill_rect(0, 0, w, lcd.height, rgb(255, 0, 0))
lcd.fill_rect(w, 0, w, lcd.height, rgb(0, 255, 0))
lcd.fill_rect(2 * w, 0, lcd.width - 2 * w, lcd.height, rgb(0, 0, 255))
time.sleep(3)

print("2: edges - a 2px white frame should touch all four sides")
lcd.fill(BG)
lcd.fill_rect(0, 0, lcd.width, 2, rgb(255, 255, 255))
lcd.fill_rect(0, lcd.height - 2, lcd.width, 2, rgb(255, 255, 255))
lcd.fill_rect(0, 0, 2, lcd.height, rgb(255, 255, 255))
lcd.fill_rect(lcd.width - 2, 0, 2, lcd.height, rgb(255, 255, 255))
time.sleep(3)

print("3: text scales")
lcd.fill(BG)
lcd.text("scale 1 abcdefghijklm", 2, 10, rgb(230, 230, 230), BG, 1)
lcd.text("scale 2 ab", 2, 30, rgb(120, 200, 255), BG, 2)
lcd.text("SC 3", 2, 56, rgb(255, 190, 60), BG, 3)
time.sleep(3)

print("4: seven-segment counter")
lcd.fill(BG)
num = Number(lcd, 4, 100, 34, 72, 8)
t0 = time.ticks_ms()
v = 0.0
while v < 40.0:
    num.show(v, rgb(80, 184, 255), rgb(26, 31, 42))
    v += 0.7
    time.sleep_ms(30)
print("done in %d ms" % time.ticks_diff(time.ticks_ms(), t0))

lcd.fill(BG)
lcd.text("LCD OK", 40, 150, rgb(64, 220, 128), BG, 2)
