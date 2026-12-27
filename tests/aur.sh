#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export PATH="$tmp:$PATH" TRIED="$tmp/tried"
cat > "$tmp/yay" <<'EOF'
#!/usr/bin/env bash
[[ " $* " == *" --noconfirm "* ]] || exit 2
echo "${!#}" >> "$TRIED"
[[ ${!#} != tofi ]]
EOF
chmod +x "$tmp/yay"
if bin/setup-aur 2>"$tmp/log"; then exit 1; fi
grep -q 'Failed: tofi' "$tmp/log"
grep -qx 'pi' "$TRIED"
# Also exercise first-time bootstrap without the host yay or network.
mkdir "$tmp/bootstrap"
for tool in bash mktemp rm; do ln -s "$(command -v "$tool")" "$tmp/bootstrap/$tool"; done
printf '#!/bin/bash\nexit 0\n' > "$tmp/bootstrap/git"
cat > "$tmp/bootstrap/makepkg" <<'EOF'
#!/bin/bash
[[ " $* " == *" --noconfirm "* ]] || exit 2
echo bootstrap >> "$TRIED"
/usr/bin/ln -s "${TRIED%/*}/yay" "$PATH/yay"
EOF
chmod +x "$tmp/bootstrap/"{git,makepkg}
: > "$TRIED"
if PATH="$tmp/bootstrap" bin/setup-aur </dev/null 2>"$tmp/log"; then exit 1; fi
grep -qx bootstrap "$TRIED"
grep -qx pi "$TRIED"
grep -qx 'Failed: tofi. Retry with setup --aur' "$tmp/log"
cp bin/setup "$tmp/"
for name in aur personal backup; do
    printf '#!/usr/bin/env bash\necho %s >> "$TRIED"\n' "$name" > "$tmp/setup-$name"
    chmod +x "$tmp/setup-$name"
done
echo 'exit 1' >> "$tmp/setup-aur"
: > "$TRIED"
if "$tmp/setup"; then exit 1; fi
diff -u <(printf '%s\n' aur personal backup) "$TRIED"
: > "$TRIED"
"$tmp/setup" --backup
[[ $(cat "$TRIED") == backup ]]
if "$tmp/setup" --unknown; then exit 1; fi
