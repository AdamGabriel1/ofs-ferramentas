#!/usr/bin/env bash
set -u
app="$(cd "$(dirname "$0")/.." && pwd)"
w=$(mktemp -d); port=$((20000 + RANDOM % 20000)); base="http://127.0.0.1:$port"
NO_COLOR=1 timeout 200 "$app/rodar.sh" --porta=$port --db="$w/t.db" >"$w/log" 2>&1 & srv=$!
trap 'kill $srv 2>/dev/null; rm -rf "$w"' EXIT
for _ in $(seq 1 400); do curl -s -o /dev/null "$base/" && break; sleep 0.25; done
status=0
check() { if [[ "$2" == *"$3"* ]]; then echo "PASS $1"; else echo "FAIL $1: $2"; status=1; fi; }
r=$(curl -s -i --data-urlencode 'url=https://exemplo.com/a?b=1&c=2' "$base/")
check cria "$r" " 201 "
id=$(grep -o 'href="/[a-z0-9]*"' <<<"$r" | head -1 | cut -d/ -f2 | tr -d '"')
check redireciona "$(curl -s -i "$base/$id")" "Location: https://exemplo.com/a?b=1&c=2"
check conta "$(curl -s "$base/$id/info")" "Acessos: 1"
check esquema "$(curl -s -i --data-urlencode 'url=javascript:alert(1)' "$base/")" " 400 "
check crlf "$(curl -s -i --data 'url=https://a.com/%0d%0aX-Mal:1' "$base/")" " 400 "
check origem "$(curl -s -i -H 'Origin: http://outro.example' -d url=https://a.com/ "$base/")" " 403 "
check inexistente "$(curl -s -i "$base/naoexiste")" " 404 "
[ $status -ne 0 ] && cat "$w/log"
exit $status
