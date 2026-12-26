#!/usr/bin/env bash
# Teste de fumaca do blog: sobe o servidor numa porta livre e confere as rotas.
# Usa uma pasta temporaria com a mesma profundidade de pastas (link para ofs-libs/),
# porque o blog faz attach com caminhos relativos.
set -uo pipefail
cd "$(dirname "$0")/.."
blog="$(pwd)"
repo="$(cd ../../.. && pwd)"
OFS="${OFS:-ofs}"
port=$((20000 + RANDOM % 20000))
work=$(mktemp -d)
mkdir -p "$work/ofs-ferramentas/ofs-apps/blog"
ln -s "$repo/ofs-libs" "$work/ofs-libs"
cp -r "$blog/blog.ofs" "$blog/wiki.ofs" "$blog/posts" "$blog/static" "$blog/wiki" "$work/ofs-ferramentas/ofs-apps/blog/"
sed -i "s/serve(app, 8090)/serve(app, $port)/" "$work/ofs-ferramentas/ofs-apps/blog/blog.ofs"

(cd "$work/ofs-ferramentas/ofs-apps/blog" && WIKI_SENHA="senha-de-teste-123" OFS_CRYSTALLIZE=0 NO_COLOR=1 OFS_PROGRESS=plain timeout 300 "$OFS" run blog.ofs >"$work/server.log" 2>&1) &
for _ in $(seq 1 120); do curl -s -o /dev/null "http://127.0.0.1:$port/" && break; sleep 0.25; done

status=0
check() { # $1 = caminho, $2 = status esperado, $3 = texto que deve aparecer (opcional)
  local body="$work/body" code
  code=$(curl -s -o "$body" -w '%{http_code}' "http://127.0.0.1:$port$1")
  if [[ "$code" != "$2" ]]; then echo "FAIL $1 (esperado $2, veio $code)"; status=1; return; fi
  if [[ -n "${3:-}" ]] && ! grep -q "$3" "$body"; then echo "FAIL $1 (sem o texto '$3')"; status=1; return; fi
  echo "PASS $1 -> $2"
}
check / 200 "Bem-vindo ao blog"
check /style.css 200
check /post/2026-12-01-bem-vindo 200 "Bem-vindo ao blog"
check /post/nao-existe 404
check /post/..%2Fblog 404

for owner in $(ss -ltnp 2>/dev/null | grep ":$port " | grep -o 'pid=[0-9]*' | cut -d= -f2); do kill "$owner" 2>/dev/null; done
rm -rf "$work"
exit $status
