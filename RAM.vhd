LIBRARY IEEE;
USE IEEE.std_logic_1164.all;
USE IEEE.numeric_std.all;

USE work.PIC_pkg.all;

ENTITY RAM IS
PORT (
   Clk      : in    std_logic;
   Reset    : in    std_logic;
   write_en : in    std_logic;
   oe       : in    std_logic;
   address  : in    std_logic_vector(7 downto 0);
   databus  : inout std_logic_vector(7 downto 0);
   Switches : out   std_logic_vector(7 downto 0);
   Temp_L   : out   std_logic_vector(6 downto 0);
   Temp_H   : out   std_logic_vector(6 downto 0)
   );
END RAM;

ARCHITECTURE behavior OF RAM IS

component RAM_spec IS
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
END component;


component RAM_gen IS
PORT (
   Clk      : in    std_logic;
   write_en : in    std_logic;
   oe       : in    std_logic;
   address  : in    std_logic_vector(7 downto 0);
   databus  : inout std_logic_vector(7 downto 0)
   );
END component;

--signal delclaration
signal write_en_spec,write_en_gen,oe_spec,oe_gen :std_logic;
signal address_spec, address_gen : std_logic_vector(7 downto 0);

begin

SpecificRAM: RAM_spec
port map (
   Clk      => Clk,
   Reset    => Reset,
   write_en => write_en,
   oe       => oe,
   Switches => Switches,
   Temp_L   => Temp_L,
   Temp_H   => Temp_H ,
   address  => address,
   databus  => databus

   );

GeneralRAM: RAM_gen
port map (
   Clk      => Clk,
   write_en => write_en,
   oe       => oe,
   address  => address,
   databus  => databus
   );





END behavior;
