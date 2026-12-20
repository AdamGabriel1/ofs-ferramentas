#!/usr/bin/env bash
# Testes das ferramentas Node (ofsdap, ofsbench) e dos exemplos Rosetta em OFS.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
rc=0
node "$here/ferramentas-node/ofsdap/ofsdap.teste.js" || rc=1
node "$here/ferramentas-node/ofsbench/ofsbench.teste.js" || rc=1
( cd "$here/exemplos/rosetta" && ofs test . ) || rc=1
exit $rc
