#!/bin/bash
# ==========================================================
# install-backports.sh — подключение Debian backports
# ==========================================================
# Добавляет официальный репозиторий <codename>-backports
# (для Debian 13 это trixie-backports) в формате deb822
# /etc/apt/sources.list.d/debian-backports.sources (как в
# документации backports.debian.org/Instructions) и обновляет
# индексы apt. Повторный запуск безопасен.
#
# Репозиторий подключается БЕЗ автоматических обновлений из него:
# в /etc/apt/preferences.d/<codename>-backports.pref стоит
# Pin-Priority: 50. Поэтому apt upgrade/dist-upgrade не тянет пакеты
# и обновления из backports; поставить что-то оттуда можно только
# явно (как в документации):
#   sudo apt install <пакет>/trixie-backports
#   sudo apt install -t trixie-backports <пакет>
# Первый вариант берёт из backports только сам пакет, второй — ещё
# и недостающие зависимости, если их нет в stable.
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
FILE="/etc/apt/sources.list.d/debian-backports.sources"
LEGACY_FILE="/etc/apt/sources.list.d/${SUITE}.list"
PREF="/etc/apt/preferences.d/${SUITE}.pref"
SOURCES_CONTENT="Types: deb deb-src
URIs: http://deb.debian.org/debian
Suites: ${SUITE}
Components: main
Enabled: yes
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg"
PREF_CONTENT="# Backports только для явной установки (apt install -t ${SUITE} <пакет>)
# Без этого apt upgrade подтягивает из backports более новые версии.
Package: *
Pin: release n=${SUITE}
Pin-Priority: 50"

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

write_file() {
    local path="$1" content="$2"
    if [ "$DRY" = 1 ]; then
        echo "DRY-RUN: был бы создан $path:"
        printf '%s\n' "$content" | sed 's/^/  /'
        return 0
    fi
    printf '%s\n' "$content" | "${SUDO[@]}" tee "$path" >/dev/null
    echo "  создан: $path"
}

if [ "$REMOVE" = 1 ]; then
    if [ ! -e "$FILE" ] && [ ! -e "$LEGACY_FILE" ] && [ ! -e "$PREF" ]; then
        echo "Файлы ${SUITE} не найдены — backports уже не подключены этим скриптом."
        exit 0
    fi
    echo "Отключаю ${SUITE}..."
    run "${SUDO[@]}" rm -f "$FILE" "$LEGACY_FILE" "$PREF"
    run "${SUDO[@]}" apt-get update
    echo "Готово: ${SUITE} отключены."
    exit 0
fi

suite_configured=0
if grep -rqsE "^(deb(-src)?[[:space:]].*[[:space:]]${SUITE}([[:space:]]|$)|Suites:.*${SUITE}([[:space:]]|$))" \
    /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null; then
    suite_configured=1
fi
need_list=0
[ "$suite_configured" = 0 ] && need_list=1
need_pref=0
[ -f "$PREF" ] || need_pref=1

if [ "$need_list" = 0 ] && [ "$need_pref" = 0 ]; then
    echo "${SUITE} уже подключены (с пиннингом ${PREF})."
    exit 0
fi

if [ "$DRY" = 1 ]; then
    echo "DRY-RUN: подключение ${SUITE}"
    [ "$need_list" = 1 ] && write_file "$FILE" "$SOURCES_CONTENT"
    [ "$need_pref" = 1 ] && write_file "$PREF" "$PREF_CONTENT"
    echo "+ apt-get update"
    echo "DRY-RUN: ничего не изменено."
    exit 0
fi

if [ "$EUID" -ne 0 ]; then
    sudo -v || die "не удалось получить права sudo"
fi

echo "${SUITE}: подключение..."
if [ "$need_list" = 1 ]; then
    write_file "$FILE" "$SOURCES_CONTENT"
else
    echo "  репозиторий уже настроен другим файлом — оставляю как есть"
fi
if [ "$need_pref" = 1 ]; then
    write_file "$PREF" "$PREF_CONTENT"
fi
"${SUDO[@]}" apt-get update

echo "Готово: ${SUITE} подключены с Pin-Priority: 50."
echo "Автоматических обновлений из backports не будет."
echo "Установка пакета явно: sudo apt install <пакет>/${SUITE}"
echo "  или (с зависимостями из backports): sudo apt install -t ${SUITE} <пакет>"
