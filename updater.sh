#!/bin/sh
# Depends on https://github.com/Guilouz/Creality-Helper-Script

set -e

HELPER_SCRIPT_FOLDER=/usr/data/helper-script
PRINTER_DATA=/usr/data/printer_data
MOONRAKER_SERVICE=/etc/init.d/S56moonraker_service
KLIPPER_SERVICE=/etc/init.d/S55klipper_service

# Git Backup init script, detected by name (empty if Git Backup is not installed).
GIT_BACKUP_SERVICE=$(ls /etc/init.d/*[Gg]it* 2>/dev/null | head -n 1)

# Never run from inside a directory this script replaces.
cd /

# A leftover backup means a previous run failed before restoring the config.
# Refuse to continue, otherwise the good backup would be overwritten.
if [ -e "$PRINTER_DATA/config.bkp" ]; then
    echo "ERROR: $PRINTER_DATA/config.bkp exists from a failed run."
    echo "Restore it manually, then run this script again:"
    echo "  rm -rf $PRINTER_DATA/config && mv $PRINTER_DATA/config.bkp $PRINTER_DATA/config"
    exit 1
fi

source $HELPER_SCRIPT_FOLDER/scripts/paths.sh
source $HELPER_SCRIPT_FOLDER/scripts/menu/functions.sh
source $HELPER_SCRIPT_FOLDER/scripts/moonraker_nginx.sh
source $HELPER_SCRIPT_FOLDER/scripts/fluidd.sh
source $HELPER_SCRIPT_FOLDER/scripts/creality_web_interface.sh

# Stop Git Backup first, so the installer's temporary config files are not
# committed and pushed, and so its watcher is not left on a deleted directory.
if [ -n "$GIT_BACKUP_SERVICE" ]; then
    echo "Stopping Git Backup ($GIT_BACKUP_SERVICE)"
    $GIT_BACKUP_SERVICE stop || true
fi

cp -a "$PRINTER_DATA/config" "$PRINTER_DATA/config.bkp"

set_paths

echo "y" | remove_moonraker_nginx
echo "y" | remove_fluidd

echo "y" | install_moonraker_nginx
echo "y" | install_fluidd

echo "y" | remove_creality_web_interface

sleep 10

# Stop the services before swapping the config directory, so no process
# keeps the old (deleted) directory as its working directory.
$MOONRAKER_SERVICE stop || true
$KLIPPER_SERVICE stop || true

rm -rf "$PRINTER_DATA/config"
mv "$PRINTER_DATA/config.bkp" "$PRINTER_DATA/config"

# The helper functions may have changed directory; start from one that exists.
cd /
$KLIPPER_SERVICE start
$MOONRAKER_SERVICE start

# Start Git Backup last, so its watcher attaches to the restored directory.
if [ -n "$GIT_BACKUP_SERVICE" ]; then
    echo "Starting Git Backup ($GIT_BACKUP_SERVICE)"
    $GIT_BACKUP_SERVICE start || echo "WARNING: could not start Git Backup; start it manually or reboot."
fi

echo "Update complete. Config restored and services restarted."
