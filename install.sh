#!/usr/bin/env bash
# ==============================================================================
# Labwc Minimal Neutral-Black Dotfiles Installer (Arch Linux / CachyOS)
# ==============================================================================
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-labwc-$(date +%Y%m%d-%H%M%S)"
INSTALL_PKGS=true

for arg in "$@"; do
    case "$arg" in
        --no-pkgs|--configs-only)
            INSTALL_PKGS=false
            ;;
        -h|--help)
            cat << 'EOF'
Использование: ./install.sh [опции]

Опции:
  --no-pkgs, --configs-only   Установить только конфиги, скрипты и обои без pacman/AUR
  -h, --help                  Показать справку
EOF
            exit 0
            ;;
        *)
            echo "Неизвестный аргумент: $arg" >&2
            exit 1
            ;;
    esac
done

log()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[ok]\033[0m %s\n' "$*"; }

backup_target() {
    local target="$1"
    if [[ -e "$target" || -L "$target" ]]; then
        local rel="${target#"$HOME"/}"
        mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        cp -a "$target" "$BACKUP_DIR/$rel"
    fi
}

install_packages() {
    local repo_pkgs=(
        labwc
        alacritty
        fuzzel
        fish
        swaybg
        swaync
        cliphist
        wl-clipboard
        xclip
        grim
        slurp
        swappy
        playerctl
        brightnessctl
        qt5ct
        qt6ct
        adw-gtk-theme
        breeze
        breeze-icons
        breeze-cursors
        xdg-desktop-portal
        xdg-desktop-portal-gtk
        xdg-desktop-portal-wlr
        ttf-jetbrains-mono-nerd
        inter-font
        fastfetch
        chafa
        jq
        python-pillow
        btop
        cava
    )

    local aur_pkgs=(
        wayscriber-bin
        whitesur-icon-theme
        capitaine-cursors
        waifufetch
    )

    if command -v pacman >/dev/null 2>&1; then
        log "Установка системных пакетов через pacman..."
        sudo pacman -S --needed --noconfirm "${repo_pkgs[@]}" || warn "Некоторые пакеты pacman не установились"
    else
        warn "pacman не найден; пропуск установки системных пакетов."
        return 0
    fi

    if command -v paru >/dev/null 2>&1; then
        log "Установка AUR-пакетов через paru..."
        paru -S --needed --noconfirm "${aur_pkgs[@]}" || warn "Некоторые AUR-пакеты не установились"
    elif command -v yay >/dev/null 2>&1; then
        log "Установка AUR-пакетов через yay..."
        yay -S --needed --noconfirm "${aur_pkgs[@]}" || warn "Некоторые AUR-пакеты не установились"
    else
        warn "paru/yay не найден. Установите вручную из AUR: ${aur_pkgs[*]}"
    fi
}

install_configs() {
    log "Резервное копирование существующих конфигов в $BACKUP_DIR (если присутствуют)..."
    mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share/color-schemes"

    while IFS= read -r -d '' src_file; do
        local rel="${src_file#"$REPO_DIR/config/"}"
        local dst="$HOME/.config/$rel"
        backup_target "$dst"
        mkdir -p "$(dirname "$dst")"
        if [[ "$rel" == "qt5ct/qt5ct.conf" || "$rel" == "qt6ct/qt6ct.conf" ]]; then
            sed "s|__HOME__|${HOME}|g" "$src_file" > "$dst"
        else
            cp -a "$src_file" "$dst"
        fi
    done < <(find "$REPO_DIR/config" -type f -print0)

    # ~/.gtkrc-2.0
    if [[ -f "$REPO_DIR/home/.gtkrc-2.0" ]]; then
        backup_target "$HOME/.gtkrc-2.0"
        cp -a "$REPO_DIR/home/.gtkrc-2.0" "$HOME/.gtkrc-2.0"
    fi

    # ~/.local/share/color-schemes
    while IFS= read -r -d '' src_file; do
        local rel="${src_file#"$REPO_DIR/local/"}"
        local dst="$HOME/.local/$rel"
        backup_target "$dst"
        mkdir -p "$(dirname "$dst")"
        cp -a "$src_file" "$dst"
    done < <(find "$REPO_DIR/local" -type f -print0)

    # ~/.local/bin
    while IFS= read -r -d '' src_file; do
        local name
        name="$(basename "$src_file")"
        local dst="$HOME/.local/bin/$name"
        backup_target "$dst"
        cp -a "$src_file" "$dst"
        chmod +x "$dst"
    done < <(find "$REPO_DIR/bin" -maxdepth 1 -type f -print0)

    chmod +x "$HOME/.config/labwc/autostart"
}

install_wallpapers() {
    local pictures_dir
    pictures_dir="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")"
    local wall_dir="$pictures_dir/Wallpapers"
    mkdir -p "$wall_dir"

    log "Копирование обоев в $wall_dir..."
    cp -a "$REPO_DIR/wallpapers/." "$wall_dir/"

    # Если локаль не русская и путь отличается от $HOME/Изображения/Wallpapers,
    # адаптируем путь в autostart под текущий xdg-user-dir PICTURES
    local default_wall_dir="$HOME/Изображения/Wallpapers"
    if [[ "$wall_dir" != "$default_wall_dir" && -f "$HOME/.config/labwc/autostart" ]]; then
        sed -i "s|\$HOME/Изображения/Wallpapers|${wall_dir}|g" "$HOME/.config/labwc/autostart"
    fi
}

main() {
    if [[ "$INSTALL_PKGS" == true ]]; then
        install_packages
    else
        log "Режим --no-pkgs: установка только конфигов и обоев."
    fi

    install_configs
    install_wallpapers

    if command -v fc-cache >/dev/null 2>&1; then
        fc-cache -f >/dev/null 2>&1 || true
    fi

    if [[ ! -d "$BACKUP_DIR" ]] || [[ -z "$(ls -A "$BACKUP_DIR" 2>/dev/null)" ]]; then
        rmdir "$BACKUP_DIR" 2>/dev/null || true
    else
        ok "Бэкап старых конфигов сохранён в: $BACKUP_DIR"
    fi

    ok "Установка labwc-dotfiles завершена!"
    echo "Запустите сессию labwc через SDDM/дисплейный менеджер или из TTY командой: labwc"
}

main "$@"
