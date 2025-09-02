library ieee;
   use ieee.std_logic_1164.all;
   use ieee.numeric_std.all;

entity FD1771 is
  port (
  reset_n  :  in  std_logic;
  clk      :  in  std_logic;
  rd_n     :  in  std_logic;
  wr_n     :  in  std_logic;
  cs_n     :  in  std_logic;
  drvsel   :  in  std_logic_vector(3 downto 0);
  address  :  in  std_logic_vector(1 downto 0);
  data_in  :  in  std_logic_vector(7 downto 0);
  data_out :  out std_logic_vector(7 downto 0);
  drq      :  out std_logic := '1';
  irq      :  out std_logic := '1';
  display  :  out std_logic_vector(23 downto 0);
  leds     :  out std_logic_vector(9 downto 0);
  sw       :  in  std_logic_vector(9 downto 0)
  );
 end FD1771;
 
 architecture rtl of FD1771 is

component floppy0
	PORT (
		address		: IN STD_LOGIC_VECTOR (16 DOWNTO 0);
		clock		: IN STD_LOGIC  := '1';
		data		: IN STD_LOGIC_VECTOR (7 DOWNTO 0);
		wren		: IN STD_LOGIC ;
		q		: OUT STD_LOGIC_VECTOR (7 DOWNTO 0)
	);
end component;


	constant CMD_TYPE_UNKNOWN    : integer := 0;
	constant CMD_TYPE_1          : integer := 1;
	constant CMD_TYPE_2          : integer := 2;
	constant CMD_TYPE_3          : integer := 3;
	constant CMD_TYPE_4          : integer := 4;
	
	constant CMD_UNKNOWN         : integer := 0;
	constant CMD_RESTORE         : integer := 1;
	constant CMD_SEEK            : integer := 2;
	constant CMD_STEP            : integer := 3;
	constant CMD_STEP_IN         : integer := 4;
	constant CMD_STEP_OUT        : integer := 5;
	constant CMD_READ            : integer := 6;
	constant CMD_WRITE           : integer := 7;
	constant CMD_READ_ADDRESS    : integer := 8;
	constant CMD_READ_TRACK      : integer := 9;
	constant CMD_WRITE_TRACK     : integer := 10;
	constant CMD_FORCE_INTERRUPT : integer := 11;
	
	type ReadStates is (READ_IDLE, READ_START, READ_DATA_READY, READ_COMPLETE);
		
	signal Command  : Std_Logic_Vector(7 downto 0) := x"00"; 
	signal Status   : std_logic_vector(7 downto 0) := x"00";
	signal Track    : Std_Logic_Vector(7 downto 0) := x"00"; 
	signal Sector   : Std_Logic_Vector(7 downto 0) := x"00"; 
	signal Data     : Std_Logic_Vector(7 downto 0) := x"00"; 
  
	signal st_not_ready         : std_logic := '0';
	signal st_write_protect     : std_logic := '0';
	signal st_head_engaged      : std_logic := '0';
	signal st_seek_error        : std_logic := '0';
	signal st_crc_error         : std_logic := '0';
	signal st_track_zero        : std_logic := '0';
	signal st_index             : std_logic := '0';
	signal st_busy              : std_logic := '0';
	signal st_id_not_found      : std_logic := '0';
	signal st_lost_data         : std_logic := '0';
	signal st_drq               : std_logic := '0';
	signal st_record_type       : std_logic := '0';
	signal st_record_not_found  : std_logic := '0';
	signal st_write_fault       : std_logic := '0';
	
	signal multiple_record      : std_logic := '0';
	signal block_length         : std_logic := '0';
	signal hold                 : std_logic := '0';
	
   signal floppy_address       : integer range 0 to 89599;
   signal floppy_address_byte  : integer range 0 to 89599;
	signal floppy_data_in       : std_logic_vector(7 downto 0) := "00000000";
	signal floppy_data_out      : std_logic_vector(7 downto 0);
	signal floppy_count         : integer range 0 to 255       := 0;
	signal floppy_byte          : std_logic_vector(7 downto 0);
	signal floppy_clock         : std_logic := '0';
	signal floppy_wren          : std_logic := '0';
	
	signal cmd_type             : integer range 0 to 4         := 0;
	signal cmd_code             : integer range 0 to 11        := 0;
	signal read_state           : ReadStates;
	signal read_trigger         : std_logic := '0';
	
  
begin
	f0: floppy0     port map (address	=> std_logic_vector(to_unsigned(floppy_address_byte, 17)),
									  clock		=> floppy_clock,
									  data		=> floppy_data_in,
									  wren		=> floppy_wren,
									  q		   => floppy_data_out);

	fdcread: process(reset_n,  clk, read_trigger)
		begin
			if reset_n = '0' then
				read_state <= READ_IDLE;
			elsif rising_edge(clk) then 
				case read_state is
					when READ_IDLE =>
						if read_trigger <= '1' then
							read_state <= READ_START;
						end if;
						
					when READ_START =>	
						floppy_address_byte <= floppy_address + floppy_count;
						floppy_clock <= '1';
						read_state   <= READ_DATA_READY;
							
					when READ_DATA_READY =>
						floppy_byte  <= floppy_data_out;
						floppy_clock <= '0';
						read_state   <= READ_COMPLETE;
						
					when READ_COMPLETE =>
						if read_trigger = '0' then
							read_state <= READ_IDLE;
						end if;
				end case;
			end if;	
		end process;
								
	fd1771: process(reset_n, clk, cs_n, rd_n, wr_n, address, data_in, Status, Track, Sector, Data)
		variable 
			st : std_logic_vector(7 downto 0) := "00000000";
		begin
			if reset_n = '0' then
				Command      <= "00000000";
				Track        <= "00000000";
				Sector       <= "00000000";
				Data         <= "00000000";
				floppy_count <= 0;
				read_trigger <= '0';
			elsif rising_edge(clk) then
				if (read_state = READ_COMPLETE) and read_trigger = '1' then
					read_trigger <= '0';
					floppy_count <= floppy_count + 1;
				end if;
				if	cs_n = '0' and wr_n = '0' then
					case address is
						when "00" => 
							Command <= data_in;
							st_busy  <=  '1';
							if	data_in(7 downto 4) = "0000" then      -- restore
								Track         <= "00000000";
								Sector        <= "00000000";
								st_track_zero <= '1';
								st_busy       <=  '1';
								cmd_type      <= CMD_TYPE_1;
								cmd_code      <= CMD_RESTORE;
							elsif data_in(7 downto 5) = "100"  then     -- read
								st_busy         <= '0';
								st_drq          <= '1';
								cmd_type        <= CMD_TYPE_2;
								cmd_code        <= CMD_READ;
								multiple_record <= data_in(4);
								block_length    <= data_in(3);
								hold            <= data_in(2);
								floppy_count   <= 0;
								floppy_address <= to_integer(unsigned(Track)) * 2560 + to_integer(unsigned(Sector)) * 256;
							else
								cmd_type      <=   CMD_TYPE_UNKNOWN;
								cmd_code      <=   CMD_UNKNOWN;
							end if;
						when "01" => 
							Track   <= data_in;
							if data_in <= "00000000" then
								st_track_zero <= '1';
							else
								st_track_zero <= '0';
							end if;
						when "10" => 
							Sector  <= data_in;
							if data_in <= "00000000" then
								st_index <= '1';
							else
								st_index <= '0';
							end if;
						when "11" => 
							Data    <= data_in;
					end case;
				elsif cs_n = '0' and rd_n = '0' then
					case address is
						when "00" => -- read status
							case cmd_code is
								when CMD_READ_ADDRESS =>
									st := st_not_ready         &
									      '0'                  &
										   '0'                  & 
											st_id_not_found      &
											st_crc_error         &
											st_lost_data         &
											st_drq               &
											st_busy;
								when CMD_READ  =>
									st := st_not_ready        &
											st_record_type      &
										   st_record_type      &
											st_record_not_found &
											st_crc_error        &
											st_lost_data        &
											st_drq              &
											st_busy;
								when CMD_READ_TRACK   =>
									st := st_not_ready         &
									            '0'                  &           
													'0'                  &
													'0'                  &
													'0'                  &
													st_lost_data         &
													st_drq               &
													st_busy;
								when CMD_WRITE        =>
									st := st_not_ready         &
									            st_write_protect     &
													st_write_fault       &
													st_record_not_found  &
													st_crc_error         &
													st_lost_data         &
													st_drq               &
													st_busy;
								when CMD_WRITE_TRACK  =>
									st := st_not_ready         &
									            st_write_protect     &
													st_write_fault       &
													'0'                  &
													'0'                  &
													st_lost_data         &
													st_drq               &
													st_busy;
								when others =>
									case cmd_type is
										when CMD_TYPE_UNKNOWN =>  
											st := "11111111";
										when CMD_TYPE_1 =>  
											st := st_not_ready        &
											  		st_write_protect    & 
													st_head_engaged     & 
													st_seek_error       & 
													st_crc_error        & 
													st_track_zero       &
													st_index            &
													st_busy;
										when others =>
											st := "00000000";
									end case;									
									Status <= st;
									data_out <= st;
							end case;			
						when "01" => -- read track
							data_out <= Track;
						when "10" => -- read sector 
							data_out <= Sector;
						when "11" => -- read data
							case cmd_code is
								when CMD_READ =>
									read_trigger <= '1';
								When others =>
							end case;
--							data_out <= fdc_byte;
--							floppy_byte <= floppy_byte + 1;
					end case;
				end if;
			end if;
		end process;



display <= std_logic_vector(to_unsigned(floppy_address_byte, 24));
--display(23 downto 16) <= command;
--display(15 downto 8)  <= Track                                          when sw(9 downto 8) = "00" else 
--								 std_logic_vector(to_unsigned(floppy_byte, 8))  when sw(9 downto 8) = "01";             
--display(7 downto 0)   <= Sector                                         when sw(9 downto 8) = "00" else
--                         floppy_data_out                                when sw(9 downto 8) = "01";
leds (7 downto 0)     <= Status;  



end rtl;



