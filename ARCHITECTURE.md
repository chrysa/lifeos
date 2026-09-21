# Architecture — lifeos

> Grounded in the repository's manifests and source as read on 2026-09-21.
> Where README and manifests disagree, manifests are trusted.

## Purpose

lifeos is a floating AI assistant intended to run across multiple OSes (Linux,
Windows), with planned system monitoring, messaging, AI, and external-service
integrations. Today the repository ships a **headless CLI core**: it loads
config, resolves which plugins are enabled, and runs a logging run-loop. The
overlay UI and the plugin logic (Discord, GitHub, Notion) and system monitoring
are declared but **not yet implemented** — the `--ui` flag currently logs a
warning and runs headless.

## Stack

- **Language:** Python (packaging `target-version` py313; classifier lists Python 3.14).
- **CLI:** Click (`click>=8.1`).
- **Config:** Pydantic v2 + pydantic-settings, TOML files, python-dotenv.
- **HTTP:** httpx (dependency present; no client wired yet in source read).
- **System info:** psutil (dependency present; monitoring not implemented).
- **Terminal output:** rich.
- **Observability:** sentry-sdk (no-op when `SENTRY_DSN` unset).
- **Tooling:** Ruff (lint + format, line-length 120), mypy (strict), pytest
  + pytest-asyncio + pytest-cov, pre-commit.

## Layout

- `lifeos/` — application package.
  - `__init__.py` — package + version.
  - `__main__.py` — module entry (`main`), enables `python -m lifeos`.
  - `cli.py` — Click command, flags, logging setup, plugin force-enable.
  - `app.py` — `Application` class: wires `Settings`, headless run loop.
  - `config/settings.py` — `Settings` model, plugin config, `load_config()`.
  - `observability/` — Sentry init helper.
- `tests/` — test suite (placeholder as the core grows).
- `scripts/` — helper scripts (incl. `quality_gate.py`).
- `docs/`, `makefiles/`, `standards/` — docs, make includes, standards.
- Root: `pyproject.toml`, `Makefile`, `Dockerfile.test`, `.pre-commit-config.yaml`,
  `.quality-gate.json`, `mkdocs.yml`, `README.md`, `CLAUDE.md`, `AGENTS.md`.

## Entrypoints

- Console script: `lifeos = "lifeos.__main__:main"` (from `[project.scripts]`).
- Module: `python -m lifeos`.
- CLI flags (from `cli.py`): `--config <path>`, `--ui/--headless`,
  `--enable <plugin>` (repeatable), `--debug`, `--version`.

## Data & external dependencies

- **Config file:** optional TOML. Resolution order — `--config <path>`, then
  `~/.config/lifeos/config.toml`. Absent file → defaults, app still runs.
- **Plugin flags:** `discord`, `github`, `notion` — enable/disable config flags
  only; no plugin logic implemented yet.
- **Environment:** `.env` via python-dotenv. `.env.example` declares
  `ENVIRONMENT`, `RELEASE`, and (referenced in code) `SENTRY_DSN`.
- **External services:** Sentry (error reporting, optional). No database, no
  network clients wired in the source read.

## Build & test

Real commands (from `Makefile` / `pyproject.toml`):

```bash
make dev              # pip install -e ".[ui,discord,dev]" + pre-commit install
make test             # pytest (cov=lifeos, --cov-fail-under=85)
make test-cov         # tests with coverage report
make lint             # ruff check
make format           # ruff format
make run              # python -m lifeos --ui (logs warning, runs headless)
make run-headless     # headless
make clean            # remove caches, coverage, dist/build
make quality-gate-baseline / quality-gate-verify
```

Containerised test path: `Dockerfile.test` (`--target test`), built/run via a
make target (`docker build --target test -f Dockerfile.test`).

## Notes

- README states the overlay UI, messaging/AI/service plugins, and system
  monitoring are planned but not yet implemented — consistent with the source read.
- Package status is Alpha (`Development Status :: 3 - Alpha`).
