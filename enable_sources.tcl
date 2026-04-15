# Run this in Vivado Tcl Console:
#   source {C:/Users/SURFACE  4/Final_project/enable_sources.tcl}

# Enable all design source files
foreach f [get_files -of_objects [get_filesets sources_1]] {
    set_property IS_ENABLED 1 $f
    puts "Enabled: $f"
}

# Enable constraint files
foreach f [get_files -of_objects [get_filesets constrs_1]] {
    set_property IS_ENABLED 1 $f
    puts "Enabled: $f"
}

# Enable simulation source files
foreach f [get_files -of_objects [get_filesets sim_1]] {
    set_property IS_ENABLED 1 $f
    puts "Enabled: $f"
}

# Set top modules
set_property top top_module [current_fileset]
set_property top tb_top_module [get_filesets sim_1]

# Refresh compile order
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "All files enabled and compile order updated!"
