# gerador-blog-ofs

Blog estático em Markdown, gerado pelo pacote `ssg`. Precisa do `ofs`.

```bash
./novo_post.sh "Título"                       # cria um rascunho em site/conteudo/posts/
./gerar.sh https://usuario.github.io/blog     # saída em publico/ (sem URL: sem feed e sitemap)
bash tests/run.sh
```

Para ver localmente, gere sem URL e rode `python3 -m http.server -d publico 8000 --bind 127.0.0.1`.
Título do site e descrição ficam em `gerar.sh`; aparência em `site/modelos/` e `site/estatico/`.

Difere do `blog-ofs`, que é um servidor com wiki e login.

## Dependências

Vêm do Quarry (`ofs.claim` e `ofs.lode`), instaladas em `~/.ofs/libs`:

```bash
OFS_SOURCE=/caminho/do/ofs ofs quarry install
```

`OFS_SOURCE` é a pasta do fonte do OFS que contém `tools/quarry.ofs`.
