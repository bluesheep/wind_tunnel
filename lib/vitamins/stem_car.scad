// VITAMIN:  STEM Racing car SRWF-6.2, simplified: only what is near a mount under the car.
// SOURCE:   the team's own engineering drawings v8, 13/09/2026 (sheets 3, 8, 9, 11, 13).
//           "scaled" = measured off the drawing, not printed on it.
// NOT CONFIRMED: the user says one tether guide is missing from the drawings (2026-12-28).
//           Check the guide positions on the real car.
//
// Origin: on the track under the front axle, on the centreline. +X towards the tail, +Z up.

CAR_UNDER   = 17.0;           // flat underside above the track (scaled)
CAR_CHANNEL = 29.0;           // clear width between the skirts (sheet 9)
CAR_SKIRT_Z = 2.5;            // skirts above the track (T3.7, sheet 3)
CAR_WBASE   = 135;            // wheelbase (sheet 3)
CAR_NOSE    = -53.9;          // (scaled)
CAR_TAIL    = 191.1;          // 245 overall
CAR_GAP     = [55.1, 70.1];   // gap in the skirts, X from and to (scaled)
GUIDE_X     = [-9.4, 135];    // tether guides (scaled)
GUIDE_Z     = 5.5;            // guide hole centre above the track (from Ø6 ring, 2.5 clearance)
GUIDE_BORE  = 4.0;            // sheets 11 and 13
GUIDE_OD    = 6.0;
GUIDE_T     = 1.0;
CAR_WHEEL_D = 28.2;

module _car_box(x, y, z) { translate([x[0], y[0], z[0]]) cube([x[1] - x[0], y[1] - y[0], z[1] - z[0]]); }

module stem_car() {
    h = CAR_CHANNEL / 2;
    color("#0b2b43", 0.55) {
        _car_box([CAR_NOSE, 20], [-9, 9], [CAR_UNDER, 24]);                       // nose
        _car_box([20, CAR_TAIL], [-h, h], [CAR_UNDER, 40]);                       // body
        for (m = [0, 1]) mirror([0, m, 0]) {
            _car_box([29.4, 118], [h - EPS, 32.5], [CAR_UNDER, 27]);              // side pods
            _car_box([29.4, CAR_GAP[0]], [h, 32.5], [CAR_SKIRT_Z, CAR_UNDER + EPS]);
            _car_box([CAR_GAP[1], 102], [h, 32.5], [CAR_SKIRT_Z, CAR_UNDER + EPS]);
            _car_box([102, 130], [h, 17], [CAR_SKIRT_Z, CAR_UNDER + EPS]);
            _car_box([155, 184], [h, 32.5], [CAR_SKIRT_Z, CAR_UNDER + EPS]);
            for (x = [0, CAR_WBASE])                                             // wheel supports
                _car_box([x - 5, x + 5], [h - 1.5, h], [CAR_SKIRT_Z, CAR_UNDER + EPS]);
        }
    }
    color("#333") for (x = [0, CAR_WBASE], m = [0, 1]) mirror([0, m, 0])
        translate([x, 18.5, CAR_WHEEL_D / 2]) rotate([-90, 0, 0]) cylinder(d = CAR_WHEEL_D, h = 14);
    color("#e8a700") for (x = GUIDE_X) {
        translate([x, 0, GUIDE_Z]) rotate([0, 90, 0]) difference() {
            cylinder(d = GUIDE_OD, h = GUIDE_T, center = true);
            cylinder(d = GUIDE_BORE, h = GUIDE_T + 1, center = true);
        }
        _car_box([x - 0.5, x + 0.5], [-0.7, 0.7], [GUIDE_Z + GUIDE_OD / 2 - 0.3, CAR_UNDER + EPS]);
    }
}
