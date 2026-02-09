
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

USE work.PIC_pkg.all;

ENTITY ALU IS
PORT (
   Clk           : in    std_logic;
   Reset         : in    std_logic;
   u_instruction        : in    alu_op;
   Databus       : inout std_logic_vector(7 downto 0);
   Save          : in  std_logic;
   RETI          : in  std_logic;
   Index_Reg   : out   std_logic_vector (7 downto 0); --Conexión directa del registro de índice a la unidad decodificadora de instrucciones
    FlagZ       : out   std_logic; --"Zero", vale "1" si el ACCado de la última operación fue cero o la última comparación fue verdadera
--   FlagC       : out   std_logic; --Bit de acarreo de la suma, vale "1" cuando la suma o la resta se desbordan
--   FlagN       : out   std_logic; --Bit de acarreo de "nibble", vale "1" cuando existe acarreo entre los "nibbles" (medio byte)
   FlagE       : out   std_logic  --Error, vale "1" cuando se llega a algún ACCado inesperado en la ALU
   );
end ALU;


  ARCHITECTURE Behavioral OF ALU IS
  signal FlagZ_Reg, FlagZ_Reg1,FlagZ_save :  std_logic;
  signal FlagE_Reg, FlagE_Reg1,FlagE_save :  std_logic;
  signal A,B, IndexRG_Reg,IndexRG_Reg1,A_Reg, B_Reg: std_logic_vector(7 downto 0);
  signal A_save,B_save, IndexRG_Reg_save: std_logic_vector(7 downto 0);
  signal ACC,ACC_Reg,ACC_save: std_logic_vector(7 downto 0);

  begin


  ALU_CORE:  process (Databus, u_instruction, ACC, A, B,  FlagZ_Reg, IndexRG_Reg, ACC_Reg, FlagE_Reg)
      begin
        Databus<= (others => 'Z');
        A_Reg <=A;
        B_Reg <= B;
        ACC_Reg <= ACC;
         IndexRG_Reg1 <= IndexRG_Reg;
         FlagZ_Reg1 <= FlagZ_Reg;
         FlagE_Reg1 <= FlagE_Reg;


          case u_instruction is
              when nop =>
              -- Caricamenti esterni
              when op_lda =>
                  A_Reg <= Databus;
              when op_ldb =>
                  B_Reg <= Databus;
              when op_ldacc =>
                  ACC_Reg <= Databus;
              when op_ldid =>
                  IndexRG_Reg1 <= Databus;
              -- Caricamenti interni
              when op_mvacc2id =>
                  IndexRG_Reg1  <= ACC;  -- Memoria a ID
              when op_mvacc2a =>
                  A_Reg <= ACC;
              when op_mvacc2b =>
                  B_Reg <= ACC;  -- Memoria a B

              -- Operazioni aritmetiche
              when op_add =>
                   ACC_Reg<=std_logic_vector(unsigned(A)+unsigned(B));
                   
                   if(unsigned(ACC_Reg)="00000000") then
                      FlagZ_Reg1 <= '1' ;
                    else
                    FlagZ_Reg1 <= '0';

                    end if;

              when op_sub =>
                    ACC_Reg <= std_logic_vector(unsigned(A)- unsigned(B));

                     if(unsigned(ACC_Reg)= "00000000") then
                      FlagZ_Reg1 <= '1' ;
                    else
                    FlagZ_Reg1 <= '0';

                    end if;

              when op_shiftl =>
                  ACC_Reg <= ACC(6 downto 0) & '0';  -- Shift a sinistra
              when op_shiftr =>
                  ACC_Reg <= '0' & ACC(7 downto 1);  -- Shift a destra

              -- Operazioni logiche
              when op_and =>
                  ACC_Reg <= A and B;

                  if(unsigned(ACC_Reg)= "00000000") then
                     FlagZ_Reg1 <= '1' ;
                   else
                   FlagZ_Reg1 <= '0';
                   end if;


              when op_or =>
                  ACC_Reg <= A or B;

                  if(unsigned(ACC_Reg)= "00000000") then
                     FlagZ_Reg1 <= '1' ;
                   else
                   FlagZ_Reg1 <= '0';
                   end if;

              
                   when op_xor =>
                  ACC_Reg <= A xor B;

                  if(unsigned(ACC_Reg)= "00000000") then
                     FlagZ_Reg1 <= '1' ;
                   else
                   FlagZ_Reg1 <= '0';
                   end if;

              -- Operazioni di confronto
              when op_cmpe =>
                  if (unsigned(A) = unsigned(B)) then
                    FlagZ_Reg1 <='1';
                  else
                    FlagZ_Reg1 <='0';
                  end if;
             
                  when op_cmpl =>
                  if (unsigned(A) < unsigned(B)) then
                    FlagZ_Reg1 <='1';
                  else
                    FlagZ_Reg1 <='0';
                  end if;
              
                  when op_cmpg =>
                  if (unsigned(A) > unsigned(B)) then
                    FlagZ_Reg1 <='1';
                  else
                    FlagZ_Reg1 <='0';
                  end if;

              -- Conversioni
              when op_bin2ascii =>
              if (unsigned(A) >= 0 and unsigned(A) <=9)  then
                    ACC_Reg <= std_logic_vector(unsigned(A) + 48);
                    FlagE_Reg1 <='0';
                 else
                    ACC_Reg <= x"FF";
                    FlagE_Reg1 <='1';
                end if;

              when op_ascii2bin =>
                  if (unsigned(A) >= 48 and unsigned(A) <= 57) then
                     ACC_Reg <= std_logic_vector(unsigned(A) - 48);
                     FlagE_Reg1 <='0';
                  else
                     ACC_Reg <= x"FF";
                     FlagE_Reg1 <='1';
                  end if;

              when op_oeacc =>
             Databus<=ACC;

          end case;
      end process;


  REGISTROS_Y_FLAGS: process(Clk, Reset)
            begin
            --le uscite devono andare a 0
               if Reset = '0' then
                 A    <= (others=>'0');
                 B   <= (others=>'0');
                 ACC <= (others=>'0');
                 IndexRG_Reg <=(others=>'0');
                 FlagZ_Reg <='0';
                 FlagE_Reg <='0';

                 A_save <= (others=>'0');
                 B_save <= (others=>'0');
                 ACC_save <= (others=>'0');
                 IndexRG_Reg_save <=(others=>'0');
                 FlagZ_save <='0';
                 FlagE_save <='0';

               elsif rising_edge(Clk) then


                if Save = '1' then
                  A_save <= A;
                  B_save <= B;
                  ACC_save <= ACC;
                  IndexRG_Reg_save <= IndexRG_Reg;
                  FlagZ_save <=  FlagZ_Reg;
                  FlagE_save <=  FlagE_Reg;
                end if;

                          
                if RETI = '1' then
                  A <= A_save;
                  B <= B_save;
                  ACC <= ACC_save;
                  IndexRG_Reg <= IndexRG_Reg_save;
                  FlagZ_Reg <= FlagZ_save;
                  FlagE_Reg <= FlagE_save;
                  else               
                  A <=A_Reg;
                  B <=B_Reg;
                  ACC <=ACC_Reg;
                  FlagZ_Reg<=FlagZ_Reg1;
                  FlagE_Reg<=FlagE_Reg1;
                  IndexRG_Reg<=IndexRG_Reg1;
                  end if;
               end if;

          end process;
          FlagZ<=FlagZ_Reg;
          FlagE<=FlagE_Reg;
          Index_Reg <=IndexRG_Reg;
  end Behavioral;


