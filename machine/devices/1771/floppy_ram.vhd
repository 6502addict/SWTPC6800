LIBRARY ieee;
	USE ieee.std_logic_1164.all;
   use ieee.numeric_std.all;

entity floppy_ram IS
    port (
        clock         : in  std_logic;
        data          : in  std_logic_vector(7 downto 0);
        address_read  : in  integer range 0 to 89599;
        address_write : in  integer range 0 to 89599;
        we            : in  std_logic;
        q             : out std_logic_vector(7 downto 0)
    );
end floppy_ram;

architecture rtl of floppy_ram is

component floppy0
	port (
		address		: IN STD_LOGIC_VECTOR (16 DOWNTO 0);
		clock		: IN STD_LOGIC  := '1';
		data		: IN STD_LOGIC_VECTOR (7 DOWNTO 0);
		wren		: IN STD_LOGIC ;
		q		: OUT STD_LOGIC_VECTOR (7 DOWNTO 0)
	);
end component;
begin

f0: floppy0 port map (address => std_logic_vector(to_unsigned(address_read, 17)),
							 clock     => clock,
							 data      => data,
							 wren      => '0',
							 q         => q);

end rtl;