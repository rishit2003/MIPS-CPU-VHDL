add wave rt
add wave rs
add wave pc
add wave target_address
add wave branch_type
add wave pc_sel
add wave next_pc
add wave ext_offset
add wave branch_target

force pc X"00000000"
force branch_type "00"
force pc_sel "00"
run 5

force rs X"00000005"
force rt X"00000005"
force pc X"00000010"
force target_address X"00008000"
force branch_type "01"
force pc_sel "00"
run 5

force rs X"00000005"
force rt X"00000006"
force pc X"00000020"
force target_address X"00008000"
force branch_type "10"
force pc_sel "00"
run 5

force rs X"FFFFFFFF"
force rt X"00000000"
force pc X"00000030"
force target_address X"00000010"
force branch_type "11"
force pc_sel "00"
run 5

force target_address X"00000020"
force pc_sel "01"
run 5

force rs X"00000050"
force pc_sel "10"
run 5

force rs X"00000000"
force rt X"00000000"
force branch_type "10"
force pc X"00000010"
force pc_sel "00"
run 5
