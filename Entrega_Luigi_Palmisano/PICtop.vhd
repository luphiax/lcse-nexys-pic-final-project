


LIBRARY IEEE;
USE IEEE.std_logic_1164.all;
USE IEEE.numeric_std.all;
USE work.PIC_pkg.all;

entity PICtop is
  port (
    Reset       : in  std_logic;           -- Asynchronous, active low
    Clk         : in  std_logic;           -- System clock, 20 MHz, rising_edge


    RS232_RX    : in  std_logic;           -- RS232 RX line
    RS232_TX    : out std_logic;           -- RS232 TX line
    switches    : out std_logic_vector(7 downto 0);   -- Switch status bargraph
    Temp_L      : out std_logic_vector(6 downto 0);   -- Display value for TL
    Temp_H      : out std_logic_vector(6 downto 0));  -- Display value for TH

end PICtop;


architecture behavior of PICtop is

  -----------------------------------------------------------------------
  --  RS232
  ------------------------------------------------------------------------

  component RS232top
    port (
      Reset     : in  std_logic;
      Clk       : in  std_logic;
      Data_in   : in  std_logic_vector(7 downto 0);
      Valid_D   : in  std_logic;
      Ack_in    : out std_logic;
      TX_RDY    : out std_logic;
      TD        : out std_logic;
      RD        : in  std_logic;
      Data_out  : out std_logic_vector(7 downto 0);
      Data_read : in  std_logic;
      Full      : out std_logic;
      Empty     : out std_logic);
  end component;

  ------------------------------------------------------------------------
  -- RAM
  ------------------------------------------------------------------------

   component RAM
    port (
      Clk      : in    std_logic;
      Reset    : in    std_logic;
      write_en : in    std_logic;
      oe       : in    std_logic;
      address  : in    std_logic_vector(7 downto 0);
      databus  : inout std_logic_vector(7 downto 0);
      Switches : out std_logic_vector(7 downto 0);
      Temp_L   : out std_logic_vector(6 downto 0);
      Temp_H   : out std_logic_vector(6 downto 0));
  end component;

  ------------------------------------------------------------------------
  --  DMA
  ------------------------------------------------------------------------

   component DMA
    port ( Reset 		: in STD_LOGIC;
           Clk 	 		: in STD_LOGIC;
           RCVD_Data 	: in STD_LOGIC_VECTOR (7 downto 0);
           RX_Full 		: in STD_LOGIC;
           RX_Empty     : in STD_LOGIC;
           Data_Read 	: out STD_LOGIC;
           ACK_out 		: in STD_LOGIC;
           TX_RDY 		: in STD_LOGIC;
           Valid_D 		: out STD_LOGIC;
           TX_Data 		: out STD_LOGIC_VECTOR (7 downto 0);
           Address 		: out STD_LOGIC_VECTOR (7 downto 0);
           Databus 		: inout STD_LOGIC_VECTOR (7 downto 0);
           Write_en 	: out STD_LOGIC;
           OE 			  : out STD_LOGIC;
           DMA_RQ 		: out STD_LOGIC;
           INT_ACK 		: in STD_LOGIC;
           INT        : out STD_LOGIC;
           DMA_ACK 		: in STD_LOGIC;
           Send_comm 	: in STD_LOGIC;
           READY 		: out STD_LOGIC	);
  end component;


  ------------------------------------------------------------------------
  --  ALU
  ------------------------------------------------------------------------
component ALU
PORT (
   Clk           : in    std_logic;
   Reset         : in    std_logic;
   u_instruction       : in    alu_op;
   Databus       : inout std_logic_vector(7 downto 0);
   Save          : in  std_logic;
   RETI          : in  std_logic;
   Index_Reg   : out   std_logic_vector (7 downto 0); --Conexión directa del registro de índice a la unidad decodificadora de instrucciones
   FlagZ       : out   std_logic; --"Zero", vale "1" si el ACCado de la última operación fue cero o la última comparación fue verdadera
--   FlagC       : out   std_logic; --Bit de acarreo de la suma, vale "1" cuando la suma o la resta se desbordan
--   FlagN       : out   std_logic; --Bit de acarreo de "nibble", vale "1" cuando existe acarreo entre los "nibbles" (medio byte)
   FlagE       : out   std_logic  );

end component;


component ROM
port (
  Instruction     : out std_logic_vector(11 downto 0);  -- Instruction bus
  Program_counter : in  std_logic_vector(11 downto 0));

end component;




component CPU
port ( Reset : in  STD_LOGIC;
       Clk : in  STD_LOGIC;
       ROM_Data : in  STD_LOGIC_VECTOR (11 downto 0);
       ROM_Addr : out  STD_LOGIC_VECTOR (11 downto 0);
       RAM_Addr : out  STD_LOGIC_VECTOR (7 downto 0);
       RAM_Write : out  STD_LOGIC;
       RAM_OE : out  STD_LOGIC;
       Databus : inout  STD_LOGIC_VECTOR (7 downto 0);
       DMA_RQ : in  STD_LOGIC;
       DMA_ACK : out  STD_LOGIC;
       SEND_comm : out  STD_LOGIC;
       DMA_READY : in  STD_LOGIC;
       Alu_op : out  alu_op;
       Index_Reg : in  STD_LOGIC_VECTOR (7 downto 0);
       INT : in STD_LOGIC;  
       INT_ACK : out STD_LOGIC; 
       Save  : out STD_LOGIC;
       RETI  : out STD_LOGIC;   
       FlagZ : in  STD_LOGIC;
 --      FlagC : in  STD_LOGIC;
 --      FlagN : in  STD_LOGIC;
       FlagE : in  STD_LOGIC);
end component;  







  -- RS232 y DMA
signal   i_write_en:    std_logic;                            -- Signals needed to access directly to the RAM (read/write)
signal    i_oe:         std_logic;                            -- Signals needed to access directly to the RAM (read/write)
signal    i_address:    std_logic_vector(7 downto 0);          -- Signals needed to access directly to the RAM (read/write)
signal databus:         std_logic_vector(7 downto 0);       -- Signals needed to access directly to the RAM (read/write)
  --  i_send        : in  std_logic;                            -- Indicates the DMA to send the RAM positions 4 y 5 (CPU response)


    signal TX_Data      : STD_LOGIC_VECTOR (7 downto 0);
	signal RCVD_Data    : STD_LOGIC_VECTOR (7 downto 0);
	signal address      : STD_LOGIC_VECTOR (7 downto 0);
	signal Valid_D      : STD_LOGIC;
	signal Ack_out      : STD_LOGIC;
	signal TX_RDY       : STD_LOGIC;
	signal Data_Read    : STD_LOGIC;
	signal Full         : STD_LOGIC;
	signal Empty        : STD_LOGIC;
	signal Write_en     : STD_LOGIC;
	signal OE           : STD_LOGIC;
    signal DMA_RQ       : STD_LOGIC;
    signal DMA_ACK      : STD_LOGIC;
    signal Send_comm    : STD_LOGIC;
    signal READY        : STD_LOGIC;

    signal write_en_mem, oe_mem, i_address_req, i_send   : STD_LOGIC;
    signal address_mem  : STD_LOGIC_VECTOR(7 downto 0);


--ALU, CPU, ROM
signal ROM_Data :  STD_LOGIC_VECTOR (11 downto 0);
signal ROM_Addr :  STD_LOGIC_VECTOR (11 downto 0);
signal RAM_Addr :  STD_LOGIC_VECTOR (7 downto 0);
signal RAM_Write :  STD_LOGIC;
signal RAM_OE :  STD_LOGIC;
signal DMA_READY :  STD_LOGIC;
signal u_instruction :  alu_op;
signal Alu_op :  alu_op;
signal Index_Reg :  STD_LOGIC_VECTOR (7 downto 0);
signal FlagZ :  STD_LOGIC;
signal FlagC :  STD_LOGIC;
signal FlagN :  STD_LOGIC;
signal FlagE :  STD_LOGIC;
signal Instruction     : std_logic_vector(11 downto 0);  -- Instruction bus
signal Program_counter : std_logic_vector(11 downto 0);
signal RETI : std_logic;
signal INT_ACK : std_logic;
signal Save : std_logic; 
signal INT     : std_logic;

begin  -- behavior

  RS232_PHY: RS232top
    port map (
        Reset     => Reset,
        Clk       =>  Clk ,
        Data_in   => TX_Data,
        Valid_D   => Valid_D,
        Ack_in    => Ack_out,
        TX_RDY    => TX_RDY,
        TD        => RS232_TX,
        RD        => RS232_RX,
        Data_out  => RCVD_Data,
        Data_read => Data_read,
        Full      => Full,
        Empty     => Empty);

  RAM_PHY: RAM
    port map (
        Clk      =>  Clk ,
        Reset    => Reset,
        write_en => write_en_mem,
        oe       => oe_mem,
        address  => address_mem,
        databus  => databus,
        Switches => switches,
        Temp_L   => Temp_L,
        Temp_H   => Temp_H );

   DMA_PHY: DMA
    port map (
        Clk       =>  Clk ,
        Reset     => Reset,
        RCVD_Data => RCVD_Data,
        RX_Full   => Full,
        RX_Empty  => Empty,
        Data_Read => Data_Read,
        ACK_out   => ACK_out,
        TX_RDY    => TX_RDY,
        Valid_D   => Valid_D,
        TX_Data   => TX_Data,
        Address   => address,-------NON LO SO
        Databus   => databus,
        Write_en  =>  write_en,  ------------NON LO SO
        OE        => oe,  -----------NON LO SO
        DMA_RQ    => DMA_RQ,
        DMA_ACK   => DMA_ACK,
        Send_comm => Send_comm,
        INT       => INT,
        INT_ACK       => INT_ACK,
        READY     => READY );


      ALU_PHY: ALU
        port map (
        Clk           =>  Clk ,
        Reset         => Reset,
        u_instruction        => u_instruction,
        Databus      => Databus,
        Save   =>       Save,
        RETI   =>       RETI,
        Index_Reg   => Index_Reg,--Conexión directa del registro de índice a la unidad decodificadora de instrucciones
        FlagZ       => FlagZ, --"Zero", vale "1" si el ACCado de la última operación fue cero o la última comparación fue verdadera
  --      FlagC       => FlagC , --Bit de acarreo de la suma, vale "1" cuando la suma o la resta se desbordan
  --      FlagN       => FlagN, --Bit de acarreo de "nibble", vale "1" cuando existe acarreo entre los "nibbles" (medio byte)
        FlagE      =>  FlagE  --Error, vale "1" cuando se llega a algún ACCado inesperado en la ALU
        );

      ROM_PHY: ROM
        port map (
        Instruction      => Instruction,  -- Instruction bus
        Program_counter =>  Program_counter
        );

        CPU_PHY: CPU
          port map (
                 Reset => Reset,
                 Clk =>  Clk ,
                 ROM_Data => Instruction,
                 ROM_Addr => Program_counter,
                 RAM_Addr => i_address, ----NON LO SO
                 RAM_Write => i_write_en,
                 RAM_OE => i_oe,   -----------NON LO SO
                 Databus =>databus  ,
                 DMA_RQ =>DMA_RQ ,
                 DMA_ACK => DMA_ACK ,
                 SEND_comm => Send_comm ,
                 DMA_READY =>  READY ,
                 Alu_op =>  u_instruction ,
                 Index_Reg => Index_Reg,
                 Save   => Save,
                 RETI   => RETI,
                 INT => INT,
                 INT_ACK => INT_ACK,
                 FlagZ =>FlagZ ,
     --            FlagC =>  FlagC,
    --             FlagN => FlagN,
                 FlagE => FlagE
          );



------ (1) SIGNALS USED TO GIVE CONTROL OF THE DATABUS TO THE DMA WHEN NEEDED
   --    process(reset, clk)
   --    begin

  --    if reset='0' then
  --      DMA_ACK <= '0';
  --      Send_comm <= '0';
  --   elsif clk'event and clk='1' then
  --      DMA_ACK <= DMA_RQ;
  --     Send_comm <= i_send and (READY);
  --     end if;
  --  end process;

------ (2) ADDITIONAL MULTIPLEXERS TO READ/WRITE DIRECTLY IN RAM
   i_address_req <= i_write_en or not(i_oe);
   address_mem <= i_address when (i_address_req = '1') else address;
   write_en_mem <= i_write_en or write_en;
  oe_mem <= ( (i_oe and oe) or (write_en_mem) );   -- oe is active low (expression has been simplified)



         --oe_mem <= not( (not(i_oe) or not(oe)) and not(write_en_mem) );


end behavior;
