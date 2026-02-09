
LIBRARY IEEE;
USE IEEE.std_logic_1164.all;
USE IEEE.numeric_std.all;
USE WORK.RS232_test.all;
USE work.PIC_pkg.all;

entity tb_PICtop is
end tb_PICtop;

architecture TestBench of tb_PICtop is

  component PICtop
    port (
      Reset    : in  std_logic;
      Clk      : in  std_logic;
      RS232_RX : in  std_logic;
      RS232_TX : out std_logic;
      switches : out std_logic_vector(7 downto 0);
    Temp_L      : out std_logic_vector(6 downto 0);   -- Display value for TL
    Temp_H      : out std_logic_vector(6 downto 0));  -- Display value for TH
  end component;

-----------------------------------------------------------------------------
-- Internal signals
-----------------------------------------------------------------------------

  signal Reset    : std_logic;
  signal Clk      : std_logic;
  signal RS232_RX : std_logic;
  signal RS232_TX : std_logic;
  signal switches : std_logic_vector(7 downto 0);
  signal Temp_L     : std_logic_vector(6 downto 0);
  signal Temp_H     : std_logic_vector(6 downto 0);

begin  -- TestBench

  UUT: PICtop
    port map (
        Reset    => Reset,
        Clk      => Clk,
        RS232_RX => RS232_RX,
        RS232_TX => RS232_TX,
        switches => switches,
        Temp_L      => Temp_L ,
        Temp_H      => Temp_H);

-----------------------------------------------------------------------------
-- Reset & clock generator
-----------------------------------------------------------------------------

  Reset <= '0', '1' after 1 us;
--    Reset <= '0', '1' after 75 ns;
--  Reset <= '0' after 1200 us;

  p_clk : PROCESS
  BEGIN
     clk <= '1';
     wait for 25ns;
     clk <= '0';
     wait for 25 ns;
  END PROCESS;

-------------------------------------------------------------------------------
-- Sending some stuff through RS232 port
-------------------------------------------------------------------------------

  SEND_STUFF : process
  begin
     RS232_RX <= '1';
     wait for 40 us;
     

     Transmit(RS232_RX, X"54"); --T   54
     wait for 40 us;

     Transmit(RS232_RX, X"33"); --2
     wait for 40 us;

     Transmit(RS232_RX, X"32"); --2
     --quindi mi mette la temperatura del termostato a 22 (T21)
  

     wait for 40 us;
     
     Transmit(RS232_RX, X"49"); --X"49"  I

     wait for 40 us;
     Transmit(RS232_RX, X"34");--X"34"   4

     wait for 40 us;
     Transmit(RS232_RX, X"31");--"31"   1

   --accende l'interruttore 4
   
     wait for 40 us;

     Transmit(RS232_RX, X"41"); --X"41"  A

     wait for 40 us;
     Transmit(RS232_RX, X"35");--X"35"   5

     wait for 40 us;
     Transmit(RS232_RX, X"32");--"32"   2
     
     
  --metto l'attuatore numero 5 al valore 2
  
     wait for 40 us;

     Transmit(RS232_RX, X"53"); --  S

     wait for 40 us;
     Transmit(RS232_RX, X"54"); --T

     wait for 40 us;
     Transmit(RS232_RX, X"32"); --2
 
  --chiedo la temperatura del termostato
  
   
     wait for 40 us;

     Transmit(RS232_RX, X"53"); --  S

     wait for 40 us;
     Transmit(RS232_RX, X"49"); --I

     wait for 40 us;
     Transmit(RS232_RX, X"34"); --4
 --chiedo l'interruttore 4
     
     
      wait for 40 us;

     Transmit(RS232_RX, X"53"); --  S

     wait for 40 us;
     Transmit(RS232_RX, X"41"); --A

     wait for 40 us;
     Transmit(RS232_RX, X"35"); --5
 
 --chiedo l'attuatore numero 5

     wait;
  end process SEND_STUFF;

end TestBench;
