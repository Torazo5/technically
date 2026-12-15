#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "${0%/*}/.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
cd "$fixture"
git init -q

reject() {
  code=$1
  shift
  if "$root/scripts/guard.sh" "$@" >result.log 2>&1; then
    printf 'Guard should have blocked %s\n' "$code" >&2
    exit 1
  fi
  grep -Fx "$code" result.log
}

# The value is synthetic. Build it without embedding a key-shaped value in this repository.
printf '%s%s%s\n' sb_ secret_ this_is_a_planted_value > tracked.txt
git add tracked.txt
printf 'clean working copy\n' > tracked.txt
reject ERR_GUARD_SECRET --staged
if grep -q 'this_is_a_planted_value' result.log; then exit 1; fi
git add tracked.txt

mkdir -p supabase/migrations
sql=supabase/migrations/0001_fixture.sql
printf 'create table public.widget (id int primary key);\n' > "$sql"
git add "$sql"
reject ERR_GUARD_RLS --local

printf 'alter table public.widget enable row level security;\n' >> "$sql"
git add "$sql"
"$root/scripts/guard.sh" --local

# Exercise the hosted catalog result contract without using a real account.
mkdir bin
printf '%s\n' '#!/bin/sh' 'printf "%s\n" "[{\"open_tables\":true}]"' > bin/supabase
chmod +x bin/supabase
PATH="$fixture/bin:$PATH" reject ERR_GUARD_RLS
printf '%s\n' '#!/bin/sh' 'printf "%s\n" "[{\"open_tables\":false}]"' > bin/supabase
PATH="$fixture/bin:$PATH" "$root/scripts/guard.sh"
