#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME=$tmp/home PERSONAL_SOURCE=$tmp/remote PERSONAL_SERVER=fixture
mkdir -p "$tmp/bin" "$HOME/.config/zsh" "$PERSONAL_SOURCE/.config/zsh" "$PERSONAL_SOURCE/.pi/agent/skills/example"
echo original > "$HOME/.config/zsh/secrets.zsh"
echo old > "$PERSONAL_SOURCE/.config/zsh/secrets.zsh"
echo skill > "$PERSONAL_SOURCE/.pi/agent/skills/example/SKILL.md"
echo unrelated > "$PERSONAL_SOURCE/other"
cat > "$tmp/bin/ssh" <<'EOF'
#!/usr/bin/env bash
[[ $1 == fixture ]] || exit 1
shift
if [[ $1 == rsync ]]; then exec "$@"; fi
exec bash -c "$1"
EOF
chmod +x "$tmp/bin/ssh"
export PATH="$tmp/bin:$PATH"
bash bin/setup-personal preview
[[ ! -e $HOME/.pi ]]
bash bin/setup-personal restore
grep -qx original "$HOME/.config/zsh/secrets.zsh"
grep -qx skill "$HOME/.pi/agent/skills/example/SKILL.md"
[[ ! -e $HOME/other ]]
