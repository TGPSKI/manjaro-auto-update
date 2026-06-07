# Manjaro auto-update timer

This repo owns a root systemd timer for unattended Manjaro package updates:
`pacman -Syu --noconfirm`, reboot detection, and delayed reboot handling.

The timer starts every other scheduled day in the 6AM window and can delay up to
2 hours. When an update requires a reboot, the script waits 300 seconds by
default before calling `systemctl reboot`.

## Repo contents

```text
docs/                         operations guide and safety notes
scripts/                      pacman update and reboot orchestration
systemd/                      root service and timer units
Makefile                      validation, install, enable, disable, and logs
.github/                      CI, CODEOWNERS, and issue template
```

## Quick Start

Validate the repo locally:

```bash
make doctor
```

Install and enable the root systemd timer:

```bash
make install
make enable
```

Check status and logs:

```bash
make status
make logs
```

Disable or remove it:

```bash
make disable
make uninstall
```

Optional but recommended on Manjaro:

```bash
sudo pacman -S needrestart
```

`needrestart` gives cleaner reboot detection after kernel and core package
updates. Without it, the script uses a conservative package-name fallback.

## Configuration

Change the reboot grace period by setting `REBOOT_DELAY_SECONDS` in the service
environment or directly in `scripts/pacman-autoupdate.sh`. The default is 300
seconds.

Change the schedule in `systemd/pacman-autoupdate.timer`.

## Guides

- [`docs/operations.md`](docs/operations.md) covers installation, verification,
  schedule behavior, logs, reboot behavior, and rollback.

## Repo Controls

- License: [`GPL-3.0`](LICENSE)
- Security policy: [`SECURITY.md`](SECURITY.md)
- Contribution guide: [`CONTRIBUTING.md`](CONTRIBUTING.md)
- Issue template: [`.github/ISSUE_TEMPLATE/agent-work-item.md`](.github/ISSUE_TEMPLATE/agent-work-item.md)
- CI workflows: [`.github/workflows/`](.github/workflows/)
