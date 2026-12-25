#!/usr/bin/env bash
# Uso: ./novo_post.sh "Titulo do post"
set -eu
cd "$(dirname "$0")"
titulo="${1:?informe o titulo}"
titulo="${titulo//\"/\'}"
nome=$(iconv -f utf-8 -t ascii//TRANSLIT <<<"$titulo" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-//;s/-$//')
arq="site/conteudo/posts/$nome.md"
[ -n "$nome" ] && [ ! -e "$arq" ] || { echo "nome vazio ou post ja existe: $arq" >&2; exit 1; }
printf -- '---\ntitulo: "%s"\ndata: %s\ntags: ofs\nrascunho: sim\n---\n\nTexto aqui.\n' "$titulo" "$(date +%F)" > "$arq"
echo "$arq (tire 'rascunho: sim' para publicar)"
