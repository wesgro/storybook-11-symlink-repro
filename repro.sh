#!/usr/bin/env bash
# Reproduction for storybookjs/storybook#38254. Run: ./repro.sh
set -uo pipefail
cd "$(dirname "$0")/project"
export STORYBOOK_DISABLE_TELEMETRY=1

LINK=.storybook/main.ts
TARGET=../../source/.storybook/main.ts
restore() { rm -f "$LINK"; ln -s "$TARGET" "$LINK"; rm -rf storybook-static; }
trap restore EXIT
restore

step() { printf '\n=== %s\n' "$1"; }
run() { # run <name> <cmd...>: print last lines, record pass/fail
  local name=$1; shift
  if out=$("$@" 2>&1); then results+=("PASS  $name"); else results+=("FAIL  $name"); fi
  grep -E "ERR_MODULE_NOT_FOUND|Cannot find package|imported from|/source/|completed successfully|OK" <<<"$out" | sed 's/\x1b\[[0-9;]*m//g' | head -6
}
results=()

step "npm install"
npm install --no-audit --no-fund --loglevel=error >/dev/null || exit 1

step "1. Node imports the symlink with --preserve-symlinks"
run "node --preserve-symlinks import('./.storybook/main.ts')" \
  node --preserve-symlinks --input-type=module -e "await import('./.storybook/main.ts'); console.log('OK')"

step "2. storybook build via node --preserve-symlinks"
run "node --preserve-symlinks storybook build" \
  node --preserve-symlinks node_modules/storybook/dist/bin/dispatcher.js build -c .storybook

step "3. storybook build via NODE_PRESERVE_SYMLINKS=1"
run "NODE_PRESERVE_SYMLINKS=1 storybook build" \
  env NODE_PRESERVE_SYMLINKS=1 npx storybook build -c .storybook

step "4. Control: main.ts as a real file (no symlink)"
rm "$LINK" && cp ../source/.storybook/main.ts "$LINK"
run "storybook build, real file" \
  node --preserve-symlinks node_modules/storybook/dist/bin/dispatcher.js build -c .storybook

printf '\n=== Summary (expected with the bug: PASS, FAIL, FAIL, PASS)\n'
printf '%s\n' "${results[@]}"
