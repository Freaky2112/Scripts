
#!/usr/bin/env bash

set -euo pipefail

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/micro"
SYNTAX_DIR="$CONFIG_DIR/syntax"
SYNTAX_FILE="$SYNTAX_DIR/markdown.yaml"

echo "======================================"
echo "   Freaky's Micro Markdown Mod"
echo "======================================"

# Check Micro installation
if ! command -v micro >/dev/null 2>&1; then
    echo "ERROR: Micro editor is not installed."
    exit 1
fi

# Uninstaller
if [[ "${1:-}" == "--uninstall" ]]; then
    if [[ -f "$SYNTAX_FILE" ]]; then
        rm "$SYNTAX_FILE"
        echo "Custom Markdown syntax removed."
        echo "Micro will use its built-in syntax again."
    else
        echo "No custom Markdown syntax found."
    fi
    exit 0
fi

echo "Micro version:"
micro --version

# Create directories
mkdir -p "$SYNTAX_DIR"

# Backup existing configuration
if [[ -f "$SYNTAX_FILE" ]]; then
    BACKUP="$SYNTAX_FILE.backup.$(date +%Y%m%d-%H%M%S)"
    cp "$SYNTAX_FILE" "$BACKUP"
    echo "Backup created: $BACKUP"
fi

# Install Markdown syntax
cat > "$SYNTAX_FILE" <<'YAML'
filetype: markdown

detect:
    filename: "\\.(md|mkd|mkdn|markdown)$"

rules:
    # Jekyll YAML Front Matter
    - preproc:
        start: "^---[[:space:]]*$"
        end: "^---[[:space:]]*$"
        rules:
            - include: "yaml"

    # Bash code blocks
    - default:
        start: "^```(bash|sh|shell)[[:space:]]*$"
        end: "^```[[:space:]]*$"
        rules:
            - include: "sh"

    # HTML code blocks
    - default:
        start: "^```html[[:space:]]*$"
        end: "^```[[:space:]]*$"
        rules:
            - include: "html"

    # CSS code blocks
    - default:
        start: "^```css[[:space:]]*$"
        end: "^```[[:space:]]*$"
        rules:
            - include: "css"

    # YAML code blocks
    - default:
        start: "^```(yaml|yml)[[:space:]]*$"
        end: "^```[[:space:]]*$"
        rules:
            - include: "yaml"

    # Markdown headings
    - special: "^#{1,6}.*"

    # Bold
    - statement: "\\*\\*[^*]+\\*\\*"

    # Italic
    - preproc: "\\*[^*]+\\*"

    # Strikethrough
    - error: "~~[^~]+~~"

    # Inline code
    - constant.string:
        start: "`"
        end: "`"
        rules: []

    # Links
    - underlined: "\\[[^]]+\\]\\([^)]+\\)"

    # URLs
    - underlined: "https?://[^ )>]+"

    # Lists
    - identifier: "^[[:space:]]*[*+-] "

    # Blockquotes
    - type: "^>.*"

    # Horizontal rules
    - special: "^(---+|===+|___+|\\*\\*\\*+)\\s*$"
YAML

echo
echo "Installation completed!"
echo "Syntax file: $SYNTAX_FILE"
echo
echo "Open a Markdown file:"
echo "  micro README.md"
echo
echo "Uninstall:"
echo "  $0 --uninstall"
echo
echo "======================================"
