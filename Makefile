# NegraX1 — Tang Console 60K Tegra X1-Inspired RISC-V SoC
IVERILOG ?= iverilog
VVP      ?= vvp
VERILATOR ?= verilator

SIM_OUT  := sim/out
RTL_BUS  := rtl/bus/wb_arbiter_7to1.v rtl/bus/wb_decoder.v rtl/bus/wb_interconnect.v
RTL_PERIPH := rtl/periph/bus_health_latch.v
RTL_INC  := -Irtl/soc

.PHONY: all build synth synth-gowin synth-yosys test diagrams flash sim sim-wb test-all sim-modules formal clean

all: build test

build:
	./build.sh

synth:
	./synthesize.sh

synth-gowin:
	./synthesize_GOWIN.sh

synth-yosys:
	./synthesize_yosys.sh

test:
	./test.sh

diagrams:
	./diagrams.sh

flash:
	./flash.sh

$(SIM_OUT):
	mkdir -p $(SIM_OUT)

sim: sim-wb sim-modules

sim-wb: $(SIM_OUT)
	$(IVERILOG) -g2012 -Wall $(RTL_INC) -o $(SIM_OUT)/tb_wb_interconnect.vvp \
		$(RTL_BUS) $(RTL_PERIPH) sim/tb/tb_wb_interconnect.v
	$(VVP) $(SIM_OUT)/tb_wb_interconnect.vvp

sim-modules:
	./test_rtl/simulation/icarus/run_all.sh

formal:
	./test_rtl/formal/run_all.sh

test-all: sim-wb
	./test_rtl/test_all.sh

clean:
	rm -rf $(SIM_OUT) obj_dir
	find test_rtl -name "testbench" -o -name "*.vcd" -o -name "*_log.txt" -o -name "*_formal.v" | xargs rm -f
