#!/bin/bash
# ==========================================================
# update-icons.sh — обновление иконок и .desktop-ярлыков
# ==========================================================
# 1. Если есть установщик ярлыка/иконки проекта AI Danbooru Tagger,
#    запускает его (он обновляет симлинки .desktop и SVG).
# 2. Обновляет пользовательские кэши иконок и desktop-entries.
# Не удаляет чужие иконки и ярлыки.
# ==========================================================

DOTFILES=$(cd "$(dirname "$0")/.." && pwd)
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
APP_DIR="$DATA_HOME/applications"
ICON_THEME_DIR="$DATA_HOME/icons/hicolor"
PROJECT="${AI_DANBOORU_TAGGER_DIR:-$HOME/Github/ai-danbooru-tagger}"

if [ -x "$PROJECT/scripts/install-desktop.sh" ]; then
    echo "→ Ярлык и иконка AI Danbooru Tagger"
    "$PROJECT/scripts/install-desktop.sh" install || true
else
    echo "· $PROJECT/scripts/install-desktop.sh не найден — обновляю только кэши"
fi

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$APP_DIR" >/dev/null 2>&1 || true
    echo "  [ok] update-desktop-database"
fi

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    if [ -d "$ICON_THEME_DIR" ]; then
        gtk-update-icon-cache -q -f "$ICON_THEME_DIR" >/dev/null 2>&1 || true
        echo "  [ok] gtk-update-icon-cache: $ICON_THEME_DIR"
    fi
fi

if [ -d "$HOME/.icons" ] && command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -q -f "$HOME/.icons" >/dev/null 2>&1 || true
fi

echo "Иконки и ярлыки обновлены."
