# Load from the extracted release launchers after assigning root.
runtime="$root/bin/node"
if [ ! -x "$runtime" ]; then
  runtime=node
fi
if command -v flock >/dev/null 2>&1; then
  exec 9>"$root/.heyauth.lock"
  flock -n -s 9 || { printf '%s\n' 'HeyAuth se actualizează.' >&2; exit 1; }
fi
