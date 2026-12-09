#===================================================================
#
# Makefile
# --------
# Makefile for building sha256 wmem, core and top simulations.
#
#
# Notes for the stream target:
# The stream testbench computes the digest of a randomly created
# reference file, and compares it to the output of Python's hashlib
# library. Before the testbench can be run, the reference file must
# be padded by the pad.py script, and the expected sha must be
# calculated by python's hashlib. Any file can be digested in the
# testbench by running:
#
#   REFERENCE_FILE=</path/to/file> make sim-stream
#
# Note that this testbench also uses FuseSoC and can be run with
# different simulators by setting $(SIM) to any of icarus,
# modelsim, isim or xsim. Default is icarus
#
#
# Author: Joachim Strombergson
# Copyright (c) 2013, Secworks Sweden AB
# All rights reserved.
#
# Redistribution and use in source and binary forms, with or
# without modification, are permitted provided that the following
# conditions are met:
#
# 1. Redistributions of source code must retain the above copyright
#    notice, this list of conditions and the following disclaimer.
#
# 2. Redistributions in binary form must reproduce the above copyright
#    notice, this list of conditions and the following disclaimer in
#    the documentation and/or other materials provided with the
#    distribution.
#
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
# "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
# LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
# FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
# COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT,
# INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING,
# BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
# LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
# CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT,
# STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
# ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF
# ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
#
#===================================================================

WMEM_SRC = ../src/rtl/sha256_w_mem.v
WMEM_TB_SRC = ../src/tb/tb_sha256_w_mem.v

CORE_SRC = ../src/rtl/sha256_core.v ../src/rtl/sha256_k_constants.v ../src/rtl/sha256_w_mem.v
CORE_TB_SRC = ../src/tb/tb_sha256_core.v

PADDING_SRC = ../src/rtl/sha256_final_padding.v
PADDING_WRAPPER_SRC = ../src/rtl/sha256_core_with_final_padding.v
PADDING_TB_SRC = ../src/tb/tb_sha256_final_padding.v

TOP_SRC = ../src/rtl/sha256.v $(PADDING_WRAPPER_SRC) $(PADDING_SRC) $(CORE_SRC)
TOP_TB_SRC = ../src/tb/tb_sha256.v

AXI4_SRC = ../src/interfaces/axi4/rtl/sha256_axi4.v ../src/interfaces/axi4/rtl/sha256_axi4_slave.v $(CORE_SRC)
AXI4_TB_SRC = ../src/interfaces/axi4/tb/tb_sha256_axi4.v

CC = iverilog
CC_FLAGS = -Wall
VVP ?= vvp

LINT = verilator
LINT_FLAGS = +1364-2005ext+ --lint-only -Wall -Wno-fatal -Wno-DECLFILENAME


SIM ?= icarus
REFERENCE_FILE ?= reference_file


all: top.sim core.sim wmem.sim axi4.sim final_padding.sim


top.sim: $(TOP_TB_SRC) $(TOP_SRC)
	$(CC) $(CC_FLAGS) -o top.sim $^


core.sim: $(CORE_TB_SRC) $(CORE_SRC)
	$(CC) $(CC_FLAGS) -o core.sim $^


wmem.sim: $(WMEM_TB_SRC) $(WMEM_SRC)
	$(CC) $(CC_FLAGS) -o wmem.sim $^


axi4.sim: $(AXI4_TB_SRC) $(AXI4_SRC)
	$(CC) $(CC_FLAGS) -o axi4.sim $^


final_padding.sim:  $(PADDING_TB_SRC) $(PADDING_WRAPPER_SRC) $(PADDING_SRC) $(CORE_SRC)
	$(CC) $(CC_FLAGS) -o final_padding.sim $^

reference_file:
	dd if=/dev/random of=$@ count=1 bs=1k

%.padded: %
	python ../src/interfaces/stream//scripts/pad.py $<

$(REFERENCE_FILE).sha: $(REFERENCE_FILE)
	python -c "import hashlib;print(int(hashlib.sha256(open('$<', 'rb').read()).hexdigest(), 16))" > $@

sim-stream: $(REFERENCE_FILE).padded $(REFERENCE_FILE).sha
	fusesoc --cores-root=.. sim --sim=$(SIM) --testbench=tb_sha256_stream sha256 --file=$< --expected_sha=$(shell cat $(REFERENCE_FILE).sha)


sim-top: top.sim
	$(VVP) $<


sim-core: core.sim
	$(VVP) $<


sim-wmem: wmem.sim
	$(VVP) $<


sim-axi4: axi4.sim
	$(VVP) $<


sim-padding: final_padding.sim
	$(VVP) $<


lint: $(TOP_SRC)
	$(LINT) $(LINT_FLAGS) $^


lint-axi4: $(AXI4_SRC)
	$(LINT) $(LINT_FLAGS) $^


lint-padding: $(PADDING_SRC)
	$(LINT) $(LINT_FLAGS) $^


clean:
	rm -f top.sim
	rm -f core.sim
	rm -f wmem.sim
	rm -f axi4.sim
	rm -f final_padding.sim
	rm -f final_padding_wave.vcd

help:
	@echo "Supported targets:"
	@echo "------------------"
	@echo "all:          Build all simulation targets."
	@echo "top:          Build the top simulation target."
	@echo "core:         Build the core simulation target."
	@echo "wmem:         Build the wmem simulation target."
	@echo "axi4:         Build the AXI4 simulation target."
	@echo "padding:      Build the final padding simulation target."
	@echo "sim-wb:       Run top Wishbone simulation."
	@echo "sim-top:      Run top level simulation."
	@echo "sim-core:     Run core level simulation."
	@echo "sim-wmem:     Run wmem level simulation."
	@echo "sim-axi4:     Run AXI4 level simulation."
	@echo "sim-padding:  Run AXI4 level simulation."
	@echo "lint:         Run the linter on the standard sha256 implementation."
	@echo "lint-axi4:    Run the linter on the core with AXI4 interface."
	@echo "lint-padding: Run the linter on the core with AXI4 interface."
	@echo "clean:        Delete all generated files."

#===================================================================
# EOF Makefile
#===================================================================
