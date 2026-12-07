SHELL := /bin/bash
TARGETS ?=
DRY_RUN ?=

.PHONY: all build check test lint status sync rollback

all: build check lint test

build:
	bash scripts/merge-agents.sh

check:
	bash scripts/check-agents.sh

test:
	bash tests/run.sh

lint:
	bash scripts/lint-contract.sh
	bash -n scripts/*.sh tests/*.sh
	shellcheck scripts/*.sh tests/*.sh

status:
	bash scripts/status.sh $(TARGETS)

sync:
	@if [ -z "$(TARGETS)" ]; then echo "TARGETS is required"; exit 1; fi
	@if [ "$(DRY_RUN)" = "1" ]; then bash scripts/sync-agents.sh --dry-run $(TARGETS); else bash scripts/sync-agents.sh $(TARGETS); fi

rollback:
	@if [ -z "$(TARGETS)" ]; then echo "TARGETS is required"; exit 1; fi
	bash scripts/rollback-agents.sh $(TARGETS)
