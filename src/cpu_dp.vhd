library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity cpu is
    port (
        clk : in  std_logic;
        reset : in  std_logic;
        rs_out, rt_out : out std_logic_vector(3 downto 0);
        pc_out : out std_logic_vector(3 downto 0);
	zero : out std_logic;        
	overflow : out std_logic);
end cpu;

architecture arch of cpu is
	component pc
		port(
			pc_in : in  std_logic_vector(31 downto 0);
			clk : in  std_logic;
			reset : in  std_logic;
			pc_out : out std_logic_vector(31 downto 0));
		end component;

	component next_address
		port(
			rt, rs : in std_logic_vector(31 downto 0); -- two register inputs 
			pc : in std_logic_vector(31 downto 0);
			target_address : in std_logic_vector(25 downto 0);
			branch_type : in std_logic_vector(1 downto 0);
			pc_sel : in std_logic_vector(1 downto 0);
			next_pc : out std_logic_vector(31 downto 0));
	end component;

	component instruction_cache
		port(
			address : in std_logic_vector(4 downto 0);
			instruction : out std_logic_vector(31 downto 0));
	end component;

	component sign_extension
		port(
			imm : in  std_logic_vector(15 downto 0);  -- Immediate value
			func : in  std_logic_vector(1 downto 0);   -- function control
			ext_imm : out std_logic_vector(31 downto 0));
	end component;

	component regfile
		port( 
			din : in std_logic_vector(31 downto 0);
			reset : in std_logic;
			clk : in std_logic;
			write : in std_logic;
			read_a : in std_logic_vector(4 downto 0);
			read_b : in std_logic_vector(4 downto 0);
			write_address : in std_logic_vector(4 downto 0);
			out_a : out std_logic_vector(31 downto 0);
			out_b : out std_logic_vector(31 downto 0));
	end component;

	component alu
		port(
			x, y : in std_logic_vector(31 downto 0);	-- two input operands
			add_sub : in std_logic ;	-- 0 = add , 1 = sub
			logic_func : in std_logic_vector(1 downto 0 ) ;	-- 00 = AND, 01 = OR , 10 = XOR , 11 = NOR
			func : in std_logic_vector(1 downto 0 ) ;	-- 00 = lui, 01 = setless , 10 = arith , 11 = logic
			output : out std_logic_vector(31 downto 0) ;
			overflow : out std_logic ;
			zero : out std_logic);
	end component;

	component data_cache
		port(
			clk : in  std_logic;
			reset : in  std_logic;
			data_write : in  std_logic;
			address : in  std_logic_vector(4 downto 0);
			d_in : in  std_logic_vector(31 downto 0);
			d_out : out std_logic_vector(31 downto 0));
	end component;

	-- Datapath interconnect signals:
	signal pc_na : std_logic_vector(31 downto 0);
	signal next_pc : std_logic_vector(31 downto 0);
	signal pc_instr	: std_logic_vector(4 downto 0);
	signal instr : std_logic_vector(31 downto 0);

	signal imm : std_logic_vector(15 downto 0);
	signal target_address : std_logic_vector(25 downto 0);
	signal sign_ext : std_logic_vector(31 downto 0);

	signal rs : std_logic_vector(4 downto 0);
	signal rt : std_logic_vector(4 downto 0);
	signal rd : std_logic_vector(4 downto 0);
	signal reg_write_addr : std_logic_vector(4 downto 0);
	signal regfile_d_in : std_logic_vector(31 downto 0);

	signal regfile_out_a : std_logic_vector(31 downto 0);
	signal regfile_out_b : std_logic_vector(31 downto 0);

	signal alu_in_x : std_logic_vector(31 downto 0);
	signal alu_in_y : std_logic_vector(31 downto 0);
	signal alu_out : std_logic_vector(31 downto 0);

	signal d_cache_add : std_logic_vector(4 downto 0);
	signal d_cache_out : std_logic_vector(31 downto 0);

	-- Control signals:
	
	-- next_address
	signal pc_sel : std_logic_vector(1 downto 0);
	signal branch_type : std_logic_vector(1 downto 0);

	-- mux
	signal reg_dst : std_logic;
	signal alu_src : std_logic;
	signal reg_in_src : std_logic;

	-- regfile
	signal reg_write : std_logic;

	-- data_cache
	signal data_write : std_logic;

	-- alu & sign_extension	
	signal func : std_logic_vector(1 downto 0);
	signal logic_func: std_logic_vector(1 downto 0);
	signal add_sub : std_logic;
	
	signal ctrl : std_logic_vector(13 downto 0);
	signal func_r_type : std_logic_vector(5 downto 0);
	
	signal op : std_logic_vector(5 downto 0);


begin
	pc_instr <= pc_na(4 downto 0);
	rs <= instr(25 downto 21);
	rt <= instr(20 downto 16);
	rd <= instr(15 downto 11);

	imm <= instr(15 downto 0);
	
	target_address <= instr(25 downto 0);

	-- mux

	with reg_dst select
		reg_write_addr <= rt when '0',
				  rd when others;

	with alu_src select
		alu_in_y <= regfile_out_b when '0',
			    sign_ext when others;

	d_cache_add <= alu_out(4 downto 0); -- D-Cache address

	with reg_in_src select
		regfile_d_in <= d_cache_out when '0',
				alu_out when others;

	--Out
	rs_out <= regfile_out_a(3) & regfile_out_a(2) & regfile_out_a(1) & regfile_out_a(0);
	rt_out <= regfile_out_b(3) & regfile_out_b(2) & regfile_out_b(1) & regfile_out_b(0);
	pc_out <= pc_na(3) & pc_na(2) & pc_na(1) & pc_na(0);

	U1 : next_address port map(
		rt => regfile_out_b,
		rs => regfile_out_a,
		pc => pc_na,
		target_address => target_address,
		branch_type => branch_type,
		pc_sel => pc_sel,
		next_pc => next_pc
	);

	U2 : pc port map(
		pc_in => next_pc,
		clk => clk,
		reset => reset,
		pc_out => pc_na
	);
	
	U3 : instruction_cache port map(
		address => pc_instr,
		instruction => instr
	);
	
	U4 : regfile port map(
		din => regfile_d_in,
		reset => reset,
		clk => clk,
		write => reg_write,
		read_a => rs,
		read_b => rt,
		write_address => reg_write_addr,
		out_a => regfile_out_a,
		out_b => regfile_out_b
	);

	U5 : sign_extension port map(
		imm => imm,
		func => func,
		ext_imm => sign_ext
	);

	U6 : alu port map(
		x => regfile_out_a,
		y => alu_in_y,
		add_sub => add_sub,
		logic_func => logic_func,
		func => func,
		output => alu_out,
		overflow => overflow,
		zero => zero
	);

	U7 : data_cache port map(
		clk => clk,
		reset => reset,
		data_write => data_write,
		address => d_cache_add,
		d_in => regfile_out_b,
		d_out => d_cache_out
	);

	reg_write <= ctrl(13);
	reg_dst <= ctrl(12);
	reg_in_src <= ctrl(11);
	alu_src <= ctrl(10);
	add_sub <= ctrl(9);
	data_write <= ctrl(8);
	logic_func <= ctrl(7 downto 6);
	func <= ctrl(5 downto 4);
	branch_type <= ctrl(3 downto 2);
	pc_sel <= ctrl(1 downto 0);
	
	op <= instr(31 downto 26);
	func_r_type <= instr(5 downto 0);
	
	process(op, func_r_type)
	begin
	
		if op = "000000" then
			case func_r_type is
				when "100000" =>  
					ctrl <= "11100000100000"; --add
				when "100010" =>
					ctrl <= "11101000100000"; --sub
				when "101010" =>
					ctrl <= "11101000010000"; --slt
				when "100100" =>
					ctrl <= "11101000110000"; --and
				when "100101" =>
					ctrl <= "11100001110000"; --or
				when "100110" =>
					ctrl <= "11100010110000"; --xor
				when "100111" =>
					ctrl <= "11100011110000"; --nor
				when "001000" =>
					ctrl <= "00000000000010"; --jr
				when others =>
					ctrl <= "00000000000000";
			end case;
		else
			case op is
				when "001111" =>
					ctrl <= "10110000000000"; --lui
				when "001000" =>
					ctrl <= "10110000100000"; --addi
				when "001010" =>
					ctrl <= "10111000010000"; --slti
				when "001100" =>
					ctrl <= "10110000110000"; --andi
				when "001101" =>
					ctrl <= "10110001110000"; --ori
				when "001110" =>
					ctrl <= "10110010110000"; --xori
				when "100011" =>
					ctrl <= "10010010100000"; --lw
				when "101011" =>
					ctrl <= "00010100100000"; --sw
				when "000010" =>
					ctrl <= "00000000000001"; --j
				when "000001" =>
					ctrl <= "00000000001100"; --bltz
				when "000100" =>
					ctrl <= "00000000000100"; --beq
				when "000101" =>
					ctrl <= "00000000001000"; --bne
				when others =>
					ctrl <= "00000000000000";
			end case;
		end if;
	end process;

end arch;
