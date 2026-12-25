#!/usr/bin/env bash
# OFS_CRYSTALLIZE=0: contorna defeitos do ofs 3.0.27 (ofs-libs/docs/DEFEITOS-OFS-3.0.27.md).
cd "$(dirname "$0")" && exec env OFS_CRYSTALLIZE=0 ofs run encurtador.ofs -- "$@"
