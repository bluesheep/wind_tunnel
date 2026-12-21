# I2C bus check for the ESP32-C6-Touch-LCD-1.47 airspeed rig.
# Run first, before main.py, whenever something is not answering.
#
#   mpremote connect <port> run i2c_scan.py

import sys
from machine import Pin, SoftI2C

sys.path.append('/lib')

KNOWN = {
    0x25: "SDP810 differential pressure  <- the airspeed sensor",
    0x51: "AXS5106L touch (Waveshare wiki address)",
    0x63: "AXS5106L touch (datasheet address)",
    0x6B: "QMI8658A IMU (onboard, unused here)",
}

i2c = SoftI2C(scl=Pin(19), sda=Pin(18), freq=100000)
found = i2c.scan()

print("SoftI2C scl=19 sda=18 ->", [hex(a) for a in found] if found else "nothing")
for a in found:
    print("  %s  %s" % (hex(a), KNOWN.get(a, "unknown device")))

print()
# The touch controller and IMU sit on GPIO18/19 from the factory, so seeing
# them proves the bus itself is alive and only the sensor is in question.
onboard = [a for a in (0x51, 0x63, 0x6B) if a in found]
if not onboard:
    print("BUS DEAD - not even the onboard touch/IMU answered. Something is")
    print("holding SDA or SCL low; unplug the sensor and scan again.")
elif 0x25 in found:
    print("SDP810 present - wiring is good.")
    print("(This also confirms the header pins labelled SDA/SCL are GPIO18/19.)")
else:
    print("Bus is alive (onboard devices answered) but the SDP810 is MISSING.")
    print("In likelihood order:")
    print("  1. Power - RED must reach the 3V3 header pin, BLACK to GND.")
    print("  2. Swapped data lines - BLUE to SDA, YELLOW to SCL.")
    print("  3. Wrong header pins - use the pins labelled SDA/SCL, which are")
    print("     GPIO18/19. Read the labels; the header is not in GPIO order.")

touch = [a for a in (0x51, 0x63) if a in found]
if touch:
    print("Touch controller at", hex(touch[0]), "- axs5106.py probes both.")
else:
    print("No touch controller. main.py still runs; it self-zeroes on boot,")
    print("but the ZERO/UNITS/MAX buttons will not respond.")
