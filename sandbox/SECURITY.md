# Seguranca do ofs-sandbox

## Objetivo

Executar um comando local com limites de tempo, memoria virtual, tamanho de
saida e rede bloqueada, para conter acidentes (loops, vazamentos, saida
descontrolada) e reduzir o raio de dano de codigo nao confiavel de forma
**melhor esforco**. Nao e uma fronteira de seguranca forte.

## Mecanismos

| Limite  | Mecanismo                                                                 | Falha observada |
|---------|---------------------------------------------------------------------------|-----------------|
| Tempo   | Timer no Node; `SIGKILL` no grupo de processos (`detached: true`).        | `tempoEstourado`, codigo 124 |
| Saida   | stdout+stderr contados em conjunto; ao exceder, o resto e descartado e o grupo e morto. | `saidaExcedida`, codigo 125 |
| Memoria | `ulimit -v` (memoria virtual) aplicado por `sh` antes do `exec` do comando. | `memoriaEstourada` por padrao no stderr (MemoryError, ENOMEM, out of memory, bad_alloc) |
| Rede    | `unshare -rn` (user + network namespace sem privilegio) quando disponivel. | `redeBloqueada`; ausente, o aviso e exibido |

Em todos os casos o comando e executado com `spawn` sem shell (argv direto).
O wrapper `sh` apenas define `ulimit` e executa o comando com `exec "$@"`.

## Modelo de ameaca

Protege contra:
- Loops infinitos e travamentos (tempo).
- Impressao excessiva de dados que sobrecarrega o chamador (saida).
- Alocacao descontrolada de memoria virtual (memoria), com sinal de estouro.
- Conexoes de rede acidentais ou exfiltracao simples por rede (rede), quando `unshare -rn` funciona.

## O que NAO isola

- **Disco**: o processo ve e pode gravar nos arquivos com as permissoes do
  usuario. Nao ha chroot, mount namespace nem quota.
- **Fork bomb**: sem cgroup, nenhum limite de processos e aplicado. O grupo
  de processos e morto ao final, mas uma bomba de garfo pode saturar a
  maquina durante a execucao (ate o tempo limite).
- **Memoria fisica**: `ulimit -v` limita memoria *virtual*. Runtimes com
  grandes reservas de enderecos (como o V8 do Node) podem nao iniciar com
  limites baixos. Nao ha limite de RSS.
- **CPU**: nao ha limite de uso de CPU, apenas de tempo de parede.
- **Processos que escapam do grupo** (`setsid`, daemons): o kill por grupo
  nao os alcanca; o timeout nao garante encerramento deles.
- **Rede**: quando `unshare -rn` nao esta disponivel, a rede fica livre e o
  CLI avisa. Sockets Unix abertos antes (ex.: via descritores herdados) nao
  sao filtrados.
- **Ambiente e credenciais**: o ambiente do processo e herdado integralmente.
  Variaveis e arquivos sensiveis continuam acessiveis.
- **Syscalls e kernel**: sem seccomp, sem capabilities restritas. Explorar o
  kernel ou o proprio runtime nao e contido.
- **Side channels, tempo de CPU compartilhado, leitura de /proc** de outros
  processos do mesmo usuario.

Para isolamento real de codigo hostil use containers, VMs ou um sandbox
dedicado (ex.: bubblewrap com seccomp, gVisor, Firecracker).

## Cgroup v2

Neste ambiente, `/sys/fs/cgroup` permite criar sub-cgroups, mas os
controladores `memory` e `pids` nao sao delegados para eles (escrita em
`cgroup.subtree_control` negada). Por isso o runtime usa apenas `ulimit`.
Nao ha implementacao de cgroup; ela seria o caminho para limite de RSS e de
processos (fork bomb).

## Reporte

Problemas de seguranca: abrir issue privada no repositorio do projeto.
