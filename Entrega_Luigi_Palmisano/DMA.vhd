library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

USE work.PIC_pkg.all;

ENTITY DMA IS
PORT (
   Clk       : in    std_logic;
   Reset     : in    std_logic;
   RCVD_Data : in    std_logic_vector(7 downto 0);
   RX_Full   : in    std_logic;
   RX_Empty  : in    std_logic;
   ACK_out   : in    std_logic;
   TX_RDY    : in    std_logic;
   DMA_ACK   : in    std_logic;
   Send_comm : in    std_logic;
   INT_ACK   : in    std_logic;

   Data_Read  : out   std_logic;
   Valid_D    : out   std_logic;
   TX_Data    : out   std_logic_vector(7 downto 0);
   Address    : out   std_logic_vector(7 downto 0);
   Databus    : inout std_logic_vector(7 downto 0);
   Write_en   : out   std_logic;
   OE         : out   std_logic;
   DMA_RQ     : out   std_logic;
   INT        : out   std_logic;
   READY      : out   std_logic

   );
END DMA;


-- 0,1,2 per i tre bytes della ricezione  MSB in 0 LSB in 3 . Invece 4,5 per i bytes della trasmissione MSB in 4 LSB in 5
--poi scrive 0XFF nel registro 3 della RAM
ARCHITECTURE behavior OF DMA  IS
signal Byte_count       :  unsigned(7 downto 0);
signal rstByte_count    :  std_logic;
signal plus_byte        :  std_logic;

type State is (Idle, wait_for_ack,  write_byte,wait_for_tx,end_of_tx,FF_stage);
signal CurrentState, NextState : State;


begin


  process(RX_Empty,DMA_ACK,ACK_out,CurrentState, Byte_count, Send_comm,RCVD_Data,Databus,TX_RDY,INT_ACK)
    begin
    rstByte_count <='1';
    plus_byte <='0';
    Data_Read <='0';
    Valid_D   <='1';
    TX_Data   <=(others => '0');
    Address   <=(others => '0');
    Write_en  <='0'; --alto   0
    Databus   <=(others => 'Z');
    INT <= '0';
    OE        <='1';--1
    DMA_RQ    <='0';
    READY     <='1';
    NextState <= CurrentState;

      case CurrentState is

--DMA TX dove il processore scrive una risposta nella RAM da mandare all'host(PC) attraverso il TX di RS232
        when wait_for_tx =>
        READY <='0';
        OE <='0';
        TX_Data <= Databus;
        Address  <= std_logic_vector(resize(Byte_count+ 4,8));
        Valid_D   <= '0'; --dico al trasmettitore che il dato che sto per mandargli è valido
--ACK_in se vedi il mux è 0 quando il trasmettitore ha EOT=1 (ovvero TX_RDY_i) e quando riceve che ha in ingresso un bit valido (quindi il suo Valid_D è 0)
--che praticamente è quello in uscita dalla DMA. Allora dice di stare a posto e di poter iniziare la trasmissione e lo fa attraverso Ack_in=0 (quindi l'Ack_out della DMA)
        if ACK_out='0' then  --quindi il trasmettitore mi dice che ha ricevuto correttamente che ha un dato valido all'ingresso (nota che non avviene prima che TX abbia finito di trasmettere)
          NextState <= end_of_tx;
        else
          NextState <= wait_for_tx;
        end if;


          when end_of_tx =>
          if TX_RDY = '1' then
                  if Byte_count < 1  then
                  plus_byte <='1';
                  NextState <= wait_for_tx;
                  else
                  NextState <= Idle;
                  rstByte_count <='0';
                  end if;
          else
          NextState <= end_of_tx;
          end if;

          
        -- DMA RX dove l'host dà un comando da eseguire sui termostati al cliente attraverso l'RX di RS232
        when Idle =>
        if Send_comm='0' then   --We don't have DMA TX
                    if RX_Empty = '0' then --We have DMA RX and don't have DMA TX
                      NextState <= wait_for_ack;
                    else
                      NextState <= Idle;
                    end if;
        else --We have DMA TX so Send_comm=1. Quindi il processore mi dice che posso trasmettere
          NextState <= wait_for_tx;
        end if;


        when wait_for_ack =>
        DMA_RQ    <='1';
        Data_Read <='1';
        if DMA_ACK = '1'  then
          NextState <= write_byte;
          Data_Read <='0';
        else
          NextState <= wait_for_ack;
        end if;


         when write_byte =>
            DMA_RQ    <='1';
            plus_byte <='1';
            Write_en   <='1';
            Address   <= std_logic_vector(Byte_count); --QUI NON SONO SICURISSIMO
            Databus <= RCVD_Data;
                 if Byte_count <2 then
                    NextState <= Idle;
                 else
               NextState <= FF_stage;
                 end if;


            when  FF_stage =>
             INT <= '1';
            if INT_ACK = '1' then
             NextState <= Idle;
             else
              NextState <= FF_stage;
            end if;

            rstByte_count <='0';
         --Se hai raggiunto 3 come contatore resetti altrimenti
         --aspetti che si alzi l'empty e poi vai ad idle facendo plus byte

        end case;

 end process;


  process(Clk, Reset)
    begin
       if Reset = '0' then
         CurrentState <= Idle;
         Byte_count   <= (others=>'0');

       elsif rising_edge(Clk) then
         CurrentState <= NextState;
                  if rstByte_count = '0' then
                    Byte_count <= (others=>'0');
                  elsif plus_byte ='1' then
                    Byte_count <= Byte_count +1;
                  end if;
       end if;

  end process;


END behavior;
