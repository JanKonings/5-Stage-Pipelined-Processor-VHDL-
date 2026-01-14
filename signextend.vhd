library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity SignExtend is
port(
     x : in  STD_LOGIC_VECTOR(31 downto 0);
     y : out STD_LOGIC_VECTOR(63 downto 0) -- sign-extend(x)
);
end SignExtend;


architecture dataflow of SignExtend is
     signal opcode : STD_LOGIC_VECTOR(10 downto 0);
begin
     opcode <= x(31 downto 21);

     process(x, opcode)
     begin
          if opcode(10 downto 1) = "1001000100" or opcode(10 downto 1) = "1101000100" or opcode(10 downto 1)="1001001000" or opcode(10 downto 1)="1011001000" then --ADDI or SUBI or ORRI or ANDI (I-type)
               y(11 downto 0) <= x(21 downto 10);
               y(63 downto 12) <= (others => '0'); -- I-type have a 12 bit UNSIGNED immediate so always extened with zeros  
          elsif opcode = "10001011000" or opcode = "11001011000" then --ADD or SUB (R-type)
               y <= (others => '0'); -- No sign extension needed
          elsif opcode(10 downto 5) = "000101" then --B (B-type)
               y(25 downto 0) <= x(25 downto 0);
               y(63 downto 26) <= (others => '1') when x(25) = '1' else (others => '0');
          elsif opcode(10 downto 3) = "10110100" or opcode(10 downto 3)="10110101" then --CBZ or CBNZ (CB-type)
               y(18 downto 0) <= x(23 downto 5);
               y(63 downto 19) <= (others => '1') when x(23) = '1' else (others => '0');
          elsif opcode = "11111000010" or opcode = "11111000000" then --LDUR or STUR (D-type)
               y(8 downto 0) <= x(20 downto 12);
               y(63 downto 9) <= (others => '1') when x(20) = '1' else (others => '0');
          elsif opcode = "11010011011" or opcode = "11010011010" then -- FOR LSL and LSR
               y(5 downto 0) <= x(15 downto 10);
               y(63 downto 6) <= (others => '1') when x(15) = '1' else (others => '0');
          else
               -- should not ever get here
               y <= (others => '0');
          end if;

     end process;
end dataflow;

