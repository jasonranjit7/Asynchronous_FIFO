TB_DIR    ?= UVM_Testbench
VERILATOR ?= verilator
SBY       ?= sby
SBY_FILE  ?= async_fifo.sby
SBY_TASK  ?=
JOBS      ?= 0
PLUSARGS  ?=

VFLAGS := --binary -sv --timing --timescale 1ns/1ps --coverage --trace-vcd \
          +define+UVM_NO_DPI \
          +incdir+$(UVM_HOME) \
          -I. -Iagent -Ienvironment -Itests -Isva_module -Icoverage -I../design/ \
          -Wno-lint -Wno-style -Wno-fatal

SRCS   := $(UVM_HOME)/uvm_pkg.sv tb_top.sv

.PHONY: all check_uvm build run formal clean clean_formal

all: run

check_uvm:
	@test -n "$(UVM_HOME)" || (echo "Error: UVM_HOME is not set" && exit 1)

build: check_uvm
	cd $(TB_DIR) && $(VERILATOR) $(VFLAGS) $(SRCS) -j $(JOBS)

run: build
	cd $(TB_DIR) && ./obj_dir/Vuvm_pkg $(PLUSARGS)

formal:
	cd $(TB_DIR) && $(SBY) -f $(SBY_FILE) $(SBY_TASK)

clean:
	rm -rf $(TB_DIR)/obj_dir $(TB_DIR)/coverage.dat

clean_formal:
	rm -rf $(TB_DIR)/async_fifo_bmc $(TB_DIR)/async_fifo_prove $(TB_DIR)/async_fifo_cover