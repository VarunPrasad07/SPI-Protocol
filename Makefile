# SPI master RTL + verification flow
#   make synth  - synthesize spi_master.v with yosys
#   make sim    - build and run the SystemVerilog verification with verilator
#   make clean  - remove build artifacts

YOSYS     = yosys
VERILATOR = verilator

RTL = spi_master.v

SV_TB = spi_slave.v \
        tb/spi_if.sv \
        tb/spi_transaction.sv \
        tb/spi_generator.sv \
        tb/spi_driver.sv \
        tb/spi_monitor.sv \
        tb/spi_scoreboard.sv \
        tb/spi_environment.sv \
        tb/spi_tb_top.sv

SIM = tb/obj/sim_tb

.PHONY: all synth sim run clean

all: synth sim

synth:
	$(YOSYS) -p "read_verilog $(RTL); hierarchy -top spi_master; proc; opt; synth -top spi_master; write_json spi_master.json"

sim: $(SIM)
	./$(SIM)

$(SIM): $(RTL) $(SV_TB)
	mkdir -p tb/obj
	$(VERILATOR) --binary --timing --trace \
	  -Wno-fatal -Wno-WIDTH -Wno-UNUSEDSIGNAL -Wno-UNUSEDPARAM \
	  -Wno-DECLFILENAME -Wno-UNOPTFLAT -Wno-LATCH \
	  --top-module spi_tb_top \
	  $(RTL) $(SV_TB) \
	  -o $(abspath $(SIM))

run: sim

clean:
	rm -rf obj_dir tb/obj spi_tb.vcd
