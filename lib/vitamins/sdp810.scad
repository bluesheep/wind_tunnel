// lib/vitamins/sdp810.scad — Sensirion SDP810-500Pa / SDP81x (tube connection).
// Source: Datasheet SDP8xx-Digital v1.1 (April 2019), section 7.2 Figure 2, 7.3 Figure 3.
//
// Origin: centre of the port face. Ports point +Z, body is behind it (z < 0), pins and
// latches stick out of the back face. x runs along the 29 mm length (High port at -x),
// y along the 18 mm width (ports at y = -4.5, pins at y = +2.75).

SDP810_BODY   = [29, 18, 10.25];      // tolerances below
SDP810_TOL    = [0.4, 0.4, 0.25];
SDP810_PORTS  = [[-6.3, -4.5, "HI"], [6.3, -4.5, "LO"]];   // x, y, label (12.6 +-0.2 apart)
SDP810_PORT_L = 13.5;                 // port face -> barb tip
SDP810_FLANGE = [8.0, 2.6, 1.2];      // diameter, start from face, thickness
SDP810_NECK_D = 4.0;
SDP810_BARB_D = 5.2;                  // largest barb diameter (+-0.2)
SDP810_TIP_D  = 3.5;                  // barb tip diameter (+-0.2)
SDP810_HOLES  = [[-12, 0], [12, 0]];  // through holes, parallel to the ports
SDP810_HOLE_D = 2.9;
SDP810_PIN_L  = 2.7;                  // +-0.7
SDP810_LATCH_H = 1.65;                // snap latches beyond the back face
// Pin 1 (SCL) is marked "1" on the housing. 2 mm pitch.
SDP810_PINS   = [[-3, 2.75, "SCL"], [-1, 2.75, "VDD"], [1, 2.75, "GND"], [3, 2.75, "SDA"]];

module sdp810_port() {
    f = SDP810_FLANGE;
    cylinder(d = SDP810_NECK_D, h = SDP810_PORT_L - 4.5);
    translate([0, 0, f[1]]) cylinder(d = f[0], h = f[2]);
    translate([0, 0, SDP810_PORT_L - 6.6]) cylinder(d1 = SDP810_BARB_D, d2 = SDP810_TIP_D, h = 4.4);
    translate([0, 0, SDP810_PORT_L - 2.2]) cylinder(d = SDP810_TIP_D, h = 2.2);
}

module sdp810() {
    b = SDP810_BODY;
    color("#2b2b2b") difference() {
        translate([-b.x / 2, -b.y / 2, -b.z]) cube(b);
        for (h = SDP810_HOLES) translate([h.x, h.y, -b.z - 1]) cylinder(d = SDP810_HOLE_D, h = b.z + 2);
    }
    color("#2b2b2b") for (p = SDP810_PORTS) translate([p.x, p.y, 0]) sdp810_port();
    color("silver") for (p = SDP810_PINS)
        translate([p.x - 0.25, p.y - 0.25, -b.z - SDP810_PIN_L]) cube([0.5, 0.5, SDP810_PIN_L]);
    color("#2b2b2b") for (s = [-1, 1])
        translate([s * 11.5 - 0.75, -3, -b.z - SDP810_LATCH_H]) cube([1.5, 6, SDP810_LATCH_H]);
}
