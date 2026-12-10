# Runtime locales

Add a file named after its locale code, for example `fr.yaml`, to this directory.
The running API discovers locale files on requests, so adding a valid file does not
require rebuilding the frontend or restarting the server. Open the language menu
to refresh the available locales.

Use this structure:

```yaml
locale: fr
name: Français
translations:
  language.change: Changer de langue
  nav.dashboard: Tableau de bord
  auth.login: Se connecter
```

`locale` must match the filename, `name` is shown in the language picker, and
`translations` is a flat map of string keys to translated strings. English
(`en.yaml`) is the fallback for keys missing from another locale. Use
`{{parameter}}` for interpolated values, such as `auth.welcome: "Bonjour, {{name}}"`.
