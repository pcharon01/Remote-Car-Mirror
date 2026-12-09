/*
 * Copyright (c) 2026 Patrick Charon
 * Licensed under CERN-OHL-P <https://cern-ohl.web.cern.ch/>
*/

$fn = 64;

use <parts/center_frame.scad>
use <parts/rear_frame.scad>
use <parts/front_frame.scad>

translate([0, 0, 2.5])
    center_frame();

translate([113, 0, 0])
    rear_frame();

translate([-100.25, 0, 0])
    front_frame();
