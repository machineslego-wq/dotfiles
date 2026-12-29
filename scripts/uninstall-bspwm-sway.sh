#!/bin/bash
# ==========================================================
# uninstall.sh — деинсталлятор BSPWM, Sway и лишнего для них
# ==========================================================
# Что делает:
#   1. убирает сессии bspwm-session/sway-session из /usr/share
#   2. снимает симлинки BSPWM-machineslego (scripts/unlink.sh)
#   3. снимает user-маски systemd от sway-session
#   4. удаляет кэш/маркеры райса (~/.cache/sway и т.п.)
#   5. apt purge лишних пакетов BSPWM/Sway, терминалов (alacritty,
#      kitty, foot), Thunar, nsxiv, CopyQ и pavucontrol (Громкость)
#
# Безопасность:
#   - Пакеты, от которых зависят GNOME/XFCE (gnome*, xfce4*, gdm3,
#     xorg/xinit/xwayland, gvfs*, qt*-wayland, pipewire*, network-manager*
#     и т.п.), не удаляются: каждый кандидат проверяется симуляцией
#     apt-get -s purge, и если он тянет чужой или защищённый пакет —
#     кандидат пропускается.
#   - Универсальные дотфайлы (~/Github/dotfiles) и этот репозиторий
#     не удаляются; снимаются только симлинки на BSPWM-machineslego.
#   - gvfs/gvfs-backends/gvfs-fuse, qt6-wayland/qtwayland5, xorg/xinit,
#     xwayland остаются; xclip/wl-clipboard остаются (нужны yazi,
#     neovim, swappy, keepassxc/nsxiv).
#
# Использование:
#   ./scripts/uninstall-bspwm-sway.sh             интерактивно, с подтверждением
#   ./scripts/uninstall-bspwm-sway.sh --dry-run   только показать план
#   ./scripts/uninstall-bspwm-sway.sh --yes       без вопросов
#   ./scripts/uninstall-bspwm-sway.sh --autoremove  ещё и apt autoremove --purge
# ==========================================================

set -u

RICE_REPO="${BSPWM_DOTFILES:-$HOME/Github/BSPWM-machineslego}"
DRY=0
YES=0
AUTOREMOVE=0

usage() {
    awk 'NR > 1 { if ($0 == "set -u") exit; sub(/^# ?/, ""); print }' "${BASH_SOURCE[0]}"
}

die() { echo "Ошибка: $*" >&2; exit 1; }

while (($#)); do
    case "$1" in
        --dry-run|-n) DRY=1 ;;
        --yes|-y) YES=1 ;;
        --autoremove) AUTOREMOVE=1 ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; die "неизвестный аргумент: $1" ;;
    esac
    shift
done

if [ "$(id -u)" -eq 0 ]; then
    die "запускай без sudo: ./scripts/uninstall-bspwm-sway.sh (sudo вызовет сам)"
fi

# Список кандидатов на удаление. Только установленные и только безопасные
# (см. проверку ниже).
CANDIDATES=(
    # BSPWM / X11-райс
    bspwm sxhkd polybar rofi dunst picom feh maim slop scrot
    i3lock-fancy i3lock xss-lock xdotool
    # Sway / Wayland-райс
    sway swaybg swayidle swaylock waybar wofi mako-notifier
    xdg-desktop-portal-wlr grim slurp wf-recorder cliphist
    # обвязка сессий
    lxpolkit brightnessctl
    # терминалы, поставленные под райс
    alacritty kitty kitty-doc kitty-shell-integration kitty-terminfo foot
    # Thunar и его части (gvfs* остаются: от них зависит GNOME)
    thunar thunar-volman thunar-data libthunarx-3-0
    # Лишние приложения из меню: nsxiv (animated), Громкость (pavucontrol), CopyQ
    nsxiv copyq copyq-plugins pavucontrol
)
CAND_STR=" ${CANDIDATES[*]} "

# Защищённые пакеты: всё, от чего зависят GNOME/XFCE и базовая система.
PROTECTED_RE='^(gnome|gnome-.*|task-.*|gdm3|xfce4|xfce4-.*|xfdesktop4.*|xfwm4.*|xfconf|libxfce4.*|xubuntu-desktop|lightdm|sddm|linux-image.*|systemd.*|network-manager.*|pipewire.*|wireplumber.*|gvfs|gvfs-.*|xorg|xinit|xserver-xorg.*|xwayland|qt6-wayland|qtwayland5|libqt.*|python3.*|perl.*)$'

is_installed() {
    [ "$(dpkg-query -W -f='${Status}' "$1" 2>/dev/null)" = "install ok installed" ]
}

# Какие пакеты реально исчезнут при apt purge указанных.
sim_removed() {
    apt-get -s purge "$@" 2>/dev/null |
        awk '/^(Purg|Remv) /{p=$2; sub(/:.*/, "", p); sub(/\*$/, "", p); print p}'
}

PURGE=()
SKIPPED=()

for p in "${CANDIDATES[@]}"; do
    is_installed "$p" || continue

    # Симулируем удаление одного пакета: он не должен тянуть ничего,
    # чего нет в списке кандидатов, и ничего защищённого.
    ok=1
    while IFS= read -r r; do
        [ -n "$r" ] || continue
        if printf '%s\n' "$r" | grep -Eq "$PROTECTED_RE"; then
            ok=0
            SKIPPED+=("$p (защищён: $r)")
            break
        fi
        case "$CAND_STR" in
            *" $r "*) ;;
            *)
                ok=0
                SKIPPED+=("$p (потянет $r)")
                break
                ;;
        esac
    done < <(sim_removed "$p")

    [ "$ok" = 1 ] && PURGE+=("$p")
done

# Контрольная проверка всей группы целиком: никаких неожиданных пакетов.
if ((${#PURGE[@]})); then
    while IFS= read -r r; do
        [ -n "$r" ] || continue
        if printf '%s\n' "$r" | grep -Eq "$PROTECTED_RE"; then
            die "purge затронет защищённый пакет: $r — отмена"
        fi
        case "$CAND_STR" in
            *" $r "*) ;;
            *) die "purge затронет посторонний пакет: $r — отмена" ;;
        esac
    done < <(sim_removed "${PURGE[@]}")
fi

# Нельзя сносить сессию, внутри которой сейчас сидишь.
case "${XDG_CURRENT_DESKTOP:-}" in
    *[Bb][Ss][Pp][Ww][Mm]*|*[Ss]way*)
        if [ "$DRY" = 0 ]; then
            die "ты сейчас в сессии ${XDG_CURRENT_DESKTOP}; выйди в GNOME/XFCE/TTY и повтори"
        fi
        ;;
esac

SESSION_FILES=(
    /usr/share/xsessions/bspwm-session.desktop
    /usr/share/wayland-sessions/sway-session.desktop
)
MASK_FILES=(
    "$HOME/.config/systemd/user/waybar.service"
    "$HOME/.config/systemd/user/mako.service"
    "$HOME/.config/systemd/user/lxpolkit.service"
)

echo "=== Деинсталляция BSPWM/Sway ==="
echo "Репозиторий райса: $RICE_REPO"
echo "Универсальные дотфайлы (~/Github/dotfiles) не трогаются."
echo
echo "Пакеты к удалению (${#PURGE[@]}):"
if ((${#PURGE[@]})); then
    printf '  %s\n' "${PURGE[@]}"
else
    echo "  нет"
fi
if ((${#SKIPPED[@]})); then
    echo "Пропущено из-за зависимостей:"
    printf '  %s\n' "${SKIPPED[@]}"
fi
echo
echo "Будет сделано:"
echo "  - сняты симлинки BSPWM-machineslego (scripts/unlink.sh)"
echo "  - удалены файлы сессий: ${SESSION_FILES[*]}"
echo "  - сняты user-маски systemd: waybar/mako/lxpolkit"
echo "  - удалены ~/.cache/sway, ~/.cache/bspwm-animations-eco, ~/.fehbg"
if ((${#PURGE[@]})); then
    echo "  - sudo apt-get purge: ${PURGE[*]}"
fi
if [ "$AUTOREMOVE" = 1 ]; then
    echo "  - sudo apt-get autoremove --purge"
fi

if [ "$DRY" = 1 ]; then
    echo
    echo "DRY-RUN: ничего не изменено."
    exit 0
fi

if [ "$YES" = 0 ]; then
    printf '\nПродолжить? [y/N] '
    read -r answer || exit 1
    case "$answer" in
        y|Y|д|Д) ;;
        *) echo "Отменено."; exit 0 ;;
    esac
fi

sudo -v || die "не удалось получить права sudo"

echo
echo "→ снятие симлинков BSPWM-machineslego"
if [ -x "$RICE_REPO/scripts/unlink.sh" ]; then
    bash "$RICE_REPO/scripts/unlink.sh" || die "unlink.sh завершился с ошибкой"
else
    echo "  репозиторий не найден: $RICE_REPO — симлинки не снимались"
fi

echo
echo "→ удаление файлов сессий"
sudo rm -f "${SESSION_FILES[@]}"

echo
echo "→ снятие user-масок systemd"
for f in "${MASK_FILES[@]}"; do
    if [ -L "$f" ] && [ "$(readlink "$f")" = "/dev/null" ]; then
        rm -f "$f"
        echo "  remove: $f"
    fi
done
if command -v systemctl >/dev/null 2>&1; then
    systemctl --user daemon-reload 2>/dev/null || true
fi

echo
echo "→ чистка кэша райса"
rm -rf "$HOME/.cache/sway"
rm -f "$HOME/.cache/bspwm-animations-eco" "$HOME/.fehbg"

if ((${#PURGE[@]})); then
    echo
    echo "→ apt purge"
    sudo DEBIAN_FRONTEND=noninteractive apt-get purge -y "${PURGE[@]}" || die "apt purge завершился с ошибкой"
fi

if [ "$AUTOREMOVE" = 1 ]; then
    echo
    echo "→ apt autoremove --purge"
    sudo DEBIAN_FRONTEND=noninteractive apt-get autoremove --purge -y || true
fi

echo
echo "Готово."
echo "Сессии BSPWM/Sway удалены, лишние пакеты снесены."
echo "Универсальные дотфайлы (~/Github/dotfiles) и репозиторий остались на месте."
echo "Если был установлен пакет без --autoremove, остатки библиотек уберёт:"
echo "  sudo apt autoremove --purge"
echo "Перезайди в систему (или перезагрузись), чтобы всё применилось."
