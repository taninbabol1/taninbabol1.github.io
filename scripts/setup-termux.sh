#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

REPO_URL="https://github.com/taninbabol1/taninbabol1.github.io.git"
TARGET_DIR="$HOME/p4jb"
SHORTCUT_DIR="$HOME/.shortcuts"

echo "==> Installing git and python..."
pkg update -y
pkg install -y git python

if [ -d "$TARGET_DIR/.git" ]; then
  echo "==> Updating existing repository in $TARGET_DIR..."
  git -C "$TARGET_DIR" pull --ff-only origin main
else
  echo "==> Cloning repository to $TARGET_DIR..."
  git clone --depth 1 "$REPO_URL" "$TARGET_DIR"
fi

echo "==> Creating 1-tap Termux:Widget shortcuts..."
mkdir -p "$SHORTCUT_DIR"

cat > "$SHORTCUT_DIR/Start-PS4-Host" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
cd "$HOME/p4jb" || exit 1
command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock
trap 'command -v termux-wake-unlock >/dev/null 2>&1 && termux-wake-unlock' EXIT
python3 server.py
EOF

cat > "$SHORTCUT_DIR/Update-PS4-Host" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
cd "$HOME/p4jb" || exit 1
echo "==> Updating PS4 Host (TANIN)..."
git pull --ff-only origin main
echo ""
read -r -p "Done. Press Enter to close..."
EOF

chmod +x "$SHORTCUT_DIR/Start-PS4-Host" "$SHORTCUT_DIR/Update-PS4-Host"

echo ""
echo "=================================================="
echo "  Setup complete!"
echo "  Add the Termux:Widget widget to your Home Screen"
echo "  to see 1-tap buttons:"
echo "    - Start-PS4-Host"
echo "    - Update-PS4-Host"
echo "=================================================="
