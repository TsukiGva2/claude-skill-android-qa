#!/bin/bash
# Screenshot to $QA_OUT/img/NAME.png plus a 540px-wide NAME.jpg (for reading and for the report).
adb get-state >/dev/null 2>&1 || { echo "no device: run adb devices" >&2; exit 1; }
# Usage: shot.sh NAME   -> prints the jpg path
OUT=${QA_OUT:-.}/img; mkdir -p "$OUT"
adb exec-out screencap -p > "$OUT/$1.png" && [ -s "$OUT/$1.png" ] && python3 -c "
from PIL import Image;im=Image.open('$OUT/$1.png').convert('RGB');im.thumbnail((540,1200));im.save('$OUT/$1.jpg',quality=80)"
echo "$OUT/$1.jpg"
