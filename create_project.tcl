# Run from Vivado Tcl Console: source C:/path/to/RoadCrossing/create_project.tcl
set root [file normalize [file dirname [info script]]]
set build [file join $root build]
set project_file [file join $build RoadCrossing.xpr]
if {[file exists $project_file]} {
    open_project $project_file
} else {
    set parts [get_parts -quiet xc7a35ticsg324-1L]
    if {[llength $parts] != 1} { error "Arty A7-35T part unavailable. Install Artix-7 device support." }
    create_project RoadCrossing $build -part [lindex $parts 0]
    add_files -norecurse [glob [file join $root src *.v]]
    add_files -fileset constrs_1 -norecurse [list [file join $root constraints arty_a7.xdc]]
    add_files -fileset sim_1 -norecurse [glob [file join $root sim *.v]]
    set_property top top [get_filesets sources_1]
    set_property top tb_game [get_filesets sim_1]
    update_compile_order -fileset sources_1
    update_compile_order -fileset sim_1
}
