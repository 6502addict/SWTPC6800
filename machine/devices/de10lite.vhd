library ieee;
	use ieee.std_logic_1164.all;
   use ieee.numeric_std.all;
	
entity de10lite is
  port (
	 reset_n    : in  std_logic;
	 clock      : in  std_logic;
	 wren       : in  std_logic;
	 rden       : in  std_logic;
	 address    : in  std_logic_vector(3 downto 0);
    data_in    : in  std_logic_vector(7 downto 0);
    data_out   : out std_logic_vector(7 downto 0);
    display    : out std_logic_vector(23 downto 0);	
	 leds       : out std_logic_vector(7 downto 0);
	 sw         : in  std_logic_vector(7 downto 0)
  );	 
end de10lite;

architecture behavior of de10lite is
begin
	read_process: process(clock, address, rden)
	begin
		if rising_edge(clock)  and rden = '1' then
			case address is
				when x"3" =>
					data_out <= sw;
				when others =>
					data_out <= x"FF";
			end case;
		end if;	
	end process;

	write_process: process(reset_n, clock, address, data_in, wren)
	begin
		if reset_n = '0' then
			display <= (others => '0');
			leds    <= (others => '0');
		elsif rising_edge(clock) and wren = '1' then
			case address is
				when x"0" =>
					display(23 downto 16) <= data_in;
				when x"1" =>
					display(15 downto 8) <= data_in;
				when x"2" =>
					display(7 downto 0) <= data_in;
				when x"3" =>
					leds <= data_in;
				when others =>
			end case;
		end if;	
	end process;

end behavior;

