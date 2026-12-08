# Ghostty Config

## Quick Start

```sh
# via unified installer
curl -fsSL https://raw.githubusercontent.com/SiyangShao/dotfiles/main/install.sh | bash -s -- ghostty

# or from a local clone
bash install.sh ghostty
```

This will symlink config files to `~/.config/ghostty/`.

> **Note:** Existing files are not overwritten.

## Usage

- `open -na Ghostty` — local session (zellij)
- `open -na Ghostty --args --config-file=$HOME/.config/ghostty/arch` — remote z14 session

Built-in keybinds are cleared (tabs/splits handled by zellij); only copy/paste,
quit, font size, reload and Shift+Enter are kept.

## Structure

```
ghostty/
├── config              # Main config (local session)
├── arch                # Override for z14 remote session (only `command`)
├── tokyo-night-storm   # Colorscheme
├── init.sh             # Setup script
└── README.md
```
