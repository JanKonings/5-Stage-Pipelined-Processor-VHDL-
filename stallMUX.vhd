library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


entity stallMUX is 
port(
    Rn    : in STD_LOGIC_VECTOR(4 downto 0); 
    Rm    : in STD_LOGIC_VECTOR(4 downto 0); 
    Rd    : in STD_LOGIC_VECTOR(4 downto 0); 
    sel    : in STD_LOGIC; 
    Rn_out : out STD_LOGIC_VECTOR(4 downto 0);
    Rm_out : out STD_LOGIC_VECTOR(4 downto 0);
    Rd_out : out STD_LOGIC_VECTOR(4 downto 0)
);
end stallMUX;

-- using dataflow modeling type because a MUX uses combinational logic
architecture dataflow of stallMUX is
begin
    Rn_out <= Rn when sel = '0' else "11111";
    Rm_out <= Rm when sel = '0' else "11111";
    Rd_out <= Rd when sel = '0' else "11111";
end dataflow;
