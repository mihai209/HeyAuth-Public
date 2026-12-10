#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
runtime="$root/bin/node"
if [ ! -x "$runtime" ]; then
  runtime=node
fi
cd "$root/server"
exec "$runtime" dist/scripts/admin.js "$@"
