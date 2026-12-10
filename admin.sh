#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$root/release-runtime.sh"
cd "$root/server"
exec "$runtime" dist/scripts/admin.js "$@"
