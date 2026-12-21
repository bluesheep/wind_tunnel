// Site picture only: holster + closed case + plug, in the airspeed mount's world frame.
MATERIAL = "PLA";
include <../../parts/airspeed_case/common.scad>
$fa = 2; $fs = 0.8;
mount();
multmatrix(CASE_M) { base(); lid(); vitamins(); usb_plug(); }
