#!/bin/sh
# shellcheck source=scripts/common.sh
. "${0%/*}/common.sh"

[ "$#" -le 2 ] && [ "$#" -ge 1 ] || fail ERR_ARGS
need node ERR_NODE
# Only an origin is accepted. Keep credentials out of URLs and arguments.
origin=$(node -e '
  try {
    const url = new URL(process.argv[1]);
    const local = ["localhost", "127.0.0.1"].includes(url.hostname);
    if (!(url.protocol === "https:" || (local && url.protocol === "http:")) ||
        url.username || url.password || url.pathname !== "/" || url.search || url.hash) process.exit(1);
    console.log(url.origin);
  } catch { process.exit(1); }
' "$1" 2>/dev/null) || fail ERR_ARGS
case "${2:-}" in
  --browser)
    quiet open "$origin/account" || fail ERR_BROWSER
    printf '%s\n' 'Sign in and click Check database connection. Continue when the page shows {"ok":true}.'
    exit 0 ;;
  '') ;;
  *) fail ERR_ARGS ;;
esac

# For a disposable test session, pipe its user access token to stdin.
# curl reads the header through stdin so the token is never in its argv.
IFS= read -r token || fail ERR_VERIFY_AUTH
case "$token" in ''|*[!a-zA-Z0-9_.-]*) fail ERR_VERIFY_AUTH ;; esac
body=$(printf 'Authorization: Bearer %s\n' "$token" |
  curl -s --max-time 20 --request POST --header @- "$origin/api/setup-check" 2>/dev/null) ||
  fail ERR_VERIFY_HTTP
printf '%s' "$body" | node -e '
  try {
    const body = JSON.parse(require("node:fs").readFileSync(0, "utf8"));
    if (body.ok === true) { console.log("OK"); process.exit(0); }
    if (["ERR_VERIFY_AUTH", "ERR_VERIFY_DISABLED", "ERR_VERIFY_DATABASE", "ERR_ENV_MISSING"].includes(body.error)) {
      console.error(body.error); process.exit(1);
    }
  } catch {}
  console.error("ERR_VERIFY_HTTP"); process.exit(1);
' || exit 1
