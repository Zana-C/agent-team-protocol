#!/usr/bin/env bash
# Agent Team Protocol: validate the coordination files.
#
# Usage:
#   bash agent_team/check.sh [--quiet] [DIR]   check DIR (default: the folder of this script)
#   bash agent_team/check.sh --hook            Claude Code Stop hook mode (exit 2 on errors, see INTEGRATION_GUIDE)
#
# Environment:
#   AGENT_TEAM_BASE   git ref used for the append-only check (default: HEAD; in CI use the target branch)
#
# Errors (exit 1, or 2 in hook mode): broken log headers, log entries without a test status, duplicate IDs,
# table rows without a detail card, and lines removed from AGENT_LOG.md that were not moved to log_archive/.
# Warnings never fail the check. The script only reads files; it changes nothing.
set -uo pipefail

QUIET=false
HOOK=false
DIR=""
for arg in "$@"; do
  case "$arg" in
    --quiet) QUIET=true ;;
    --hook) HOOK=true; QUIET=true ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    -*) echo "Unknown option: $arg" >&2; exit 1 ;;
    *) DIR="$arg" ;;
  esac
done

if [ "$HOOK" = true ] && [ ! -t 0 ]; then
  input="$(cat)"
  # Do not block a stop that is already a reaction to this hook.
  if printf '%s' "$input" | grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
    exit 0
  fi
fi

[ -n "$DIR" ] || DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR" || { echo "Cannot open $DIR" >&2; exit 1; }

ERRORS=0
WARNINGS=0
ERRLIST=""
err()  { ERRORS=$((ERRORS + 1)); ERRLIST="${ERRLIST}ERROR: $*"$'\n'; echo "ERROR: $*"; }
warn() { WARNINGS=$((WARNINGS + 1)); echo "WARN:  $*"; }

# Print "LINE<TAB>TEXT" for every line outside HTML comments (templates live inside comments).
# Reads the file given as $1, or stdin when $1 is "-".
visible() {
  awk '
    /<!--/ { c = 1 }
    { if (!c) printf "%d\t%s\n", NR, $0 }
    /-->/  { c = 0 }
  ' "$1"
}

# 1. Required files
for f in PROJECT_PROFILE.md STATE.md BOARD.md AGENT_LOG.md DECISIONS.md AVOID.md AGENT_QUESTIONS.md TEST_FINDINGS.md; do
  [ -f "$f" ] || err "missing file: $f (run init.sh)"
done

# 2. Log entries: header format, test status, order, size
if [ -f AGENT_LOG.md ]; then
  header_re='^### [0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}( [+-][0-9]{4})? - [a-z0-9]+(-[a-z0-9]+)*$'
  prev_ts=""
  in_entry=false
  entry_line=0
  has_status=false
  close_entry() {
    if [ "$in_entry" = true ] && [ "$has_status" = false ]; then
      err "AGENT_LOG.md:$entry_line entry has no '**Test status:**' line"
    fi
  }
  while IFS=$'\t' read -r n line; do
    case "$line" in
      "### "*)
        close_entry
        in_entry=true; entry_line=$n; has_status=false
        if ! printf '%s\n' "$line" | grep -Eq "$header_re"; then
          err "AGENT_LOG.md:$n header must be '### YYYY-MM-DD HH:MM +ZZZZ - <agent-id>': $line"
        else
          ts="$(printf '%s' "$line" | cut -c5-20)"
          if [ -n "$prev_ts" ] && [[ "$ts" < "$prev_ts" ]]; then
            warn "AGENT_LOG.md:$n entry is older than the one before it (new entries go at the end)"
          fi
          prev_ts="$ts"
        fi
        ;;
      *"**Test status:**"*) has_status=true ;;
    esac
  done < <(visible AGENT_LOG.md)
  close_entry

  lines=$(wc -l < AGENT_LOG.md)
  if [ "$lines" -gt 400 ]; then
    warn "AGENT_LOG.md has $lines lines; move old entries to log_archive/ (guide, section 10)"
  fi
fi

# 3. Numbered IDs: unique, sequential, and every table row has a detail card
check_ids() {
  local file="$1" prefix="$2" table="$3" width="$4"
  [ -f "$file" ] || return
  local cards rows dups expected id num
  cards="$(visible "$file" | cut -f2 | grep -Eo "^### ${prefix}-[0-9]+" | sed 's/^### //')"
  dups="$(printf '%s\n' "$cards" | grep -v '^$' | sort | uniq -d)"
  for id in $dups; do err "$file: duplicate ID $id"; done
  expected=1
  for id in $cards; do
    num=$((10#${id#"${prefix}"-}))
    if [ "$num" -ne "$expected" ]; then
      warn "$file: expected $(printf "%s-%0${width}d" "$prefix" "$expected") but found $id (numbers are sequential and never reused)"
    fi
    expected=$((num + 1))
  done
  if [ "$table" = true ]; then
    rows="$(visible "$file" | cut -f2 | grep -Eo "^\| *${prefix}-[0-9]+ *\|" | tr -d '| ')"
    for id in $rows; do
      printf '%s\n' "$cards" | grep -qx "$id" || err "$file: $id is in the table but has no '### $id' card"
    done
    for id in $cards; do
      printf '%s\n' "$rows" | grep -qx "$id" || warn "$file: card $id has no row in the table"
    done
  fi
}
check_ids AGENT_QUESTIONS.md Q true 3
check_ids TEST_FINDINGS.md T true 3
check_ids DECISIONS.md D false 1
check_ids AVOID.md A false 1

# 4. Append-only log: every entry line in the base version must still exist in the log or in log_archive/
if command -v git >/dev/null 2>&1 && git rev-parse --is-inside-work-tree >/dev/null 2>&1 && [ -f AGENT_LOG.md ]; then
  base="${AGENT_TEAM_BASE:-HEAD}"
  if git rev-parse --verify -q "$base" >/dev/null && git cat-file -e "$base:./AGENT_LOG.md" 2>/dev/null; then
    removed=0
    while IFS= read -r line; do
      [ -n "${line//[[:space:]]/}" ] || continue
      grep -qFx -- "$line" AGENT_LOG.md && continue
      [ -d log_archive ] && grep -rqFx -- "$line" log_archive && continue
      removed=$((removed + 1))
      [ "$removed" -le 5 ] && err "AGENT_LOG.md: line removed or edited since $base: $line"
    done < <(git show "$base:./AGENT_LOG.md" | visible - | cut -f2- | awk '/^### / { e = 1 } e')
    [ "$removed" -gt 5 ] && err "AGENT_LOG.md: $((removed - 5)) more removed or edited lines (the log is append-only)"
  fi
fi

# 5. Stale or unfilled files (warnings only)
if [ -f BOARD.md ] && date -d "2000-01-01" +%s >/dev/null 2>&1; then
  now=$(date +%s)
  while IFS=$'\t' read -r n line; do
    printf '%s' "$line" | grep -q '| *Active *|' || continue
    stamp="$(printf '%s' "$line" | grep -Eo '[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}( [+-][0-9]{4})?' | tail -1)"
    [ -n "$stamp" ] || continue
    ts_then=$(date -d "$stamp" +%s 2>/dev/null) || continue
    if [ $((now - ts_then)) -gt 86400 ]; then
      warn "BOARD.md:$n row is Active but older than 24 hours; set it to Done or Idle if the work stopped"
    fi
  done < <(visible BOARD.md)
fi
[ -f STATE.md ] && grep -q 'YYYY-MM-DD HH:MM' STATE.md && warn "STATE.md has never been filled in"
[ -f PROJECT_PROFILE.md ] && grep -qF '[...]' PROJECT_PROFILE.md && warn "PROJECT_PROFILE.md still has [...] placeholders"

# Result
if [ "$ERRORS" -gt 0 ]; then
  if [ "$HOOK" = true ]; then
    printf 'agent_team/check.sh found %d error(s). Fix them before finishing:\n%s' "$ERRORS" "$ERRLIST" >&2
    exit 2
  fi
  echo "check.sh: $ERRORS error(s), $WARNINGS warning(s)"
  exit 1
fi
[ "$QUIET" = true ] || echo "check.sh: OK ($WARNINGS warning(s))"
exit 0
