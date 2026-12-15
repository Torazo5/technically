#!/bin/sh
# Shared by the POSIX entry points.
fail() { printf '%s\n' "$1" >&2; exit 1; }
quiet() { "$@" >/dev/null 2>&1; }
need() { command -v "$1" >/dev/null 2>&1 || fail "$2"; }
export NEXT_TELEMETRY_DISABLED=1 VERCEL_TELEMETRY_DISABLED=1
