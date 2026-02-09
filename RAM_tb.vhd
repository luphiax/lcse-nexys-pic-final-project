library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
USE IEEE.numeric_std.all;
USE work.PIC_pkg.all;

entity RAM_tb is
end RAM_tb;
 
architecture Testbench of RAM_tb is
 
    -- Señales para el testbench
    signal clk      : std_logic := '0';
    signal Reset    : std_logic := '0';
    signal databus  : std_logic_vector(7 downto 0):= (others => 'Z');
    signal address  : std_logic_vector(7 downto 0);
    signal write_en : std_logic := '0';
    signal oe       : std_logic := '0'; -- output enable
  --databus := (others =>'Z');
    -- Señales de salida para monitorear la RAM
    signal Switches : std_logic_vector(7 downto 0);
    signal Temp_L   : std_logic_vector(6 downto 0);
    signal Temp_H  : std_logic_vector(6 downto 0);
 
    -- Instancia de la RAM
    component RAM
        port(
            Reset     : in std_logic;
            clk       : in std_logic;
            databus   : inout std_logic_vector(7 downto 0);
            address   : in std_logic_vector(7 downto 0);
            write_en  : in std_logic;
            oe        : in std_logic;
            Switches  : out std_logic_vector(7 downto 0);
            Temp_L    : out std_logic_vector(6 downto 0);
            Temp_H   : out std_logic_vector(6 downto 0)
        );
    end component;
   constant Tclk: time := 1 ns;  -- Clock Period 
begin
 
    -- Generación de la señal de reloj
    process
    begin
        clk <= '0';
        wait for Tclk/2;
        clk <= '1';
        wait for Tclk/2;
    end process;
 
    -- Instancia de la RAM
    uut: RAM
        port map (
            Reset     => Reset,
            clk       => clk,
            databus   => databus,
            address   => address,
            write_en  => write_en,
            oe        => oe,
            Switches  => Switches,
            Temp_L    => Temp_L,
            Temp_H   => Temp_H
        );
 
    -- Proceso de prueba
    process
    begin
        oe <= '1';
        write_en <= '0';

        -- Resetear el sistema
        Reset <= '0';
        wait for 20 ns;
        Reset <= '1';
        -- Escribir un dato en la RAM (dirección 0x41, valor 0x55)
        address <= x"40";
        databus <= x"55";
        write_en <= '1';
        wait for 20 ns;
        write_en <= '0';
 
        -- Leer el dato de la RAM (dirección 0x00)
        oe <= '0';
       wait for 20 ns;
        oe <= '1';
 
        -- Escribir otro dato en la RAM (dirección 0x01, valor 0xAA)
        address <= x"01";
        databus <= x"AA";
        write_en <= '1';
        wait for 20 ns;
        write_en <= '0';
        -- Leer el dato de la RAM (dirección 0x01)
        oe <= '0';
        wait for 20 ns;
        oe <= '1';
        
        address <= x"43";
        databus <= x"06";
        write_en <= '1';
        wait for 20 ns;
        write_en <= '0';
        -- Fin de la simulación
        wait;
    end process;
 
end Testbench;