
LIBRARY IEEE;
USE IEEE.std_logic_1164.all;
USE IEEE.numeric_std.all;
USE WORK.RS232_test.all;
USE work.PIC_pkg.all;

entity tb_Nexys_PIC is
end tb_Nexys_PIC;

architecture TestBench of tb_Nexys_PIC is


component nexys_PIC 
  port (
    
	-- Puertos PMOD de usuario (x4)
	JA 				: inout STD_LOGIC_VECTOR(2 downto 1);    
	
    --Interfaz USB-RS232
    UART_TXD_IN     : in  STD_LOGIC;
    UART_RXD_OUT    : out  STD_LOGIC;
   -- UART_CTS        : in  STD_LOGIC;
   -- UART_RTS        : in  STD_LOGIC;

---------------------------------------------------------------------------------------
	-- Displays 7 segmentos (x8)
    CA                 : out  STD_LOGIC;    
    CB                 : out  STD_LOGIC;    
    CC                 : out  STD_LOGIC;    
    CD                 : out  STD_LOGIC;    
    CE                 : out  STD_LOGIC;    
    CF                 : out  STD_LOGIC;    
    CG                 : out  STD_LOGIC;    
    DP                 : out  STD_LOGIC;    
    AN                 : out  STD_LOGIC_VECTOR(7 downto 0);    


-- Interruptores (x16) y LEDs
   SW                 : in   STD_LOGIC_VECTOR(15 downto 0);    
   LED                : out  STD_LOGIC_VECTOR(15 downto 0);   

-- RGB LEDS   
led0_r1 : out STD_LOGIC;
led0_g1 : out STD_LOGIC;
led0_b1 : out STD_LOGIC;
led1_r1 : out STD_LOGIC;
led1_g1 : out STD_LOGIC;
led1_b1 : out STD_LOGIC;

TMP_SDA : inout std_logic;
TMP_SCL : out std_logic;

   -- Reloj de la FPGA
    CLK100MHZ        : in   STD_LOGIC

   

	 );  
end component;
-----------------------------------------------------------------------------
-- Internal signals
-----------------------------------------------------------------------------

  signal Reset    : std_logic;
  signal Clk      : std_logic;
  signal JA_sig 	: STD_LOGIC_VECTOR(2 downto 1); 
  signal UART_TXD_IN_sig, UART_RXD_OUT_sig : std_logic;
  signal CA_sig,CB_sig,CC_sig, CD_sig, CE_sig, CF_sig,CG_sig, DP_sig: std_logic;
  signal AN_sig :STD_LOGIC_VECTOR(7 downto 0); 
  signal SW_sig  :STD_LOGIC_VECTOR(12 downto 0);    
  signal LED_sig :STD_LOGIC_VECTOR(15 downto 0); 
  signal led0_r1_sig : STD_LOGIC;
  signal led0_g1_sig : STD_LOGIC;
  signal led0_b1_sig : STD_LOGIC;
  signal led1_r1_sig : STD_LOGIC;
  signal led1_g1_sig : STD_LOGIC;
  signal led1_b1_sig : STD_LOGIC;
  signal TMP_SDA_sig : std_logic;
  signal TMP_SCL_sig : std_logic;
  signal sel_display :STD_LOGIC_VECTOR(1 downto 0);
  
begin  -- TestBench

 

  UUT: nexys_PIC
  port map (
    	JA 				 =>JA_sig,   
	
    --Interfaz USB-RS232
    UART_TXD_IN     =>UART_TXD_IN_sig,
    UART_RXD_OUT    =>UART_rXD_OUT_sig,

---------------------------------------------------------------------------------------
	-- Displays 7 segmentos (x8)
    CA                 =>CA_sig,    
    CB                 =>CB_sig,    
    CC                 =>CC_sig,    
    CD                 =>CD_sig,    
    CE                 =>CE_sig,    
    CF                 =>CF_sig,    
    CG                 =>CG_sig,    
    DP                 =>DP_sig,    
    AN                 =>AN_sig,

-- Interruptores (x16) y LEDs
   SW(14 downto 2)     =>SW_sig,
   SW(1 downto 0)      =>sel_display,
   SW(15)              =>Reset,
   LED                 =>LED_sig,   

-- RGB LEDS   
led0_r1 =>led0_r1_sig,
led0_g1 =>led0_g1_sig,
led0_b1 =>led0_b1_sig,
led1_r1 =>led1_r1_sig,
led1_g1 =>led1_g1_sig,
led1_b1 =>led1_b1_sig,

TMP_SDA  => TMP_SDA_sig,
TMP_SCL  =>TMP_SCL_sig,

  CLK100MHZ        =>Clk );

  SW_sig<=(others => '0');
-----------------------------------------------------------------------------
-- Reset & clock generator
-----------------------------------------------------------------------------

  Reset <= '1', '0' after 1 us;

  --generation of 100MHz clock
  p_clk : PROCESS
  BEGIN
     clk <= '1';
     wait for 5 ns;
     clk <= '0';
     wait for 5 ns;
  END PROCESS;

  --display process
process 
begin
  sel_display<="00";
  wait for 600 us;
  sel_display<="01";
  wait for 20 us;
  sel_display<="10";
  wait for 20 us;
  sel_display<="11";
  wait;
end process;

-------------------------------------------------------------------------------
-- Sending some stuff through RS232 port
-------------------------------------------------------------------------------

  SEND_STUFF : process
  begin
     UART_TXD_IN_sig <= '1';
     wait for 40 us;
     

     Transmit(UART_TXD_IN_sig, X"54"); --T   54
     wait for 40 us;

     Transmit(UART_TXD_IN_sig, X"33"); --2
     wait for 40 us;

     Transmit(UART_TXD_IN_sig, X"32"); --2
     --quindi mi mette la temperatura del termostato a 22 (T21)
  

     wait for 40 us;
     
     Transmit(UART_TXD_IN_sig, X"49"); --X"49"  I

     wait for 40 us;
     Transmit(UART_TXD_IN_sig, X"34");--X"34"   4

     wait for 40 us;
     Transmit(UART_TXD_IN_sig, X"31");--"31"   1

   --accende l'interruttore 4
   
     wait for 40 us;

     Transmit(UART_TXD_IN_sig, X"41"); --X"41"  A

     wait for 40 us;
     Transmit(UART_TXD_IN_sig, X"35");--X"35"   5

     wait for 40 us;
     Transmit(UART_TXD_IN_sig, X"32");--"32"   2
     
     
  --metto l'attuatore numero 5 al valore 2
  
     wait for 40 us;

     Transmit(UART_TXD_IN_sig, X"53"); --  S

     wait for 40 us;
     Transmit(UART_TXD_IN_sig, X"54"); --T

     wait for 40 us;
     Transmit(UART_TXD_IN_sig, X"32"); --2
 
  --chiedo la temperatura del termostato
  
   
     wait for 40 us;

     Transmit(UART_TXD_IN_sig, X"53"); --  S

     wait for 40 us;
     Transmit(UART_TXD_IN_sig, X"49"); --I

     wait for 40 us;
     Transmit(UART_TXD_IN_sig, X"34"); --4
 --chiedo l'interruttore 4
     
     
      wait for 40 us;

     Transmit(UART_TXD_IN_sig, X"53"); --  S

     wait for 40 us;
     Transmit(UART_TXD_IN_sig, X"41"); --A

     wait for 40 us;
     Transmit(UART_TXD_IN_sig, X"35"); --5
 
 --chiedo l'attuatore numero 5
     wait;
  end process SEND_STUFF;

 SEND_STUFF1 : process
 begin
  TMP_SDA_sig <= 'Z';
  wait for 185.57 us;
  --ACK bit
  TMP_SDA_sig <= '0';
  wait for 20 us;
  --I send the sequence 10101010 from sx to dx
  TMP_SDA_sig <= '1';
  wait for 20 us;
  TMP_SDA_sig <= '0';
  wait for 20 us;
  TMP_SDA_sig <= '1';
  wait for 20 us;
  TMP_SDA_sig <= '0';
  wait for 20 us;
  TMP_SDA_sig <= '1';
  wait for 20 us;
  TMP_SDA_sig <= '0';
  wait for 20 us;
  TMP_SDA_sig <= '1';
  wait for 20 us;
  TMP_SDA_sig <= '0';
  wait for 20 us;
  
  --i wait for his acknowledge giving back the line 
  TMP_SDA_sig <= 'Z';
  wait for 20 us;
 
  --and send the LSB 
  --I send the sequence 10101010 from sx to dx
  TMP_SDA_sig <= '1';
  wait for 20 us;
  TMP_SDA_sig <= '0';
  wait for 20 us;
  TMP_SDA_sig <= '1';
  wait for 20 us;
  TMP_SDA_sig <= '0';
  wait for 20 us;
  TMP_SDA_sig <= '1';
  wait for 20 us;
  TMP_SDA_sig <= '0';
  wait for 20 us;
  TMP_SDA_sig <= '1';
  wait for 20 us;
  TMP_SDA_sig <= '0';
  wait for 20 us;
  
  --i don't need the line anymore
  TMP_SDA_sig <= 'Z';
  wait;
  end process SEND_STUFF1;

end TestBench;
