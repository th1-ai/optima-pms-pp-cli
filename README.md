# Optima PMS CLI

**A Priority OData CLI that auto-discovers any Optima hotel install's actual schema, syncs locally, and answers the hospitality questions no single API call covers.**

Optima PMS hospitality form names vary per customer install. This CLI fingerprints whatever a given tenant exposes, syncs reservations and folios and channels into a local SQLite store, and ships sales-discovery and operations features (`discovery score`, `discovery brief`, `reconcile folios`, `kpis roll-up`) you can't get from a generic OData client.

Learn more at [Optima PMS](https://www.priority-software.com/hospitality-management/optima-pms/).

## Install

The recommended path installs both the `optima-pms-pp-cli` binary and the `pp-optima-pms` agent skill (Claude Code, Codex, Cursor, Gemini CLI, GitHub Copilot, and other agents supported by the upstream [`skills`](https://github.com/vercel-labs/skills) CLI) in one shot:

```bash
npx -y @mvanhorn/printing-press-library install optima-pms
```

For CLI only (no skill):

```bash
npx -y @mvanhorn/printing-press-library install optima-pms --cli-only
```

For skill only — installs the skill into the same agents as the default command above, but skips the CLI binary (use this to update or reinstall just the skill):

```bash
npx -y @mvanhorn/printing-press-library install optima-pms --skill-only
```

To constrain the skill install to one or more specific agents (repeatable — agent names match the [`skills`](https://github.com/vercel-labs/skills) CLI):

```bash
npx -y @mvanhorn/printing-press-library install optima-pms --agent claude-code
npx -y @mvanhorn/printing-press-library install optima-pms --agent claude-code --agent codex
```

### Without Node (Go fallback)

If `npx` isn't available (no Node, offline), install the CLI directly via Go (requires Go 1.26.4 or newer):

```bash
go install github.com/mvanhorn/printing-press-library/library/travel/optima-pms/cmd/optima-pms-pp-cli@latest
```

This installs the CLI only — no skill.

### Pre-built binary

Download a pre-built binary for your platform from the [latest release](https://github.com/mvanhorn/printing-press-library/releases/tag/optima-pms-current). On macOS, clear the Gatekeeper quarantine: `xattr -d com.apple.quarantine <binary>`. On Unix, mark it executable: `chmod +x <binary>`.

<!-- pp-hermes-install-anchor -->
## Install for Hermes

Install the CLI binary first. The installer writes binaries to a per-user managed bin directory by default: `$HOME/.local/bin` on macOS/Linux and `%LOCALAPPDATA%\Programs\PrintingPress\bin` on Windows.

```bash
npx -y @mvanhorn/printing-press-library install optima-pms --cli-only
```

Then install the focused Hermes skill.

From the Hermes CLI:

```bash
hermes skills install mvanhorn/printing-press-library/cli-skills/pp-optima-pms --force
```

Inside a Hermes chat session:

```bash
/skills install mvanhorn/printing-press-library/cli-skills/pp-optima-pms --force
```

Restart the Hermes session or gateway if the newly installed skill is not visible immediately.

## Install for OpenClaw
Install both the CLI binary and the focused OpenClaw skill. The installer defaults binaries to a per-user bin directory (`$HOME/.local/bin` on macOS/Linux, `%LOCALAPPDATA%\Programs\PrintingPress\bin` on Windows):

```bash
npx -y @mvanhorn/printing-press-library install optima-pms --agent openclaw
```

Restart the OpenClaw session or gateway if the newly installed skill is not visible immediately.

## Use with Claude Desktop

This CLI ships an [MCPB](https://github.com/modelcontextprotocol/mcpb) bundle — Claude Desktop's standard format for one-click MCP extension installs (no JSON config required).

To install:

1. Download the `.mcpb` for your platform from the [latest release](https://github.com/mvanhorn/printing-press-library/releases/tag/optima-pms-current).
2. Double-click the `.mcpb` file. Claude Desktop opens and walks you through the install.
3. Fill in `PRIORITY_PAT` when Claude Desktop prompts you.

Requires Claude Desktop 1.0.0 or later. Pre-built bundles ship for macOS Apple Silicon (`darwin-arm64`) and Windows (`amd64`, `arm64`); for other platforms, use the manual config below.

<details>
<summary>Manual JSON config (advanced)</summary>

If you can't use the MCPB bundle (older Claude Desktop, unsupported platform), install the MCP binary and configure it manually.


```bash
go install github.com/mvanhorn/printing-press-library/library/travel/optima-pms/cmd/optima-pms-pp-mcp@latest
```

Add to your Claude Desktop config (`~/Library/Application Support/Claude/claude_desktop_config.json`):

```json
{
  "mcpServers": {
    "optima-pms": {
      "command": "optima-pms-pp-mcp",
      "env": {
        "PRIORITY_PAT": "<your-key>"
      }
    }
  }
}
```

</details>

## Authentication

Priority OData supports Basic Auth, Personal Access Tokens (PAT — Basic header with the PAT as username and the literal string `PAT` as password), and OAuth2 PKCE Bearer (External ID module). The CLI accepts all three; PAT is the recommended path for server-to-server use.

## Known Gaps

**Curated hospitality commands require a real Optima tenant.** Optima PMS is a hospitality module layered onto Priority ERP. The public Priority demo (`usdemo`) is the generic ERP demo and does not include the hospitality forms (`HOTELRESV`, `HOTELGUESTS`, `HOTELROOMS`, `HOTELRATES`, `HOTELFOLIO`, `OTACHANS`). Against the demo, the following commands return HTTP 404 because the underlying entities don't exist on that tenant:

- `reservations list/get/update`
- `guests list/get`
- `rooms list`
- `rates list`
- `folios list/get`
- `channels list`
- `arrivals`, `departures`, `in-house`, `availability`

Against any **real Optima customer tenant** (where the hospitality module is installed), these commands resolve to whichever canonical form names that install uses. Run `metadata fingerprint --tenant <name>` first to discover the actual form names for the tenant — the resulting name-map gates every curated command.

The generic OData surface — `entities list`, `entities query-entity <ENTITY>`, `entities get-entity-by-key`, `entities create-entity`, `entities update-entity`, `entities delete-entity`, `entities get-subform`, `entities extfiles` — works against **any** Priority tenant (demo, customer install, on-prem) and is verified live.

## Quick Start

```bash
# Save a Personal Access Token. For the public Priority demo, instead export PRIORITY_USERNAME=apidemo and PRIORITY_PASSWORD=123 and set OPTIMA_PMS_BASE_URL=https://t.eu.priority-connect.online/odata/Priority/tabbtd38.ini/usdemo.
optima-pms-pp-cli auth set-token YOUR_PAT_TOKEN_HERE

# Verify auth, base URL, and rate-limit headroom before any other work.
optima-pms-pp-cli doctor --json

# List every entity set this tenant exposes. On the demo this is ~3,500 entities; on a real Optima tenant this includes the hospitality forms.
optima-pms-pp-cli entities list --json

# Probe the cached schema for canonical hospitality form names. The cached XML lives at ~/.optima-pms-pp-cli/metadata/<tenant>.xml.
optima-pms-pp-cli metadata fingerprint --tenant usdemo --json

# Compute the readiness composite from the local store. On hospitality tenants this is the discovery thesis; on generic ERP tenants this returns a no-data envelope.
optima-pms-pp-cli discovery score --tenant usdemo --json

```

## Unique Features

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

## Usage

Run `optima-pms-pp-cli --help` for the full command reference and flag list.

## Commands

### arrivals

Today's or future arrivals list.

- **`optima-pms-pp-cli arrivals`** - Computed view of reservations whose arrival date matches the given date
(defaults to today). Joins reservations to guests, rooms, and rates from
the local store; falls through to live OData if local store is stale.

### availability

Room availability check.

- **`optima-pms-pp-cli availability`** - Check room availability for a date range

### batch

OData $batch multi-request operations.

- **`optima-pms-pp-cli batch`** - OData $batch endpoint. Send multipart/mixed body with N sub-requests; receive
N sub-responses. Useful for atomic multi-entity operations or for staying
under the 100 req/min throttle.

### channels

Channel manager / OTA connections (Booking.com, Expedia, etc.).

- **`optima-pms-pp-cli channels`** - List channel manager connections

### departures

Today's or future departures list.

- **`optima-pms-pp-cli departures`** - List departures for a date

### entities

Generic OData entity access (any Priority form).

- **`optima-pms-pp-cli entities create-entity`** - Create an entity
- **`optima-pms-pp-cli entities delete-entity`** - Delete an entity by key
- **`optima-pms-pp-cli entities get-entity-by-key`** - Get a single entity by composite key
- **`optima-pms-pp-cli entities get-subform`** - Get a sub-form (related entity collection)
- **`optima-pms-pp-cli entities list`** - Returns the OData service document (every entity set with name + kind + URL).
On the demo tenant this returns ~3,500 entities; on Optima tenants it
includes hospitality forms layered on top.
- **`optima-pms-pp-cli entities query-entity`** - Reach any Priority entity (CUSTOMERS, ACCOUNTS, PART, etc.) with full OData
query support. Use when no curated hospitality command applies.
- **`optima-pms-pp-cli entities update-entity`** - Update an entity by key

### folios

Guest folios (charges, payments, balances).

- **`optima-pms-pp-cli folios get`** - Get a folio by key
- **`optima-pms-pp-cli folios list`** - List folios

### guests

Guest profiles (CUSTOMERS or GUESTS per install).

- **`optima-pms-pp-cli guests get`** - Get a guest profile by key
- **`optima-pms-pp-cli guests list`** - Lists guest profiles (CUSTOMERS or GUESTS per install).

### in-house

Manage in house

- **`optima-pms-pp-cli in-house`** - Computed: reservations checked-in and not yet checked-out.

### metadata

Priority $metadata schema discovery and entity catalog.

- **`optima-pms-pp-cli metadata`** - Returns the full schema for the tenant (every entity, key, navigation property).
On Optima tenants this can exceed 10MB. The CLI caches per tenant for
subsequent fingerprint/diff operations.

### rates

Rate plans (BAR, segments, channel mappings).

- **`optima-pms-pp-cli rates`** - List rate plans

### reservations

Hotel reservations (arrivals, departures, in-house, folio holders). Maps to RESERVATIONS or HOTELRESV per install — resolve via `metadata fingerprint`.

- **`optima-pms-pp-cli reservations get`** - Get a reservation by key
- **`optima-pms-pp-cli reservations list`** - Lists reservations from the tenant's reservations entity (canonical name
resolved via `metadata fingerprint`). Supports OData filters for arrival
date, status, channel, rate plan, and guest.
- **`optima-pms-pp-cli reservations update`** - Update a reservation

### rooms

Room inventory and availability.

- **`optima-pms-pp-cli rooms`** - List rooms


## Output Formats

```bash
# Human-readable table (default in terminal, JSON when piped)
optima-pms-pp-cli arrivals

# JSON for scripting and agents
optima-pms-pp-cli arrivals --json

# Filter to specific fields
optima-pms-pp-cli arrivals --json --select id,name,status

# Dry run — show the request without sending
optima-pms-pp-cli arrivals --dry-run

# Agent mode — JSON + compact + no prompts in one flag
optima-pms-pp-cli arrivals --agent
```

## Agent Usage

This CLI is designed for AI agent consumption:

- **Non-interactive** - never prompts, every input is a flag
- **Pipeable** - `--json` output to stdout, errors to stderr
- **Filterable** - `--select id,name` returns only fields you need
- **Previewable** - `--dry-run` shows the request without sending
- **Explicit retries** - add `--idempotent` to create retries and `--ignore-missing` to delete retries when a no-op success is acceptable
- **Confirmable** - `--yes` for explicit confirmation of destructive actions
- **Piped input** - write commands can accept structured input when their help lists `--stdin`
- **Offline-friendly** - sync/search commands can use the local SQLite store when available
- **Agent-safe by default** - no colors or formatting unless `--human-friendly` is set

Exit codes: `0` success, `2` usage error, `3` not found, `4` auth error, `5` API error, `7` rate limited, `10` config error.

## Health Check

```bash
optima-pms-pp-cli doctor
```

Verifies configuration, credentials, and connectivity to the API.

## Configuration

Config file: `~/.config/optima-pms-pp-cli/config.toml`

Static request headers can be configured under `headers`; per-command header overrides take precedence.

Environment variables:

| Name | Kind | Required | Description |
| --- | --- | --- | --- |
| `PRIORITY_PAT` | per_call | Yes | Set to your API credential. |

### agentcookie (optional)

If you use agentcookie to sync secrets across machines, this CLI auto-adopts agentcookie-managed credentials with no extra setup. When the daemon writes to this CLI's config, `optima-pms-pp-cli doctor` reports `agentcookie: detected` and `auth-status` labels the source as `agentcookie`. Skip this section if you don't use agentcookie - the CLI works the same as any other.

## Troubleshooting
**Authentication errors (exit code 4)**
- Run `optima-pms-pp-cli doctor` to check credentials
- Verify the environment variable is set: `echo $PRIORITY_PAT`
**Not found errors (exit code 3)**
- Check the resource ID is correct
- Run the `list` command to see available items

### API-specific
- **HTTP 401 from every command** — Set PRIORITY_PAT (recommended) or PRIORITY_USERNAME plus PRIORITY_PASSWORD. For PAT auth the Authorization header is Basic with PAT-as-username plus literal PAT as password — the CLI handles that wrapper automatically.
- **HTTP 429 throttled** — Priority caps at 100 calls/min/user and 15 concurrent. Use --rate-limit 1.5 (calls per second) on sync to stay under the limit.
- **reservations list returns entity-not-found** — Your tenant's hospitality form is not literally named RESERVATIONS. Run metadata fingerprint to resolve it and consult the name-map at ~/.optima-pms-pp-cli/fingerprints/<tenant>.json.
- **$metadata response is empty or huge** — Priority $metadata can exceed 10MB. Use --timeout 3m on any command that triggers metadata fetch; cache the XML once so fingerprint and diff are instant.

## Sources & Inspiration

This CLI was built by studying these projects and resources:

- [**cloudbeds-api-python**](https://github.com/cloudbeds/cloudbeds-api-python) — Python
- [**Uffe-Code/go-odata**](https://github.com/Uffe-Code/go-odata) — Go
- [**zhevron/odata**](https://github.com/zhevron/odata) — TypeScript
- [**Soontao/light-odata**](https://github.com/Soontao/light-odata) — TypeScript
- [**odata2ts/odata2ts**](https://github.com/odata2ts/odata2ts) — TypeScript
- [**MyAllocator/myallocator-pms-php**](https://github.com/MyAllocator/myallocator-pms-php) — PHP
- [**olegromanchuk/hotelito**](https://github.com/olegromanchuk/hotelito) — Go

Generated by [CLI Printing Press](https://github.com/mvanhorn/cli-printing-press)
