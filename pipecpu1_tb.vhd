library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;
use ieee.numeric_std.all;

entity PipeCPU_testbench is
end PipeCPU_testbench;

-- when your testbench is complete you should report error with severity failure.
-- this will end the simulation. Do not add stop times to the Makefile
architecture structural of PipeCPU_testbench is

    -- Component Declaration for the Unit Under Test (UUT)
    component PipelinedCPU1
    port(
        clk :in std_logic;
        rst :in std_logic;
        --Probe ports used for testing
        -- Forwarding control signals
        DEBUG_FORWARDA : out std_logic_vector(1 downto 0);
        DEBUG_FORWARDB : out std_logic_vector(1 downto 0);
        --The current address (AddressOut from the PC)
        DEBUG_PC : out std_logic_vector(63 downto 0);
        --Value of PC.write_enable
        DEBUG_PC_WRITE_ENABLE : out STD_LOGIC;
        --The current instruction (Instruction output of IMEM)
        DEBUG_INSTRUCTION : out std_logic_vector(31 downto 0);
        --DEBUG ports from other components
        DEBUG_TMP_REGS : out std_logic_vector(64*4-1 downto 0);
        DEBUG_SAVED_REGS : out std_logic_vector(64*4-1 downto 0);
        DEBUG_MEM_CONTENTS : out std_logic_vector(64*4-1 downto 0)
    );
    end component;

    -- Signals to connect to UUT
    signal clk_im : STD_LOGIC := '1';
    signal rst_im : STD_LOGIC := '1';

    signal DEBUG_PC : STD_LOGIC_VECTOR(63 downto 0);
    signal DEBUG_INSTRUCTION : STD_LOGIC_VECTOR(31 downto 0);
    signal DEBUG_TMP_REGS : STD_LOGIC_VECTOR(64*4 - 1 downto 0);
    signal DEBUG_SAVED_REGS : STD_LOGIC_VECTOR(64*4 - 1 downto 0);
    signal DEBUG_MEM_CONTENTS : STD_LOGIC_VECTOR(64*4 - 1 downto 0);

    signal DEBUG_FORWARDA : std_logic_vector(1 downto 0);
    signal DEBUG_FORWARDB : std_logic_vector(1 downto 0);
    signal DEBUG_PC_WRITE_ENABLE : STD_LOGIC;

    constant clk_period : time := 10 ns;
    signal clockOn : boolean := true;

begin

    -- Instantiate the Unit Under Test (UUT)
    uut: PipelinedCPU1
    port map (
        clk => clk_im,
        rst => rst_im,
        DEBUG_FORWARDA => DEBUG_FORWARDA,
        DEBUG_FORWARDB => DEBUG_FORWARDB,
        DEBUG_PC => DEBUG_PC,
        DEBUG_PC_WRITE_ENABLE => DEBUG_PC_WRITE_ENABLE,
        DEBUG_INSTRUCTION => DEBUG_INSTRUCTION,
        DEBUG_TMP_REGS => DEBUG_TMP_REGS,
        DEBUG_SAVED_REGS => DEBUG_SAVED_REGS,
        DEBUG_MEM_CONTENTS => DEBUG_MEM_CONTENTS
    );

    -- Clock process definition
    clk_process : process
    begin
        while clockOn loop
            clk_im <= '1';
            wait for clk_period / 2;
            clk_im <= '0';
            wait for clk_period / 2;
        end loop;
        wait;
    end process;

    stim_proc: process
    begin		
        -- hold reset state for 7.5 ns.
        wait for 7.5 ns;	

        rst_im <= '0';
        wait for 500 ns;

        report "error" severity failure;
        wait;
    end process;
end structural;