#!/usr/bin/env bash
# Cria posts/AAAA-MM-DD-slug.md com o titulo dado e registra o nome no topo de posts/lista.txt.
# Uso: ./novo_post.sh "Meu titulo"
set -euo pipefail
cd "$(dirname "$0")"
titulo="${1:?uso: novo_post.sh \"Titulo do post\"}"
slug=$(printf '%s' "$titulo" | iconv -f utf-8 -t ascii//TRANSLIT 2>/dev/null | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')
[[ -n "$slug" ]] || { echo "titulo sem letras ou numeros" >&2; exit 1; }
nome="$(date +%Y-%m-%d)-$slug.md"
[[ ! -e "posts/$nome" ]] || { echo "ja existe: posts/$nome" >&2; exit 1; }
printf '# %s\n\nEscreva aqui.\n' "$titulo" > "posts/$nome"
{ printf '%s\n' "$nome"; cat posts/lista.txt; } > posts/lista.tmp && mv posts/lista.tmp posts/lista.txt
echo "criado: posts/$nome (edite e recarregue a pagina)"
