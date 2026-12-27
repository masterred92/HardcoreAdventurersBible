#!/bin/sh
# Offline checks: syntax, lint, mock-client tests, and (optional) API checks against Blizzard's UI source.
# Usage: tests/run.sh [path to Gethe/wow-ui-source checkout] [path to a second checkout, e.g. 1.60.2 PTR]
# Any failure stops the script with a non-zero exit code (so CI goes red).
set -e
cd "$(dirname "$0")/.."
# Optional Lua 5.1 bindir: export LUA51_BIN=<path to lua 5.1 bindir>. Otherwise lua and luacheck must already be on PATH.
[ -n "${LUA51_BIN:-}" ] && [ -d "$LUA51_BIN" ] && PATH="$LUA51_BIN:$PATH"
FILES=$(grep -E '\.lua[[:space:]]*$' HardcoreAdventurersBible.toc | tr -d '\r' | tr '\\' '/')
for f in $FILES; do luac -p "$f"; done
for f in tests/*.lua; do luac -p "$f"; done
echo "luac -p OK"
luacheck . --formatter plain
echo "luacheck OK"
for t in tests/test_*.lua; do lua "$t"; done
for src in "$@"; do
  [ -n "$src" ] || continue
  # 1.60.1 does not have the two 1.60.2 APIs below. The addon checks for them before calling,
  # so on a 1.60.1 source they are allowed to be missing; every other miss fails.
  python3 tools/verify_api.py "$src" $FILES > /tmp/hab_verify_api.out || true
  VER=$(cat "$src/version.txt" 2>/dev/null || echo unknown)
  MISSES=$(grep '^MISS' /tmp/hab_verify_api.out || true)
  case "$VER" in
    1.60.1*) MISSES=$(printf '%s\n' "$MISSES" | grep -v 'C_PlayerInfo.IsUnitSelfFound' | grep -v 'C_LegacySystem.GetCurrentLegacyPoints' || true) ;;
  esac
  if [ -n "$MISSES" ]; then cat /tmp/hab_verify_api.out; echo "$MISSES"; exit 1; fi
  echo "API check against $VER: $(tail -1 /tmp/hab_verify_api.out)"
done
if rg -i -n untested --glob '!tests/run.sh' . ; then echo "found 'untested'"; exit 1; fi
echo "no 'untested' markers"
if rg -n 'C_Navigation' $FILES; then echo "C_Navigation used"; exit 1; fi
echo "no C_Navigation calls"
