#!/bin/sh
set -e

# Get the absolute path of the directory where the install script is located
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

DESKTOP_SRC="${SCRIPT_DIR}/waller.desktop"
DESKTOP_DST="${HOME}/Desktop/waller.desktop"

# Check if the source desktop file exists
if [ ! -f "$DESKTOP_SRC" ]; then
    echo "Error: Source file waller.desktop not found in $SCRIPT_DIR" >&2
    exit 1
fi

# Ensure the Desktop folder exists
mkdir -p "${HOME}/Desktop"

echo "Copying and configuring the application shortcut..."

# Copy the desktop entry and update Exec and Icon paths to the current location
sed -e "s|^Exec=.*|Exec=\"${SCRIPT_DIR}/waller.sh\"|" \
    -e "s|^Icon=.*|Icon=${SCRIPT_DIR}/waller.svg|" \
    "$DESKTOP_SRC" > "$DESKTOP_DST"

# Make the desktop shortcut executable
chmod +x "$DESKTOP_DST"

# Mark the desktop file as trusted for modern GNOME desktop environments to prevent launch warnings
if command -v gio >/dev/null 2>&1; then
    gio set "$DESKTOP_DST" metadata::trusted true 2>/dev/null || true
fi

# Create .env from .env.example if it doesn't exist yet
ENV_FILE="${SCRIPT_DIR}/.env"
ENV_EXAMPLE="${SCRIPT_DIR}/.env.example"
if [ ! -f "$ENV_FILE" ]; then
    if [ -f "$ENV_EXAMPLE" ]; then
        echo "Creating .env configuration file from .env.example..."
        cp "$ENV_EXAMPLE" "$ENV_FILE"
    else
        echo "Warning: .env.example not found. Cannot create .env" >&2
    fi
fi

echo "========================================================================="
echo "Waller launch shortcut has been successfully created on your Desktop!"
echo ""
echo "IMPORTANT: You must now configure your wallpaper folder."
echo "Please edit the WALLPAPERS variable in your config file:"
echo "  $ENV_FILE"
echo "to point to the directory containing your wallpapers."
echo ""
echo "OPTIONAL: To automate changing wallpapers every 10 minutes, add a cron task:"
echo "1. Run the crontab manager:"
echo "     crontab -e"
echo "2. Paste this line at the bottom of the file:"
echo "     */10 * * * * /bin/sh ${SCRIPT_DIR}/waller.sh"
echo ""
echo "To uninstall Waller:"
echo "1. Delete the shortcut from your Desktop (~/Desktop/waller.desktop)"
echo "2. Delete the script folder ($SCRIPT_DIR)"
echo "3. Remove the cron job from your crontab (run 'crontab -e') if you configured it"
echo "========================================================================="
