# HeyAuth Public

Distribuția HeyAuth este construită și ofuscată. Installerul descarcă buildul din acest repository, instalează dependențele de producție și configurează HeyAuth pe Linux. Ai nevoie de Node.js 22+, curl, tar și pnpm 12.21.0 sau npx. Pentru SQLite, sistemele fără un binar compatibil pot avea nevoie de Python și de un toolchain C/C++ pentru compilarea modulului nativ.

```sh
curl -fsSL https://raw.githubusercontent.com/mihai209/HeyAuth-Public/main/install.sh -o install-heyauth.sh
sh install-heyauth.sh
cd heyauth
./start.sh
```

Setup-ul îți cere licența XNT cu intrare ascunsă și oferă configurarea unui Cloudflare Tunnel existent. Deschide `http://localhost:5000` sau domeniul public configurat. Pentru instalare fără terminal interactiv, furnizează licența prin `HEYAUTH_LICENSE` sau rulează ulterior `./setup.sh`.

Variabile opționale pentru installer:

- `HEYAUTH_INSTALL_DIR` schimbă destinația implicită `./heyauth`. Folosește un director nou.
- `HEYAUTH_REF` selectează un tag, SHA sau o ramură simplă. Implicit se descarcă `main`.

După crearea primului cont, rulează `./admin.sh grant 1 super_admin`, înlocuind `1` cu ID-ul contului. Păstrează copii de siguranță pentru `server/.env` și baza SQLite configurată prin `DB_PATH`.
