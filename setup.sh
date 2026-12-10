#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
runtime="$root/bin/node"
if [ ! -x "$runtime" ]; then
  runtime=node
fi
cd "$root/server"
"$runtime" dist/scripts/setupEncryptionKey.js --full --license --cloudflare
"$runtime" dist/scripts/migrate.js
printf '%s\n' 'Configurare completă. Pornește HeyAuth cu ./start.sh.'
