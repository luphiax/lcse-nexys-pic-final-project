library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity i2c_master is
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
end i2c_master;

architecture Behavioral of i2c_master is
 constant ADT7420_Address   : std_logic_vector(7 downto 0) := "10010111"; --0x4B
 constant R_bit  : std_logic := '1';
 constant ACK1   : std_logic := '0';
 constant NACK   : std_logic := '1';
 signal   tMSB,tMSB_reg, tLSB,tLSB_reg, temp_data_reg, temp_data : std_logic_vector(7 downto 0) := (others => '0');
 signal   SCL_counter   : unsigned(1 downto 0);
 signal   SDA_counter   : unsigned(2 downto 0);
 signal   Data_count    : unsigned(4 downto 0);
 signal   SCL_sig, SDA_sig, enable_SCL, enable_SDA, SDA_ctrl: std_logic;
 

 type state is (Idle,Start,SendAddress,RcvAck,RcvMSB,SendAck1,RcvLSB,SendAck2);
 signal CurrentState, NextState : state;
begin
    --next state process (COMB 1)
process(CurrentState, Data_count, SDA, SDA_counter)
begin
    case CurrentState is
        when Idle =>
        NextState <= Start;
        
        when Start =>
         if SDA_counter < "111" then
          NextState <= Start;
      else
          NextState <= SendAddress;
      end if;

        when SendAddress =>
        if Data_count /= 10 then
            NextState <= SendAddress;
        else 
            NextState <= RcvAck;
        end if;

        
        when RcvAck =>
         --if SDA = '0' then
         --NextState <=RcvAck ;
        --else
        --NextState <=Idle; 
        --end if;
        if Data_count /=11 then
         NextState <= RcvAck;
        else 
         NextState <=RcvMSB;
        end if;
        
        when RcvMSB =>
        if Data_count /= 19 then
            NextState <= RcvMSB;
        else 
            NextState <= SendAck1;
        end if;

        when SendAck1 =>
           if Data_count /= 20 then
            NextState <= SendAck1;
        else 
            NextState <= RcvLSB;
        end if;
        
        when RcvLSB =>
            if Data_count /= 28 then
            NextState <= RcvLSB;
        else 
            NextState <= SendAck2;
        end if;
        
        when SendAck2 =>
            if Data_count /= 29 then
            NextState <= SendAck2;
        else 
            NextState <= Idle;
        end if;
        
        when others =>
        NextState <= Idle;
    end case;
    end process;

 --state & variable  register (FFs)
process(clk_400kHz, Reset)
begin
    if Reset ='0' then
        CurrentState <= Idle;
        tLSB_reg <= (others => '0');
        tMSB_reg <= (others => '0');
        temp_data_reg <= (others => '0');

    elsif clk_400kHz'event and clk_400kHz = '1' then
        CurrentState <= NextState;
        tLSB_reg<=tLSB;
        tMSB_reg<=tMSB;
        temp_data_reg<=temp_data;
    end if;
end process;

--outputs process(COMB2)
process(CurrentState, SDA_counter,Data_count,SCL_sig)
begin
enable_SCL <= '1';
enable_SDA <= '1';
SDA_ctrl  <= '1';
SDA_sig   <= '1';
tMSB <= tMSB_reg; 
tLSB <= tLSB_reg;
temp_data <= temp_data_reg;
    case CurrentState is
        when Idle =>
        enable_SCL <= '0'; 
        enable_SDA <= '0';

        when Start =>
        SDA_sig  <= '0';
        if SDA_counter >= "101" then 
        enable_SCL <= '1';
        else 
        enable_SCL <= '0';
        end if;
        
        when SendAddress =>
        if Data_count /= 10 then
          SDA_sig  <= ADT7420_Address(to_integer(9-Data_count));
        else
          SDA_sig  <= ADT7420_Address(0); --address is a 7 downto 0
        end if;

        when RcvAck =>
        SDA_ctrl  <= '0';
        
        when RcvMSB =>
        SDA_ctrl  <= '0';
        if (SCL_sig ='1' and Data_count <= 18)then
         tMSB(to_integer(18-Data_count)) <= SDA;   
        end if;
        
        when SendAck1 =>
        SDA_sig  <= ACK1;

        when RcvLSB =>
        SDA_ctrl  <= '0';
        if (SCL_sig ='1' and Data_count <= 27)then
        tLSB(to_integer(27-Data_count)) <= SDA;   
        end if;

        when SendAck2 =>
        SDA_sig <=NACK;
        temp_data <= tMSB(6 downto 0) & tLSB(7);
        end case;
end process;



--SCL generation
process(clk_400kHz, Reset)
begin
    if Reset ='0' then
        SCL_sig<='1';
        SCL_counter <= "00";
    elsif clk_400kHz'event and clk_400kHz = '1' then
        if enable_SCL ='1' then
        SCL_counter <= SCL_counter + 1;
        end if;
        if  SCL_counter = "00" and enable_SCL ='1' then 
        SCL_sig <= not (SCL_sig);
        end if; 
    end if;
end process;
SCL <= SCL_sig ;

--SDA generation
process(clk_400kHz ,Reset)
begin
    if Reset ='0' then
        SDA_counter <= "000"; 
        --Data_count <= (others=>'0');
        Data_count<="00001";
    elsif clk_400kHz'event and clk_400kHz = '1' then
        if Data_count = "11101" then --quindi arriva a 29
        Data_count <= "00001";  -- azzera il contatore
        end if; 
        if enable_SDA ='1' then
        SDA_counter <= SDA_counter + 1;
        end if; 
        if  SDA_counter = "111" and enable_SDA ='1' then 
            --if  SDA_counter = "000" and enable_SDA ='1' then 
        Data_count <= Data_count+1;
        end if; 

    end if;
end process;
SDA <= SDA_sig when SDA_ctrl = '1' else 'Z';

    process(temp_data_reg)
        variable decine : integer;
        variable unita  : integer;
        variable decineF : integer;
        variable unitaF  : integer;
        variable t_int  : integer;
        variable f_int  : integer;
    begin
        
        -- Conversione in intero
        t_int := to_integer(unsigned(temp_data_reg));

        f_int := (t_int * 9) / 5 + 32;

        -- Converti in decine e unit�
          decineF := f_int / 10;
          unitaF  := f_int mod 10;
          decine := t_int / 10;
          unita  := t_int mod 10;

        -- Codifica in 7 segmenti
        case decine is
            when 0 => Data_sensor_H <= "0111111";
            when 1 => Data_sensor_H <= "0000110";
            when 2 => Data_sensor_H <= "1011011";
            when 3 => Data_sensor_H <= "1001111";
            when 4 => Data_sensor_H <= "1100110";
            when 5 => Data_sensor_H <= "1101101";
            when 6 => Data_sensor_H <= "1111101";
            when 7 => Data_sensor_H <= "0000111";
            when 8 => Data_sensor_H <= "1111111";
            when 9 => Data_sensor_H <= "1101111";
            when others => Data_sensor_H <= "0000000";
        end case;

        case unita is
            when 0 => Data_sensor_L <= "0111111";
            when 1 => Data_sensor_L <= "0000110";
            when 2 => Data_sensor_L <= "1011011";
            when 3 => Data_sensor_L <= "1001111";
            when 4 => Data_sensor_L <= "1100110";
            when 5 => Data_sensor_L <= "1101101";
            when 6 => Data_sensor_L <= "1111101";
            when 7 => Data_sensor_L <= "0000111";
            when 8 => Data_sensor_L <= "1111111";
            when 9 => Data_sensor_L <= "1101111";
            when others => Data_sensor_L <= "0000000";
        end case;

            case decineF is
            when 0 => Data_sensor_FH <= "0111111";
            when 1 => Data_sensor_FH <= "0000110";
            when 2 => Data_sensor_FH <= "1011011";
            when 3 => Data_sensor_FH <= "1001111";
            when 4 => Data_sensor_FH <= "1100110";
            when 5 => Data_sensor_FH <= "1101101";
            when 6 => Data_sensor_FH <= "1111101";
            when 7 => Data_sensor_FH <= "0000111";
            when 8 => Data_sensor_FH <= "1111111";
            when 9 => Data_sensor_FH <= "1101111";
            when others => Data_sensor_FH <= "0000000";
        end case;

        case unitaF is
            when 0 => Data_sensor_FL <= "0111111";
            when 1 => Data_sensor_FL <= "0000110";
            when 2 => Data_sensor_FL <= "1011011";
            when 3 => Data_sensor_FL <= "1001111";
            when 4 => Data_sensor_FL <= "1100110";
            when 5 => Data_sensor_FL <= "1101101";
            when 6 => Data_sensor_FL <= "1111101";
            when 7 => Data_sensor_FL <= "0000111";
            when 8 => Data_sensor_FL <= "1111111";
            when 9 => Data_sensor_FL <= "1101111";
            when others => Data_sensor_FL <= "0000000";
        end case;
    end process;
end Behavioral;