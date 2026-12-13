'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { executar, redeDisponivel } = require('../src/index.js');

test('comando normal passa', async () => {
  const r = await executar(['echo', 'ola'], { tempo: 5, memoria: '256M', saida: '64K' });
  assert.equal(r.codigo, 0);
  assert.equal(r.stdout, 'ola\n');
  assert.equal(r.tempoEstourado, false);
  assert.equal(r.saidaExcedida, false);
  assert.equal(r.memoriaEstourada, false);
});

test('timeout dispara e mata o processo', async () => {
  const r = await executar(['sleep', '30'], { tempo: 1 });
  assert.equal(r.tempoEstourado, true);
  assert.notEqual(r.codigo, 0);
  assert.ok(r.duracaoMs < 5000, `duracao ${r.duracaoMs}ms`);
});

test('saida excessiva e cortada e o processo encerrado', async () => {
  const r = await executar(['yes'], { tempo: 5, saida: '64K' });
  assert.equal(r.saidaExcedida, true);
  assert.ok(Buffer.byteLength(r.stdout) <= 64 * 1024);
  assert.ok(Buffer.byteLength(r.stdout) > 0);
});

test('memoria estourada e detectada', async () => {
  const r = await executar(['python3', '-c', "x = b'a' * (400 << 20); print('nao deveria chegar')"], {
    tempo: 20,
    memoria: '256M',
  });
  assert.equal(r.memoriaEstourada, true, `stderr: ${r.stderr}`);
  assert.notEqual(r.codigo, 0);
});

test('rede bloqueada: so o loopback existe no netns', { skip: !redeDisponivel() && 'unshare -rn indisponivel' }, async () => {
  const r = await executar(['sh', '-c', "tail -n +3 /proc/net/dev | cut -d: -f1 | tr -d ' '"], { tempo: 5 });
  assert.equal(r.redeBloqueada, true);
  assert.equal(r.stdout, 'lo\n');
});

test('neto que escapa do grupo (setsid) nao prende a chamada apos timeout', async () => {
  const r = await executar(['sh', '-c', 'setsid sleep 15 & sleep 15'], { tempo: 2 });
  assert.equal(r.tempoEstourado, true);
  assert.ok(r.duracaoMs < 10000, `duracao ${r.duracaoMs}ms`);
});

test('neto que escapa do grupo nao prende a chamada apos saida normal', async () => {
  const r = await executar(['sh', '-c', 'setsid sleep 15 &'], { tempo: 3 });
  assert.equal(r.codigo, 0);
  assert.equal(r.tempoEstourado, false);
  assert.ok(r.duracaoMs < 10000, `duracao ${r.duracaoMs}ms`);
});

test('limites invalidos viram rejeicao, inclusive tempo que estoura setTimeout', async () => {
  await assert.rejects(executar(['true'], { tempo: 'Infinity' }), /tempo invalido/);
  await assert.rejects(executar(['true'], { tempo: '3000000' }), /tempo invalido/);
  await assert.rejects(executar(['true'], { saida: 'x' }), /tamanho invalido/);
});
