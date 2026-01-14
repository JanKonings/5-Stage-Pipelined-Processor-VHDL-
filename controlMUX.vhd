library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


entity controlMUX is 
port(
    in0    : in STD_LOGIC; -- cbracnh
    in1    : in STD_LOGIC; -- memread
    in2    : in STD_LOGIC; -- memtoreg
    in3    : in STD_LOGIC; -- memwrite
    in4    : in STD_LOGIC; -- alusrc
    in5    : in STD_LOGIC; -- regwrite
    in6    : in STD_LOGIC; -- ubranch
    in7    : in STD_LOGIC; -- aluop 1
    in8    : in STD_LOGIC; -- aluop 0
    in9    : in STD_LOGIC; -- cbnz

    out0    : out STD_LOGIC; -- cbracnh
    out1    : out STD_LOGIC; -- memread
    out2    : out STD_LOGIC; -- memtoreg
    out3    : out STD_LOGIC; -- memwrite
    out4    : out STD_LOGIC; -- alusrc
    out5    : out STD_LOGIC; -- regwrite
    out6    : out STD_LOGIC; -- ubranch
    out7    : out STD_LOGIC; -- aluop 1
    out8    : out STD_LOGIC; -- aluop 0
    out9    : out STD_LOGIC; -- cbnz

    sel    : in STD_LOGIC 
);
end controlMUX;

-- using dataflow modeling type because a MUX uses combinational logic
architecture dataflow of controlMUX is
begin
    -- when sel = 0, pass inputs to outputs
    -- when sel = 1, output zeros to stall the pipeline
    out0 <= in0 when sel = '0' else '0';
    out1 <= in1 when sel = '0' else '0';
    out2 <= in2 when sel = '0' else '0';
    out3 <= in3 when sel = '0' else '0';
    out4 <= in4 when sel = '0' else '0';
    out5 <= in5 when sel = '0' else '0';
    out6 <= in6 when sel = '0' else '0';
    out7 <= in7 when sel = '0' else '0';
    out8 <= in8 when sel = '0' else '0';
    out9 <= in9 when sel = '0' else '0';
end dataflow;