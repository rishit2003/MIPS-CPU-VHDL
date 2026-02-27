library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_unsigned.all;
use IEEE.numeric_std.all;

entity regfile is
port( 
	din_in : in std_logic_vector(3 downto 0);
	reset : in std_logic;
	clk : in std_logic;
	write : in std_logic;
	read_a_in : in std_logic_vector(1 downto 0);
	read_b_in : in std_logic_vector(1 downto 0);
	write_address_in : in std_logic_vector(1 downto 0);
	out_a_out : out std_logic_vector(3 downto 0);
	out_b_out : out std_logic_vector(3 downto 0));
end regfile ;

architecture arch of regfile is
	type reg_array is array (0 to 31) of std_logic_vector(31 downto 0);
	signal reg : reg_array; -- reg storage
	signal din, out_a, out_b : std_logic_vector(31 downto 0);
	signal read_a, read_b, write_address : std_logic_vector(4 downto 0);
begin

	din(3 downto 0) <= din_in(3) & din_in(2) & din_in(1) & din_in(0);
	din(31 downto 4) <= (others => '0');
	
	read_a(1 downto 0) <= read_a_in(1) & read_a_in(0);
	read_a(4 downto 2) <= (others=>'0');

	read_b(1 downto 0) <= read_b_in(1) & read_b_in(0);
	read_b(4 downto 2) <= (others=>'0');

	write_address(1 downto 0) <= write_address_in(1) & write_address_in(0);
	write_address(4 downto 2) <= (others => '0');

	out_a_out(3 downto 0) <= out_a(3) & out_a(2) & out_a(1) & out_a(0);

	out_b_out(3 downto 0) <= out_b(3) & out_b(2) & out_b(1) & out_b(0);

	process(clk, write, reset)
	begin
		if reset = '1' then
			-- reset reg
			for index in reg'range loop
				reg(index) <= (others => '0');
			end loop;
		elsif clk'event and clk = '1' then	-- rising clock edge 
			if write='1' then
				reg(to_integer(unsigned(write_address))) <= din;
			end if;
		end if;
	end process;

	-- read output
	out_a <= reg(to_integer(unsigned(read_a)));
	out_b <= reg(to_integer(unsigned(read_b)));

end arch;
