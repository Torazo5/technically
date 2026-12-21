#!/bin/sh
# Read-only checkup for returning users. Existing CLI sessions may contact their providers.
# shellcheck source=scripts/common.sh
. "${0%/*}/common.sh"

[ "$#" -eq 0 ] || fail ERR_ARGS
if quiet node -e 'process.exit(Number(process.versions.node.split(".")[0]) >= 24 ? 0 : 1)' && quiet npm --version; then
  printf '%s\n' 'node ready'
else
  printf '%s\n' 'node needed'
fi
# Avoid invoking Apple's Git shim when it would prompt to install tools.
git_path=$(command -v git 2>/dev/null)
if [ -n "$git_path" ] && { [ "$git_path" != /usr/bin/git ] || [ "$(uname -s 2>/dev/null)" != Darwin ] ||
  quiet xcode-select -p; }; then
  printf '%s\n' 'git ready'
else
  printf '%s\n' 'git needed'
fi
for cli in gh vercel supabase; do
  if command -v "$cli" >/dev/null 2>&1; then
    printf '%s ready\n' "$cli"
  else
    printf '%s needed\n' "$cli"
  fi
done
for cli in gh vercel supabase; do
  command -v "$cli" >/dev/null 2>&1 || continue
  case "$cli" in
    gh) set -- gh auth status --hostname github.com ;;
    vercel) set -- vercel whoami ;;
    supabase) set -- supabase whoami ;;
  esac
  if "$@" </dev/null >/dev/null 2>&1; then
    printf '%s signed-in\n' "$cli"
  else
    printf '%s sign-in-needed\n' "$cli"
  fi
done

# The saved hello link is a JSON string, or null before the first launch.
hello=$(node "${0%/*}/state.mjs" get hello 2>/dev/null)
hello=${hello#\"}
hello=${hello%\"}
case "$hello" in
  https://?*)
    case "${hello#https://}" in
      *[!A-Za-z0-9./_~%?=\&+-]*) printf '%s\n' 'hello missing' ;;
      *)
        if quiet curl -fsSL --proto =https --proto-redir =https --max-time 10 -o /dev/null -- "$hello"; then
          printf '%s\n' 'hello reachable'
        else
          printf '%s\n' 'hello unreachable'
        fi
        ;;
    esac
    ;;
  *) printf '%s\n' 'hello missing' ;;
esac

for dir in "$HOME"/Projects/*/; do
  [ -d "$dir" ] || continue
  dir=${dir%/}
  project=${dir##*/}
  case "$project" in hello-technically|*[!a-zA-Z0-9._-]*) continue ;; esac
  printf 'project %s\n' "$project"
done
exit 0
