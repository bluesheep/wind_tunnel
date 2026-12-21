// lib/vitamins/waveshare_c6_lcd147.scad — Waveshare ESP32-C6-Touch-LCD-1.47
// SKU 31203 (bare) / 31201 ("-M", with pin header).
// Source: https://docs.waveshare.com/ESP32-C6-Touch-LCD-1.47 — "Dimensions" drawing.
//
// Origin: x = 0 at the USB-C end edge, y = 0 on the board centreline, z = 0 at the PCB
// back face. The display faces +Z. Length runs along +X.

WS147_SIZE      = [44.50, 24.55];   // board / front frame outline
WS147_R         = 5.75;             // outline corner radius
WS147_PCB_T     = 1.2;              // 6.60 - 5.40 on the side view
WS147_FRONT_Z   = 6.60;             // PCB back face -> display front face
WS147_GLASS     = [42.00, 22.05];   // cover glass, centred on the outline
WS147_GLASS_R   = WS147_R - (WS147_SIZE.y - WS147_GLASS.y) / 2;
WS147_ACTIVE    = [32.93, 17.75];   // active area, centred on the glass
WS147_STANDOFF_L = 4.0;             // M2 brass standoffs below the PCB back (10.60 - 6.60)
WS147_HOLES     = [[2.75, -8.5], [2.75, 8.5], [41.75, -8.5], [41.75, 8.5]];  // M2
// First header pin from the USB end. The drawing's 9.85 is chained from the USB-end
// mounting-hole centre (2.75 from the edge), not from the edge: 2.75 + 9.85 = 12.60.
// Check: 12.60 + 25.40 (10 pitches) + 6.50 = 44.50. Photo of the board agrees (2026-12-09).
WS147_HDR_X0    = WS147_HOLES[0].x + 9.85;
WS147_HDR_PINS  = 11;               // pins per row, 2 rows
WS147_HDR_ROW_Y = 17.78 / 2;        // rows at +-8.89

// USB-C receptacle on the PCB back at the x = 0 edge.
// ESTIMATED (not on the drawing): typical mid-size receptacle, front flush with the edge.
// VERIFY with calipers: centre height below the PCB back face.
WS147_USB       = [7.35, 8.94, 3.26];  // depth (x), width (y), height (z)
WS147_USB_Z     = -1.63;               // centre z

module ws147_outline2d(size = WS147_SIZE, r = WS147_R) {
    translate([0, -size.y / 2]) rrect2d(size, r);
}

// 2D glass outline grown by `grow` on every side, in board coordinates.
module ws147_glass2d(grow = 0) {
    translate([WS147_SIZE.x / 2, 0])
        rrect2d([WS147_GLASS.x + 2 * grow, WS147_GLASS.y + 2 * grow],
                WS147_GLASS_R + grow, center = true);
}

// header: "none" | "male" (the -M version: pins pointing back, 2.5 mm plastic spacer)
module ws147(header = "none") {
    color("#1b5e20") linear_extrude(WS147_PCB_T) ws147_outline2d();
    color("#202020") translate([0, 0, WS147_PCB_T])
        linear_extrude(WS147_FRONT_Z - WS147_PCB_T - 0.3) ws147_outline2d();
    color("#3949ab") translate([0, 0, WS147_FRONT_Z - 0.3])
        linear_extrude(0.3) ws147_glass2d();
    color("gold") for (h = WS147_HOLES)
        translate([h.x, h.y, -WS147_STANDOFF_L]) cylinder(d = 3.2, h = WS147_STANDOFF_L, $fn = 6);
    color("silver") translate([0, -WS147_USB.y / 2, WS147_USB_Z - WS147_USB.z / 2]) cube(WS147_USB);
    if (header == "male")
        for (s = [-1, 1]) translate([WS147_HDR_X0 - 1.27, s * WS147_HDR_ROW_Y - 1.27, 0]) {
            color("#303030") translate([0, 0, -2.5]) cube([WS147_HDR_PINS * 2.54, 2.54, 2.5]);
            color("gold") translate([0.9, 0.9, -8.5]) cube([WS147_HDR_PINS * 2.54 - 1.8, 0.74, 6]);
        }
}
