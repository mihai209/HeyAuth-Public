#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$root/release-runtime.sh"
cd "$root/server"
"$runtime" dist/scripts/setupEncryptionKey.js --full --license --cloudflare
"$runtime" dist/scripts/migrate.js
printf '%s\n' 'Configurare completă. Pornește HeyAuth cu ./start.sh.'
