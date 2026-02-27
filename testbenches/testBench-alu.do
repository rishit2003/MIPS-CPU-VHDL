add wave x
add wave y
add wave add_sub
add wave add_sub_res
add wave logic_func
add wave logic_res
add wave func
add wave overflow
add wave zero
add wave output

force x "10000000000000000000000000000000"
force y "10000000000000000000000000000000"
force add_sub '0'
force logic_func "00"
force func "00"
run 2

force logic_func "01"
force func "01"
run 2

force add_sub '1'
force logic_func "10"
force func "11"
run 2

force logic_func "11"
run 2

force x "01111111111111111111111111111111"
force y "00111111111111111111111111111111"
force add_sub '0'
force logic_func "00"
force func "00"
run 2

force logic_func "01"
force func "01"
run 2

force logic_func "10"
force func "10"
run 2

force logic_func "11"
run 2

force add_sub '1'
force logic_func "10"
force func "11"
run 2

