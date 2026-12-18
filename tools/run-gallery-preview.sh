#!/bin/sh
set -e
root="$(cd "$(dirname "$0")/.." && pwd)"
exec "$root/gallery-preview/run.sh" "$@"
