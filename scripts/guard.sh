#!/bin/sh
# shellcheck source=scripts/common.sh
. "${0%/*}/common.sh"

need node ERR_NODE
need git ERR_TOOL_MISSING
case "${1:-}" in ''|--local|--staged) ;; *) fail ERR_ARGS ;; esac
[ "$#" -le 1 ] || fail ERR_ARGS
node "${0%/*}/guard.mjs" "${1:-}" || exit 1
