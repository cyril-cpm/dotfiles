#!/bin/zsh

flatpakResult=$(flatpak update -y | awk '$1 ~ /^0*[1-9]\.|[1-9[1-9]\.)$/ {print $2}')

if [[ -n "$flatpakResult" ]]; then
	echo "Updated:\n\n$flatpakResult"
fi



