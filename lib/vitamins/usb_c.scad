// lib/vitamins/usb_c.scad — USB-C cable plug, for openings and clash checks.
// SOURCE:  Typical overmold sizes, NOT from a drawing. Measure your cable and fix them here.
//
// Origin: centre of the plug's mating face (where it meets the receptacle). The cable
// runs along -X; the overmold's width is along Y, its thickness along Z.

USBC_PLUG   = [12.5, 7.0];   // overmold width, thickness
USBC_PLUG_L = 25;            // overmold + strain relief length, for clash checks
USBC_TONGUE = 6.5;           // metal shell that goes into the receptacle (along +X)

module usbc_plug(l = USBC_PLUG_L) {
    color("#222")
        translate([-l, -USBC_PLUG.x / 2, -USBC_PLUG.y / 2]) cube([l, USBC_PLUG.x, USBC_PLUG.y]);
}
