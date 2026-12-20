#!/bin/sh
# shellcheck source=scripts/common.sh
. "${0%/*}/common.sh"

[ "$#" -eq 5 ] && [ "$1" = --approved ] || fail ERR_CONSENT
repo=$2 name=$3 project=$4 scope=$5
for slug in "$name" "$project" "$scope"; do
  case "$slug" in ''|-*|*[!a-zA-Z0-9_-]*) fail ERR_ARGS ;; esac
done
case "$repo" in */*/*|*[!a-zA-Z0-9_./-]*|[-.]*|*/[-.]*|*/) fail ERR_ARGS ;; */*) ;; *) fail ERR_ARGS ;; esac
repo=${repo%.git}
for cli in gh git node npm vercel; do need "$cli" ERR_TOOL_MISSING; done
root=$(CDPATH='' cd -P "${0%/*}/.." 2>/dev/null && pwd) || fail ERR_PROJECT
umask 077
dest="$HOME/Projects/$name"
quiet mkdir -p "$HOME/Projects" || fail ERR_PROJECT
[ "$(gh repo view "$repo" --json visibility --jq .visibility 2>/dev/null)" = PRIVATE ] ||
  fail ERR_REPO_PRIVATE
if [ ! -d "$dest" ]; then
  quiet git clone -- "https://github.com/$repo.git" "$dest" || fail ERR_CLONE
fi
cd "$dest" 2>/dev/null || fail ERR_PROJECT
# Read the configured URL; get-url would apply any insteadOf rewrite.
origin=$(git config --get remote.origin.url 2>/dev/null) || fail ERR_CLONE
case "$origin" in "https://github.com/$repo"|"https://github.com/$repo.git") ;; *) fail ERR_CLONE ;; esac
[ "$(git rev-parse --show-toplevel 2>/dev/null)" = "$(pwd -P)" ] || fail ERR_CLONE
for file in .env .env.local .env.production .env.technically .vercel/project.json; do
  quiet git check-ignore -- "$file" || fail ERR_ENV_TRACKED
done
tracked=$(git ls-files -- ':(glob)**/.env*' .vercel 2>/dev/null) || fail ERR_ENV_TRACKED
[ -z "$tracked" ] || fail ERR_ENV_TRACKED

quiet vercel link --yes --project "$project" --scope "$scope" || fail ERR_VERCEL_LINK
if [ ! -e .env.local ]; then
  pull=$(mktemp -d "${TMPDIR:-/tmp}/technically-env.XXXXXX" 2>/dev/null) || fail ERR_PROJECT
  trap 'quiet rm -rf "$pull"' EXIT
  trap 'fail ERR_INTERRUPTED' HUP INT TERM
  quiet vercel env pull "$pull/env" --yes --environment=development --scope "$scope" || fail ERR_ENV_PULL
  node "$root/scripts/public-env.mjs" "$pull/env" .env.local || exit 1
  quiet rm -rf "$pull" || fail ERR_ENV_PULL
fi

for dir in .technically/scripts .agents/skills .claude/skills; do
  quiet mkdir -p "$dir" || fail ERR_PROJECT
done
quiet cp "$root/scripts/guard.sh" "$root/scripts/guard.mjs" "$root/scripts/verify.sh" \
  "$root/scripts/common.sh" .technically/scripts/ || fail ERR_PROJECT
for dir in .agents/skills .claude/skills; do
  for skill in "$root"/skills/*; do
    target="$dir/${skill##*/}"
    [ -e "$target" ] || quiet cp -R "$skill" "$target" || fail ERR_PROJECT
  done
done
for file in AGENTS.md CLAUDE.md; do
  [ -e "$file" ] || quiet cp "$root/template/$file" "$file" || fail ERR_PROJECT
done
hooks=$(git rev-parse --git-path hooks/pre-commit 2>/dev/null) || fail ERR_HOOK
# Respect existing custom hooks and settings.
if ! quiet git config --get core.hooksPath; then
  if [ ! -e "$hooks" ]; then
    { printf '%s\n' '#!/bin/sh' 'exec .technically/scripts/guard.sh --staged'; } > "$hooks" 2>/dev/null ||
      fail ERR_HOOK
    quiet chmod +x "$hooks" || fail ERR_HOOK
  elif ! quiet grep -F '.technically/scripts/guard.sh --staged' "$hooks"; then
    printf '%s\n' ERR_HOOK >&2
  fi
else
  printf '%s\n' ERR_HOOK >&2
fi
# Use the same port as the allowed auth callback. Check before the slow install.
quiet curl -s --max-time 2 http://localhost:3000/ && fail ERR_DEV_PORT
quiet npm install --no-fund || fail ERR_NPM_INSTALL
printf '%s\n' "$dest"

# Keep this command in its own terminal.
(
  count=0
  until quiet curl --fail --max-time 2 http://localhost:3000/; do
    count=$((count + 1))
    [ "$count" -lt 40 ] || { printf '%s\n' ERR_DEV >&2; exit 1; }
    sleep 1
  done
  quiet open http://localhost:3000/ || printf '%s\n' ERR_BROWSER >&2
) &
browser=$!
# Run the server in the background so stopping this script also stops the server.
npm run dev -- --port 3000 >/dev/null 2>&1 &
dev=$!
trap 'quiet kill "$browser" "$dev"; if [ -n "${pull:-}" ]; then quiet rm -rf "$pull"; fi' EXIT
trap 'exit 0' HUP INT TERM
wait "$dev" || fail ERR_DEV
