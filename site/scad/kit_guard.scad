// Site picture only: both guard halves and the hose clip. z = 0 is the spigot's end face.
MATERIAL = "PETG";
include <../../parts/fan_grille/common.scad>
$fa = 2; $fs = 0.8;
grille_half(); rotate([0, 0, 180]) grille_half(); grille_clip();
