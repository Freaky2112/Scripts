usr/bin/env bash
#
# Freaky's Debian Server Toolkit Installer
# Installs practical development, networking, homelab and administration tools.
#
# Usage:
#   chmod +x installer.sh
#   ./installer.sh
#
# Optional non-interactive examples:
#   sudo ./installer.sh --all
#   sudo ./installer.sh --base --dev --network --admin
#   sudo ./installer.sh --docker --ansible
#
set -Eeuo pipefail

SCRIPT_NAME="${0##*/}"
LOG_FILE="/var/log/installer.log"
DRY_RUN=0
ASSUME_YES=0
SELECTED=()

RED=$'\033[0;31m'
GREEN=$'\033[0;32m'
YELLOW=$'\033[0;33m'
BLUE=$'\033[0;34m'
BOLD=$'\033[1m'
RESET=$'\033[0m'

info()    { printf '%s[INFO]%s %s\n' "$BLUE" "$RESET" "$*"; }
success() { printf '%s[ OK ]%s %s\n' "$GREEN" "$RESET" "$*"; }
warn()    { printf '%s[WARN]%s %s\n' "$YELLOW" "$RESET" "$*"; }
error()   { printf '%s[ERR ]%s %s\n' "$RED" "$RESET" "$*" >&2; }
die()     { error "$*"; exit 1; }

usage() {
  cat <<EOF
$SCRIPT_NAME - Freaky's Debian Server Toolkit Installer

Usage:
  ./$SCRIPT_NAME [options]

Options:
  --base       Essential command-line utilities
  --dev        Development tools
  --network    Networking and troubleshooting tools
  --admin      System administration and storage tools
  --security   Security and audit utilities
  --docker     Install Docker Engine from Docker's official Debian repository
  --ansible    Install Ansible from Debian repositories
  --all        Install all groups (including Docker and Ansible)
  --dry-run    Show planned APT packages without installing
  -y, --yes    Do not ask for confirmation
  -h, --help   Show this help

With no options, an interactive menu is displayed.
EOF
}

log() {
  if [[ -w "$(dirname "$LOG_FILE")" ]]; then
    printf '[%s] %s\n' "$(date '+%F %T')" "$*" >> "$LOG_FILE" 2>/dev/null || true
  fi
}

on_error() {
  local line="$1"
  error "Installer stopped near line $line. Check the output above."
  log "ERROR at line $line"
}
trap 'on_error "$LINENO"' ERR

require_debian() {
  [[ -r /etc/os-release ]] || die "Cannot identify this operating system."
  # shellcheck disable=SC1091
  . /etc/os-release
  [[ "${ID:-}" == "debian" ]] || die "This installer targets Debian. Detected: ${PRETTY_NAME:-unknown}."
  [[ "${VERSION_CODENAME:-}" != "" ]] || die "Could not determine Debian codename."
}

require_root() {
  if [[ "$EUID" -ne 0 ]]; then
    die "Run with sudo: sudo ./$SCRIPT_NAME"
  fi
}

run_cmd() {
  if (( DRY_RUN )); then
    printf 'DRY-RUN:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

BASE_PACKAGES=(
  ca-certificates
  curl
  wget
  gnupg
  git
  rsync
  unzip
  zip
  xz-utils
  build-essential
  make gcc g++
  sudo
  bash-completion
  command-not-found
  less
  man-db manpages
  nano
  micro
  neovim
  vim-tiny
  tmux
  screen
  htop
  btop
  fastfetch
  tree
  ncdu
  jq yq
  file
  lsof
  psmisc
  bash-completion
)

DEV_PACKAGES=(
  python3 python3-pip python3-venv pipx
  python3-dev
  shellcheck
  nodejs npm
  default-jdk
  pkg-config
)

NETWORK_PACKAGES=(
  iproute2
  iputils-ping
  dnsutils
  net-tools
  ethtool
  nmap
  mtr-tiny
  traceroute
  tcpdump
  tshark
  iperf3
  socat
  netcat-openbsd
  openssh-client openssh-server
  whois
  curl
  wget
)

ADMIN_PACKAGES=(
  smartmontools
  nvme-cli
  parted gdisk
  lvm2
  mdadm
  acl
  attr
  chrony
  logrotate
  rsyslog
  lm-sensors
  needrestart
  unattended-upgrades
  apt-transport-https
)

SECURITY_PACKAGES=(
  ufw
  fail2ban
  lynis
  auditd
  audispd-plugins
  apparmor apparmor-utils
)

APT_UPDATED=0
apt_update_once() {
  if (( ! APT_UPDATED )); then
    info "Refreshing APT package indexes..."
    run_cmd apt-get update
    APT_UPDATED=1
  fi
}

install_packages() {
  local group="$1"; shift
  local -a packages=("$@")
  info "Installing ${group} packages..."
  apt_update_once
  run_cmd env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${packages[@]}"
  success "${group} package installation finished."
  log "Installed group: $group"
}

install_docker() {
  info "Setting up Docker's official Debian APT repository..."
  apt_update_once
  run_cmd apt-get install -y ca-certificates curl
  if (( ! DRY_RUN )); then
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
    chmod a+r /etc/apt/keyrings/docker.asc
    # shellcheck disable=SC1091
    . /etc/os-release
    printf 'Types: deb\nURIs: https://download.docker.com/linux/debian\nSuites: %s\nComponents: stable\nArchitectures: %s\nSigned-By: /etc/apt/keyrings/docker.asc\n' \
      "$VERSION_CODENAME" "$(dpkg --print-architecture)" \
      > /etc/apt/sources.list.d/docker.sources
  else
    info "Would add Docker's official repository for Debian ${VERSION_CODENAME:-}."
  fi
  run_cmd apt-get update
  run_cmd env DEBIAN_FRONTEND=noninteractive apt-get install -y \
    docker-ce docker-ce-cli containerd.io \
    docker-buildx-plugin docker-compose-plugin
  if (( ! DRY_RUN )); then
    systemctl enable --now docker
    success "Docker Engine and the Compose plugin are installed."
    warn "Docker grants powerful host access. Only add trusted users to the docker group."
    info "Use: sudo docker run hello-world"
  fi
  log "Docker installation requested"
}

install_ansible() {
  install_packages "Ansible" ansible
  if (( ! DRY_RUN )); then
    info "Ansible version:"
    ansible --version | head -n 2 || true
  fi
}

show_menu() {
  echo
  printf '%s%sFreaky’s Debian Server Toolkit%s\n' "$BOLD" "$GREEN" "$RESET"
  echo "Select the groups you want to install:"
  echo "  1) Essential command-line tools"
  echo "  2) Development tools"
  echo "  3) Networking and diagnostics"
  echo "  4) System administration"
  echo "  5) Security and auditing"
  echo "  6) Docker Engine + Compose plugin"
  echo "  7) Ansible"
  echo "  8) Everything"
  echo "  0) Quit"
  echo
  read -r -p "Enter choices separated by spaces (example: 1 2 3 4): " choices
  for choice in $choices; do
    case "$choice" in
      1) SELECTED+=(base) ;;
      2) SELECTED+=(dev) ;;
      3) SELECTED+=(network) ;;
      4) SELECTED+=(admin) ;;
      5) SELECTED+=(security) ;;
      6) SELECTED+=(docker) ;;
      7) SELECTED+=(ansible) ;;
      8) SELECTED+=(base dev network admin security docker ansible) ;;
      0) exit 0 ;;
      *) warn "Ignoring unknown choice: $choice" ;;
    esac
  done
}

main() {
  require_debian
  require_root

  if [[ "$#" -eq 0 ]]; then
    show_menu
  else
    while [[ "$#" -gt 0 ]]; do
      case "$1" in
        --base) SELECTED+=(base) ;;
        --dev) SELECTED+=(dev) ;;
        --network) SELECTED+=(network) ;;
        --admin) SELECTED+=(admin) ;;
        --security) SELECTED+=(security) ;;
        --docker) SELECTED+=(docker) ;;
        --ansible) SELECTED+=(ansible) ;;
        --all) SELECTED+=(base dev network admin security docker ansible) ;;
        --dry-run) DRY_RUN=1 ;;
        -y|--yes) ASSUME_YES=1 ;;
        -h|--help) usage; exit 0 ;;
        *) die "Unknown option: $1 (use --help)" ;;
      esac
      shift
    done
  fi

  ((${#SELECTED[@]} > 0)) || die "No installation groups selected."
  # Deduplicate groups while preserving order.
  mapfile -t SELECTED < <(printf '%s\n' "${SELECTED[@]}" | awk '!seen[$0]++')

  echo
  printf '%sSelected groups:%s %s\n' "$BOLD" "$RESET" "${SELECTED[*]}"
  (( DRY_RUN )) && warn "Dry-run mode: no packages or system settings will be changed."

  if (( ! ASSUME_YES && ! DRY_RUN )); then
    read -r -p "Continue with installation? [y/N] " answer
    [[ "$answer" =~ ^[Yy]$ ]] || { info "Cancelled."; exit 0; }
  fi

  for group in "${SELECTED[@]}"; do
    case "$group" in
      base) install_packages "Base utilities" "${BASE_PACKAGES[@]}" ;;
      dev) install_packages "Development" "${DEV_PACKAGES[@]}" ;;
      network) install_packages "Networking" "${NETWORK_PACKAGES[@]}" ;;
      admin) install_packages "Administration" "${ADMIN_PACKAGES[@]}" ;;
      security) install_packages "Security" "${SECURITY_PACKAGES[@]}" ;;
      docker) install_docker ;;
      ansible) install_ansible ;;
    esac
  done

  echo
  success "Freaky's Debian Server Toolkit run completed."
  info "Review services before exposing them to a network."
  info "Useful checks: systemctl --failed ; apt list --upgradable"
  if (( ! DRY_RUN )); then
    info "Installer log: $LOG_FILE"
  fi
}

main "$@"