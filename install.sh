#!/bin/bash
# Installs the nook menu rows. The bar widget is added from the Omarchy plugin
# UI, or with `omarchy plugin clone`.
#
# Safe to re-run: the menu block is replaced in place, never duplicated.

set -euo pipefail

NAME="omarchy-nook"
REPO=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
MENU="$HOME/.config/omarchy/extensions/omarchy-menu.jsonc"

# Every row here runs the nook CLI, which lives in its own repository. The rows
# hide themselves when it is missing, so this is a note rather than an error.
command -v nook >/dev/null ||
  echo "note: the nook CLI is not on PATH — https://github.com/achevalier-dev/nook" >&2

mkdir -p "$(dirname "$MENU")"
[[ -s $MENU ]] || printf '{\n}\n' >"$MENU"
cp "$MENU" "$MENU.bak.$(date +%s)"

python3 - "$REPO/extensions/nook.jsonc" "$MENU" "$NAME" <<'PY'
import pathlib, re, sys

snippet = pathlib.Path(sys.argv[1]).read_text().rstrip()
target = pathlib.Path(sys.argv[2])
name = sys.argv[3]

begin, end = f"  // >>> {name}", f"  // <<< {name}"
block = f"{begin}\n{snippet}\n{end}\n"
text = target.read_text()

if begin in text and end in text:
    text = re.sub(re.escape(begin) + r".*?" + re.escape(end) + r"\n?", lambda m: block, text, flags=re.S)
else:
    cut = text.rstrip().rfind("}")
    if cut < 0:
        raise SystemExit(f"{target} is not a JSON object; refusing to edit it")
    # Keep whatever follows the closing brace — a trailing comment there is the
    # user's, and dropping it would be editing config we were not asked to.
    tail = text[cut:]
    head = text.rstrip()[:cut].rstrip()
    # JSONC tolerates a trailing comma but not a missing one. The comma belongs
    # on the last entry, which is not the last line when a block ends in a
    # comment — putting it there would comment the comma out.
    lines = head.splitlines()
    for i in range(len(lines) - 1, -1, -1):
        stripped = lines[i].strip()
        if not stripped or stripped.startswith("//"):
            continue
        if not stripped.endswith(",") and not stripped.endswith("{"):
            lines[i] = lines[i].rstrip() + ","
        break
    head = "\n".join(lines)
    text = head + "\n" + block + tail
    if not text.endswith("\n"):
        text += "\n"

target.write_text(text)
PY

echo "menu rows installed in $MENU (previous version backed up alongside it)"
omarchy menu refresh >/dev/null 2>&1 || true

cat <<'NOTE'

Open the menu with Super+Space and type "nook", or bind a key to:

    omarchy menu summon nook

NOTE
