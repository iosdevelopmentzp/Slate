#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="${1:-${SLATE_DERIVED_DATA:-$ROOT/DerivedData}/Build/Products/Debug/Slate.app}"
BINARY="$APP/Contents/MacOS/Slate"
BUNDLE_ID="${2:-local.slate.app.debug}"

app_pids() {
    ps -axo pid=,comm= | awk -v binary="$BINARY" '{ pid = $1; line = $0; sub(/^ *[0-9]+ +/, "", line); if (line == binary) print pid }'
}

bundle_id() {
    osascript -l JavaScript -e "ObjC.import('AppKit'); const app = \$.NSRunningApplication.runningApplicationWithProcessIdentifier($1); app.isNil() ? '' : ObjC.unwrap(app.bundleIdentifier)" 2> /dev/null || true
}

terminate() {
    osascript -l JavaScript -e "ObjC.import('AppKit'); \$.NSRunningApplication.runningApplicationWithProcessIdentifier($1).terminate" > /dev/null 2>&1 || true
}

for pid in $(app_pids); do
    id="$(bundle_id "$pid")"
    if [ "$id" != "$BUNDLE_ID" ]; then
        echo "skip pid $pid: its bundle id is '$id', not $BUNDLE_ID"
        continue
    fi
    terminate "$pid"
    for _ in {1..50}; do
        kill -0 "$pid" 2> /dev/null || break
        sleep 0.2
    done
    if kill -0 "$pid" 2> /dev/null; then
        kill "$pid" 2> /dev/null || true
    fi
done
