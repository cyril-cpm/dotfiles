#!/usr/bin/env zsh
set -euo pipefail

OUTPUT=$(swaymsg -t get_outputs | jq -r '.[] | select(.focused) | .name')
STATE_FILE="/tmp/zFactor_$OUTPUT"
STEP="0.1"
MIN_SCALE="0.5"
MAX_SCALE="4.0"

usage() {
  echo "Usage: $0 [-u | -d]" >&2
  exit 1
}

if [[ $# -ne 1 ]]; then
  usage
fi

DIRECTION="$1"
case "$DIRECTION" in
  -u|-d) ;;
  *) usage ;;
esac

# Récupère le scale actuel de l'écran via swaymsg et jq
get_current_scale() {
  swaymsg -t get_outputs | jq -r --arg out "$OUTPUT" '
    .[] | select(.name == $out) | .scale // empty
  '
}

if [[ -f "$STATE_FILE" ]] && [[ -s "$STATE_FILE" ]]; then
  CURRENT_SCALE=$(<"$STATE_FILE")
  CURRENT_SCALE="${CURRENT_SCALE//[[:space:]]/}"
else
  CURRENT_SCALE=$(get_current_scale)
  if [[ -z "$CURRENT_SCALE" ]]; then
    echo "Erreur : impossible de récupérer le facteur de zoom courant pour '$OUTPUT'." >&2
    exit 1
  fi
fi

# Vérifie que CURRENT_SCALE est bien un nombre décimal ou entier valide
if ! [[ "$CURRENT_SCALE" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
  echo "Erreur : valeur de zoom invalide ('$CURRENT_SCALE')." >&2
  exit 1
fi

# Calcule la nouvelle valeur avec une précision propre (arrondi à 2 décimales)
if [[ "$DIRECTION" == "-u" ]]; then
  NEW_SCALE=$(awk -v c="$CURRENT_SCALE" -v s="$STEP" 'BEGIN { printf "%.2f", c + s }')
else
  NEW_SCALE=$(awk -v c="$CURRENT_SCALE" -v s="$STEP" 'BEGIN { printf "%.2f", c - s }')
fi

# Borne la valeur et retire les zéros superflus (ex. 1.50 -> 1.5, 1.00 -> 1)
NEW_SCALE=$(awk -v n="$NEW_SCALE" -v min="$MIN_SCALE" -v max="$MAX_SCALE" '
  BEGIN {
    if (n < min) n = min;
    if (n > max) n = max;
    val = sprintf("%.2f", n);
    sub(/\.?0+$/, "", val);
    print val;
  }
')

# Applique le zoom sur eDP-1 et enregistre la valeur
swaymsg output "$OUTPUT" scale "$NEW_SCALE" >/dev/null
printf '%s\n' "$NEW_SCALE" > "$STATE_FILE"

echo "Zoom ($OUTPUT) : $NEW_SCALE"
