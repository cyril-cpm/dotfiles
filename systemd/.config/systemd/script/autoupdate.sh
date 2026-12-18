#!/bin/zsh

flatpakResult=$(flatpak update -y | awk '$1 ~ /^0*[1-9]\.|[1-9[1-9]\.)$/ {print $2}')

if [[ -n "$flatpakResult" ]]; then
	notify-send "Updated:\n\n$flatpakResult"
fi


notify-send "Dotfiles: $(git -C $HOME/dotfiles pull)"
notify-send "Kanban: $(git -C $HOME/kanban pull)"
