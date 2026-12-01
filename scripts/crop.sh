#!/bin/bash
# Crop a region of a full-size screenshot (e.g. the status bar) to inspect overlap up close.
# Usage: crop.sh NAME x1 y1 x2 y2   -> $QA_OUT/img/NAME-crop.jpg
OUT=${QA_OUT:-.}/img
python3 -c "
from PIL import Image;Image.open('$OUT/$1.png').convert('RGB').crop(($2,$3,$4,$5)).save('$OUT/$1-crop.jpg',quality=85)"
echo "$OUT/$1-crop.jpg"
