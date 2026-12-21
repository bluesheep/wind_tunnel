# Layout chooser + launcher for the airspeed readout.
#
# On power-up this shows which layout is about to start and gives you a few
# seconds to tap the screen and switch. The choice is written to /layout.txt,
# so the instrument comes back the same way next time - you only ever touch
# this when you actually want to change it.
#
#   LANDSCAPE (landscape.py) - big number on black, read from across the room
#   PORTRAIT  (portrait.py)  - the taller layout with buttons along the bottom
#
# Tapping restarts the countdown, so you can cycle round without rushing.
# With no touch controller fitted it skips straight through; in that case set
# the layout from a laptop:
#   mpremote connect <port> fs cp landscape.py :/layout_default.py
# or simply edit DEFAULT below and redeploy.

import sys
import time
from machine import Pin, SoftI2C

sys.path.append('/lib')

from jd9853 import JD9853, rgb, make_spi
from axs5106 import AXS5106

PREF_FILE = '/layout.txt'
DEFAULT   = 'landscape'
CHOOSE_MS = 3500                 # countdown before it launches on its own

# layout name -> (module, display rotation)
LAYOUTS = {
    'landscape': ('landscape', 90),
    'portrait':  ('portrait', 0),
}

LCD_SCK, LCD_MOSI, LCD_MISO = 1, 2, 3
LCD_CS, LCD_DC, LCD_RST, LCD_BL = 14, 15, 22, 23
SD_CS = 4
I2C_SDA, I2C_SCL, TOUCH_RST = 18, 19, 20

C_BG    = 0x0000
C_TEXT  = 0xFFFF
C_DIM   = rgb(120, 132, 150)
C_ACC   = rgb(64, 220, 128)
C_TRACK = rgb(28, 32, 38)


def load_choice():
    try:
        with open(PREF_FILE) as f:
            name = f.read().strip()
        if name in LAYOUTS:
            return name
    except OSError:
        pass                                 # no preference stored yet
    return DEFAULT


def save_choice(name):
    try:
        with open(PREF_FILE, 'w') as f:
            f.write(name)
    except OSError as e:
        print("could not save layout choice:", e)


def other(name):
    keys = list(LAYOUTS)
    return keys[(keys.index(name) + 1) % len(keys)]


def make_lcd(rotation):
    Pin(SD_CS, Pin.OUT, value=1)             # keep the TF slot off the bus
    spi = make_spi(LCD_SCK, LCD_MOSI, LCD_MISO)
    return JD9853(spi, cs=LCD_CS, dc=LCD_DC, rst=LCD_RST, bl=LCD_BL,
                  rotation=rotation)


def draw_static(lcd, name):
    w, h = lcd.width, lcd.height
    lcd.fill(C_BG)
    label = name.upper()
    lcd.text("LAYOUT", (w - 6 * 16) // 2, h // 2 - 52, C_DIM, C_BG, 2)
    lcd.text(label, (w - len(label) * 16) // 2, h // 2 - 20, C_TEXT, C_BG, 2)
    lcd.text("TAP TO CHANGE", (w - 13 * 8) // 2, h // 2 + 12, C_DIM, C_BG, 1)


def draw_countdown(lcd, remaining, last_w):
    """Only the bar is redrawn each tick - a full repaint would flicker."""
    w, h = lcd.width, lcd.height
    x, y, bw, bh = 20, h // 2 + 36, w - 40, 6
    fill = int(bw * remaining)
    if fill == last_w:
        return last_w
    if fill < last_w:
        lcd.fill_rect(x + fill, y, last_w - fill, bh, C_TRACK)
    else:
        lcd.fill_rect(x + last_w, y, fill - last_w, bh, C_ACC)
    return fill


def choose(lcd, touch, name):
    """Countdown with tap-to-switch. Returns the chosen layout name."""
    if touch is None:
        return name                          # nothing to tap with
    draw_static(lcd, name)
    bar = draw_countdown(lcd, 1.0, -1)
    deadline = time.ticks_add(time.ticks_ms(), CHOOSE_MS)
    was_down = False

    while True:
        left = time.ticks_diff(deadline, time.ticks_ms())
        if left <= 0:
            return name
        down = touch.raw() is not None       # any touch counts; no coordinates
        if down and not was_down:
            name = other(name)
            save_choice(name)
            lcd = make_lcd(LAYOUTS[name][1])  # rotation changes with the layout
            draw_static(lcd, name)
            bar = draw_countdown(lcd, 1.0, -1)
            deadline = time.ticks_add(time.ticks_ms(), CHOOSE_MS)
        else:
            bar = draw_countdown(lcd, left / CHOOSE_MS, bar)
        was_down = down
        time.sleep_ms(20)


def main():
    name = load_choice()
    lcd = make_lcd(LAYOUTS[name][1])
    i2c = SoftI2C(scl=Pin(I2C_SCL), sda=Pin(I2C_SDA), freq=100000)
    try:
        touch = AXS5106(i2c, rst=TOUCH_RST)  # rotation irrelevant: raw() only
    except OSError as e:
        print("touch init failed:", e)
        touch = None

    chosen = choose(lcd, touch, name)
    module, rotation = LAYOUTS[chosen]
    print("starting layout:", chosen)

    # The chooser may have re-made the display in the other rotation, and the
    # layout wants touch mapped for its own orientation, so rebuild both and
    # hand them over rather than letting the layout build a second set.
    lcd = make_lcd(rotation)
    if touch is not None:
        touch.rotation = rotation
        touch.width = 320 if rotation in (90, 270) else 172
        touch.height = 172 if rotation in (90, 270) else 320

    app = __import__(module)
    app.setup(lcd_=lcd, touch_=touch, i2c_=i2c)
    app.run()


if __name__ == '__main__':
    try:
        main()
    except KeyboardInterrupt:
        pass
    except Exception as e:
        sys.print_exception(e)
