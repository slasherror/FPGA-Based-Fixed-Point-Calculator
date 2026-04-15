# Run in Vivado Tcl Console:
#   source {C:/Users/SURFACE  4/Final_project/fix_project.tcl}

set projdir [get_property DIRECTORY [current_project]]
set s [file join $projdir "Final_project.srcs"]

# Remove any existing broken references
catch {remove_files [get_files -of_objects [get_filesets sources_1]]}
catch {remove_files [get_files -of_objects [get_filesets constrs_1]]}
catch {remove_files [get_files -of_objects [get_filesets sim_1]]}

# Add ALL design sources in one call using [list] (handles spaces)
add_files -fileset sources_1 [list \
    [file join $s "sources_1" "new" "top_module.v"] \
    [file join $s "sources_1" "new" "fixed_point_alu.v"] \
    [file join $s "sources_1" "new" "fsm_controller.v"] \
    [file join $s "sources_1" "new" "debouncer.v"] \
    [file join $s "sources_1" "new" "display_converter.v"] \
    [file join $s "sources_1" "new" "seven_seg_controller.v"] \
    [file join $s "sources_1" "new" "full_adder.v"] \
    [file join $s "sources_1" "new" "ripple_carry_adder.v"] \
    [file join $s "sources_1" "new" "array_multiplier.v"] \
    [file join $s "sources_1" "new" "restoring_divider.v"] \
]

# Add constraint
add_files -fileset constrs_1 [list [file join $s "constrs_1" "new" "basys3_constraints.xdc"]]

# Add simulation source
add_files -fileset sim_1 [list [file join $s "sim_1" "new" "tb_top_module.v"]]

# Set top modules
set_property top top_module [current_fileset]
set_property top tb_top_module [get_filesets sim_1]

puts "DONE - sources added. Run synthesis now."
