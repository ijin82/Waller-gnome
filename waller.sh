#!/bin/sh

set -e -o pipefail

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Load configuration file
if [ -f "$SCRIPT_DIR/.env" ]; then
    # shellcheck source=/dev/null
    . "$SCRIPT_DIR/.env"
else
    echo "Error: .env configuration file not found. Please run install.sh or copy .env.example to .env" >&2
    exit 1
fi

if [ -z "$WALLPAPERS" ]; then
    echo "Error: WALLPAPERS variable is not set in .env" >&2
    exit 1
fi


# Setup cache directory
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/waller"
mkdir -p "$CACHE_DIR"

# Generate a safe filename prefix based on the wallpaper path to keep cache separate for different folders
SAFE_PATH=$(echo -n "$WALLPAPERS" | tr '/' '_')
USED_FILE="$CACHE_DIR/${SAFE_PATH}_used.txt"
COUNT_FILE="$CACHE_DIR/${SAFE_PATH}_count.txt"

# Handle manual reset
if [ "$1" = "--reset" ] || [ "$1" = "-r" ]; then
    rm -f "$USED_FILE" "$COUNT_FILE"
    echo "Cache reset for $WALLPAPERS"
fi

# Create temporary files for finding differences
ALL_LIST=$(mktemp)
UNUSED_LIST=$(mktemp)
trap 'rm -f "$ALL_LIST" "$UNUSED_LIST"' EXIT

# Find all wallpapers (group patterns correctly to fix precedence bug)
find "${WALLPAPERS}" -maxdepth 1 -type f \( -name "*.jpg" -o -name "*.png" \) > "$ALL_LIST"
CURRENT_COUNT=$(wc -l < "$ALL_LIST")

if [ "$CURRENT_COUNT" -eq 0 ]; then
    echo "Error: No wallpapers found in $WALLPAPERS" >&2
    exit 1
fi

# Detect if the count of files has changed since the last run
PREV_COUNT=0
if [ -f "$COUNT_FILE" ]; then
    PREV_COUNT=$(cat "$COUNT_FILE")
fi

if [ "$CURRENT_COUNT" -ne "$PREV_COUNT" ]; then
    # Reset the used list if file count changed (files added or deleted)
    rm -f "$USED_FILE"
    echo "$CURRENT_COUNT" > "$COUNT_FILE"
fi

# Get list of unused wallpapers
if [ -s "$USED_FILE" ]; then
    # Filter out already used wallpapers from the list of all wallpapers
    grep -F -x -v -f "$USED_FILE" "$ALL_LIST" > "$UNUSED_LIST" || true
else
    cp "$ALL_LIST" "$UNUSED_LIST"
fi

UNUSED_COUNT=$(wc -l < "$UNUSED_LIST")

# If all wallpapers have been used, start a new cycle
if [ "$UNUSED_COUNT" -eq 0 ]; then
    rm -f "$USED_FILE"
    cp "$ALL_LIST" "$UNUSED_LIST"
    UNUSED_COUNT=$CURRENT_COUNT
fi

# Select a random wallpaper from the unused ones
SELECTION=$(shuf -n1 "$UNUSED_LIST")

if [ -n "$SELECTION" ]; then
    # Record the selected wallpaper as used
    echo "$SELECTION" >> "$USED_FILE"
    
    # Set the GNOME background (both regular and dark mode)
    gsettings set org.gnome.desktop.background picture-uri "file://$SELECTION"
    gsettings set org.gnome.desktop.background picture-uri-dark "file://$SELECTION"
else
    echo "Error: Failed to select a wallpaper" >&2
    exit 1
fi

