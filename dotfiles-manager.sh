#!/bin/bash
# ==========================================================
# dotfiles-manager.sh — интерактивное меню дотфайлов
# ==========================================================
# Запуск: ./dotfiles-manager.sh
# Показывает, что делает каждый пункт, и запускает выбранный
# скрипт. Установщики сами вызывают sudo, меню только передаёт
# управление. Ничего не выполняется без явного выбора.
# ==========================================================

set -u

DOTFILES=$(cd "$(dirname "$0")" && pwd)
cd "$DOTFILES" || exit 1

if [ -t 1 ]; then
    B=$'\033[38;2;122;162;247m'   # blue
    C=$'\033[38;2;125;207;255m'   # cyan
    G=$'\033[38;2;158;206;106m'   # green
    Y=$'\033[38;2;224;175;104m'   # yellow
    D=$'\033[38;2;86;95;137m'     # dim
    F=$'\033[38;2;192;202;245m'   # foreground
    R=$'\033[0m'
else
    B= C= G= Y= D= F= R=
fi

banner() {
    [ -t 1 ] && clear 2>/dev/null
    cat <<EOF

  ${B}██████╗  ██████╗ ████████╗███████╗██╗██╗     ███████╗███████╗
  ██╔══██╗██╔═══██╗╚══██╔══╝██╔════╝██║██║     ██╔════╝██╔════╝
  ██║  ██║██║   ██║   ██║   █████╗  ██║██║     █████╗  ███████╗
  ██║  ██║██║   ██║   ██║   ██╔══╝  ██║██║     ██╔══╝  ╚════██║
  ██████╔╝╚██████╔╝   ██║   ██║     ██║███████╗███████╗███████║
  ╚═════╝  ╚═════╝    ╚═╝   ╚═╝     ╚═╝╚══════╝╚══════╝╚══════╝${R}

  ${F}███╗   ███╗ █████╗  ██████╗██╗  ██╗██╗███╗   ██╗███████╗███████╗██╗     ███████╗ ██████╗  ██████╗
  ████╗ ████║██╔══██╗██╔════╝██║  ██║██║████╗  ██║██╔════╝██╔════╝██║     ██╔════╝██╔════╝ ██╔═══██╗
  ██╔████╔██║███████║██║     ███████║██║██╔██╗ ██║█████╗  ███████╗██║     █████╗  ██║  ███╗██║   ██║
  ██║╚██╔╝██║██╔══██║██║     ██╔══██║██║██║╚██╗██║██╔══╝  ╚════██║██║     ██╔══╝  ██║   ██║██║   ██║
  ██║ ╚═╝ ██║██║  ██║╚██████╗██║  ██║██║██║ ╚████║███████╗███████║███████╗███████╗╚██████╔╝╚██████╔╝
  ╚═╝     ╚═╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝╚═╝╚═╝  ╚═══╝╚══════╝╚══════╝╚══════╝╚══════╝ ╚═════╝  ╚═════╝${R}

  ${D}$DOTFILES${R}
EOF
}

run() {
    printf '\n%s→ %s%s\n' "$C" "$*" "$R"
    "$@"
    local rc=$?
    if [ "$rc" -eq 0 ]; then
        printf '%s✓ готово%s\n' "$G" "$R"
    else
        printf '%s✗ код возврата: %s%s\n' "$Y" "$rc" "$R"
    fi
    return "$rc"
}

pause() {
    printf '\n%sНажми Enter, чтобы вернуться в меню...%s' "$D" "$R"
    read -r _ || exit 0
}

confirm() {
    local answer
    printf '%s%s [y/N]%s ' "$Y" "$1" "$R"
    read -r answer || return 1
    case "$answer" in
        y|Y|д|Д) return 0 ;;
        *) return 1 ;;
    esac
}

extra_menu() {
    banner
    printf '\n%sДопы%s\n\n' "$Y" "$R"
    printf '  %s1%s) Tide           %s— Fisher и промпт Tide для Fish%s\n' "$G" "$R" "$D" "$R"
    printf '  %s2%s) Yazi           %s— файловый менеджер, превью, поиск%s\n' "$G" "$R" "$D" "$R"
    printf '  %s3%s) npm            %s— Prettier и OpenCode%s\n' "$G" "$R" "$D" "$R"
    printf '  %s4%s) LAMP           %s— Apache, MariaDB, PHP, phpMyAdmin%s\n' "$G" "$R" "$D" "$R"
    printf '  %s5%s) Node.js       %s— NodeSource и npm в ~/.npm-global%s\n' "$G" "$R" "$D" "$R"
    printf '  %s6%s) Laravel       %s— PHP, Composer и Laravel%s\n' "$G" "$R" "$D" "$R"
    printf '  %s7%s) Бэкпорты      %s— подключить Debian backports%s\n' "$G" "$R" "$D" "$R"
    printf '  %s0%s) Назад\n' "$G" "$R"
}

extra_loop() {
    while :; do
        extra_menu
        printf '\n%sВыбор:%s ' "$C" "$R"
        read -r extra || return 0
        case "$extra" in
            1) run ./scripts/additional/install-tide.sh ;;
            2) run ./scripts/additional/install-yazi.sh ;;
            3) run ./scripts/additional/install-npm.sh ;;
            4) run ./scripts/additional/install-lamp.sh ;;
            5) run ./scripts/additional/install-node.sh ;;
            6) run ./scripts/additional/install-laravel.sh ;;
            7) run ./scripts/additional/install-backports.sh ;;
            0|q|Q) return 0 ;;
            *) printf '%sНет такого пункта%s\n' "$Y" "$R"; sleep 1 ;;
        esac
        pause
    done
}

main_menu() {
    banner
    printf '\n%sЧто сделать?%s\n\n' "$Y" "$R"
    printf '  %s1%s) Установить всё  %s— конфиги, пакеты, Neovim, шрифт, Yazi, Tide%s\n' "$G" "$R" "$D" "$R"
    printf '  %s2%s) Линковать      %s— только конфиги в $HOME%s\n' "$G" "$R" "$D" "$R"
    printf '  %s3%s) Разлинковать   %s— убрать симлинки из $HOME%s\n' "$G" "$R" "$D" "$R"
    printf '  %s4%s) Допы           %s— Tide, Yazi, npm, LAMP, Node.js, Laravel, бэкпорты%s\n' "$G" "$R" "$D" "$R"
    printf '  %s5%s) Деинсталлятор  %s— снести BSPWM/Sway и лишние пакеты%s\n' "$G" "$R" "$D" "$R"
    printf '  %s6%s) Ярлыки .desktop %s— слинковать .desktop приложений в ~/.local/share/applications%s\n' "$G" "$R" "$D" "$R"
    printf '  %s0%s) Выход\n' "$G" "$R"
}

while :; do
    main_menu
    printf '\n%sВыбор:%s ' "$C" "$R"
    read -r choice || exit 0

    case "$choice" in
        1) run ./scripts/install.sh ;;
        2) run ./scripts/link.sh ;;
        3)
            if confirm "Снять симлинки дотфайлов из \$HOME?"; then
                run ./scripts/unlink.sh
            fi
            ;;
        4) extra_loop ;;
        5)
            if confirm "Снести BSPWM/Sway: сессии, симлинки и лишние пакеты?"; then
                run ./scripts/uninstall-bspwm-sway.sh
            fi
            ;;
        6) run ./scripts/link-desktop.sh ;;
        0|q|Q) exit 0 ;;
        *) printf '%sНет такого пункта%s\n' "$Y" "$R"; sleep 1 ;;
    esac
    pause
done
