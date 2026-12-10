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

### Corectează un redirect OAuth

Pentru o aplicație cu un singur redirect înregistrat, transmite ID-ul aplicației și noul URI:

```sh
pnpm run change:uri 1 'https://app.example.com/auth/callback'
```

Dacă aplicația are mai multe redirecturi, indică-l pe cel vechi:

```sh
pnpm run change:uri 1 'https://app.example.com/gresit' 'https://app.example.com/auth/callback'
```

Poți folosi ID-ul numeric sau App ID-ul `ha_…`. În distribuția extrasă, poți rula și `./admin.sh change:uri` cu aceleași argumente. Comanda actualizează redirectul în tabela aplicațiilor OAuth și invalidează cererile, codurile și callback-urile în așteptare pentru adresa înlocuită.

### Actualizare

Oprește HeyAuth, rulează `./update.sh`, apoi pornește din nou cu `./start.sh`. Update-ul online preia buildul public și instalează dependențele înainte să înlocuiască fișierele. Poți selecta versiunea cu `HEYAUTH_REF`. Pentru o arhivă standalone nouă, rulează `./update.sh /cale/heyauth-linux-x64-glibc.tar.gz`.

Licența, `server/.env` și baza SQLite implicită sunt păstrate. Ține bazele de date personalizate în afara directoarelor de build și a dependențelor. Updaterul folosește `flock` din util-linux.
