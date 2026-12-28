#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export XDG_CACHE_HOME="$tmp/cache" XDG_CONFIG_HOME="$tmp/config" PATH="$tmp:$PATH" OUT="$tmp/copied"
printf '#!/bin/bash\nsed -n "2p"\n' > "$tmp/menu-pick"
printf '#!/bin/bash\ncat > "$OUT"\n' > "$tmp/wl-copy"
chmod +x "$tmp/menu-pick" "$tmp/wl-copy"
printf 'שלום\nsecond line\n' > "$tmp/text"
base64 -d > "$tmp/png" <<<'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII='
for item in text png; do
    cliphist store < "$tmp/$item"
    echo "newer $item" | cliphist store
    bin/clipmenu-tofi
    cmp "$tmp/$item" "$OUT"
    cliphist list | sed -n '2p' | cliphist decode | cmp "$tmp/$item" -
done
printf '#!/bin/bash\nexit 1\n' > "$tmp/menu-pick"
bin/clipmenu-tofi
cmp "$tmp/png" "$OUT"
