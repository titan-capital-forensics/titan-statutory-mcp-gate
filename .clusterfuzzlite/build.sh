#!/bin/bash -eu
# SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
#
# SPDX-License-Identifier: Apache-2.0

export PYTHONPATH="$SRC/titan-statutory-mcp-gate/src"
compile_python_fuzzer "$SRC/titan-statutory-mcp-gate/.clusterfuzzlite/fuzz_gate.py" \
  --hidden-import=titan_statutory_mcp_gate.gate_engine

if [ -d "$SRC/titan-statutory-mcp-gate/.clusterfuzzlite/corpus" ]; then
  zip -j "$OUT/fuzz_gate_seed_corpus.zip" "$SRC/titan-statutory-mcp-gate/.clusterfuzzlite/corpus"/*
fi
