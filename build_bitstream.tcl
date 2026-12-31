set root [file normalize [file dirname [info script]]]
source [file join $root create_project.tcl]
set_property STEPS.WRITE_BITSTREAM.ARGS.BIN_FILE false [get_runs impl_1]
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
set status [get_property STATUS [get_runs impl_1]]
puts "IMPLEMENTATION STATUS: $status"
if {![string match {*Complete*} $status]} {error "Implementation failed"}
open_run impl_1
file mkdir [file join $root results]
report_timing_summary -file [file join $root results timing.rpt]
report_utilization -file [file join $root results utilization.rpt]
file copy -force [file join $root build RoadCrossing.runs impl_1 top.bit] [file join $root results RoadCrossing.bit]
puts "BITSTREAM: [file join $root results RoadCrossing.bit]"
