#!/bin/zsh

ws=$(swaymsg -t get_workspaces | jq -r '.[] | select(.focused) | .num')

tmux switch-client -t $((ws - 1))

