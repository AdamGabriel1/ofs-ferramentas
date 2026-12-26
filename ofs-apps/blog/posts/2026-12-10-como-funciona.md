# Como funciona

O `blog.ofs` lê cada arquivo de `posts/` a cada requisição e converte o Markdown para HTML com `markdown_html`.

- Rotas: `/` (lista) e `/post/:slug` (um post).
- O slug é o nome do arquivo sem `.md`.
- Texto e títulos passam por escape HTML.

Exemplo de código:

```
ofs run blog.ofs
```

Limite conhecido: sem tabelas e listas aninhadas (imagens já funcionam), porque o conversor da biblioteca `markdown` não as suporta.
