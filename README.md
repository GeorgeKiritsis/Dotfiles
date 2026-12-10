<div align="center">

# Dotfiles

A keyboard-driven macOS setup in Gruvbox Dark.

![macOS](https://img.shields.io/badge/macOS-14%2B-282828?style=flat-square&logo=apple&logoColor=ebdbb2)
![Neovim](https://img.shields.io/badge/Neovim-lazy.nvim-282828?style=flat-square&logo=neovim&logoColor=b8bb26)
![Lua](https://img.shields.io/badge/Lua-SbarLua-282828?style=flat-square&logo=lua&logoColor=83a598)
![License](https://img.shields.io/badge/license-MIT-282828?style=flat-square)
![Last commit](https://img.shields.io/github/last-commit/GeorgeKiritsis/Dotfiles?style=flat-square&color=282828&logo=git&logoColor=fe8019)
![Stars](https://img.shields.io/github/stars/GeorgeKiritsis/Dotfiles?style=flat-square&color=282828&logo=github&logoColor=fabd2f)

**[Overview](#overview)** · **[Quick start](#quick-start)** · **[Configuration](#configuration)** · **[Keybindings](#keybindings)** · **[Components](#components)** · **[Palette](#palette)** · **[Troubleshooting](#troubleshooting)** · **[Credits](#credits)** · **[License](#license)**

### Terminal and fastfetch

<img src="screenshots/fastfetch.png" alt="Floating kitty window running fastfetch over the wallpaper" width="100%">

### Neovim and tmux

<img src="screenshots/neovim.png" alt="Neovim dashboard and a Lua config split in tmux" width="100%">

### LaTeX in Scribe

<img src="screenshots/scribe.png" alt="Scribe editing a LaTeX paper with the compiled PDF beside it" width="100%">

</div>

## Overview

| Component | Tool | Config |
|---|---|---|
| Window manager | [yabai](https://github.com/koekeishiya/yabai) | [`yabai/`](yabai) |
| Hotkey daemon | [skhd](https://github.com/koekeishiya/skhd) | [`skhd/`](skhd) |
| Window borders | [JankyBorders](https://github.com/FelixKratz/JankyBorders) | [`borders/`](borders) |
| Status bar | [SketchyBar](https://github.com/FelixKratz/SketchyBar) + [SbarLua](https://github.com/FelixKratz/SbarLua) | [`sketchybar/`](sketchybar) |
| Editor | [Neovim](https://neovim.io) + [lazy.nvim](https://github.com/folke/lazy.nvim) | [`nvim/`](nvim) |
| Terminal | [kitty](https://sw.kovidgoyal.net/kitty/) | [`kitty/`](kitty) |
| Multiplexer | [tmux](https://github.com/tmux/tmux) | [`tmux/`](tmux) |
| Shell | [zsh](https://www.zsh.org) + [Oh My Zsh](https://ohmyz.sh) + [Powerlevel10k](https://github.com/romkatv/powerlevel10k) | [`zsh/`](zsh) |
| Alternative shell | [fish](https://fishshell.com) | [`fish/`](fish) |
| File manager | [yazi](https://github.com/sxyazi/yazi) | [`yazi/`](yazi) |
| PDF viewer | [zathura](https://pwmt.org/projects/zathura/) | [`zathura/`](zathura) |
| System info | [fastfetch](https://github.com/fastfetch-cli/fastfetch) | [`fastfetch/`](fastfetch) |
| LaTeX editor | [Scribe](https://github.com/GeorgeKiritsis/Scribe), my own editor | none |
| Monitors | [btop](https://github.com/aristocratos/btop), [htop](https://htop.dev) | [`btop/`](btop), [`htop/`](htop) |

- **Font:** [IosevkaTerm Nerd Font](https://www.nerdfonts.com/) in the terminal, bar and editor.
- **Colors:** [Gruvbox Dark](https://github.com/morhetz/gruvbox), one palette shared by every tool.
- **Wallpaper:** [`gruvbox-binary.png`](wallpaper/gruvbox-binary.png), as in the screenshots, and [`Porsche_Wallpaper_Gruvbox.png`](wallpaper/Porsche_Wallpaper_Gruvbox.png).

<div align="right"><a href="#dotfiles">Back to top ↑</a></div>

## Quick start

**Requirements:** macOS 14 or later, [Homebrew](https://brew.sh), and the Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/GeorgeKiritsis/Dotfiles.git ~/Dotfiles
cd ~/Dotfiles
./install.sh --dry-run   # preview every change
./install.sh --deps      # install packages and link the configs
```

`install.sh` links each tool folder into `~/.config` on its own, so the rest of your `~/.config` stays untouched. It also links [`zsh/zshrc`](zsh/zshrc) to `~/.zshrc` and [`zsh/p10k.zsh`](zsh/p10k.zsh) to `~/.p10k.zsh`. If a config already exists, it is moved to `<name>.backup-<timestamp>` and never deleted. Running the script again is safe.

| Flag | Effect |
|---|---|
| `--deps` | Install the Homebrew formulae and casks (yabai, skhd, SketchyBar, borders, Neovim, tmux, fish, yazi, btop, fastfetch, kitty, bat, fzf, fonts, Lua 5.4) |
| `--uninstall` | Remove the links and restore your backups |
| `--dry-run` | Print what would happen without changing anything |

The script also builds SbarLua and installs the tmux plugin manager, Oh My Zsh, Powerlevel10k, zsh-autosuggestions and zsh-syntax-highlighting if they are missing. Then start the services:

```bash
yabai --start-service
skhd --start-service
brew services start sketchybar
brew services start borders
```

Inside tmux, press `prefix` + `I` to install the plugins. Neovim installs its plugins on first launch.

> [!NOTE]
> SbarLua needs **Lua 5.4** (`lua@5.4`), because it does not work with Lua 5.5. zathura is optional and comes from a [third-party tap](https://github.com/homebrew-zathura/homebrew-zathura).

> [!TIP]
> Put anything specific to your machine (conda, SDKs, extra `PATH` entries) in `~/.zshrc.local`. The repo's `.zshrc` loads it last, and it stays out of git.

### Uninstall

```bash
./install.sh --uninstall --dry-run   # preview
./install.sh --uninstall
```

This removes only the links that point into the repo and moves the newest `.backup-<timestamp>` of each config back into place. Packages installed with `--deps` stay installed; remove them with `brew uninstall` if you want.

<div align="right"><a href="#dotfiles">Back to top ↑</a></div>

## Configuration

### Weather location

The weather widget uses [wttr.in](https://wttr.in) and needs no API key. By default it finds your location from your IP. To set a location, the widget checks these in order:

1. The `WEATHER_LOCATION` environment variable, e.g. `Athens,Greece`.
2. The file `~/.config/sketchybar/weather_location`, which holds one line with the location. The file is git-ignored.

SketchyBar runs as a launchd service, which does not read your shell's environment, so the file is the simplest choice:

```bash
echo "Athens,Greece" > ~/.config/sketchybar/weather_location
sketchybar --reload
```

To use the environment variable with the service, set it for launchd and restart the service. A variable set this way is cleared on reboot.

```bash
launchctl setenv WEATHER_LOCATION "Athens,Greece"
brew services restart sketchybar
```

<div align="right"><a href="#dotfiles">Back to top ↑</a></div>

## Keybindings

### Windows (skhd)

| Keys | Action |
|---|---|
| `cmd` + `h` `j` `k` `l` | Focus window left / down / up / right |
| `shift` + `cmd` + `h` `j` `k` `l` | Swap window |
| `ctrl` + `cmd` + `h` `j` `k` `l` | Warp window |
| `shift` + `cmd` + `1`–`7` | Send window to space and follow |
| `shift` + `cmd` + `p` / `n` | Send window to previous / next space |
| `shift` + `cmd` + `m` | Toggle zoom fullscreen |
| `shift` + `cmd` + `t` | Toggle floating, centered |
| `shift` + `cmd` + `e` | Balance space |
| `shift` + `cmd` + `r` | Rotate layout 270° |
| `shift` + `cmd` + `x` / `y` | Mirror layout on x / y axis |
| `cmd` + `x` | Close window |
| `ctrl` + `cmd` + `s` / `q` / `r` | Start / stop / restart yabai |
| `alt` + left / right drag | Move / resize window |

### tmux

The prefix is `ctrl` + `t`.

| Keys | Action |
|---|---|
| `prefix` + `v` | Split left / right |
| `prefix` + `h` | Split top / bottom |
| `ctrl` + `h` `j` `k` `l` | Move between tmux panes and Neovim splits |
| `prefix` + `I` | Install plugins (TPM) |

### kitty

| Keys | Action |
|---|---|
| `ctrl` + `shift` + `a`, then `l` / `m` | Less / more background opacity |
| `ctrl` + `shift` + `a`, then `1` / `d` | Fully opaque / back to the default |

### Neovim

The leader key is `space`.

| Keys | Action |
|---|---|
| `<leader>ff` / `fr` | Find files / recent files |
| `<leader>fs` / `fc` | Live grep / grep word under cursor |
| `<leader>ft` | Find TODOs |
| `<leader>ee` / `ef` | Toggle file tree / reveal current file |
| `<leader>sv` / `sh` | Split vertically / horizontally |
| `<leader>se` / `sx` / `sm` | Equalize / close / maximize split |
| `<leader>tt` | Toggle terminal |
| `<leader>tn` / `tp` / `tx` | Next / previous / close tab |
| `<leader>lg` | LazyGit |
| `<leader>u` | Undo tree |
| `<leader>xx` | Diagnostics list (Trouble) |
| `<leader>wr` / `ws` | Restore / save session |
| `gd` / `gR` / `gi` | Definition / references / implementations |
| `K` | Hover documentation |
| `<leader>ca` / `rn` | Code action / rename |
| `[d` / `]d` | Previous / next diagnostic |
| `<leader>ji` / `jl` / `jv` | Molten: init kernel / run line / run selection |

<div align="right"><a href="#dotfiles">Back to top ↑</a></div>

## Components

### Window management

- **yabai** ([`yabairc`](yabai/yabairc)) uses a BSP layout with 10px gaps and leaves room for the bar (`external_bar all:42:0`). System Settings, Calculator, Finder and some dev windows float. The zathura opacity rule only works when yabai's [scripting addition](https://github.com/koekeishiya/yabai/wiki/Installing-yabai-(latest-release)) is loaded, which needs SIP partly disabled; otherwise yabai ignores it.
- **[`yabai/bin/`](yabai/bin)** has helpers that move windows across spaces on recent macOS versions without disabling SIP.
- **borders** ([`bordersrc`](borders/bordersrc)) draws a rounded 2px border: yellow on the focused window, grey on the others.

### Status bar

SketchyBar is configured in Lua with SbarLua. Small C and Swift event providers in [`helpers/`](sketchybar/helpers) feed it live data and build automatically when the bar starts.

| Widget | Shows |
|---|---|
| Spaces | Each space with icons of its open apps |
| Front app and menus | Active app name and its clickable menu bar items |
| Media | Current track; popup with playback controls |
| Weather | Condition and temperature; popup with feels-like, humidity, wind, sunrise and sunset, and the next 12 hours |
| Network | Upload and download in bits/s; popup with SSID, IP and router |
| CPU | Load graph whose color changes with load |
| Volume | Level; popup with a slider and output device |
| Battery and peripherals | Mac battery, plus Bluetooth and Logitech device batteries |
| Calendar | Date and time |

### Editor

Neovim with lazy.nvim and one file per plugin in [`nvim/lua/kir/plugins/`](nvim/lua/kir/plugins).

| Area | Plugins |
|---|---|
| UI | gruvbox.nvim, alpha, lualine, dressing, which-key, todo-comments |
| Navigation | telescope, nvim-tree, vim-tmux-navigator, vim-maximizer, undotree |
| Editing | nvim-cmp, autopairs, Comment, surround, substitute |
| Language | treesitter, lspconfig + mason, conform, nvim-lint, trouble |
| Tooling | nvim-dap, molten (Jupyter), vimtex, markdown-preview, toggleterm, lazygit, auto-session |

Language servers: TypeScript, HTML, CSS, Lua, C/C++ (clangd), Java, Kotlin, Rust, Python, GLSL, LaTeX and Autotools. Files are formatted on a manual `:w`; auto-saves are not reformatted.

### Terminal

- **kitty:** IosevkaTerm Nerd Font at 15pt with a hidden titlebar and a powerline tab bar.
- **tmux:** a Gruvbox status line ([`gruvbox-islands.conf`](tmux/gruvbox-islands.conf)) that matches the bar.
- **zsh:** Oh My Zsh with Powerlevel10k, autosuggestions, syntax highlighting, and aliases for `bat`, `fzf` and `colorls` when they are installed.
- **fish:** a minimal alternative config that loads Miniconda.

<div align="right"><a href="#dotfiles">Back to top ↑</a></div>

## Palette

Every tool uses the same [Gruvbox Dark](https://github.com/morhetz/gruvbox) colors.

| Color | Name | Used for |
|---|---|---|
| ![#282828](https://img.shields.io/badge/%23282828-282828?style=flat-square) | Background | Terminal, bar and editor background |
| ![#3c3836](https://img.shields.io/badge/%233c3836-3c3836?style=flat-square) | Background 1 | Bar pills and inactive window borders |
| ![#ebdbb2](https://img.shields.io/badge/%23ebdbb2-ebdbb2?style=flat-square) | Foreground | Text |
| ![#928374](https://img.shields.io/badge/%23928374-928374?style=flat-square) | Gray | Separators and muted text |
| ![#fabd2f](https://img.shields.io/badge/%23fabd2f-fabd2f?style=flat-square) | Yellow | Focused window border, active space and tmux window |
| ![#fe8019](https://img.shields.io/badge/%23fe8019-fe8019?style=flat-square) | Orange | Accent |
| ![#fb4934](https://img.shields.io/badge/%23fb4934-fb4934?style=flat-square) | Red | Accent and errors |
| ![#b8bb26](https://img.shields.io/badge/%23b8bb26-b8bb26?style=flat-square) | Green | Accent |
| ![#83a598](https://img.shields.io/badge/%2383a598-83a598?style=flat-square) | Blue | Accent |
| ![#d3869b](https://img.shields.io/badge/%23d3869b-d3869b?style=flat-square) | Purple | Accent |
| ![#8ec07c](https://img.shields.io/badge/%238ec07c-8ec07c?style=flat-square) | Aqua | Accent |

<div align="right"><a href="#dotfiles">Back to top ↑</a></div>

## Troubleshooting

**yabai or skhd does nothing.** Open System Settings › Privacy & Security › Accessibility, turn on yabai and skhd, then run `yabai --restart-service` and `skhd --restart-service`.

**The bar shows boxes instead of app icons.** The app font is missing. Run `brew install --cask font-sketchybar-app-font`, then `sketchybar --reload`.

**The prompt or the bar shows broken glyphs.** Use a Nerd Font. The kitty config already sets IosevkaTerm Nerd Font; other terminals need it set by hand.

**SketchyBar fails with a Lua error.** SbarLua needs Lua 5.4. Run `brew install lua@5.4`, delete `~/.local/share/sketchybar_lua`, and run `./install.sh` again to rebuild it.

**The weather widget is empty.** Set your location, see [Weather location](#weather-location).

**Window opacity rules do nothing.** They need yabai's scripting addition, see [Window management](#window-management). For kitty, use its own [opacity keys](#kitty) instead.

<div align="right"><a href="#dotfiles">Back to top ↑</a></div>

## Credits

- [SketchyBar](https://github.com/FelixKratz/SketchyBar), [SbarLua](https://github.com/FelixKratz/SbarLua) and [JankyBorders](https://github.com/FelixKratz/JankyBorders) by Felix Kratz. The bar layout and event providers are based on his [dotfiles](https://github.com/FelixKratz/dotfiles).
- [sketchybar-app-font](https://github.com/kvndrsslr/sketchybar-app-font) by kvndrsslr for the app icons.
- [Gruvbox](https://github.com/morhetz/gruvbox) by Pavel Pertsev, and [gruvbox.nvim](https://github.com/ellisonleao/gruvbox.nvim) by Ellison Leão.
- The Neovim layout and keymaps started from [josean-dev/dev-environment-files](https://github.com/josean-dev/dev-environment-files).
- The yazi theme is based on [gruvbox-dark.yazi](https://github.com/bennyyip/gruvbox-dark.yazi).
- [yabai](https://github.com/koekeishiya/yabai) and [skhd](https://github.com/koekeishiya/skhd) by koekeishiya.

<div align="right"><a href="#dotfiles">Back to top ↑</a></div>

## License

[MIT](LICENSE)
