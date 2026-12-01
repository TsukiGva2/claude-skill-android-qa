#!/bin/bash
# Check that deep links on a SPA site return 200 and show which server answers.
# Usage: site-check.sh https://example.com /legal/terms /legal/privacy /app
B=$1; shift
for p in / "$@"; do printf "%-24s %s\n" "$p" "$(curl -s -o /dev/null -w '%{http_code}' "$B$p")"; done
curl -sI "$B/" | grep -i '^server:'
