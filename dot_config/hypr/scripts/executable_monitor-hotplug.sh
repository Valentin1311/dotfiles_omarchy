#!/usr/bin/env bash

sleep 1

LAPTOP="eDP-1"
WORKSPACES=(1 2 3 4 5)

EXTERNALS=$(hyprctl monitors -j | jq -r ".[] | select(.name != \"$LAPTOP\") | .name")

if [ -n "$EXTERNALS" ]; then
  echo "External monitor(s) connected: $EXTERNALS"
  for mon in $EXTERNALS; do
    for ws in "${WORKSPACES[@]}"; do
      # Ensure workspace exists
      hyprctl dispatch workspace "$ws"
      # Move it to external monitor
      hyprctl dispatch moveworkspacetomonitor "$ws" "$mon"
    done
    # Focus the first moved workspace on the new monitor
    hyprctl dispatch focusmonitor "$mon"
    hyprctl dispatch workspace "${WORKSPACES[0]}"
  done
else
  echo "No external monitor, sending all workspaces back to $LAPTOP"
  for ws in "${WORKSPACES[@]}"; do
    hyprctl dispatch workspace "$ws"
    hyprctl dispatch moveworkspacetomonitor "$ws" "$LAPTOP"
  done
  # Focus back on the laptop screen
  hyprctl dispatch focusmonitor "$LAPTOP"
  hyprctl dispatch workspace "${WORKSPACES[0]}"
fi
