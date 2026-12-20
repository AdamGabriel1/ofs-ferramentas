# ofs-ide-bundle

Pacote da extensão OFS para VS Code e VSCodium: instalador, configuração recomendada e checksums.

## Uso

    ./instalar.sh            # usa code, codium ou code-oss
    ./instalar.sh codium     # ou escolha o editor

O script confere o sha256 do `.vsix` antes de instalar. Depois, copie as linhas de `settings.recomendado.json` para as configurações do editor.

A extensão é a oficial do upstream (Samwns/Obsidian-Fault-Script, v3.0.13), sem alterações. Detalhes do conteúdo estão em `LEIA-ME.md`.

## Licença

Apache-2.0. Veja `LICENSE`.
