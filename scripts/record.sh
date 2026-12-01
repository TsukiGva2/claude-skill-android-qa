#!/bin/bash
# Record the screen while running a command, then tile the frames into one contact sheet.
# Catches short-lived states (spinners, toasts, scroll-to-top) that a screenshot misses.
# Usage: record.sh NAME SECONDS "adb shell input tap 105 1435"
#   -> $QA_OUT/img/NAME.mp4, NAME-frames.jpg (6 fps, 10 per row); pick one with:
#      ffmpeg -i NAME.mp4 -vf "fps=6,select=eq(n\,8),scale=540:-1" -frames:v 1 NAME-pick.jpg
OUT=${QA_OUT:-.}/img; mkdir -p "$OUT"; T=${2:-5}
(adb shell screenrecord --time-limit "$T" /sdcard/qa-rec.mp4 &); sleep 1
bash -c "$3"; sleep "$T"
adb pull /sdcard/qa-rec.mp4 "$OUT/$1.mp4" >/dev/null && adb shell rm /sdcard/qa-rec.mp4
ffmpeg -loglevel error -y -i "$OUT/$1.mp4" -vf "fps=6,scale=180:-1,tile=10x3" -frames:v 1 "$OUT/$1-frames.jpg"
echo "$OUT/$1-frames.jpg"
