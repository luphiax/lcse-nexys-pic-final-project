----------------------------------------------------------------------------------
-- Company:
-- Engineer:
--
-- Create Date: 09/12/2024 04:13:24 PM
-- Design Name:
-- Module Name: shift_register - Behavioral
-- Project Name:
-- Target Devices:
-- Tool Versions:
-- Description:
--
-- Dependencies:
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
--
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity ShiftRegister is
Port (D,Enable,Reset,Clk: in std_logic;
Q: out std_logic_vector (7 downto 0));
end ShiftRegister;

architecture Behavioral of ShiftRegister is
signal z: std_logic_vector (7 downto 0);
begin
    process (Clk, Reset)
    begin
        if Reset = '0' then
            z <= (others => '0');
        elsif rising_edge(Clk) then
            if Enable = '1' then
                z(7) <= D;
                z(6 downto 0) <= z(7 downto 1);
            end if;
        end if;
    end process;

    Q <= z;
end Behavioral;
