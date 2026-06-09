# lifeos

> A floating, multi-OS AI assistant for Linux and Windows — a single always-available overlay that will surface system status, messaging, and AI/service integrations. **Early-stage scaffold:** the CLI shell, packaging, and observability are in place; the application runtime, config loader, plugins, and UI are not yet implemented.

[![CI](https://github.com/chrysa/lifeos/actions/workflows/ci.yml/badge.svg)](https://github.com/chrysa/lifeos/actions/workflows/ci.yml)
[![Python 3.14+](https://img.shields.io/badge/python-3.14+-blue.svg)](https://www.python.org/downloads/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## Status

This repository is a **work-in-progress scaffold** (Alpha). What works today:

- `lifeos` CLI with argument parsing (`--config`, `--ui/--headless`, `--enable`, `--debug`, `--version`)
- Optional Sentry error tracking (`lifeos.observability.init_sentry`)
- Full CI / quality-gate / packaging setup

Not yet implemented (referenced by the CLI but absent from the codebase): the application runtime (`lifeos.app.Application`), the config loader (`lifeos.config.settings.load_config`), the plugin system, and the PySide6 overlay UI. As a result, `lifeos --ui` / `lifeos --headless` currently fail at startup. Track progress in the [issues](https://github.com/chrysa/lifeos/issues).

## Who it's for

Developers who want a self-hosted desktop assistant overlay that aggregates system metrics, messaging, and AI/service integrations into one place — and who are comfortable building on an in-progress codebase.

## Planned features

- **Floating overlay** — always-on-top frameless window (PySide6), plus a headless tray mode
- **Plugin architecture** — opt-in modules for system monitoring, messaging, AI providers, and external services
- **Multi-provider AI** — route queries to local/remote AI backends
- **Cross-platform** — Linux and Windows, no platform-specific code in core

## Requirements

- Python **3.14+**

## Installation

```bash
# Clone and install (headless / no UI)
git clone git@github.com:chrysa/lifeos.git
cd lifeos
pip install -e .

# With the (planned) floating overlay UI
pip install -e ".[ui]"

# With the (planned) Discord integration
pip install -e ".[discord]"
```

Or via the Makefile:

```bash
make install      # runtime deps (headless)
make install-ui   # + PySide6 overlay
make dev          # all dev deps + pre-commit hooks
```

## Usage

The CLI is installed as `lifeos` (equivalently `python -m lifeos`):

```bash
lifeos --help
lifeos --version
```

```
Usage: lifeos [OPTIONS]

  LifeOS — floating AI assistant for Linux and Windows.

Options:
  --version              Show the version and exit.
  -c, --config FILE      Path to config.toml (default: ~/.config/lifeos/config.toml)
  --ui / --headless      Enable floating overlay UI (requires [ui] extra).  [default: ui]
  --enable PLUGIN        Force-enable plugin(s) regardless of config (e.g. --enable discord).
  --debug                Enable DEBUG logging.
  --help                 Show this message and exit.
```

> Note: `--ui` and `--headless` invoke the not-yet-implemented application runtime and will currently raise an import error. `--help` and `--version` work today.

## Configuration

### Environment variables

Copy [`.env.example`](.env.example) and fill in values. All are optional:

| Variable      | Default            | Purpose                                   |
|---------------|--------------------|-------------------------------------------|
| `SENTRY_DSN`  | _(empty)_          | Enable Sentry error tracking when set     |
| `ENVIRONMENT` | `development`      | Sentry environment tag                     |
| `RELEASE`     | `lifeos@0.1.0`    | Sentry release tag                         |

When `SENTRY_DSN` is unset, Sentry is a no-op (suitable for local dev and CI).

### Config file (planned)

The CLI accepts `--config <path>` and otherwise defaults to `~/.config/lifeos/config.toml`. The TOML config loader is not implemented yet, so no example config file ships today.

## Development

```bash
make test         # pytest with coverage (fails under 85%)
make lint         # ruff check
make format       # ruff format
make typecheck    # mypy (strict)
make pre-commit   # run all pre-commit hooks
```

## Documentation

- [docs/](docs/index.md) — MkDocs source (`mkdocs serve`)
- [CONTRIBUTING.md](CONTRIBUTING.md)
- [CHANGELOG.md](CHANGELOG.md) — auto-generated via `git cliff`
- [DECISIONS.md](DECISIONS.md)

## License

MIT — see [LICENSE](LICENSE).
