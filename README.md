# ofs-ferramentas

Ferramentas para programar em OFS (Obsidian Fault Script).

| Pasta | O que é | Testes |
|---|---|---|
| `ide-bundle/` | Extensão para VS Code e VSCodium, gramática e servidor de linguagem (LSP) | `cd ide-bundle/gramatica && npm ci && npm test && npm run test:lsp` |
| `workbench/` | Adaptador de depuração (`ofsdap`), benchmark (`ofsbench`), tradutor `py2ofs`, editor no navegador, motor 2D e exemplos do Rosetta Code | `cd workbench && bash tests/run.sh && bash tests/run_ferramentas.sh` |
| `sandbox/` | Executa programas OFS com limite de tempo, memória, saída e rede | `cd sandbox && node --test test/` |
| `ofs-apps/` | Apps escritos em OFS: blog e wiki, encurtador de links, finanças (OFX/CSV) e gerador de blog estático | veja [ofs-apps/README.md](ofs-apps/README.md) |
| `verify/` | Roda as suítes de todos os projetos OFS e confere se estão prontos para release | `bash verify/tests/run_all.sh` |

O editor do `workbench/`, o `ofs-apps/blog/` e o `verify/` esperam o repositório `ofs-libs` ao lado deste.

## Origem

Reúne, com o histórico de commits, `ofs-workbench`, `ofs-ide-bundle`, `ofs-sandbox` e `ofs-verify`. Eles já tinham absorvido `ofsdap`, `ofsbench`, `py2ofs`, `ofs-rosetta-solutions`, `ofs-language` e `ofs-release-check`.

## Licença

Apache-2.0 (veja [LICENSE](LICENSE)), exceto os apps de `ofs-apps/`, que são MIT. A licença de cada pasta vale para o conteúdo dela.
