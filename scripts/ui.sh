#!/bin/bash
# Print every on-screen element that has text or a content-desc, with its tap center.
adb get-state >/dev/null 2>&1 || { echo "no device: run adb devices" >&2; exit 1; }
# Usage: ui.sh            -> "(x,y) [x1,y1,x2,y2] 'text' 'desc'"
#        ui.sh --click    -> also list clickable elements without text (icons with no label)
# Note: elements scrolled off-screen often report collapsed bounds (y equal on both corners or 0,0): scroll, then re-run.
adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
adb exec-out cat /sdcard/ui.xml | python3 -c '
import sys,re
click="--click" in sys.argv
x=sys.stdin.read()
for m in re.finditer(r"<node [^>]*>",x):
  n=m.group(0)
  t=(re.search(r" text=\"([^\"]*)\"",n) or [0,""])[1]
  d=(re.search(r"content-desc=\"([^\"]*)\"",n) or [0,""])[1]
  b=re.search(r"bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]\"",n)
  c="clickable=\"true\"" in n
  if (t or d or (click and c)) and b:
    x1,y1,x2,y2=map(int,b.groups()); sfx=" CLICK" if c else ""
    print(f"({(x1+x2)//2},{(y1+y2)//2}) [{x1},{y1},{x2},{y2}] {t!r} {d!r}{sfx}"[:220])
' "$@"
