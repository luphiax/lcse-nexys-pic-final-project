------------------------------------------------------
-- Autor: Juan Antonio LÃ³pez MartÃ­n
-- Departamento de IngenierÃ­a ElectrÃ³nica 
------------------------------------------------------ 

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity nexys_PIC is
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
end nexys_PIC;

architecture a_behavior of nexys_PIC is

    component clk_wiz_0
        port (
          reset     : in  std_logic;
          clk_in1   : in  std_logic;
          clk_out1  : out  std_logic;
          locked    : out std_logic);
    end component;

    component i2c_master is 
          Port (
        clk_400kHz        : in std_logic;
        Reset             : in std_logic;
        SDA               : inout std_logic;
        Data_sensor_H     : out std_logic_vector(6 downto 0);
        Data_sensor_L     : out std_logic_vector(6 downto 0);
        Data_sensor_FH    : out std_logic_vector(6 downto 0);
        Data_sensor_FL    : out std_logic_vector(6 downto 0);
        SCL               : out std_logic
    );
    end component;

    component rgb_driver is
    Port ( clk : in STD_LOGIC;
    Temp_L1 : in std_logic_vector(6 downto 0);
    Temp_H1 : in std_logic_vector(6 downto 0);
    led0_r : out STD_LOGIC;
    led0_g : out STD_LOGIC;
    led0_b : out STD_LOGIC;
    led1_r : out STD_LOGIC;
    led1_g : out STD_LOGIC;
    led1_b : out STD_LOGIC);
    end component;


component Fahrenheit_converter is
    Port (
    F_Temp_L     : out std_logic_vector(6 downto 0);
    F_Temp_H     : out std_logic_vector(6 downto 0);
    Temp_L2     : in std_logic_vector(6 downto 0);
    Temp_H2     : in std_logic_vector(6 downto 0));
end component; 



    component PICtop is
  port (
    Reset       : in  std_logic;           -- Asynchronous, active low
    Clk         : in  std_logic;           -- System clock, 20 MHz, rising_edge
    RS232_RX    : in  std_logic;           -- RS232 RX line
    RS232_TX    : out std_logic;           -- RS232 TX line
    switches    : out std_logic_vector(7 downto 0);   -- Switch status bargraph
    Temp_L     :  out std_logic_vector(6 downto 0);   -- Display value for T_STAT
    Temp_H     :  out std_logic_vector(6 downto 0));  -- Display activation for T_STAT
  end component;

    signal clk_div      : std_logic := '0';
    signal counter_400k : unsigned(5 downto 0) := (others => '0'); -- 6 bit (max 63)
    signal reset, reset_p : std_logic;
    signal clk : std_logic;
    signal contador : UNSIGNED(31 downto 0); 
    signal flag : std_logic;
    signal clk_400kHz_sig: std_logic;

    signal switches  : std_logic_vector(7 downto 0); 
    signal RD, TD  : std_logic;  
    signal Data_sensor_FL_sig : std_logic_vector(6 downto 0);
    signal Data_sensor_FH_sig : std_logic_vector(6 downto 0);
    signal Data_sensor_L_sig  : std_logic_vector(6 downto 0);
    signal Data_sensor_H_sig  : std_logic_vector(6 downto 0);
    signal Temp_L_sig : std_logic_vector(6 downto 0);
    signal Temp_H_sig : std_logic_vector(6 downto 0);
    signal F_Temp_L_sig : std_logic_vector(6 downto 0);
    signal F_Temp_H_sig : std_logic_vector(6 downto 0);
begin

-- 1.Botones
     reset <= not(SW(15));      -- Button UP     => Reset (active low)

    RD <= UART_TXD_IN;
    UART_RXD_OUT <= TD;   

-- 2.Datos de entrada y salida
     LED(15 downto 8) <= switches;
    
    CA <= not(Temp_H_sig(0)) when contador(15)='0' and contador(14)='0' and SW(0)='0' and SW(1)='0' else
    not(Temp_L_sig(0)) when contador(15)='0' and contador(14)='1'and SW(0)='0'and SW(1)='0' else
    '0'  when contador(15)='1' and contador(14)='0'and SW(0)='0'and SW(1)='0' else
    '0'  when contador(15)='1' and contador(14)='1'and SW(0)='0'and SW(1)='0'else
    not(F_Temp_H_sig(0)) when contador(15)='0' and contador(14)='0'and SW(0)='1'and SW(1)='0' else
    not(F_Temp_L_sig(0)) when contador(15)='0' and contador(14)='1' and SW(0)='1'and SW(1)='0'else
    '0'  when contador(15)='1' and contador(14)='0'and SW(0)='1'and SW(1)='0' else
    '0'  when contador(15)='1' and contador(14)='1'and SW(0)='1'and SW(1)='0' else
    
    not( Data_sensor_H_sig(0)) when contador(15 downto 14)="00" and SW(1 downto 0)="10" else
    not( Data_sensor_L_sig(0)) when contador(15 downto 14)="01" and SW(1 downto 0)="10" else
    '0' when contador(15 downto 14)="10" and SW(1 downto 0)="10" else
    '0'  when contador(15 downto 14)="11" and SW(1 downto 0)="10" else 
    not(Data_sensor_FH_sig(0)) when contador(15 downto 14)="00" and SW(1 downto 0)="11" else
    not(Data_sensor_FL_sig(0)) when contador(15 downto 14)="01" and SW(1 downto 0)="11"else
    '0'  when contador(15 downto 14)="10" and SW(1 downto 0)="11" else
    '0'  when contador(15 downto 14)="11" and SW(1 downto 0)="11" else '1';

    CB <= not(Temp_H_sig(1)) when contador(15)='0' and contador(14)='0'and SW(0)='0'and SW(1)='0' else
    not(Temp_L_sig(1)) when contador(15)='0' and contador(14)='1' and SW(0)='0'and SW(1)='0'else
    '0'  when contador(15)='1' and contador(14)='0'and SW(0)='0'and SW(1)='0' else
    '1'  when contador(15)='1' and contador(14)='1'and SW(0)='0'and SW(1)='0'else
    not(F_Temp_H_sig(1)) when contador(15)='0' and contador(14)='0'and SW(0)='1'and SW(1)='0' else
    not(F_Temp_L_sig(1)) when contador(15)='0' and contador(14)='1'and SW(0)='1'and SW(1)='0' else
    '0'  when contador(15)='1' and contador(14)='0'and SW(0)='1'and SW(1)='0' else
    '1'  when contador(15)='1' and contador(14)='1'and SW(0)='1'and SW(1)='0' else   
    
    not( Data_sensor_H_sig(1)) when contador(15 downto 14)="00" and SW(1 downto 0)="10" else
    not( Data_sensor_L_sig(1)) when contador(15 downto 14)="01" and SW(1 downto 0)="10" else
    '0' when contador(15 downto 14)="10" and SW(1 downto 0)="10" else
    '1'  when contador(15 downto 14)="11" and SW(1 downto 0)="10" else 
    not(Data_sensor_FH_sig(1)) when contador(15 downto 14)="00" and SW(1 downto 0)="11" else
    not(Data_sensor_FL_sig(1)) when contador(15 downto 14)="01" and SW(1 downto 0)="11"else
    '0'  when contador(15 downto 14)="10" and SW(1 downto 0)="11" else
    '1'  when contador(15 downto 14)="11" and SW(1 downto 0)="11" else '1';


    CC <= not(Temp_H_sig(2)) when contador(15)='0' and contador(14)='0'and SW(0)='0'and SW(1)='0' else
    not(Temp_L_sig(2)) when contador(15)='0' and contador(14)='1'and SW(0)='0'and SW(1)='0' else
    '1'  when contador(15)='1' and contador(14)='0' and SW(0)='0'and SW(1)='0'else
    '1'  when contador(15)='1' and contador(14)='1'and SW(0)='0'and SW(1)='0'else
    not(F_Temp_H_sig(2)) when contador(15)='0' and contador(14)='0'and SW(0)='1'and SW(1)='0' else
    not(F_Temp_L_sig(2)) when contador(15)='0' and contador(14)='1'and SW(0)='1'and SW(1)='0' else
    '1'  when contador(15)='1' and contador(14)='0'and SW(0)='1'and SW(1)='0' else
    '1'  when contador(15)='1' and contador(14)='1'and SW(0)='1'and SW(1)='0' else
    
    not( Data_sensor_H_sig(2)) when contador(15 downto 14)="00" and SW(1 downto 0)="10" else
    not( Data_sensor_L_sig(2)) when contador(15 downto 14)="01" and SW(1 downto 0)="10" else
    '1' when contador(15 downto 14)="10" and SW(1 downto 0)="10" else
    '1'  when contador(15 downto 14)="11" and SW(1 downto 0)="10" else 
    not(Data_sensor_FH_sig(2)) when contador(15 downto 14)="00" and SW(1 downto 0)="11" else
    not(Data_sensor_FL_sig(2)) when contador(15 downto 14)="01" and SW(1 downto 0)="11"else
    '1'  when contador(15 downto 14)="10" and SW(1 downto 0)="11" else
    '1'  when contador(15 downto 14)="11" and SW(1 downto 0)="11" else '1';

    CD <= not(Temp_H_sig(3)) when contador(15)='0' and contador(14)='0'and SW(0)='0'and SW(1)='0' else
    not(Temp_L_sig(3)) when contador(15)='0' and contador(14)='1'and SW(0)='0' and SW(1)='0'else
    '1'  when contador(15)='1' and contador(14)='0'and SW(0)='0'and SW(1)='0' else
    '0'  when contador(15)='1' and contador(14)='1'and SW(0)='0'and SW(1)='0'else
    not(F_Temp_H_sig(3)) when contador(15)='0' and contador(14)='0'and SW(0)='1'and SW(1)='0' else
    not(F_Temp_L_sig(3)) when contador(15)='0' and contador(14)='1'and SW(0)='1'and SW(1)='0' else
    '1'  when contador(15)='1' and contador(14)='0'and SW(0)='1'and SW(1)='0' else
    '1'  when contador(15)='1' and contador(14)='1'and SW(0)='1'and SW(1)='0'else 
   
    not( Data_sensor_H_sig(3)) when contador(15 downto 14)="00" and SW(1 downto 0)="10" else
    not( Data_sensor_L_sig(3)) when contador(15 downto 14)="01" and SW(1 downto 0)="10" else
    '1' when contador(15 downto 14)="10" and SW(1 downto 0)="10" else
    '0'  when contador(15 downto 14)="11" and SW(1 downto 0)="10" else 
    not(Data_sensor_FH_sig(3)) when contador(15 downto 14)="00" and SW(1 downto 0)="11" else
    not(Data_sensor_FL_sig(3)) when contador(15 downto 14)="01" and SW(1 downto 0)="11"else
    '1'  when contador(15 downto 14)="10" and SW(1 downto 0)="11" else
    '1'  when contador(15 downto 14)="11" and SW(1 downto 0)="11" else '1';
    
    CE <= not(Temp_H_sig(4)) when contador(15)='0' and contador(14)='0'and SW(0)='0'and SW(1)='0' else
    not(Temp_L_sig(4)) when contador(15)='0' and contador(14)='1'and SW(0)='0'and SW(1)='0' else
    '1'  when contador(15)='1' and contador(14)='0'and SW(0)='0'and SW(1)='0' else
    '0'  when contador(15)='1' and contador(14)='1'and SW(0)='0'and SW(1)='0'else
    not(F_Temp_H_sig(4)) when contador(15)='0' and contador(14)='0'and SW(0)='1'and SW(1)='0' else
    not(F_Temp_L_sig(4)) when contador(15)='0' and contador(14)='1'and SW(0)='1'and SW(1)='0' else
    '1'  when contador(15)='1' and contador(14)='0'and SW(0)='1'and SW(1)='0' else
    '0'  when contador(15)='1' and contador(14)='1'and SW(0)='1'and SW(1)='0'else 
    
    not( Data_sensor_H_sig(4)) when contador(15 downto 14)="00" and SW(1 downto 0)="10" else
    not( Data_sensor_L_sig(4)) when contador(15 downto 14)="01" and SW(1 downto 0)="10" else
    '1' when contador(15 downto 14)="10" and SW(1 downto 0)="10" else
    '0'  when contador(15 downto 14)="11" and SW(1 downto 0)="10" else 
    not(Data_sensor_FH_sig(4)) when contador(15 downto 14)="00" and SW(1 downto 0)="11" else
    not(Data_sensor_FL_sig(4)) when contador(15 downto 14)="01" and SW(1 downto 0)="11"else
    '1'  when contador(15 downto 14)="10" and SW(1 downto 0)="11" else
    '0'  when contador(15 downto 14)="11" and SW(1 downto 0)="11" else '1';

    CF <= not(Temp_H_sig(5)) when contador(15)='0' and contador(14)='0'and SW(0)='0'and SW(1)='0' else
    not(Temp_L_sig(5)) when contador(15)='0' and contador(14)='1'and SW(0)='0'and SW(1)='0' else
    '0'  when contador(15)='1' and contador(14)='0'and SW(0)='0'and SW(1)='0' else
    '0'  when contador(15)='1' and contador(14)='1'and SW(0)='0'and SW(1)='0'else
    not(F_Temp_H_sig(5)) when contador(15)='0' and contador(14)='0'and SW(0)='1'and SW(1)='0' else
    not(F_Temp_L_sig(5)) when contador(15)='0' and contador(14)='1'and SW(0)='1'and SW(1)='0' else
    '0'  when contador(15)='1' and contador(14)='0' and SW(0)='1'and SW(1)='0'else
    '0'  when contador(15)='1' and contador(14)='1'and SW(0)='1'and SW(1)='0'else 
    
    not( Data_sensor_H_sig(5)) when contador(15 downto 14)="00" and SW(1 downto 0)="10" else
    not( Data_sensor_L_sig(5)) when contador(15 downto 14)="01" and SW(1 downto 0)="10" else
    '0' when contador(15 downto 14)="10" and SW(1 downto 0)="10" else
    '0'  when contador(15 downto 14)="11" and SW(1 downto 0)="10" else 
    not(Data_sensor_FH_sig(5)) when contador(15 downto 14)="00" and SW(1 downto 0)="11" else
    not(Data_sensor_FL_sig(5)) when contador(15 downto 14)="01" and SW(1 downto 0)="11"else
    '0'  when contador(15 downto 14)="10" and SW(1 downto 0)="11" else
    '0'  when contador(15 downto 14)="11" and SW(1 downto 0)="11" else '1';


    CG <= not(Temp_H_sig(6)) when contador(15)='0' and contador(14)='0'and SW(0)='0'and SW(1)='0' else
    not(Temp_L_sig(6)) when contador(15)='0' and contador(14)='1'and SW(0)='0'and SW(1)='0' else
    '0'  when contador(15)='1' and contador(14)='0'and SW(0)='0' and SW(1)='0'else
    '1'  when contador(15)='1' and contador(14)='1'and SW(0)='0'and SW(1)='0'else
    not(F_Temp_H_sig(6)) when contador(15)='0' and contador(14)='0'and SW(0)='1'and SW(1)='0' else
    not(F_Temp_L_sig(6)) when contador(15)='0' and contador(14)='1'and SW(0)='1'and SW(1)='0' else
    '0'  when contador(15)='1' and contador(14)='0' and SW(0)='1'and SW(1)='0'else
    '0'  when contador(15)='1' and contador(14)='1'and SW(0)='1'and SW(1)='0'else 
    
    not( Data_sensor_H_sig(6)) when contador(15 downto 14)="00" and SW(1 downto 0)="10" else
    not( Data_sensor_L_sig(6)) when contador(15 downto 14)="01" and SW(1 downto 0)="10" else
    '0' when contador(15 downto 14)="10" and SW(1 downto 0)="10" else
    '1'  when contador(15 downto 14)="11" and SW(1 downto 0)="10" else 
    not(Data_sensor_FH_sig(6)) when contador(15 downto 14)="00" and SW(1 downto 0)="11" else
    not(Data_sensor_FL_sig(6)) when contador(15 downto 14)="01" and SW(1 downto 0)="11"else
    '0'  when contador(15 downto 14)="10" and SW(1 downto 0)="11" else
    '0'  when contador(15 downto 14)="11" and SW(1 downto 0)="11" else '1';
      
    DP <= '1';
    AN(7 downto 4) <= "1111";
    AN(3)<='0' when contador(15)='0' and contador(14)='0' else '1';
    AN(2)<='0' when contador(15)='0' and contador(14)='1' else '1';
    AN(1)<='0' when contador(15)='1' and contador(14)='0' else '1';
    AN(0)<='0' when contador(15)='1' and contador(14)='1' else '1';
    


-- Instantiation
  reset_p <= not reset;
    clk_20MHz : clk_wiz_0 PORT MAP(
        reset => reset_p,
        clk_in1 => CLK100MHz,
        clk_out1 => clk,
        locked => open);

        I2C: i2c_master PORT MAP(
        clk_400kHz => clk_400kHz_sig,
        Reset => reset, 
        SDA => TMP_SDA,
        Data_sensor_H =>  Data_sensor_H_sig,
        Data_sensor_L =>  Data_sensor_L_sig,
        Data_sensor_FH => Data_sensor_FH_sig,
        Data_sensor_FL => Data_sensor_FL_sig,
        SCL => TMP_SCL
        );

    UUT : PICtop PORT MAP(
        Reset      => reset, 
        Clk        => clk,
        RS232_RX   => RD,
        RS232_TX   => TD,
        switches   => switches,
        Temp_L     => Temp_L_sig,
        Temp_H     => Temp_H_sig
         );

         FAR: Fahrenheit_converter PORT MAP(
              F_Temp_L    => F_Temp_L_sig,
              F_Temp_H    => F_Temp_H_sig,
              Temp_L2     => Temp_L_sig,
              Temp_H2     => Temp_H_sig
         );

         RGB: rgb_driver PORT MAP(
          clk        => CLK100MHz,
          Temp_L1     => Temp_L_sig,
          Temp_H1     => Temp_H_sig,
          led0_r       => led0_r1,
          led0_g       => led0_g1,
          led0_b       => led0_b1,
          led1_r       => led1_r1,
          led1_g       => led1_g1,
          led1_b       => led1_b1
         ); 

-- 6.Procesos adicionales 
    -- Contador para hacer el barrido de los datos en los displays
    process(reset, clk)
    begin
      if reset='0' then
        contador <= (others => '0');
      elsif clk'event and clk='1' then
          contador <= contador + 1;
          if contador >= 100000000 then
            contador <= (others => '0');
          end if; 
      end if;
    end process;      
             


process(reset,clk)
begin
  if reset ='0' then 
    counter_400k <= (others => '0');
  elsif rising_edge(clk) then
        if  counter_400k = 24 then  -- 25 cicli ? met� periodo
            counter_400k <= (others => '0');
            clk_div <= not clk_div; -- toggle
        else
            counter_400k <= counter_400k + 1;
        end if;
    end if;
end process;
--clk_400kHz_sig <='0'; 
clk_400kHz_sig <= clk_div;	  
    
end a_behavior;
