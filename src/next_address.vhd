library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_signed.all;
use IEEE.numeric_std.all;


entity next_address is
port(
	rt, rs : in std_logic_vector(31 downto 0); -- two register inputs 
	pc : in std_logic_vector(31 downto 0);
	target_address : in std_logic_vector(25 downto 0);
	branch_type : in std_logic_vector(1 downto 0);
	pc_sel : in std_logic_vector(1 downto 0);
	next_pc : out std_logic_vector(31 downto 0));
end next_address;

architecture arch of next_address is
	signal branch_target  : std_logic_vector(31 downto 0);  -- Signal for branch result
	signal ext_offset     : signed(31 downto 0);            -- Sign-extended branch offset
begin 

	ext_offset <= resize(signed(target_address(15 downto 0)), 32);

	-- PC selection
	with pc_sel select 
	next_pc <= std_logic_vector(unsigned(branch_target) + 1) when "00",  -- Increment branch_target (PC + 1 normally)
		   "000000" & target_address                when "01",     -- Jump instruction
		   rs                                       when "10",     -- Jump register
		   (others => '0')                          when others;   -- Default case (all zeros)
	-- Branch
	process(pc, branch_type, rs, rt, ext_offset)
	begin 
		branch_target <= pc;  -- Default

		if branch_type = "00" then 
		    branch_target <= pc;  -- No branch
		elsif branch_type = "01" then  -- beq
		    if (rs = rt) then 
			branch_target <= std_logic_vector(signed(pc) + ext_offset);
		    else
			branch_target <= pc;
		    end if;
		elsif branch_type = "10" then  -- bne
		    if (rs /= rt) then 
			branch_target <= std_logic_vector(signed(pc) + ext_offset);
		    else
			branch_target <= pc;
		    end if;
		elsif branch_type = "11" then  -- bltz
		    if (signed(rs) < 0) then 
			branch_target <= std_logic_vector(signed(pc) + ext_offset);
		    else
			branch_target <= pc;
		    end if;
		else 
		    branch_target <= pc;
		end if;
	end process; 

end arch;
