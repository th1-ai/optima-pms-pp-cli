---
name: pp-optima-pms
description: "A Priority OData CLI that auto-discovers any Optima hotel install's actual schema, syncs locally Trigger phrases: `optima discovery brief`, `score the optima prospect`, `reconcile folio drift`, `fingerprint the priority tenant`, `compare hotel kpis`, `use optima-pms`, `run optima-pms`."
author: "piersthackray"
license: "Apache-2.0"
argument-hint: "<command> [args] | install cli|mcp"
allowed-tools: "Read Bash"
metadata:
  openclaw:
    requires:
      bins:
        - optima-pms-pp-cli
    install:
      - kind: go
        bins: [optima-pms-pp-cli]
        module: github.com/mvanhorn/printing-press-library/library/travel/optima-pms/cmd/optima-pms-pp-cli
---

# Optima PMS — Printing Press CLI

## Prerequisites: Install the CLI

This skill drives the `optima-pms-pp-cli` binary. **You must verify the CLI is installed before invoking any command from this skill.** If it is missing, install it first:

1. Install via the Printing Press installer. It defaults binaries to `$HOME/.local/bin` on macOS/Linux and `%LOCALAPPDATA%\Programs\PrintingPress\bin` on Windows:
   ```bash
   npx -y @mvanhorn/printing-press-library install optima-pms --cli-only
   ```
2. Verify: `optima-pms-pp-cli --version`
3. Ensure the reported install directory is on `$PATH` for the agent/runtime that will invoke this skill.

If the `npx` install fails (no Node, offline, etc.), fall back to a direct Go install (requires Go 1.26.4 or newer). This installs into `$GOPATH/bin` (default `$HOME/go/bin`), so add that directory to `$PATH` instead:

```bash
go install github.com/mvanhorn/printing-press-library/library/travel/optima-pms/cmd/optima-pms-pp-cli@latest
```

If `--version` reports "command not found" after install, the runtime cannot see the binary directory on `$PATH`. Do not proceed with skill commands until verification succeeds.

Optima PMS hospitality form names vary per customer install. This CLI fingerprints whatever a given tenant exposes, syncs reservations and folios and channels into a local SQLite store, and ships sales-discovery and operations features (`discovery score`, `discovery brief`, `reconcile folios`, `kpis roll-up`) you can't get from a generic OData client.

## When to Use This CLI

Use this CLI when you have credentials for any Priority/Optima tenant (your own hotel, a customer install, the public demo) and need to either run discovery for AI Ops sales (`discovery score`/`brief`), explore the per-tenant schema (`metadata fingerprint`/`diff`), or compute hospitality KPIs offline from synced data (`kpis arrivals-load`, `kpis channel-mix`, `kpis roll-up`). Not the right tool for a generic OData service or a non-Priority backend.

## Unique Capabilities

These capabilities aren't available in any other tool for this API.

### Per-install adaptation
- **`metadata fingerprint`** — Probe a tenant's $metadata and resolve which hospitality form names (RESERVATIONS vs HOTELRESV vs ...) this Optima install actually exposes.

  _Reach for this first on any new Optima tenant; the resulting name-map gates whether reservations/guests/rooms commands work at all._

  ```bash
  optima-pms-pp-cli metadata fingerprint --tenant usdemo --json
  ```
- **`metadata diff`** — Diff two cached $metadata snapshots (different tenants or same tenant at two timestamps); reports added/removed entity sets, key changes, sub-form changes.

  _Use before an integration release to verify schema dependencies still exist, or to compare a dev tenant against prod._

  ```bash
  optima-pms-pp-cli metadata diff --from snap-2026-06-01 --to snap-2026-06-15 --json
  ```

### Sales discovery
- **`discovery score`** — Compute a 0-100 composite score for a prospect's automation surface (volume, channel diversity, folio drift, rate-plan count, sub-form depth).

  _Use during pre-sale discovery to decide whether a hotel is large enough and messy enough to justify an automation build._

  ```bash
  optima-pms-pp-cli discovery score --tenant prospect-a --json
  ```
- **`discovery brief`** — Render a deterministic markdown brief for a prospect (KPIs + readiness score + size + channel mix) suitable for pasting into Notion or a proposal.

  _Replaces hand-built discovery briefs; one command end-to-end so the brief is current to the minute of generation._

  ```bash
  optima-pms-pp-cli discovery brief --tenant prospect-a --out brief.md
  ```

### Local state that compounds
- **`reconcile folios`** — Flag folio entries that disagree with OTA totals, are open past departure, or belong to OTA-cancelled but PMS-active reservations.

  _Use when a revenue manager suspects OTA-vs-PMS drift; deterministic flags beat eyeballing CSVs._

  ```bash
  optima-pms-pp-cli reconcile folios --since 30d --json
  ```
- **`kpis arrivals-load`** — Forward-looking next-N-day arrivals with day-by-day count, expected ADR, and channel split.

  _Daily ops planning input; staffs the next week against expected arrivals and channel-mix loaded by date._

  ```bash
  optima-pms-pp-cli kpis arrivals-load --days 7 --json
  ```
- **`kpis channel-mix`** — Share of nights and share of revenue by OTA / direct / wholesale source, with per-channel ADR.

  _Classic distribution health KPI; high OTA share is a signal for direct-booking automation upside._

  ```bash
  optima-pms-pp-cli kpis channel-mix --since 30d --json
  ```

### Cross-tenant intelligence
- **`kpis roll-up`** — Cross-property comparison of occupancy / ADR / RevPAR across every configured tenant's local store.

  _Compare a prospect to a closed-won analog, or roll up a multi-property portfolio against a single Monday-morning view._

  ```bash
  optima-pms-pp-cli kpis roll-up --tenants a,b,c --json
  ```

## Command Reference

**arrivals** — Today's or future arrivals list.

- `optima-pms-pp-cli arrivals` — Computed view of reservations whose arrival date matches the given date (defaults to today).

**availability** — Room availability check.

- `optima-pms-pp-cli availability` — Check room availability for a date range

**batch** — OData $batch multi-request operations.

- `optima-pms-pp-cli batch` — OData $batch endpoint. Send multipart/mixed body with N sub-requests; receive N sub-responses.

**channels** — Channel manager / OTA connections (Booking.com, Expedia, etc.).

- `optima-pms-pp-cli channels` — List channel manager connections

**departures** — Today's or future departures list.

- `optima-pms-pp-cli departures` — List departures for a date

**entities** — Generic OData entity access (any Priority form).

- `optima-pms-pp-cli entities create-entity` — Create an entity
- `optima-pms-pp-cli entities delete-entity` — Delete an entity by key
- `optima-pms-pp-cli entities get-entity-by-key` — Get a single entity by composite key
- `optima-pms-pp-cli entities get-subform` — Get a sub-form (related entity collection)
- `optima-pms-pp-cli entities list` — Returns the OData service document (every entity set with name + kind + URL).
- `optima-pms-pp-cli entities query-entity` — Reach any Priority entity (CUSTOMERS, ACCOUNTS, PART, etc.) with full OData query support.
- `optima-pms-pp-cli entities update-entity` — Update an entity by key

**folios** — Guest folios (charges, payments, balances).

- `optima-pms-pp-cli folios get` — Get a folio by key
- `optima-pms-pp-cli folios list` — List folios

**guests** — Guest profiles (CUSTOMERS or GUESTS per install).

- `optima-pms-pp-cli guests get` — Get a guest profile by key
- `optima-pms-pp-cli guests list` — Lists guest profiles (CUSTOMERS or GUESTS per install).

**in-house** — Manage in house

- `optima-pms-pp-cli in-house` — Computed: reservations checked-in and not yet checked-out.

**metadata** — Priority $metadata schema discovery and entity catalog.

- `optima-pms-pp-cli metadata` — Returns the full schema for the tenant (every entity, key, navigation property). On Optima tenants this can exceed 10MB.

**rates** — Rate plans (BAR, segments, channel mappings).

- `optima-pms-pp-cli rates` — List rate plans

**reservations** — Hotel reservations (arrivals, departures, in-house, folio holders). Maps to RESERVATIONS or HOTELRESV per install — resolve via `metadata fingerprint`.

- `optima-pms-pp-cli reservations get` — Get a reservation by key
- `optima-pms-pp-cli reservations list` — Lists reservations from the tenant's reservations entity (canonical name resolved via `metadata fingerprint`).
- `optima-pms-pp-cli reservations update` — Update a reservation

**rooms** — Room inventory and availability.

- `optima-pms-pp-cli rooms` — List rooms


### Finding the right command

When you know what you want to do but not which command does it, ask the CLI directly:

```bash
optima-pms-pp-cli which "<capability in your own words>"
```

`which` resolves a natural-language capability query to the best matching command from this CLI's curated feature index. Exit code `0` means at least one match; exit code `2` means no confident match — fall back to `--help` or use a narrower query.

## Recipes

### Pre-sale discovery on a new Optima prospect

```bash
optima-pms-pp-cli discovery brief --tenant prospect-a --out brief.md
```

Syncs the prospect's tenant, computes KPIs and the readiness score, and writes a Notion-pasteable markdown brief.

### Monday morning revenue roll-up across 3 properties

```bash
optima-pms-pp-cli kpis roll-up --tenants property-1,property-2,property-3 --agent --select tenant,reservations,adr,revpar
```

Runs occupancy/ADR/RevPAR queries against each tenant's local store and narrows to high-signal fields for an agent summary.

### Folio drift sweep before month-end close

```bash
optima-pms-pp-cli reconcile folios --since 30d --json
```

Flags every reservation whose folio total disagrees with OTA total, or whose folio is still open past departure date.

### Schema diff before integration release

```bash
optima-pms-pp-cli metadata diff --from snap-dev.xml --to snap-prod.xml --json
```

Compares two cached $metadata snapshots and reports added/removed entity sets so an integrator can verify sub-form dependencies before deploying.

### Generic OData query against any Priority form

```bash
optima-pms-pp-cli entities query-entity CUSTOMERS --agent
```

Reaches any entity set (CUSTOMERS, ACCOUNTS, PART, etc.) with full OData query support. Use when no curated hospitality command applies.

## Auth Setup

Priority OData supports Basic Auth, Personal Access Tokens (PAT — Basic header with the PAT as username and the literal string `PAT` as password), and OAuth2 PKCE Bearer (External ID module). The CLI accepts all three; PAT is the recommended path for server-to-server use.

Run `optima-pms-pp-cli doctor` to verify setup.

## Agent Mode

Add `--agent` to any command. Expands to: `--json --compact --no-input --no-color --yes`.

- **Pipeable** — JSON on stdout, errors on stderr
- **Filterable** — `--select` keeps a subset of fields. Dotted paths descend into nested structures; arrays traverse element-wise. Critical for keeping context small on verbose APIs:

  ```bash
  optima-pms-pp-cli arrivals --agent --select id,name,status
  ```
- **Previewable** — `--dry-run` shows the request without sending
- **Offline-friendly** — sync/search commands can use the local SQLite store when available
- **Non-interactive** — never prompts, every input is a flag
- **Explicit retries** — use `--idempotent` only when an already-existing create should count as success, and `--ignore-missing` only when a missing delete target should count as success

### Response envelope

Commands that read from the local store or the API wrap output in a provenance envelope:

```json
{
  "meta": {"source": "live" | "local", "synced_at": "...", "reason": "..."},
  "results": <data>
}
```

Parse `.results` for data and `.meta.source` to know whether it's live or local. A human-readable `N results (live)` summary is printed to stderr only when stdout is a terminal AND no machine-format flag (`--json`, `--csv`, `--compact`, `--quiet`, `--plain`, `--select`) is set — piped/agent consumers and explicit-format runs get pure JSON on stdout.

## Agent Feedback

When you (or the agent) notice something off about this CLI, record it:

```
optima-pms-pp-cli feedback "the --since flag is inclusive but docs say exclusive"
optima-pms-pp-cli feedback --stdin < notes.txt
optima-pms-pp-cli feedback list --json --limit 10
```

Entries are stored locally at `~/.local/share/optima-pms-pp-cli/feedback.jsonl`. They are never POSTed unless `OPTIMA_PMS_FEEDBACK_ENDPOINT` is set AND either `--send` is passed or `OPTIMA_PMS_FEEDBACK_AUTO_SEND=true`. Default behavior is local-only.

Write what *surprised* you, not a bug report. Short, specific, one line: that is the part that compounds.

## Output Delivery

Every command accepts `--deliver <sink>`. The output goes to the named sink in addition to (or instead of) stdout, so agents can route command results without hand-piping. Three sinks are supported:

| Sink | Effect |
|------|--------|
| `stdout` | Default; write to stdout only |
| `file:<path>` | Atomically write output to `<path>` (tmp + rename) |
| `webhook:<url>` | POST the output body to the URL (`application/json` or `application/x-ndjson` when `--compact`) |

Unknown schemes are refused with a structured error naming the supported set. Webhook failures return non-zero and log the URL + HTTP status on stderr.

## Named Profiles

A profile is a saved set of flag values, reused across invocations. Use it when a scheduled agent calls the same command every run with the same configuration - HeyGen's "Beacon" pattern.

```
optima-pms-pp-cli profile save briefing --json
optima-pms-pp-cli --profile briefing arrivals
optima-pms-pp-cli profile list --json
optima-pms-pp-cli profile show briefing
optima-pms-pp-cli profile delete briefing --yes
```

Explicit flags always win over profile values; profile values win over defaults. `agent-context` lists all available profiles under `available_profiles` so introspecting agents discover them at runtime.

## Exit Codes

| Code | Meaning |
|------|---------|
| 0 | Success |
| 2 | Usage error (wrong arguments) |
| 3 | Resource not found |
| 4 | Authentication required |
| 5 | API error (upstream issue) |
| 7 | Rate limited (wait and retry) |
| 10 | Config error |

## Argument Parsing

Parse `$ARGUMENTS`:

1. **Empty, `help`, or `--help`** → show `optima-pms-pp-cli --help` output
2. **Starts with `install`** → ends with `mcp` → MCP installation; otherwise → see Prerequisites above
3. **Anything else** → Direct Use (execute as CLI command with `--agent`)

## MCP Server Installation

1. Install the MCP server:
   ```bash
   go install github.com/mvanhorn/printing-press-library/library/travel/optima-pms/cmd/optima-pms-pp-mcp@latest
   ```
2. Register with Claude Code:
   ```bash
   claude mcp add optima-pms-pp-mcp -- optima-pms-pp-mcp
   ```
3. Verify: `claude mcp list`

## Direct Use

1. Check if installed: `which optima-pms-pp-cli`
   If not found, offer to install (see Prerequisites at the top of this skill).
2. Match the user query to the best command from the Unique Capabilities and Command Reference above.
3. Execute with the `--agent` flag:
   ```bash
   optima-pms-pp-cli <command> [subcommand] [args] --agent
   ```
4. If ambiguous, drill into subcommand help: `optima-pms-pp-cli <command> --help`.
