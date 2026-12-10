#!/bin/sh
set -eu

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
[ "$#" -le 1 ] || fail 'Utilizare: ./update.sh [arhivă-standalone.tar.gz]'
command -v flock >/dev/null 2>&1 || fail 'Update-ul necesită comanda flock din util-linux.'
exec 9>"$root/.heyauth.lock"
flock -n -x 9 || fail 'Oprește instanța HeyAuth și orice alt update înainte să continui.'

temp=$(mktemp -d "$root/.heyauth-update.XXXXXX")
stage="$temp/new"
backup="$temp/previous"
phase=prepare
files=

cleanup() {
  status=$?
  trap - EXIT
  if [ "$phase" != prepare ]; then
    restored=1
    for file in $files; do
      if [ "$phase" = install ] && [ ! -e "$stage/$file" ] && [ ! -L "$stage/$file" ]; then
        rm -rf -- "$root/$file" || restored=0
      fi
      if [ -e "$backup/$file" ] || [ -L "$backup/$file" ]; then
        mv -T -- "$backup/$file" "$root/$file" || restored=0
      fi
    done
    if [ "$restored" -eq 0 ]; then
      printf '%s\n' "Restaurarea automată a eșuat. Copia anterioară se află în $backup." >&2
      exit 1
    fi
    printf '%s\n' 'Actualizarea a eșuat. Fișierele anterioare au fost restaurate.' >&2
  fi
  rm -rf -- "$temp"
  exit "$status"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM
mkdir "$stage" "$backup"

if [ "$#" -eq 1 ]; then
  archive=$1
  [ -f "$archive" ] || fail "Arhiva nu a fost găsită: $archive"
else
  ref=${HEYAUTH_REF:-main}
  case "$ref" in
    ""|*[!a-zA-Z0-9._-]*) fail 'HEYAUTH_REF trebuie să fie o ramură, un tag sau un SHA fără slash.' ;;
  esac
  archive="$temp/release.tar.gz"
  printf '%s\n' "Descarc actualizarea HeyAuth ($ref)…"
  curl --fail --silent --show-error --location \
    "https://codeload.github.com/mihai209/HeyAuth-Public/tar.gz/$ref" --output "$archive"
fi

tar -xzf "$archive" -C "$stage" --strip-components=1
[ -f "$stage/server/dist/server.js" ] && [ -f "$stage/client/dist/index.html" ] &&
  [ -x "$stage/update.sh" ] || fail 'Arhiva nu este o distribuție HeyAuth compatibilă cu update.sh.'

if [ "$#" -eq 0 ]; then
  (cd "$stage" && ./prepare.sh)
else
  [ -x "$stage/bin/node" ] || fail 'Alege o arhivă standalone creată cu pnpm ship.'
fi

[ -d "$stage/node_modules" ] && [ -d "$stage/server/node_modules" ] ||
  fail 'Dependențele HeyAuth lipsesc din pachetul pregătit.'

for file in client/dist client/package.json server/dist server/node_modules server/package.json \
  server/.env.example website/package.json node_modules bin README.md package.json pnpm-lock.yaml \
  pnpm-workspace.yaml admin.sh setup.sh start.sh update.sh install.sh prepare.sh release-runtime.sh; do
  if [ -e "$stage/$file" ] || [ -L "$stage/$file" ]; then
    files="$files $file"
  fi
done

runtime="$stage/bin/node"
if [ ! -x "$runtime" ]; then
  runtime=node
fi
"$runtime" - "$root" "$stage" $files <<'NODE'
const fs = require("node:fs");
const path = require("node:path");
const [root, stage, ...managed] = process.argv.slice(2);
const envFile = path.join(root, "server", ".env");
const dotenv = require(path.join(stage, "server/node_modules/dotenv"));
const config = fs.existsSync(envFile) ? dotenv.parse(fs.readFileSync(envFile)) : {};
const database = process.env.DB_PATH || config.DB_PATH || "database.sqlite";
const localDatabase = path.resolve(root, "server", database);
const dataPaths = [localDatabase];
if (fs.existsSync(localDatabase)) dataPaths.push(fs.realpathSync(localDatabase));
if (dataPaths.some((dataPath) => managed.some((file) => {
  const target = path.join(root, file);
  return dataPath === target || dataPath.startsWith(target + path.sep);
}))) {
  console.error("Mută baza SQLite în afara directoarelor de build sau a dependențelor înainte de update.");
  process.exitCode = 1;
}
NODE

phase=backup
for file in $files; do
  if [ -e "$root/$file" ] || [ -L "$root/$file" ]; then
    mkdir -p -- "$backup/$(dirname -- "$file")"
    mv -T -- "$root/$file" "$backup/$file"
  fi
done

phase=install
for file in $files; do
  mkdir -p -- "$root/$(dirname -- "$file")"
  mv -T -- "$stage/$file" "$root/$file"
done
phase=prepare
printf '%s\n' 'HeyAuth actualizat. Pornește aplicația cu ./start.sh.'
