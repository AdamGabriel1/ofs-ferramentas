# ofs-sandbox

Executa um comando com limites de tempo, memória, saída e rede. Funciona melhor em Linux (melhor esforço).

## Uso

    node bin/ofs-sandbox.js [--tempo S] [--memoria 256M] [--saida 64K] [--permitir-rede] -- <comando> [args...]

| Opção | Padrão | Descrição |
|---|---|---|
| `--tempo S` | 5 | Limite de tempo em segundos |
| `--memoria T` | 256M | Limite de memória virtual (`ulimit -v`) |
| `--saida T` | 64K | Limite de stdout e stderr somados |
| `--permitir-rede` | bloqueada | Não isola a rede |

Exemplo:

    ofs-sandbox --tempo 2 --saida 4K -- ofs run programa.ofs

Como API, `src/index.js` exporta `executar`, `tamanho`, `tempo` e `redeDisponivel`.

## Testes

    npm test

Ver `SECURITY.md` para o modelo de ameaça e `REVISAO.md` para o estado da revisão.

## Licença

Apache-2.0. Veja `LICENSE`.
