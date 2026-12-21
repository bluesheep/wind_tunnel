# Wind tunnel airspeed readout - LANDSCAPE, built to be read at a glance
# Waveshare ESP32-C6-Touch-LCD-1.47 + Sensirion SDP810-500Pa + pitot-static tube
#
# The panel is physically about 33 x 18 mm, so digit height is the whole game.
# Turned landscape the number gets 124 px (~12.8 mm) instead of the portrait
# layout's 72 px (~7.4 mm), on pure black for maximum contrast. Everything
# else is deliberately small: you read the big number from across the room and
# walk over for the rest.
#
# The portrait version is still here as portrait.py - see README.
#
# WIRING (SDP810 to the board's 8-pin header - the sensor is 3.3V ONLY):
#   RED    VDD -> 3V3      (regulated rail, ~5mA - no external regulator)
#   BLACK  GND -> GND
#   BLUE   SDA -> the pin labelled SDA (GPIO18)
#   YELLOW SCL -> the pin labelled SCL (GPIO19)
#
# PNEUMATICS:
#   Pitot TOTAL pressure (centre hole, faces the flow) -> SDP810 "+" port
#   Pitot STATIC pressure (side holes)                 -> SDP810 "-" port
#   A negative reading means the tubes are swapped or flow is reversed.
#
# CONTROLS - the whole screen is the button, split into three columns:
#   left   = ZERO, and it needs a ~0.6s hold, so a brushed screen mid-run
#            cannot silently re-tare the instrument
#   middle = UNITS (m/s -> km/h -> mph)
#   right  = reset MAX
#   It also self-zeroes ~3s after boot, so it works even if touch fails.

import sys
import time
from machine import Pin, SoftI2C

sys.path.append('/lib')

from jd9853 import JD9853, rgb, make_spi
from sevenseg import Number
from axs5106 import AXS5106
from SDP810 import SDP810
from airspeed_core import (UNITS, FS_PA, AUTO_DENSITY, RHO_DEFAULT,
                           airspeed, density)

# ── Choices worth changing ────────────────────────────────────────────────────
ROTATION = 90                # 270 turns it the other way up. Touch follows.
DECIMALS = 2                 # 1 gives ~25% wider digits; see README
GHOST    = False             # True draws unlit segments faintly (calculator
                             # look). Off is cleaner at a distance.
BRIGHTNESS = 100
HOLD_MS  = 600               # how long ZERO must be held

# ── Tuning ────────────────────────────────────────────────────────────────────
DISPLAY_MS    = 100          # big number update period; samples are averaged
INFO_MS       = 400          # the small data row; it does not need 10 Hz
LOOP_DELAY_MS = 5            # pacing; sensor updates internally at 2 kHz

# ── Board pins ────────────────────────────────────────────────────────────────
LCD_SCK, LCD_MOSI, LCD_MISO = 1, 2, 3
LCD_CS, LCD_DC, LCD_RST, LCD_BL = 14, 15, 22, 23
SD_CS = 4                    # held high so the TF slot stays off the SPI bus
I2C_SDA, I2C_SCL, TOUCH_RST = 18, 19, 20

# ── Palette: pure black, one bright number, everything else recessive ─────────
C_BG    = 0x0000
C_NUM   = 0xFFFF
C_GHOST = rgb(20, 22, 26) if GHOST else C_BG
C_UNIT  = rgb(150, 162, 178)
C_DIM   = rgb(104, 114, 130)
C_MAX   = rgb(64, 220, 128)
C_WARN  = rgb(255, 176, 48)
C_ERR   = rgb(255, 84, 84)
C_HINT  = rgb(78, 88, 102)
C_HINT_ON = 0xFFFF
C_TRACK = rgb(24, 27, 32)

# ── Layout (320 x 172) ────────────────────────────────────────────────────────
W, H = 320, 172
NUM_X, NUM_Y, NUM_W, NUM_H = 4, 2, 244, 124
UNIT_X, UNIT_Y = 254, 56
INFO_Y = 132
BAR_X, BAR_Y, BAR_W, BAR_H = 4, 146, 312, 10
HINT_Y = 160
HOLD_Y, HOLD_H = 168, 3
ZONE_W = W // 3
HINTS = ("HOLD:ZERO", "UNITS", "MAX RST")

MAXFMT = '%6.' + str(DECIMALS) + 'f'

# ── State ─────────────────────────────────────────────────────────────────────
lcd = touch = sensor = num = None
unit_idx = 0
max_ms   = 0.0               # max airspeed, stored in m/s
rho      = RHO_DEFAULT
num_col  = None
bar_w    = 0
bar_col  = None
hold_w   = 0
_last    = {}


# ── Display helpers ───────────────────────────────────────────────────────────
def field(name, text, x, y, colour, scale=1, width=None):
    """Draw text only if it changed, padded to a fixed width so it self-erases."""
    if width:
        # MicroPython's str has no ljust - pad by hand.
        if len(text) < width:
            text += ' ' * (width - len(text))
        elif len(text) > width:
            text = text[:width]
    key = (colour, text)
    if _last.get(name) == key:
        return
    _last[name] = key
    lcd.text(text, x, y, colour, C_BG, scale)


def ui_speed(ms, dp):
    """Big number, going amber then red as the sensor nears its limit."""
    global num_col
    v = ms * UNITS[unit_idx][1]
    frac = abs(dp) / FS_PA
    col = C_NUM if frac < 0.90 else (C_WARN if frac < 0.98 else C_ERR)
    if col != num_col:
        num_col = col
        num.recolour(v, col, C_GHOST)
    else:
        num.show(v, col, C_GHOST)


def ui_unit():
    u = UNITS[unit_idx][0]
    field('unit', u, UNIT_X, UNIT_Y, C_UNIT, 2, 4)


def ui_info(dp, temp_c):
    u = UNITS[unit_idx][0]
    u += ' ' * (4 - len(u))
    field('info', "MAX %s %s  dP %6.1fPa  %4.1fC"
                  % (MAXFMT % (max_ms * UNITS[unit_idx][1]), u, dp, temp_c),
          4, INFO_Y, C_DIM, 1, 36)


def ui_message(text, colour=C_DIM):
    """Transient note in the info row; the next data update replaces it."""
    field('info', text, 4, INFO_Y, colour, 1, 36)


def ui_bar(dp):
    """Fraction of the sensor's full scale. Grows without a full repaint."""
    global bar_w, bar_col
    frac = abs(dp) / FS_PA
    if frac > 1.0:
        frac = 1.0
    w = int(BAR_W * frac)
    col = C_MAX if frac < 0.80 else (C_WARN if frac < 0.95 else C_ERR)
    if col != bar_col:
        lcd.fill_rect(BAR_X, BAR_Y, w, BAR_H, col)
        lcd.fill_rect(BAR_X + w, BAR_Y, BAR_W - w, BAR_H, C_TRACK)
        bar_col = col
    elif w > bar_w:
        lcd.fill_rect(BAR_X + bar_w, BAR_Y, w - bar_w, BAR_H, col)
    elif w < bar_w:
        lcd.fill_rect(BAR_X + w, BAR_Y, bar_w - w, BAR_H, C_TRACK)
    bar_w = w


def ui_hint(i, active=False):
    lbl = HINTS[i]
    x = i * ZONE_W + (ZONE_W - 8 * len(lbl)) // 2
    lcd.text(lbl, x, HINT_Y, C_HINT_ON if active else C_HINT, C_BG, 1)


def ui_hold(fraction):
    """Progress sliver under the ZERO column while it is being held."""
    global hold_w
    w = int(ZONE_W * fraction)
    if w == hold_w:
        return
    if w > hold_w:
        lcd.fill_rect(hold_w, HOLD_Y, w - hold_w, HOLD_H, C_WARN)
    else:
        lcd.fill_rect(w, HOLD_Y, ZONE_W - w, HOLD_H, C_BG)
    hold_w = w


def draw_chrome():
    lcd.fill(C_BG)
    for i in range(3):
        ui_hint(i)


# ── Controls ──────────────────────────────────────────────────────────────────
def do_zero():
    global max_ms
    if sensor is None:
        return
    ui_message("ZEROING - TUNNEL OFF", C_WARN)
    try:
        sensor.tare(50)
        max_ms = 0.0
        ui_message("ZEROED")
    except OSError:
        ui_message("ZERO FAILED", C_ERR)


def do_units():
    global unit_idx, max_ms
    unit_idx = (unit_idx + 1) % len(UNITS)
    ui_unit()


def do_max():
    global max_ms
    max_ms = 0.0
    ui_message("MAX RESET")


press_zone = None
press_t0 = 0


def poll_touch():
    """Whole-screen zones, edge triggered. ZERO needs a deliberate hold."""
    global press_zone, press_t0
    if touch is None:
        return
    p = touch.point()

    if p is not None:
        z = p[0] // ZONE_W
        if z > 2:
            z = 2
        if press_zone is None:
            press_zone = z
            press_t0 = time.ticks_ms()
            ui_hint(z, True)
        elif press_zone == 0:
            held = time.ticks_diff(time.ticks_ms(), press_t0)
            ui_hold(1.0 if held >= HOLD_MS else held / HOLD_MS)
        return

    if press_zone is None:
        return
    held = time.ticks_diff(time.ticks_ms(), press_t0)
    z = press_zone
    press_zone = None
    ui_hint(z, False)
    if z == 0:
        ui_hold(0.0)
        if held >= HOLD_MS:
            do_zero()
        else:
            ui_message("HOLD TO ZERO", C_WARN)
    elif z == 1:
        do_units()
    else:
        do_max()


# ── Setup ─────────────────────────────────────────────────────────────────────
def setup(lcd_=None, touch_=None, i2c_=None):
    """Bring the instrument up.

    main.py builds the display, touch and bus for its layout chooser and
    passes them in; run this file directly and it makes its own.
    """
    global lcd, touch, sensor, num

    if lcd_ is not None:
        lcd = lcd_
    else:
        Pin(SD_CS, Pin.OUT, value=1)         # deselect the TF card slot
        spi = make_spi(LCD_SCK, LCD_MOSI, LCD_MISO)
        lcd = JD9853(spi, cs=LCD_CS, dc=LCD_DC, rst=LCD_RST, bl=LCD_BL,
                     brightness=BRIGHTNESS, rotation=ROTATION)

    draw_chrome()
    num = Number(lcd, NUM_X, NUM_Y, NUM_W, NUM_H, 3, DECIMALS)
    ui_speed(0.0, 0.0)
    ui_unit()
    ui_bar(0.0)
    ui_message("STARTING")

    # SoftI2C: bit-banged, so the SDP810's clock stretching is handled.
    i2c = i2c_ if i2c_ is not None else \
        SoftI2C(scl=Pin(I2C_SCL), sda=Pin(I2C_SDA), freq=100000)

    if touch_ is not None:
        touch = touch_
    else:
        try:
            touch = AXS5106(i2c, rst=TOUCH_RST, rotation=ROTATION)
        except OSError as e:
            print("touch init failed:", e)   # buttons dead, readout still works

    try:
        sensor = SDP810(i2c, addr=0x25)
    except OSError as e:
        ui_message("SDP810 NOT FOUND", C_ERR)
        print("SDP810 init failed:", e)
        return

    ui_message("AUTO-ZERO IN 3s", C_WARN)
    time.sleep(3)
    do_zero()


# ── Main loop ─────────────────────────────────────────────────────────────────
def run():
    global rho, max_ms

    acc_dp = 0.0
    acc_t = 0.0
    acc_n = 0
    errors = 0
    faulted = False
    next_draw = time.ticks_add(time.ticks_ms(), DISPLAY_MS)
    next_info = time.ticks_add(time.ticks_ms(), INFO_MS)

    while True:
        poll_touch()

        if sensor is None:
            time.sleep_ms(50)
            continue

        try:
            p, t = sensor.read()
            acc_dp += p - sensor._offset
            acc_t += t
            acc_n += 1
            errors = 0
            if faulted:
                faulted = False
        except OSError:
            errors += 1
            if errors > 5 and not faulted:
                faulted = True
                ui_message("SENSOR READ ERROR", C_ERR)
            time.sleep_ms(20)

        if time.ticks_diff(time.ticks_ms(), next_draw) >= 0:
            next_draw = time.ticks_add(next_draw, DISPLAY_MS)
            if acc_n:
                dp = acc_dp / acc_n
                temp_c = acc_t / acc_n
                acc_dp = 0.0
                acc_t = 0.0
                acc_n = 0
                if AUTO_DENSITY:
                    rho = density(temp_c)
                v = airspeed(dp, rho)
                if v > max_ms:
                    max_ms = v
                ui_speed(v, dp)
                ui_bar(dp)
                if (not faulted and press_zone is None
                        and time.ticks_diff(time.ticks_ms(), next_info) >= 0):
                    next_info = time.ticks_add(time.ticks_ms(), INFO_MS)
                    ui_info(dp, temp_c)

        time.sleep_ms(LOOP_DELAY_MS)


if __name__ == '__main__':
    try:
        setup()
        run()
    except KeyboardInterrupt:
        pass
    except Exception as e:
        sys.print_exception(e)
        try:
            if lcd is not None:
                ui_message("CRASHED - SEE REPL", C_ERR)
        except Exception:
            pass
