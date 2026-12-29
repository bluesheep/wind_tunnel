# Airspeed display

MicroPython for the Waveshare ESP32-C6-Touch-LCD-1.47 with a Sensirion SDP810-500Pa sensor.

| File | What it does |
|---|---|
| `main.py` | Runs at power-up. Tap the screen to pick a layout |
| `landscape.py`, `portrait.py` | The two layouts |
| `i2c_scan.py`, `lcd_test.py`, `touch_test.py`, `invert_test.py` | Test one thing at a time |
| `lib/` | Drivers, and the pressure-to-speed sum (`airspeed_core.py`) |
| `deploy.sh` | Copies everything to the board and restarts it |

```bash
PORT=/dev/cu.usbmodem101 ./deploy.sh
```

It starts in landscape, for a case on the right-hand upright. If the screen is upside down, change
`ROTATION = 90` to `270` in `landscape.py`, and the 90 in `('landscape', 90)` to 270 in `main.py`.

Wiring and first-time setup are on the guide's Airspeed display page.
