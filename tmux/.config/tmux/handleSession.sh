#!/bin/zsh

ws=$((swaymsg -t get_workspaces | jq -r '.[] | select(.focused) | .num' - 1))

echo $ws >> tmux.log


