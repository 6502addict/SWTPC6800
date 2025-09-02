# SWTPC 6800 FPGA Implementation

A complete VHDL implementation of the Southwest Technical Products Corporation (SWTPC) 6800 microcomputer system for FPGA platforms.

## Overview

This project recreates the classic SWTPC 6800 microcomputer system using VHDL, designed to run on modern FPGA development boards (specifically targeting Intel/Altera MAX10 boards). The implementation faithfully reproduces the original SS-50 bus architecture and includes the core components needed for a functional 6800-based computer system.

## System Architecture

The implementation follows the original SWTPC 6800 modular design:

### Core Components

- **MP-A (CPU Board)** - Motorola 6800 CPU with SWTBUG monitor ROM and optional 6810 RAM
- **MP-B (Bus Board)** - SS-50/SS-30 bus implementation (top-level module)
- **MP-8M** - 8KB Static RAM boards (4 boards providing 32KB total RAM)
- **MP-M** - 4KB Static RAM boards (2 boards providing 8KB additional RAM)
- **MP-S** - Serial Interface board with ACIA (Asynchronous Communications Interface Adapter)
- **DC-1** - Disk Controller (development in progress)

### Memory Map

- `0000-1FFF`: 8KB RAM (MP-8M Board 0)
- `2000-3FFF`: 8KB RAM (MP-8M Board 1) 
- `4000-5FFF`: 8KB RAM (MP-8M Board 2)
- `6000-7FFF`: 8KB RAM (MP-8M Board 3)
- `A000-AFFF`: 4KB RAM (MP-M Board A) / 6810 RAM (if enabled)
- `B000-BFFF`: 4KB RAM (MP-M Board B)
- `E000-FFFF`: SWTBUG Monitor ROM
- `8004-8007`: Serial Port (ACIA) - SS-30 Slot 1
- `8014-8017`: DC-1 Disk Controller - SS-30 Slot 5 (Drive Select)
- `8018-801B`: DC-1 Disk Controller - SS-30 Slot 6 (FD1771)

## Hardware Requirements

### FPGA Board
- Intel/Altera MAX10 FPGA development board
- Minimum resources: (specific requirements depend on RAM configuration)

### I/O Connections
- **Serial Communication**: Arduino I/O pins 0 (RX) and 1 (TX)
- **Display**: 6x 7-segment displays for address/data visualization
- **User Interface**: 10 switches, 2 push buttons, 10 LEDs
- **Optional**: VGA output, G-sensor, GPIO expansion

## File Structure

```
├── swtpc6800.vhd     # Top-level module (MP-B Bus Board)
├── MP_A.vhd          # CPU Board (6800 + SWTBUG + 6810)
├── MP_M.vhd          # 4KB Static RAM Board
├── MP_8M.vhd         # 8KB Static RAM Board  
├── MP_S.vhd          # Serial Interface Board
└── DC_1.vhd          # Disk Controller (development in progress)
```

## Features

- **Authentic 6800 CPU**: Complete Motorola 6800 implementation
- **SWTBUG Monitor**: Original Southwest Technical Products monitor ROM
- **Serial Communication**: Hardware UART with configurable baud rates via MC14411
- **Modular Design**: True SS-50 bus implementation allowing easy expansion
- **Development Tools**: Hexadecimal display for debugging and system status
- **Expandable RAM**: Up to 40KB RAM in current configuration

## Clock System

- **Master Clock**: 50MHz input from FPGA board
- **CPU Clock**: Derived from 18.432MHz PLL output via MC14411 baud rate generator
- **Serial Clock**: Configurable baud rates (110-9600 bps typical)

## Current Status

- ✅ MP-A (CPU Board) - Complete and functional
- ✅ MP-8M (8KB RAM) - Complete and functional  
- ✅ MP-M (4KB RAM) - Complete and functional
- ✅ MP-S (Serial Port) - Complete and functional
- ✅ Bus System (SS-50/SS-30) - Complete and functional
- 🚧 DC-1 (Disk Controller) - Development in progress

## Usage

1. **Compile the VHDL files** in your FPGA development environment (Quartus Prime for Intel FPGAs)
2. **Program the FPGA** with the generated bitstream
3. **Connect a serial terminal** to the Arduino I/O pins (9600 baud, 8N1 typical)
4. **Press the reset button** (KEY1) to start the system
5. **Access SWTBUG monitor** through the serial connection

### SWTBUG Commands

The system boots into SWTBUG, providing basic monitor functions:
- Memory examination and modification
- Program loading and execution
- Breakpoint setting
- Register display

## Development Notes

- The DC-1 disk controller is currently under development
- System is designed for educational and hobbyist use
- Code follows original SWTPC timing and behavior where possible
- All major SS-50 bus signals are properly implemented

## Contributing

This project aims to preserve and recreate the classic SWTPC 6800 experience. Contributions are welcome, especially:
- Completion of the DC-1 disk controller
- Additional SS-50 peripheral boards
- Documentation improvements
- Testing and validation

## License

This project is licensed under the GNU General Public License v3.0 (GPL-3.0) - see the [LICENSE](LICENSE) file for details.
the CPU core and uart are from John Kent (taken from System09)

## References

- Original SWTPC 6800 documentation
- Motorola 6800 programming manual
- SS-50 bus specification
