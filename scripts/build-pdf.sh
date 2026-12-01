#!/bin/bash
# Print a report HTML (and its img/ folder) to an A4 PDF with headless Chromium, then render
# page thumbnails into one strip so you can check page breaks.
# Usage: build-pdf.sh report/index.html out.pdf
set -e
H=$(realpath "$1"); O=$(realpath -m "$2"); T=$(dirname "$H")/.print-test.html
B=$(command -v chromium || command -v chromium-browser || command -v google-chrome)
# Artifact pages have no doctype of their own (the host adds it); add one so print matches.
{ grep -qi '<!doctype' "$H" || echo '<!doctype html><meta charset="utf-8">'; cat "$H"; } > "$T"
timeout 90 "$B" --headless --disable-gpu --no-pdf-header-footer --print-to-pdf="$O" "file://$T" 2>/dev/null
rm -f "$T"; pdfinfo "$O" | grep -E 'Pages|Page size'
P=$(mktemp -d); pdftoppm -r 50 -png "$O" "$P/p"
python3 - "$P" "${O%.pdf}-pages.png" <<'PY'
import sys,glob
from PIL import Image
ims=[Image.open(f) for f in sorted(glob.glob(sys.argv[1]+'/p-*.png'))]
c=Image.new('RGB',(sum(i.width for i in ims)+10*len(ims),max(i.height for i in ims)),'gray');x=0
for i in ims: c.paste(i,(x,0)); x+=i.width+10
c.save(sys.argv[2]); print(sys.argv[2])
PY
rm -rf "$P"
