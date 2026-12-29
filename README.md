# DOTFILES MACHINESLEGO

Универсальные пользовательские дотфайлы: оболочки, редакторы, терминалы и
прикладные конфиги без привязки к оконному менеджеру и без райса.
Подходят для любой Linux-системы (GNOME, KDE, XFCE, тайлинги) и переносимы
между дистрибутивами.

Конфиги BSPWM, Sway, Polybar, Rofi, Waybar, Wofi, Picom, Dunst, Mako,
Swaylock, XDG-порталов и скрипты райса живут отдельно — в архивированном
`~/Github/BSPWM-machineslego`.

`easyeffects` с пресетами (`config/easyeffects/output/`) — обязательный
общий конфиг, он в этом репозитории.

## Что внутри

| Путь | Что это |
|---|---|
| `config/<pkg>/` | конфиг приложения, симлинк `~/.config/<pkg>` |
| `config/GIMP/3.0/themes/TokyoNight/` | тема GIMP (симлинк только темы) |
| `local/bin/<cmd>` | пользовательские команды, симлинк `~/.local/bin/<cmd>` |
| `.bashrc`, `.vimrc`, `.Xresources` | домашние файлы |
| `scripts/link.sh` | линковка всего в `$HOME` |
| `scripts/update-icons.sh` | обновление иконки/ярлыка AI Danbooru Tagger и кэшей иконок (пункт 6 меню) |
| `scripts/unlink.sh` | снятие только своих симлинков |
| `scripts/install.sh` | установка пакетов для конфигов, Neovim, шрифта, Yazi и Tide (Debian 13) |
| `scripts/additional/install-tide.sh` | Fisher + Tide для Fish |
| `scripts/additional/install-yazi.sh` | Yazi и зависимости для его конфига |
| `scripts/additional/install-node.sh` | Node.js LTS + npm в `~/.npm-global` |
| `scripts/additional/install-npm.sh` | глобальные npm-пакеты (Prettier, OpenCode) |
| `scripts/additional/install-lamp.sh` | Apache + PHP + MariaDB + phpMyAdmin |
| `scripts/additional/install-laravel.sh` | PHP + Composer + Laravel |
| `scripts/additional/install-backports.sh` | подключение Debian backports (`trixie-backports`, deb822 `debian-backports.sources`) с пином `Pin-Priority: 50` — без автоматических обновлений оттуда |
| `scripts/uninstall-bspwm-sway.sh` | деинсталлятор BSPWM/Sway из `~/Github/BSPWM-machineslego` |
| `dotfiles-manager.sh` | интерактивное меню всех действий |

Команды в `local/bin`: `a2host`, `apt-fix`, `check-hardware`,
`danbooru` (AI Danbooru Tagger: `danbooru` — GUI, `danbooru check-updates` — проверка обновлений моделей, `danbooru install-desktop` / `update-icons` — ярлык/иконка и кэши, `danbooru help` — команды),
`github-pull` (подтянуть изменения во всех git-репозиториях `~/Github`),
`gnome-settings`, `lock-image`, `mount-nas`, `openrgb-i2c-fix`,
`sddm-avatar`, `sys-check`, `start-comfy`, `start-llm`, `wpctl-volume`,
`zapret`.

Состав: `bash`, `fish`, `nvim`, `vim`, `kitty`, `foot`, `yazi`, `btop`,
`cava`, `fastfetch`, `easyeffects`, GTK 3/4 (`settings.ini`) и тема GIMP.

## Установка

```bash
git clone <repo> ~/Github/dotfiles
~/Github/dotfiles/scripts/link.sh
```

Разлинковать: `~/Github/dotfiles/scripts/unlink.sh`.

Полная установка на Debian 13 (конфиги + пакеты + Neovim + шрифт + Yazi + Tide):

```bash
~/Github/dotfiles/scripts/install.sh
```

Или интерактивное меню: `~/Github/dotfiles/dotfiles-manager.sh` (установка,
линковка, допы: Tide, Yazi, npm, LAMP, Node.js, Laravel, бэкпорты Debian,
деинсталлятор райса).

Отдельные установщики:

```bash
./scripts/additional/install-tide.sh       # Fisher + Tide
./scripts/additional/install-yazi.sh       # Yazi и зависимости
./scripts/additional/install-node.sh       # Node.js LTS + ~/.npm-global
./scripts/additional/install-npm.sh        # Prettier и OpenCode
./scripts/additional/install-lamp.sh       # Apache + PHP + MariaDB + phpMyAdmin
./scripts/additional/install-laravel.sh    # PHP + Composer + Laravel
./scripts/additional/install-backports.sh  # Debian backports (trixie-backports)
```

Остальные прикладные установщики (Wine, zram, Cockpit, принтер,
`software.sh`) остались в архиве `BSPWM-machineslego`.

- Старые файлы при линковке уходят в `~/.dotfiles-backup-YYYYMMDD-HHMMSS`.
- `GIMP` — локальный профиль: линкуется только тема.
- Сгенерированное Fish/Tide (`fish_variables`, `functions/`, `completions/`)
  и `gtk-3.0/bookmarks` в git не попадают.
- Стабильный путь `~/.local/share/dotfiles` оставлен за
  `BSPWM-machineslego` (обои), этот репозиторий на него не претендует.

## Деинсталлятор райса

Если установлен `~/Github/BSPWM-machineslego` (BSPWM/Sway), снести райс и лишние
пакеты можно скриптом:

```bash
./scripts/uninstall-bspwm-sway.sh --dry-run   # показать план
./scripts/uninstall-bspwm-sway.sh             # с подтверждением
```

Он убирает сессии, симлинки райса, user-маски, кэш и `apt purge` лишних
пакетов (оконные менеджеры, панели, лаунчеры, композиторы, уведомления,
терминалы `alacritty`/`kitty`/`foot`, `Thunar`, `nsxiv`, `CopyQ`,
`pavucontrol`/«Громкость»). Зависимости GNOME/XFCE
защищены проверкой `apt-get -s purge`; сами эти дотфайлы и репозиторий
райса не удаляются.
