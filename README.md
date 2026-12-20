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

## Checagem de release

    python3 release/ofs_release_check.py            # raiz padrao: linguagem-ofs/, relatorio no stdout

Para cada projeto de primeiro nivel, confere `.git`, licença (Apache-2.0 ou MIT, consistente com o README e o `package.json`/`Cargo.toml`), versão, `.gitignore` e artefatos acima de 5 MiB. Veio do antigo `ofs-release-check`, que foi unificado aqui.

## Testes

    bash tests/run_all.sh          # runner e checagem de release

Os casos de teste ficam em `tests/fixtures/` (passa, falha e lento).

Ver também `REVISAO.md`.
