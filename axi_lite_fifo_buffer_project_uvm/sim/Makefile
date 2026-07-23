# Questa/ModelSim Makefile starter

TEST ?= axi_fifo_smoke_test

compile:
	vlib work
	vlog -sv +acc +incdir+../rtl +incdir+../tb +incdir+../tb/uvm +incdir+../tb/uvm/axi_lite_agent +incdir+../tb/uvm/env +incdir+../tb/uvm/sequences +incdir+../tb/uvm/tests +incdir+../tb/uvm/scoreboard -f filelist.f

run:
	vsim -c tb_top +UVM_TESTNAME=$(TEST) -do "run -all; quit"

wave:
	vsim tb_top +UVM_TESTNAME=$(TEST)

clean:
	rm -rf work transcript vsim.wlf *.log
