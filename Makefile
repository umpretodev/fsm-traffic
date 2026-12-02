SRC = src/clk_div.vhd src/sync_2ff.vhd src/button_pulse.vhd src/traffic_fsm.vhd src/fsm_traffic.vhd
TB  = tb/tb_fsm_traffic.vhd
STD ?= 08

.PHONY: sim wave clean
sim:
	ghdl -a --std=$(STD) $(SRC) $(TB)
	ghdl -e --std=$(STD) tb_fsm_traffic
	ghdl -r --std=$(STD) tb_fsm_traffic

wave: sim
	ghdl -r --std=$(STD) tb_fsm_traffic --wave=onda.ghw
	gtkwave onda.ghw

clean:
	rm -f *.cf *.ghw
