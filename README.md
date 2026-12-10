# 🖤 labwc-dotfiles

Минималистичная, сверхбыстрая конфигурация **labwc** (Wayland stacking compositor) в нейтрально-чёрной палитре без лишних эффектов и с минимальным инпут-лагом (VRR, `allowTearing`, `dropShadows=no`, flat-профиль мыши, zero-gap).

## ✨ Что входит в репозиторий

### Композитор и окружение (`config/labwc/`)
- **`rc.xml`** — горячие клавиши, `gap=0`, `adaptiveSync=yes`, `allowTearing=yes`, `cornerRadius=6`, `dropShadows=no`, шрифт `JetBrainsMono Nerd Font 10`, `flat`-профиль мыши (`pointerSpeed -0.2`), правила безрамочных окон для эмуляторов (`Ryujinx`, `citron`, `lichii`).
- **`themerc-override`** — единая нейтрально-чёрная тема (`#0e0e10` / `#09090b` / `#2e2e34` / `#e4e4e7`) без теней, с кастомным контекстным меню, `Alt+Tab` OSD и подсветкой снаппинга.
- **`autostart`** — статичные обои через `swaybg`, буфер обмена `wl-paste` + `cliphist` (текст и изображения), уведомления `swaync` и фоновый оверлей аннотаций `wayscriber --daemon`.
- **`environment`** — раскладка `us,ru` с переключением `Win+Space`, `GTK_THEME=adw-gtk3-dark`, `QT_QPA_PLATFORMTHEME=qt6ct`.

### Приложения, терминал и шелл (`config/`)
- **`alacritty/alacritty.toml`** — нейтрально-чёрный Alacritty (`#0a0a0b`, прозрачность `0.94`), `JetBrainsMono Nerd Font 14`, оболочка `/usr/bin/fish`, привычные `Ctrl+C` / `Ctrl+V`.
- **`fuzzel/fuzzel.ini`** — минималистичный лаунчер в цветах `themerc-override` (`#0a0a0bf2`, `border=#2e2e34ff`, `radius=6`).
- **`fish/` + `fastfetch/` + `waifufetch/`** — быстрый интерактивный prompt и вывод `waifu-fastfetch` из локального кэша (`~/.cache/waifufetch-pool`).
- **`btop/` / `cava/` / `vis/`** — конфиги системного монитора и аудио-визуализаторов.
- **`fontconfig/fonts.conf`** — субпиксельное сглаживание в стиле macOS (`hintslight`, `rgb`, `lcddefault`) и алиасы для `SF Pro` / `Inter` / `JetBrains Mono`.
- **`gtk-3.0/`, `gtk-4.0/`, `home/.gtkrc-2.0`, `xsettingsd/`** — тёмная тема `adw-gtk3-dark`, иконки `breeze`, курсор `breeze_cursors`, палитра `colors.css`.
- **`qt5ct/`, `qt6ct/`, `kdeglobals`, `darklyrc`, `dolphinrc`, `local/share/color-schemes/DarkShadow.colors`** — единая тёмная схема `DarkShadow` и иконки `WhiteSur-dark` для Qt5/Qt6/KDE.
- **`xdg-desktop-portal/`, `xdg-desktop-portal-wlr/`** — настроенный скринкаст и выбор файлов (`wlr` + `gtk`).
- **`environment.d/cursor.conf`** — `capitaine-cursors-light`, размер `24`.
- **`code-flags.conf`, `chrome-flags.conf`, `discord-flags.conf`** — Wayland/Ozone-флаги для Electron и Chromium.

### Скрипты (`bin/` → `~/.local/bin/`)
- **`clip-menu`** — меню истории буфера обмена (`cliphist` + `fuzzel --dmenu`, с пробросом изображений в `wl-copy` и `xclip`).
- **`drift-screenshot`** — скриншоты области/экрана/редактирования (`slurp` + `grim` + `swappy`/`satty` + `wl-copy` + `xclip` + `notify-send`).
- **`waifu-fastfetch`, `waifufetch`, `waifufetch-prefetch`, `chafa`** — быстрый запуск `fastfetch` с прекэшированными артами.

### Обои (`wallpapers/`)
- **`ddg_1777658321966109135.jpg`** — активные статичные обои (`1920x1080`).

---

## ⌨️ Горячие клавиши

| Сочетание | Действие |
| :--- | :--- |
| `Win + T` / `Win + Enter` | Открыть терминал (`alacritty`) |
| `Win + D` | Меню приложений (`fuzzel`) |
| `Win + V` | История буфера обмена (`clip-menu`) |
| `Win + R` | Переключить оверлей аннотаций (`wayscriber --daemon-toggle`) |
| `Win + Space` | Переключение раскладки (`us` / `ru`) |
| `Win + Q` / `Alt + F4` | Закрыть активное окно |
| `Alt + Tab` | Переключение между окнами |
| `Win + Left` / `Win + Right` | Прикрепить окно к левой / правой половине экрана |
| `Win + Up` / `Win + Down` | Развернуть / свернуть окно |
| `Win + F` | Полноэкранный режим |
| `Print` / `Win + Shift + S` | Скриншот выделенной области (`drift-screenshot area`) |
| `Shift/Ctrl/Win + Print` | Скриншот всего экрана (`drift-screenshot full`) |
| `Alt + Print` | Скриншот с редактированием (`drift-screenshot edit`) |
| `Win + ,` / `Win + .` / `Win + /` | Предыдущий / следующий трек / пауза (`playerctl`) |
| `Win + Esc` | Выход из `labwc` |

---

## 🚀 Установка

```bash
git clone git@github.com:Basba3/labwc-dotfiles.git
cd labwc-dotfiles
chmod +x install.sh
./install.sh
```

Установить только конфиги, скрипты и обои (без установки пакетов):

```bash
./install.sh --configs-only
```

> [!NOTE]
> Скрипт автоматически делает резервную копию существующих файлов в `~/.config-backup-labwc-<timestamp>` и подставляет текущий `$HOME` в конфиги `qt5ct`/`qt6ct` и путь к папке с обоями в `labwc/autostart`.
