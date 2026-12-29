#!/bin/bash
# ==========================================================
# install-backports.sh — подключение Debian backports
# ==========================================================
# Добавляет официальный репозиторий <codename>-backports
# (для Debian 13 это trixie-backports) в
# /etc/apt/sources.list.d/<codename>-backports.list и обновляет
# индексы apt. Повторный запуск безопасен.
#
# Использование:
#   ./scripts/additional/install-backports.sh
#   ./scripts/additional/install-backports.sh --dry-run
#   ./scripts/additional/install-backports.sh --remove
#   ./scripts/additional/install-backports.sh --remove --dry-run
# ==========================================================

set -euo pipefail

DRY=0
REMOVE=0

usage() {
    awk 'NR > 1 { if ($0 == "set -euo pipefail") exit; sub(/^# ?/, ""); print }' "${BASH_SOURCE[0]}"
}

die() { echo "Ошибка: $*" >&2; exit 1; }

while (($#)); do
    case "$1" in
        --dry-run|-n) DRY=1 ;;
        --remove) REMOVE=1 ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; die "неизвестный аргумент: $1" ;;
    esac
    shift
done

[ -r /etc/os-release ] || die "нет /etc/os-release"
# shellcheck disable=SC1091
. /etc/os-release
[ "${ID:-}" = "debian" ] || die "скрипт только для Debian (сейчас ID=${ID:-?})"
CODENAME="${VERSION_CODENAME:-}"
[ -n "$CODENAME" ] || die "не удалось определить кодовое имя Debian"
SUITE="${CODENAME}-backports"
FILE="/etc/apt/sources.list.d/${SUITE}.list"
LINE="deb http://deb.debian.org/debian ${SUITE} main contrib non-free-firmware"

SUDO=()
if [ "$EUID" -ne 0 ]; then
    SUDO=(sudo)
fi

run() {
    if [ "$DRY" = 1 ]; then
        printf '+ %s\n' "$*"
        return 0
    fi
    printf '+ %s\n' "$*"
    "$@"
}

if [ "$REMOVE" = 1 ]; then
    if [ ! -e "$FILE" ]; then
        echo "Файл $FILE не найден — backports уже не подключены этим скриптом."
        exit 0
    fi
    echo "Отключаю ${SUITE}..."
    run "${SUDO[@]}" rm -f "$FILE"
    run "${SUDO[@]}" apt-get update
    echo "Готово: ${SUITE} отключены."
    exit 0
fi

if grep -rqsE "^(deb(-src)?[[:space:]].*[[:space:]]${SUITE}([[:space:]]|$)|Suites:.*${SUITE}([[:space:]]|$))" \
    /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null; then
    echo "${SUITE} уже подключены."
    exit 0
fi

if [ "$DRY" = 1 ]; then
    echo "DRY-RUN: будет создан $FILE:"
    echo "  $LINE"
    echo "+ apt-get update"
    echo "DRY-RUN: ничего не изменено."
    exit 0
fi

if [ "$EUID" -ne 0 ]; then
    sudo -v || die "не удалось получить права sudo"
fi

echo "${SUITE}: подключение..."
printf '%s\n' "$LINE" | "${SUDO[@]}" tee "$FILE" >/dev/null
echo "  создан: $FILE"
"${SUDO[@]}" apt-get update

echo "Готово: ${SUITE} подключены."
echo "Установка пакета из backports: sudo apt install -t ${SUITE} <пакет>"
