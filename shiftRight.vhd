library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ShiftRight is 
port(
     x : in  STD_LOGIC_VECTOR(63 downto 0);
     shamt : std_logic_vector(63 downto 0);
     y : out STD_LOGIC_VECTOR(63 downto 0) 
);
end ShiftRight;

architecture dataflow of ShiftRight is
    signal shortShamt : integer range 0 to 63;
begin
    shortShamt <= to_integer(unsigned(shamt(5 downto 0)));
    process(x, shortShamt) 
    begin
        if shortShamt = 0 then
            y <= x;
        else
            y(63 - shortShamt downto 0) <= x(63 downto shortShamt);
            y(63 downto 63 - shortShamt + 1) <= (others => '0');
        end if;
    end process;
end dataflow; 