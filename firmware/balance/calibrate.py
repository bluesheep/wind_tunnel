# Lift/drag balance calibration helper
# M5Stack Core2 + PaHub2 + 2x M5Stack Weight I2C (HX711)
#
# Standalone script - run this INSTEAD of lift_drag.py to gather the raw
# ADC numbers lift_drag.py's calibration constants need. It just shows
# live averaged raw counts for both cells; there's nothing to press.
#
# WHY THIS EXISTS: lift_drag.py's main loop blocks in `while True`, so the
# UIFlow2 REPL isn't usable to poll get_adc_raw while it's running. This
# reads the same values but puts them straight on the screen instead.
#
# HOW TO CALIBRATE (repeat per cell):
#   1. Run this script. Nothing on either cell -> note the two RAW values
#      shown. These are DRAG_RAW_0G and LIFT_RAW_0G in lift_drag.py.
#   2. Put a known mass (grams) on the DRAG cell, in its positive
#      direction -> note the new DRAG raw value as DRAG_RAW_CAL.
#      Remove it, repeat for the LIFT cell -> LIFT_RAW_CAL.
#      Use the same mass for both, and set CAL_MASS_G to it in grams.
#   3. Paste all five numbers into lift_drag.py's calibration block and
#      re-run that script.
#
# NOTE: the vendor driver reads raw ADC as unsigned, so numbers can appear
# as large values (billions) rather than small ones - that's normal, just
# copy them down as shown. The calibration math only cares about the
# difference between two readings, which comes out correct either way.
#
# Wiring/pins are identical to lift_drag.py - see that file's header.

import time
import M5
from M5 import *
from hardware import Pin, I2C
from unit import WeightI2CUnit, PAHUBUnit

CH_DRAG = 0
CH_LIFT = 1

AVG_SAMPLES = 8

BG      = 0x111111
C_WHITE = 0xFFFFFF
C_RED   = 0xFF4444
C_BLUE  = 0x4488FF
C_GREEN = 0x00FF00
C_GREY  = 0x888888

i2c0 = None
drag = None
lift = None
lbl_status = lbl_drag = lbl_lift = None


def setup():
    global i2c0, drag, lift, lbl_status, lbl_drag, lbl_lift

    M5.begin()
    Widgets.fillScreen(BG)

    M5.Lcd.fillRect(0, 0, 320, 26, 0x222244)
    Widgets.Label("Calibration - raw ADC", 8, 4, 1.0,
                  C_WHITE, 0x222244, Widgets.FONTS.DejaVu18)

    Widgets.Label("DRAG raw", 10, 50, 1.0, C_GREY, BG, Widgets.FONTS.DejaVu18)
    lbl_drag = Widgets.Label("--", 160, 46, 1.0,
                             C_BLUE, BG, Widgets.FONTS.DejaVu24)

    Widgets.Label("LIFT raw", 10, 100, 1.0, C_GREY, BG, Widgets.FONTS.DejaVu18)
    lbl_lift = Widgets.Label("--", 160, 96, 1.0,
                             C_GREEN, BG, Widgets.FONTS.DejaVu24)

    M5.Lcd.fillRect(0, 210, 320, 30, 0x222222)
    lbl_status = Widgets.Label("Starting...", 8, 215, 1.0,
                               C_WHITE, 0x222222, Widgets.FONTS.DejaVu18)

    i2c0 = I2C(0, scl=Pin(33), sda=Pin(32), freq=100000)
    try:
        drag = WeightI2CUnit(PAHUBUnit(i2c=i2c0, channel=CH_DRAG), 0x26)
        lift = WeightI2CUnit(PAHUBUnit(i2c=i2c0, channel=CH_LIFT), 0x26)
        lbl_status.setColor(C_WHITE, 0x222222)
        lbl_status.setText("Live raw counts - load/unload cells now.")
    except Exception as e:
        lbl_status.setColor(C_RED, 0x222222)
        lbl_status.setText("PaHub/WeightI2C ERROR")
        print("Calibration rig init failed:", e)


def _avg_raw(cell):
    acc = 0
    for _ in range(AVG_SAMPLES):
        acc += cell.get_adc_raw
    return acc // AVG_SAMPLES


def loop():
    M5.update()
    if drag is None or lift is None:
        time.sleep_ms(100)
        return
    try:
        d = _avg_raw(drag)
        l = _avg_raw(lift)
    except Exception:
        lbl_status.setColor(C_RED, 0x222222)
        lbl_status.setText("Read error")
        time.sleep_ms(100)
        return
    lbl_drag.setText(str(d))
    lbl_lift.setText(str(l))
    print("drag raw:", d, " lift raw:", l)


if __name__ == '__main__':
    try:
        setup()
        while True:
            loop()
    except (Exception, KeyboardInterrupt) as e:
        try:
            from utility import print_error_msg
            print_error_msg(e)
        except ImportError:
            print("please update to latest firmware")
