#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later

exec >/tmp/silksong_launcher.log 2>&1

# Services temporarily stopped during gameplay
SERVICES=(
    wifi_monitor.service
    es-status-daemon.service
    fn-menu-watcher.service
)

ACTIVE_SERVICES=()
ES_WAS_ACTIVE=0
CLEANED_UP=0

cleanup() {
    [ "$CLEANED_UP" -eq 1 ] && return
    CLEANED_UP=1

    #Restoring services

    for service in "${ACTIVE_SERVICES[@]}"; do
        echo "Restoring $service"
        systemctl start "$service"
    done

    # Restore EmulationStation last
    if [ "$ES_WAS_ACTIVE" -eq 1 ]; then
        echo "Starting EmulationStation"
        systemctl start emulationstation.service
    fi

    echo "=== CLEANUP COMPLETE ==="
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP

# 1. Remember EmulationStation state
if systemctl is-active --quiet emulationstation.service; then
    ES_WAS_ACTIVE=1
fi

# 2. Remember and stop background services
for service in "${SERVICES[@]}"; do
    if systemctl is-active --quiet "$service"; then
        ACTIVE_SERVICES+=("$service")
        echo "Stopping $service"
        systemctl stop "$service"
    fi
done

# 3. Stop EmulationStation
if [ "$ES_WAS_ACTIVE" -eq 1 ]; then
    echo "Stopping EmulationStation"
    systemctl stop emulationstation.service
fi

sleep 1

# 4. Launch Silksong
GAME="/roms/ports/Hollow Knight - Silksong.sh"

ENV_STR='export HOME=/home/ark USER=ark XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus; cd "/roms/ports/silksong";'

echo "=== LAUNCHING SILKSONG ==="

if command -v openvt >/dev/null 2>&1; then
    openvt -c 1 -f -w -- su - ark -c "$ENV_STR bash '$GAME'"
else
    setsid su - ark -c "$ENV_STR exec bash '$GAME'" < /dev/tty1 > /dev/tty1 2>&1
fi

echo "=== GAME EXITED ==="