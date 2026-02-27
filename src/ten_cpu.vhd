library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ten_cpu is
port(
	reset : in std_logic;
	clk : in std_logic); -- intentional that there are no output ports (for simplicity)
end ten_cpu;

architecture rtl of ten_cpu is

component five_cpu is
port(
	reset : in std_logic;
	clk : in std_logic);
end component;

-- declare internal signals used in the component
-- port map statements

for MICK0, MICK1 : five_cpu use entity WORK.five_cpu(rtl);

attribute DONT_TOUCH : string;
attribute DONT_TOUCH of MICK0 : label is "TRUE";
attribute DONT_TOUCH of MICK1 : label is "TRUE";

--the DONT_TOUCH attribute is needed for all the instances
--of the ’cpu’ component, otherwise during implementation the
--optimizer does some "decloning" of all into a single instance
--and the implemented design consists of only 1 CPU with the
--resource utilization the same as that of just the
--original single CPU design

begin

-- component instantiation

	MICK0: five_cpu port map(reset => reset, clk => clk);

	MICK1: five_cpu port map(reset => reset, clk => clk);


end rtl;
