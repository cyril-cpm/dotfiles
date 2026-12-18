#!/bin/zsh

ws=$(swaymsg -t get_workspaces | jq -r '.[] | select(.focused) | .num')
ws=$((ws - 1))

sessionExist=$(tmux list-sessions | awk '{if ($1 == "$ws:") print}' | wc -l)

tmux attach-session -t $ws

