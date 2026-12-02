#!/bin/sh
# Uso: ./sim.sh [93|08] [--wave]   (padrão: 08)
# Roda o testbench autoverificável da FSM dos semáforos.
set -e
STD=${1:-08}
SRC="src/clk_div.vhd src/sync_2ff.vhd src/button_pulse.vhd src/traffic_fsm.vhd src/fsm_traffic.vhd"

ghdl -a --std=$STD $SRC tb/tb_fsm_traffic.vhd
echo "== Testbench da FSM (VHDL-$STD)"
ghdl -e --std=$STD tb_fsm_traffic
if [ "$2" = "--wave" ]; then
  ghdl -r --std=$STD tb_fsm_traffic --wave=onda.ghw && gtkwave onda.ghw
else
  ghdl -r --std=$STD tb_fsm_traffic
fi
rm -f *.cf
