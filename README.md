# financas-ofs

Finanças pessoais no terminal: importa extratos para um SQLite local e mostra o mês por categoria.
Precisa do `ofs` e da `libsqlite3`.

```bash
./financas importar extrato.ofx          # ou .csv
./financas relatorio --mes=2026-01       # sem --mes: mês atual (UTC)
bash tests/run.sh
```

O banco (`financas.db`) e as regras (`categorias.txt`) são lidos da pasta atual (`--db=`, `--regras=`).
As categorias são calculadas no relatório: mudar as regras vale também para o que já foi importado.

CSV: cabeçalho e três colunas (data, descrição, valor), separadas por `;` ou `,`.

## Limites

- Importar de novo o mesmo arquivo não duplica. Em CSV, dois arquivos diferentes com uma linha idêntica
  (mesma data, valor e descrição) contam como o mesmo lançamento.
- O mesmo gasto importado por OFX e por CSV entra duas vezes.
- Uma moeda só. Pagamento de fatura do cartão aparece na conta e as compras no cartão: não some os dois sem uma categoria própria.
- Maiúsculas e minúsculas só são ignoradas em letras sem acento.

## Dependências

Vêm do Quarry (`ofs.claim` e `ofs.lode`), instaladas em `~/.ofs/libs`:

```bash
OFS_SOURCE=/caminho/do/ofs ofs quarry install
```

`OFS_SOURCE` é a pasta do fonte do OFS que contém `tools/quarry.ofs`.
