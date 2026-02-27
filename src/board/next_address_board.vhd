library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


entity next_address is
port(
	rt_in, rs_in : in std_logic_vector(1 downto 0);
	pc_in : in std_logic_vector(2 downto 0);
	target_address_in : in std_logic_vector(2 downto 0);
	branch_type : in std_logic_vector(1 downto 0);
	pc_sel : in std_logic_vector(1 downto 0);
	next_pc_out : out std_logic_vector(2 downto 0));
end next_address ;

architecture arch of next_address is
	signal full_pc : std_logic_vector(31 downto 0);
    	signal full_target_address : std_logic_vector(25 downto 0);
	signal branch_target  : std_logic_vector(31 downto 0);  -- Signal for branch result
	signal ext_offset     : signed(31 downto 0);            -- Sign-extended branch offset
	signal inc_val        : std_logic_vector(31 downto 0);
begin 
	
	full_pc <= (31 downto 3 => '0') & pc_in;
	full_target_address <= (25 downto 3 => '0') & target_address_in;
	ext_offset <= resize(signed(full_target_address(2 downto 0)), 32);

	-- Branch
	process(full_pc, branch_type, rs_in, rt_in, ext_offset)
	begin 
		branch_target <= full_pc;  -- Default

		if branch_type = "00" then 
		    branch_target <= full_pc;  -- No branch
		elsif branch_type = "01" then  -- beq
		    if (rs_in = rt_in) then
			branch_target <= std_logic_vector(signed(full_pc) + ext_offset);
		    else
			branch_target <= full_pc;
		    end if;
		elsif branch_type = "10" then  -- bne
		    if (rs_in /= rt_in) then 
			branch_target <= std_logic_vector(signed(full_pc) + ext_offset);
		    else
			branch_target <= full_pc;
		    end if;
		elsif branch_type = "11" then  -- bltz
		    if (signed(rs_in) < 0) then 
			branch_target <= std_logic_vector(signed(full_pc) + ext_offset);
		    else
			branch_target <= full_pc;
		    end if;
		else 
		    branch_target <= full_pc;
		end if;
	end process; 

	process(pc_sel, branch_target)
	begin
		if pc_sel = "00" then
		    inc_val <= std_logic_vector(unsigned(branch_target) + 1);
		else
		    inc_val <= branch_target;
		end if;
	end process;

	-- PC selection
	with pc_sel select 
	next_pc_out <= inc_val(2 downto 0) when "00",  -- Increment branch_target (PC + 1 normally)
		   target_address_in	when "01",     -- Jump instruction
		   "0" & rs_in		when "10",     -- Jump register
		   (others => '0')	when others;   -- Default case (all zeros)

end arch;
