library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ALUControl is
-- Functionality should match truth table shown in Figure 4.12 in the textbook. Avoid Figure 4.13 as it may 
--  cause confusion.
-- Check table on page2 of ISA.pdf on canvas. Pay attention to opcode of operations and type of operations. 
-- If an operation doesn't use ALU, you don't need to check for its case in the ALU control implemenetation.	
-- To ensure proper functionality, you must implement the "don't-care" values in the funct field,
--  for example when ALUOp = '00", Operation must be "0010" regardless of what Funct is.
port(
     ALUOp     : in  STD_LOGIC_VECTOR(1 downto 0);
     Opcode    : in  STD_LOGIC_VECTOR(10 downto 0);
     Operation : out STD_LOGIC_VECTOR(3 downto 0)
    );
end ALUControl;

architecture behavioral of ALUControl is
begin
    process(ALUOp, Opcode)
    begin
        if ALUOp="00" then  --for LDUR, STUR  
            Operation <= "0010"; 
        elsif ALUOp="01" then  --for CBZ and CBNZ
            Operation <= "0111"; 
        elsif ALUOp="10" then  --for R format instructions Opcode matters and must be checked
            if Opcode="10001011000" or Opcode(10 downto 1) = "1001000100" then  --ADD or ADDI
                Operation <= "0010"; 
            elsif Opcode="11001011000" or Opcode(10 downto 1) = "1101000100" then  --SUB or SUBI
                Operation <= "0110"; 
            elsif Opcode="10001010000" or Opcode(10 downto 1)="1001001000" then  --AND or ANDI
                Operation <= "0000"; 
            elsif Opcode="10101010000" or Opcode(10 downto 1)="1011001000" then  --ORR or ORRI
                Operation <= "0001"; 
            elsif Opcode(10 downto 0)="11010011010" then -- LSR
                Operation <= "1001";
            elsif Opcode(10 downto 0)="11010011011" then -- LSL
                Operation <= "1000";
            else
                Operation <= "UUUU"; -- undefined opcode
            end if;
        else
            Operation <= "UUUU"; -- undefined ALUop
        end if;
    end process;
end behavioral; 
