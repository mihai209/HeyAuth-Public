#!/bin/sh
set -eu

node -e 'process.exit(Number(process.versions.node.split(".")[0]) < 22 ? 1 : 0)' ||
  { printf '%s\n' 'Este necesar Node.js 22 sau mai nou.' >&2; exit 1; }

if command -v pnpm >/dev/null 2>&1 && [ "$(pnpm --version)" = "12.21.0" ]; then
  exec pnpm --filter @hey-auth/server install --prod --frozen-lockfile
fi

command -v npx >/dev/null 2>&1 ||
  { printf '%s\n' 'Instalează pnpm 12.21.0 sau npx.' >&2; exit 1; }
exec npx --yes pnpm@12.21.0 --filter @hey-auth/server install --prod --frozen-lockfile
