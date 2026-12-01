# SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
#
# SPDX-License-Identifier: Apache-2.0

import json
import sys
import atheris

with atheris.instrument_imports():
    from titan_statutory_mcp_gate.gate_engine import handle_jsonrpc_message

def TestOneInput(data: bytes) -> None:
    fdp = atheris.FuzzedDataProvider(data)
    raw = fdp.ConsumeUnicodeNoSurrogates(512)
    try:
        payload = json.loads(raw)
    except Exception:
        payload = {'jsonrpc': '2.0', 'id': 1, 'method': 'tools/call', 'params': {'name': raw[:40], 'arguments': {'raw': raw}}}
    try:
        handle_jsonrpc_message(payload)
    except (ValueError, TypeError):
        pass

def main() -> None:
    atheris.Setup(sys.argv, TestOneInput)
    atheris.Fuzz()

if __name__ == '__main__':
    main()
