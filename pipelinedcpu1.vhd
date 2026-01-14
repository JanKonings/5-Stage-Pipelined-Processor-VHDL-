library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity PipelinedCPU1 is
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
end PipelinedCPU1;


architecture behavioral of PipelinedCPU1 is

    component stallMUX is 
    port(
        Rn    : in STD_LOGIC_VECTOR(4 downto 0); 
        Rm    : in STD_LOGIC_VECTOR(4 downto 0); 
        Rd    : in STD_LOGIC_VECTOR(4 downto 0); 
        sel    : in STD_LOGIC; 
        Rn_out : out STD_LOGIC_VECTOR(4 downto 0);
        Rm_out : out STD_LOGIC_VECTOR(4 downto 0);
        Rd_out : out STD_LOGIC_VECTOR(4 downto 0)
    );
    end component;

    component forwardingMUX is -- 3 by one mux with 64 bit inputs/outputs
    port(
        in0    : in STD_LOGIC_VECTOR(63 downto 0); -- sel == 00
        in1    : in STD_LOGIC_VECTOR(63 downto 0); -- sel == 10
        in2    : in STD_LOGIC_VECTOR(63 downto 0); -- sel == 01
        sel    : in STD_LOGIC_VECTOR(1 downto 0); 
        output : out STD_LOGIC_VECTOR(63 downto 0)
    );
    end component;

    component forwardingUnit is
    port(
        Rm_EX      : in STD_LOGIC_VECTOR(4 downto 0);
        Rn_EX      : in STD_LOGIC_VECTOR(4 downto 0);
        Rd_MEM  : in STD_LOGIC_VECTOR(4 downto 0);
        RegWrite_MEM  : in STD_LOGIC;
        Rd_WB   : in STD_LOGIC_VECTOR(4 downto 0);
        RegWrite_WB   : in STD_LOGIC;
        forwardA    : out STD_LOGIC_VECTOR(1 downto 0);
        forwardB    : out STD_LOGIC_VECTOR(1 downto 0)
    );
    end component;

    component controlMUX is 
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
    end component;

    component hazardDetection is
    Port ( 
        EX_MemRead : in STD_LOGIC;
        EX_RegisterRt : in STD_LOGIC_VECTOR (4 downto 0);
        ID_RegisterRn : in STD_LOGIC_VECTOR (4 downto 0);
        ID_RegisterRm : in STD_LOGIC_VECTOR (4 downto 0);
        PCWrite : out STD_LOGIC;
        IF_ID_Write : out STD_LOGIC;
        ControlMuxSelect : out STD_LOGIC
    );
    end component;  

    component PC is
    port(
        clk          : in  STD_LOGIC; -- Propogate AddressIn to AddressOut on rising edge of clock
        write_enable : in  STD_LOGIC; -- Only write if '1'
        rst          : in  STD_LOGIC; -- Asynchronous reset! Sets AddressOut to 0x0
        AddressIn    : in  STD_LOGIC_VECTOR(63 downto 0); -- Next PC address
        AddressOut   : out STD_LOGIC_VECTOR(63 downto 0) -- Current PC address
    );
    end component;

    component CPUControl is
    port(
        Opcode   : in  STD_LOGIC_VECTOR(10 downto 0);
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
    end component;

    component ALUControl is
    port(
        ALUOp     : in  STD_LOGIC_VECTOR(1 downto 0);
        Opcode    : in  STD_LOGIC_VECTOR(10 downto 0);
        Operation : out STD_LOGIC_VECTOR(3 downto 0)
    );
    end component;

    component ALU is
    port(
        in0       : in     STD_LOGIC_VECTOR(63 downto 0);
        in1       : in     STD_LOGIC_VECTOR(63 downto 0);
        operation : in     STD_LOGIC_VECTOR(3 downto 0);
        result    : buffer STD_LOGIC_VECTOR(63 downto 0);
        zero      : buffer STD_LOGIC;
        overflow  : buffer STD_LOGIC
    );
    end component;

    component SignExtend is
    port(
        x : in  STD_LOGIC_VECTOR(31 downto 0);
        y : out STD_LOGIC_VECTOR(63 downto 0) -- sign-extend(x)
    );
    end component;

    component ShiftLeft2 is
    port(
        x : in  STD_LOGIC_VECTOR(63 downto 0);
        y : out STD_LOGIC_VECTOR(63 downto 0) -- x << 2
    );
    end component;

    component ADD is
    port(
        carry_in : in STD_LOGIC;
        in0    : in  STD_LOGIC_VECTOR(63 downto 0);
        in1    : in  STD_LOGIC_VECTOR(63 downto 0);
        output : out STD_LOGIC_VECTOR(63 downto 0);
        carry_out : out STD_LOGIC
    );
    end component;

    component MUX64 is 
    port(
        in0    : in STD_LOGIC_VECTOR(63 downto 0); -- sel == 0
        in1    : in STD_LOGIC_VECTOR(63 downto 0); -- sel == 1
        sel    : in STD_LOGIC; -- selects in0 or in1
        output : out STD_LOGIC_VECTOR(63 downto 0)
    );   
    end component;

    component registers is
    port(
        RR1      : in  STD_LOGIC_VECTOR (4 downto 0); 
        RR2      : in  STD_LOGIC_VECTOR (4 downto 0); 
        WR       : in  STD_LOGIC_VECTOR (4 downto 0); 
        WD       : in  STD_LOGIC_VECTOR (63 downto 0);
        RegWrite : in  STD_LOGIC;
        Clock    : in  STD_LOGIC;
        RD1      : out STD_LOGIC_VECTOR (63 downto 0);
        RD2      : out STD_LOGIC_VECTOR (63 downto 0);
        --Probe ports used for testing
        -- $t0 & $t1 & t2 & t3
        DEBUG_TMP_REGS : out STD_LOGIC_VECTOR(64*4 - 1 downto 0);
        -- $s0 & $s1 & s2 & s3
        DEBUG_SAVED_REGS : out STD_LOGIC_VECTOR(64*4 - 1 downto 0)
    );
    end component;

    component DMEM is
    -- The data memory is a byte addressble, little-endian, read/write memory with a single address port
    -- It may not read and write at the same time
    generic(NUM_BYTES : integer := 144);
    -- NUM_BYTES is the number of bytes in the memory (small to save computation resources)
    port(
        WriteData          : in  STD_LOGIC_VECTOR(63 downto 0); -- Input data
        Address            : in  STD_LOGIC_VECTOR(63 downto 0); -- Read/Write address
        MemRead            : in  STD_LOGIC; -- Indicates a read operation
        MemWrite           : in  STD_LOGIC; -- Indicates a write operation
        Clock              : in  STD_LOGIC; -- Writes are triggered by a rising edge
        ReadData           : out STD_LOGIC_VECTOR(63 downto 0); -- Output data
        --Probe ports used for testing
        -- Four 64-bit words: DMEM(0) & DMEM(4) & DMEM(8) & DMEM(12)
        DEBUG_MEM_CONTENTS : out STD_LOGIC_VECTOR(64*4 - 1 downto 0)
    );
    end component;

    component IMEM is
    generic(NUM_BYTES : integer := 64);
    -- NUM_BYTES is the number of bytes in the memory (small to save computation resources)
    port(
        Address  : in  STD_LOGIC_VECTOR(63 downto 0); -- Address to read from
        ReadData : out STD_LOGIC_VECTOR(31 downto 0)
    );
    end component;

    component MUX5 is -- Two by one mux with 5 bit inputs/outputs
    port(
        in0    : in STD_LOGIC_VECTOR(4 downto 0); -- sel == 0
        in1    : in STD_LOGIC_VECTOR(4 downto 0); -- sel == 1
        sel    : in STD_LOGIC; -- selects in0 or in1
        output : out STD_LOGIC_VECTOR(4 downto 0)
    );
    end component;

    component finalMUXSelect is
    port(
        CBranch : in STD_LOGIC; 
        UBranch : in STD_LOGIC; 
        ALUzero : in STD_LOGIC;
        CBNZ    : in std_logic;
        finalMuxSel : out STD_LOGIC 
    );
    end component;

    component pipeReg is
        generic(WIDTH : integer := 64);

        Port ( 
            clk       : in  STD_LOGIC;
            rst       : in  STD_LOGIC;
            write_enable : in  STD_LOGIC;
            input     : in  STD_LOGIC_VECTOR ((WIDTH - 1) downto 0);
            output    : out STD_LOGIC_VECTOR ((WIDTH - 1) downto 0)
        );
    end component;

    -- Signals

-- IF STAGE:
    signal PC_Current        : STD_LOGIC_VECTOR(63 downto 0);
    signal PC_Next           : STD_LOGIC_VECTOR(63 downto 0);
    signal Instruction       : STD_LOGIC_VECTOR(31 downto 0);
    signal PCplus4_im       : STD_LOGIC_VECTOR(63 downto 0);


-- ID STAGE:

    signal ID_PIPE_OUTPUT : STD_LOGIC_VECTOR(95 downto 0);

    -- signals for pipe output
    signal Instruction_ID    : STD_LOGIC_VECTOR(31 downto 0);
    signal PC_Current_ID        : STD_LOGIC_VECTOR(63 downto 0);

    -- Control signals from CPUControl
    signal Opcode_ID        : STD_LOGIC_VECTOR(10 downto 0);
    signal Reg2Loc_ID       : STD_LOGIC;
    signal CBranch_ID       : STD_LOGIC;
    signal MemRead_ID       : STD_LOGIC;
    signal MemtoReg_ID      : STD_LOGIC;
    signal MemWrite_ID      : STD_LOGIC;
    signal ALUSrc_ID        : STD_LOGIC;
    signal RegWrite_ID      : STD_LOGIC;
    signal UBranch_ID       : STD_LOGIC;
    signal ALUOp_ID         : STD_LOGIC_VECTOR(1 downto 0);
    signal CBNZ_ID          : std_logic;

    signal ReadReg2_im      : STD_LOGIC_VECTOR(4 downto 0);
    signal ReadData1_ID        : STD_LOGIC_VECTOR(63 downto 0);
    signal ReadData2_ID        : STD_LOGIC_VECTOR(63 downto 0);
    signal signextend_ID    : STD_LOGIC_VECTOR(63 downto 0);
    
    -- for control mux select signal
    signal ControlMuxSelect_signal : STD_LOGIC;

    -- intermediate Control signals from CPUControl to controlMUX
    signal CBranch_raw       : STD_LOGIC;
    signal MemRead_raw       : STD_LOGIC;
    signal MemtoReg_raw      : STD_LOGIC;
    signal MemWrite_raw      : STD_LOGIC;
    signal ALUSrc_raw        : STD_LOGIC;
    signal RegWrite_raw      : STD_LOGIC;
    signal UBranch_raw       : STD_LOGIC;
    signal ALUOp_raw         : STD_LOGIC_VECTOR(1 downto 0);
    signal CBNZ_raw          : std_logic;

    -- IF/ID register write enable signal
    signal IF_ID_Write_enable : STD_LOGIC;

    -- for PC write enable signal
    signal PCWrite_enable : STD_LOGIC;

    -- signals for the stall MUX for deciding Rn, Rm and Rd
    signal Rn_ID : STD_LOGIC_VECTOR(4 downto 0);
    signal Rm_ID : STD_LOGIC_VECTOR(4 downto 0);
    signal Rd_ID : STD_LOGIC_VECTOR(4 downto 0);

-- EX STAGE:
    signal EX_PIPE_OUTPUT : STD_LOGIC_VECTOR(291 downto 0);


    -- signals for pipe output
    signal Opcode_EX        : STD_LOGIC_VECTOR(10 downto 0);
    signal Rd_EX     : STD_LOGIC_VECTOR(4 downto 0);
    signal signextend_EX   : STD_LOGIC_VECTOR(63 downto 0);
    signal ReadData2_EX       : STD_LOGIC_VECTOR(63 downto 0);
    signal ReadData1_EX       : STD_LOGIC_VECTOR(63 downto 0);
    signal PC_Current_EX       : STD_LOGIC_VECTOR(63 downto 0);
    signal ALUOp_EX        : STD_LOGIC_VECTOR(1 downto 0);
    signal ALUSrc_EX       : STD_LOGIC;
    signal MemtoReg_EX     : STD_LOGIC;
    signal MemWrite_EX     : STD_LOGIC;
    signal MemRead_EX      : STD_LOGIC;
    signal RegWrite_EX     : STD_LOGIC;
    signal CBranch_EX      : STD_LOGIC;
    signal UBranch_EX      : STD_LOGIC;
    signal CBNZ_EX         : std_logic;



    -- for the input and output to the bracnhc offset adder
    signal branchoffset_im : STD_LOGIC_VECTOR(63 downto 0);
    signal BranchTarget_EX : STD_LOGIC_VECTOR(63 downto 0);
    
    -- for the output of forwarding mux to go into second alu operand mux
    signal forwardingB_im   : STD_LOGIC_VECTOR(63 downto 0);

    -- for the ALU, from the ALUControl
    signal ALUoperation_im : STD_LOGIC_VECTOR(3 downto 0);

    -- from ALU
    signal ALUresult_EX    : STD_LOGIC_VECTOR(63 downto 0);
    signal ALUzero_EX      : STD_LOGIC;

    -- select lines for forwarding muxes
    signal forwardA_select  : std_logic_vector(1 downto 0);
    signal forwardB_select  : std_logic_vector(1 downto 0);

    -- for EX stage we now need singlas to hold Rm adn Rn
    signal Rn_EX      : STD_LOGIC_VECTOR(4 downto 0);
    signal Rm_EX      : STD_LOGIC_VECTOR(4 downto 0);

    -- final values for ALU after forwarding
    signal ALU1_final   : std_logic_vector(63 downto 0);
    signal ALU2_final   : std_logic_vector(63 downto 0);

-- MEM STAGE:
    signal MEM_PIPE_OUTPUT : STD_LOGIC_VECTOR(204 downto 0);

    -- signals for pipe output
    signal Rd_MEM    : STD_LOGIC_VECTOR(4 downto 0);
    signal ReadData2_MEM      : STD_LOGIC_VECTOR(63 downto 0);
    signal ALUresult_MEM   : STD_LOGIC_VECTOR(63 downto 0);
    signal ALUzero_MEM     : STD_LOGIC;
    signal BranchTarget_MEM : STD_LOGIC_VECTOR(63 downto 0);
    signal MemtoReg_MEM    : STD_LOGIC;
    signal MemWrite_MEM    : STD_LOGIC;
    signal MemRead_MEM     : STD_LOGIC;
    signal RegWrite_MEM    : STD_LOGIC;
    signal CBranch_MEM     : STD_LOGIC;
    signal UBranch_MEM     : STD_LOGIC;
    signal CBNZ_MEM        : std_logic;


    -- for DMEM
    signal ReadData_MEM    : STD_LOGIC_VECTOR(63 downto 0);

    -- for final MUX select line
    signal final_mux_select_MEM : STD_LOGIC;


-- WB STAGE:
    signal WB_PIPE_OUTPUT : STD_LOGIC_VECTOR(134 downto 0);

    -- signals for pipe output
    signal Rd_WB    : STD_LOGIC_VECTOR(4 downto 0);
    signal ALUresult_WB   : std_logic_vector(63 downto 0);
    signal ReadData_WB    : std_logic_vector(63 downto 0);
    signal MemtoReg_WB    : std_logic;
    signal RegWrite_WB    : std_logic;

    -- signal for final WB MUX output
    signal  WriteData_WB   : STD_LOGIC_VECTOR(63 downto 0);


    -- constant for immediate 4
    signal immediate4       : STD_LOGIC_VECTOR(63 downto 0);

begin 
    -- set immdeiate 4 value to be used in PC_next calcualtion
    immediate4 <= x"0000000000000004"; -- Constant 4 for PC + 4

-- IF STAGE ///////////////////////////////////////////////////////////////////
    -- PC
    PC_inst : PC port map(
        clk => clk,
        write_enable => PCWrite_enable,
        rst => rst,
        AddressIn => PC_Next, 
        AddressOut => PC_Current
    );

    -- set debug contents for PC
    DEBUG_PC <= PC_Current;

    -- ADD for PC + 4
    ADD_PC4_inst : ADD port map(
        carry_in => '0',    
        in0 => PC_Current,
        in1 => immediate4,
        output => PCplus4_im,
        carry_out => open
    );

    -- Final MUX for PC Next
    MUX64_PCNext_inst : MUX64 port map(
        in0 => PCplus4_im,
        in1 => BranchTarget_MEM,
        sel => final_mux_select_MEM,
        output => PC_Next
    );

    -- IMEM
    IMEM_inst : IMEM port map(
        Address => PC_Current,
        ReadData => Instruction 
    );

    -- set debug contents for instruction
    DEBUG_INSTRUCTION <= Instruction;


    IF_ID_Reg_inst : pipeReg
    generic map(
        WIDTH => 96 -- 32 + 64
    )
    port map(
        clk => clk,
        rst => rst,
        write_enable => IF_ID_Write_enable,
        input => Instruction & PC_Current,
        output => ID_PIPE_OUTPUT
    );

-- ID STAGE ///////////////////////////////////////////////////////////////////

    -- Assign outputs of IF/ID pipeline register
    Instruction_ID <= ID_PIPE_OUTPUT(95 downto 64);
    PC_Current_ID    <= ID_PIPE_OUTPUT(63 downto 0);

    -- Assign Opcode from Instruction
    Opcode_ID <= ID_PIPE_OUTPUT(95 downto 85);

    -- MUX5 for ReadReg2 ID stage
    MUX5_inst : MUX5 port map(
        in0 => Instruction_ID(20 downto 16), 
        in1 => Instruction_ID(4 downto 0), 
        sel => Reg2Loc_ID, 
        output => ReadReg2_im  
    );

    controlMUX_inst : controlMUX port map(
        in0 => CBranch_raw,
        in1 => MemRead_raw,
        in2 => MemtoReg_raw,
        in3 => MemWrite_raw,
        in4 => ALUSrc_raw,
        in5 => RegWrite_raw,
        in6 => UBranch_raw,
        in7 => ALUOp_raw(1),
        in8 => ALUOp_raw(0),
        in9 => CBNZ_raw,
        sel => ControlMuxSelect_signal, 
        out0 => CBranch_ID,
        out1 => MemRead_ID,
        out2 => MemtoReg_ID,
        out3 => MemWrite_ID,
        out4 => ALUSrc_ID,
        out5 => RegWrite_ID,
        out6 => UBranch_ID,
        out7 => ALUOp_ID(1),
        out8 => ALUOp_ID(0),
        out9 => CBNZ_ID
    );

    -- CPUControl ID stage
    CPUControl_inst : CPUControl port map(
        Opcode => Opcode_ID,
        Reg2Loc => Reg2Loc_ID,
        CBranch => CBranch_raw,
        MemRead => MemRead_raw,
        MemtoReg => MemtoReg_raw,
        MemWrite => MemWrite_raw,
        ALUSrc => ALUSrc_raw,
        RegWrite => RegWrite_raw,
        UBranch => UBranch_raw,
        ALUOp => ALUOp_raw,
        CBNZ => CBNZ_raw
    );

    -- Registers ID stage
    registers_inst : registers port map(
        RR1 => Instruction_ID(9 downto 5), 
        RR2 => ReadReg2_im, 
        WR => Rd_WB,  
        WD => WriteData_WB,  
        RegWrite => RegWrite_WB, 
        Clock => clk,
        RD1 => ReadData1_ID, 
        RD2 => ReadData2_ID, 
        DEBUG_TMP_REGS => DEBUG_TMP_REGS, -- REG: 9, 10, 11, 12
        DEBUG_SAVED_REGS => DEBUG_SAVED_REGS -- REG: 19, 20, 21, 22
    );

    -- SignExtend
    SignExtend_inst : SignExtend port map(
        x => Instruction_ID,
        y => signextend_ID
    );

    -- Hazard Detection Unit
    hazardDetection_inst : hazardDetection port map(
        EX_MemRead => MemRead_EX,
        EX_RegisterRt => Rd_EX,
        ID_RegisterRn => Instruction_ID(9 downto 5),
        ID_RegisterRm => ReadReg2_im,
        PCWrite => PCWrite_enable,
        IF_ID_Write => IF_ID_Write_enable,
        ControlMuxSelect => ControlMuxSelect_signal 
    );

    -- StallMUX for stalling Rn,RM and Rd to avoid "forwarding" when not neccesary
    stallMUX_inst : stallMUX port map(
        Rn => Instruction_ID(9 downto 5),
        Rm => ReadReg2_im,
        Rd => Instruction_ID(4 downto 0),
        sel => ControlMuxSelect_signal,
        Rn_out => Rn_ID,
        Rm_out => Rm_ID,
        Rd_out => Rd_ID
    );

    -- debugging pcwrite singal (stall check)
    DEBUG_PC_WRITE_ENABLE <= PCWrite_enable;

    -- ID to EXE Pipeline Register
    ID_EXE_Reg_inst : pipeReg
    generic map(
        WIDTH => 292 -- 5 + 5 + 1 + 11 + 5 + 64 + 64 + 64 + 64 + 2 + 1 + 1 + 1 + 1 + 1 + 1 + 1
    )
    port map(
        clk => clk,
        rst => rst,
        write_enable => '1', -- this pipe reg never stalls
        input => Rm_ID & Rn_ID & CBNZ_ID & Opcode_ID & Rd_ID & signextend_ID & ReadData2_ID & ReadData1_ID &
                PC_Current_ID & ALUOp_ID & ALUSrc_ID & MemtoReg_ID & MemWrite_ID & MemRead_ID & 
                RegWrite_ID & CBranch_ID & UBranch_ID,
        output => EX_PIPE_OUTPUT
    );

-- EX STAGE ///////////////////////////////////////////////////////////////////

    -- Assign outputs of ID/EXE pipeline register
    Rm_EX      <= EX_PIPE_OUTPUT(291 downto 287); -- added for forwarding unit
    Rn_EX      <= EX_PIPE_OUTPUT(286 downto 282); -- added for forwarding unit
    CBNZ_EX        <= EX_PIPE_OUTPUT(281);
    Opcode_EX       <= EX_PIPE_OUTPUT(280 downto 270);
    Rd_EX    <= EX_PIPE_OUTPUT(269 downto 265);
    signextend_EX  <= EX_PIPE_OUTPUT(264 downto 201);
    ReadData2_EX      <= EX_PIPE_OUTPUT(200 downto 137);
    ReadData1_EX      <= EX_PIPE_OUTPUT(136 downto 73);
    PC_Current_EX     <= EX_PIPE_OUTPUT(72 downto 9);
    ALUOp_EX       <= EX_PIPE_OUTPUT(8 downto 7);
    ALUSrc_EX      <= EX_PIPE_OUTPUT(6);
    MemtoReg_EX    <= EX_PIPE_OUTPUT(5);
    MemWrite_EX    <= EX_PIPE_OUTPUT(4);
    MemRead_EX     <= EX_PIPE_OUTPUT(3);
    RegWrite_EX    <= EX_PIPE_OUTPUT(2);
    CBranch_EX     <= EX_PIPE_OUTPUT(1);
    UBranch_EX     <= EX_PIPE_OUTPUT(0);

    -- Forwarding unit
    forwardingUnit_inst : forwardingUnit port map(
        Rm_EX => Rm_EX,
        Rn_EX => Rn_EX,
        Rd_MEM => Rd_MEM,
        RegWrite_MEM => RegWrite_MEM,
        Rd_WB => Rd_WB,
        RegWrite_WB => RegWrite_WB,
        forwardA => forwardA_select,
        forwardB => forwardB_select
    );

    -- debugging outputs for the forwarding select lines
    DEBUG_FORWARDA <= forwardA_select;
    DEBUG_FORWARDB <= forwardB_select;

    -- forwading mux for alu input 1
    forwardA_mux : forwardingMUX port map(
        in0 => ReadData1_EX,
        in1 => ALUresult_MEM,
        in2 => WriteData_WB,
        sel => forwardA_select,
        output => ALU1_final
    );
    
    -- forwading mux for alu input 2
    forwardB_mux : forwardingMUX port map(
        in0 => ReadData2_EX,
        in1 => ALUresult_MEM,
        in2 => WriteData_WB,
        sel => forwardB_select,
        output => forwardingB_im
    );
        
    -- ShiftLeft2
    ShiftLeft2_inst : ShiftLeft2 port map(
        x => signextend_EX,
        y => branchoffset_im
    );

    -- ADD for Branch Target
    ADD_BranchTarget_inst : ADD port map(
        carry_in => '0',
        in0 => PC_Current_EX, 
        in1 => branchoffset_im,
        output => BranchTarget_EX,
        carry_out => open   
    );

    -- MUX64 for ALU second operand
    MUX64_ALU2nd_inst : MUX64 port map(
        in0 => forwardingB_im,
        in1 => signextend_EX,
        sel => ALUSrc_EX,
        output => ALU2_final
    );

    -- ALUControl
    ALUControl_inst : ALUControl port map(
        ALUOp => ALUOp_EX,
        Opcode => Opcode_EX,
        Operation =>  ALUoperation_im
    );

    -- ALU
    ALU_inst : ALU port map(
        in0 => ALU1_final,
        in1 => ALU2_final,
        operation => ALUoperation_im,
        result => ALUresult_EX,
        zero => ALUzero_EX,
        overflow => open
    );

    -- EXE to MEM Pipeline Register
    EXE_MEM_Reg_inst : pipeReg
    generic map(
        WIDTH => 205 -- 1 + 5 + 64 + 64 + 1 + 64 + 1 + 1 + 1 + 1 + 1 + 1
    )
    port map(
        clk => clk,
        rst => rst,
        write_enable => '1', -- this pipe reg never stalls
        input =>  CBNZ_EX & Rd_EX & forwardingB_im & ALUresult_EX & ALUzero_EX & BranchTarget_EX & -- changed ReadData2 to forardingB_im so that it can be 
                MemtoReg_EX & MemWrite_EX & MemRead_EX & RegWrite_EX & CBranch_EX & UBranch_EX,         -- used as writeData input if memWrite is high
        output => MEM_PIPE_OUTPUT
    );

-- MEM STAGE ///////////////////////////////////////////////////////////////////

    -- Assign outputs of EXE/MEM pipeline register
    CBNZ_MEM        <= MEM_PIPE_OUTPUT(204);
    Rd_MEM    <= MEM_PIPE_OUTPUT(203 downto 199);
    ReadData2_MEM      <= MEM_PIPE_OUTPUT(198 downto 135);
    ALUresult_MEM   <= MEM_PIPE_OUTPUT(134 downto 71);
    ALUzero_MEM     <= MEM_PIPE_OUTPUT(70);
    BranchTarget_MEM <= MEM_PIPE_OUTPUT(69 downto 6);
    MemtoReg_MEM    <= MEM_PIPE_OUTPUT(5);
    MemWrite_MEM    <= MEM_PIPE_OUTPUT(4);
    MemRead_MEM     <= MEM_PIPE_OUTPUT(3);
    RegWrite_MEM    <= MEM_PIPE_OUTPUT(2);
    CBranch_MEM     <= MEM_PIPE_OUTPUT(1);
    UBranch_MEM     <= MEM_PIPE_OUTPUT(0);

    -- DMEM
    DMEM_inst : DMEM port map(
        WriteData => ReadData2_MEM,
        Address => ALUresult_MEM,
        MemRead => MemRead_MEM,
        MemWrite => MemWrite_MEM,
        Clock => clk,
        ReadData => ReadData_MEM,
        DEBUG_MEM_CONTENTS => DEBUG_MEM_CONTENTS -- DMEM: 0, 4, 8, 12, 16, 20, 24, 28
    );

    -- Calculation for final MUX select line
    finalMUXSel_inst : finalMUXSelect port map(
        CBranch => CBranch_MEM,
        UBranch => UBranch_MEM,
        ALUzero => ALUzero_MEM,
        CBNZ    => CBNZ_MEM,
        finalMuxSel => final_mux_select_MEM
    );

    -- MEM to WB Pipeline Register
    MEM_WB_Reg_inst : pipeReg
    generic map(
        WIDTH => 135 -- 5 + 64 + 64 + 1 + 1
    )
    port map(
        clk => clk,
        rst => rst,
        write_enable => '1', -- this pipe reg never stalls
        input =>  Rd_MEM & ALUresult_MEM & ReadData_MEM & MemtoReg_MEM & RegWrite_MEM,
        output => WB_PIPE_OUTPUT
    );

-- WB STAGE ///////////////////////////////////////////////////////////////////

    -- Assign outputs of MEM/WB pipeline register
    Rd_WB <= WB_PIPE_OUTPUT(134 downto 130);
    ALUresult_WB <= WB_PIPE_OUTPUT(129 downto 66);
    ReadData_WB <= WB_PIPE_OUTPUT(65 downto 2);
    MemtoReg_WB <= WB_PIPE_OUTPUT(1);
    RegWrite_WB <= WB_PIPE_OUTPUT(0);

    -- DMEM MUX to RegFile WD
    MUX64_DMEMtoReg_inst : MUX64 port map(
        in0 => ALUresult_WB,
        in1 => ReadData_WB,
        sel => MemtoReg_WB,
        output => WriteData_WB
    );

end behavioral;
