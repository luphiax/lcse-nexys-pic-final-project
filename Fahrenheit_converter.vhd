library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Fahrenheit_converter is
    Port (
        F_Temp_L : out std_logic_vector(6 downto 0);
        F_Temp_H : out std_logic_vector(6 downto 0);
        Temp_L2  : in  std_logic_vector(6 downto 0);
        Temp_H2  : in  std_logic_vector(6 downto 0)
    );
end Fahrenheit_converter;

architecture Behavioral of Fahrenheit_converter is
    signal T_val_L, T_val_H : unsigned(3 downto 0);
    signal T_val            : unsigned(7 downto 0);
    signal T_val_F          : unsigned(13 downto 0);
begin

    process(Temp_L2, Temp_H2)
        variable decine : integer;
        variable unita  : integer;
        variable t_int  : integer;
        variable f_int  : integer;
    begin
        -- Decode cifre BCD da display a 7 segmenti
        case Temp_L2 is
            when "0111111" => T_val_L <= "0000"; -- 0
            when "0000110" => T_val_L <= "0001"; -- 1
            when "1011011" => T_val_L <= "0010"; -- 2
            when "1001111" => T_val_L <= "0011"; -- 3
            when "1100110" => T_val_L <= "0100"; -- 4
            when "1101101" => T_val_L <= "0101"; -- 5
            when "1111101" => T_val_L <= "0110"; -- 6
            when "0000111" => T_val_L <= "0111"; -- 7
            when "1111111" => T_val_L <= "1000"; -- 8
            when "1101111" => T_val_L <= "1001"; -- 9
            when others    => T_val_L <= "0000"; -- errore
        end case;

        case Temp_H2 is
            when "0111111" => T_val_H <= "0000"; -- 0
            when "0000110" => T_val_H <= "0001"; -- 1
            when "1011011" => T_val_H <= "0010"; -- 2
            when "1001111" => T_val_H <= "0011"; -- 3
            when "1100110" => T_val_H <= "0100"; -- 4
            when "1101101" => T_val_H <= "0101"; -- 5
            when "1111101" => T_val_H <= "0110"; -- 6
            when "0000111" => T_val_H <= "0111"; -- 7
            when "1111111" => T_val_H <= "1000"; -- 8
            when "1101111" => T_val_H <= "1001"; -- 9
            when others    => T_val_H <= "0000"; -- errore
        end case;

        -- Calcolo temperatura in gradi Celsius
        T_val <= T_val_H * 10 + T_val_L;

        -- Conversione in intero
        t_int := to_integer(T_val);

        -- Formula �F = �C * 9 / 5 + 32
        f_int := (t_int * 9) / 5 + 32;

        -- Converti in decine e unit�
          decine := f_int / 10;
          unita  := f_int mod 10;

        -- Codifica in 7 segmenti
        case decine is
            when 0 => F_Temp_H <= "0111111";
            when 1 => F_Temp_H <= "0000110";
            when 2 => F_Temp_H <= "1011011";
            when 3 => F_Temp_H <= "1001111";
            when 4 => F_Temp_H <= "1100110";
            when 5 => F_Temp_H <= "1101101";
            when 6 => F_Temp_H <= "1111101";
            when 7 => F_Temp_H <= "0000111";
            when 8 => F_Temp_H <= "1111111";
            when 9 => F_Temp_H <= "1101111";
            when others => F_Temp_H <= "0000000";
        end case;

        case unita is
            when 0 => F_Temp_L <= "0111111";
            when 1 => F_Temp_L <= "0000110";
            when 2 => F_Temp_L <= "1011011";
            when 3 => F_Temp_L <= "1001111";
            when 4 => F_Temp_L <= "1100110";
            when 5 => F_Temp_L <= "1101101";
            when 6 => F_Temp_L <= "1111101";
            when 7 => F_Temp_L <= "0000111";
            when 8 => F_Temp_L <= "1111111";
            when 9 => F_Temp_L <= "1101111";
            when others => F_Temp_L <= "0000000";
        end case;
    end process;

end Behavioral;
