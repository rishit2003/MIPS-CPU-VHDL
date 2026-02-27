library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_signed.all;

entity alu is
port(
	x_in, y_in : in std_logic_vector(3 downto 0); -- two input operands

	add_sub : in std_logic ; -- 0 = add , 1 = sub
	
	logic_func : in std_logic_vector(1 downto 0 ) ; -- 00 = AND,-- 01 = OR , 10 = XOR , 11 = NOR
	
	func : in std_logic_vector(1 downto 0 ) ; -- 00 = lui, 01 = setless , 10 = arith , 11 = logic

	output_out : out std_logic_vector(3 downto 0) ;

	overflow : out std_logic ;

	zero : out std_logic);
end alu ;

architecture arch of alu is
	
	signal x, y, output, add_sub_res, logic_res : std_logic_vector(31 downto 0);



begin

	-- assign port inputs to internal signals x and y
	x(3 downto 0) <= x_in(3) & x_in(2) & x_in(1) & x_in(0);
	y(3 downto 0) <= y_in(3) & y_in(2) & y_in(1) & y_in(0);
	x(31 downto 4) <= (others => '0');
	y(31 downto 4) <= (others => '0');

	output_out(3 downto 0) <= output(3 downto 0);

	-- add/sub
	add_sub_process : process(x,y,add_sub)
	begin
		if add_sub = '0' then
			add_sub_res <= x + y;
		else
			add_sub_res <= x - y;
		end if;
	end process;

	-- logic func
	logic_func_process : process(x,y, logic_func)
	begin
		case (logic_func) is
			when "00" => logic_res <= x and y;
			when "01" => logic_res <= x or y;
			when "10" => logic_res <= x xor y;
			when others => logic_res <= x nor y;
		end case;
	end process;

	-- multiplexer
	multiplexer_process : process(y, add_sub_res, logic_res, func)
	begin
		case (func) is
			when "00" => output <= y;
			when "01" => output <= (31 downto 1 => '0') & add_sub_res(3);
			when "10" => output <= add_sub_res;
			when others => output <= logic_res;
		end case;
	end process;

	-- zero
	zero_process : process(add_sub_res)
	begin
		if (add_sub_res = (add_sub_res'range => '0')) then
			zero <= '1';
		else
			zero <= '0';
		end if;
	end process;

	-- overflow
	overflow_process : process(add_sub_res, add_sub)
	begin
		if add_sub = '0' then
			overflow <= (x(3) and y(3) and not add_sub_res(3)) or (not x(3) and not y(3) and add_sub_res(3));
		else
			overflow <= (x(3) and not y(3) and not add_sub_res(3)) or (not x(3) and y(3) and add_sub_res(3));
		end if;
	end process;

end arch;
