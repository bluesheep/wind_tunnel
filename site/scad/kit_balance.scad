// Site picture only: balance case with its electronics, in its own world frame.
MATERIAL = "PLA";
include <../../parts/balance_case/common.scad>
$fa = 2; $fs = 0.8;
body(); cover(); plunger(); vitamins();
