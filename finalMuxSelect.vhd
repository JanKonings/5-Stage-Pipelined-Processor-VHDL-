library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


entity finalMUXSelect is
-- This component selects the final input to the PC MUX in the single cycle CPU
-- It takes in the CBranch, UBranch and ALUzero signals to determine if a
-- branch is taken or not
port(
    CBranch : in STD_LOGIC; 
    UBranch : in STD_LOGIC; 
    ALUzero : in STD_LOGIC;
    CBNZ    : in std_logic; 
    finalMuxSel : out STD_LOGIC 
);
end finalMUXSelect;

architecture behavioral of finalMUXSelect is
begin
    process(CBranch, UBranch, ALUzero, CBNZ)
    begin
        if UBranch = '1' then
            finalMuxSel <= '1';
        elsif CBranch = '1' and CBNZ = '1' and ALUzero = '0' then
            finalMuxSel <= '1';
        elsif CBranch = '1' and CBNZ = '0' and ALUzero = '1' then
            finalMuxSel <= '1';
        else
            finalMuxSel <= '0';
        end if;
    end process;
end behavioral;