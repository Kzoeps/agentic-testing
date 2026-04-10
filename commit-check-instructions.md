# Commit Check Instructions
> Run when poll.sh detects a new commit on `hypercerts-org/hypercerts-scaffold-atproto`

---

## Step 1 — Fetch the diff

```bash
gh api repos/hypercerts-org/hypercerts-scaffold-atproto/compare/<old_sha>...<new_sha> \
  | python3 -c "
import sys, json
d = json.load(sys.stdin)
for f in d['files']:
    print(f['status'], f['filename'])
"
```

---

## Step 2 — Decide whether to run

**Skip** if changes are only:
- `*.md`, `CHANGELOG`, docs
- `.github/` (CI config, workflows)
- `*.png`, `*.svg`, assets
- Comments-only changes

**Run full E2E** if changes touch:
- Auth files (login, OTP, session)
- Any page or component (`/app`, `/pages`, `/components`)
- API routes or server actions
- ATProto integration (`/lexicon`, collection names, record schemas)
- `package.json` version bumps that affect behaviour

---

## Step 3 — If skipping

Log and stop:
```
[timestamp] ⏭️  Skipping E2E — docs/minor only. Files: <list>
```

---

## Step 4 — If running, execute the checklist

Read and work through `/Users/karma/hyperscaffold-monitor/checklist.md` against `https://hypercerts-scaffold.vercel.app` using `playwright-cli`.

**Auth:** load saved session first:
```bash
playwright-cli open https://hypercerts-scaffold.vercel.app
playwright-cli state-load /Users/karma/hyperscaffold-monitor/auth-session.json
```

If session is expired, sign in fresh via email OTP:
- Email: `bumicerts-e2e-test@sharebot.net`
- Get OTP: `POST https://api.mail.tm/token` → `GET https://api.mail.tm/messages` → find "Hypercerts Scaffold" subject → code in `intro` field
- After signing in: `playwright-cli state-save /Users/karma/hyperscaffold-monitor/auth-session.json`

---

## Step 5 — File failures to Linear

For each ❌ item:
1. Check `/Users/karma/hyperscaffold-monitor/known-issues.json` for signature `"ui|<check label>"`
2. If found with `"status": "open"` — skip filing, note existing issue
3. If not found — file and add to `known-issues.json`

```bash
pi-linear-tools issue create --title "❌ <description>" --team KAR --project "HyperScaffold E2E workflow"
```

Add to `known-issues.json`:
```json
{ "ui|<check label>": { "kar": "KAR-XX", "status": "open" } }
```

---

## Step 6 — Log outcome

Append to `/tmp/hyperscaffold_check.log`:
```
[timestamp] ▶️  Running full E2E — <commit message>
[timestamp] ✅ All checks passed
```
or:
```
[timestamp] ❌ <N> failures — filed: KAR-XX, KAR-YY
```

---

## Step 7 — Push status to Supabase

Include `failed_checks` inside `misc_data` — this powers the "Failed checks" list in Class Captain.

```bash
dotenvx run -f ~/.supabase.env -- node ~/bin/log-status.js '{
  "monitor_id": "hyperscaffold",
  "status": "ok | failing | error",
  "last_run": "<ISO timestamp>",
  "last_run_outcome": "passed | failed | skipped",
  "last_commit_sha": "<short sha>",
  "last_commit_message": "<message>",
  "last_commit_repo": "hypercerts-org/hypercerts-scaffold-atproto",
  "checks_total": <N>,
  "checks_passed": <N>,
  "checks_failed": <N>,
  "linear_issues_filed": [],
  "misc_data": {
    "failed_checks": ["Section name — check description", "..."]
  },
  "notes": "<summary>"
}'
```

`failed_checks` should be an array of strings, one per failed ❌ item, in the format `"Section — check label"`. Leave as empty array `[]` if all passed.
