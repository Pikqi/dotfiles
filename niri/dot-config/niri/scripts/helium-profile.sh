#!/usr/bin/env bash
# Focus a Helium profile's window, or open one if there isn't one.
# Pressing it again while one of the profile's windows is focused cycles to
# the next one. --new always opens a new window for the profile.
# Usage: helium-profile.sh [--new] "Profile 1"
#
# All profiles run in one browser process with the same app-id and no profile
# in the title, so niri can't tell them apart. Instead we remember the ids of
# the windows we opened for each profile. Windows opened some other way
# (Ctrl+N, links from other apps) aren't tracked.

new=false
if [[ $1 == --new ]]; then
    new=true
    shift
fi

profile="${1:-Default}"
state="${XDG_RUNTIME_DIR:-/tmp}/helium-${profile// /_}.id"
helium=$(command -v helium-browser || command -v helium)

helium_ids() {
    niri msg -j windows | jq -r '.[] | select(.app_id | test("^helium")) | .id' | sort
}

# Tracked windows that are still open, in the order they were opened
open=$(helium_ids)
ids=()
if [[ -f $state ]]; then
    while read -r id; do
        grep -qx "$id" <<<"$open" && ids+=("$id")
    done <"$state"
fi
printf '%s\n' "${ids[@]}" | grep . >"$state"

if ! $new && ((${#ids[@]})); then
    windows=$(niri msg -j windows)
    focused=$(jq -r '.[] | select(.is_focused) | .id' <<<"$windows")

    target=
    for i in "${!ids[@]}"; do
        if [[ ${ids[i]} == "$focused" ]]; then
            target=${ids[(i + 1) % ${#ids[@]}]}
        fi
    done

    # Not on one of the profile's windows yet: go to the last one used
    if [[ -z $target ]]; then
        target=$(jq -r --argjson ids "[$(IFS=,; echo "${ids[*]}")]" '
            map(select(.id as $id | $ids | index($id)))
            | max_by(.focus_timestamp.secs // 0, .focus_timestamp.nanos // 0) | .id' <<<"$windows")
    fi

    exec niri msg action focus-window --id "$target"
fi

before=$open
setsid -f "$helium" --profile-directory="$profile" >/dev/null 2>&1

# Wait up to 10s for the new window to show up and remember its id
for _ in $(seq 100); do
    sleep 0.1
    new_id=$(comm -13 <(echo "$before") <(helium_ids) | head -n1)
    if [[ -n $new_id ]]; then
        echo "$new_id" >>"$state"
        exit 0
    fi
done
