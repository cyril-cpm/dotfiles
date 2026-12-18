#!/bin/zsh

swaymsg -t get_workspaces | jq -r '.[] | select(.focused) | .num' >> ~/tmux.log
