<p align="center">
  <img src="waller.svg" width="160" height="160" alt="Waller Logo" />
</p>

# Waller

A lightweight wallpaper switcher for GNOME desktop environments that selects wallpapers randomly without repeats.

## Features

- **No Duplicates**: Wallpaper selections are random but won't repeat until every wallpaper in the target directory has been shown.
- **Auto-Reset**: The cycle naturally restarts when all wallpapers have been used, or automatically if files are added or removed from the wallpaper directory.
- **Manual Reset**: Clear the shown wallpapers history manually using the `-r` or `--reset` flag.
- **Multi-directory Support**: Separate tracking caches for different wallpaper paths.

## Installation

1. Clone or download this repository.
2. Run the installation script:
   ```bash
   ./install.sh
   ```
   This will place a launch shortcut on your Desktop (`~/Desktop/waller.desktop`).

3. Open the `.env` file (created automatically by the installer) and edit the `WALLPAPERS` variable to point to your wallpapers folder:
   ```bash
   WALLPAPERS="/path/to/your/wallpapers"
   ```

## Scheduled Execution (Optional)

To automatically switch wallpapers (e.g., every 3 minutes), add a cron task:

1. Open the crontab manager:
   ```bash
   crontab -e
   ```
2. Add the following entry (adjusting path if needed):
   ```cron
   */3 * * * * /bin/sh /home/user/Waller/waller.sh
   ```

## Uninstallation

To completely uninstall Waller:
1. Delete the desktop shortcut: `rm ~/Desktop/waller.desktop`
2. Delete the Waller folder.
