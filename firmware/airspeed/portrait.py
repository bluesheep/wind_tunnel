# Wind tunnel airspeed readout - PORTRAIT
# Waveshare ESP32-C6-Touch-LCD-1.47 + Sensirion SDP810-500Pa + pitot-static tube
#
# The original layout: portrait 172x320, dark navy, three touch buttons along
# the bottom. Physics is shared with the landscape version in main.py via
# lib/airspeed_core.py.
#
# To run this one instead of the landscape readout:
#   mpremote connect <port> fs cp portrait.py :/main.py + reset
#
# WIRING (SDP810 to the board's 8-pin header - the sensor is 3.3V ONLY):
#   RED    VDD -> 3V3      (regulated rail, ~5mA - no external regulator)
#   BLACK  GND -> GND
#   BLUE   SDA -> GPIO18   } onboard I2C, shared with the touch controller
#   YELLOW SCL -> GPIO19   } and the IMU. Pull-ups are already fitted.
#
#   SDP810 bare-sensor pinout (pins toward you, barbs pointing away,
#   pin row offset toward the bottom edge), left to right:
#     SDA | GND | VDD | SCL      = blue | black | red | yellow
#   Middle two = power, outer two = I2C. Black and red landing on the middle
#   two is what fixes the connector's orientation - read the other way round
#   you would have black on VDD and red on GND, which no cable does.
#
#   The bus is machine.SoftI2C: bit-banged I2C waits for the SDP810's clock
#   stretching properly, which the ESP32 hardware I2C peripheral does not.
#   That removes the flakiness the Core2 rig worked around with a 50kHz bus.
#
# PNEUMATICS:
#   Pitot TOTAL pressure (centre hole, faces the flow) -> SDP810 "+" port
#   Pitot STATIC pressure (side holes)                 -> SDP810 "-" port
#   A negative reading means the tubes are swapped or flow is reversed.
#
# CONTROLS (on-screen, bottom row):
#   ZERO  = tare with the tunnel OFF
#   UNITS = m/s -> km/h -> mph
#   MAX   = reset the max hold
#   It also self-zeroes ~3s after boot, so it is usable even if touch fails.
#
# PHYSICS:
#   v = sqrt(2 * dP / rho)
#   rho computed from the sensor's temperature reading at standard
#   pressure (101325 Pa), or fixed RHO_DEFAULT if AUTO_DENSITY is False.
#   Full scale 500 Pa ~= 28.8 m/s at rho 1.204 - plenty for the tunnel.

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

# ── Tuning ────────────────────────────────────────────────────────────────────
DISPLAY_MS    = 100          # screen update period; samples between are averaged
LOOP_DELAY_MS = 5            # pacing; sensor updates internally at 2 kHz
BRIGHTNESS    = 100

# ── Board pins ────────────────────────────────────────────────────────────────
LCD_SCK, LCD_MOSI, LCD_MISO = 1, 2, 3
LCD_CS, LCD_DC, LCD_RST, LCD_BL = 14, 15, 22, 23
SD_CS = 4                    # held high so the TF slot stays off the SPI bus
I2C_SDA, I2C_SCL, TOUCH_RST = 18, 19, 20

# ── Palette ───────────────────────────────────────────────────────────────────
C_BG    = rgb(10, 12, 18)
C_TITLE = rgb(28, 36, 60)
C_TEXT  = rgb(236, 240, 248)
C_DIM   = rgb(122, 134, 156)
C_VALUE = rgb(80, 184, 255)
C_GHOST = rgb(26, 31, 42)    # unlit seven-segment bars
C_MAX   = rgb(64, 220, 128)
C_WARN  = rgb(255, 176, 48)
C_ERR   = rgb(255, 84, 84)
C_BTN   = rgb(34, 42, 58)
C_BTNHI = rgb(72, 96, 140)
C_RULE  = rgb(40, 48, 66)

# ── Layout ────────────────────────────────────────────────────────────────────
W = 172
Y_NUM   = 36                 # big number top
Y_UNIT  = 116
Y_RULE  = 138
Y_MAX   = 146
Y_DP    = 172
Y_ENV   = 186
Y_BAR   = 202
H_BAR   = 18
Y_STAT  = 230
Y_BTN   = 254
H_BTN   = 58
BTN_W   = 54
BTN_X   = (2, 59, 116)
BTN_LBL = ("ZERO", "UNITS", "MAX")

# ── State ─────────────────────────────────────────────────────────────────────
lcd = touch = sensor = num = None
unit_idx  = 0
max_ms    = 0.0              # max airspeed, stored in m/s
rho       = RHO_DEFAULT
bar_w     = 0
bar_col   = None
_last     = {}               # field name -> last string drawn


# ── Display helpers ───────────────────────────────────────────────────────────
def field(name, text, x, y, colour, scale=1, width=None):
    """Draw text only if it changed, padded to a fixed width so it self-erases."""
    if width:
        # MicroPython's str has no ljust - pad by hand.
        if len(text) < width:
            text += ' ' * (width - len(text))
        elif len(text) > width:
            text = text[:width]
    key = (name, colour)
    if _last.get(name) == key + (text,):
        return
    _last[name] = key + (text,)
    lcd.text(text, x, y, colour, C_BG, scale)


def ui_status(text, colour=C_DIM):
    field('status', text, 6, Y_STAT, colour, 1, 20)


def ui_speed(ms):
    num.show(ms * UNITS[unit_idx][1], C_VALUE, C_GHOST)


def ui_unit():
    u = UNITS[unit_idx][0]
    field('unit', ' ' * ((5 - len(u)) // 2) + u, 46, Y_UNIT, C_DIM, 2, 5)


def ui_max():
    field('max', "MAX %5.1f" % (max_ms * UNITS[unit_idx][1]),
          8, Y_MAX, C_MAX, 2)


def ui_dp(pa):
    field('dp', "dP %8.2f Pa" % pa, 8, Y_DP, C_DIM, 1)


def ui_env(temp_c):
    field('env', "T %5.1f C  rho %5.3f" % (temp_c, rho), 8, Y_ENV, C_DIM, 1)


def ui_bar(dp):
    """Fraction-of-full-scale bar. Grows and shrinks without a full repaint."""
    global bar_w, bar_col
    frac = abs(dp) / FS_PA
    if frac > 1.0:
        frac = 1.0
    w = int((W - 8) * frac)
    col = C_MAX if frac < 0.8 else (C_WARN if frac < 0.95 else C_ERR)
    if col != bar_col:
        lcd.fill_rect(4, Y_BAR, w, H_BAR, col)
        lcd.fill_rect(4 + w, Y_BAR, (W - 8) - w, H_BAR, C_GHOST)
        bar_col = col
    elif w > bar_w:
        lcd.fill_rect(4 + bar_w, Y_BAR, w - bar_w, H_BAR, col)
    elif w < bar_w:
        lcd.fill_rect(4 + w, Y_BAR, bar_w - w, H_BAR, C_GHOST)
    bar_w = w


def draw_button(i, active=False):
    x = BTN_X[i]
    lbl = BTN_LBL[i]
    lcd.fill_rect(x, Y_BTN, BTN_W, H_BTN, C_BTNHI if active else C_BTN)
    lcd.text(lbl, x + (BTN_W - 8 * len(lbl)) // 2, Y_BTN + (H_BTN - 8) // 2,
             C_TEXT, C_BTNHI if active else C_BTN, 1)


def draw_chrome():
    lcd.fill(C_BG)
    lcd.fill_rect(0, 0, W, 28, C_TITLE)
    lcd.text("AIRSPEED", 6, 6, C_TEXT, C_TITLE, 2)
    lcd.fill_rect(4, Y_RULE, W - 8, 2, C_RULE)
    for i in range(3):
        draw_button(i)


# ── Controls ──────────────────────────────────────────────────────────────────
def do_zero():
    global max_ms
    if sensor is None:
        return
    ui_status("Zeroing - tunnel off", C_WARN)
    try:
        sensor.tare(50)
        max_ms = 0.0
        ui_max()
        ui_status("Zeroed.")
    except OSError:
        ui_status("Zero FAILED", C_ERR)


def do_units():
    global unit_idx
    unit_idx = (unit_idx + 1) % len(UNITS)
    ui_speed(0.0)
    ui_unit()
    ui_max()


def do_max():
    global max_ms
    max_ms = 0.0
    ui_max()


ACTIONS = (do_zero, do_units, do_max)


def poll_touch(pressed):
    """Edge-triggered button handling. Returns the new pressed-button index."""
    if touch is None:
        return None
    p = touch.point()
    if p is None:
        if pressed is not None:
            draw_button(pressed)
        return None
    if pressed is not None:
        return pressed                       # still down; ignore until release
    x, y = p
    if y < Y_BTN or y >= Y_BTN + H_BTN:
        return None
    for i in range(3):
        if BTN_X[i] <= x < BTN_X[i] + BTN_W:
            draw_button(i, True)
            ACTIONS[i]()
            return i
    return None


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
                     brightness=BRIGHTNESS)

    draw_chrome()
    num = Number(lcd, 4, Y_NUM, 163, 72, 3, 1)
    ui_speed(0.0)
    ui_unit()
    ui_max()
    ui_dp(0.0)
    ui_env(20.0)
    ui_bar(0.0)
    ui_status("Starting...")

    # SoftI2C: bit-banged, so the SDP810's clock stretching is handled.
    i2c = i2c_ if i2c_ is not None else \
        SoftI2C(scl=Pin(I2C_SCL), sda=Pin(I2C_SDA), freq=100000)

    if touch_ is not None:
        touch = touch_
    else:
        try:
            touch = AXS5106(i2c, rst=TOUCH_RST)
        except OSError as e:
            print("touch init failed:", e)   # buttons dead, readout still works

    try:
        sensor = SDP810(i2c, addr=0x25)
    except OSError as e:
        ui_status("SDP810 NOT FOUND", C_ERR)
        print("SDP810 init failed:", e)
        return

    ui_status("Auto-zero in 3s...", C_WARN)
    time.sleep(3)
    do_zero()


# ── Main loop ─────────────────────────────────────────────────────────────────
def run():
    global rho, max_ms

    acc_dp = 0.0
    acc_t = 0.0
    acc_n = 0
    pressed = None
    next_draw = time.ticks_add(time.ticks_ms(), DISPLAY_MS)
    errors = 0
    faulted = False

    while True:
        pressed = poll_touch(pressed)

        if sensor is None:
            time.sleep_ms(100)
            continue

        try:
            p, t = sensor.read()
            acc_dp += p - sensor._offset
            acc_t += t
            acc_n += 1
            errors = 0
            if faulted:
                faulted = False
                ui_status("Reading.")
        except OSError:
            errors += 1
            if errors > 5 and not faulted:
                faulted = True
                ui_status("Sensor read error", C_ERR)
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
                    ui_max()
                ui_speed(v)
                ui_dp(dp)
                ui_env(temp_c)
                ui_bar(dp)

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
                ui_status("CRASHED - see REPL", C_ERR)
        except Exception:
            pass
