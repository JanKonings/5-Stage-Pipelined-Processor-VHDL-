library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


entity forwardingMUX is -- 3 by one mux with 64 bit inputs/outputs
port(
    in0    : in STD_LOGIC_VECTOR(63 downto 0); -- sel == 00
    in1    : in STD_LOGIC_VECTOR(63 downto 0); -- sel == 10
    in2    : in STD_LOGIC_VECTOR(63 downto 0); -- sel == 01
    sel    : in STD_LOGIC_VECTOR(1 downto 0); 
    output : out STD_LOGIC_VECTOR(63 downto 0)
);
end forwardingMUX;

-- using dataflow modeling type because a MUX uses combinational logic
architecture dataflow of forwardingMUX is
    signal out_im : std_logic_vector(63 downto 0);
begin
    process(in0, in1, in2, sel)
    begin
        if (sel = "10") then
            out_im <= in1;
        elsif (sel = "01") then
            out_im <= in2;
        else
            out_im <= in0;
        end if;
    end process;

    output <= out_im;
end dataflow;
