library ieee;
	use ieee.std_logic_1164.all;
   use ieee.numeric_std.all;
	
entity ascii2petscii is
  port (
	 reset_n    : in  std_logic;
	 clock      : in  std_logic;
	 wren       : in  std_logic;
	 rden       : in  std_logic;
    byte_in    : in  std_logic_vector(7 downto 0);
    byte_out   : out std_logic_vector(7 downto 0)                          
  );	 
end ascii2petscii;

architecture behavior of ascii2petscii is
	signal reg : std_logic_vector(7 downto 0);
	
  begin

	process(reset_n, clock, rden, wren, reg)
	begin
		if reset_n = '0' then
			reg <= (others => '0');
		elsif rising_edge(clock) then
			if rden = '1' then
				byte_out <= reg;
			elsif wren = '1' then
				if (byte_in < x"40") or (byte_in > x"5F") then
					reg <= byte_in;
				else
					reg <= byte_in and x"3F"; 
				end if;
			end if;
		end if;	
	end process;

end behavior;