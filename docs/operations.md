# Manjaro Auto-Update Operations

## Purpose

This repo installs a root-owned systemd timer that performs unattended Manjaro
package updates and reboots only when the updater detects a reboot requirement.

## Schedule

The timer is configured in `systemd/pacman-autoupdate.timer`:

```text
OnCalendar=*-*-1/2 06:00:00
RandomizedDelaySec=2h
Persistent=true
```

That starts the job on alternating calendar days at 6AM with a randomized delay
of up to 2 hours.

## Install

```bash
make doctor
make install
make enable
```

`make install` copies:

- `scripts/pacman-autoupdate.sh` to `/usr/local/sbin/pacman-autoupdate`
- `systemd/pacman-autoupdate.service` to `/etc/systemd/system/`
- `systemd/pacman-autoupdate.timer` to `/etc/systemd/system/`

## Verify

```bash
systemctl list-timers | grep pacman-autoupdate
systemctl status pacman-autoupdate.timer
```

Follow logs:

```bash
make logs
```

## Reboot Behavior

The script prefers `needrestart` when available. If `needrestart` is missing, it
uses a conservative fallback that triggers a reboot when boot-critical packages
such as `linux*`, `systemd`, `glibc`, or `linux-firmware` are upgraded.

The reboot delay defaults to 300 seconds:

```bash
REBOOT_DELAY_SECONDS=300
```

## Disable

```bash
make disable
```

## Uninstall

```bash
make uninstall
```

This removes the installed unit files and `/usr/local/sbin/pacman-autoupdate`,
then reloads systemd.
