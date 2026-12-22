#!/usr/bin/env bash
# Gera o site numa copia, com um rascunho, e confere a saida.
set -u
app="$(cd "$(dirname "$0")/.." && pwd)"
w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
cp -r "$app/site" "$app/gerar.sh" "$app/novo_post.sh" "$app/gerar.ofs" "$w/"
status=0
check() { if "${@:2}" >/dev/null 2>&1; then echo "PASS $1"; else echo "FAIL $1"; status=1; fi; }
check novo_post "$w/novo_post.sh" 'Ação "nova"'
check gera "$w/gerar.sh" https://exemplo.com
check post test -f "$w/publico/posts/primeiro-post/index.html"
check rascunho_fora test ! -e "$w/publico/posts/acao-nova"
for f in index.html feed.xml sitemap.xml estilo.css tags/ofs/index.html; do check "$f" test -f "$w/publico/$f"; done
exit $status
