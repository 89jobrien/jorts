#!/usr/bin/env bash
set -euo pipefail

say() { printf "%s\n" "$*"; }
ask() {
  local prompt="$1" default="${2-}" reply
  if [ -n "$default" ]; then
    read -r -p "$prompt [$default]: " reply
    echo "${reply:-$default}"
  else
    read -r -p "$prompt: " reply
    echo "$reply"
  fi
}
confirm() {
  local prompt="$1" default="${2:-y}" reply
  read -r -p "$prompt (y/n) [$default]: " reply
  reply="${reply:-$default}"
  [[ "$reply" =~ ^[Yy]$ ]]
}

command -v tailscale >/dev/null 2>&1 || {
  say "tailscale not found in PATH. Install first, then re-run."
  exit 1
}

say "Tailscale interactive setup"

if confirm "Enable Tailscale SSH on this machine?" "y"; then
  say "Running: sudo tailscale up --ssh"
  sudo tailscale up --ssh
fi

if confirm "Configure an exit node for this machine to use?" "y"; then
  exit_node=$(ask "Exit node hostname (as shown in tailscale status)" "mac-mini")
  allow_lan=$(confirm "Allow access to exit node's local LAN?" "y" && echo "--exit-node-allow-lan-access" || echo "")
  say "Running: sudo tailscale up --exit-node=$exit_node $allow_lan"
  # shellcheck disable=SC2086
  sudo tailscale up --exit-node="$exit_node" $allow_lan
fi

if confirm "Advertise subnet routes from THIS machine?" "n"; then
  routes=$(ask "Enter CIDR routes comma-separated (e.g., 192.168.1.0/24,10.0.0.0/24)")
  routes=${routes// /}
  say "Running: sudo tailscale up --advertise-routes=$routes"
  sudo tailscale up --advertise-routes="$routes"
  say "Remember to approve routes in the Tailscale admin console."
fi

if confirm "Make THIS machine an exit node?" "n"; then
  say "Running: sudo tailscale up --advertise-exit-node"
  sudo tailscale up --advertise-exit-node
  say "Remember to approve exit node usage in the Tailscale admin console."
fi

if confirm "Run connectivity test?" "y"; then
  peer=$(ask "Peer to ping (hostname from tailscale status)" "mac-mini")
  say "Running: tailscale status"
  tailscale status
  say "Running: ping -c 3 $peer"
  ping -c 3 "$peer" || true
  if confirm "Test Tailscale SSH to peer?" "n"; then
    user=$(ask "Username for SSH" "$USER")
    say "Running: ssh $user@$peer"
    ssh "$user@$peer"
  fi
fi

say "Done."
