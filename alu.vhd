library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ALU is
-- Implement: AND, OR, ADD (signed), SUBTRACT (signed)
-- as described in Section 4.4 in the textbook.
-- The functionality of each instruction can be found on the 'ARM Reference Data' sheet at the
--    front of the textbook (or the Green Card pdf on Canvas).
port(
     in0       : in     STD_LOGIC_VECTOR(63 downto 0);
     in1       : in     STD_LOGIC_VECTOR(63 downto 0);
     operation : in     STD_LOGIC_VECTOR(3 downto 0);
     result    : buffer STD_LOGIC_VECTOR(63 downto 0);
     zero      : buffer STD_LOGIC;
     overflow  : buffer STD_LOGIC
    );
end ALU;

architecture behavioral of ALU is

    component ADD is
    port(
        carry_in : in STD_LOGIC;
        in0    : in  STD_LOGIC_VECTOR(63 downto 0);
        in1    : in  STD_LOGIC_VECTOR(63 downto 0);
        output : out STD_LOGIC_VECTOR(63 downto 0);
        carry_out : out STD_LOGIC
    );
    end component;

    component ShiftRight is 
    port(
        x : in  STD_LOGIC_VECTOR(63 downto 0);
        shamt : std_logic_vector(63 downto 0);
        y : out STD_LOGIC_VECTOR(63 downto 0) 
    );
    end component;

    component ShiftLeft is 
    port(
        x : in  STD_LOGIC_VECTOR(63 downto 0);
        shamt : std_logic_vector(63 downto 0);
        y : out STD_LOGIC_VECTOR(63 downto 0) 
    );
    end component;


    -- new signals for the LSL and LSR instruction results
    signal shiftLeft_result : std_logic_vector(63 downto 0);
    signal shiftRight_result : std_logic_vector(63 downto 0);

    -- signals for addition outputs
    signal add_result : STD_LOGIC_VECTOR(63 downto 0);
    signal add_carry_out : STD_LOGIC;

    -- signals for subtraction outputs
    signal sub_result : STD_LOGIC_VECTOR(63 downto 0);
    signal sub_carry_out : STD_LOGIC;

    -- signal to hold the negative version of in1 (for twos compliment)
    signal in1_neg : STD_LOGIC_VECTOR(63 downto 0);

begin

    in1_neg <= not in1;  -- two's complement negation for subtraction

    -- port maps for the adder and subtracter
    adder_add : ADD port map(carry_in => '0', in0 => in0, in1 => in1, output => add_result, carry_out => add_carry_out);
    adder_sub : ADD port map(carry_in => '1', in0 => in0, in1 => in1_neg, output => sub_result, carry_out => sub_carry_out);

    -- port maps for the logical shifters
    LSL : shiftLeft port map(x => in0, shamt => in1, y => shiftLeft_result);
    LSR : shiftRight port map(x => in0, shamt => in1, y => shiftRight_result);

    process(operation, in0, in1, add_result, sub_result, shiftLeft_result, shiftRight_result)
        -- using variables so that we can collect all outputs before assigning to signals at onceand within a single process
        -- I was having issues with my result getting old values when using temp signals
        variable tmp_result : STD_LOGIC_VECTOR(63 downto 0) := (others => '0');
        variable tmp_overflow : STD_LOGIC;
    begin
        case operation is
            when "0000" =>  -- AND or ANDI
                tmp_result := in0 and in1;
                tmp_overflow := '0';
            when "0001" =>  -- OR or ORRI
                tmp_result := in0 or in1;
                tmp_overflow := '0';
            when "0010" =>  -- ADD
                tmp_result := add_result;
                -- calculate overflow for signed addition
                if (in0(63) = in1(63)) and (add_result(63) /= in0(63)) then
                    tmp_overflow := '1';
                else
                    tmp_overflow := '0';
                end if;
            when "0110" =>  -- SUBTRACT
                tmp_result := sub_result;
                -- calculate overflow for signed subtraction
                if (in0(63) /= in1(63)) and (sub_result(63) /= in0(63)) then
                    tmp_overflow := '1';
                else
                    tmp_overflow := '0';
                end if;
            when "0111" =>  -- added this during this lab as I frogot about it fro the other labs (super important for CBZ)
                tmp_result := in1;
                tmp_overflow := '0';
            when "1000" => -- LSL
                tmp_result := shiftLeft_result;
                tmp_overflow := '0';
            when "1001" => -- LSR
                tmp_result := shiftRight_result;
                tmp_overflow := '0';
            when others =>
                -- undefined operation case so overflow and result are unknown
                tmp_result := (others => 'U');
                tmp_overflow := 'U';
        end case;

        -- give the temp results clculated above to the actual output signals
        result <= tmp_result;
        overflow <= tmp_overflow;

        -- set zero flag
        if tmp_result = x"0000000000000000" then
            zero <= '1';
        else
            zero <= '0';
        end if;
    end process;
end behavioral;
