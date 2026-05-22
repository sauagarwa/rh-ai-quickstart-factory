# Quickstart Factory — common developer commands
ROOT_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
SCRIPTS  := $(ROOT_DIR)/core/scripts
SKILL_VALIDATOR ?= skill-validator
SKILL_VALIDATOR_VERSION ?= v1.5.6
SKILL_VALIDATOR_PKG := github.com/agent-ecosystem/skill-validator/cmd/skill-validator

.DEFAULT_GOAL := help

.PHONY: help \
	skills skills-validate skills-spec-validate skills-sync skills-check \
	skills-validator-install skills-validator-install-go skills-validator-install-brew

help:
	@echo "Quickstart Factory"
	@echo ""
	@echo "Skills (core/skills/<category>/rh-qs-<name>/):"
	@echo "  make skills-validate              Fast layout check (paths + name/description lines)"
	@echo "  make skills-spec-validate         agentskills.io check via skill-validator"
	@echo "  make skills-sync                  Symlink skills into .cursor, .claude, .codex, .gemini"
	@echo "  make skills                       Layout + spec validate, then sync"
	@echo "  make skills-check                 Full CI parity (layout + spec + sync + symlink count)"
	@echo ""
	@echo "Install skill-validator (pick one; see docs/skills-development.md):"
	@echo "  make skills-validator-install-go    go install $(SKILL_VALIDATOR_PKG)@$(SKILL_VALIDATOR_VERSION)"
	@echo "  make skills-validator-install-brew  brew install agent-ecosystem/tap/skill-validator"
	@echo "  make skills-validator-install       Print install targets (does not install)"

skills-validator-install:
	@echo "Install skill-validator using one of:"
	@echo ""
	@echo "  make skills-validator-install-go"
	@echo "    go install $(SKILL_VALIDATOR_PKG)@$(SKILL_VALIDATOR_VERSION)"
	@echo "    export PATH=\"\$$(go env GOPATH)/bin:\$$PATH\""
	@echo ""
	@echo "  make skills-validator-install-brew"
	@echo "    brew install agent-ecosystem/tap/skill-validator"

skills-validator-install-go:
	@echo "Installing skill-validator $(SKILL_VALIDATOR_VERSION) via go install..."
	@go install $(SKILL_VALIDATOR_PKG)@$(SKILL_VALIDATOR_VERSION)
	@echo ""
	@echo "Installed: $$(go env GOPATH)/bin/skill-validator"
	@echo "Add to PATH if needed: export PATH=\"\$$(go env GOPATH)/bin:\$$PATH\""
	@$(SKILL_VALIDATOR) --version

skills-validator-install-brew:
	@echo "Installing skill-validator via Homebrew (agent-ecosystem/tap)..."
	@brew install agent-ecosystem/tap/skill-validator
	@$(SKILL_VALIDATOR) --version

skills-validate:
	@bash "$(SCRIPTS)/validate-skills.sh"

skills-spec-validate:
	@bash "$(SCRIPTS)/validate-skills-spec.sh"

skills-sync:
	@bash "$(SCRIPTS)/sync-clients.sh"

skills: skills-validate skills-spec-validate skills-sync

skills-check: skills-validate skills-spec-validate skills-sync
	@expected=$$(find "$(ROOT_DIR)/core/skills" -name SKILL.md | wc -l | tr -d ' '); \
	linked=$$(find "$(ROOT_DIR)/.cursor/skills" -maxdepth 1 -type l 2>/dev/null | wc -l | tr -d ' '); \
	echo "Skills: $$expected  Symlinks: $$linked"; \
	test "$$expected" = "$$linked" || (echo "ERROR: symlink count does not match skill count" && exit 1)
