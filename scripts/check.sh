#!/bin/sh
# Read-only probes. Existing CLI sessions may contact their providers.
# shellcheck source=scripts/common.sh
. "${0%/*}/common.sh"

[ "$(uname -s 2>/dev/null)" = Darwin ] || fail ERR_OS
printf '%s\n' 'OS macOS'
if quiet node -e 'process.exit(Number(process.versions.node.split(".")[0]) >= 24 ? 0 : 1)' && quiet npm --version; then
  printf '%s\n' 'node ready'
else
  printf '%s\n' 'node needed'
fi
# Avoid invoking Apple's Git shim when it would prompt to install tools.
git_path=$(command -v git 2>/dev/null)
if [ -n "$git_path" ] && { [ "$git_path" != /usr/bin/git ] || quiet xcode-select -p; }; then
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
