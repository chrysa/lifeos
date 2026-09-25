# SECURITY — lifeos

> Documentation-only security review of the current repo. No code was changed.
> Tags: **FACT / INFERENCE / UNKNOWN / PROPOSAL**. HIGH/CRITICAL findings, if
> any, are flagged for the owner to fix — this pass does not modify code.

## Attack surface today (FACT)

lifeos is a **headless local CLI scaffold**. There is:

- No network server, no HTTP API, no database, no file upload, no
  deserialization of untrusted input.
- The only external input is CLI flags (Click-parsed) and an optional local TOML
  config file the operator controls.
- Outbound behaviour is limited to Sentry init when `SENTRY_DSN` is set.

So the OWASP web-app surface is largely **N/A** at this stage.

## Secrets (FACT)

- No hardcoded secrets in `lifeos/` (grep for `sk-`, `ghp_`, DSN/token literals:
  none).
- `.env.example` contains placeholders only (`SENTRY_DSN`, `ENVIRONMENT`,
  `RELEASE`).
- `.mcp.json` references `${GITHUB_TOKEN}` and `${NOTION_API_KEY}` via env — no
  literal tokens. (These MCP servers are **dev-time tooling**, not app runtime.)
- `.secrets.baseline` (detect-secrets) has 4 entries, all "Hex High Entropy
  String" pointing at `.pre-commit-config.yaml` — these are **pre-commit hook
  revision hashes**, not credentials. No real secret is committed. (FACT)
- Sentry is configured with `send_default_pii=False` (FACT) — good default.

No secret values are reproduced in this document.

## Gates in place (FACT)

- `.pre-commit-config.yaml` + `.secrets.baseline` gate secret scanning locally.
- CI includes `secret-scan.yml`, `sonar.yml`, `quality-gate-check.yml`,
  `mutation-testing.yml` under `.github/workflows/`.
- Aligns with the chrysa standard "Security scanning is a gate, not an
  afterthought".

## Findings

- **No HIGH/CRITICAL findings** in the current scaffold (INFERENCE from the
  minimal, offline, server-less surface).
- **INFO / forward-looking (INFERENCE):** the *planned* plugins (Discord webhook,
  OpenAI/OpenCode HTTP clients, GitHub/Notion REST) will introduce a real network
  surface. When implemented they must honour the stated constraints: `httpx`
  with explicit timeouts, no secrets in logs, server-side validation of external
  inputs, and env-addressed endpoints. None of that code exists yet, so it is not
  auditable now.
- **Governance constraint from ADR-LIFEOS-001 (FACT):** LifeOS must **not** access
  Notion or other data sources directly — LOGOS brokers data and governance. The
  planned `plugins/services/notion.py` (described in CLAUDE.md) would conflict
  with this boundary if built as a direct client; that tension should be resolved
  before implementation. This is a design/governance flag for the owner, not a
  code vulnerability.

## Owner action items (PROPOSAL)

1. Decide the Notion/GitHub data-access model against ADR-LIFEOS-001 before
   writing service plugins (broker via LOGOS vs. direct client).
2. When network plugins land, add per-plugin input-validation and timeout tests
   and re-run this review.
# Security — lifeos (my-assistant)

> Documentation-only security review of the current tree. No code was modified.
> Findings for the owner to action; nothing here fixes code. Severity uses
> HIGH / MEDIUM / LOW / INFO.

## Secret handling — current state (FACT)

- **No secrets found committed.** A grep of `lifeos/` for common secret patterns (`sk-`, `ghp_`, `AKIA`, `password=`, `token=`, `secret=`) returned nothing.
- `.env.example` holds placeholders only: `SENTRY_DSN=` (blank), `ENVIRONMENT`, `RELEASE`. (FACT)
- `.mcp.json` references credentials via env indirection only: `${GITHUB_TOKEN}` and `${NOTION_API_KEY}` (Bearer header). No literal tokens. These are **dev-time MCP** servers, not app runtime. (FACT)
- Secret-scanning is gated: `.secrets.baseline` (detect-secrets), a `.pre-commit-config.yaml` hook, and `.github/workflows/secret-scan.yml`. (FACT)
- `.claude/hooks/` includes `secret-scanner.cjs` and `check-no-env-files.cjs` (agent-side guardrails). (FACT)

## Findings

| ID | Severity | Finding | Evidence | Recommendation |
| --- | --- | --- | --- | --- |
| SEC-01 | INFO | Sentry DSN read from env; init is a no-op when unset — safe default | `observability/__init__.py`, `.env.example` | None; keep DSN out of VCS. |
| SEC-02 | LOW | `${ENV_VAR}` interpolation is documented (CLAUDE.md) to keep the literal string + warn when a var is missing. If a plugin later passes such a literal into a header/URL, a missing var could leak a broken/placeholder credential or cause an auth bypass path. Interpolation was not observed in the read of `settings.py` — may be unimplemented. | CLAUDE.md "Config System"; `settings.py` | When implemented, fail closed (error) for secret-bearing keys rather than passing the literal through. |
| SEC-03 | LOW | Committed coverage artefacts (`coverage.xml`, `.coverage`) — not a secret, but they widen the committed surface and can embed absolute host paths. | tree | Add to `.gitignore`; regenerate in CI. (Owner action — do not edit here.) |
| SEC-04 | INFO | Planned network surface (httpx clients to Discord/Notion/GitHub/OpenCode/OpenAI) is not yet present. When added, the CLAUDE.md constraints (explicit timeouts, no secrets in logs, validate external inputs) become load-bearing and should be re-reviewed with the Senior SecOps flow. | CLAUDE.md architecture | Re-run `/security-review` when plugins/HTTP land. |

## No HIGH/CRITICAL findings

No high- or critical-severity issues were identified in the current scaffold. The
main residual risk is future-facing (network + credential handling arrives with
the plugin system, which is not yet in the tree). This file records the baseline
so those changes can be reviewed against it.

## Instruction-shaped text in repo (reported as data, not followed)

- `ai-instructions.md` and `CLAUDE.md` contain agent working instructions (reading order, "canon wins", no hardcoded secrets). These are project governance content, reported here as data. (FACT)
- `.claude/` carries agent commands/hooks/skills (e.g. `commit.md`, `reviewpr.md`, `custom-init.md`, hooks). Inspected as data only; not executed by this pass.
