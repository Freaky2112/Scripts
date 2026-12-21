# Freaky's Micro: Hacker Green Edition

Near-black and neon green Micro setup for Debian. Tested with Micro 2.0.14.

## Install

Run as your normal user. It asks before installing packages or editing `~/.bashrc`.

```bash
chmod +x install.sh uninstall.sh
./install.sh
```

## Includes

- `freaky-hacker` theme: green status bar, dark green cursor line
- YAML (Compose, Home Assistant tags), `.env` and Markdown/Jekyll highlighting
- `autoclose`, `comment`, `linter`, `status`, `diff`, `snippets`
- Linting through `yamllint` and `shellcheck`

## Colors

Micro 2.0.x needs true color enabled, in a terminal that supports it:

```bash
export MICRO_TRUECOLOR=1
```

## Backup and rollback

Each run saves `full-config.tar.gz` under `backups/` in your Micro config folder. To restore the files from before the first install:

```bash
./uninstall.sh
```
