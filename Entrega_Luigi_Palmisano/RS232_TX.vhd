----------------------------------------------------------------------------------
-- Company:
-- Engineer:
--
-- Create Date: 09/17/2024 03:07:58 PM
-- Design Name:
-- Module Name: TX - Behavioral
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
use IEEE.NUMERIC_STD.ALL;
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity RS232_TX is
--  Port ( );
Port (
        Reset     :  in std_logic;
        Clk       :  in std_logic;
        Start     :  in std_logic;
        Data      :  in std_logic_vector(7 downto 0);

        TX        :  out std_logic;
        EOT       :  out std_logic); --Indica el final de una transmisión, activa a nivel alto.
end RS232_TX;

architecture Behavioral of RS232_TX is

signal Data_count       :  unsigned(3 downto 0);
signal Pulse_width      :  unsigned(7 downto 0);
signal rstPulse_width   :  std_logic;
signal rstData_count    :  std_logic;

constant PulseEndOfCount  : integer:= 173;

type State is (Idle, StartBit, SendData, StopBit);
signal CurrentState, NextState : State;

begin

process(Start,CurrentState, Data, Data_count)
  begin
  rstPulse_width<='1';
  rstData_count <='1';

    case CurrentState is
      when Idle =>
         EOT <= '1';
         TX  <= '1';
         rstPulse_width<='0';
         rstData_count <='0';
          if Start = '1' then
          NextState <= StartBit;
        else
          NextState <= Idle;
        end if;


       when StartBit =>
          EOT <= '0';
          TX <=  '0';
          if Data_count /=1 then
          NextState <= StartBit;
      else
          NextState <= SendData;
        end if;


       when SendData =>
        EOT <= '0';
        if Data_count /= 9 then
        TX <= Data(to_integer(Data_count)-1);
        NextState <= SendData;

        else --quindi passato tbit
        TX <= Data(7);
        NextState <= StopBit;
      end if;


       when StopBit =>
         EOT <= '0';
         TX <=  '1';
         if Data_count /=10 then
         NextState <= StopBit;
     else
         NextState <= Idle;
     end if;
    end case;
  end process;


process(Clk, Reset)
  begin
         if Reset = '0' then
         CurrentState <= Idle;
         Pulse_width  <= (others=>'0');
         Data_count   <= (others=>'0');
         elsif rising_edge(Clk) then
         CurrentState <= NextState;

         if rstPulse_width = '0' then
         Pulse_width  <= (others=>'0');
         else
         Pulse_width <= Pulse_width +1;
         end if;

         if rstData_count = '0' then
         Data_count <= (others=>'0');
         elsif Pulse_width = to_unsigned(PulseEndOfCount,8) then
         Data_count <= Data_count+1;
         Pulse_width  <= (others=>'0');
       end if;
     end if;

end process;

end Behavioral;
