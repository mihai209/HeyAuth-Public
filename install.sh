#!/bin/sh
set -eu

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

for tool in node curl tar; do
  command -v "$tool" >/dev/null 2>&1 || fail "Lipsește comanda $tool."
done
node -e 'process.exit(Number(process.versions.node.split(".")[0]) < 22 ? 1 : 0)' ||
  fail 'Installerul necesită Node.js 22 sau mai nou.'

destination=${HEYAUTH_INSTALL_DIR:-./heyauth}
ref=${HEYAUTH_REF:-main}
case "$ref" in
  ""|*[!a-zA-Z0-9._-]*) fail 'HEYAUTH_REF trebuie să fie o ramură, un tag sau un SHA fără slash.' ;;
esac
[ ! -e "$destination" ] && [ ! -L "$destination" ] ||
  fail "Destinația există deja: $destination"

parent=$(dirname -- "$destination")
mkdir -p -- "$parent"
temp=$(mktemp -d "$parent/.heyauth-install.XXXXXX")
trap 'rm -rf -- "$temp"' EXIT
trap 'exit 1' HUP INT TERM
mkdir "$temp/app"

url="https://codeload.github.com/mihai209/HeyAuth-Public/tar.gz/$ref"
printf '%s\n' "Descarc HeyAuth ($ref)…"
curl --fail --silent --show-error --location "$url" --output "$temp/release.tar.gz"
tar -xzf "$temp/release.tar.gz" -C "$temp/app" --strip-components=1
[ -f "$temp/app/server/dist/server.js" ] && [ -f "$temp/app/client/dist/index.html" ] ||
  fail 'Arhiva nu conține un build HeyAuth.'

(
  cd "$temp/app"
  if command -v pnpm >/dev/null 2>&1 && [ "$(pnpm --version)" = "12.21.0" ]; then
    pnpm --filter @hey-auth/server install --prod --frozen-lockfile
  else
    command -v npx >/dev/null 2>&1 || fail 'Instalează pnpm 12.21.0 sau npx.'
    npx --yes pnpm@12.21.0 --filter @hey-auth/server install --prod --frozen-lockfile
  fi
  if [ -t 1 ] && [ -r /dev/tty ]; then
    ./setup.sh </dev/tty
  else
    ./setup.sh
  fi
)

[ ! -e "$destination" ] && [ ! -L "$destination" ] ||
  fail "Destinația există deja: $destination"
mv -T -- "$temp/app" "$destination"
printf '%s\n' "HeyAuth instalat în $destination. Rulează $destination/start.sh."
