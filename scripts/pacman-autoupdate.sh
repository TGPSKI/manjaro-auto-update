#!/usr/bin/env bash
set -euo pipefail

log() {
  printf '[pacman-autoupdate] %s\n' "$*"
}

reboot_delay_seconds="${REBOOT_DELAY_SECONDS:-300}"

require_root() {
  if [[ ${EUID:-$(id -u)} -ne 0 ]]; then
    log "must run as root"
    exit 1
  fi
}

require_root

# Prevent overlapping runs if the timer fires again while an update is still running.
exec 9>/run/pacman-autoupdate.lock
flock -n 9 || exit 0

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

update_log="$tmpdir/pacman.log"
needrestart_log="$tmpdir/needrestart.log"

log "starting pacman -Syu"
if ! pacman -Syu --noconfirm --needed --noprogressbar 2>&1 | tee "$update_log"; then
  log "pacman update failed"
  exit 1
fi

reboot_required=0

if command -v needrestart >/dev/null 2>&1; then
  # needrestart can identify an obsolete kernel after package upgrades.
  if needrestart --batch -q -k 2>"$needrestart_log"; then
    log "No reboot required"
  else
    needrestart_exit=$?
    log "needrestart exited with code ${needrestart_exit}"
    reboot_required=1
  fi
else
  # Conservative fallback: reboot if a boot-critical package was upgraded.
  if grep -Eq 'upgraded (linux[^[:space:]]*|systemd|glibc|linux-firmware)' "$update_log"; then
    reboot_required=1
  fi
fi

if (( reboot_required )); then
  log "reboot required; waiting ${reboot_delay_seconds}s before reboot"
  sleep "$reboot_delay_seconds"
  sync
  log "rebooting now"
  systemctl reboot
else
  log "no reboot required"
fi
