# hyperscaffold-monitor

> **This is the scaffold.** Every monitor on this machine is a copy of this repo. If you're setting up a new monitor, start here. If you're reading a monitor that isn't this one, this is what it was built from.

---

## What This Monitor Does

Watches [`hypercerts-org/hypercerts-scaffold-atproto`](https://github.com/hypercerts-org/hypercerts-scaffold-atproto) for new commits every 30 minutes and runs a full E2E test suite against [hypercerts-scaffold.vercel.app](https://hypercerts-scaffold.vercel.app) when meaningful changes are detected.

It's not just a test runner. It's a self-contained agent loop that:

- Detects commits via GitHub API
- Diffs the changed files and decides whether to run (skips docs-only changes)
- Runs a full E2E checklist using `playwright-cli` with a saved auth session
- Files failures to Linear automatically, with deduplication
- Pushes structured status to Supabase after every run
- Sends Telegram alerts on errors and failures

---

## How It Works

### The Loop — `poll.sh`

Everything starts from `poll.sh`. It runs forever inside a tmux session:

```
startup → full E2E run
  └─ every 30 min:
       fetch latest SHA from GitHub
       compare to last known SHA
       if changed → run commit check
       if unchanged → push "ok" status to Supabase, sleep
```

On **startup**, it always runs the full checklist once regardless of commit state — to establish a baseline.

On each **poll cycle**, it compares the latest commit SHA to the one stored in `/tmp/hyperscaffold_last_sha.txt`. If they differ, it hands off to `pi` with `commit-check-instructions.md`.

### Commit Diffing — `commit-check-instructions.md`

When a new commit is detected, pi doesn't just blindly run the full suite. It first fetches the diff between the old and new SHA via the GitHub API and classifies the changes:

**Skip** if only: `*.md`, docs, `.github/` CI config, assets (`*.png`, `*.svg`)

**Run full E2E** if any: auth files, pages/components, API routes, ATProto lexicon files, `package.json` behaviour changes

This prevents the suite from running on every README edit.

### E2E Execution — `checklist.md`

The checklist is the source of truth for what gets tested. It covers:

- Email OTP auth flow end-to-end (via `mail.tm` API)
- Homepage (authenticated state)
- Hypercerts list
- Hypercert detail view
- Delete with confirmation modal
- Create hypercert — full 5-step wizard
- Edit hypercert
- Add Contribution, Measurement, Evidence, Evaluation
- Profile page
- Error states and validation

Auth is handled by loading a saved `playwright-cli` session from `auth-session.json`. If the session is expired, pi re-authenticates via email OTP and saves a fresh session.

### Failure Filing — Linear + `known-issues.json`

Each ❌ in the checklist is matched against `known-issues.json` using a signature like `"ui|<check label>"`. If the issue is already tracked as `"status": "open"`, it's skipped. If it's new, pi files it to Linear:

- Team: `KAR`
- Project: `HyperScaffold E2E workflow`

The issue ID is written back to `known-issues.json` so we never double-file the same failure.

### Status Reporting — Supabase

After every run (pass, fail, or skip), pi pushes a structured JSON payload to Supabase via `~/bin/log-status.js`. The payload includes:

```json
{
  "monitor_id": "hyperscaffold",
  "status": "ok | failing | error",
  "last_run_outcome": "passed | failed | skipped",
  "last_commit_sha": "...",
  "checks_total": 42,
  "checks_passed": 42,
  "checks_failed": 0,
  "misc_data": {
    "failed_checks": ["Section — check description"]
  }
}
```

`failed_checks` is consumed by **Class Captain** (see below) for the daily digest.

### Telegram Alerts — `~/bin/notify.sh`

On error (e.g. failed to fetch SHA, E2E failures), `poll.sh` calls `notify.sh` which routes a message through the Telegram bridge running in `dorjiphalang`. Karma gets pinged directly.

---

## File Reference

| File | Purpose |
|------|---------|
| `poll.sh` | The main loop. Runs forever. Start this to start the monitor. |
| `checklist.md` | Full E2E checklist. The ground truth for what gets tested. |
| `commit-check-instructions.md` | Instructions pi follows when a new commit is detected — diff, decide, execute. |
| `FEATURES.md` | Full feature inventory of the app, discovered via playwright-cli exploration. |
| `AGENTS.md` | Bootstrap instructions for pi when starting this tmux session. |
| `auth-session.json` | Saved playwright-cli session (logged-in state). Auto-refreshed when expired. |
| `known-issues.json` | Deduplication map for Linear issues. Prevents re-filing the same failure. |

---

## The Bigger Picture — `dorjiphalang`

This monitor doesn't run in isolation. It's one node in a fleet managed by `dorjiphalang` — the orchestration session running permanently on this Mac mini.

### What `dorjiphalang` Is

`dorjiphalang` is the command center tmux session. It runs the **Telegram bridge**, which means Karma talks to pi from his phone through it, and pi can push alerts back. It's also the session that has visibility into every other running monitor.

### How It Manages This Monitor

Every monitor — including this one — runs in its own named tmux session. `dorjiphalang` can:

**Inspect a monitor's live output:**
```bash
tmux capture-pane -pt hyperscaffold-monitor:0
```

**Tail its log:**
```bash
tail -f /tmp/hyperscaffold_check.log
```

**Restart the session cleanly:**
```bash
bash /Users/karma/dorjiphalang/bootstrap.sh --restart=hyperscaffold-monitor
```

The `bootstrap.sh` script kills the session if it's running, spins up a fresh one, starts `pi`, and `pi` auto-reads `AGENTS.md` and follows the **Bootstrap** section — which means it runs `poll.sh`. No manual intervention needed.

**Check all sessions at once:**
```bash
bash /Users/karma/dorjiphalang/bootstrap.sh --check
```

### How This Monitor Reports Back

Two channels:

1. **Supabase** — every run pushes structured status. `class-captain` (the daily 7:30am BTT digest session) reads from Supabase and summarises all monitors' health in a single Telegram message.

2. **Telegram directly** — on errors and failures, `notify.sh` sends an alert immediately via the bridge in `dorjiphalang`.

### The Full Fleet

| Session | What It Watches |
|---------|----------------|
| `hyperscaffold-monitor` | `hypercerts-org/hypercerts-scaffold-atproto` |
| `bumicerts-monitor` | `GainForest/atproto-packages` |
| `hyperboards-test` | `hypercerts-org/hyperboards` + lexicon |
| `hyperindex-test` | Hyperindex GraphQL health |
| `certified-monitor` | Certified.app UI health |
| `class-captain` | Aggregates all monitors → daily digest |
| `dorjiphalang` | Telegram bridge + orchestration |

`dorjiphalang` is the only session Karma directly interacts with. Everything else reports through it.

---

## Starting This Monitor

```bash
# Start the tmux session manually
tmux new-session -ds hyperscaffold-monitor
tmux send-keys -t hyperscaffold-monitor "cd /Users/karma/hyperscaffold-monitor && pi" Enter

# Or use dorjiphalang's bootstrap (preferred)
bash /Users/karma/dorjiphalang/bootstrap.sh --restart=hyperscaffold-monitor
```

Once `pi` starts in the session, it reads `AGENTS.md` and runs `poll.sh` automatically.

---

## Test Account

| Field | Value |
|-------|-------|
| Email | `bumicerts-e2e-test@sharebot.net` |
| mail.tm password | `bumicerts-test-2026` |
| Handle | `bumicerts-e2e-test.certified.one` |
| DID | `did:plc:d2qoiftoh5x3m7eqaeezu36e` |
| PDS | `https://certified.one` |

OTP retrieval:
```bash
# 1. Get token
curl -X POST https://api.mail.tm/token \
  -H "Content-Type: application/json" \
  -d '{"address":"bumicerts-e2e-test@sharebot.net","password":"bumicerts-test-2026"}'

# 2. Get messages
curl https://api.mail.tm/messages \
  -H "Authorization: Bearer <token>"

# 3. Find message with "Hypercerts Scaffold" in subject — OTP is in the `intro` field
```
