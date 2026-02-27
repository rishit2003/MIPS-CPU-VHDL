add wave pc_in
add wave clk
add wave reset
add wave pc_out

force pc_in X"00000000"
force reset '1'
force clk '0'
run 2

force reset '0'
force clk '1'
run 2

force clk '0'
force pc_in X"10000001"
run 2

force clk '1'
run 2

force reset '1'
run 2
