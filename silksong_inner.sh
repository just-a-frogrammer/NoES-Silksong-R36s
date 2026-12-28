#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
exec >/tmp/silksong_launcher.log 2>&1
echo "=== START $(date) ==="

# 1. Killing Emulation Station
systemctl stop emulationstation.service 2>/dev/null
pkill -9 -x emulationstation 2>/dev/null
sleep 1

# 2. Killing not needed services to free up even more RAM
pkill -9 -f "wifi_monitor.sh" 2>/dev/null
pkill -9 -f "es-status-daemon.sh" 2>/dev/null
pkill -9 -f "fn_menu_watcher.sh" 2>/dev/null
pkill -9 -f "checkswitchforusbdac.sh" 2>/dev/null
sleep 1

# 3. Starting up Hollow Knight Silksong port
GAME="/roms/ports/Hollow Knight - Silksong.sh" #Edit this path here if port's start script is elswhere

ENV_STR='export HOME=/home/ark USER=ark XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus; cd "/roms/ports/silksong";'

if command -v openvt >/dev/null 2>&1; then
    openvt -c 1 -f -w -- su - ark -c "$ENV_STR bash '$GAME'"
else
    setsid su - ark -c "$ENV_STR exec bash '$GAME'" < /dev/tty1 > /dev/tty1 2>&1
fi

# 4. After closing the game restarting stopped services
su - ark -c "nohup /usr/local/bin/wifi_monitor.sh >/dev/null 2>&1 &"
su - ark -c "nohup /usr/local/bin/es-status-daemon.sh >/dev/null 2>&1 &"
su - ark -c "nohup /usr/local/bin/fn_menu_watcher.sh >/dev/null 2>&1 &"
su - ark -c "nohup /usr/local/bin/checkswitchforusbdac.sh >/dev/null 2>&1 &"

# 5. Finally restarting Emulation Station
systemctl start emulationstation.service 2>/dev/null
echo "=== END $(date) ==="