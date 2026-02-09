LIBRARY IEEE;
USE IEEE.std_logic_1164.all;
USE IEEE.numeric_std.all;

USE work.PIC_pkg.all;

ENTITY RAM_gen IS
PORT (
   Clk      : in    std_logic;
   write_en : in    std_logic;
   oe       : in    std_logic;
   address  : in    std_logic_vector(7 downto 0);
   databus  : inout std_logic_vector(7 downto 0)
   );
END RAM_gen;

ARCHITECTURE behavior OF RAM_gen IS
--0 to 191
  type RAM_mem is array (64 to 255) of std_logic_vector (7 downto 0);
  --from 0x40 to 0xFF there are 192 Bytes.
  signal RAM_content: RAM_mem;



  begin
Gen_ram: process (clk)
      begin
          if rising_edge (clk) then
            if (write_en = '1' and UNSIGNED(address) >= TO_UNSIGNED(64, 8))   then    -- Write enable signal
                  RAM_content (to_integer(unsigned(address))) <= databus;
              end if;
          end if;
      end process;


      databus <= RAM_content (to_integer(unsigned(address))) when (oe = '0' and  UNSIGNED(address) >= TO_UNSIGNED(64, 8)) else (others => 'Z');
-----------------------------------------------------------------------

END behavior;
