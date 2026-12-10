# Multimediální svět Škoda auto (1997) v prohlížeči

Propagační CD-ROM automobilky Škoda z roku 1997 – point-and-click „adventura“ po Praze a Mladé Boleslavi, cestování časem orlojem, 3D autosalon a závody. Tenhle kontejner ho spustí pod Wine a streamuje do prohlížeče (KasmVNC), takže ho jde hrát z libovolného počítače nebo mobilu.

*English: Docker image that runs the 1997 Škoda Auto promo CD-ROM under Wine 5 and streams it to the browser. The CD itself is downloaded on first start from the Czech game archive [Herní archiv](https://herniarchiv.cz/inventory/asset/9089-cd-multimedialni-svet-skoda-auto) (item HH09089); it is not part of this repository.*

O CD: [Propagační adventura od Škodovky, aneb „Neruš mé kruhy!“](https://www.herniarchiv.cz/blog/79-propagacni-adventura-od-skodovky/) (blog Herního archivu).

## Spuštění v Coolify

1. **+ New → Public Repository** → URL tohoto repa, větev `main`.
2. **Build Pack: Docker Compose** (soubor `docker-compose.yml`).
3. Deploy. Coolify samo přidělí doménu (`SERVICE_FQDN_SKODA_3000`) a vygeneruje heslo (`SERVICE_PASSWORD_SKODA`, najdeš ho v *Environment Variables*). Uživatel je `skoda`.
4. Otevři doménu. **První spuštění trvá 3–6 minut**: v okně „Příprava CD“ uvidíš stahování (~670 MB) a převod videí. Pak se spustí úvodní video a hra. Další starty už jsou rychlé (data zůstávají ve volume `skoda-config`).

Zvuk: v levém postranním panelu KasmVNC zapni reproduktor.

### Server s ARM procesorem (Oracle/Ampere, Hetzner CAX, Raspberry Pi…)

Stejně jako výše, jen v nastavení resource změň **Docker Compose Location** na `/docker-compose.arm64.yml`.

- Použije se hotový image `ghcr.io/rit-vitkubot/skoda-multimedialni-svet` (x86) a běží přes emulaci **qemu**. Hra je 32bitový x86 kód pro Windows, nativně na ARMu nepoběží.
- Pomocná služba `binfmt` (oficiální `tonistiigi/binfmt`, běží jednorázově a `privileged`) zaregistruje qemu v jádře hostitele. Bez ní Docker x86 image nespustí. Po restartu serveru se registrace ztratí, ale při dalším startu stacku se provede znovu.
- Je to pomalejší než na x86: první start (stažení a převod videí pod emulací) může trvat 10–20 minut, pak je to hratelné. Počítej aspoň se 2 jádry.

## Spuštění lokálně (Docker)

```sh
git clone <url-repa> && cd <repo>
docker compose -f docker-compose.yml -f docker-compose.local.yml up -d --build
# -> http://localhost:3000   (SKODA_PORT=8080 změní port)
```

Bez proměnné `SERVICE_PASSWORD_SKODA` běží bez hesla – nevystavuj to pak do internetu. S heslem: `SERVICE_PASSWORD_SKODA=tajne docker compose ...`

## Proměnné

| proměnná | výchozí | význam |
|---|---|---|
| `SERVICE_PASSWORD_SKODA` | – | heslo (Basic Auth); Coolify generuje samo |
| `CUSTOM_USER` | `skoda` | uživatel pro heslo |
| `CD_URL` | Herní archiv HH09089 | odkud stáhnout `.7z` s dumpem CD (Redump `.bin/.cue`) |
| `CD_SHA256` | – | volitelná kontrola staženého `.7z` |

Nároky: ~1 GB RAM, 1 jádro stačí, disk ~1,5 GB (image) + ~400 MB (CD). Bez GPU.

## Jak to funguje / co bylo potřeba obejít

- **Wine 5.0** (Debian 11). Novější Wine (8, 11) na runtime Asymetrix ToolBook 5 padá (16bit dialogy) nebo ukazuje černou obrazovku.
- `skoda-prepare-cd` při prvním startu stáhne dump, převede Redump `.bin` (MODE1/2352) na ISO, rozbalí ho a **překóduje videa z Indeo 3.2 na MS Video 1** – Wine Indeo dekodér nemá.
- `SKODA.exe` je jen spouštěč, který pod Wine spadne; hra se startuje přímo přes `TB50RUN.EXE SKODA.exe`.
- CD si do systému kopíruje vlastní WinG/msvcrt – přepnuto na vestavěné z Wine.
- Při startu CD hlásí „Cannot run regedit.exe“ a falešné „Your PC does not support WAVEAUDIO/DIGITALVIDEO“ (zvuk i video fungují) – skript je první minuty sám odklikává.
- Po zavření (Alt+F4) se hra sama spustí znovu.

Netestováno do hloubky: 3D části (autosalon, závody) běží softwarově bez GPU.

## Licence

Skripty a konfigurace v tomto repu: MIT. Obsah CD © ŠKODA AUTO a.s.; repo ho neobsahuje, stahuje se z Herního archivu ([Herní historie, z.s.](https://herniarchiv.cz)).
