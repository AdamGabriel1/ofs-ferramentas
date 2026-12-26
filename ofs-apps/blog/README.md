# Blog OFS

Blog de protótipo, rodando só na sua máquina (`127.0.0.1`). Usa o `ofsweb` e o `markdown` de `ofs-libs/pacotes/`, com `ofs-libs` clonado ao lado de `ofs-ferramentas`.

## Rodar

A partir desta pasta. Defina `WIKI_SENHA` (12 caracteres ou mais): é a senha para editar a wiki. Sem ela o servidor não sobe.

Se o seu shell for fish, use `bash -c` para carregar o ambiente do `ofs`:

```fish
bash -c 'set -a; . ~/.local/bin/ofs.env; set +a; WIKI_SENHA="sua-senha-longa" ofs run blog.ofs'
```

No bash ou zsh:

```bash
set -a; . ~/.local/bin/ofs.env; set +a
WIKI_SENHA="sua-senha-longa" ofs run blog.ofs
```

Abra http://127.0.0.1:8090 (blog) e http://127.0.0.1:8090/wiki (wiki).

## Wiki

- Páginas em `wiki/<nome>.md`. Qualquer um lê; editar exige login em `/entrar`.
- `/novo` cria uma página (nome com letras minúsculas, números e hífen). `Editar` abre o formulário de texto Markdown.
- O índice (`wiki/indice.txt`) é mantido pela própria aplicação.
- **Links entre páginas:** `[[nome-da-pagina]]` vira link para `/wiki/nome-da-pagina`. Nome inválido (fora de `a-z 0-9 -`) fica como texto.
- **Histórico:** cada gravação guarda o texto anterior em `wiki/versoes/<pagina>.<n>.md`. `/wiki/<pagina>/historico` lista as versões; `/wiki/<pagina>/versao/<n>` mostra uma; "Abrir no editor" carrega essa versão no formulário (restaurar = salvar).
- **Busca:** `/busca?q=...` procura no texto e no nome das páginas, sem diferenciar maiúsculas (só ASCII; acentos são comparados como bytes).
- A chave de assinatura fica em `wiki/.chave`, criada na primeira execução. Está no `.gitignore`. Apagar o arquivo desconecta todos os logins.
- Testes: `bash tests/wiki_test.sh` (41 verificações: login, CSRF, pagina nova, escape de HTML, links, historico, busca, logout).

Decisões (e por que):

- **Senha única em `WIKI_SENHA`**, comparada em tempo constante. O pacote `senha` (PBKDF2, 600000 iterações) leva cerca de 3 minutos por verificação neste `ofs`, então não serve para login.
- **Sessão em cookie assinado** (`cookies-assinados`), sem estado no servidor: o cookie `wk` é `admin.<assinatura>`.
- **CSRF** (pacote `csrf`) em todo formulário que altera algo, ligado ao cookie de login.

Limites da wiki:

- Limite de tentativas: 5 senhas erradas seguidas bloqueiam o login por 15 minutos (estado em `wiki/.falhas`, global, sem IP). Ainda assim, o servidor só escuta em `127.0.0.1`.
- O cookie não expira no servidor: vale até apagar o cookie, ou até apagar `wiki/.chave`.
- Uma página tem no máximo 60000 caracteres. Sem anexos e sem upload de imagens (só referência por URL ou caminho). O histórico cresce sem limite (uma cópia por gravação).
- `[[...]]` dentro de bloco de código também vira link.
- Não há edição concorrente: a última gravação vence.

## Escrever um post

O jeito mais rápido: `./novo_post.sh "Título do post"` cria o arquivo com a data de hoje e registra o nome em `posts/lista.txt`.

Teste de fumaça (sobe o servidor numa porta livre e confere as rotas): `bash tests/smoke.sh`.

Manualmente:

1. Crie `posts/AAAA-MM-DD-titulo.md` com `# Título` na primeira linha.
2. Adicione o nome do arquivo em `posts/lista.txt`, na linha do topo (mais novo primeiro).
3. Recarregue a página. Não precisa reiniciar o servidor.

O slug da URL é o nome do arquivo sem `.md`.

## Limites conhecidos

- A lista de posts é o arquivo `posts/lista.txt`, mantido à mão. A stdlib instalada ainda não tem `fs.list`; o `fs-walk` do repositório precisa de funções que não existem nesta versão.
- Markdown sem tabelas, listas aninhadas, citações ou front matter (imagens já funcionam, pelo pacote `markdown`).
- Sem HTTPS (ver `ofsweb/docs/https.md` para usar um proxy reverso).
- Só `127.0.0.1`. Não exponha esta porta na rede sem proxy e revisão.
