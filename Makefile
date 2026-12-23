IVERILOG ?= iverilog
VVP      ?= vvp

RTL = rtl/traffic_light_controller.v
TB  = tb/tb_traffic_light_controller.v
SIM = build/traffic_light_sim

.PHONY: all test wave clean

all: test

build:
	mkdir -p build

$(SIM): $(RTL) $(TB) | build
	$(IVERILOG) -g2012 -Wall -o $(SIM) $(RTL) $(TB)

test: $(SIM)
	$(VVP) $(SIM)

wave: test
	gtkwave build/traffic_light.vcd

clean:
	rm -rf build
