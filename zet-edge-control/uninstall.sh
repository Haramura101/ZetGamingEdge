#!/bin/sh
set -eu
BIN="$HOME/.local/bin/zet-edge-control"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
rm -f "$BIN" "$DATA/applications/zet-edge-control.desktop" "$DATA/icons/hicolor/256x256/apps/zet-edge-control.png" "$HOME/.config/autostart/zet-edge-control.desktop"
rm -rf "$DATA/zet-edge-control"
echo "Программа удалена. Настройки в ~/.config/zet-edge-control сохранены."
echo "Правило udev не удалено автоматически; удалить его можно командой: sudo rm /etc/udev/rules.d/70-zet-edge-control.rules"
