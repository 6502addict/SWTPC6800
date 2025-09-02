library ieee;
	use ieee.std_logic_1164.all;
	use ieee.numeric_std.all;
	use ieee.std_logic_unsigned;

entity cpu is
	port (
		reset_n  : in    std_logic;
		clock    : in    std_logic;
		address  : out   std_logic_vector(15 downto 0);
		data_in  : in    std_logic_vector(7 downto 0);
		data_out : out   std_logic_vector(7 downto 0);
		rd       : out   std_logic;
		wr       : out   std_logic;
		display  : out   std_logic_vector(23 downto 0);
		leds     : out   std_logic_vector(9 downto 0);
		sw       : in    std_logic_vector(9 downto 0);
		key      : in    std_logic
	);   
end cpu;

architecture behavior of cpu is

type cpustates is (RESET, FETCH, DECODE, STOP, LDX_IMM, LDA_IMM, NOP_IMP);
--type cpustates is (RESET, DECODE, STOP, FETCH, JMP_ABS, JMP_ABS_1, STA_ABS, STA_ABS_1, STA_ABS_2, STA_ABX, STA_ABX_1, STA_ABX_2, LDX_IMM, LDA_IMM, INX_IMP, NOP_IMP);
signal state, next_state : cpustates;	


constant data_nop       : std_logic_vector(1 downto 0) := "00";
constant data_reg_a     : std_logic_vector(1 downto 0) := "01";
constant data_reg_x     : std_logic_vector(1 downto 0) := "10";

constant address_nop    : std_logic_vector(2 downto 0) := "000";
constant address_rst    : std_logic_vector(2 downto 0) := "001";
constant address_pcr    : std_logic_vector(2 downto 0) := "010";
constant address_adr    : std_logic_vector(2 downto 0) := "011";
constant address_adr_x  : std_logic_vector(2 downto 0) := "100";

constant reg_a_nop      : std_logic_vector(1 downto 0) := "00";
constant reg_a_clr      : std_logic_vector(1 downto 0) := "01";
constant reg_a_inc      : std_logic_vector(1 downto 0) := "10";
constant reg_a_ld       : std_logic_vector(1 downto 0) := "11";

constant reg_x_nop      : std_logic_vector(1 downto 0) := "00";
constant reg_x_clr      : std_logic_vector(1 downto 0) := "01";
constant reg_x_inc      : std_logic_vector(1 downto 0) := "10";
constant reg_x_ld       : std_logic_vector(1 downto 0) := "11";

constant out_nop        : std_logic_vector(1 downto 0) := "00";
constant out_pcr        : std_logic_vector(1 downto 0) := "01";
constant out_adr        : std_logic_vector(1 downto 0) := "10";
constant out_adr_x      : std_logic_vector(1 downto 0) := "11";
 
constant pcr_nop        : std_logic_vector(1 downto 0) := "00";
constant pcr_rst        : std_logic_vector(1 downto 0) := "01";
constant pcr_inc        : std_logic_vector(1 downto 0) := "10";
constant pcr_adl_ld     : std_logic_vector(1 downto 0) := "11";

constant adr_nop        : std_logic_vector(1 downto 0) := "00";
constant adr_rst        : std_logic_vector(1 downto 0) := "01";
constant adr_ld_l       : std_logic_vector(1 downto 0) := "10";
constant adr_ld_h       : std_logic_vector(1 downto 0) := "11";

 
signal data_sel    : std_logic_vector(1 downto 0) := data_nop;
signal address_sel : std_logic_vector(2 downto 0) := address_nop;
signal pcr_sel     : std_logic_vector(1 downto 0) := pcr_nop;
signal adr_sel     : std_logic_vector(1 downto 0) := adr_nop;
signal reg_a_sel   : std_logic_vector(1 downto 0) := reg_a_nop;
signal reg_x_sel   : std_logic_vector(1 downto 0) := reg_x_nop;

signal reg_a    :  std_logic_vector(7 downto 0);
signal reg_x    :  std_logic_vector(7 downto 0);
signal adr      :  std_logic_vector(15 downto 0);
signal pcr      :  std_logic_vector(15 downto 0);
signal rdwr     :  std_logic;

signal op : std_logic_vector(7 downto 0);
signal b1 : std_logic_vector(7 downto 0);
signal b2 : std_logic_vector(7 downto 0);
	
--alias PCL : std_logic_vector is PCR(7 downto 0);
--alias PCH : std_logic_vector is PCR(15 downto 8);
--alias ADL : std_logic_vector is ADR(7 downto 0);
--alias ADH : std_logic_vector is ADR(15 downto 8);

begin

	data_mux : process(clock, data_sel, reg_a, reg_x)
	begin
		case data_sel is 
			when data_reg_a =>
				data_out <= reg_a;
			when data_reg_x =>
				data_out <= reg_x;
			when others =>
		end case;
	end process;

	address_mux: process(clock, address_sel, pcr, adr) 
	begin
		if falling_edge(clock) then
			case address_sel is 
				when address_rst =>
					address <= x"0000";
				when address_pcr =>
					address <= pcr;
				when address_adr =>
					address <= adr;
				when address_adr_x =>
					address <= std_logic_vector(unsigned(adr) + unsigned(reg_x));
			when others =>
					address <= x"0000";
			end case;
		end if;
	end process;
	
	pcr_mux: process(clock, pcr_sel, data_in, adr) 
	begin
		if falling_edge(clock) then
			case pcr_sel is 
				when pcr_rst =>
					pcr <= x"0000";
				when pcr_inc =>
					pcr <= std_logic_vector(unsigned(pcr) + 1);
				when pcr_adl_ld =>		
					pcr(7 downto  0) <= adr(7 downto 0); 
					pcr(15 downto 8) <= data_in;
				when others =>
					pcr <= pcr;
			end case;
		end if;
	end process;

	adr_mux: process(adr_sel) 
	begin
		case adr_sel is 
			when adr_rst =>
				adr <= x"0000";
			when adr_ld_l =>
				adr(7 downto 0) <= data_in;
			when adr_ld_h =>
				adr(15 downto 8) <= data_in;
			when others =>
		end case;
	end process;

	reg_a_mux: process(clock, reg_a_sel)
	begin
		if falling_edge(clock) then
			case reg_a_sel is
				when reg_a_clr =>
					reg_a <= x"00";
				when reg_a_ld  =>
					reg_a <= data_in;
				when reg_a_inc => 
					reg_a <= std_logic_vector(unsigned(reg_a) + 1);
				when others =>
					reg_a <= reg_a;
			end case;
		end if;
	end process;
	
	reg_x_mux: process(clock, reg_x_sel)
	begin
		if falling_edge(clock) then
			case reg_x_sel is
				when reg_x_clr =>
					reg_x <= x"00";
				when reg_x_ld  =>
					reg_x <= data_in;
				when reg_x_inc => 
					reg_x <= std_logic_vector(unsigned(reg_x) + 1);
				when others =>
					reg_x <= reg_x;
			end case;
		end if;
	end process;
	
	
	
--	pc_mux: process( clk, pc_ctrl, pc, out_alu, data_in, ea, hold )
--variable tempof : std_logic_vector(15 downto 0);
--variable temppc : std_logic_vector(15 downto 0);
--begin
-- case pc_ctrl is
--  when add_ea_pc =>
--	 if ea(7) = '0' then
--	   tempof := "00000000" & ea(7 downto 0);
 --   else
--		tempof := "11111111" & ea(7 downto 0);
--    end if;
--  when inc_pc =>
--	 tempof := "0000000000000001";
--  when others =>
--    tempof := "0000000000000000";
--  end case;

--  case pc_ctrl is
--  when reset_pc =>
--	 temppc := "1111111111111110";
--  when load_ea_pc =>
--	 temppc := ea;
--  when pull_lo_pc =>
--	 temppc(7 downto 0) := data_in;
--	 temppc(15 downto 8) := pc(15 downto 8);
--  when pull_hi_pc =>
--	 temppc(7 downto 0) := pc(7 downto 0);
--	 temppc(15 downto 8) := data_in;
--  when others =>
--    temppc := pc;
-- end case;
--
--  if clk'event and clk = '0' then
--    if hold = '1' then
--      pc <= pc;
--    else
--     pc <= temppc + tempof;
--	 end if;
--  end if;
--end process
	
	
	process(clock, reset_n, state, data_in)
	variable t  : integer range 0 to 3;
	begin
		if reset_n = '0' then
			state <= RESET;
		elsif (falling_edge(clock)) then
			case t is
				when 0 =>
					op <= data_in;
				when 1 =>
					b1 <= data_in;
				when 2 =>
					b2 <= data_in;
				when others =>
			end case;
			t := t + 1;
			case state is
				when RESET =>
					t            := 0;
					data_sel     <= data_nop;
					address_sel  <= address_rst;
					pcr_sel      <= pcr_rst;	
					adr_sel      <= adr_rst;
					reg_a_sel    <= reg_a_clr;
					reg_x_sel    <= reg_x_clr;
					rdwr         <= '0';
					state        <= FETCH;
				
				when FETCH =>
					t            := 0;
					address_sel  <= address_pcr;
					rdwr         <= '0';
					pcr_sel      <= pcr_inc;
					reg_a_sel    <= reg_a_nop; 
					reg_a_sel    <= reg_x_nop; 
					state        <= DECODE;

				when DECODE =>
					address_sel  <= address_pcr;
					rdwr         <= '0';
					pcr_sel      <= pcr_inc;
					reg_a_sel    <= reg_a_nop; 
					reg_a_sel    <= reg_x_nop; 
					case data_in is
						when x"00"  => state <= STOP;
						when x"A2"  => state <= LDX_IMM;						
						when x"A9"  => state <= LDA_IMM;
						when others => state <= STOP;
					end case;
					

				when LDA_IMM =>                                      -- LDA IMM
	--				address_sel  <= address_pcr;
	--				pcr_sel      <= pcr_inc;
					pcr_sel <= pcr_nop;
					address_sel <= address_nop;
					reg_a_sel    <= reg_a_ld;
					reg_x_sel    <= reg_x_nop;
					state        <= FETCH;

				when LDX_IMM =>                                      -- LDX IMM
	--				address_sel  <= address_pcr;
	--				pcr_sel      <= pcr_inc;
					pcr_sel <= pcr_nop;
					address_sel <= address_nop;
					reg_x_sel    <= reg_x_ld;					
					reg_a_sel    <= reg_a_nop;
					state        <= FETCH;

				when NOP_IMP =>                                      -- NOP
	--				address_sel <= address_pcr;
	--				pcr_sel <= pcr_inc;
					pcr_sel <= pcr_nop;
					address_sel <= address_nop;
					reg_a_sel    <= reg_a_nop; 
					reg_x_sel    <= reg_x_ld; 
					state        <= FETCH;

				when STOP =>
					data_sel <= data_nop;
					address_sel <= address_nop;
					pcr_sel <= pcr_nop;	
					adr_sel <= adr_nop;
					reg_a_sel <= reg_a_nop;
					reg_x_sel <= reg_x_nop;
					state <= STOP;
					
				when others =>
					state <= STOP;
				
			end case;
		end if;
		if sw(0) = '1' then
			leds(7 downto 0) <= reg_a;
		elsif sw(1) = '1' then
			leds(7 downto 0) <= reg_x;
		elsif sw(2) = '1' then
			leds(7 downto 0) <= op;
		elsif sw(3) = '1' then
			leds(7 downto 0) <= b1;
		elsif sw(4) = '1' then
			leds(7 downto 0) <= b2;
		elsif sw(9) = '1' then
			leds(7 downto 0) <= std_logic_vector(to_unsigned(t, 8));
		end if;
	end process;
	


   rd <= not rdwr;
	wr <= rdwr;
	leds(8) <= not rdwr;
	leds(9) <= rdwr;
--	leds(7 downto 0) <= reg_a;

--	display(7 downto 0) <= data_in;
	display(7 downto 0) <= x"01" when state = RESET   else
								  x"02" when state = FETCH   else
								  x"03" when state = DECODE  else
								  x"04" when state = LDA_IMM else
								  x"05" when state = NOP_IMP else
								  x"0E" when state = STOP    else
								  x"ff";
	display(23 downto 8) <= pcr;
end behavior;


--	i_reg <= JMP_ABS when data_in = x"4C" else
--		 	   STA_ABS when data_in = x"8D" else
--		 	   STA_ABX when data_in = x"9D" else
--		 	   LDX_IMM when data_in = x"A2" else
--		 	   LDA_IMM when data_in = x"A9" else
--			   INX_IMP when data_in = x"E8" else
--			   NOP_IMP when data_in = x"EA" else
--			   NOP_IMP;

--			case state is
--				when FETCH =>
--					address <= pcr;
--					pcr <= next_pcr;
--					rdwr <= '0';
--					next_pcr <= std_logic_vector(unsigned(pcr) + 1);
--					next_state <= i_reg;
--
--				when JMP_ABS =>
--				   address <= pcr;
--					pcr <= next_pcr;
--					adr(7 downto 0) <= data_in;	
--					next_pcr <= std_logic_vector(unsigned(pcr) + 1);
--					next_state <= JMP_ABS_1;	
--				when JMP_ABS_1 =>
--				   address <= pcr;
--					pcr <= next_pcr;
--					adr(15 downto 8) <= data_in;
--					next_pcr <= std_logic_vector(unsigned(pcr) + 1);	
--					next_state <= FETCH;	
--	
--	
--				when STA_ABS =>
--				   address <= pcr;
--					pcr <= next_pcr;
--					adr(7 downto 0) <= data_in;	
--					next_pcr <= std_logic_vector(unsigned(pcr) + 1);
--					next_state <= STA_ABS_1;	
--				when STA_ABS_1 =>
--				   address <= pcr;
--					pcr <= next_pcr;
--					adr(15 downto 8) <= data_in;	
--					next_pcr <= std_logic_vector(unsigned(pcr) + 1);
--					next_state <= STA_ABS_2;	
--				when STA_ABS_2 =>
--					leds(7 downto 0) <= x"FF";
--					address <= adr;
--					data_out <= reg_a;
--					rdwr <= '1';
--					next_state <= FETCH;
--				
--				when NOP_IMP =>                                      -- 
--					next_pcr <= std_logic_vector(unsigned(pcr) + 1);
--					next_state <= FETCH;
--					
--				when LDA_IMM =>                                      -- LDA IMM
--					reg_a <= data_in;
--					next_pcr <= std_logic_vector(unsigned(pcr) + 1);
--					next_state <= FETCH;
--
--				when others =>
--					leds(7 downto 0) <= x"AA";
--					next_pcr <= x"0000";



--				when JMP_ABS =>
--				   address_sel <= address_pcr;
--					adr_sel <= adr_ld_l;	
--					pcr_sel <= pcr_inc;
--					next_state <= JMP_ABS_1;	
--				when JMP_ABS_1 =>
--				   address_sel <= address_pcr;
--					pcr_sel <= pcr_adl_ld;
--					next_state <= FETCH;		
--	
--				when STA_ABS =>                                     -- STA ABS
--				   address_sel <= address_pcr;
--					pcr_sel <= pcr_inc;
--					adr_sel <= adr_ld_l;
--					next_state <= STA_ABS_1;	
--				when STA_ABS_1 =>
--				   address_sel <= out_pcr;
--					pcr_sel <= pcr_inc;
--					adr_sel <= adr_ld_h;	
--					next_state <= STA_ABS_2;	
--				when STA_ABS_2 =>
--					address_sel <= address_adr;
--					data_sel <= data_reg_a;
--					rdwr <= '1';
--					next_state <= FETCH;
--				
--				when STA_ABX =>                                    -- STA ABS,X
--				   address_sel <= address_pcr;
--					adr_sel <= adr_ld_l;
--					pcr_sel <= pcr_inc;
--					next_state <= STA_ABX_1;	
--				when STA_ABX_1 =>
--				   address_sel <= address_pcr;
--					adr_sel <= adr_ld_h;	
--					pcr_sel <= pcr_inc;
--					next_state <= STA_ABX_2;	
--				when STA_ABX_2 =>
--					address_sel <= address_adr_x;
--					data_sel <= data_reg_a;
--					rdwr <= '1';
--					next_state <= FETCH;

				
--				when LDX_IMM =>                                      -- LDX IMM
--					address_sel <= address_pcr;
--					pcr_sel <= pcr_inc;
--					reg_x_sel <= reg_x_ld;
--					next_state <= FETCH;



--				when INX_IMP =>										  		  -- INX  
--					address_sel <= address_pcr;
--					pcr_sel <= pcr_inc;
--					reg_x_sel <= reg_x_inc;
--					next_state <= FETCH;

--				when NOP_IMP =>                                      -- NOP
--					address_sel <= address_pcr;
--					pcr_sel <= pcr_inc;
--					next_state <= FETCH;
