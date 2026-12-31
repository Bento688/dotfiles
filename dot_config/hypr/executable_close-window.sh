#!/usr/bin/env bash
# Pick an open window by name and close it. The focus stays where it is.
set -euo pipefail

# One line for each window: address, title, "app · workspace". Number the
# duplicates, because the picker returns only the text of the line.
windows=$(hyprctl clients -j | jq -r '
  [.[] | select(.mapped) | {
    address,
    title: ((if .title == "" then .class else .title end) | gsub("[\t\n]"; " ")),
    info: "\(.class) · \(.workspace.name)"
  }]
  | group_by([.title, .info])
  | map(to_entries[] | .value.info += (if .key > 0 then " (\(.key + 1))" else "" end) | .value)
  | sort_by(.title | ascii_downcase)[]
  | "\(.address)\t\(.title)\t\(.info)"')
[ -n "$windows" ] || exit 0

choice=$(cut -f2- <<< "$windows" | noctalia dmenu -p "Close window") || exit 0

# No match (free text): do nothing
while IFS= read -r line; do
  if [ "${line#*$'\t'}" = "$choice" ]; then
    hyprctl dispatch "hl.dsp.window.close({ window = \"address:${line%%$'\t'*}\" })"
    exit
  fi
done <<< "$windows"
