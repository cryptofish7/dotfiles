#!/bin/bash
# Commit and push local dotfiles changes. Safe to run unattended (LaunchAgent) or by hand.
# One line per run goes to ~/Library/Logs/dotfiles-sync.log.
# --scheduled (the LaunchAgent): skip unless the last successful sync was 13 or more days ago,
# which makes the weekly launchd trigger a two-week cadence. A manual run always syncs.

set -uo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG="$HOME/Library/Logs/dotfiles-sync.log"
OMP_MCP="$HOME/.omp/agent/mcp.json"
STAMP="$HOME/.local/state/dotfiles-sync/last-success"

scheduled=false
case "${1:-}" in
  --scheduled) scheduled=true ;;
  "") ;;
  *) echo "usage: sync.sh [--scheduled]" >&2; exit 2 ;;
esac

mkdir -p "$(dirname "$LOG")"

log() {
  printf '%s %s\n' "$(date +%Y-%m-%dT%H:%M:%S%z)" "$*" >>"$LOG"
}

fail() {
  echo "dotfiles-sync: $*" >&2
  log "FAIL $*"
  exit 1
}

# Log success and record today's date in the stamp the --scheduled check reads.
succeed() {
  log "OK $*"
  if ! { mkdir -p "$(dirname "$STAMP")" && date +%Y-%m-%d >"$STAMP"; }; then
    log "WARN cannot write $STAMP"
  fi
}

# Scheduled runs skip when the last success is under 13 days old. The day count is rounded so a
# DST shift cannot change it; an unreadable or future stamp does not block a sync.
if $scheduled && [ -r "$STAMP" ] && read -r last <"$STAMP"; then
  if last_s="$(date -j -f '%Y-%m-%d %H:%M:%S' "$last 12:00:00" +%s 2>/dev/null)"; then
    now_s="$(date -j -f '%Y-%m-%d %H:%M:%S' "$(date +%Y-%m-%d) 12:00:00" +%s)"
    age=$(((now_s - last_s + 43200) / 86400))
    if [ "$now_s" -ge "$last_s" ] && [ "$age" -lt 13 ]; then
      log "SKIP last sync $last"
      exit 0
    fi
  fi
fi

# Run a git command quietly; on failure log its first output line and exit.
run() {
  local out
  if ! out="$("$@" 2>&1)"; then
    fail "$* :: $(printf '%s' "$out" | head -n 1)"
  fi
}

# launchd jobs normally inherit the session's ssh-agent socket; fall back to asking launchd.
if [ -z "${SSH_AUTH_SOCK:-}" ]; then
  SSH_AUTH_SOCK="$(launchctl getenv SSH_AUTH_SOCK 2>/dev/null || true)"
  [ -n "$SSH_AUTH_SOCK" ] && export SSH_AUTH_SOCK
fi

cd "$DOTFILES" || fail "cannot cd to $DOTFILES"

if [ -f "$OMP_MCP" ] && ! cmp -s "$OMP_MCP" config/omp/mcp.json; then
  cp "$OMP_MCP" config/omp/mcp.json || fail "cannot copy $OMP_MCP"
fi

status="$(git status --porcelain)" || fail "git status failed"
if [ -z "$status" ]; then
  # Retry a push that failed on an earlier run (offline, auth).
  if [ -n "$(git rev-list '@{u}..HEAD' 2>/dev/null)" ]; then
    run git pull --rebase --autostash -q
    run git push -q
    succeed "pushed earlier commits"
  else
    succeed "no changes"
  fi
  exit 0
fi

run git add -A

# Secret guard: scan added lines of the staged diff. Patterns are anchored so prose such as
# "task-specific" does not trip the sk- rule.
secret_patterns=(
  '(^|[^A-Za-z0-9_-])sk-(ant-)?[A-Za-z0-9_-]{20,}'
  '(^|[^A-Za-z0-9])xox[abpr]-[A-Za-z0-9-]{10,}'
  '(^|[^A-Za-z0-9])(ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})'
  'AKIA[0-9A-Z]{16}'
  '-----BEGIN [A-Z ]*PRIVATE KEY-----'
  'hooks\.slack\.com/services/'
  '"token"[[:space:]]*[:=][[:space:]]*"[^"]{20,}'
)
grep_args=()
for p in "${secret_patterns[@]}"; do grep_args+=(-e "$p"); done

# Each added line, prefixed with its file and a tab.
added="$(git diff --cached -U0 --no-color | awk '/^\+\+\+ /{f=substr($0,7); next} /^\+/{print f "\t" substr($0,2)}')"
if hits="$(printf '%s\n' "$added" | grep -E "${grep_args[@]}")"; then
  files="$(printf '%s\n' "$hits" | cut -f1 | sort -u | paste -sd, -)"
  git reset -q
  fail "secret guard: $(printf '%s\n' "$hits" | wc -l | tr -d ' ') likely secret line(s) in $files; nothing committed"
fi

changed="$(git diff --cached --name-only)"
count="$(printf '%s\n' "$changed" | wc -l | tr -d ' ')"
summary="$(printf '%s\n' "$changed" | head -n 3 | paste -sd, - | sed 's/,/, /g')"
[ "$count" -gt 3 ] && summary="$summary +$((count - 3)) more"

run git commit -q -m "sync: $(date +%Y-%m-%dT%H:%M:%S%z) $summary"
if ! out="$(git pull --rebase --autostash -q 2>&1)"; then
  git rebase --abort >/dev/null 2>&1
  fail "git pull --rebase :: $(printf '%s' "$out" | head -n 1) (commit kept locally)"
fi
run git push -q

succeed "$count path(s): $summary"
