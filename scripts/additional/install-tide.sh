#!/bin/bash
# ==========================================================
# install-tide.sh — Fisher + Tide для Fish
# ==========================================================
# Ставит плагин-менеджер Fisher и промпт Tide (v6).
# Запускать обычным пользователем, без sudo.
# Настроить промпт потом: tide configure
# ==========================================================

set -euo pipefail

if ! command -v fish >/dev/null 2>&1; then
    echo "Ошибка: fish не установлен. Поставь: sudo apt install fish" >&2
    exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
    echo "Ошибка: curl не установлен. Поставь: sudo apt install curl" >&2
    exit 1
fi

echo "=== Fisher ==="
fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher'

echo "=== Tide ==="
fish -c 'fisher install IlanCosman/tide@v6'

echo "Готово. Настроить промпт: tide configure"
