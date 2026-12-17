#!/usr/bin/env bash
#
# Freaky's Micro Homelab Setup
# Micro 2.0.14 compatible
#

set -eu

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/micro"
SYNTAX_DIR="$CONFIG_DIR/syntax"
COLOR_DIR="$CONFIG_DIR/colorschemes"
SETTINGS="$CONFIG_DIR/settings.json"
BACKUP_DIR="$CONFIG_DIR/backups/$(date +%Y%m%d-%H%M%S)"

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${CYAN}"
echo "======================================"
echo "   Freaky's Micro Homelab Setup"
echo "======================================"
echo -e "${NC}"

# Check dependencies
if ! command -v micro >/dev/null 2>&1; then
    echo "Error: Micro is not installed."
    exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: Python3 is required."
    exit 1
fi

echo "Micro version: $(micro --version)"

# Create directories
mkdir -p "$SYNTAX_DIR" "$COLOR_DIR"

# Backup existing customizations
backup_file() {
    if [ -f "$1" ]; then
        mkdir -p "$BACKUP_DIR"
        cp -p "$1" "$BACKUP_DIR/"
        echo -e "${YELLOW}Backup: $1${NC}"
    fi
}

backup_file "$SYNTAX_DIR/env.yaml"
backup_file "$SYNTAX_DIR/markdown.yaml"
backup_file "$COLOR_DIR/homelab.micro"
backup_file "$SETTINGS"

# ======================================
# ENV FILE SYNTAX
# ======================================

cat > "$SYNTAX_DIR/env.yaml" <<'EOF'
filetype: env

detect:
    filename: "\\.env($|\\.)"

rules:
    - comment: "(^|\\s)#.*$"
    - identifier: "\\b[A-Z_][A-Z0-9_]*\\b"
    - symbol: "="
    - constant.string: "\"[^\"]*\""
    - constant.string: "'[^']*'"
    - constant.bool: "\\b(true|false|yes|no)\\b"
    - constant.number: "\\b[0-9]+\\b"
EOF

echo -e "${GREEN}[OK] .env syntax installed${NC}"

# ======================================
# MARKDOWN / JEKYLL SYNTAX
# ======================================

cat > "$SYNTAX_DIR/markdown.yaml" <<'EOF'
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

    # Bash
    - default:
        start: "^```(bash|sh|shell)[[:space:]]*$"
        end: "^```[[:space:]]*$"
        rules:
            - include: "sh"

    # HTML
    - default:
        start: "^```html[[:space:]]*$"
        end: "^```[[:space:]]*$"
        rules:
            - include: "html"

    # CSS
    - default:
        start: "^```css[[:space:]]*$"
        end: "^```[[:space:]]*$"
        rules:
            - include: "css"

    # YAML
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
EOF

echo -e "${GREEN}[OK] Markdown/Jekyll syntax installed${NC}"

# ======================================
# HOMELAB COLORSCHEME
# ======================================

cat > "$COLOR_DIR/homelab.micro" <<'EOF'
# ======================================
# Freaky's Homelab Colorscheme
# ======================================

color-link default "#D4D4D4,#1E1E1E"

# Comments
color-link comment "#6A9955"

# Variables
color-link identifier "#4FC1FF"

# Strings
color-link constant.string "#CE9178"

# Numbers
color-link constant.number "#B5CEA8"

# Booleans
color-link constant.bool "#C586C0"

# Operators and symbols
color-link symbol "#DCDCAA"

# Headings
color-link special "#569CD6"

# Bold / statements
color-link statement "#DCDCAA,bold"

# Italic / preprocessor
color-link preproc "#C586C0"

# Links
color-link underlined "#4FC1FF,underline"

# Types
color-link type "#4EC9B0"

# Errors
color-link error "#F44747"
EOF

echo -e "${GREEN}[OK] Homelab colorscheme installed${NC}"

# ======================================
# SETTINGS
# ======================================

if [ -f "$SETTINGS" ]; then
    if python3 - "$SETTINGS" <<'PY'
import json
import sys

path = sys.argv[1]

try:
    with open(path, encoding="utf-8") as f:
        settings = json.load(f)

    settings["colorscheme"] = "homelab"

    with open(path, "w", encoding="utf-8") as f:
        json.dump(settings, f, indent=4)
        f.write("\n")

except Exception as e:
    print("Could not update settings:", e)
    sys.exit(1)
PY
    then
        echo -e "${GREEN}[OK] Default colorscheme configured${NC}"
    else
        echo -e "${YELLOW}Please configure colorscheme manually.${NC}"
    fi
else
    printf '{\n    "colorscheme": "homelab"\n}\n' > "$SETTINGS"
    echo -e "${GREEN}[OK] Micro settings created${NC}"
fi

# ======================================
# FINISH
# ======================================

echo ""
echo -e "${GREEN}======================================"
echo " Installation completed!"
echo "======================================${NC}"
echo ""
echo "Installed:"
echo "  - .env syntax highlighting"
echo "  - Markdown / Jekyll highlighting"
echo "  - Bash, HTML, CSS and YAML code blocks"
echo "  - Homelab dark colorscheme"
echo ""
echo "Backup directory:"
echo "  $BACKUP_DIR"
echo ""
echo "Restart Micro and try:"
echo ""
echo "  micro .env"
echo "  micro README.md"
echo ""
echo -e "${CYAN}Enjoy your Homelab editor!${NC}"

