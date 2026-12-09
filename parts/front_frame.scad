/*
 * Copyright (c) 2026 Patrick Charon
 * Licensed under CERN-OHL-P <https://cern-ohl.web.cern.ch/>
*/

$fn = 32;

chassis_width = 80;
chassis_thickness = 5;
chassis_length = 85;

arches_depth = 15;
direction_arm_width = 10;
arches_length = (chassis_length - direction_arm_width - chassis_thickness) / 2 - arches_depth;

chassis_mount_height = 10;
chassis_mount_thickness = 2.5;
chassis_mount_length = 25;
chassis_mount_offset = 10;

spine_width = 17;
spine_height = 15;
spine_wall_thickness = 2;
spine_chamfer = 5;
spine_front_hole = 18;
spine_rear_hole = 34;
spine_center_hole = 24;
spine_servo_length = 7;
spine_servo_height = 15;

spine_servo_brace_length = 12;
spine_servo_brace_height = 5;

rack_gutter_length = 12;
rack_gutter_depth = 6.5;
rack_gutter_front_slope = 9;
rack_gutter_rear_slope = 4;
rack_gutter_offset = 10;

screw_holes_diameter = 4.5;
screw_holes_y_offset = 7.5;
screw_holes_x_offset = 10;

mount_screw_holes_spacing = 10;
mount_screw_holes_offset = 5;

module _quarter_frame() {
    polygon([
        [0, 0],
        [0, chassis_width / 2],
        [direction_arm_width / 2, chassis_width / 2],
        [direction_arm_width / 2, chassis_width / 2 - arches_depth],
        [direction_arm_width / 2 + arches_length,
            chassis_width / 2 - arches_depth],
        [direction_arm_width / 2 + arches_length + arches_depth,
            chassis_width / 2],
        [direction_arm_width / 2 + arches_length + arches_depth, 0]
    ]);
}

module _frame_cuts() {
    linear_extrude(chassis_thickness)
    polygon([
        [-direction_arm_width / 2 - arches_length, spine_width / 2],
        [-direction_arm_width / 2 - arches_length,
            chassis_width / 2 - arches_depth - sqrt(2) * chassis_thickness],
        [-direction_arm_width / 2 - arches_length - arches_depth,
            chassis_width / 2 - sqrt(2) * chassis_thickness],
        [-direction_arm_width / 2 - arches_length - arches_depth,
            spine_width / 2]
    ]);

    linear_extrude(chassis_thickness)
    polygon([
        [direction_arm_width / 2 + arches_length, spine_width / 2],
        [direction_arm_width / 2 + arches_length,
            chassis_width / 2 - arches_depth - sqrt(2) * chassis_thickness],
        [direction_arm_width / 2 + arches_length + arches_depth - chassis_thickness,
            chassis_width / 2 - (sqrt(2) + 1) * chassis_thickness],
        [direction_arm_width / 2 + arches_length + arches_depth - chassis_thickness,
            spine_width / 2]
    ]);

    translate([
        -(chassis_length - spine_front_hole - chassis_thickness) / 2,
        0,
        chassis_thickness / 2
    ])
    cube([spine_front_hole, spine_width - 2 * spine_wall_thickness, chassis_thickness], center = true);

    translate([
        (chassis_length - spine_rear_hole - chassis_thickness) / 2,
        0,
        chassis_thickness / 2
    ])
    cube([spine_rear_hole, spine_width - 2 * spine_wall_thickness, chassis_thickness], center = true);

    spine_servo_hole = (spine_center_hole - spine_servo_length) / 2;

    translate([
        -(spine_center_hole + spine_wall_thickness) / 2 + chassis_thickness ,
        0,
        chassis_thickness / 2
    ])
    cube([spine_center_hole, spine_width - 2 * spine_wall_thickness, chassis_thickness], center = true);
}

module _chassis_spine() {
    difference() {
        union() {
            cube([chassis_length, spine_width, spine_height], center = true);

            translate([
                -(chassis_length / 2 - spine_front_hole - spine_servo_brace_length + spine_wall_thickness / 2),
                0,
                spine_height - spine_servo_brace_height
            ])
                cube([spine_servo_brace_length, spine_width, spine_servo_brace_height], center = true);
        }

        translate([chassis_length / 2, 0, spine_height / 2])
        rotate([90, 0, 0])
        linear_extrude(spine_width, center = true)
            polygon([
                [0, 0],
                [0, -spine_chamfer],
                [-spine_chamfer, 0]
            ]);

        translate([-chassis_length / 2 + spine_chamfer, 0, spine_height / 2])
        rotate([90, 0, 0])
        linear_extrude(spine_width, center = true)
            polygon([
                [0, 0],
                [-spine_chamfer, 0],
                [-spine_chamfer, -spine_chamfer]
            ]);

        translate([-(chassis_length - spine_front_hole - chassis_thickness) / 2, 0, 0])
        cube(
            [
                spine_front_hole + chassis_thickness,
                spine_width - 2 * spine_wall_thickness,
                spine_height
            ],
            center = true);

        translate([(chassis_length - spine_rear_hole) / 2, 0, 0])
        cube(
            [
                spine_rear_hole,
                spine_width - 2 * spine_wall_thickness,
                spine_height
            ],
            center = true);

        translate([
            -(chassis_length / 2 - spine_front_hole - spine_center_hole + chassis_thickness), 0, 0
        ])
        cube(
            [
                spine_center_hole,
                spine_width - 2 * spine_wall_thickness,
                spine_height * 2
            ],
            center = true);

            translate([
                chassis_length / 2 - rack_gutter_offset - spine_chamfer,
                0,
                spine_height - rack_gutter_depth - 1
            ])
            rotate([90, 0, 0])
            linear_extrude(spine_width, center = true)
            polygon([
                [0, 0],
                [-rack_gutter_rear_slope, -rack_gutter_depth],
                [-rack_gutter_rear_slope - rack_gutter_length, -rack_gutter_depth],
                [-rack_gutter_rear_slope - rack_gutter_length - rack_gutter_front_slope, 0],
            ]);
    }

    translate([
        -(chassis_length / 2 - spine_front_hole - spine_center_hole + chassis_thickness),
        0,
        -(spine_servo_height - chassis_thickness) / 2
    ])
    cube(
        [
            spine_servo_length,
            spine_width - 2 * spine_wall_thickness,
            spine_servo_height
        ],
        center = true);
}

module _screw_holes() {
    translate([0, chassis_width / 2, 0])
        cylinder(d = screw_holes_diameter, h = chassis_thickness);

    translate([
    screw_holes_x_offset,
        chassis_width / 2 - arches_depth - screw_holes_y_offset,
        0
    ])
        cylinder(d = screw_holes_diameter, h = chassis_thickness);

    mirror([1, 0, 0]) {
        translate([
        screw_holes_x_offset,
            chassis_width / 2 - arches_depth - screw_holes_y_offset,
            0
        ])
            cylinder(d = screw_holes_diameter, h = chassis_thickness);
    }
}

module _mount_screw_holes() {
    translate([
        chassis_width / 2 + chassis_mount_offset + chassis_mount_length - mount_screw_holes_offset,
        chassis_width / 2,
        0
    ])
    rotate([90, 0, 0])
        cylinder(d = screw_holes_diameter, h = chassis_mount_thickness);

    translate([
        chassis_width / 2 + chassis_mount_offset + chassis_mount_length - mount_screw_holes_offset - mount_screw_holes_spacing,
        chassis_width / 2,
        0
    ])
    rotate([90, 0, 0])
        cylinder(d = screw_holes_diameter, h = chassis_mount_thickness);
}

module front_frame() {
    difference() {
        union() {
            linear_extrude(chassis_thickness) {
                _quarter_frame();
                mirror([1, 0, 0]) _quarter_frame();

                mirror([0, 1, 0]) {
                    _quarter_frame();
                    mirror([1, 0, 0]) _quarter_frame();
                }

            }

            hull() {
                translate([-chassis_length / 2 + chassis_thickness / 2,
                    chassis_width / 2 - chassis_thickness, 0 ])
                rotate([0, 0, 90])
                intersection() {
                    cube(chassis_thickness);
                    cylinder(r=chassis_thickness, h=chassis_thickness);
                }

                translate([-chassis_length / 2 + chassis_thickness / 2,
                    -chassis_width / 2 + chassis_thickness, 0 ])
                rotate([0, 0, 180])
                intersection() {
                    cube(chassis_thickness);
                    cylinder(r=chassis_thickness, h=chassis_thickness);
                }
            }

            translate([0, chassis_width / 2, 0])
                cylinder(d = direction_arm_width, h = chassis_thickness);

            translate([0, -chassis_width / 2, 0])
                cylinder(d = direction_arm_width, h = chassis_thickness);

                translate([chassis_length / 2 - chassis_thickness / 2, -chassis_width / 2, 0])
                    cube([chassis_mount_offset, chassis_width, chassis_mount_height]);

                translate([
                    (chassis_length + chassis_mount_length + chassis_thickness + chassis_mount_offset) / 2,
                    (chassis_width - chassis_mount_thickness) / 2,
                    chassis_mount_height / 2
                ])
                    cube([chassis_mount_length, chassis_mount_thickness, chassis_mount_height], center= true);

                translate([
                    (chassis_length + chassis_mount_length + chassis_thickness + chassis_mount_offset) / 2,
                    -(chassis_width - chassis_mount_thickness) / 2,
                    chassis_mount_height / 2
                ])
                    cube([chassis_mount_length, chassis_mount_thickness, chassis_mount_height], center= true);

                translate([-chassis_thickness / 2, 0, chassis_thickness + spine_height / 2])
                    _chassis_spine();
        }

        _frame_cuts();

        mirror([0, 1, 0])
            _frame_cuts();

        _screw_holes();

        mirror([0, 1, 0])
            _screw_holes();

        translate([0, 0, chassis_mount_height / 2])
            _mount_screw_holes();

        mirror([0, 1, 0])
        translate([0, 0, chassis_mount_height / 2])
            _mount_screw_holes();
    }
}

front_frame();
