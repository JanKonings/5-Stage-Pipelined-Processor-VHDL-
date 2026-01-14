library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity CPUControl is
-- Based on the Opcode (11 bits), CPU Control outputs select lines that are used throughout the rest 
--  of the processor architecture. In other words, given an operation (specified by an Opcode), CPU 
--  Control sets the select lines at 0 or 1 in order to appropriately control the rest of the functional 
--  units. For a visual, please refer to Figure 4.23 in the textbook. 
-- Functionality should match the truth table shown in Figure 4.22 of the textbook, inlcuding the
--    output 'X' values.
-- The truth table in Figure 4.22 only lists R-format, LDUR, STUR, and CBZ instructions. You will need
--  to implement I-format and UBranch instructions as well. To implement the unconditional branch 
--  instruction:
--    UBranch = '1'
--    MemWrite = RegWrite = '0'
--    all other outputs = 'X'	
port(Opcode   : in  STD_LOGIC_VECTOR(10 downto 0);
     Reg2Loc   : out STD_LOGIC;
     CBranch  : out STD_LOGIC;  --conditional
     MemRead  : out STD_LOGIC;
     MemtoReg : out STD_LOGIC;
     MemWrite : out STD_LOGIC;
     ALUSrc   : out STD_LOGIC;
     RegWrite : out STD_LOGIC;
     UBranch  : out STD_LOGIC; -- This is unconditional
     ALUOp    : out STD_LOGIC_VECTOR(1 downto 0);
     CBNZ     : out std_logic
);
end CPUControl;


architecture behavioral of CPUControl is
begin
     process(Opcode)
     begin
          if Opcode(10 downto 1)="1001000100" then --ADDI
               Reg2Loc <= '0';
               ALUSrc <= '1';
               MemtoReg <= '0';
               RegWrite <= '1';
               MemRead <= '0';
               MemWrite <= '0';
               CBranch <= '0';
               ALUOp(1) <= '1';
               ALUOP(0) <= '0';
               UBranch <= '0';
               CBNZ <= '0';
          elsif Opcode(10 downto 0)="10001011000" then --ADD
               Reg2Loc <= '0';
               ALUSrc <= '0';
               MemtoReg <= '0';
               RegWrite <= '1';
               MemRead <= '0';
               MemWrite <= '0';
               CBranch <= '0';
               ALUOp(1) <= '1';
               ALUOP(0) <= '0';
               UBranch <= '0';
               CBNZ <= '0';
          elsif Opcode(10 downto 5)="000101" then --B
               Reg2Loc <= '0';
               ALUSrc <= '0';
               MemtoReg <= '0';
               RegWrite <= '0';
               MemRead <= '0';
               MemWrite <= '0';
               CBranch <= '0';
               ALUOp(1) <= '0';
               ALUOP(0) <= '0';
               UBranch <= '1';
               CBNZ <= '0';
          elsif Opcode(10 downto 3)="10110100" then --CBZ
               Reg2Loc <= '1';
               ALUSrc <= '0';
               MemtoReg <= '0';
               RegWrite <= '0';
               MemRead <= '0';
               MemWrite <= '0';    
               CBranch <= '1';
               ALUOp(1) <= '0';
               ALUOP(0) <= '1';
               UBranch <= '0';
               CBNZ <= '0';
          elsif Opcode(10 downto 0)="11111000010" then --LDUR
               Reg2Loc <= '0';
               ALUSrc <= '1';
               MemtoReg <= '1';
               RegWrite <= '1';
               MemRead <= '1';
               MemWrite <= '0';
               CBranch <= '0';
               ALUOp(1) <= '0';
               ALUOP(0) <= '0';
               UBranch <= '0';
               CBNZ <= '0';
          elsif Opcode(10 downto 0)="11111000000" then --STUR
               Reg2Loc <= '1';
               ALUSrc <= '1';
               MemtoReg <= '0';
               RegWrite <= '0';
               MemRead <= '0';
               MemWrite <= '1';
               CBranch <= '0';
               ALUOp(1) <= '0';
               ALUOP(0) <= '0';
               UBranch <= '0';
               CBNZ <= '0';
          elsif Opcode(10 downto 1)="1101000100" then --SUBI
               Reg2Loc <= '0';
               ALUSrc <= '1';
               MemtoReg <= '0';
               RegWrite <= '1';
               MemRead <= '0';
               MemWrite <= '0';
               CBranch <= '0';
               ALUOp(1) <= '1';
               ALUOP(0) <= '0';
               UBranch <= '0';
               CBNZ <= '0';
          elsif Opcode(10 downto 0)="11001011000" then --SUB
               Reg2Loc <= '0';
               ALUSrc <= '0';           
               MemtoReg <= '0';
               RegWrite <= '1';
               MemRead <= '0';
               MemWrite <= '0';
               CBranch <= '0';
               ALUOp(1) <= '1';    
               ALUOP(0) <= '0';
               UBranch <= '0';
               CBNZ <= '0';
          elsif Opcode(10 downto 0)="10001010000" then -- AND
               Reg2Loc <= '0';
               ALUSrc <= '0';           
               MemtoReg <= '0';
               RegWrite <= '1';
               MemRead <= '0';
               MemWrite <= '0';
               CBranch <= '0';
               ALUOp(1) <= '1';    
               ALUOP(0) <= '0';
               UBranch <= '0';
               CBNZ <= '0';
          elsif Opcode(10 downto 0)="11010011010" then -- LSR
               Reg2Loc <= '0';
               ALUSrc <= '1';           
               MemtoReg <= '0';
               RegWrite <= '1';
               MemRead <= '0';
               MemWrite <= '0';
               CBranch <= '0';
               ALUOp(1) <= '1';    
               ALUOP(0) <= '0';
               UBranch <= '0';
               CBNZ <= '0';
          elsif Opcode(10 downto 0)="11010011011" then -- LSL
               Reg2Loc <= '0';
               ALUSrc <= '1';           
               MemtoReg <= '0';
               RegWrite <= '1';
               MemRead <= '0';
               MemWrite <= '0';
               CBranch <= '0';
               ALUOp(1) <= '1';    
               ALUOP(0) <= '0';
               UBranch <= '0';
               CBNZ <= '0';
          elsif Opcode(10 downto 1)="1001001000" then -- ANDI
               Reg2Loc <= '0';
               ALUSrc <= '1';           
               MemtoReg <= '0';
               RegWrite <= '1';
               MemRead <= '0';
               MemWrite <= '0';
               CBranch <= '0';
               ALUOp(1) <= '1';    
               ALUOP(0) <= '0';
               UBranch <= '0';
               CBNZ <= '0';
          elsif Opcode(10 downto 0)="10101010000" then -- ORR
               Reg2Loc <= '0';
               ALUSrc <= '0';           
               MemtoReg <= '0';
               RegWrite <= '1';
               MemRead <= '0';
               MemWrite <= '0';
               CBranch <= '0';
               ALUOp(1) <= '1';    
               ALUOP(0) <= '0';
               UBranch <= '0';
               CBNZ <= '0';
          elsif Opcode(10 downto 1)="1011001000" then -- ORRI
               Reg2Loc <= '0';
               ALUSrc <= '1';           
               MemtoReg <= '0';
               RegWrite <= '1';
               MemRead <= '0';
               MemWrite <= '0';
               CBranch <= '0';
               ALUOp(1) <= '1';    
               ALUOP(0) <= '0';
               UBranch <= '0';
               CBNZ <= '0';
          elsif Opcode(10 downto 3)="10110101" then -- CBNZ
               Reg2Loc <= '1';
               ALUSrc <= '0';
               MemtoReg <= '0';
               RegWrite <= '0';
               MemRead <= '0';
               MemWrite <= '0';    
               CBranch <= '1';
               ALUOp(1) <= '0';
               ALUOP(0) <= '1';
               UBranch <= '0';
               CBNZ <= '1';
          elsif Opcode(10 downto 0)="00000000000" then -- NOP
               Reg2Loc <= '0';
               ALUSrc <= '0';
               MemtoReg <= '0';
               RegWrite <= '0';
               MemRead <= '0';
               MemWrite <= '0';    
               CBranch <= '0';
               ALUOp(1) <= '0';
               ALUOP(0) <= '0';
               UBranch <= '0';
               CBNZ <= '0';
          else
               Reg2Loc <= 'U';
               ALUSrc <= 'U';
               MemtoReg <= 'U';
               RegWrite <= 'U';
               MemRead <= 'U';
               MemWrite <= 'U';
               CBranch <= 'U';
               ALUOp(1) <= 'U';
               ALUOP(0) <= 'U';
               UBranch <= 'U';
               CBNZ <= 'U';
          end if;
     end process;
end Behavioral;


