# Force balance

UIFlow2 MicroPython for an M5Stack Core2, a PaHub and two Weight I2C units.

| File | What it does |
|---|---|
| `calibrate.py` | Shows the raw number from each cell. Run this first |
| `lift_drag.py` | The balance display. Save it on the Core2 as `/flash/main.py` |

The calibration numbers in `lift_drag.py` belong to one pair of load cells. Replace them with
your own. The steps are on the guide's Force balance page.
