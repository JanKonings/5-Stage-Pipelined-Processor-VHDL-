library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity hazardDetection is
    Port ( 
        EX_MemRead : in STD_LOGIC;
        EX_RegisterRt : in STD_LOGIC_VECTOR (4 downto 0);
        ID_RegisterRn : in STD_LOGIC_VECTOR (4 downto 0);
        ID_RegisterRm : in STD_LOGIC_VECTOR (4 downto 0);
        PCWrite : out STD_LOGIC;
        IF_ID_Write : out STD_LOGIC;
        ControlMuxSelect : out STD_LOGIC
    );
end hazardDetection;

architecture behavioral of hazardDetection is
begin
    process(EX_MemRead, EX_RegisterRt, ID_RegisterRn, ID_RegisterRm)
    begin
        if (EX_MemRead = '1' and (EX_RegisterRt = ID_RegisterRn or EX_RegisterRt = ID_RegisterRm)) then
            PCWrite <= '0';
            IF_ID_Write <= '0';
            ControlMuxSelect <= '1'; -- Stall
        else
            PCWrite <= '1';
            IF_ID_Write <= '1';
            ControlMuxSelect <= '0'; -- No Stall
        end if;
    end process;
end behavioral;