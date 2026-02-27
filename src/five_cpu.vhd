library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity five_cpu is
port(
	reset : in std_logic;
	clk : in std_logic); -- intentional that there are no output ports (for simplicity)
end five_cpu;

architecture rtl of five_cpu is

component cpu is
port(
	reset : in std_logic;
	clk : in std_logic;
	rs_out, rt_out : out std_logic_vector(3 downto 0);
	pc_out : out std_logic_vector(3 downto 0);
	overflow, zero : out std_logic);
end component;

-- declare internal signals used in the component
-- port map statements

signal rs_out0, rs_out1, rs_out2, rs_out3, rs_out4 : std_logic_vector(3 downto 0);
signal rt_out0, rt_out1, rt_out2, rt_out3, rt_out4 : std_logic_vector(3 downto 0);
signal pc_out0, pc_out1, pc_out2, pc_out3, pc_out4 : std_logic_vector(3 downto 0);
signal overflow0, overflow1, overflow2, overflow3, overflow4 : std_logic;
signal zero0, zero1, zero2, zero3, zero4 : std_logic;

for MICK0, MICK1, MICK2, MICK3, MICK4 : cpu use entity WORK.cpu(arch);

attribute DONT_TOUCH : string;
attribute DONT_TOUCH of MICK0 : label is "TRUE";
attribute DONT_TOUCH of MICK1 : label is "TRUE";
attribute DONT_TOUCH of MICK2 : label is "TRUE";
attribute DONT_TOUCH of MICK3 : label is "TRUE";
attribute DONT_TOUCH of MICK4 : label is "TRUE";

--the DONT_TOUCH attribute is needed for all the instances
--of the ’cpu’ component, otherwise during implementation the
--optimizer does some "decloning" of all into a single instance
--and the implemented design consists of only 1 CPU with the
--resource utilization the same as that of just the
--original single CPU design

begin

-- component instantiation

	MICK0: cpu port map(reset => reset, clk => clk, rs_out => rs_out0,
		rt_out => rt_out0, pc_out => pc_out0, overflow => overflow0, zero => zero0);

	MICK1: cpu port map(reset => reset, clk => clk, rs_out => rs_out1,
		rt_out => rt_out1, pc_out => pc_out1, overflow => overflow1, zero => zero1);

	MICK2: cpu port map(reset => reset, clk => clk, rs_out => rs_out2,
		rt_out => rt_out2, pc_out => pc_out2, overflow => overflow2, zero => zero2);

	MICK3: cpu port map(reset => reset, clk => clk, rs_out => rs_out3,
		rt_out => rt_out3, pc_out => pc_out3, overflow => overflow3, zero => zero3);

	MICK4: cpu port map(reset => reset, clk => clk, rs_out => rs_out4,
		rt_out => rt_out4, pc_out => pc_out4, overflow => overflow4, zero => zero4);


end rtl;
