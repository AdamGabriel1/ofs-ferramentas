# ofs-apps

Aplicativos escritos em OFS (Obsidian Fault Script). Todos rodam no seu computador.

| Pasta | O que é | Testes |
|---|---|---|
| `blog/` | Blog e wiki com login, histórico e busca | `bash blog/tests/smoke.sh && bash blog/tests/wiki_test.sh` |
| `encurtador/` | Encurtador de links com SQLite e contagem de acessos | `bash encurtador/tests/run.sh` |
| `financas/` | Importa extratos OFX e CSV e resume o mês por categoria | `bash financas/tests/run.sh` |
| `gerador-blog/` | Gera um blog estático a partir de Markdown | `bash gerador-blog/tests/run.sh` |

O `blog/` espera o repositório `ofs-libs` ao lado de `ofs-ferramentas`. Os outros instalam as dependências pelo `ofs.lode`.

## Origem

Reúne, com o histórico de commits, `blog-ofs`, `encurtador-ofs`, `financas-ofs` e `gerador-blog-ofs`.

## Licença

Cada pasta tem a própria licença.
