library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity PC is -- 64-bit rising-edge triggered register with write-enable and Asynchronous reset
-- For more information on what the PC does, see page 251 in the textbook
port(
     clk          : in  STD_LOGIC; -- Propogate AddressIn to AddressOut on rising edge of clock
     write_enable : in  STD_LOGIC; -- Only write if '1'
     rst          : in  STD_LOGIC; -- Asynchronous reset! Sets AddressOut to 0x0
     AddressIn    : in  STD_LOGIC_VECTOR(63 downto 0); -- Next PC address
     AddressOut   : out STD_LOGIC_VECTOR(63 downto 0) -- Current PC address
);
end PC;


-- behavioral modeling structure becuase we are using process block (sequential logic)
architecture behavioral of PC is
    -- signla to hold the intermediate register address 
    signal registerAddress : std_logic_vector(63 downto 0);
begin

    process(clk, rst)
    begin
        if rst = '1' then -- reset address to 0x0 if rst is high
            registerAddress <= x"0000000000000000";
        elsif rising_edge(clk) then
            if write_enable = '1' then -- if clk has rising edge and write enable is high, update the intermediate address with address in
                registerAddress <= AddressIn; 
            end if;
        end if;
    end process; 

    -- update the address out with whatever the intermediate value is holding
    AddressOut <= registerAddress;
    
end behavioral;
