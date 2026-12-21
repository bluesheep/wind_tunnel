#!/bin/bash
# Copy the airspeed readout onto the ESP32-C6 and restart it.
#
#   ./deploy.sh                 # deploy everything and reset
#   ./deploy.sh main.py         # deploy just one file
#
# "could not open port" means something else is holding the serial port -
# close any IDE serial monitor or REPL first.

set -euo pipefail
PORT="${PORT:-/dev/cu.usbmodem101}"
cd "$(dirname "$0")"

if [ $# -gt 0 ]; then
    for f in "$@"; do
        case "$f" in
            lib/*) mpremote connect "$PORT" fs cp "$f" ":/lib/$(basename "$f")" ;;
            *)     mpremote connect "$PORT" fs cp "$f" ":/$(basename "$f")" ;;
        esac
    done
else
    mpremote connect "$PORT" fs mkdir :/lib 2>/dev/null || true
    for f in lib/*.py; do
        echo "-> /lib/$(basename "$f")"
        mpremote connect "$PORT" fs cp "$f" ":/lib/$(basename "$f")"
    done
    for f in main.py landscape.py portrait.py i2c_scan.py lcd_test.py touch_test.py invert_test.py; do
        echo "-> /$f"
        mpremote connect "$PORT" fs cp "$f" ":/$f"
    done
fi

echo "-> reset"
mpremote connect "$PORT" reset
