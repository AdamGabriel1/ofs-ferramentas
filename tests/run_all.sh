#!/usr/bin/env bash
# Roda a suite do runner e a suite da checagem de release (release/tests).
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
rc=0
bash "$here/tests/test_runner.sh" || rc=1
python3 -m unittest discover -s "$here/release/tests" -q || rc=1
exit $rc
