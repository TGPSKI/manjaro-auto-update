# Manjaro automatic update systemd timer.

ROOT := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))
PREFIX ?= /usr/local
SYSTEMD_DIR ?= /etc/systemd/system
SUDO ?= sudo

SCRIPT := $(ROOT)/scripts/pacman-autoupdate.sh
SERVICE_NAME := pacman-autoupdate.service
TIMER_NAME := pacman-autoupdate.timer
SERVICE := $(ROOT)/systemd/$(SERVICE_NAME)
TIMER := $(ROOT)/systemd/$(TIMER_NAME)

.PHONY: help doctor validate validate-tools validate-shell validate-systemd \
	install enable disable uninstall status logs clean

help:
	@echo "manjaro-auto-update"
	@echo ""
	@echo "Validation:"
	@echo "  doctor             run all local validation checks"
	@echo "  validate           alias for doctor"
	@echo "  validate-tools     check required commands"
	@echo "  validate-shell     syntax-check shell scripts"
	@echo "  validate-systemd   verify systemd unit syntax"
	@echo ""
	@echo "systemd root units:"
	@echo "  install            install script, service, and timer"
	@echo "  enable             enable and start the timer"
	@echo "  disable            disable and stop the timer"
	@echo "  uninstall          disable timer and remove installed files"
	@echo "  status             show timer and service status"
	@echo "  logs               follow service logs"
	@echo ""
	@echo "PREFIX=$(PREFIX)"
	@echo "SYSTEMD_DIR=$(SYSTEMD_DIR)"

doctor: validate-tools validate-shell validate-systemd
validate: doctor

validate-tools:
	@missing=0; \
	for cmd in bash flock grep install sed systemctl systemd-analyze tee; do \
	  if command -v "$$cmd" >/dev/null 2>&1; then echo "ok: $$cmd"; else echo "missing: $$cmd"; missing=1; fi; \
	done; \
	if command -v pacman >/dev/null 2>&1; then echo "ok: pacman"; else echo "watch: pacman not found; expected on target Manjaro hosts only"; fi; \
	if command -v needrestart >/dev/null 2>&1; then echo "ok: needrestart"; else echo "watch: needrestart not found; script will use conservative fallback"; fi; \
	exit $$missing

validate-shell:
	@bash -n "$(SCRIPT)"

validate-systemd:
	@tmpdir="$$(mktemp -d)"; \
	trap 'rm -rf "$$tmpdir"' EXIT; \
	sed 's#ExecStart=$(PREFIX)/sbin/pacman-autoupdate#ExecStart=$(SCRIPT)#' "$(SERVICE)" > "$$tmpdir/$(SERVICE_NAME)"; \
	systemd-analyze verify "$$tmpdir/$(SERVICE_NAME)" "$(TIMER)"

install:
	$(SUDO) install -Dm755 "$(SCRIPT)" "$(PREFIX)/sbin/pacman-autoupdate"
	$(SUDO) install -Dm644 "$(SERVICE)" "$(SYSTEMD_DIR)/$(SERVICE_NAME)"
	$(SUDO) install -Dm644 "$(TIMER)" "$(SYSTEMD_DIR)/$(TIMER_NAME)"
	$(SUDO) systemctl daemon-reload

enable:
	$(SUDO) systemctl enable --now "$(TIMER_NAME)"

disable:
	$(SUDO) systemctl disable --now "$(TIMER_NAME)"

uninstall:
	$(SUDO) systemctl disable --now "$(TIMER_NAME)" || true
	$(SUDO) rm -f "$(SYSTEMD_DIR)/$(SERVICE_NAME)" "$(SYSTEMD_DIR)/$(TIMER_NAME)" "$(PREFIX)/sbin/pacman-autoupdate"
	$(SUDO) systemctl daemon-reload

status:
	$(SUDO) systemctl --no-pager status "$(TIMER_NAME)" "$(SERVICE_NAME)"

logs:
	$(SUDO) journalctl -u "$(SERVICE_NAME)" -f

clean:
	@true
