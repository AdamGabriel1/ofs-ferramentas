# Revisao de ofs-sandbox

Escopo: `src/index.js`, `bin/ofs-sandbox.js`, `test/sandbox.test.js`. Sem commit.

## Verificado sem achado

- **Injecao de argumentos (shell):** nao ha. O comando nao passa por string de shell.
  O wrapper `sh -c 'ulimit -v "$1" || exit 126; shift; exec "$@"'` recebe o limite e o
  argv como argumentos posicionais, e `"$@"` os preserva. `memoria` e `saida` passam por
  regex antes de chegar ao wrapper; o unico valor que entra no shell e um numero.
- **Limite de saida que nao corta:** corta corretamente. stdout e stderr dividem o mesmo
  contador em bytes, o chunk que estoura e truncado em `restante`, e o processo e morto.
  Testado por `saida excessiva...` e pela CLI (`--saida 4K -- yes` retorna 125).
- **Kill do grupo no timeout:** `detached: true` + `process.kill(-pid, 'SIGKILL')` mata
  netos que continuam no grupo. Corrigido apenas o caso de neto que escapa (ver abaixo).

## Issues corrigidos

1. **Chamada presa apos timeout (neto com setsid).** Um neto que sai do grupo
   (`setsid`) segura o pipe de stdout/stderr. O evento `close` so dispara quando os pipes
   fecham, entao `executar` so resolvia quando o neto terminava. Medido: limite de 1s
   resolvia em ~7s; com um daemon, nunca resolvia. Tambem afetava o caminho de saida
   normal (o timer nao era cancelado no `exit`).
   Correcao: ao expirar o timer ou ao estourar a saida, `fechar()` destroi stdout/stderr.
   O timer agora so marca `tempoEstourado` se o processo principal ainda nao saiu
   (`saiu`), e nao e cancelado no `exit`, para limitar o tempo total.

2. **Tempo acima de 2^31-1 ms estourava o setTimeout.** `tempo('3000000')` e
   `tempo('Infinity')` passavam na validacao; `setTimeout` com valor acima de 2^31-1 ms
   dispara quase imediatamente, matando o processo no ato.
   Correcao: `tempo()` rejeita valores acima de 2147483 s.

3. **Erro de validacao lancado de forma sincrona.** `executar` nao era `async`, entao
   `tempo`/`tamanho` invalidos lancavam sincronamente, contrario ao contrato documentado
   ("rejeita apenas em erro de uso"). Correcao: `async function executar`.

## Issues considerados e nao alterados

- **`matar()` engole qualquer erro de `process.kill`.** O unico erro realista e ESRCH
  (grupo ja encerrado), que e o esperado. Um EPERM nao e possivel para um grupo do proprio
  usuario. Mantido; trocar por rethrow derrubaria o processo dentro de um handler de evento.
- **Neto que chama `setsid` continua vivo apos o timeout.** A chamada agora retorna no
  prazo, mas o processo escapado nao e morto. Isso e limite conhecido do kill por grupo;
  o correto seria PID namespace ou cgroups. Nao corrigido (escopo maior).
- **`redeDisponivel()` usa `spawnSync` sem limite.** Observado no ambiente de teste:
  `unshare -rn` as vezes trava o processo Node inteiro (~1/3 das execucoes do probe,
  inclusive no original, sob load ~12-19). Como trava o event loop, `timeout` do spawnSync
  nao ajuda. Parece ser o ambiente (userns sob carga), nao o codigo; nao alterado.

## Testes

Novos em `test/sandbox.test.js`:
- `neto que escapa do grupo (setsid) nao prende a chamada apos timeout` (falha no original: 15s)
- `neto que escapa do grupo nao prende a chamada apos saida normal` (falha no original: 15s)
- `limites invalidos viram rejeicao, inclusive tempo que estoura setTimeout` (falha no original)

Os testes existentes nao mudaram.

## Validacao

- `node --test test/`: 8/8 passando na execucao final.
- Os 3 testes novos foram rodados contra uma copia do original: falham.
- CLI: `--tempo 3000000` -> 2; `--tempo 1 -- sleep 5` -> 124; `--saida 4K -- yes` -> 125.
- Os testes de memoria e rede sao sensiveis a tempo nesta maquina; sob carga alta
  o `unshare` atrasa e o teste de memoria pode estourar o limite de 20s. Passou nas
  execucoes finais com carga menor.
