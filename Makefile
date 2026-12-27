SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c

export PKG

.DEFAULT_GOAL := help

.PHONY: help info list outdated install uninstall remove upgrade doctor \
	cache-verify cleanup clean maintenance nuke-list nuke check-tools require-pkg

help: ## Show this help
	@printf '%s\n' \
		'Homebrew-style npm maintenance' \
		'' \
		'Usage:' \
		'  make list' \
		'  make outdated' \
		'  make install PKG=@scope/package' \
		'  make uninstall PKG=@scope/package' \
		'  make upgrade                    # compatible updates for all globals' \
		'  make upgrade PKG=@scope/package # latest release, including majors' \
		'  make cleanup' \
		'  make maintenance' \
		'  make nuke-list                  # preview what nuke removes' \
		'  make nuke                       # uninstall globals except npm; clear caches' \
		'' \
		'Targets:' \
		'  info         Show Node, npm, global-install, and cache information' \
		'  list         List top-level globally installed npm packages' \
		'  outdated     List available updates for global packages' \
		'  install      Install PKG globally' \
		'  uninstall    Uninstall PKG globally (remove is an alias)' \
		'  upgrade      Upgrade all globals, or upgrade PKG to its latest release' \
		'  doctor       Run npm diagnostics' \
		'  cache-verify Verify and garbage-collect npm cache data' \
		'  cleanup      Delete npx installs and clean the npm cache (clean is an alias)' \
		'  maintenance  Run doctor, upgrade, cache verification, and outdated checks' \
		'  nuke-list    Preview global packages that nuke would uninstall' \
		'  nuke         Uninstall every global except npm, then run cleanup'

check-tools:
	@command -v node >/dev/null || { echo 'error: node is not installed or not in PATH' >&2; exit 1; }
	@command -v npm >/dev/null || { echo 'error: npm is not installed or not in PATH' >&2; exit 1; }

require-pkg:
	@if [[ -z "$${PKG:-}" ]]; then \
		echo 'error: PKG is required (example: make install PKG=@scope/package)' >&2; \
		exit 2; \
	fi
	@if [[ "$$PKG" == -* ]]; then \
		echo 'error: PKG must not begin with a dash' >&2; \
		exit 2; \
	fi

info: check-tools ## Show npm configuration and paths
	@printf 'Node version:    %s\n' "$$(node --version)"
	@printf 'npm version:     %s\n' "$$(npm --version)"
	@printf 'Global prefix:   %s\n' "$$(npm prefix --global)"
	@printf 'Global packages: %s\n' "$$(npm root --global)"
	@printf 'npm cache:       %s\n' "$$(npm config get cache)"

list: check-tools ## List globally installed packages
	@npm list --global --depth=0

outdated: check-tools ## List available global updates
	@status=0; npm outdated --global --depth=0 || status=$$?; \
	if [[ $$status -gt 1 ]]; then exit $$status; fi

install: check-tools require-pkg ## Install PKG globally
	@npm install --global -- "$$PKG"

uninstall: check-tools require-pkg ## Uninstall PKG globally
	@npm uninstall --global -- "$$PKG"

remove: uninstall ## Alias for uninstall

upgrade: check-tools ## Upgrade globals, or PKG to its latest release
	@if [[ -n "$${PKG:-}" ]]; then \
		if [[ "$$PKG" == -* ]]; then echo 'error: PKG must not begin with a dash' >&2; exit 2; fi; \
		npm install --global -- "$${PKG}@latest"; \
	else \
		npm update --global; \
	fi

doctor: check-tools ## Run npm diagnostics
	@npm config fix
	@npm doctor

cache-verify: check-tools ## Verify and garbage-collect npm cache data
	@npm cache verify

cleanup: check-tools ## Delete npx installs and clean the npm cache
	@cache="$$(npm config get cache)"; \
	case "$$cache" in ''|'/'|"$$HOME") echo "error: refusing unsafe cache path: $$cache" >&2; exit 1;; esac; \
	echo "Removing npx cache: $$cache/_npx"; \
	rm -rf -- "$$cache/_npx"; \
	npm cache clean --force

clean: cleanup ## Alias for cleanup

maintenance: check-tools ## Diagnose, upgrade, verify cache, and report updates
	@$(MAKE) --no-print-directory doctor
	@$(MAKE) --no-print-directory upgrade
	@$(MAKE) --no-print-directory cache-verify
	@$(MAKE) --no-print-directory outdated

nuke-list: check-tools ## Preview packages removed by nuke
	@npm list --global --depth=0 --json | \
		node -e 'let s=""; process.stdin.on("data", d => s += d).on("end", () => { const p = JSON.parse(s).dependencies || {}; Object.keys(p).filter(n => n !== "npm").forEach(n => console.log(n)); });'

nuke: check-tools ## Uninstall all globals except npm, then clear caches
	@echo 'WARNING: uninstalling every top-level global npm package except npm.'
	@packages="$$(npm list --global --depth=0 --json | \
		node -e 'let s=""; process.stdin.on("data", d => s += d).on("end", () => { const p = JSON.parse(s).dependencies || {}; Object.keys(p).filter(n => n !== "npm").forEach(n => console.log(n)); });')"; \
	if [[ -n "$$packages" ]]; then \
		printf 'Uninstalling:\n%s\n' "$$packages"; \
		npm uninstall --global -- $$packages; \
	else \
		echo 'No removable global packages found.'; \
	fi
	@$(MAKE) --no-print-directory cleanup
