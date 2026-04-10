---
name: e2e-monitor-setup
description: >
  Sets up a new agentic E2E monitor for a web app. Use when Karma asks to create
  a new monitor, test suite, or E2E watcher for an app. Covers directory structure,
  all required files, poll.sh, Linear integration, Supabase status reporting, and
  tmux session bootstrap. Follows the exact pattern used by bumicerts-tests,
  hyperboards-tests, certified-tests, and hyperindex-tests.
---

# E2E Monitor Setup Skill

## Overview

Every monitor on this machine follows the same pattern:

1. A directory at `/Users/karma/<name>-tests/`
2. A `poll.sh` that runs every 30 min, invokes `pi` on new commits or failures
3. A `checklist.md` or `ui-instructions.md` that pi works through using `playwright-cli`
4. A `commit-check-instructions.md` that tells pi how to handle new commits
5. Status pushed to Supabase after every cycle
6. Linear issues filed on failures
7. A tmux session bootstrapped from `AGENTS.md`

---

## Step-by-step

### 1. Clarify with Karma before creating anything

Ask:
- What app URL is being monitored?
- What GitHub repo(s) to watch for commits? (can be none — health-only)
- What's the monitor name? (becomes `<name>-tests/` and tmux session `<name>-monitor`)
- What Linear project should failures go into?
- Does it need a health check (lightweight, every poll) vs full E2E (on commit)?
- Does it need a separate `ui-instructions.md` or just a `checklist.md`?

### 2. Create directory and files

```bash
mkdir -p /Users/karma/<name>-tests/helpers
cd /Users/karma/<name>-tests
npm init -y
```

**Required files:**

| File | Purpose |
|------|---------|
| `AGENTS.md` | Bootstrap instructions, what it tests, file map, Linear config |
| `checklist.md` | Checkbox test list — one item per assertion |
| `commit-check-instructions.md` | Steps pi follows on new commit detection |
| `poll.sh` | Polling loop — runs pi on commits/failures |
| `known-issues.json` | Tracks filed Linear issues `{ "signature": { "kar": "KAR-XX", "status": "open" } }` |
| `auth-session.json` | Saved playwright-cli session for logged-in state (created on first run) |

Optional:
- `ui-instructions.md` — explicit step-by-step playwright-cli flow (use when the checklist needs prose guidance)
- `health-check.sh` — lightweight curl check for every poll cycle
- `helpers/` — JS/TS helpers (OTP, validators, etc.)

---

### 3. poll.sh template

```bash
#!/bin/bash
# poll.sh — <Name> monitor polling loop

LOG="/tmp/<name>_check.log"
SHA_FILE="/tmp/<name>_last_sha.txt"
MONITOR_ID="<name>"
REPO="<org>/<repo>"
INTERVAL=1800

log() { echo "[$(date '+%Y-%m-%d %H:%M')] $1" | tee -a "$LOG"; }

push_status() {
  dotenvx run -f ~/.supabase.env -- node ~/bin/log-status.js "$1" 2>/dev/null
}

# Run full E2E on startup
log "🚀 Startup — running full E2E checklist"
pi --no-session --model claude-sonnet-4-5 -p "Run the full E2E checklist at /Users/karma/<name>-tests/checklist.md against <app-url> using playwright-cli. Log results to $LOG and push final status to Supabase."

while true; do
  new_sha=$(gh api "repos/${REPO}/commits/main" --jq '.sha' 2>/dev/null)

  if [ -z "$new_sha" ]; then
    log "❌ Failed to fetch latest SHA"
    bash ~/bin/notify.sh "$MONITOR_ID" "⚠️ *<Name>* — failed to fetch latest SHA"
    push_status "{\"monitor_id\":\"${MONITOR_ID}\",\"status\":\"error\",\"notes\":\"Failed to fetch SHA\"}"
    sleep "$INTERVAL"
    continue
  fi

  old_sha=$(cat "$SHA_FILE" 2>/dev/null || echo "")

  if [ -z "$old_sha" ]; then
    echo "$new_sha" > "$SHA_FILE"
    log "Initialized SHA: ${new_sha:0:8}"
    sleep "$INTERVAL"
    continue
  fi

  if [ "$new_sha" != "$old_sha" ]; then
    log "🆕 NEW COMMIT: ${new_sha:0:8} (was ${old_sha:0:8})"
    echo "$new_sha" > "$SHA_FILE"
    bash ~/bin/clear-error.sh "$MONITOR_ID"
    pi --no-session --model claude-haiku-4-5 -p "New commit on ${REPO}: ${new_sha:0:8}. Read /Users/karma/<name>-tests/commit-check-instructions.md and execute all steps."
  else
    log "✅ No new commits. SHA: ${new_sha:0:8}"
    bash ~/bin/clear-error.sh "$MONITOR_ID"
    push_status "{\"monitor_id\":\"${MONITOR_ID}\",\"status\":\"ok\",\"last_commit_sha\":\"${new_sha:0:8}\",\"last_commit_repo\":\"${REPO}\",\"notes\":\"No new commits — skipping E2E run\"}"
  fi

  sleep "$INTERVAL"
done
```

If there's no repo to watch (health-only monitor), simplify: remove SHA logic, run health-check.sh every cycle, invoke pi on failure.

---

### 4. commit-check-instructions.md template

```markdown
# Commit Check Instructions

## Step 1 — Fetch diff
gh api repos/<org>/<repo>/compare/<old_sha>...<new_sha> \
  | python3 -c "import sys,json; d=json.load(sys.stdin); [print(f['status'],f['filename']) for f in d['files']]"

## Step 2 — Decide whether to run

Skip if changes are only: README, docs, .github/, assets, comments.
Run if changes touch: auth, pages, components, API routes, package.json, ATProto files.

## Step 3 — Run checklist
playwright-cli against <app-url>
Use test account: bumicerts-e2e-test@sharebot.net / bumicerts-test-2026 (mail.tm)
Load auth session: /Users/karma/<name>-tests/auth-session.json

## Step 4 — File failures
For each ❌ item:
1. Check /Users/karma/<name>-tests/known-issues.json for signature "<section>|<label>"
2. If open issue exists — skip filing, note it
3. If not — file Linear issue, add to known-issues.json

pi-linear-tools issue create --title "❌ <description>" --team KAR --project "<project>"

## Step 5 — Push status to Supabase
dotenvx run -f ~/.supabase.env -- node ~/bin/log-status.js '{ ... }'
```

---

### 5. checklist.md conventions

- One `- [ ]` per assertion
- Group by page/flow with `## N. Section Name` headers
- Include exact expected text, URLs, element descriptions
- Mark known issues inline with `⚠️ Known issue — <KAR-XX>`
- Include OTP instructions in the checklist if auth is required:

```markdown
## OTP Helper
- Test email: `bumicerts-e2e-test@sharebot.net`
- mail.tm password: `bumicerts-test-2026`
- Get token: POST https://api.mail.tm/token with address+password
- Get OTP: GET https://api.mail.tm/messages with Bearer token — code is in `intro` field
```

---

### 6. known-issues.json format

```json
{
  "ui|Homepage title mismatch": { "kar": "KAR-42", "status": "open" },
  "ui|OTP field missing": { "kar": "KAR-43", "status": "resolved" }
}
```

Signature format: `"<type>|<check label>"` where type is `ui`, `schema`, `api`, etc.

---

### 7. AGENTS.md structure

Every AGENTS.md must have:
- **What This Is** — one-paragraph description
- **What It Tests** — bullet list of test types and intervals
- **Files** table
- **Bootstrap** section with exact commands to start the session
- **Linear** section with team and project

---

### 8. Supabase status payload fields

```json
{
  "monitor_id": "<name>",
  "status": "ok | failing | error",
  "last_run": "<ISO timestamp>",
  "last_run_outcome": "passed | failed | skipped",
  "last_commit_sha": "<short sha>",
  "last_commit_message": "<message>",
  "last_commit_repo": "<org/repo>",
  "checks_total": 42,
  "checks_passed": 40,
  "checks_failed": 2,
  "linear_issues_filed": ["KAR-XX"],
  "notes": "<brief summary>"
}
```

---

### 9. Auth session setup

On first run, pi signs in manually and saves the session:

```bash
playwright-cli open <app-url> --persistent --profile=/Users/karma/<name>-tests/auth-profile
# ... sign in steps ...
playwright-cli state-save /Users/karma/<name>-tests/auth-session.json
```

On subsequent runs, load it:
```bash
playwright-cli open <app-url>
playwright-cli state-load /Users/karma/<name>-tests/auth-session.json
```

---

### 10. Update dorjiphalang AGENTS.md

After setup, add the new session to the Known Sessions table in `/Users/karma/dorjiphalang/AGENTS.md`:

```markdown
| `<name>-monitor` | <App> E2E monitoring | `/Users/karma/<name>-tests/` | `<name>-tests/AGENTS.md` |
```

---

## Test account (shared across all monitors)

| Field | Value |
|-------|-------|
| Email | `bumicerts-e2e-test@sharebot.net` |
| mail.tm password | `bumicerts-test-2026` |
| Handle | `bumicerts-e2e-test.certified.one` |
| DID | `did:plc:d2qoiftoh5x3m7eqaeezu36e` |
| PDS | `https://certified.one` |
| Credentials file | `/Users/karma/bumicerts-tests/test-email-account.json` |

---

## Key binaries

| Binary | Purpose |
|--------|---------|
| `playwright-cli` | Browser automation |
| `pi` | Invoke Claude agent |
| `pi-linear-tools` | File Linear issues |
| `dotenvx run -f ~/.supabase.env -- node ~/bin/log-status.js` | Push status to Supabase |
| `bash ~/bin/notify.sh <monitor_id> "<message>"` | Send Telegram alert |
| `bash ~/bin/clear-error.sh <monitor_id>` | Clear error state |
| `gh api` | GitHub API calls |
