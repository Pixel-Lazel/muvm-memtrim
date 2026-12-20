#!/usr/bin/env bash
# Stop and remove muvm-memtrim. Your settings file is kept.
set -euo pipefail

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"

systemctl --user disable --now muvm-memtrim.service 2>/dev/null || true
rm -f "$config_dir/systemd/user/muvm-memtrim.service" "$HOME/.local/bin/muvm-memtrim"
systemctl --user daemon-reload

echo "Removed. Your settings are still in $config_dir/muvm-memtrim.conf"
