#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if command -v node >/dev/null 2>&1; then
  if node -e "process.exit(Number(process.versions.node.split('.')[0]) >= 22 ? 0 : 1)" >/dev/null 2>&1; then
    exec node server.ts
  fi
fi

if command -v python3 >/dev/null 2>&1; then
  exec python3 server.py
fi

echo ""
echo "[!] Neither Node.js (v22+) nor Python 3 was found."
echo "    Install Python 3: sudo apt install python3"
echo ""
exit 1
