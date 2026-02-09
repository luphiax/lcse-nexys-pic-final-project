
LIBRARY IEEE;
USE IEEE.std_logic_1164.all;
USE IEEE.numeric_std.all;
USE WORK.RS232_test.all;
USE work.PIC_pkg.all;

entity tb_i2c_master is
end tb_i2c_master;

architecture TestBench of tb_i2c_master is

   component i2c_master 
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


-----------------------------------------------------------------------------
-- Internal signals
-----------------------------------------------------------------------------

signal clk_400kHz_sig_tb : std_logic;
signal Reset_sig_tb : std_logic;
signal SDA_sig_tb :std_logic;
signal Data_sensor_H_sig_tb,Data_sensor_L_sig_tb,Data_sensor_FL_sig_tb,Data_sensor_FH_sig_tb : std_logic_vector(6 downto 0);
signal SCL_sig_tb : std_logic;



begin  -- TestBench


  UUT: i2c_master
   port map(
      clk_400kHz => clk_400kHz_sig_tb,
      Reset => Reset_sig_tb,
      SDA => SDA_sig_tb,
      Data_sensor_H => Data_sensor_H_sig_tb,
      Data_sensor_L => Data_sensor_L_sig_tb,
      Data_sensor_FH => Data_sensor_FH_sig_tb,
      Data_sensor_FL => Data_sensor_FL_sig_tb,
      SCL => SCL_sig_tb
  );

-----------------------------------------------------------------------------
-- Reset & clock generator
-----------------------------------------------------------------------------

  Reset_sig_tb <= '0', '1' after 1 us;

  p_clk : PROCESS
  BEGIN
     clk_400kHz_sig_tb <= '1';
     wait for 1.25us;
     clk_400kHz_sig_tb <= '0';
     wait for 1.25 us;
  END PROCESS;


  SEND_STUFF : process
  begin
  SDA_sig_tb <= 'Z';
  wait for 185 us;
  --ACK bit
  SDA_sig_tb <= '0';
  wait for 20 us;
  --I send the sequence 10101010 from sx to dx
  SDA_sig_tb <= '1';
  wait for 20 us;
  SDA_sig_tb <= '0';
  wait for 20 us;
  SDA_sig_tb <= '1';
  wait for 20 us;
  SDA_sig_tb <= '0';
  wait for 20 us;
  SDA_sig_tb <= '1';
  wait for 20 us;
  SDA_sig_tb <= '0';
  wait for 20 us;
  SDA_sig_tb <= '1';
  wait for 20 us;
  SDA_sig_tb <= '0';
  wait for 20 us;
  
  --i wait for his acknowledge giving back the line 
  SDA_sig_tb <= 'Z';
  wait for 20 us;
 
  --and send the LSB 
  --I send the sequence 10101010 from sx to dx
  SDA_sig_tb <= '1';
  wait for 20 us;
  SDA_sig_tb <= '0';
  wait for 20 us;
  SDA_sig_tb <= '1';
  wait for 20 us;
  SDA_sig_tb <= '0';
  wait for 20 us;
  SDA_sig_tb <= '1';
  wait for 20 us;
  SDA_sig_tb <= '0';
  wait for 20 us;
  SDA_sig_tb <= '1';
  wait for 20 us;
  SDA_sig_tb <= '0';
  wait for 20 us;
  
  --i don't need the line anymore
  SDA_sig_tb <= 'Z';
  wait;

  end process SEND_STUFF;

end TestBench;
