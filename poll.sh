#!/bin/bash
# poll.sh — Hypercerts Scaffold monitor polling loop
# Watches hypercerts-org/hypercerts-scaffold-atproto every 30 min.
# Invokes Claude only on new commits.

LOG="/tmp/hyperscaffold_check.log"
SHA_FILE="/tmp/hyperscaffold_last_sha.txt"
MONITOR_ID="hyperscaffold"
REPO="hypercerts-org/hypercerts-scaffold-atproto"
INTERVAL=1800

log() { echo "[$(date '+%Y-%m-%d %H:%M')] $1" | tee -a "$LOG"; }

push_status() {
  dotenvx run -f ~/.supabase.env -- node ~/bin/log-status.js "$1" 2>/dev/null
}

# Run full E2E on startup
log "🚀 Startup — running full E2E checklist"
pi --no-session --model claude-sonnet-4-5 -p "Run the full E2E checklist at /Users/karma/hyperscaffold-monitor/checklist.md against https://hypercerts-scaffold.vercel.app using playwright-cli. Load the saved auth session at /Users/karma/hyperscaffold-monitor/auth-session.json. Log results to $LOG and push final status to Supabase using: dotenvx run -f ~/.supabase.env -- node ~/bin/log-status.js"

while true; do
  # Fetch latest SHA
  new_sha=$(gh api "repos/${REPO}/commits/main" --jq '.sha' 2>/dev/null)

  if [ -z "$new_sha" ]; then
    log "❌ Failed to fetch latest SHA from GitHub"
    bash ~/bin/notify.sh "$MONITOR_ID" "⚠️ *Hypercerts Scaffold* — failed to fetch latest SHA from GitHub"
    push_status "{\"monitor_id\":\"${MONITOR_ID}\",\"status\":\"error\",\"notes\":\"Failed to fetch SHA from GitHub\"}"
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
    log "🆕 NEW COMMIT detected: ${new_sha:0:8} (was ${old_sha:0:8})"
    echo "$new_sha" > "$SHA_FILE"
    bash ~/bin/clear-error.sh "$MONITOR_ID"

    pi --no-session --model claude-haiku-4-5 -p "New commit on ${REPO}: ${new_sha:0:8}. Read /Users/karma/hyperscaffold-monitor/commit-check-instructions.md and execute all steps exactly including pushing status to Supabase."
  else
    log "✅ No new commits. SHA unchanged: ${new_sha:0:8}"
    bash ~/bin/clear-error.sh "$MONITOR_ID"
    push_status "{\"monitor_id\":\"${MONITOR_ID}\",\"status\":\"ok\",\"last_commit_sha\":\"${new_sha:0:8}\",\"last_commit_repo\":\"${REPO}\",\"notes\":\"No new commits — skipping E2E run\"}"
  fi

  sleep "$INTERVAL"
done
