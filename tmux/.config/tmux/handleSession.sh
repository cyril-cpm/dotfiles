#!/bin/zsh

ws=$(swaymsg -t get_workspaces | jq -r '.[] | select(.focused) | .num')
ws=$((ws - 1))

sessionExist=$(tmux list-sessions | awk '{if ($1 == "$ws:") print}' | wc -l)

if [[ $sessionExist -eq 0 ]]; then
	tmux create-session $ws
fi

tmux attach-session -t $ws

