library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ADD is
-- Adds two signed 64-bit inputs
-- output = in1 + in2
-- carry_in : 1 bit carry_in
-- carry_out : 1 bit carry_out
-- Hint: there are multiple ways to do this
--       -- cascade smaller adders to make the 64-bit adder (make a heirarchy)
--       -- use a Python script (or Excel) to automate filling in the signals
--       -- try a Gen loop (you will have to look this up)
port(
     carry_in : in STD_LOGIC;
     in0    : in  STD_LOGIC_VECTOR(63 downto 0);
     in1    : in  STD_LOGIC_VECTOR(63 downto 0);
     output : out STD_LOGIC_VECTOR(63 downto 0);
     carry_out : out STD_LOGIC
);
end ADD;

-- structural modeling type because we are instantiating smaller 1-bit adders to make a 64-bit adder
architecture structural of ADD is
     component ADD1 is
     port(
          carry_in : in STD_LOGIC;
          in0    : in  STD_LOGIC;
          in1    : in  STD_LOGIC;
          output : out STD_LOGIC;
          carry_out : out STD_LOGIC
     );
     end component;

     -- signals to hold intermediate carry bits between the 1-bit adders
     -- needs to be 65 bits to hold the initial carry_in plus the carry outs from each of the 64 adders
     signal carry_bits : STD_LOGIC_VECTOR(64 downto 0);

begin
     -- initial carry in is the entity carry_in input
     carry_bits(0) <= carry_in;

     -- generate loop to creat 1-bit full adder chain
     fullAdders : for i in 0 to 63 generate
          adder : ADD1 port map (
               carry_in => carry_bits(i),
               in0 => in0(i),
               in1 => in1(i),
               output => output(i),
               carry_out => carry_bits(i+1)
          );
     end generate;

     -- final entity carry_out is the carry out of the 64th full adder
     carry_out <= carry_bits(64);
end structural;


