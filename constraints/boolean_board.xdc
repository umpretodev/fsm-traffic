## Constraints para a Boolean Board (Vivado) - FPGA Spartan-7.
## Pinos conforme o artifact do projeto. Confira SW0 (V2), LD8 (E6), LD9 (C3),
## LD13 (A3), LD14 (B4) e LD15 (A4) no manual antes de gravar.
## Todos os sinais da placa usam 3,3 V (LVCMOS33).

## Clock 100 MHz (pino dedicado)
set_property -dict { PACKAGE_PIN F14 IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -period 10.000 -name sys_clk [get_ports clk]

## Reset: BTN0
set_property -dict { PACKAGE_PIN J2 IOSTANDARD LVCMOS33 } [get_ports rst]

## Run/Pause: SW0 | Passo: BTN1
set_property -dict { PACKAGE_PIN V2 IOSTANDARD LVCMOS33 } [get_ports run]
set_property -dict { PACKAGE_PIN J5 IOSTANDARD LVCMOS33 } [get_ports step]

## LEDs espalhados pela fileira, semáforo 1 à esquerda; LD3-LD6 e LD10-LD12 ficam apagados
## Em cada semáforo, da esquerda para a direita: verde, amarelo, vermelho
## Semáforo 1: LD15 (verde), LD14 (amarelo), LD13 (vermelho)
set_property -dict { PACKAGE_PIN A4 IOSTANDARD LVCMOS33 } [get_ports {led[0]}]
set_property -dict { PACKAGE_PIN B4 IOSTANDARD LVCMOS33 } [get_ports {led[1]}]
set_property -dict { PACKAGE_PIN A3 IOSTANDARD LVCMOS33 } [get_ports {led[2]}]
## Semáforo 2: LD9 (verde), LD8 (amarelo), LD7 (vermelho)
set_property -dict { PACKAGE_PIN C3 IOSTANDARD LVCMOS33 } [get_ports {led[3]}]
set_property -dict { PACKAGE_PIN E6 IOSTANDARD LVCMOS33 } [get_ports {led[4]}]
set_property -dict { PACKAGE_PIN E5 IOSTANDARD LVCMOS33 } [get_ports {led[5]}]
## Semáforo 3: LD2 (verde), LD1 (amarelo), LD0 (vermelho)
set_property -dict { PACKAGE_PIN F1 IOSTANDARD LVCMOS33 } [get_ports {led[6]}]
set_property -dict { PACKAGE_PIN G2 IOSTANDARD LVCMOS33 } [get_ports {led[7]}]
set_property -dict { PACKAGE_PIN G1 IOSTANDARD LVCMOS33 } [get_ports {led[8]}]
