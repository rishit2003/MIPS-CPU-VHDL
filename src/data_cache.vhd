library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity data_cache is
port(
	clk        : in  std_logic;
        reset      : in  std_logic;
        data_write : in  std_logic;
        address    : in  std_logic_vector(4 downto 0);
        d_in       : in  std_logic_vector(31 downto 0);
        d_out      : out std_logic_vector(31 downto 0));
end data_cache;

architecture arch of data_cache is
	type data_cache_array is array (0 to 31) of std_logic_vector(31 downto 0);
	signal memory : data_cache_array;
begin
	process(clk, reset)
	begin
		if reset = '1' then
			memory <= (others => (others => '0'));
		elsif clk'event and clk = '1' then
			if data_write = '1' then
				memory(to_integer(unsigned(address))) <= d_in;
			end if;
		end if;
	end process;

	d_out <= memory(to_integer(unsigned(address))); -- Output read	

end arch;
