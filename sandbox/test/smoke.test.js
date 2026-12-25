'use strict';

// Smoke tests dos pontos de entrada publicos: API (src/index.js) e CLI (bin/ofs-sandbox.js).
// Complementam sandbox.test.js, cobrindo helpers de parsing e a CLI.

const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { executar, tamanho, tempo, redeDisponivel } = require('../src/index.js');

const BIN = path.join(__dirname, '..', 'bin', 'ofs-sandbox.js');
const cli = (args) => spawnSync(process.execPath, [BIN, ...args], { encoding: 'utf8', timeout: 30000 });

// --- helpers exportados ---

test('tamanho: converte unidades e rejeita entrada invalida', () => {
  assert.equal(tamanho('512'), 512);
  assert.equal(tamanho('64K'), 64 * 1024);
  assert.equal(tamanho('64kb'), 64 * 1024);
  assert.equal(tamanho('256M'), 256 * 1024 * 1024);
  assert.equal(tamanho('1G'), 1024 ** 3);
  for (const v of ['', 'x', '1.5M', '-1M', '1T']) {
    assert.throws(() => tamanho(v), /tamanho invalido/, v);
  }
});

test('tempo: aceita segundos positivos e rejeita fora do intervalo', () => {
  assert.equal(tempo('5'), 5);
  assert.equal(tempo(2), 2);
  for (const v of ['0', '-1', 'abc', 'Infinity', '2147484']) {
    assert.throws(() => tempo(v), /tempo invalido/, String(v));
  }
});

test('redeDisponivel: retorna booleano estavel entre chamadas', () => {
  const a = redeDisponivel();
  assert.equal(typeof a, 'boolean');
  assert.equal(redeDisponivel(), a);
});

// --- executar() ---

test('executar: argv invalido rejeita com TypeError', async () => {
  await assert.rejects(executar([]), TypeError);
  await assert.rejects(executar('ls'), TypeError);
});

test('executar: forma do resultado e separacao stdout/stderr/codigo', async () => {
  const r = await executar(['sh', '-c', 'echo out; echo err >&2; exit 3'], { tempo: 5 });
  assert.equal(r.codigo, 3);
  assert.equal(r.sinal, null);
  assert.equal(r.stdout, 'out\n');
  assert.equal(r.stderr, 'err\n');
  assert.equal(r.tempoEstourado, false);
  assert.equal(r.saidaExcedida, false);
  assert.equal(r.memoriaEstourada, false);
  assert.equal(typeof r.redeBloqueada, 'boolean');
  assert.equal(typeof r.duracaoMs, 'number');
});

test('executar: tempo - comando que passa do limite e encerrado', async () => {
  const r = await executar(['sleep', '30'], { tempo: 1 });
  assert.equal(r.tempoEstourado, true);
  assert.notEqual(r.codigo, 0);
});

test('executar: saida - stdout+stderr somados respeitam o limite', async () => {
  const r = await executar(['sh', '-c', 'head -c 200 /dev/zero; head -c 200 /dev/zero >&2'], {
    saida: '100',
    tempo: 5,
  });
  assert.equal(r.saidaExcedida, true);
  assert.ok(Buffer.byteLength(r.stdout) + Buffer.byteLength(r.stderr) <= 100);
});

test('executar: memoria - limite chega ao processo como ulimit -v em KB', async () => {
  const r = await executar(['sh', '-c', 'ulimit -v'], { memoria: '64M', tempo: 5 });
  assert.equal(r.codigo, 0);
  assert.equal(Number(r.stdout.trim()), 64 * 1024);
});

test('executar: memoria - estouro e detectado pelo padrao no stderr', async () => {
  const r = await executar(['sh', '-c', 'echo MemoryError >&2; exit 1'], { tempo: 5 });
  assert.equal(r.memoriaEstourada, true);
  assert.equal(r.codigo, 1);
});

test('executar: rede - bloqueada expoe apenas loopback', { skip: !redeDisponivel() && 'unshare -rn indisponivel' }, async () => {
  const r = await executar(['sh', '-c', "tail -n +3 /proc/net/dev | cut -d: -f1 | tr -d ' '"], { tempo: 5 });
  assert.equal(r.redeBloqueada, true);
  assert.equal(r.stdout, 'lo\n');
});

// --- CLI (bin/ofs-sandbox.js) ---

test('CLI: --ajuda imprime uso e sai 0', () => {
  const r = cli(['--ajuda']);
  assert.equal(r.status, 0);
  assert.match(r.stdout, /uso: ofs-sandbox/);
});

test('CLI: erros de uso saem 2 sem executar o comando', () => {
  assert.equal(cli([]).status, 2, 'comando ausente');
  assert.equal(cli(['--opcao-inexistente', '--', 'true']).status, 2, 'opcao desconhecida');
  assert.equal(cli(['--tempo']).status, 2, 'falta valor');
  assert.equal(cli(['--tempo', 'abc', '--', 'true']).status, 2, 'tempo invalido');
  assert.equal(cli(['--memoria=x', '--', 'true']).status, 2, 'memoria invalida');
});

test('CLI: comando normal repassa stdout e propaga o codigo de saida', () => {
  const ok = cli(['--', 'sh', '-c', 'echo ola']);
  assert.equal(ok.status, 0);
  assert.equal(ok.stdout, 'ola\n');
  assert.equal(cli(['--', 'sh', '-c', 'exit 7']).status, 7);
});

test('CLI: tempo - timeout sai 124 e avisa no stderr', () => {
  const r = cli(['--tempo', '1', '--', 'sleep', '30']);
  assert.equal(r.status, 124);
  assert.match(r.stderr, /tempo esgotado/);
});

test('CLI: saida - excesso sai 125, avisa e corta a saida', () => {
  const r = cli(['--saida', '1K', '--', 'yes']);
  assert.equal(r.status, 125);
  assert.match(r.stderr, /saida excedeu/);
  assert.ok(Buffer.byteLength(r.stdout) <= 1024);
});

test('CLI: memoria - opcao --memoria chega ao processo', () => {
  const r = cli(['--memoria', '64M', '--', 'sh', '-c', 'ulimit -v']);
  assert.equal(r.status, 0);
  assert.equal(r.stdout.trim(), String(64 * 1024));
});

test('CLI: rede - aviso so aparece quando o isolamento nao esta disponivel', () => {
  const r = cli(['--', 'sh', '-c', 'echo ok']);
  if (redeDisponivel()) assert.doesNotMatch(r.stderr, /rede nao isolada/);
  else assert.match(r.stderr, /rede nao isolada/);
});
