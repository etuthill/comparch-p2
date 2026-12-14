filename = top
pcf_file = iceBlinkPico.pcf

src = top.sv cpu.sv controller.sv datapath.sv alu.sv immediate.sv regfile.sv memory.sv display_controller.sv ws2812b.sv

build:
	yosys -p "read_verilog -sv $(src); synth_ice40 -top $(filename) -json $(filename).json"
	nextpnr-ice40 --up5k --package sg48 --freq 12 --json $(filename).json --pcf $(pcf_file) --asc $(filename).asc
	icepack $(filename).asc $(filename).bin

prog: # for SRAM
	dfu-util --device 1d50:6146 --alt 0 -D $(filename).bin -R

clean:
	rm -rf $(filename).blif $(filename).asc $(filename).json $(filename).bin

.PHONY: build prog clean
