process(address)
    begin
        case address is
            when "00000" => 
                instruction <= "00100000000000010000000000000100"; -- addi r1, r0, 4
            when "00001" => 
                instruction <= "00100000000000100000000000000000"; -- addi r2, r0, 0
            when "00010" => 
		instruction <= "00100000010000100000000000000001"; -- addi r2, r2, 1
	    when "00011" => 
                instruction <= "00010000010000010000000000000011"; -- beq r1, r2, THERE
            when "00100" => 
                instruction <= "00001000000000000000000000000010"; -- jump 00010
            when "00101" => 
		instruction <= "00000000000000000000000000000000"; -- don’t care
            when "00110" => 
                instruction <= "00000000010000010001000000100010"; -- sub r2, r2, r1
            when "00111" => 
                instruction <= "00000000010000110001000000100100"; -- and r2, r2, r3
            when "01000" => 
                instruction <= "00000000010000010001000000100101"; -- or r2, r2, r1
            when "01001" => 
                instruction <= "00000000010000010001000000101010"; -- slt r2, r2, r1
            when others => 
                instruction <= (others => '0');  -- zeros
        end case;
    end process;
