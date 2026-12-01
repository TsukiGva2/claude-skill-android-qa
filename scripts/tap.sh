#!/bin/bash
# Tap the first (or Nth with -n N) element whose text/desc contains the given string.
# Usage: tap.sh "Continuar"   |  tap.sh -n 2 "Sair"   (exits 1 if not found)
N=1; [ "$1" = "-n" ] && { N=$2; shift 2; }
c=$("$(dirname "$0")/ui.sh" | grep -F -- "$1" | grep -v '^(0,0)' | sed -n "${N}p" | sed -E 's/^\(([0-9]+),([0-9]+)\).*/\1 \2/')
[ -z "$c" ] && { echo "NOT FOUND: $1" >&2; exit 1; }
adb shell input tap $c; sleep "${TAP_WAIT:-1.5}"
