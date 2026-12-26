#!/usr/bin/env bash
# Gera o site em publico/ com o pacote ssg. Uso: ./gerar.sh [URL-publica]  (sem URL: sem feed e sitemap)
set -eu
cd "$(dirname "$0")"
# apaga a saida anterior: o ssg nao remove paginas antigas
rm -rf publico
OFS_CRYSTALLIZE=0 ofs run gerar.ofs -- "$PWD/site" "$PWD/publico" --titulo="Meu blog" --descricao="Notas sobre OFS" --url="${1:-}"
