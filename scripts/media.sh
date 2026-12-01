#!/bin/bash
# Generate upload test media and push it to the phone's gallery (DCIM/QA).
# Files: qa-image.jpg (1080x1350), qa-video-10s.mp4, qa-video-long.mp4 (default 200 s, for duration-limit tests)
# Usage: media.sh [LONG_SECONDS]
OUT=${QA_OUT:-.}/media; mkdir -p "$OUT"; L=${1:-200}
ffmpeg -loglevel error -y -f lavfi -i "testsrc2=size=1080x1350" -frames:v 1 \
  -vf "drawtext=text='QA TEST - ignorar':fontsize=72:fontcolor=white:x=(w-tw)/2:y=h-160:box=1:boxcolor=black@0.6" "$OUT/qa-image.jpg" 2>/dev/null \
  || ffmpeg -loglevel error -y -f lavfi -i "testsrc2=size=1080x1350" -frames:v 1 "$OUT/qa-image.jpg"
v(){ ffmpeg -loglevel error -y -f lavfi -i "testsrc2=size=720x1280:rate=30:duration=$1" -f lavfi -i "sine=frequency=440:duration=$1" \
  -c:v libx264 -pix_fmt yuv420p -c:a aac -shortest "$OUT/$2"; }
v 10 qa-video-10s.mp4; v "$L" qa-video-long.mp4
adb shell mkdir -p /sdcard/DCIM/QA
for f in qa-image.jpg qa-video-10s.mp4 qa-video-long.mp4; do
  adb push "$OUT/$f" /sdcard/DCIM/QA/ >/dev/null
  adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d "file:///sdcard/DCIM/QA/$f" >/dev/null
done
ls -la "$OUT"
