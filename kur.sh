#!/usr/bin/env bash
# Prologue'u kurar.
#   ./kur.sh                    hazır sahneyle (Vantage varsa seçme penceresiyle)
#   ./kur.sh <video|resim>...   kendi sahnelerinle; ilki açılışta görünür
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
case "${1:-}" in -h|--help|--yardim) sed -n '2,4p' "$0" | cut -c3-; exit 0 ;; esac
eksik=()
for k in ffmpeg:ffmpeg sddm-greeter-qt6:sddm plymouth:plymouth; do command -v "${k%%:*}" >/dev/null || eksik+=("${k##*:}"); done
QML="$(qtpaths6 --query QT_INSTALL_QML 2>/dev/null || echo /usr/lib/qt6/qml)"
[ -d "$QML/QtMultimedia" ] || eksik+=(qt6-multimedia qt6-multimedia-ffmpeg)
if [ ${#eksik[@]} -gt 0 ]; then echo "Önce şunları kur: ${eksik[*]}" >&2; command -v pacman >/dev/null && echo "  sudo pacman -S --needed ${eksik[*]}" >&2; exit 1; fi

AD=io.github.oktayyavuz.prologue; H=/usr/local/share/prologue
echo "Dosyalar yerleştiriliyor (yönetici parolası istenebilir)..."
sudo rm -rf "$H"; sudo mkdir -p "$H" /usr/local/bin /usr/local/share/applications /usr/local/share/icons/hicolor/256x256/apps
sudo cp -r --no-preserve=all giris acilis araclar varsayilan LICENSE "$H/"
sudo chmod -R a+rX "$H"; sudo chmod 755 "$H"/araclar/{hazirla,uygula,onyukleme,kaldir}
sudo install -m755 prologue /usr/local/bin/prologue
sudo install -m644 simge/$AD.png /usr/local/share/icons/hicolor/256x256/apps/$AD.png
sudo install -m644 simge/$AD.desktop /usr/local/share/applications/$AD.desktop
command -v kbuildsycoca6 >/dev/null && kbuildsycoca6 >/dev/null 2>&1 || true
dbus-send --session --type=signal /KIconLoader org.kde.KIconLoader.iconChanged int32:0 2>/dev/null || true

if [ $# -gt 0 ]; then exec /usr/local/bin/prologue sahne "$@"; fi
if [ -s "${XDG_DATA_HOME:-$HOME/.local/share}/vantage/kitaplik.json" ] && [ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]; then
  echo "Sahneni açılan pencereden seç."; exec /usr/local/bin/prologue
fi
exec /usr/local/bin/prologue sahne "$H/varsayilan/ember.mp4::Ember"
