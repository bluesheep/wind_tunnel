// lib/vitamins/hose_clip.scad — worm-drive hose clip ("Jubilee clip"), band and screw housing.
// Source: generic. Band width, band thickness and housing size are typical values,
// NOT measured. Measure the clip you will use and change these.
//
// Origin: centre of the clip, band centred on z = 0, band's inside on radius d / 2.
// The screw housing sits on +X.

HOSE_CLIP_W       = 13;            // band width. NOT measured
HOSE_CLIP_T       = 0.8;           // band thickness. NOT measured
HOSE_CLIP_HOUSING = [18, 15, 10];  // along the band, across (z), height above the band. NOT measured

module hose_clip(d, w = HOSE_CLIP_W, t = HOSE_CLIP_T) {
    color("silver") {
        translate([0, 0, -w / 2]) difference() {
            cylinder(r = d / 2 + t, h = w);
            translate([0, 0, -1]) cylinder(r = d / 2, h = w + 2);
        }
        h = HOSE_CLIP_HOUSING;
        translate([d / 2 + t, -h.x / 2, -h.y / 2]) cube([h.z, h.x, h.y]);
    }
}
