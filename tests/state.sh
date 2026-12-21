#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "${0%/*}/.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
TECHNICALLY_HOME="$fixture/home"
export TECHNICALLY_HOME
state() { "$root/scripts/state.sh" "$@"; }
page="$TECHNICALLY_HOME/progress.html"

expect_fail() {
  code=$1
  shift
  if "$@" >"$fixture/out" 2>"$fixture/err"; then
    printf 'Should have failed: %s\n' "$*" >&2
    exit 1
  fi
  grep -Fxq "$code" "$fixture/err" || { printf 'Expected %s for: %s\n' "$code" "$*" >&2; exit 1; }
}
has() { grep -Fq -- "$1" "$page" || { printf 'Progress page is missing: %s\n' "$1" >&2; exit 1; }; }
lacks() { if grep -Fq -- "$1" "$page"; then printf 'Progress page should not contain: %s\n' "$1" >&2; exit 1; fi; }

# Allowed keys round-trip; everything else is refused.
for key in visual approved login hello path project slug repo scope ref live idea later now link label; do
  state set "$key" "value-$key"
  [ "$(state get "$key")" = "\"value-$key\"" ]
done
state set phase setup
state set phase building
[ "$(state get phase)" = '"building"' ]
expect_fail ERR_STATE state set phase shipping
expect_fail ERR_STATE state set token abc
expect_fail ERR_STATE state set password abc
expect_fail ERR_STATE state set hello
expect_fail ERR_STATE state set hello a b
expect_fail ERR_ARGS state nonsense
[ "$(state get missing)" = null ]

# Files stay owner-only.
[ -n "$(find "$TECHNICALLY_HOME" -prune -perm 0700)" ] || { printf '%s\n' 'The folder is not owner-only' >&2; exit 1; }
[ -n "$(find "$TECHNICALLY_HOME/setup-state.json" -perm 0600)" ] || { printf '%s\n' 'The state file is not owner-only' >&2; exit 1; }

# start and finish record timing, clear the current action and name the steps.
state set now 'Signing in'
state start 0 2026-01-01T00:00:00Z
[ "$(state get now)" = null ]
state finish 0 2026-01-01T00:00:05Z
expect_fail ERR_STATE state start 10
expect_fail ERR_STATE state start x
expect_fail ERR_STATE state finish 1 not-a-date
state start 1 2026-01-01T00:00:10Z
expect_fail ERR_STATE state finish 1 2026-01-01T00:00:09Z
state finish 1 2026-01-01T00:00:20Z
state finish 1 2026-01-01T00:00:40Z
state log | grep -Fq '"name": "Where to set up"'
state log | grep -Fq '"seconds": 10'
[ "$(state log | grep -c '"step"')" -eq 2 ]

# The progress page shows the nine setup steps and escapes saved values.
state set approved '<script>alert(1)</script>'
state start 2 2026-01-01T00:00:30Z
state set now 'Check "this" & <that>'
state set link 'https://github.com/login'
state set label 'Open GitHub'
"$root/scripts/progress.sh" >/dev/null
for title in 'Where to set up' 'Computer check' 'Setup approval' 'Tools' 'GitHub' 'Vercel' \
  'First save point' 'First launch' 'You&#39;re set up'; do
  has "<span class=\"ti\">$title</span>"
done
[ "$(grep -o 'class="ti"' "$page" | wc -l | tr -d ' ')" -eq 9 ]
has '1 / 9'
has '&#60;script&#62;alert(1)&#60;/script&#62;'
lacks '<script>alert(1)'
has 'Check &#34;this&#34; &#38; &#60;that&#62;'
has 'href="https://github.com/login"'
has 'http-equiv="refresh"'
lacks 'Next: your first project'

# Unsafe links are dropped.
state set link 'javascript:alert(1)'
state set hello 'javascript:alert(2)'
"$root/scripts/progress.sh" >/dev/null
lacks 'href="javascript:'

# Finished state: hello link and the next step.
state set hello 'https://hello-technically.vercel.app'
for step in 2 3 4 5 6 7 8 9; do
  state start "$step" 2026-01-01T00:01:00Z
  state finish "$step" 2026-01-01T00:02:00Z
done
"$root/scripts/progress.sh" >/dev/null
has "🎉 You're set up"
has 'href="https://hello-technically.vercel.app"'
has 'Next: your first project'
has '9 / 9'
lacks 'http-equiv="refresh"'
printf '%s\n' 'state tests passed'
