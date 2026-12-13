#!/usr/bin/env node
'use strict';

const os = require('node:os');
const { executar, tamanho, tempo } = require('../src/index.js');

const AJUDA = `uso: ofs-sandbox [--tempo S] [--memoria 256M] [--saida 64K] [--permitir-rede] -- <comando> [args...]

  --tempo S          limite de tempo em segundos (padrao 5)
  --memoria T        limite de memoria virtual, ulimit -v (padrao 256M)
  --saida T          limite de stdout+stderr somados (padrao 64K)
  --permitir-rede    nao isolar a rede (padrao: bloqueada quando possivel)

Codigos de saida: comando original; 124 tempo esgotado; 125 saida excedida.`;

function parsear(args) {
  const opcoes = {};
  let i = 0;
  for (; i < args.length; i++) {
    const a = args[i];
    if (a === '--') { i++; break; }
    if (a === '-h' || a === '--ajuda') return { ajuda: true };
    if (a === '--permitir-rede') { opcoes.permitirRede = true; continue; }
    const m = /^--(tempo|memoria|saida)(?:=(.*))?$/.exec(a);
    if (!m) throw new Error(`opcao desconhecida: ${a}`);
    const valor = m[2] ?? args[++i];
    if (valor === undefined) throw new Error(`falta valor para --${m[1]}`);
    opcoes[m[1]] = valor;
  }
  return { opcoes, comando: args.slice(i) };
}

async function main() {
  let parsed;
  try {
    parsed = parsear(process.argv.slice(2));
  } catch (err) {
    console.error(`ofs-sandbox: ${err.message}\n${AJUDA}`);
    return 2;
  }
  if (parsed.ajuda) { console.log(AJUDA); return 0; }
  if (parsed.comando.length === 0) { console.error(`ofs-sandbox: comando ausente\n${AJUDA}`); return 2; }

  const { opcoes, comando } = parsed;
  try {
    tempo(opcoes.tempo ?? 5);
    tamanho(opcoes.memoria ?? '256M');
    tamanho(opcoes.saida ?? '64K');
  } catch (err) {
    console.error(`ofs-sandbox: ${err.message}`);
    return 2;
  }

  const r = await executar(comando, {
    tempo: opcoes.tempo ?? 5,
    memoria: opcoes.memoria ?? '256M',
    saida: opcoes.saida ?? '64K',
    permitirRede: !!opcoes.permitirRede,
  });

  process.stdout.write(r.stdout);
  process.stderr.write(r.stderr);
  const aviso = (msg) => process.stderr.write(`[ofs-sandbox] ${msg}\n`);
  if (r.tempoEstourado) aviso(`tempo esgotado (${opcoes.tempo ?? 5}s), processo encerrado`);
  if (r.saidaExcedida) aviso(`saida excedeu ${opcoes.saida ?? '64K'}, cortada e processo encerrado`);
  if (r.memoriaEstourada) aviso(`memoria estourada (limite ${opcoes.memoria ?? '256M'})`);
  if (!r.redeBloqueada && !opcoes.permitirRede) aviso(`rede nao isolada (unshare -rn indisponivel em ${os.platform()})`);

  if (r.tempoEstourado) return 124;
  if (r.saidaExcedida) return 125;
  if (r.codigo !== null) return r.codigo;
  return 128 + (os.constants.signals[r.sinal] ?? 0);
}

main().then((c) => { process.exitCode = c; }, (err) => {
  console.error(`ofs-sandbox: ${err.message}`);
  process.exitCode = 1;
});
