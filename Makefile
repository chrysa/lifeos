# makefile-tier: lib
.DEFAULT_GOAL := help

PYTHON := python3
PKG    := lifeos

.PHONY: help install install-ui dev test lint format clean run run-headless run-discord quality-gate-baseline quality-gate-verify

help:  ## Show available commands
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

install:  ## Install runtime dependencies (headless)
	uv sync --locked

install-ui:  ## Install with PySide6 overlay UI
	uv sync --locked --extra ui --extra discord

dev:  ## Install all dev dependencies + pre-commit
	uv sync --locked --extra ui --extra discord --extra dev
	uv run --locked pre-commit install

test:  ## Run tests
	uv run --locked pytest tests/ -v

test-cov: ## Run tests with coverage report
	uv run --locked pytest tests/ -v --cov --cov-report=term-missing --cov-report=xml

docker-test: ## Run tests inside Docker
	docker build --target test -f Dockerfile.test -t lifeos-test .
	docker run --rm lifeos-test

lint:  ## Run linter (ruff check)
	uv run --locked ruff check $(PKG) tests

format:  ## Format code (ruff format)
	uv run --locked ruff format $(PKG) tests

clean:  ## Remove build artefacts
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	rm -rf .coverage coverage.xml .pytest_cache dist build

run:  ## Start with floating overlay UI
	uv run --locked python -m $(PKG) --ui

run-headless:  ## Start headless (system tray only, no overlay)
	uv run --locked python -m $(PKG) --headless

run-discord:  ## Start with Discord plugin enabled
	uv run --locked python -m $(PKG) --ui --enable discord

typecheck: ## Run mypy type checking
	uv run --locked mypy $(PKG) tests

build: clean ## Build wheel distribution package
	uv build

pre-commit: ## Run all pre-commit hooks on every file
	uv run --locked pre-commit run --all-files --verbose

# ── Quality Gates ──────────────────────────────────────────────────────────

quality-gate-baseline: ## Record baseline metrics for regression detection
	@python3 scripts/quality_gate.py baseline

quality-gate-verify: ## Verify no regression since baseline
	@python3 scripts/quality_gate.py verify

.PHONY: lock-check ci
lock-check: ## Check uv.lock is up to date with pyproject.toml
	uv lock --check

ci: lock-check lint typecheck test  ## CI: run all checks (lint + typecheck + test)
