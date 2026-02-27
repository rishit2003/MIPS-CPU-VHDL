library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity sign_extension is
port(
        imm     : in  std_logic_vector(15 downto 0);  -- Immediate value
        func    : in  std_logic_vector(1 downto 0);   -- function control
        ext_imm : out std_logic_vector(31 downto 0));
end sign_extension;

architecture arch of sign_extension is
	signal ext_z : std_logic_vector(15 downto 0) := (others=>'0');
begin
	with func select
		ext_imm <= imm & ext_z when "00",
			   std_logic_vector(resize(signed(imm),32)) when "01" | "10",
			   ext_z & imm when others;
end arch;
