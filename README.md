# SPI Master + Slave (Verilog)

SPI mode-0 master with a configurable clock divider and a matching slave model, verified with a class-based SystemVerilog environment in Verilator and synthesized with Yosys.

<p align="center"><img src="spi_master.svg" alt="Synthesized schematic" width="85%"></p>

## Features
- 8-bit full-duplex transfer, MSB first
- `CLK_DIV` parameter: `sclk = clk / (2*CLK_DIV)`
- FSM-based master with `start` / `done` handshake and `cs_n` control
- Yosys synthesis flow (`make synth`)

## Interface
| Signal | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | System clock |
| `rst_n` | in | 1 | Active-low reset |
| `start` | in | 1 | Start a transfer |
| `tx_data` | in | 8 | Byte to send |
| `rx_data` | out | 8 | Byte received |
| `done` | out | 1 | Transfer complete |
| `sclk` | out | 1 | SPI clock |
| `mosi` | out | 1 | Master out |
| `miso` | in | 1 | Master in |
| `cs_n` | out | 1 | Chip select (active low) |

## Verification
Class-based SystemVerilog testbench: **generator → driver → DUT → monitor → scoreboard**, connected through an interface and mailboxes, wrapped in an environment class. The scoreboard compares DUT output against a reference model and reports pass/fail. The slave model replies with (last received byte + 1), so both MOSI and MISO paths are checked.

## How to run
```bash
make sim     # Verilator SV verification
make synth   # Yosys synthesis
make clean
```

## Files
```
Makefile
spi_master.svg
spi_master.v
spi_slave.svg
spi_slave.v
tb/spi_driver.sv
tb/spi_environment.sv
tb/spi_generator.sv
tb/spi_if.sv
tb/spi_monitor.sv
tb/spi_scoreboard.sv
tb/spi_tb_top.sv
tb/spi_transaction.sv
```

## Tools
Verilog / SystemVerilog · Verilator · Icarus Verilog · Yosys · GTKWave

---
Author: **Varun Prasad S** · [GitHub](https://github.com/VarunPrasad07) · [LinkedIn](https://www.linkedin.com/in/varunprasad07/)
