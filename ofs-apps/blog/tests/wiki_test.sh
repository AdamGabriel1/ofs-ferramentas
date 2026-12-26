#!/usr/bin/env bash
# Teste de ponta a ponta da wiki: login, edicao com e sem CSRF, pagina nova, escape e logout.
# Roda numa copia temporaria (com link para ofs-libs/), com WIKI_SENHA de teste.
set -uo pipefail
cd "$(dirname "$0")/.."
blog="$(pwd)"
repo="$(cd ../../.. && pwd)"
OFS="${OFS:-ofs}"
port=$((20000 + RANDOM % 20000))
senha="senha-de-teste-123"
work=$(mktemp -d)
mkdir -p "$work/ofs-ferramentas/ofs-apps/blog"
ln -s "$repo/ofs-libs" "$work/ofs-libs"
cp -r "$blog/blog.ofs" "$blog/wiki.ofs" "$blog/posts" "$blog/static" "$blog/wiki" "$work/ofs-ferramentas/ofs-apps/blog/"
sed -i "s/serve(app, 8090)/serve(app, $port)/" "$work/ofs-ferramentas/ofs-apps/blog/blog.ofs"
jar="$work/jar"

(cd "$work/ofs-ferramentas/ofs-apps/blog" && WIKI_SENHA="$senha" OFS_CRYSTALLIZE=0 NO_COLOR=1 OFS_PROGRESS=plain timeout 400 "$OFS" run blog.ofs >"$work/server.log" 2>&1) &
for _ in $(seq 1 120); do curl -s -o /dev/null "http://127.0.0.1:$port/" && break; sleep 0.25; done

status=0
pass() { echo "PASS $1"; }
fail() { echo "FAIL $1"; status=1; }
# $1 = descricao, $2 = status esperado, $3 = comando curl (sem -o/-w)
resp() { curl -s -o "$work/body" -w '%{http_code} %{redirect_url}' "$@" 2>/dev/null; }
expect_code() { # $1 descricao, $2 codigo, resto = args do curl
  local d="$1" c="$2"; shift 2
  local out; out=$(resp "$@")
  if [[ "${out%% *}" == "$c" ]]; then pass "$d -> $c"; else fail "$d (esperado $c, veio ${out%% *})"; fi
}
has() { grep -q -- "$1" "$work/body" && pass "$2" || fail "$2"; }
no() { ! grep -q -- "$1" "$work/body" && pass "$2" || fail "$2"; }

B="http://127.0.0.1:$port"
expect_code "wiki: indice publico" 200 "$B/wiki"; has "Bem-vinda" "indice mostra a pagina inicial"
expect_code "wiki: pagina publica" 200 "$B/wiki/bem-vindo"; has "primeira página" "pagina mostra o texto"
expect_code "editar sem login volta ao login" 303 "$B/wiki/bem-vindo/editar"
expect_code "senha errada" 401 -X POST --data-urlencode "senha=errada" "$B/entrar"
expect_code "senha certa entra" 303 -c "$jar" -X POST --data-urlencode "senha=$senha" "$B/entrar"
expect_code "editar com login abre o formulario" 200 -b "$jar" "$B/wiki/bem-vindo/editar"
token=$(grep -o 'name="csrf" value="[^"]*"' "$work/body" | sed 's/.*value="\([^"]*\)"/\1/')
[[ -n "$token" ]] && pass "formulario traz token CSRF" || fail "formulario sem token CSRF"
expect_code "salvar sem CSRF e recusado" 403 -b "$jar" -X POST --data-urlencode "texto=alterado sem token" "$B/wiki/bem-vindo/editar"
expect_code "salvar com CSRF" 303 -b "$jar" -X POST --data-urlencode "csrf=$token" --data-urlencode "texto=# Pagina editada

Texto novo." "$B/wiki/bem-vindo/editar"
expect_code "pagina mostra a edicao" 200 "$B/wiki/bem-vindo"; has "Texto novo" "edicao aparece"
expect_code "pagina nova pelo formulario" 303 -b "$jar" -X POST --data-urlencode "csrf=$token" --data-urlencode "slug=teste-wiki" "$B/novo"
expect_code "pagina nova: salvar" 303 -b "$jar" -X POST --data-urlencode "csrf=$token" --data-urlencode "texto=# Teste da wiki

<script>alert(1)</script> *ok*" "$B/wiki/teste-wiki/editar"
expect_code "pagina nova aparece no indice" 200 "$B/wiki"; has "Teste da wiki" "indice lista a pagina nova"
expect_code "HTML do texto e escapado" 200 "$B/wiki/teste-wiki"
no "<script>alert" "script nao vai cru para a pagina"; has "&lt;script&gt;" "script aparece escapado"
expect_code "slug invalido recusado" 400 -b "$jar" -X POST --data-urlencode "csrf=$token" --data-urlencode "slug=../blog" "$B/novo"
expect_code "pagina inexistente" 404 "$B/wiki/nao-existe"
expect_code "caminho malicioso nao vaza arquivo" 404 "$B/wiki/..%2Fblog"
expect_code "[[pagina]] vira link" 303 -b "$jar" -X POST --data-urlencode "csrf=$token" --data-urlencode "texto=# Bem-vindo

Veja [[teste-wiki]] e [[nao valido!]]." "$B/wiki/bem-vindo/editar"
expect_code "pagina com links" 200 "$B/wiki/bem-vindo"
has 'href="/wiki/teste-wiki"' "[[teste-wiki]] virou link para /wiki/teste-wiki"
has '\[\[nao valido!\]\]' "nome invalido fica como texto"
expect_code "historico lista a versao anterior" 200 -b "$jar" "$B/wiki/bem-vindo/historico"; has "versao 1" "historico mostra versao 1"
expect_code "versao 1 mostra o texto antigo" 200 "$B/wiki/bem-vindo/versao/1"; has "primeira" "versao 1 tem o texto original"
expect_code "editar versao antiga abre o texto dela" 200 -b "$jar" "$B/wiki/bem-vindo/editar?versao=1"; has "primeira" "editor carrega a versao 1"
expect_code "versao inexistente" 404 "$B/wiki/bem-vindo/versao/99"
expect_code "busca sem diferenciar maiusculas" 200 "$B/busca?q=VEJA"; has "/wiki/bem-vindo" "busca acha VEJA (minusculas no texto) em bem-vindo"
expect_code "busca sem resultado" 200 "$B/busca?q=zzzqqq"; has "Nada encontrado" "busca sem resultado diz isso"
expect_code "sair" 303 -b "$jar" -c "$jar" -X POST "$B/sair"
expect_code "depois de sair, editar volta ao login" 303 -b "$jar" "$B/wiki/bem-vindo/editar"

# limite de tentativas: a falha anterior (senha errada acima) ja conta 1; mais 4 chegam a 5
for _ in 1 2 3 4; do expect_code "falha de login" 401 -X POST --data-urlencode "senha=errada" "$B/entrar"; done
expect_code "5a falha de login" 401 -X POST --data-urlencode "senha=errada" "$B/entrar"
expect_code "bloqueado: senha certa tambem recusada" 429 -c "$work/jar2" -X POST --data-urlencode "senha=$senha" "$B/entrar"
has "Muitas tentativas" "pagina de bloqueio"
[[ -e "$work/jar2" ]] && ! grep -q 'wk' "$work/jar2" && pass "bloqueado nao emite cookie" || fail "bloqueado emitiu cookie"

if [[ -e "$work/ofs-ferramentas/ofs-apps/blog/wiki/.chave" ]]; then pass "chave criada na primeira execucao"; else fail "chave nao criada"; fi

for owner in $(ss -ltnp 2>/dev/null | grep ":$port " | grep -o 'pid=[0-9]*' | cut -d= -f2); do kill "$owner" 2>/dev/null; done
rm -rf "$work"
exit $status
