library IEEE;
	use IEEE.std_logic_1164.all;
   use ieee.numeric_std.all; 
library altera;
	use altera.altera_primitives_components.all;
 
entity frequency_meter is
	port (
		reset_n		     : in   std_logic;
		clock     	     : in   std_logic;
		cpu_clock 	     : in   std_logic;
		sampling_clock   : in   std_logic;
		dot_clock        : in   std_logic;
		hsync            : in   std_logic;
		vsync            : in   std_logic;
		wren             : in   std_logic;
		rden             : in   std_logic;
		address          : in   std_logic_vector(3 downto 0);
		data_in          : in   std_logic_vector(7 downto 0);
		data_out         : out  std_logic_vector(7 downto 0)
  );
end frequency_meter;


architecture behavior of frequency_meter is
											

component edge_detector is
	port (
		clock   : in  std_logic;
		input   : in  std_logic;
		rise    : out std_logic;
		fall    : out std_logic);
end component;


signal counter         : integer range 0 to 64000000;
signal result          : std_logic_vector(31 downto 0);
signal control         : std_logic_vector(7 downto 0);
signal start_pulse     : std_logic;
signal stop_pulse      : std_logic;
signal testfreq        : std_logic;

signal ready           : std_logic := '0';
signal triggered       : std_logic := '0';

begin		
   ed: edge_detector port map(clock => clock,
		                        input => sampling_clock,
										rise  => start_pulse,
										fall  => stop_pulse);
										
										
	read_process: process(cpu_clock, address, rden)
	begin
		if rising_edge(cpu_clock) and rden = '1' then
			case address is
				when x"0" =>
					data_out <= result(31 downto 24);
				when x"1" =>
					data_out <= result(23 downto 16);
				when x"2" =>
				   data_out <= result(15 downto 8);
				when x"3" =>
					data_out <= result(7 downto 0);
				when x"4" =>	
					data_out <= "000000" & triggered  & ready;
				when x"5" =>
					data_out <= control;
				when others =>
					data_out <= x"FF";
			end case;
		end if;	
	end process;	

	write_process: process(reset_n, cpu_clock, address, wren, data_in, ready)
	begin
		if reset_n <= '0' then
			testfreq <= dot_clock;
			triggered <= '0';
--		elsif ready = '1'  then
--			triggered <= '0';
		elsif rising_edge(cpu_clock) and wren = '1' then
			case address is
				when x"5" =>
					control <= data_in;
					case data_in is
						when x"01" =>
							testfreq <= dot_clock;
							triggered <= '1';
						when x"02" =>
							testfreq <= hsync;
							triggered <= '1';
						when x"03" =>
							testfreq <= vsync;
							triggered <= '1';
						when others =>
							testfreq <= '0';
							triggered <= '0';
					end case;
				when others =>
			end case;
		end if;
	end process;	

	process(reset_n, start_pulse, stop_pulse, testfreq, triggered)
	begin
		if reset_n = '0' then
			result   <= (others => '0');
			ready    <= '0';
		elsif triggered = '1' then
			if start_pulse = '0' then
				ready    <= '0';
				counter  <= 0;
			elsif stop_pulse = '0' then
				result <=  std_logic_vector(to_unsigned(counter * 2, result'length));
				ready <= '1';
			elsif rising_edge(testfreq)  then	
				counter <= counter + 1;	
			end if;	
		end if;
	end process;
	
	
end behavior;
