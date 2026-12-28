#!/bin/sh
# Depends on https://github.com/Guilouz/Creality-Helper-Script

set -e

HELPER_SCRIPT_FOLDER=/usr/data/helper-script
PRINTER_DATA=/usr/data/printer_data

source $HELPER_SCRIPT_FOLDER/scripts/paths.sh
source $HELPER_SCRIPT_FOLDER/scripts/menu/functions.sh
source $HELPER_SCRIPT_FOLDER/scripts/moonraker_nginx.sh
source $HELPER_SCRIPT_FOLDER/scripts/fluidd.sh
source $HELPER_SCRIPT_FOLDER/scripts/creality_web_interface.sh

rm -rf $PRINTER_DATA/config.bkp
cp -R $PRINTER_DATA/config $PRINTER_DATA/config.bkp

set_paths

echo "y" | remove_moonraker_nginx
echo "y" | remove_fluidd

echo "y" | install_moonraker_nginx
echo "y" | install_fluidd

echo "y" | remove_creality_web_interface

sleep 10

rm -rf $PRINTER_DATA/config
mv $PRINTER_DATA/config.bkp $PRINTER_DATA/config