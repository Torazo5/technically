#!/bin/sh
# shellcheck source=scripts/common.sh
. "${0%/*}/common.sh"

need node ERR_NODE
[ "$#" -eq 0 ] || fail ERR_ARGS
node "${0%/*}/state.mjs" progress || exit 1
