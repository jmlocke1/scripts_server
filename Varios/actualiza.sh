#!/bin/bash

# Actualizamos las aplicaciones del sistema
sudo apt update
sudo apt upgrade
# Actualizamos las de flatpak
flatpak update
# Eliminamos las librerías no utilizadas
flatpak uninstall --unused
