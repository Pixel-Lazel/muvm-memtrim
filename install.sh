#!/usr/bin/env bash
# Install muvm-memtrim for the current user and start the background service.
set -euo pipefail
cd "$(dirname "$0")"

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"

install -Dm755 muvm-memtrim "$HOME/.local/bin/muvm-memtrim"
install -Dm644 muvm-memtrim.service "$config_dir/systemd/user/muvm-memtrim.service"

if [ ! -e "$config_dir/muvm-memtrim.conf" ]; then
    install -Dm644 muvm-memtrim.conf.example "$config_dir/muvm-memtrim.conf"
fi

systemctl --user daemon-reload
systemctl --user enable muvm-memtrim.service
systemctl --user restart muvm-memtrim.service   # also picks up a new version

echo "Installed. Check it with:"
echo "  muvm-memtrim status"
echo "  systemctl --user status muvm-memtrim"
