# NoES-Silksong-R36S

Run the **Hollow Knight: Silksong** port on an R36S (ArkOS / dArkOSen) without keeping EmulationStation in the background, freeing extra RAM for the game.

## Why?

On a 1 GB RAM device, Silksong often runs on the edge of available memory.
EmulationStation and background helper services can take 60–70 MB+ of RAM,
which can cause long stutters, swap thrashing, or memory pressure.

This launcher:
- detaches itself from EmulationStation's cgroup,
- stops EmulationStation and selected background services for the game session,
- runs Silksong directly,
- restores the stopped services and EmulationStation when the game exits.

## Tested on

- R36S (1 GB RAM)
- dArkOSen / ArkOS
- Port path: `/roms/ports/Hollow Knight - Silksong.sh`

If your port lives somewhere else, adjust `GAME` inside `silksong_inner.sh`.

## What gets stopped during gameplay

The script stops:
- EmulationStation
- `wifi_monitor.sh`
- `es-status-daemon.sh`
- `fn_menu_watcher.sh`
- `checkswitchforusbdac.sh`
- `otg_rumble_keepalive.py`

`battery_warning.py` is intentionally left running.

Note: while the game is running, features handled by the stopped services
(Wi-Fi monitoring, OTG rumble keepalive, Fn/menu watchers, etc.) will be inactive.
They are restored after you exit the game.

## Installation

1. Allow passwordless `sudo` for the `ark` user (needed for `systemd-run`):

```bash
echo "ark ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/010_ark-nopasswd
sudo chmod 440 /etc/sudoers.d/010_ark-nopasswd
```
This is a convenience setup for a single-user handheld, not a hardened security configuration

2. Copy the scripts to /roms/ports/ and allow scripts to be executed:

```bash
cp Silksong_NoES.sh silksong_inner.sh /roms/ports/
chmod +x /roms/ports/Silksong_NoES.sh /roms/ports/silksong_inner.sh
```

## Recovery
If the game crashes and you end up on a black screen / terminal, you can return to EmulationStation through SSH with:

```bash
sudo systemctl start emulationstation
```

## Logs
The inner launcher writes logs to /tmp/silksong_launcher.log.

## Licence
This project is licensed under GPL-3.0-or-later.
See the LICENSE file for details.
