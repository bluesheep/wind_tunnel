// lib/shapes.scad — basic printable solids.
// Requires lib/printer.scad (included by lib/all.scad).

// Rectangle with rounded corners, corner at origin (or centred).
module rrect2d(size, r = 0, center = false) {
    translate(center ? [-size.x / 2, -size.y / 2] : [0, 0])
        if (r > 0)
            translate([r, r]) offset(r = r) square([size.x - 2 * r, size.y - 2 * r]);
        else
            square([size.x, size.y]);
}

// Box from z=0 to size.z.
//   r      vertical edge radius
//   bottom bottom-edge chamfer (defaults to FOOT_CHAMFER, cancels elephant's foot)
//   top    top-edge chamfer
module rbox(size, r = 0, bottom = FOOT_CHAMFER, top = 0, center = false) {
    module slice(z, inset) {
        translate([inset, inset, z])
            linear_extrude(height = EPS)
                rrect2d([size.x - 2 * inset, size.y - 2 * inset], max(r - inset, 0));
    }
    translate(center ? [-size.x / 2, -size.y / 2, 0] : [0, 0, 0])
        hull() {
            slice(0, bottom);
            slice(bottom, 0);
            slice(size.z - top - EPS, 0);
            slice(size.z - EPS, top);
        }
}

// Apply a 4x4 placement matrix (as used with multmatrix) to a point.
function m_apply(m, p) = let(r = m * [p.x, p.y, p.z, 1]) [r[0], r[1], r[2]];

// 4x4 placement matrices, to build placements that m_apply() can also use.
function m_tr(v) = [[1, 0, 0, v.x], [0, 1, 0, v.y], [0, 0, 1, v.z], [0, 0, 0, 1]];
function m_rx(a) = [[1, 0, 0, 0], [0, cos(a), -sin(a), 0], [0, sin(a), cos(a), 0], [0, 0, 0, 1]];

// Engraved label cutter: place on a top face (z = 0 is the face), cuts depth down.
module label(txt, size = 4, depth = 0.4, halign = "center") {
    translate([0, 0, -depth])
        linear_extrude(height = depth + EPS)
            text(txt, size = size, halign = halign, valign = "baseline",
                 font = "Liberation Sans:style=Bold");
}

// Elephant's-foot relief for a part whose bed face is not a plain box: insets the first
// two layers of the children's footprint by c and c/2 (a stepped chamfer).
// Use on the part in print orientation, sitting on z = 0.
module foot_relief(c = FOOT_CHAMFER, layer = LAYER_H, big = 1000) {
    difference() {
        children();
        for (i = [0, 1])
            translate([0, 0, i == 0 ? -1 : layer])
                linear_extrude(i == 0 ? 1 + layer + EPS : layer)
                    difference() {
                        square(big, center = true);
                        offset(delta = -c * (2 - i) / 2)
                            projection(cut = true) translate([0, 0, -layer / 2]) children();
                    }
    }
}

// Copies of the children along direction v, from 0 to l in steps: the space a part sweeps
// through on a straight insertion path. For clash checks only (assemblies, never printed).
module sweep(v, l, step = 1) {
    for (d = [0 : step : l]) translate(v * d) children();
}
