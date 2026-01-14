library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity forwardingUnit is
port(
    Rm_EX      : in STD_LOGIC_VECTOR(4 downto 0);
    Rn_EX      : in STD_LOGIC_VECTOR(4 downto 0);
    Rd_MEM  : in STD_LOGIC_VECTOR(4 downto 0);
    RegWrite_MEM  : in STD_LOGIC;
    Rd_WB   : in STD_LOGIC_VECTOR(4 downto 0);
    RegWrite_WB   : in STD_LOGIC;
    forwardA    : out STD_LOGIC_VECTOR(1 downto 0);
    forwardB    : out STD_LOGIC_VECTOR(1 downto 0)
);
end forwardingUnit;

architecture behavioral of forwardingUnit is
    signal forwardA_im : std_logic_vector(1 downto 0);
    signal forwardB_im : std_logic_vector(1 downto 0);
begin 
    process(Rm_EX, Rn_EX, Rd_MEM, Rd_WB, RegWrite_MEM, RegWrite_WB)
    begin
        if ((RegWrite_MEM = '1') and (Rd_MEM /= "11111") and (Rd_MEM = Rn_EX)) then
            forwardA_im <= "10";
        elsif ((RegWrite_WB = '1') and (Rd_WB /= "11111") and (Rd_WB = Rn_EX)) then
            forwardA_im <= "01";
        else 
            forwardA_im <= "00";
        end if;

        if ((RegWrite_MEM = '1') and (Rd_MEM /= "11111") and (Rd_MEM = Rm_EX)) then
            forwardB_im <= "10";
        elsif ((RegWrite_WB = '1') and (Rd_WB /= "11111") and (Rd_WB = Rm_EX)) then
            forwardB_im <= "01";
        else 
            forwardB_im <= "00";
        end if;
    end process;
    forwardA <= forwardA_im;
    forwardB <= forwardB_im;
end behavioral;
-- this was the code from the spec, which was confusing to me so i made it more modular but kept for reference

-- if (RegWrite_WB and not(Rd_WB = "11111") and not(RegWrite_MEM and not(Rd_MEM  = "11111")
-- and (Rd_MEM = Rn_EX)) and (Rd_WB = Rn_EX)) then 
--     forwardA <= "01";
-- else if (RegWrite_WB and not(Rd_WB = "11111") and not(RegWrite_MEM and not(Rd_MEM = "11111")
-- and (Rd_MEM = Rm_EX)) and (Rd_WB = Rm_EX)) then
--     forwardB <= "01";
-- end if;





