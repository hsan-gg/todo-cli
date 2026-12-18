#!/usr/bin/env bash
# Behavior tests for todo. Run: ./test.sh
set -u
cd "$(dirname "$0")" || exit 1
TODO_FILE="$(mktemp)"
export TODO_FILE
trap 'rm -f "$TODO_FILE"' EXIT

fails=0
check() {
  if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: expected '$3', got '$2'"; fails=$((fails + 1)); fi
}

check "empty list"        "$(./todo)"                        "Nothing to do. 🎉"
./todo add buy milk >/dev/null
./todo add call mom >/dev/null
check "add appends"       "$(cat "$TODO_FILE")"              $'[ ] buy milk\n[ ] call mom'
./todo "done" 1 >/dev/null
check "done marks"        "$(head -1 "$TODO_FILE")"          "[x] buy milk"
./todo undo 1 >/dev/null
check "undo unmarks"      "$(head -1 "$TODO_FILE")"          "[ ] buy milk"
./todo "done" 2 >/dev/null
./todo clear >/dev/null
check "clear drops done"  "$(cat "$TODO_FILE")"              "[ ] buy milk"
./todo rm 1 >/dev/null
check "rm deletes"        "$(wc -l < "$TODO_FILE")"          "0"
./todo "done" 5 2>/dev/null
check "bad number fails"  "$?"                               "1"
./todo add 2>/dev/null
check "empty add fails"   "$?"                               "1"
./todo nope >/dev/null
check "unknown cmd fails" "$?"                               "1"

exit "$fails"
