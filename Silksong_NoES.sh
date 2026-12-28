# SPDX-License-Identifier: GPL-3.0-or-later
#!/bin/bash
# This script simply runs the other one
sudo systemd-run --unit="silksong-session-$(date +%s)" --collect \
    /bin/bash /roms/ports/silksong_inner.sh # Change this path if you placed the other script not in /roms/ports dir

sleep 2
exit 0