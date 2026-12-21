# ⚡ Freaky's Micro — Gruvbox Green Edition

A portable Micro editor setup for Debian and other Linux systems.

## What's included

- Gruvbox-inspired dark theme with green highlights: `freaky-gruvbox`
- Practical Micro settings for terminal/SSH editing
- Built-in plugins enabled: `autoclose`, `comment`, `ftoptions`, `linter`, `status`, `diff`
- Optional `snippets` plugin installation
- Custom `.env` syntax highlighting (`.env`, `.env.local`, `.env.production`, etc.)
- Custom Markdown highlighting for Markdown, Jekyll front matter, and fenced Bash, YAML, HTML and CSS blocks
- Timestamped backups of any files that the installer replaces
- Uninstaller that restores the previous files

## Requirements

- Micro 2.0.14 recommended (the setup is designed around the 2.0.x configuration and syntax format)
- Debian or another Linux distribution
- `python3` for JSON validation
- Network access only if you want the optional `snippets` plugin installed

The installer does not replace or upgrade your Micro binary.

## Install

Extract the archive, enter the folder, then run:

```bash
chmod +x install.sh uninstall.sh
./install.sh
```

Do **not** run the installer with `sudo`. It installs into your user's Micro configuration directory.

Default destination:

```text
~/.config/micro/
├── settings.json
├── colorschemes/
│   └── freaky-gruvbox.micro
└── syntax/
    ├── env.yaml
    └── markdown.yaml
```

The installer respects `MICRO_CONFIG_HOME` and `XDG_CONFIG_HOME`.

## Start using it

```bash
micro README.md
```

To reload configuration from inside Micro:

1. Press `Ctrl+E`
2. Type `reload`
3. Press Enter

To select the custom theme manually:

```text
set colorscheme freaky-gruvbox
```

To return to Micro's built-in Gruvbox theme:

```text
set colorscheme gruvbox
```

## Plugins

Micro ships with useful core plugins. This setup enables:

- `autoclose` — closes brackets and quotes
- `comment` — comment/uncomment selected code
- `ftoptions` — filetype-aware indentation defaults
- `linter` — lint integration
- `status` — enhanced status line and Git status integration
- `diff` — Git-aware diff gutter

The installer also attempts to install the community `snippets` plugin. If the plugin channel is unavailable, install it later from Micro:

```text
plugin install snippets
```

## Useful shortcuts

| Shortcut | Action |
|---|---|
| `Ctrl+S` | Save |
| `Ctrl+Q` | Quit |
| `Ctrl+F` | Find |
| `Ctrl+H` | Replace |
| `Ctrl+Z` | Undo |
| `Ctrl+G` | Help |
| `Ctrl+E` | Micro command prompt |

## Roll back

Run:

```bash
./uninstall.sh
```

The uninstaller restores the files that existed before installation, or removes the Freaky's Micro files if no previous copy existed. It does not remove the optional `snippets` plugin.

## Notes

- The custom theme uses RGB color values. For best results, use a terminal with true-color support and `TERM=xterm-256color`.
- YAML and Docker Compose files use two-space indentation. Micro's `ftoptions` plugin may apply language-specific indentation defaults, such as four spaces for Python.
- Existing user files are backed up before replacement. Review the timestamped backup under `~/.config/micro/backups/` if you need to recover anything manually.
