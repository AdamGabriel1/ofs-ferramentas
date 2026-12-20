# ofs-verify

Roda a suíte de cada projeto OFS listado em `projetos.tsv` e gera um relatório com o resultado de cada um.

## Uso

    ./verify.sh                     # roda todos os projetos
    ./verify.sh -t 300              # timeout padrão por projeto, em segundos
    ./verify.sh -R                  # só refaz o relatório a partir dos logs

Opções: `-c` (arquivo de configuração), `-r` (raiz dos projetos), `-o` (pasta de saída) e `-t` (timeout).

Saída: `relatorio.md` e `relatorio.json`, com os logs em `logs/`.

## Formato de `projetos.tsv`

    projeto<TAB>diretorio<TAB>comando[<TAB>timeout]

Use `-` como comando quando o projeto não tiver suíte. Ele aparece no relatório como NÃO VERIFICADO, sem comando inventado.

## Testes

    bash tests/test_runner.sh

Os casos de teste ficam em `tests/fixtures/` (passa, falha e lento).

Ver também `REVISAO.md`.
