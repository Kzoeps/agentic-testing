# AGENTS.md — hyperscaffold-monitor

## What This Is

E2E monitor for [Hypercerts Scaffold](https://hypercerts-scaffold.vercel.app) — ATProto-native hypercerts creation and management app. Monitors `hypercerts-org/hypercerts-scaffold-atproto` for new commits and runs full E2E tests covering auth, cert creation, contributions, measurements, evidence, and evaluations.

- **App:** https://hypercerts-scaffold.vercel.app
- **Repo watched:** `hypercerts-org/hypercerts-scaffold-atproto`
- **Interval:** 30 minutes
- **Log:** `/tmp/hyperscaffold_check.log`

---

## What It Tests

### Every 30 minutes — Commit Check
Fetch latest SHA from `hypercerts-org/hypercerts-scaffold-atproto/main`. If no change, skip. If new commit, run full E2E.

### On New Commit — Full E2E Suite
- Auth: email OTP sign-in flow
- Hypercerts list loads (user-scoped)
- Create hypercert (5-step wizard)
- Hypercert detail page
- Add contribution, measurement, evidence, evaluation
- Edit hypercert
- Delete with confirmation modal

---

## Files

| File | Purpose |
|------|---------|
| `AGENTS.md` | This file — bootstrap + overview |
| `FEATURES.md` | Full feature inventory discovered via playwright-cli |
| `checklist.md` | Full E2E test checklist |
| `commit-check-instructions.md` | Steps pi follows on new commit detection |
| `poll.sh` | Polling loop — runs every 30 min |
| `known-issues.json` | Tracks filed Linear issues to avoid duplicates |
| `auth-session.json` | Saved playwright-cli session (logged-in state) |

---

## Bootstrap

**When starting this session:**

1. Read this entire AGENTS.md
2. Run the polling loop:
   ```bash
   bash /Users/karma/hyperscaffold-monitor/poll.sh
   ```
3. Done. The script handles everything — polling every 30 min, invoking pi on new commits, pushing status to Supabase, and sending Telegram alerts on new errors.

---

## Test Account

| Field | Value |
|-------|-------|
| Email | `bumicerts-e2e-test@sharebot.net` |
| mail.tm password | `bumicerts-test-2026` |
| Handle | `bumicerts-e2e-test.certified.one` |
| DID | `did:plc:d2qoiftoh5x3m7eqaeezu36e` |
| PDS | `https://certified.one` |

OTP flow: POST `https://api.mail.tm/token` with address+password → GET `https://api.mail.tm/messages` with Bearer token → code is in `intro` field of first message matching "Hypercerts Scaffold".

---

## Linear

- Team: `KAR`
- Project: `HyperScaffold E2E workflow`
- Issues filed automatically on E2E failures
