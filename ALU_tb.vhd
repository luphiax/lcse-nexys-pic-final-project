
LIBRARY IEEE;
USE IEEE.std_logic_1164.all;
USE IEEE.numeric_std.all;

USE work.PIC_pkg.all;

entity ALU_tb is
end ALU_tb;

architecture TestBench of ALU_tb is

component ALU
    port (
        Reset : in std_logic; -- asynnchronous, active low
        Clk : in std_logic; -- Sys clock, 20MHz, rising_edge
        u_instruction : in alu_op; -- u-instructions from CPU
        FlagZ : out std_logic; -- Zero flag
        FlagC : out std_logic; -- Carry flag
        FlagN : out std_logic; -- Nibble carry bit
        FlagE : out std_logic; -- Error flag
        Index_Reg : out std_logic_vector(7 downto 0); -- Index register
        Databus : inout std_logic_vector(7 downto 0) -- System Data bus
        );
end component;

signal Reset    : std_logic;
signal Clk      : std_logic;
signal u_instruction : alu_op;
signal FlagZ, FlagC, FlagN, FlagE  : std_logic;
signal Index_Reg : std_logic_vector(7 downto 0);
signal Databus : std_logic_vector (7 downto 0);

begin  --Testbench

    uut:ALU
        port map(
            Reset => Reset,
            Clk => Clk,
            u_instruction => u_instruction,
            FlagZ => FlagZ,
            FlagC => FlagC,
            FlagN => FlagN,
            FlagE => FlagE,
            Index_Reg => Index_Reg,
            Databus => Databus);


-----------------------------------------------------------------------------
-- Reset & clock generator
-----------------------------------------------------------------------------


    Reset <= '0', '1' after 75 ns;

    p_clk: PROCESS
    begin 
        clk <= '1', '0' after 25 ns;
        wait for 50 ns;
    END PROCESS;


-------------------------------------------------------------------------------
-- Enviar un dato a A, luego a B y hacer cualquier operación, luego sacarlo por databus
-------------------------------------------------------------------------------

    SEND_A_B_ADD : PROCESS
    begin
        wait for 2 ns;
        Databus <= "10100101";
        wait for 10 us;
        u_instruction <= op_lda;
        wait for 10 us;


        wait for 10 us;
        Databus <= "01011010";
        u_instruction <= op_ldb;
        wait for 10 us;
        
        u_instruction <= nop;
        Databus <= (others => 'Z');
        wait for 10 us;
        
        u_instruction <= op_add;
        wait for 10 us;
        
        u_instruction <= nop;
        wait for 10 us;
        
        u_instruction <= op_and;
        wait for 10 us;
        
        u_instruction <= op_or;
        wait for 10 us;
        
        u_instruction <= op_xor;
        wait for 10 us;
        
        u_instruction <= op_oeacc;
        wait;

    end PROCESS SEND_A_B_ADD;

end TestBench;