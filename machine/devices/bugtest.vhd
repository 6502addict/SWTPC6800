library IEEE;
	use IEEE.std_logic_1164.all;
   use ieee.numeric_std.all; 
library altera;
	use altera.altera_primitives_components.all;
 
entity bugtest is
	port (
		reset_n		     : in   std_logic;
		clock     	     : in   std_logic;
		cpu_clock 	     : in   std_logic;
		wren             : in   std_logic;
		rden             : in   std_logic;
		address          : in   std_logic_vector(3 downto 0);
		data_in          : in   std_logic_vector(7 downto 0);
		data_out         : out  std_logic_vector(7 downto 0)
  );
end bugtest;

architecture behavior of bugtest is

signal data            : std_logic_vector(7 downto 0);
signal ready           : std_logic := '0';
signal triggered       : std_logic := '0';

begin		

	read_process: process(cpu_clock, address, rden)
	begin
		if rising_edge(cpu_clock) and rden = '1' then
			case address is
				when x"0" =>
					data_out <= "000000" & triggered & ready;
				when x"1" =>
					data_out <= data;
				when others =>
					data_out <= x"FF";
			end case;
		end if;	
	end process;	

	write_process: process(reset_n, cpu_clock, address, wren, data_in, ready)
	begin
		if reset_n <= '0' then
			triggered <= '0';
		elsif ready = '1'  then
			triggered <= '0';
		elsif rising_edge(cpu_clock) and wren = '1' then
			case address is
				when x"0" =>
					triggered <= '1';
				when others =>
			end case;
		end if;
	end process;	

	process(reset_n, clock, triggered)
	begin
		if reset_n = '0' then
			ready    <= '0';
			data <= x"00";
		elsif rising_edge(clock) and triggered = '1' then
			ready <= '1';
			data  <= x"55";
		end if;
	end process;
	
	
end behavior;
