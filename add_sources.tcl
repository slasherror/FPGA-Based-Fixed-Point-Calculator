# Run this in Vivado Tcl Console after opening the project
# Source > Tcl Console tab at the bottom, then paste: source add_sources.tcl

# Add design source files
add_files -fileset sources_1 -norecurse {
    C:/Users/SURFACE\ \ 4/Final_project/Final_project.srcs/sources_1/new/top_module.v
    C:/Users/SURFACE\ \ 4/Final_project/Final_project.srcs/sources_1/new/fixed_point_alu.v
    C:/Users/SURFACE\ \ 4/Final_project/Final_project.srcs/sources_1/new/fsm_controller.v
    C:/Users/SURFACE\ \ 4/Final_project/Final_project.srcs/sources_1/new/debouncer.v
    C:/Users/SURFACE\ \ 4/Final_project/Final_project.srcs/sources_1/new/display_converter.v
    C:/Users/SURFACE\ \ 4/Final_project/Final_project.srcs/sources_1/new/seven_seg_controller.v
}

# Set top module
set_property top top_module [current_fileset]

# Add constraint file
add_files -fileset constrs_1 -norecurse {
    C:/Users/SURFACE\ \ 4/Final_project/Final_project.srcs/constrs_1/new/basys3_constraints.xdc
}

# Add simulation source
add_files -fileset sim_1 -norecurse {
    C:/Users/SURFACE\ \ 4/Final_project/Final_project.srcs/sim_1/new/tb_top_module.v
}
set_property top tb_top_module [get_filesets sim_1]

# Save project
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "All sources added successfully!"
