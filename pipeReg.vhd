library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pipeReg is
    generic(
        WIDTH : integer := 64
    );

    Port ( 
        clk       : in  STD_LOGIC;
        rst       : in  STD_LOGIC;
        write_enable : in  STD_LOGIC;
        input     : in  STD_LOGIC_VECTOR ((WIDTH - 1) downto 0);
        output    : out STD_LOGIC_VECTOR ((WIDTH - 1) downto 0)
    );
end pipeReg;

architecture behavioral of pipeReg is

signal temp : STD_LOGIC_VECTOR ((WIDTH - 1) downto 0);
begin   
    process(clk, rst)
    begin
        if rst = '1' then
            temp <= (others => '0');
        elsif rising_edge(clk) then
            if write_enable = '1' then
                temp <= input;
            end if;
        end if;
    end process;
    output <= temp;
end behavioral;
