#!/bin/bash
# ==========================================================
# link-desktop.sh — линковка .desktop-ярлыков из репозитория
# ==========================================================
# Ссылки кладутся поштучно в ~/.local/share/applications,
# чтобы не трогать чужие .desktop и не подменять всю папку.
# Старые файлы с теми же именами уходят в ~/.dotfiles-backup-*.
# ==========================================================

DOTFILES=$(cd "$(dirname "$0")/.." && pwd)
SRC_DIR="$DOTFILES/local/share/applications"
DST_DIR="$HOME/.local/share/applications"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

[ -d "$SRC_DIR" ] || { echo "Нет каталога: $SRC_DIR"; exit 0; }
mkdir -p "$DST_DIR"

prune_own_broken() {
    local dst
    for dst in "$DST_DIR"/*.desktop; do
        [ -L "$dst" ] && [ ! -e "$dst" ] || continue
        case "$(readlink -m "$dst")" in
            "$SRC_DIR"/*)
                rm -f "$dst"
                echo "  prune:  $dst"
                ;;
        esac
    done
}

link_one() {
    local src="$1"
    local dst="$DST_DIR/$(basename "$src")"
    if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
        return 0
    fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mkdir -p "$(dirname "$BACKUP$dst")"
        mv "$dst" "$BACKUP$dst"
        echo "  backup: $dst"
    fi
    ln -s "$src" "$dst"
    echo "  link:   $dst"
}

prune_own_broken

chmod +x "$SRC_DIR"/*.desktop 2>/dev/null || true
for src in "$SRC_DIR"/*.desktop; do
    [ -f "$src" ] || continue
    link_one "$src"
done

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$DST_DIR" >/dev/null 2>&1 || true
fi

echo "Desktop entries linked."
