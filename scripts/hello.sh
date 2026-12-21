#!/bin/sh
# The first save point and first launch: a tiny static page in ~/Projects/hello-technically.
# Each subcommand is safe to re-run.
# shellcheck source=scripts/common.sh
. "${0%/*}/common.sh"

[ "$#" -eq 1 ] || fail ERR_ARGS
case "$1" in create|save|launch) ;; *) fail ERR_ARGS ;; esac
root=$(CDPATH='' cd -P "${0%/*}/.." 2>/dev/null && pwd) || fail ERR_PROJECT
page="$root/template-hello/index.html"
[ -f "$page" ] || fail ERR_PROJECT
umask 077
name=hello-technically
dest="$HOME/Projects/$name"
subject='My first save point'

# The folder is ours when it only holds the page files or starts with our first commit.
own() {
  [ -d "$dest" ] && [ ! -L "$dest" ] || return 1
  if [ -d "$dest/.git" ] &&
    [ "$(git -C "$dest" log --max-parents=0 --format=%s 2>/dev/null | tail -n 1)" = "$subject" ]; then
    return 0
  fi
  for entry in "$dest"/* "$dest"/.[!.]* "$dest"/..?*; do
    [ -e "$entry" ] || [ -L "$entry" ] || continue
    case "${entry##*/}" in
      .git|.gitignore) ;;
      index.html) cmp -s "$entry" "$page" || return 1 ;;
      *) return 1 ;;
    esac
  done
}

# save and launch need a finished create.
ready() {
  own || fail ERR_HELLO_MISSING
  cd "$dest" 2>/dev/null || fail ERR_PROJECT
  [ -d .git ] || fail ERR_HELLO_MISSING
  quiet git rev-parse -q --verify HEAD || fail ERR_HELLO_MISSING
}

case "$1" in
  create)
    need git ERR_TOOL_MISSING
    quiet mkdir -p "$HOME/Projects" || fail ERR_PROJECT
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      own || fail ERR_HELLO_EXISTS
    else
      quiet mkdir "$dest" || fail ERR_PROJECT
    fi
    cd "$dest" 2>/dev/null || fail ERR_PROJECT
    [ -e index.html ] || quiet cp "$page" index.html || fail ERR_PROJECT
    if [ ! -e .gitignore ]; then
      printf '%s\n' .vercel/ '.env*' .DS_Store > .gitignore 2>/dev/null || fail ERR_PROJECT
    fi
    [ -d .git ] || quiet git init -q -b main || fail ERR_PROJECT
    [ "$(git rev-parse --show-toplevel 2>/dev/null)" = "$(pwd -P)" ] || fail ERR_PROJECT
    if ! quiet git rev-parse -q --verify HEAD; then
      [ -n "$(git config user.name 2>/dev/null)" ] && [ -n "$(git config user.email 2>/dev/null)" ] ||
        fail ERR_GIT_IDENTITY
      quiet git add -- index.html .gitignore || fail ERR_SAVE
      quiet git -c commit.gpgsign=false commit -q -m "$subject" || fail ERR_SAVE
    fi
    printf '%s\n' "$dest"
    ;;

  save)
    for cli in gh git; do need "$cli" ERR_TOOL_MISSING; done
    ready
    login=$(gh api user --jq .login 2>/dev/null) || fail ERR_GITHUB_SIGNIN
    case "$login" in ''|-*|*[!a-zA-Z0-9-]*) fail ERR_GITHUB_SIGNIN ;; esac
    repo="$login/$name"
    visibility() { gh repo view "$repo" --json visibility --jq .visibility 2>/dev/null; }
    # Read the configured URL; get-url would apply any insteadOf rewrite.
    origin=$(git config --get remote.origin.url 2>/dev/null)
    if [ -z "$origin" ]; then
      if quiet gh repo view "$repo" --json visibility; then
        # Left from an earlier try. Never push to a repo that isn't private.
        [ "$(visibility)" = PRIVATE ] || fail ERR_REPO_PRIVATE
        quiet git remote add origin "https://github.com/$repo.git" || fail ERR_PUSH
      else
        quiet gh repo create "$name" --private --source . --remote origin --push </dev/null ||
          fail ERR_REPO_CREATE
      fi
      origin=$(git config --get remote.origin.url 2>/dev/null)
    fi
    case "$origin" in
      "https://github.com/$repo"|"https://github.com/$repo.git") ;;
      "git@github.com:$repo"|"git@github.com:$repo.git") ;;
      "ssh://git@github.com/$repo"|"ssh://git@github.com/$repo.git") ;;
      *) fail ERR_HELLO_REMOTE ;;
    esac
    [ "$(visibility)" = PRIVATE ] || fail ERR_REPO_PRIVATE
    quiet git push -q -u origin main </dev/null || fail ERR_PUSH
    printf '%s\n' "https://github.com/$repo"
    ;;

  launch)
    need vercel ERR_TOOL_MISSING
    ready
    quiet git check-ignore -q -- .vercel/project.json || fail ERR_ENV_TRACKED
    log=$(mktemp "${TMPDIR:-/tmp}/technically-launch.XXXXXX" 2>/dev/null) || fail ERR_PROJECT
    trap 'quiet rm -f "$log"' EXIT
    trap 'fail ERR_INTERRUPTED' HUP INT TERM
    # stdout is the deployment URL. The production alias is only reported on stderr.
    out=$(vercel deploy --prod --yes </dev/null 2>"$log") || fail ERR_DEPLOY
    deployment=$(printf '%s\n' "$out" | grep '^https://' | tail -n 1)
    prod=$(LC_ALL=C sed -n 's|.*Aliased: *\(https://[A-Za-z0-9.-]*\).*|\1|p' "$log" | head -n 1)
    url=${prod:-$deployment}
    case "$url" in
      https://*.*) ;;
      *) fail ERR_DEPLOY ;;
    esac
    case "${url#https://}" in *[!A-Za-z0-9.-]*) fail ERR_DEPLOY ;; esac
    printf '%s\n' "$url"
    ;;
esac
