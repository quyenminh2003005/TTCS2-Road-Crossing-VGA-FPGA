# Non-project batch build. Useful on older Vivado versions.
set root [file normalize [file dirname [info script]]]
set out [file join $root results]
file mkdir $out
foreach f [glob [file join $root src *.v]] {read_verilog [list $f]}
read_xdc [list [file join $root constraints arty_a7.xdc]]
synth_design -top top -part xc7a35ticsg324-1L
opt_design
place_design
route_design
report_timing_summary -file [file join $out timing.rpt]
report_utilization -file [file join $out utilization.rpt]
report_drc -file [file join $out drc.rpt]
write_bitstream -force [file join $out RoadCrossing.bit]
