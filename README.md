# 🚦 Controle de semáforos com máquina de estados (VHDL)

Máquina de estados em VHDL que controla três semáforos de um cruzamento. Só um semáforo fica aberto (verde ou amarelo) de cada vez, cada estado dura 1 segundo e, ao ligar ou no reset, todos ficam em vermelho. Como extra, o ciclo pode ser pausado e avançado passo a passo. Simulada no GHDL e prototipada em FPGA (Boolean Board, clock de 100 MHz).

## 🔌 Interface do top-level (`fsm_traffic`)

| Porta  | Direção | Largura | Função                                   |
|--------|---------|---------|------------------------------------------|
| `clk`  | entrada | 1 bit   | Clock de 100 MHz da placa                |
| `rst`  | entrada | 1 bit   | Botão de reset (vai ao estado seguro)    |
| `run`  | entrada | 1 bit   | Switch: 1 roda sozinho, 0 pausa          |
| `step` | entrada | 1 bit   | Botão: avança um estado quando pausado   |
| `led`  | saída   | 9 bits  | 3 LEDs por semáforo: verde, amarelo, vermelho |

## 🧩 Arquitetura

O `clk_div` gera um pulso por segundo. O `sync_2ff` sincroniza o switch `run` e o `button_pulse` transforma o botão `step` em um pulso por aperto. Um multiplexador escolhe o que faz a máquina avançar (`tick`) e a `traffic_fsm`, uma máquina de Moore com parte síncrona e parte combinacional, acende os LEDs.

```
clk ─► clk_div ───────── sec_tick ──┐
step ─► button_pulse ─── step_pulse ─┼─► mux (run) ─► tick ─► traffic_fsm ─► led[8:0]
run ─► sync_2ff ─────── run_sync ───┘
```

Estados: `SAFE` (todos vermelhos) → `L1_GREEN` → `L1_YELLOW` → `L2_GREEN` → `L2_YELLOW` → `L3_GREEN` → `L3_YELLOW` → volta a `L1_GREEN`. O `SAFE` só existe na inicialização e no reset.

## 📁 Estrutura do Projeto

```
📁 fsm-traffic
├── 📁 src
│   ├── 📝 clk_div.vhd          # divisor de clock: 1 pulso a cada DIV ciclos
│   ├── 📝 sync_2ff.vhd         # sincronizador de 2 flip-flops (switch)
│   ├── 📝 button_pulse.vhd     # sincroniza, filtra a trepidação e gera 1 pulso por aperto
│   ├── 📝 traffic_fsm.vhd      # FSM de Moore (processo síncrono + combinacional)
│   └── 📝 fsm_traffic.vhd      # top-level estrutural
│
├── 📁 tb
│   └── 📝 tb_fsm_traffic.vhd   # testbench autoverificável (T1 a T10)
│
├── 📁 constraints
│   └── 📝 boolean_board.xdc    # pinos da Boolean Board (Vivado)
│
├── 📁 docs
│   └── 📝 simulacao.txt        # saída de uma execução
│
├── 📝 Dockerfile               # ambiente com GHDL
├── 📝 sim.sh                   # simulação com GHDL
├── 📝 sim-docker.sh            # simulação via Docker (sem instalar o GHDL)
└── 📝 Makefile                 # simulação via make
```

Ordem de compilação: `clk_div` → `sync_2ff` → `button_pulse` → `traffic_fsm` → `fsm_traffic` → `tb_fsm_traffic`.

## 📋 Requisitos

| ID | Requisito |
|----|-----------|
| REQ-01 | 3 semáforos, cada um com verde, amarelo e vermelho |
| REQ-02 | Cada semáforo segue a sequência verde, amarelo, vermelho |
| REQ-03 | Só um semáforo verde ou amarelo por vez; os outros ficam vermelhos |
| REQ-04 | Ao inicializar e no reset, condição de segurança |
| REQ-05 | Controle por uma única máquina de estados centralizada |
| REQ-06 | Parte síncrona e parte combinacional separadas, no formato visto em aula |
| REQ-07 | 1 segundo em cada estado |
| REQ-08 | Circuito programado e funcionando na FPGA |
| REQ-09 | Código VHDL comentado |
| REQ-10 | Vídeo de até 10 min, com os integrantes aparecendo |
| REQ-11 | Apresentação de até 10 min |
| REQ-12 | Run/Pause e passo a passo (extra para a demonstração) |

## 🧠 Decisões de projeto

| ID | Decisão | Justificativa |
|----|---------|---------------|
| DEC-01 | Todos em vermelho ao ligar e no reset, por 1 s, antes do primeiro verde | Nenhuma via começa liberada sem aviso |
| DEC-02 | Máquina de Moore | As cores dependem só do estado; as saídas não mudam no meio do segundo |
| DEC-03 | Divisor gera um pulso `tick` e tudo usa o clock de 100 MHz | Evita um segundo domínio de clock; é a prática recomendada em FPGA |
| DEC-04 | Reset assíncrono e prioritário no botão | Volta ao estado seguro na hora |
| DEC-05 | Valores padrão no início do processo combinacional | Evita latch; um caso esquecido acende vermelho, nunca verde |
| DEC-06 | LEDs internos: semáforo 1 em LD13–LD15, 2 em LD7–LD9 e 3 em LD0–LD2 | A posição indica a cor (verde, amarelo, vermelho, da esquerda para a direita); sem montagem extra |
| DEC-07 | Divisor parametrizado com `generic DIV` | Placa: `DIV = 100_000_000`. Simulação: `DIV = 5` |
| DEC-08 | Run/Pause no SW0, com sincronizador de 2 flip-flops | O switch muda sem relação com o clock (metastabilidade) |
| DEC-09 | Passo a passo no BTN1, com debounce de 10 ms e detector de borda | Um pulso por aperto; o modo automático segue com 1 s por estado |

## ▶️ Simulação

Requer [GHDL](https://github.com/ghdl/ghdl) (e opcionalmente GTKWave).

```bash
sudo apt install ghdl gtkwave
./sim.sh            # VHDL-2008
./sim.sh 93         # VHDL-93
./sim.sh 08 --wave  # abre a forma de onda no GTKWave
```

### 🐳 Via Docker (sem instalar o GHDL)

```bash
./sim-docker.sh      # VHDL-2008
./sim-docker.sh 93   # VHDL-93
```

A saída de uma execução está em [`docs/simulacao.txt`](docs/simulacao.txt). Também funciona via `make sim` / `make wave` (`STD=93` para VHDL-93). A simulação termina sozinha em cerca de 2,3 µs. Saída esperada: `RESULT: all tests passed`.

### ✅ Plano de verificação

O testbench usa `DIV = 5` e `DB = 3`: cada "segundo" vira 5 ciclos de clock e o debounce, 3. As regras de segurança (T4 e T5) são conferidas em todo ciclo.

| ID | Teste | Procedimento | Critério |
|----|-------|--------------|----------|
| T1 | Reset | `rst = 1` por 3 ciclos | Todos em vermelho |
| T2 | Estado seguro | Solta o reset | Pelo menos 1 s em vermelho |
| T3 | Sequência | 2 ciclos completos | Seis estados na ordem, nas duas voltas |
| T4 | Exclusão | Todo ciclo de clock | Nunca mais de um semáforo fora do vermelho |
| T5 | Lâmpada única | Todo ciclo de clock | Cada semáforo com exatamente uma cor acesa |
| T6 | Tempo | Conta os ciclos de cada estado | Cada estado dura DIV ciclos |
| T7 | Reset no meio | `rst` durante `L2_YELLOW`, fora da borda | Volta ao estado seguro na hora e segue para `L1_GREEN` |
| T8 | Pausa | `run = 0` por 4 "segundos" | O estado não muda |
| T9 | Passo a passo | Pausado, 3 apertos com trepidação | Cada aperto muda o estado uma vez |
| T10 | Retomada | `run = 1` | Retoma sozinho, com 1 s por estado |

Resultado (GHDL via Docker): 10 de 10 testes aprovados em VHDL-93 e VHDL-2008.

### 🔗 Matriz de rastreabilidade

| Requisito | Método | Simulação | FPGA |
|-----------|--------|-----------|------|
| REQ-01 | Teste | T3, T5 | F2 |
| REQ-02 | Teste | T3 | F2 |
| REQ-03 | Teste | T4 | F4 |
| REQ-04 | Teste | T1, T2, T7 | F1, F5 |
| REQ-05 | Inspeção | Código | n/a |
| REQ-06 | Inspeção | Código | n/a |
| REQ-07 | Teste | T6 | F3 |
| REQ-08 | Teste | n/a | F1 a F5 |
| REQ-09 | Inspeção | Código | n/a |
| REQ-10 | Inspeção | n/a | Vídeo |
| REQ-11 | Inspeção | n/a | Apresentação |
| REQ-12 | Teste | T8, T9, T10 | F6, F7 |

## 🔬 Teste na FPGA (Boolean Board)

| Sinal | Periférico | Pino |
|-------|-----------|------|
| `clk` | Oscilador de 100 MHz | `F14` |
| `rst` | BTN0 | `J2` |
| `run` | SW0 | `V2` |
| `step` | BTN1 | `J5` |
| `led[0..2]` | LD15, LD14, LD13 (semáforo 1: verde, amarelo, vermelho) | `A4`, `B4`, `A3` |
| `led[3..5]` | LD9, LD8, LD7 (semáforo 2) | `C3`, `E6`, `E5` |
| `led[6..8]` | LD2, LD1, LD0 (semáforo 3) | `F1`, `G2`, `G1` |

Pinos em [`constraints/boolean_board.xdc`](constraints/boolean_board.xdc). Confira SW0, LD8, LD9, LD13, LD14 e LD15 no manual antes de gravar, e se os botões são ativos em nível alto. Diferente da RAM, o clock vem do oscilador num pino dedicado: não precisa de `CLOCK_DEDICATED_ROUTE`.

Roteiro de laboratório (filmar cada teste):

- **F1 Reset:** aperte e solte BTN0. Os três semáforos ficam em vermelho por cerca de 1 s.
- **F2 Sequência:** acompanhe um ciclo: semáforo 1 verde e amarelo, depois o 2, depois o 3, e volta ao 1.
- **F3 Tempo:** cronometre 2 ciclos completos (12 estados): cerca de 12 s.
- **F4 Exclusão:** nunca há dois semáforos fora do vermelho.
- **F5 Reset no meio:** aperte BTN0 com o semáforo 2 verde. Tudo volta ao vermelho na hora.
- **F6 Pausa:** com o ciclo rodando, desligue o SW0. Os LEDs param no estado atual.
- **F7 Passo a passo:** com o SW0 desligado, cada aperto do BTN1 avança exatamente um estado.

## ⚠️ Riscos

| ID | Risco | Mitigação |
|----|-------|-----------|
| R-01 | A estrutura da FSM não seguir o modelo da aula | Comparar com o exemplo da aula e ajustar nomes e processos; a lógica e os testes continuam valendo |
| R-02 | Pouco tempo de laboratório | Chegar com tudo simulado e os pinos prontos |
| R-03 | Botão de reset ativo em nível baixo | Conferir no manual; se for, inverter: `rst_int <= not rst` |
| R-04 | O modo passo a passo ser considerado fora do pedido | Mostrar primeiro o modo automático; com `run = 1` o circuito se comporta como o enunciado pede |

## 💡 Notas de projeto

- **Sem latch inferido:** o processo combinacional dá valor padrão a `next_state` e às cores antes do `case`.
- **Moore:** as cores vêm só de `case state`, então não há glitch quando o `tick` chega.
- **Teste negativo:** foram injetados defeitos (acender dois semáforos, pular o `SAFE`, tirar o debounce, ignorar a pausa) e o testbench os detectou em T2, T3, T4, T8, T9 e T10.
