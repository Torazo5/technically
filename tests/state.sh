#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "${0%/*}/.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
TECHNICALLY_HOME="$fixture/home"
export TECHNICALLY_HOME
state() { "$root/scripts/state.sh" "$@"; }
file="$TECHNICALLY_HOME/setup-state.json"

expect_fail() {
  code=$1
  shift
  if "$@" >"$fixture/out" 2>"$fixture/err"; then
    printf 'Should have failed: %s\n' "$*" >&2
    exit 1
  fi
  grep -Fxq "$code" "$fixture/err" || { printf 'Expected %s for: %s\n' "$code" "$*" >&2; exit 1; }
}

# Allowed keys round-trip; everything else is refused.
for key in approved login hello path project slug repo scope ref live idea later; do
  state set "$key" "value-$key"
  [ "$(state get "$key")" = "\"value-$key\"" ]
done
for key in visual now link label; do expect_fail ERR_STATE state set "$key" abc; done
state set phase setup
state set phase building
[ "$(state get phase)" = '"building"' ]
expect_fail ERR_STATE state set phase shipping
expect_fail ERR_STATE state set token abc
expect_fail ERR_STATE state set password abc
expect_fail ERR_STATE state set hello
expect_fail ERR_STATE state set hello a b
expect_fail ERR_ARGS state nonsense
expect_fail ERR_ARGS state progress
[ "$(state get missing)" = null ]

# Files stay owner-only.
[ -n "$(find "$TECHNICALLY_HOME" -prune -perm 0700)" ] || { printf '%s\n' 'The folder is not owner-only' >&2; exit 1; }
[ -n "$(find "$TECHNICALLY_HOME/setup-state.json" -perm 0600)" ] || { printf '%s\n' 'The state file is not owner-only' >&2; exit 1; }

# start and finish record timing and name the steps.
state start 0 2026-01-01T00:00:00Z
state finish 0 2026-01-01T00:00:05Z
expect_fail ERR_STATE state start 9
expect_fail ERR_STATE state start 10
expect_fail ERR_STATE state start x
expect_fail ERR_STATE state finish 1 not-a-date
state start 1 2026-01-01T00:00:10Z
expect_fail ERR_STATE state finish 1 2026-01-01T00:00:09Z
state finish 1 2026-01-01T00:00:20Z
state finish 1 2026-01-01T00:00:40Z
state log | grep -Fq '"name": "Computer check"'
state log | grep -Fq '"seconds": 10'
[ "$(state log | grep -c '"step"')" -eq 2 ]

# Files from before version 2 convert when read, and reading never writes.
names() { state log | sed -n 's/.*"name": "\(.*\)",/\1/p' | paste -sd, -; }
cat >"$file" <<'JSON'
{"details":{"visual":"browser","now":"x","link":"x","label":"x","login":"me","mystery":"kept"},
"steps":{"0":{"started":0,"finished":1000},"1":{"started":0,"finished":99000},"2":{"started":0,"finished":2000},
"3":{"started":5000},"4":null,"5":"odd","12":{"started":0,"finished":1},"weird":{"started":0,"finished":1}}}
JSON
printf '%s\n' '[{"step":1,"name":"Where to set up","seconds":99}]' >"$TECHNICALLY_HOME/setup-log.json"
cp "$file" "$fixture/old.json"
cp "$TECHNICALLY_HOME/setup-log.json" "$fixture/old-log.json"
state show >"$fixture/shown"
[ "$(state get login)" = '"me"' ]
[ "$(state get mystery)" = '"kept"' ]
for key in visual now link label; do [ "$(state get "$key")" = null ]; done
[ "$(names)" = 'Resume,Computer check' ]
cmp "$file" "$fixture/old.json"
cmp "$TECHNICALLY_HOME/setup-log.json" "$fixture/old-log.json"

# Saving keeps the converted steps, and reading again does not shift them twice.
state set login me
state show | cmp - "$fixture/shown"
cmp "$file" "$fixture/shown"
grep -Fq '"version": 2' "$file"
state finish 2 1970-01-01T00:00:08Z
[ "$(names)" = 'Resume,Computer check,Setup approval' ]
state log | cmp - "$TECHNICALLY_HOME/setup-log.json"
[ "$(state log | sed -n 's/.*"seconds": //p' | paste -sd, -)" = 1,2,3 ]

# A finished old setup stays finished.
all="Resume,Computer check,Setup approval,Tools,GitHub,Vercel,First save point,First launch,You're set up"
steps=
for step in 0 1 2 3 4 5 6 7 8 9; do steps="$steps${steps:+,}\"$step\":{\"started\":0,\"finished\":1000}"; done
printf '{"details":{"phase":"building"},"steps":{%s}}\n' "$steps" >"$file"
[ "$(names)" = "$all" ]
state set phase building
[ "$(names)" = "$all" ]

printf '%s\n' '{broken' >"$file"
for command in show log; do expect_fail ERR_STATE state "$command"; done
printf '%s\n' 'state tests passed'
