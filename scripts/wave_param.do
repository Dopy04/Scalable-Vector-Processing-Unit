onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -radix unsigned /tb_adder_param/a8
add wave -noupdate -radix unsigned /tb_adder_param/b8
add wave -noupdate -radix unsigned /tb_adder_param/y8
add wave -noupdate -radix unsigned /tb_adder_param/a16
add wave -noupdate -radix unsigned /tb_adder_param/b16
add wave -noupdate -radix unsigned /tb_adder_param/y16
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0} {{Cursor 2} {20 ps} 0}
quietly wave cursor active 2
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {9463 ps} {10029 ps}
