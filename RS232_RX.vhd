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

entity RS232_RX is
--  Port ( );
Port (
        Reset     :  in std_logic;
        Clk       :  in std_logic;
        LineRD_in :  in std_logic;

        Valid_out :  out std_logic;
        Store_out :  out std_logic;
        Code_out  :  out std_logic);
end RS232_RX;

architecture Behavioral of RS232_RX is

signal Data_count       :  unsigned(3 downto 0);
signal HalfBitCounter   :  unsigned(7 downto 0);
signal BitCounter       :  unsigned(7 downto 0);
signal rstData_count    :  std_logic;
signal rstHalfBitCounter:  std_logic;
signal rstBitCounter    :  std_logic;
signal to_sample        :  std_logic;

constant PulseEndOfCount  : integer:= 173;
constant First_bitCount   : integer:= 86;

type State is (Idle, StartBit, RcvData, StopBit);
signal CurrentState, NextState : State;

begin

process(LineRD_in,CurrentState,Data_count,to_sample)
  begin
  rstData_count     <='1';
  rstHalfBitCounter <='0';
  rstBitCounter     <='1';


    case CurrentState is
      when Idle =>
         Valid_out  <='0';
         Store_out  <='0';
         Code_out   <=LineRD_in;
         rstBitCounter <='0';
         rstData_count <='0';
         if LineRD_in='0' then
          NextState <= StartBit;
        else
          NextState <= Idle;
        end if;


       when StartBit =>
        Store_out  <='0';
        Code_out <= LineRD_in;
        Valid_out  <='0';
        rstHalfBitCounter <='1';
        if to_sample = '0' then
        NextState <= StartBit;
        rstBitCounter<='0';--counting starts from here
        else
        NextState <= RcvData;
        end if;


       when RcvData =>
        Store_out  <='0';
        Code_out <= LineRD_in;
        if (to_sample ='1' and Data_count /= 8) then
        Valid_out  <='1';
        NextState <= RcvData;
      elsif (to_sample ='1' and Data_count = 8) then
        Valid_out  <='1';
        NextState <= StopBit;
        else
        NextState <= RcvData;
        Valid_out  <='0';
        end if;


       when StopBit =>
       Code_out <= LineRD_in;
       Valid_out  <='0';
       if (to_sample ='1' and LineRD_in ='1' and Data_count=9) then
       Store_out  <='1';
       NextState <= Idle;
       elsif(to_sample = '1' and LineRD_in ='0'and Data_count=9) then
       Store_out  <='0';
       NextState <= Idle;
       else
       Store_out  <='0';
       NextState <=  StopBit;

       end if;


    end case;
  end process;

process(Clk, Reset)
  begin
         if Reset = '0' then
         CurrentState <= Idle;
         BitCounter    <= (others=>'0');
         HalfBitCounter<= (others=>'0');
         Data_count    <= (others=>'0');
         to_sample     <='0';
         elsif rising_edge(Clk) then
         CurrentState <= NextState;
         to_sample <='0';
         if rstHalfBitCounter = '0' then
         HalfBitCounter  <= (others=>'0');
         else
         HalfBitCounter <= HalfBitCounter +1;
         end if;

         if rstBitCounter = '0' then
         BitCounter  <= (others=>'0');
         else
         BitCounter <= BitCounter +1;
         end if;

         if rstData_count = '0' then
         Data_count <= (others=>'0');
         elsif BitCounter = to_unsigned(PulseEndOfCount,8) then
         Data_count <= Data_count+1;
         to_sample <='1';
         BitCounter  <= (others=>'0');
         elsif HalfBitCounter = to_unsigned(First_bitCount,8) then
         to_sample <='1';
         HalfBitCounter  <= (others=>'0');
       end if;
     end if;

end process;

end Behavioral;
