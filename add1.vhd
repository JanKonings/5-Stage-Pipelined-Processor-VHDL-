library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ADD1 is
-- Adds two unsigned 1-bit inputs
-- output = in0 + in1
-- carry_in : 1 bit carry_in
-- carry_out : 1 bit carry_out
port(
     carry_in : in STD_LOGIC;
     in0    : in  STD_LOGIC;
     in1    : in  STD_LOGIC;
     output : out STD_LOGIC;
     carry_out : out STD_LOGIC
);
end ADD1;

-- dataflow modeling type because adding is combinational logic. 
architecture dataflow of ADD1 is
begin
     -- if there is only one 1, then the output is 1, and if all the inputs are 1 then the output is also 1
     -- 1 XOR 1 XOR 1 = 0 XOR 1 = 0
     output <= in0 xor in1 xor carry_in; 
     -- if there is more than one 1, then there is a carry, so looking for pairs of 1's
     carry_out <= (in0 and in1) or (in0 and carry_in) or (in1 and carry_in); 
end dataflow;