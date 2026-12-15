#!/bin/sh
# shellcheck source=scripts/common.sh
. "${0%/*}/common.sh"

need node ERR_NODE
node "${0%/*}/state.mjs" "$@" || exit 1
