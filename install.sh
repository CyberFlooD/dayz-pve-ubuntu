#!/bin/bash
# One-line installer:
#   curl -fsSL https://raw.githubusercontent.com/CyberFlooD/dayz-pve-ubuntu/main/install.sh | sudo bash
# Downloads dayzctl, checks it, installs it, then starts the guided setup.
# Pinned version: curl ... | sudo DAYZ_REF=v1.1.0 bash
set -euo pipefail

main() {
  local ref=${DAYZ_REF:-main} tmp
  local url="https://raw.githubusercontent.com/CyberFlooD/dayz-pve-ubuntu/${ref}/dayzctl"

  [ "$(id -u)" -eq 0 ] || { echo "Run this command with sudo." >&2; exit 1; }
  [ "$(uname -m)" = x86_64 ] || { echo "DayZ requires an x86_64 CPU." >&2; exit 1; }
  command -v apt-get >/dev/null || { echo "This script is made for Ubuntu." >&2; exit 1; }
  { : </dev/tty; } 2>/dev/null || { echo "An interactive terminal is required (with ssh, add -t)." >&2; exit 1; }

  tmp=$(mktemp)
  # shellcheck disable=SC2064
  trap "rm -f '$tmp'" EXIT
  curl -fsSL "$url" -o "$tmp"
  [[ "$(head -n1 "$tmp")" == '#!/bin/bash'* ]] || { echo "Invalid download: $url" >&2; exit 1; }
  bash -n "$tmp"
  install -m 755 "$tmp" /usr/local/sbin/dayzctl
  /usr/local/sbin/dayzctl install </dev/tty
}

main "$@"; exit
