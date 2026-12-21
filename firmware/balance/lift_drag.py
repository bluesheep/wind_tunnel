# Wind tunnel lift/drag balance display
# M5Stack Core2 + PaHub2 + 2x M5Stack Weight I2C (HX711) + 2x SparkFun 500g load cells
#
# Uses UIFlow2's built-in unit drivers (unit.WeightI2CUnit, unit.PAHUBUnit) -
# these ship in firmware. Nothing extra to upload here beyond this one file.
#
# WIRING:
#   Core2 Port A -> PaHub2 IN port. Official M5 Grove unit - no external
#   3.3V regulator needed here.
#   PaHub2 CH0 -> Weight I2C unit (DRAG cell)
#   PaHub2 CH1 -> Weight I2C unit (LIFT cell)
#   Both Weight I2C units are address 0x26 - that's *why* they're on
#   separate PaHub channels rather than daisy-chained Grove cables.
#
#   Each SparkFun 500g cell wires to its Weight I2C unit's orange screw
#   terminal (E+/E-/A+/A- - verify the terminal's silkscreen order and the
#   cell's own datasheet colours; M5 don't publish the terminal pinout).
#   If a cell reads backwards, flip DRAG_SIGN / LIFT_SIGN below rather than
#   rewiring - see SIGN CONVENTION.
#
#   scl=GPIO33, sda=GPIO32, freq=100kHz. CONFIRMED CORRECT by i2c.scan() on
#   29 Aug 2026 - found the PaHub2 at 0x70, and a Weight I2C unit at 0x26 on
#   both CH0 and CH1.
#
# WHY THIS READS RAW COUNTS, NOT THE UNIT'S OWN WEIGHT VALUE:
#   The Weight I2C unit computes a weight on-device (register 0x10, exposed
#   as get_weight_float) from a 2-point calibration you push to it. Measured
#   29 Aug 2026: THAT VALUE IS UNSIGNED - it returns the magnitude of the
#   force and throws the direction away. Pushing a cell hard in one direction
#   moved its raw ADC -904098 counts and reported +145.77; pushing the other
#   way moved it +924882 counts and reported +256.17. Both cells did this.
#   It also lags badly (a heavy on-device filter - the reported weight was
#   still climbing after the raw counts had plateaued), and its filter
#   overshoot produces occasional negative values that do NOT correspond to
#   the real force direction.
#
#   A lift/drag balance is useless without sign - downforce vs lift is the
#   whole measurement. So this script ignores get_weight_float, reads the
#   raw ADC (register 0x00) instead, and does the grams conversion here in
#   host floating point where the sign is preserved. set_calibration() is
#   no longer called at all; the constants below are used by THIS script.
#
# MOUNTING / SIGN CONVENTION:
#   Mount each cell so a positive reading means force in your chosen
#   positive direction (drag = downstream, lift = up). An F1-in-Schools
#   car generating downforce will show a *negative* lift reading - that's
#   correct, not a fault. If a cell reads backwards, set its SIGN constant
#   to -1; no need to swap the A+/A- wires.
#
# BUTTONS:
#   BtnA (left)   = TARE  (both cells - tunnel OFF, nothing touching the car)
#   BtnB (middle) = UNITS (gf -> N)
#   BtnC (right)  = reset MAX
#
# CALIBRATION (do once per cell - they can differ slightly):
#   Run calibrate.py (same folder) INSTEAD of this script to read live raw
#   counts - this script's main loop blocks, so the UIFlow2 REPL can't poll
#   while it is running.
#   1. Run calibrate.py. With nothing on either cell, note the two raw
#      values -> DRAG_RAW_0G and LIFT_RAW_0G below.
#   2. Put a known mass (grams) on the drag cell, in its positive direction,
#      note the new raw value -> DRAG_RAW_CAL, and set CAL_MASS_G_DRAG to
#      that mass. Remove it, then repeat for the lift cell with its own mass
#      and CAL_MASS_G_LIFT - the two cells don't need the same mass.
#   3. Fill in the six constants below and re-run THIS script.
#   Only the *difference* RAW_CAL - RAW_0G sets the scale factor; the RAW_0G
#   value itself is just a startup zero and is replaced by the first tare.
#   So a sloppy zero costs you nothing once you press BtnA, but a sloppy
#   span makes every reading wrong by a constant factor.

import time
import M5
from M5 import *
from hardware import Pin, I2C
from unit import WeightI2CUnit, PAHUBUnit

# -- Calibration --------------------------------------------------------------
# Each cell gets its own calibration mass - they don't need to match.
CAL_MASS_G_DRAG = 233
DRAG_RAW_0G     = 8525700
DRAG_RAW_CAL    = 9237400
CAL_MASS_G_LIFT = 233
LIFT_RAW_0G     = 8604600    # from the tight unloaded cluster during your drag-cal run
LIFT_RAW_CAL    = 8929200

# SUSPECT: these two spans imply 3054 counts/gram for drag but only 1393 for
# lift - a 2.2x difference between two identical SparkFun 500g cells on
# identical HX711 units, which should agree within a few percent. LIFT_RAW_0G
# above was never measured in its own step (see its comment), so the lift span
# is probably wrong. Too-small a span means too-few counts/gram, and grams =
# counts / counts_per_gram, so LIFT OVER-READS by ~2.2x: a real 100 gf of
# downforce will display as roughly -219 gf. Redo it properly - dedicated
# unloaded reading, then the mass square on the lift load path.

# Flip to -1 if a cell reads backwards from your chosen positive direction
# (drag = downstream, lift = up).
DRAG_SIGN = -1
LIFT_SIGN = 1

G_ACCEL = 9.81          # m/s^2, for grams-force -> Newtons

# Counts per gram, from the 2-point calibration above.
DRAG_CPG = (DRAG_RAW_CAL - DRAG_RAW_0G) / float(CAL_MASS_G_DRAG)
LIFT_CPG = (LIFT_RAW_CAL - LIFT_RAW_0G) / float(CAL_MASS_G_LIFT)

# -- PaHub channel map --------------------------------------------------------
CH_DRAG = 0
CH_LIFT = 1

# -- Tuning -------------------------------------------------------------------
DISPLAY_AVG   = 10           # samples averaged per screen update (per cell)
LOOP_DELAY_MS = 5
TARE_SAMPLES  = 24           # raw samples averaged to set the zero point

# -- Screen layout (Core2 = 320x240) ------------------------------------------
BG      = 0x111111
C_WHITE = 0xFFFFFF
C_GREEN = 0x00FF00
C_AMBER = 0xff6000
C_RED   = 0xFF4444
C_BLUE  = 0x4488FF
C_GREY  = 0x888888

UNITS = (("gf", 1.0), ("N", G_ACCEL / 1000.0))   # applied to a grams value

# -- State --------------------------------------------------------------------
i2c0     = None
drag     = None
lift     = None
unit_idx = 0
max_drag = 0.0                # max |drag|, stored in grams
max_lift = 0.0                # max |lift|, stored in grams

# Zero points in raw counts. Start from the calibration zeros; BtnA replaces
# them with a live average.
drag_zero = DRAG_RAW_0G
lift_zero = LIFT_RAW_0G

_acc_drag = 0.0
_acc_lift = 0.0
_acc_n    = 0

lbl_status = lbl_drag = lbl_lift = lbl_max = None


# -- Sensor reads -------------------------------------------------------------
def _raw(cell):
    # The vendor driver parses the raw ADC register as UNSIGNED. Observed
    # values sit near 2^23 (offset binary, ~8.5M at rest with ~8.4M counts of
    # headroom each way), so this guard should never fire - but if the unit
    # ever reports a genuinely negative int32 it would arrive as ~4.29e9, and
    # folding it back keeps the arithmetic below correct instead of wild.
    v = cell.get_adc_raw
    if v > 2147483647:
        v -= 4294967296
    return v

def _grams(raw, zero, cpg, sign):
    if not cpg:
        return 0.0
    return sign * (raw - zero) / cpg


# -- Display helpers ----------------------------------------------------------
def ui_status(text, colour=C_WHITE):
    lbl_status.setColor(colour, 0x222222)
    lbl_status.setText(text)

def ui_drag(g):
    name, factor = UNITS[unit_idx]
    lbl_drag.setText("%+.2f %s" % (g * factor, name))

def ui_lift(g):
    name, factor = UNITS[unit_idx]
    lbl_lift.setText("%+.2f %s" % (g * factor, name))

def ui_max():
    name, factor = UNITS[unit_idx]
    lbl_max.setText("Max D: %.2f  L: %.2f %s" %
                     (max_drag * factor, max_lift * factor, name))


# -- Button callbacks ---------------------------------------------------------
def btnA_wasClicked_event(state):
    global max_drag, max_lift, drag_zero, lift_zero
    global _acc_drag, _acc_lift, _acc_n
    if drag is None or lift is None:
        return
    ui_status("Taring (tunnel off!)...", C_AMBER)
    try:
        # Host-side tare: average raw counts and use that as the new zero.
        # Deliberately NOT set_reset_offset() - that only moves the unit's own
        # weight register, which this script no longer reads.
        dacc = 0
        lacc = 0
        for _ in range(TARE_SAMPLES):
            dacc += _raw(drag)
            lacc += _raw(lift)
            time.sleep_ms(5)
        drag_zero = dacc / float(TARE_SAMPLES)
        lift_zero = lacc / float(TARE_SAMPLES)
        max_drag = 0.0
        max_lift = 0.0
        _acc_drag = 0.0
        _acc_lift = 0.0
        _acc_n    = 0
        ui_max()
        ui_status("Tared.", C_WHITE)
    except Exception:
        ui_status("Tare FAILED - check sensors", C_RED)

def btnB_wasClicked_event(state):
    global unit_idx
    unit_idx = (unit_idx + 1) % len(UNITS)
    ui_max()

def btnC_wasClicked_event(state):
    global max_drag, max_lift
    max_drag = 0.0
    max_lift = 0.0
    ui_max()


# -- Setup --------------------------------------------------------------------
def setup():
    global i2c0, drag, lift
    global lbl_status, lbl_drag, lbl_lift, lbl_max

    M5.begin()
    Widgets.fillScreen(BG)

    M5.Lcd.fillRect(0, 0, 320, 26, 0x222244)
    Widgets.Label("Lift / Drag Balance", 8, 4, 1.0,
                  C_WHITE, 0x222244, Widgets.FONTS.DejaVu18)

    Widgets.Label("DRAG", 10, 34, 1.0, C_GREY, BG, Widgets.FONTS.DejaVu18)
    lbl_drag = Widgets.Label("-- gf", 120, 30, 1.0,
                             C_BLUE, BG, Widgets.FONTS.DejaVu24)

    Widgets.Label("LIFT", 10, 64, 1.0, C_GREY, BG, Widgets.FONTS.DejaVu18)
    lbl_lift = Widgets.Label("-- gf", 120, 60, 1.0,
                             C_GREEN, BG, Widgets.FONTS.DejaVu24)

    lbl_max = Widgets.Label("Max D: --  L: --", 10, 100, 1.0,
                            C_GREY, BG, Widgets.FONTS.DejaVu18)

    # Button-hint strip
    Widgets.Label("TARE",  40, 188, 1.0, C_GREY, BG, Widgets.FONTS.DejaVu18)
    Widgets.Label("UNITS", 140, 188, 1.0, C_GREY, BG, Widgets.FONTS.DejaVu18)
    Widgets.Label("MAX",   250, 188, 1.0, C_GREY, BG, Widgets.FONTS.DejaVu18)

    M5.Lcd.fillRect(0, 210, 320, 30, 0x222222)
    lbl_status = Widgets.Label("Starting...", 8, 215, 1.0,
                               C_WHITE, 0x222222, Widgets.FONTS.DejaVu18)

    BtnA.setCallback(type=BtnA.CB_TYPE.WAS_CLICKED, cb=btnA_wasClicked_event)
    BtnB.setCallback(type=BtnB.CB_TYPE.WAS_CLICKED, cb=btnB_wasClicked_event)
    BtnC.setCallback(type=BtnC.CB_TYPE.WAS_CLICKED, cb=btnC_wasClicked_event)

    i2c0 = I2C(0, scl=Pin(33), sda=Pin(32), freq=100000)
    try:
        # No set_calibration() - the on-device weight register is unsigned and
        # unused; grams are computed here from raw counts. See header.
        drag = WeightI2CUnit(PAHUBUnit(i2c=i2c0, channel=CH_DRAG), 0x26)
        lift = WeightI2CUnit(PAHUBUnit(i2c=i2c0, channel=CH_LIFT), 0x26)
        if not DRAG_CPG or not LIFT_CPG:
            ui_status("NOT CALIBRATED - run calibrate.py", C_AMBER)
        else:
            ui_status("BtnA to tare (tunnel off).", C_WHITE)
    except Exception as e:
        ui_status("PaHub/WeightI2C ERROR", C_RED)
        print("Balance init failed:", e)


# -- Main loop ----------------------------------------------------------------
def loop():
    global max_drag, max_lift, _acc_drag, _acc_lift, _acc_n
    M5.update()
    if drag is None or lift is None:
        time.sleep_ms(100)
        return

    try:
        d = _grams(_raw(drag), drag_zero, DRAG_CPG, DRAG_SIGN)
        l = _grams(_raw(lift), lift_zero, LIFT_CPG, LIFT_SIGN)
    except Exception:
        ui_status("Read error", C_RED)
        time.sleep_ms(100)
        return

    _acc_drag += d
    _acc_lift += l
    _acc_n    += 1

    if _acc_n >= DISPLAY_AVG:
        avg_d = _acc_drag / _acc_n
        avg_l = _acc_lift / _acc_n
        if abs(avg_d) > max_drag:
            max_drag = abs(avg_d)
            ui_max()
        if abs(avg_l) > max_lift:
            max_lift = abs(avg_l)
            ui_max()
        ui_drag(avg_d)
        ui_lift(avg_l)
        _acc_drag = 0.0
        _acc_lift = 0.0
        _acc_n    = 0

    time.sleep_ms(LOOP_DELAY_MS)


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
