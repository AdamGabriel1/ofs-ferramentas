#!/usr/bin/env bash
set -u
app="$(cd "$(dirname "$0")/.." && pwd)"
w=$(mktemp -d); trap 'rm -rf "$w"' EXIT; cd "$w"; cp "$app/categorias.txt" .
status=0
tem() { if grep -qF -- "$2" <<<"$1"; then echo "PASS $2"; else echo "FAIL $2"; echo "$1"; status=1; fi; }
printf 'data;descricao;valor\n05/01/2026;Salario;5.000,00\n06/01/2026;Mercado;-45,90\n06/01/2026;Mercado;-45,90\n' > e.csv
printf 'OFXHEADER:100\n\n<OFX><STMTRS><CURDEF>BRL<BANKID>001<ACCTID>123\n<STMTTRN><TRNTYPE>DEBIT<DTPOSTED>20260110<TRNAMT>-30.00<FITID>a1<MEMO>Uber</STMTTRN></STMTRS></OFX>\n' > e.ofx
tem "$("$app/financas" importar e.csv 2>&1)" "total agora: 3"
tem "$("$app/financas" importar e.csv 2>&1)" "total antes: 3, total agora: 3"
tem "$("$app/financas" importar e.ofx 2>&1)" "total agora: 4"
r="$("$app/financas" relatorio --mes=2026-01 2>&1)"
tem "$r" "transporte"; tem "$r" "-91.80"; tem "$r" "saldo:    4878.20"
printf 'data,descricao,valor\n2026-02-01,ok,-1.00\n2026-02-01,ruim,"1,200"\n' > r.csv
tem "$("$app/financas" importar r.csv 2>&1)" "valor invalido"
tem "$("$app/financas" relatorio --mes=2026-02 2>&1)" "nenhum lancamento"
exit $status
