#!/bin/bash
# ==========================================================
# link.sh — линковка универсальных дотфайлов в $HOME
# ==========================================================
# Линкует config/*, local/bin/* и домашние файлы
# (.bashrc, .vimrc, .Xresources). Не трогает WM/райс-конфиги —
# они живут в BSPWM-machineslego.
# Старые файлы уходят в ~/.dotfiles-backup-YYYYMMDD-HHMMSS.
# ==========================================================

DOTFILES=$(cd "$(dirname "$0")/.." && pwd)
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

link() {
    local src="$1" dst="$2"
    if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
        return 0
    fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mkdir -p "$(dirname "$BACKUP$dst")"
        mv "$dst" "$BACKUP$dst"
        echo "  backup: $dst"
    fi
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    echo "  link:   $dst"
}

# Битые ссылки на удалённые файлы этого репозитория.
for dst in "$HOME"/.config/* "$HOME"/.local/bin/*; do
    [ -L "$dst" ] && [ ! -e "$dst" ] || continue
    case "$(readlink -m "$dst")" in
        "$DOTFILES"/*) rm -f "$dst"; echo "  prune:  $dst" ;;
    esac
done

# Все config/* -> ~/.config/*.
# GIMP — локальный профиль, у него линкуем только тему.
for src in "$DOTFILES"/config/*; do
    [ -e "$src" ] || continue
    name=${src##*/}
    case "$name" in
        GIMP) continue ;;
    esac
    link "$src" "$HOME/.config/$name"
done
link "$DOTFILES/config/GIMP/3.0/themes/TokyoNight" "$HOME/.config/GIMP/3.0/themes/TokyoNight"

# Домашние файлы
for f in .bashrc .vimrc .Xresources; do
    link "$DOTFILES/$f" "$HOME/$f"
done

# ~/.local/bin/<cmd> — поштучно: рядом лежат чужие nvim, tree-sitter, zed
for cmd in "$DOTFILES"/local/bin/*; do
    [ -f "$cmd" ] || continue
    link "$cmd" "$HOME/.local/bin/$(basename "$cmd")"
done

chmod +x "$DOTFILES"/local/bin/* 2>/dev/null || true

# Ярлык и иконка AI Danbooru Tagger + кэши (если проект есть рядом)
if [ -x "$DOTFILES/scripts/update-icons.sh" ]; then
    "$DOTFILES/scripts/update-icons.sh" || true
fi

# GTK: систему не навязываем — в GNOME/KDE её выбирает система;
# курсор Bibata держим одинаковым во всех сессиях.
if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Ice' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface cursor-size 24 2>/dev/null || true
fi

# Flatpak: settings.ini + Qt следует за GTK; старые Qt-темы отключаем.
if command -v flatpak >/dev/null 2>&1; then
    flatpak override --user --filesystem=xdg-config/gtk-3.0:ro
    flatpak override --user --filesystem=xdg-config/gtk-4.0:ro
    flatpak override --user --nofilesystem=xdg-config/qt5ct 2>/dev/null || true
    flatpak override --user --nofilesystem=xdg-config/qt6ct 2>/dev/null || true
    flatpak override --user --nofilesystem=xdg-data/themes 2>/dev/null || true
    flatpak override --user --unset-env=QT_QPA_PLATFORMTHEME 2>/dev/null || true
    flatpak override --user --env=QT_QPA_PLATFORMTHEME=gtk3
fi

echo "Done."
