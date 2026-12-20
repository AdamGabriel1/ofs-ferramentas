# ofs-ide-bundle

Pacote da extensão OFS para VS Code e VSCodium: instalador, configuração recomendada e checksums.

## Uso

    ./instalar.sh            # usa code, codium ou code-oss
    ./instalar.sh codium     # ou escolha o editor

O script confere o sha256 do `.vsix` antes de instalar. Depois, copie as linhas de `settings.recomendado.json` para as configurações do editor.

A extensão é a oficial do upstream (Samwns/Obsidian-Fault-Script, v3.0.13), sem alterações. Detalhes do conteúdo estão em `LEIA-ME.md`.

## Licença

Apache-2.0. Veja `LICENSE`.

## Gramática e amostras (`gramatica/`)

Antigo repositório `ofs-language`. Contém a cópia da grammar TextMate (`syntaxes/ofs.tmLanguage.json`), as amostras (`samples/`), os testes da grammar e os testes do LSP.

    cd gramatica && npm ci && npm test && npm run test:lsp

O workflow `.github/workflows/gramatica.yml` roda os dois testes em Node 22, 24, 26 e 26.13.1.
