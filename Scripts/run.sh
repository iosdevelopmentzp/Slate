#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$("$ROOT/Scripts/build.sh" Debug | tail -1)"
ID="$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP/Contents/Info.plist")"

if [ "$ID" != "local.slate.app.debug" ]; then
    echo "error: $APP has the bundle id $ID, not local.slate.app.debug. Run only the Debug build." >&2
    exit 1
fi

"$ROOT/Scripts/quit.sh" "$APP"
nohup "$APP/Contents/MacOS/Slate" > /dev/null 2>&1 &
disown
echo "Launched Slate Debug: $APP"
