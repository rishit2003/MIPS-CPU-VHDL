add wave clk
add wave reset
add wave data_write
add wave address
add wave d_in
add wave d_out

force reset '1'
force clk '0'
force data_write '1'
force address "00001"
force d_in X"8FFF7777"
run 5

force reset '0'
run 5

force clk '1'
run 5

force data_write '0'
force clk '0'
force address "00001"
force d_in X"FFFFFFFF"
run 5

force clk '1'
run 5

force data_write '1'
force clk '0'
run 5

force clk '1'
run 5


