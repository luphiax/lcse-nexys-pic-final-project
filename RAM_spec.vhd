
LIBRARY IEEE;
USE IEEE.std_logic_1164.all;
USE IEEE.numeric_std.all;

USE work.PIC_pkg.all;

ENTITY RAM_spec IS
PORT (
   Clk      : in    std_logic;
   Reset    : in    std_logic;
   write_en : in    std_logic;
   oe       : in    std_logic;
   Switches : out   std_logic_vector(7 downto 0);
   Temp_L   : out   std_logic_vector(6 downto 0);
   Temp_H   : out   std_logic_vector(6 downto 0);
   address  : in    std_logic_vector(7 downto 0);
   databus  : inout std_logic_vector(7 downto 0)
   );
END RAM_spec;

ARCHITECTURE behavior OF RAM_spec IS

  type RAM_mem is array (0 to 63) of std_logic_vector (7 downto 0);
  --from 0x00 to 0x3F there are 64 Bytes.
  signal RAM_content: RAM_mem;

  
  begin
Spec_ram: process (clk,Reset)
      begin
if Reset ='0' then
for i in 0 to 63 loop
      if i = 49 then  --49 corresponds to 0x31
          RAM_content(i) <= "00100101";  --25 default value of Temperature in BCD
      else
          RAM_content(i) <= (others =>'0');
      end if;
end loop;
elsif rising_edge (clk) then
      if (write_en = '1' and UNSIGNED(address) < TO_UNSIGNED(64, 8))  then    -- Write enable signal
          RAM_content (to_integer(unsigned(address))) <= databus;
      end if;
end if;
end process;

databus <= RAM_content (to_integer(unsigned(address))) when (oe = '0' and  UNSIGNED(address) < TO_UNSIGNED(64, 8)) else (others => 'Z');

Switches(0)<=RAM_content(16)(0); --0x10
Switches(1)<=RAM_content(17)(0);
Switches(2)<=RAM_content(18)(0);
Switches(3)<=RAM_content(19)(0);
Switches(4)<=RAM_content(20)(0);
Switches(5)<=RAM_content(21)(0);
Switches(6)<=RAM_content(22)(0);
Switches(7)<=RAM_content(23)(0); --0x17 status of switches

-------------------------------------------------------------------------
-- Decodificador de BCD a 7 segmentos
-------------------------------------------------------------------------
 with RAM_content(49)(7 downto 4) select --49 = address 0x31 where we find Thermostat temperature
 Temp_H <=
    "0111111" when "0000",  -- 0
    "0000110" when "0001",  -- 1
    "1011011" when "0010",  -- 2
    "1001111" when "0011",  -- 3
    "1100110" when "0100",  -- 4
    "1101101" when "0101",  -- 5
    "1111101" when "0110",  -- 6
    "0000111" when "0111",  -- 7
    "1111111" when "1000",  -- 8
    "1101111" when "1001",  -- 9
    "1111001" when others;  -- E (error)
-------------------------------------------------------------------------

with RAM_content(49)(3 downto 0) select --49 = address 0x31
Temp_L <=
   "0111111" when "0000",  -- 0
   "0000110" when "0001",  -- 1
   "1011011" when "0010",  -- 2
   "1001111" when "0011",  -- 3
   "1100110" when "0100",  -- 4
   "1101101" when "0101",  -- 5
   "1111101" when "0110",  -- 6
   "0000111" when "0111",  -- 7
   "1111111" when "1000",  -- 8
   "1101111" when "1001",  -- 9
   "1111001" when others;  -- E (error)
-------------------------------------------------------------------------

-----------------------------------------------------------------------


END behavior;
