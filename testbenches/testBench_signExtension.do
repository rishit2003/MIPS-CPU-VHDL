add wave imm
add wave func
add wave ext_imm

force imm X"FFFF"
force func "00"
run 2

force func "01"
run 2

force imm X"7FFF"
force func "10"
run 2

force func "11"
run 2
