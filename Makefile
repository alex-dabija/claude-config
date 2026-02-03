.DEFAULT_GOAL := help

.PHONY: help
help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

.PHONY: build
build: ## Build the default package
	nix build

.PHONY: check
check: ## Run flake checks
	nix flake check

.PHONY: fmt
fmt: ## Format Nix files with Alejandra
	nix fmt -- .

.PHONY: sync
sync: ## Sync content from external repositories
	nu bin/sync.nu

.PHONY: clean
clean: ## Remove build artifacts
	rm -rf result result-*

.PHONY: all
all: sync fmt check build ## Sync, format, check, and build
