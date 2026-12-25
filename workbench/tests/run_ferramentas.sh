#!/usr/bin/env bash
# Testes das ferramentas (ofsdap, ofsbench em Node; py2ofs em Python) e dos exemplos Rosetta em OFS.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
rc=0
node "$here/ferramentas-node/ofsdap/ofsdap.teste.js" || rc=1
node "$here/ferramentas-node/ofsbench/ofsbench.teste.js" || rc=1
( cd "$here/exemplos/rosetta" && ofs test . ) || rc=1
( cd "$here/ferramentas/py2ofs" && python3 -m unittest tests.test_py2ofs -q ) || rc=1
exit $rc
