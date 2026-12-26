# encurtador-ofs

Encurtador de links com contagem de acessos. Precisa do `ofs` e da `libsqlite3`.

```bash
./rodar.sh                 # http://127.0.0.1:8091  (--porta=, --db=)
bash tests/run.sh
```

Rotas: `/` (formulário), `/<id>` (redireciona), `/<id>/info` (destino e acessos).

## Limites

- Só `127.0.0.1`, sem login: não exponha na rede.
- Limite de criação global (20 de rajada, 1 por segundo).
- Endereços com acento precisam estar codificados (`%XX`).
- Atende uma conexão por vez.

## Dependências

Vêm do Quarry (`ofs.claim` e `ofs.lode`), instaladas em `~/.ofs/libs`:

```bash
OFS_SOURCE=/caminho/do/ofs ofs quarry install
```

`OFS_SOURCE` é a pasta do fonte do OFS que contém `tools/quarry.ofs`.
