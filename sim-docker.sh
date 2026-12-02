#!/bin/sh
# Roda a simulação dentro do Docker, sem instalar o GHDL.
# Uso: ./sim-docker.sh [93|08]   (padrão: 08)
# Só precisa do Docker. Na primeira vez ele constrói a imagem 'ghdl-traffic'.
set -e
STD=${1:-08}

if [ -z "$(docker images -q ghdl-traffic)" ]; then
  docker build -t ghdl-traffic .
fi

# No Git Bash do Windows, converte o caminho para o formato que o Docker entende
if command -v cygpath >/dev/null 2>&1; then
  DIR=$(cygpath -m "$PWD")
else
  DIR=$PWD
fi

MSYS_NO_PATHCONV=1 docker run --rm -v "$DIR:/work" ghdl-traffic sh ./sim.sh "$STD"
