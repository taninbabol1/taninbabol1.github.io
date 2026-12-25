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

install_cmd=""
if command -v apt-get >/dev/null 2>&1; then
  install_cmd="sudo apt-get update && sudo apt-get install -y python3"
elif command -v dnf >/dev/null 2>&1; then
  install_cmd="sudo dnf install -y python3"
elif command -v pacman >/dev/null 2>&1; then
  install_cmd="sudo pacman -S --noconfirm python"
elif command -v zypper >/dev/null 2>&1; then
  install_cmd="sudo zypper install -y python3"
elif command -v apk >/dev/null 2>&1; then
  install_cmd="sudo apk add python3"
fi

if [ -n "$install_cmd" ]; then
  read -r -p "Install Python 3 automatically now? ($install_cmd) [y/N]: " ans
  if [[ "$ans" =~ ^[Yy]$ ]]; then
    eval "$install_cmd"
    exec python3 server.py
  fi
fi

echo "Please install Python 3 or Node.js v22+ and run this script again."
exit 1
