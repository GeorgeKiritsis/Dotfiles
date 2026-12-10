<div align="center">

# Dotfiles

A keyboard-driven macOS setup in Gruvbox Dark.

![macOS](https://img.shields.io/badge/macOS-14%2B-282828?style=flat-square&logo=apple&logoColor=ebdbb2)
![Neovim](https://img.shields.io/badge/Neovim-lazy.nvim-282828?style=flat-square&logo=neovim&logoColor=b8bb26)
![Lua](https://img.shields.io/badge/Lua-SbarLua-282828?style=flat-square&logo=lua&logoColor=83a598)
![License](https://img.shields.io/badge/license-MIT-282828?style=flat-square)

<p>
<a href="#overview"><img src="assets/icons/overview.svg" width="16" height="16" align="center"> <b>Overview</b></a> &nbsp;·&nbsp;
<a href="#quick-start"><img src="assets/icons/quick-start.svg" width="16" height="16" align="center"> <b>Quick start</b></a> &nbsp;·&nbsp;
<a href="#configuration"><img src="assets/icons/configuration.svg" width="16" height="16" align="center"> <b>Configuration</b></a> &nbsp;·&nbsp;
<a href="#keybindings"><img src="assets/icons/keybindings.svg" width="16" height="16" align="center"> <b>Keybindings</b></a> &nbsp;·&nbsp;
<a href="#components"><img src="assets/icons/components.svg" width="16" height="16" align="center"> <b>Components</b></a> &nbsp;·&nbsp;
<a href="#credits"><img src="assets/icons/credits.svg" width="16" height="16" align="center"> <b>Credits</b></a> &nbsp;·&nbsp;
<a href="#license"><img src="assets/icons/license.svg" width="16" height="16" align="center"> <b>License</b></a>
</p>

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
| Shell | [fish](https://fishshell.com) | [`fish/`](fish) |
| File manager | [yazi](https://github.com/sxyazi/yazi) | [`yazi/`](yazi) |
| PDF viewer | [zathura](https://pwmt.org/projects/zathura/) | [`zathura/`](zathura) |
| System info | [fastfetch](https://github.com/fastfetch-cli/fastfetch) | [`fastfetch/`](fastfetch) |
| Monitors | [btop](https://github.com/aristocratos/btop), [htop](https://htop.dev) | [`btop/`](btop), [`htop/`](htop) |

- **Font:** [IosevkaTerm Nerd Font](https://www.nerdfonts.com/) in the terminal, bar and editor.
- **Colors:** [Gruvbox Dark](https://github.com/morhetz/gruvbox), one palette shared by every tool.
- **Wallpaper:** [`wallpaper/`](wallpaper).

## Quick start

**Requirements:** macOS 14 or later, [Homebrew](https://brew.sh), and the Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/GeorgeKiritsis/Dotfiles.git ~/Dotfiles
cd ~/Dotfiles
./install.sh --dry-run   # preview every change
./install.sh --deps      # install packages and link the configs
```

`install.sh` links each tool folder into `~/.config` on its own, so the rest of your `~/.config` stays untouched. If a config already exists, it is moved to `<name>.backup-<timestamp>` and never deleted. Running the script again is safe.

| Flag | Effect |
|---|---|
| `--deps` | Install the Homebrew formulae and casks (yabai, skhd, SketchyBar, borders, Neovim, tmux, fish, yazi, btop, fastfetch, kitty, fonts, Lua 5.4) |
| `--dry-run` | Print what would happen without changing anything |

The script also builds SbarLua and installs the tmux plugin manager if they are missing. Then start the services:

```bash
yabai --start-service
skhd --start-service
brew services start sketchybar
brew services start borders
```

Inside tmux, press `prefix` + `I` to install the plugins. Neovim installs its plugins on first launch.

> [!NOTE]
> SbarLua needs **Lua 5.4** (`lua@5.4`), because it does not work with Lua 5.5. zathura is optional and comes from a [third-party tap](https://github.com/homebrew-zathura/homebrew-zathura).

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

## Components

### Window management

- **yabai** ([`yabairc`](yabai/yabairc)) uses a BSP layout with 10px gaps and leaves room for the bar (`external_bar all:42:0`). System Settings, Calculator, Finder and some dev windows float.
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
- **fish:** a minimal shell config that loads Miniconda.

## Credits

- [SketchyBar](https://github.com/FelixKratz/SketchyBar), [SbarLua](https://github.com/FelixKratz/SbarLua) and [JankyBorders](https://github.com/FelixKratz/JankyBorders) by Felix Kratz. The bar layout and event providers are based on his [dotfiles](https://github.com/FelixKratz/dotfiles).
- [sketchybar-app-font](https://github.com/kvndrsslr/sketchybar-app-font) by kvndrsslr for the app icons.
- [Gruvbox](https://github.com/morhetz/gruvbox) by Pavel Pertsev, and [gruvbox.nvim](https://github.com/ellisonleao/gruvbox.nvim) by Ellison Leão.
- The Neovim layout and keymaps started from [josean-dev/dev-environment-files](https://github.com/josean-dev/dev-environment-files).
- The yazi theme is based on [gruvbox-dark.yazi](https://github.com/bennyyip/gruvbox-dark.yazi).
- [yabai](https://github.com/koekeishiya/yabai) and [skhd](https://github.com/koekeishiya/skhd) by koekeishiya.

## License

[MIT](LICENSE)
