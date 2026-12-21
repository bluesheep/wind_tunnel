# Physics shared by the portrait and landscape readouts, so the two layouts
# cannot drift apart on the thing that actually matters.
#
#   v = sqrt(2 * dP / rho)
#   rho from the sensor's own temperature at an assumed static pressure.

import math

PITOT_FACTOR = 1.0           # probe calibration coefficient (1.0 = ideal pitot)
AUTO_DENSITY = True          # derive rho from sensor temperature
RHO_DEFAULT  = 1.204         # kg/m^3 (dry air, 20 C, sea level)
P_ATM        = 101325.0      # Pa, assumed static pressure for density calc
R_AIR        = 287.05        # J/(kg K)
FS_PA        = 500.0         # sensor full scale, used for the bar graph

UNITS = (("m/s", 1.0), ("km/h", 3.6), ("mph", 2.23694))


def density(temp_c):
    return P_ATM / (R_AIR * (temp_c + 273.15))


def airspeed(dp, rho):
    """Signed airspeed in m/s. Negative = reversed flow / swapped tubes."""
    v = PITOT_FACTOR * math.sqrt(2.0 * abs(dp) / rho)
    return v if dp >= 0 else -v
