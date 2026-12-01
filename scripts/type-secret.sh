#!/bin/bash
# Type the shared QA password into the focused field without echoing it.
# Reads the "Senha de todas:" / "Password:" line from $QA_ACCOUNTS (the accounts file).
P=$(sed -nE 's/^(Senha de todas|Password): //p' "${QA_ACCOUNTS:?set QA_ACCOUNTS}" | head -1)
[ -z "$P" ] && { echo "no password line in $QA_ACCOUNTS" >&2; exit 1; }
adb shell input text "'$P'" >/dev/null
