#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BIN="$HOME/.local/bin"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
APP_DIR="$DATA/zet-edge-control"
APP="$BIN/zet-edge-control"
RULE="/etc/udev/rules.d/70-zet-edge-control.rules"
command -v python3 >/dev/null 2>&1 || { echo "Python 3 не найден."; exit 1; }
python3 -c 'import tkinter' 2>/dev/null || { echo "Установи Tkinter (Void: sudo xbps-install -S python3-tkinter)."; exit 1; }
mkdir -p "$BIN" "$APP_DIR" "$DATA/applications" "$DATA/icons/hicolor/256x256/apps" "$HOME/.config/autostart"
install -m 755 "$ROOT/bin/zet-edge-control" "$APP_DIR/zet-edge-control.py"
install -m 644 "$ROOT/share/zet-edge-control.png" "$APP_DIR/zet-edge-control.png"
install -m 644 "$ROOT/share/zet-edge-control.png" "$DATA/icons/hicolor/256x256/apps/zet-edge-control.png"
cat > "$APP" <<'LAUNCHER'
#!/bin/sh
APP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/zet-edge-control"
if [ -x "$APP_DIR/venv/bin/python" ]; then
    exec "$APP_DIR/venv/bin/python" "$APP_DIR/zet-edge-control.py" "$@"
fi
exec python3 "$APP_DIR/zet-edge-control.py" "$@"
LAUNCHER
chmod 755 "$APP"
sudo install -m 644 "$ROOT/udev/70-zet-edge-control.rules" "$RULE"
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=hidraw
cat > "$DATA/applications/zet-edge-control.desktop" <<EOF2
[Desktop Entry]
Type=Application
Name=ZET Edge Control
Comment=RGB keyboard lighting control
Exec=$APP
Icon=zet-edge-control
Terminal=false
Categories=Settings;HardwareSettings;
StartupNotify=true
EOF2
cat > "$HOME/.config/autostart/zet-edge-control.desktop" <<EOF2
[Desktop Entry]
Type=Application
Name=ZET Edge Control
Comment=Start ZET Edge Control at login
Exec=$APP
Icon=zet-edge-control
Terminal=false
X-GNOME-Autostart-enabled=true
EOF2
echo
echo "Установка завершена. Переподключи клавиатуру или перезайди в систему."
echo "Запуск: zet-edge-control"
if [ -x "$APP_DIR/venv/bin/python" ] && "$APP_DIR/venv/bin/python" -c 'import pystray, PIL' 2>/dev/null; then
    echo "Системный трей: зависимости обнаружены. Закрытие окна будет сворачивать приложение в трей."
else
    echo "Трей отключён: для него см. README.md (pystray + Pillow в venv)."
fi
