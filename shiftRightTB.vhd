library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_ShiftRight is
end tb_ShiftRight;

architecture sim of tb_ShiftRight is
  signal x     : std_logic_vector(63 downto 0) := (others => '0');
  signal y     : std_logic_vector(63 downto 0);
  signal shamt : std_logic_vector(63 downto 0) := (others => '0');

  -- expected value
  signal expected : std_logic_vector(63 downto 0);
begin
  -- DUT instantiation
  DUT: entity work.ShiftRight
    port map(
      x     => x,
      shamt => shamt,
      y     => y
    );

  stim: process
  begin
    -- Test 1: shift by 0 (no change)
    x <= x"0123_4567_89AB_CDEF";
    shamt <= (others => '0');
    wait for 1 ns;
    expected <= x"0123_4567_89AB_CDEF";
    wait for 5 ns;
    assert (y = expected)
      report "Test 1 failed: shift RIGHT by 0" severity error;

    -- Test 2: shift by 1
    shamt <= (others => '0');
    wait for 1 ns;
    shamt(5 downto 0) <= std_logic_vector(to_unsigned(1,6));
    wait for 1 ns;
    expected <= std_logic_vector(shift_right(unsigned(x), 1));
    wait for 5 ns;
    assert (y = expected)
      report "Test 2 failed: shift RIGHT by 1" severity error;

    -- Test 3: shift by 8
    shamt <= (others => '0');
    wait for 1 ns;
    shamt(5 downto 0) <= std_logic_vector(to_unsigned(8,6));
    wait for 1 ns;
    expected <= std_logic_vector(shift_right(unsigned(x), 8));
    wait for 5 ns;
    assert (y = expected)
      report "Test 3 failed: shift RIGHT by 8" severity error;

    -- Test 4: shift by 16 (new X)
    x <= x"F0F0_F0F0_0F0F_0F0F";
    shamt <= (others => '0');
    wait for 1 ns;
    shamt(5 downto 0) <= std_logic_vector(to_unsigned(16,6));
    wait for 1 ns;
    expected <= std_logic_vector(shift_right(unsigned(x), 16));
    wait for 5 ns;
    assert (y = expected)
      report "Test 4 failed: shift RIGHT by 16" severity error;

    -- Test 5: shift by 31 (all ones)
    x <= (others => '1');
    shamt <= (others => '0');
    wait for 1 ns;
    shamt(5 downto 0) <= std_logic_vector(to_unsigned(31,6));
    wait for 1 ns;
    expected <= std_logic_vector(shift_right(unsigned(x), 31));
    wait for 5 ns;
    assert (y = expected)
      report "Test 5 failed: shift RIGHT by 31" severity error;

    -- Test 6: shift by 63 (MSB moves to LSB)
    x <= x"8000_0000_0000_0000"; -- MSB=1
    shamt <= (others => '0');
    wait for 1 ns;
    shamt(5 downto 0) <= std_logic_vector(to_unsigned(63,6));
    wait for 1 ns;
    expected <= std_logic_vector(shift_right(unsigned(x), 63));
    wait for 5 ns;
    assert (y = expected)
      report "Test 6 failed: shift RIGHT by 63" severity error;

    report "All ShiftRight tests passed." severity note;
    wait;
  end process;
end sim;
