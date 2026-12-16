#!/usr/bin/env bash
# Focus an app's window, or launch it if there isn't one.
# Pressing it again while one of the app's windows is focused cycles to the
# next one.
# Usage: cycle-app.sh <app-id> <command...>

app_id=$1
shift

windows=$(niri msg -j windows | jq --arg app "$app_id" 'map(select(.app_id == $app)) | sort_by(.id)')

if [[ $(jq length <<<"$windows") == 0 ]]; then
    exec setsid -f "$@" >/dev/null 2>&1
fi

# Next window after the focused one, or the last one used if none is focused
target=$(jq -r '
    (map(.is_focused) | index(true)) as $i
    | if $i == null then max_by(.focus_timestamp.secs // 0, .focus_timestamp.nanos // 0)
      else .[($i + 1) % length] end
    | .id' <<<"$windows")

exec niri msg action focus-window --id "$target"
