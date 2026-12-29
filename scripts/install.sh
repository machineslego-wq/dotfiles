#!/bin/bash
# ==========================================================
# install.sh — линковка дотфайлов и установка пакетов (Debian 13)
# ==========================================================
#   ./scripts/install.sh            всё: конфиги + пакеты + nvim/шрифт + yazi + tide
#   ./scripts/install.sh --link     только слинковать конфиги
#   ./scripts/install.sh --packages только пакеты и пользовательские бинарники
#
# Debian 13. Прикладные установщики (Laravel, LAMP, Node, npm,
# Wine, zram, Cockpit, принтер) в дотфайлы не входят.
#
# Конфиги линкуются до установки пакетов. Ставит только то, что
# нужно для конфигов из этого репозитория (шеллы, редакторы,
# терминалы, btop, cava, fastfetch, easyeffects, copyq, mc,
# шрифты/иконки/курсор, Yazi и Tide). BSPWM/Sway и прикладные
# установщики (Laravel, LAMP, Wine, Node, zram и т.п.) сюда не входят.
# ==========================================================

if [ "$(id -u)" -eq 0 ]; then
    echo "Запускай без sudo: ./scripts/install.sh" >&2
    exit 1
fi

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

usage() {
    cat <<'USAGE'
Использование: ./scripts/install.sh [--link|--packages]

  без флага   конфиги, пакеты, Neovim, шрифт, Yazi и Tide
  --link      только линковка конфигов в $HOME
  --packages  пакеты, Neovim, tree-sitter, шрифт, Yazi и Tide
USAGE
}

MODE=all
case "${1:-}" in
    "") ;;
    --link) MODE=link ;;
    --packages) MODE=packages ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 1 ;;
esac

PKGS="libfuse2t64 qt5-gtk-platformtheme qt6-gtk-platformtheme
    fonts-jetbrains-mono fonts-font-awesome fonts-noto-color-emoji
    papirus-icon-theme bibata-cursor-theme fontconfig
    curl wget unzip git ca-certificates
    fish vim fastfetch copyq mc btop cava easyeffects calf-plugins
    alacritty kitty foot"

echo "=== dotfiles: ${MODE} ==="
echo "Repository: $DOTFILES"
echo "User: $USER"
echo ""

# 1. Линковка конфигов — до любых установок.
echo "[1/5] Linking configs..."
bash "$DOTFILES/scripts/link.sh"

if [ "$MODE" = "link" ]; then
    echo ""
    echo "Done."
    exit 0
fi

# 2. Пользовательские бинарники (без sudo).
echo "[2/5] Installing Neovim, tree-sitter and font..."
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/fonts"
if [ ! -f "$HOME/.local/bin/nvim" ]; then
    wget -q --show-progress \
        https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.appimage \
        -O "$HOME/.local/bin/nvim"
    chmod +x "$HOME/.local/bin/nvim"
fi
if [ ! -x "$HOME/.local/bin/tree-sitter" ]; then
    tmp=$(mktemp /tmp/tree-sitter-XXXXXX.gz)
    wget -q --show-progress \
        https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz \
        -O "$tmp"
    gunzip -f "$tmp"
    install -m 755 "${tmp%.gz}" "$HOME/.local/bin/tree-sitter"
    rm -f "${tmp%.gz}"
fi
if ! fc-list | grep -qi "JetBrainsMono Nerd Font"; then
    tmp=$(mktemp /tmp/JetBrainsMono-XXXXXX.zip)
    wget -q --show-progress \
        https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.zip \
        -O "$tmp"
    unzip -q "$tmp" -d "$HOME/.local/share/fonts"
    rm -f "$tmp"
    fc-cache -f "$HOME/.local/share/fonts" >/dev/null
fi

# 3. Пакеты — одной командой.
echo "[3/5] Installing packages..."
sudo -v || { echo "sudo required" >&2; exit 1; }
sudo apt update
sudo apt install -y $PKGS

# 4. Yazi — официальный apt-репозиторий и зависимости.
echo "[4/5] Yazi..."
bash "$DOTFILES/scripts/additional/install-yazi.sh"

# 5. Fish/Tide.
echo "[5/5] Fisher and Tide..."
bash "$DOTFILES/scripts/additional/install-tide.sh"

echo ""
echo "Done."
