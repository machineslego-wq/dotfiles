#!/bin/bash
# ==========================================================
# unlink.sh — удаление симлинков, ведущих в этот репозиторий
# ==========================================================
# Проходит по домашним каталогам и снимает только свои ссылки:
# реальные файлы и чужие симлинки не трогает.
# ==========================================================

DOTFILES=$(cd "$(dirname "$0")/.." && pwd)
removed=0

for dst in "$HOME"/.[!.]* "$HOME"/.config/* \
           "$HOME"/.config/GIMP/3.0/themes/* \
           "$HOME"/.local/bin/* \
           "$HOME"/.local/share/applications/*.desktop \
           "$HOME"/.local/share/icons/hicolor/scalable/apps/*.svg; do
    [ -L "$dst" ] || continue
    case "$(readlink -m "$dst")" in
        "$DOTFILES"|"$DOTFILES"/*)
            rm "$dst"
            echo "  unlink: $dst"
            removed=$((removed + 1))
            ;;
    esac
done

echo "Removed: $removed"
