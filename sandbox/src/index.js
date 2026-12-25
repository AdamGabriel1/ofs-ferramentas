'use strict';

const { spawn, spawnSync } = require('node:child_process');

const MULT = { '': 1, K: 1024, M: 1024 ** 2, G: 1024 ** 3 };
// Erros de alocacao que runtimes costumam imprimir ao estourar memoria.
const PADRAO_MEMORIA = /MemoryError|Cannot allocate memory|out of memory|ENOMEM|bad_alloc/i;

function tamanho(texto) {
  const m = /^(\d+)([KMG]?)B?$/i.exec(String(texto).trim());
  if (!m) throw new Error(`tamanho invalido: ${texto}`);
  return Number(m[1]) * MULT[m[2].toUpperCase()];
}

function tempo(texto) {
  const s = Number(texto);
  // Acima de 2^31-1 ms, setTimeout dispara imediatamente: limite em segundos.
  if (!(s > 0 && s <= 2147483)) throw new Error(`tempo invalido: ${texto}`);
  return s;
}

let redeCache;
// unshare -rn cria netns sem privilegio (user namespace); sem ele, a rede fica liberada.
function redeDisponivel() {
  if (redeCache === undefined) {
    redeCache = spawnSync('unshare', ['-rn', 'true']).status === 0;
  }
  return redeCache;
}

// ulimit -v limita memoria virtual; o processo e substituido pelo comando via exec.
const WRAPPER = 'ulimit -v "$1" || exit 126; shift; exec "$@"';

/**
 * Executa argv com limites. Resolve sempre com o resultado (nao lanca por
 * estouro de limite); rejeita apenas em erro de uso ou falha ao iniciar.
 */
async function executar(argv, opcoes = {}) {
  const { tempo: tempoS = 5, memoria = '256M', saida = '64K', permitirRede = false } = opcoes;
  if (!Array.isArray(argv) || argv.length === 0) {
    return Promise.reject(new TypeError('argv deve ser um array nao vazio'));
  }
  const limiteMs = tempo(tempoS) * 1000;
  const limiteSaida = tamanho(saida);
  const memoriaBytes = tamanho(memoria);
  const redeBloqueada = !permitirRede && redeDisponivel();

  const alvo = redeBloqueada ? ['unshare', '-rn', '--', ...argv] : argv;
  const child = spawn('sh', ['-c', WRAPPER, 'ofs-sandbox', String(memoriaBytes / 1024), ...alvo], {
    detached: true, // grupo proprio: matar o grupo derruba netos tambem
    stdio: ['ignore', 'pipe', 'pipe'],
  });

  return new Promise((resolve, reject) => {
    const inicio = Date.now();
    const bufs = { stdout: [], stderr: [] };
    let usados = 0;
    let saidaExcedida = false;
    let tempoEstourado = false;
    let saiu = false;

    const matar = () => {
      try { process.kill(-child.pid, 'SIGKILL'); } catch { /* grupo ja encerrado */ }
    };
    // Neto que escapou do grupo (setsid) pode segurar o pipe: sem isto 'close' nunca dispara.
    const fechar = () => { child.stdout.destroy(); child.stderr.destroy(); };

    const timer = setTimeout(() => {
      if (!saiu) tempoEstourado = true;
      matar();
      fechar();
    }, limiteMs);

    const coletar = (nome) => (pedaco) => {
      if (saidaExcedida) return;
      const restante = limiteSaida - usados;
      if (pedaco.length <= restante) {
        bufs[nome].push(pedaco);
        usados += pedaco.length;
        return;
      }
      bufs[nome].push(pedaco.subarray(0, restante));
      usados = limiteSaida;
      saidaExcedida = true;
      matar();
      fechar();
    };
    child.stdout.on('data', coletar('stdout'));
    child.stderr.on('data', coletar('stderr'));

    child.on('error', (err) => { clearTimeout(timer); reject(err); });

    child.on('exit', () => { saiu = true; matar(); }); // remove netos que sobreviveram ao pai

    child.on('close', (codigo, sinal) => {
      clearTimeout(timer);
      const stdout = Buffer.concat(bufs.stdout).toString('utf8');
      const stderr = Buffer.concat(bufs.stderr).toString('utf8');
      resolve({
        codigo,
        sinal,
        tempoEstourado,
        saidaExcedida,
        memoriaEstourada: codigo !== 0 && !tempoEstourado && !saidaExcedida && PADRAO_MEMORIA.test(stderr),
        redeBloqueada,
        stdout,
        stderr,
        duracaoMs: Date.now() - inicio,
      });
    });
  });
}

module.exports = { executar, tamanho, tempo, redeDisponivel };
