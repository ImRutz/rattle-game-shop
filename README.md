<div align="center">
  <img src="docs/cover.png" alt="RutzGame Store — online game top-up store written entirely in Rattle" width="100%">
</div>

<p align="center">
  <img src="https://img.shields.io/badge/language-Rattle-5fb8e1?style=for-the-badge" alt="Written in Rattle">
  <img src="https://img.shields.io/badge/platform-Linux%20x86__64-226da5?style=for-the-badge&logo=linux&logoColor=white" alt="Linux x86_64">
  <img src="https://img.shields.io/badge/UI-Bahasa%20Indonesia%20%2F%20English-91eaf0?style=for-the-badge" alt="Bilingual ID / EN">
</p>
<p align="center">
  <img src="https://img.shields.io/badge/payments-QRIS%20%2B%2016%20banks-226da5?style=for-the-badge" alt="17 payment methods">
  <img src="https://img.shields.io/badge/catalog-8%20games%20%C2%B7%2081%20packages-15243a?style=for-the-badge" alt="8 games, 81 packages">
  <img src="https://img.shields.io/badge/tests-109%20smoke%20checks%20passing-2ea043?style=for-the-badge&logo=checkmarx&logoColor=white" alt="109 smoke checks passing">
</p>

<p align="center">
  <b>English</b> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="https://github.com/ImRutz/rattle-game-shop">github.com/ImRutz/rattle-game-shop</a>
</p>

> **RutzGame Store** is a complete online game top-up store written entirely in **Rattle** — one source file, no web framework, no Node modules, no database server.
> A single Linux binary parses HTTP requests, routes pages, sets cookies, serves static files, renders bilingual HTML and persists orders + community stories to TSV.

## Highlights

- **Pure Rattle backend** — request parser, router, redirects, cookies, static files, HTML templates and TSV persistence in one ~3,049-line `src/main.rt` file, running directly on `std::net::TcpListener`.
- **Real store flow** — pick a game → choose product & package → fill User ID / Zone / contact → pick a payment method → get a `RG-NNNNN-CCC` invoice → confirm payment → track it via `/lacak`.
- **17 payment methods** — QRIS (Rp0 fee), 8 Indonesian banks (virtual account), 8 international banks (transfer + exchange-rate estimate).
- **8 game channels · 81 packages** — Mobile Legends: Bang Bang, Free Fire, Genshin Impact, Valorant, PUBG Mobile, Honkai: Star Rail, Roblox and Steam Wallet, with official logos and official key art as banner photos.
- **Bilingual ID / EN** — one click in the header switches every page, alert, attribute and invoice between Bahasa Indonesia and English (server-side translation + cookie `rutz_lang`).
- **Community & news** — visitor stories (escaped, length-limited, saved to `data/community.tsv`), 6 news articles, order guide, FAQ and a live invoice tracker.
- **Verified** — 109 end-to-end HTTP checks in `tools/smoke_test.ps1` plus `tools/check_assets.py` (CSS/JS integrity against the rendered pages).

## Preview

| Home — Bahasa Indonesia | Home — English |
| :---: | :---: |
| [![Home page in Indonesian](docs/screenshots/home.jpg)](docs/screenshots/home.jpg) | [![Home page in English](docs/screenshots/home-en.jpg)](docs/screenshots/home-en.jpg) |

| Game List | Game Channel |
| :---: | :---: |
| [![Game list with official logos and key art](docs/screenshots/games.jpg)](docs/screenshots/games.jpg) | [![Mobile Legends: Bang Bang channel page](docs/screenshots/game-channel.jpg)](docs/screenshots/game-channel.jpg) |

| Packages & live order summary | Invoice with QRIS instructions |
| :---: | :---: |
| [![Package tiers and live order summary](docs/screenshots/game-packages.jpg)](docs/screenshots/game-packages.jpg) | [![QRIS invoice page](docs/screenshots/invoice-qris.jpg)](docs/screenshots/invoice-qris.jpg) |

| Community | News |
| :---: | :---: |
| [![Community stories and submit form](docs/screenshots/community.jpg)](docs/screenshots/community.jpg) | [![News and tutorial articles](docs/screenshots/news.jpg)](docs/screenshots/news.jpg) |

## Pages & routes

| Page | Path | Contents |
| --- | --- | --- |
| Home / Beranda | `/` or `/beranda` | Hero, stats, popular games, latest articles, payment methods, CTA |
| Game List | `/games` | Catalog of 8 games, client-side search & category filter, game cards |
| Game Channel | `/game/<slug>` | Product names, package tiers (price, strike-through price, badge), product info, order form, live order summary, order guide |
| Community / Komunitas | `/komunitas` (also `/community`) | Buyer stories + submit-story form (saved to `data/community.tsv`, also accepts `POST`) |
| News | `/news` and `/news/<slug>` | Article list + 6 full articles |
| Guide / Info | `/panduan` | Order steps, FAQ, payment-method table, policies |
| Track Order | `/lacak` | Look up an invoice by its `RG-XXXXX-XXX` number |
| Invoice | `/invoice/<id>` | Payment instructions (QRIS / VA / international transfer), status, "Saya Sudah Bayar" confirmation button |
| Language switch | `/lang/<id\|en>?next=<path>` | Sets the language cookie and redirects back |
| Assets | `/assets/...` and `/assets/games/...` | Stylesheet, JS, QRIS image, wallpaper, favicon and 16 official game logo/banner files |

### Available games

| Game | Publisher | Category | From |
| --- | --- | --- | --- |
| Mobile Legends: Bang Bang | Moonton | MOBA | Rp1.500 |
| Free Fire | Garena | Battle Royale | Rp1.000 |
| Genshin Impact | HoYoverse | RPG | Rp15.000 |
| Valorant | Riot Games | FPS | Rp14.000 |
| PUBG Mobile | Level Infinite | Battle Royale | Rp15.000 |
| Honkai: Star Rail | HoYoverse | RPG | Rp15.000 |
| Roblox | Roblox Corporation | Sandbox | Rp15.000 |
| Steam Wallet | Valve | Wallet | Rp15.000 |

**81 packages across 8 games**, 2 products per game. Packages show price, original price (strike-through, when discounted), discount badge and bonus (e.g. "Bonus 8", "Total 80 Diamond + hadiah").

## Payment methods (17)

| Group | Methods | Notes |
| --- | --- | --- |
| **QRIS** | QRIS | One QR for all Indonesian banks & e-wallets, **Rp0 admin fee**, static demo QR image |
| **Indonesian banks (8)** | BCA, Mandiri, BNI, BRI, BSI, Permata, CIMB Niaga, Danamon | Virtual Account number, fee depends on the bank (BCA Rp0, the rest Rp2.500 in this demo) |
| **International banks (8)** | Maybank, OCBC, UOB, DBS, HSBC, Standard Chartered, Citibank, Wise | Transfer reference + exchange-rate estimate, fee Rp10.000–Rp20.000 |

## Order flow

```mermaid
flowchart LR
    A[Pick a game] --> B[Choose package]
    B --> C[Fill User ID / Zone / contact]
    C --> D[Pick payment method]
    D --> E[POST /order]
    E --> F[Invoice RG-NNNNN-CCC<br/>saved to data/orders.tsv]
    F --> G[Pay via QRIS / VA /<br/>international transfer]
    G --> H[Saya Sudah Bayar]
    H --> I[Status: Menunggu Verifikasi]
    I --> J[Track again via /lacak]
```

1. Pick a game → fill User ID / Zone / contact → choose package & payment method → **Lanjutkan ke Invoice** (Continue to Invoice).
2. The server creates an invoice `RG-NNNNN-CCC` (5-digit sequence + 3-digit checksum) with total = package price + admin fee, then saves it to `data/orders.tsv`.
3. The invoice shows payment instructions (QRIS / virtual account / international transfer) and a live status badge.
4. After paying, press **Saya Sudah Bayar** (I've Paid) → status changes from `Menunggu Pembayaran` (Waiting for Payment) to `Menunggu Verifikasi` (Waiting for Verification).
5. Check it again through `/lacak` or directly on the invoice page.

> [!NOTE]
> This is a demo store: payments and verification are simulated. The confirmation button only moves the status to "Menunggu Verifikasi" without checking real fund transfers, and the QRIS image is a sample, not a live payment QR.

## Bilingual (ID / EN)

- The **ID / EN** switch sits in the header of every page. Choosing a language calls `/lang/<code>?next=<path>`, stores the `rutz_lang` cookie (valid for 1 year, `Path=/`, `SameSite=Lax`) and redirects back to the original page (`next` only accepts internal paths; external URLs are rejected and fall back to `/`).
- Without a cookie (or with `rutz_lang=id`), every page renders in Indonesian with `<html lang="id">`.
- With `rutz_lang=en`, the server translates all UI text: navigation, footer, home, game catalog, products/packages (name, bonus, description, badge), channel pages + order form, community (including the 5 starter stories), news + 6 articles, guide, order tracking, invoices (QRIS/VA/international transfer), error messages, plus `placeholder` / `aria-label` / `title` attributes and the meta description.
- Translation happens per HTML text node and per attribute (not a global replace), so tags, attributes, prices, invoice numbers and user data stay untouched. Community messages posted by visitors are shown as-is (not translated).
- The active language is set on the HTML element (`lang="id"` / `lang="en"`) and kept in sync with `app.js` (live order summary labels, copy buttons, `aria-label`).

## Under the hood

- **HTTP/1.1 by hand** — `TcpListener::bind("0.0.0.0:8080")`; each accepted `TcpStream` gets a 2-second read timeout so idle/preconnect sockets never block the single-threaded loop.
- **Routing** — `GET` pages, `POST /order`, `POST /komunitas`, `/invoice/<id>/confirm`, `/lang/<code>`, `/robots.txt`, `/favicon.svg`, `/assets/...` and `/assets/games/...`.
- **Rendering** — HTML templates are built in Rattle; user input is escaped (`&`, `<`, `>`, `"`) before being written into pages; `HEAD` requests return headers only with the correct `Content-Length`.
- **State** — flat TSV files (`data/orders.tsv`, `data/community.tsv`); `data/` is created automatically at startup.
- **Assets** — 16 official game logo/banner files (`<slug>-logo.png`, `<slug>-banner.jpg`); if an image request drops on a flaky link, `app.js` retries it up to 4 times with `?retry=N`.

## Quick start

```sh
# 1. Run the prebuilt Linux x86_64 binary from the project root
chmod +x bin/rutz-game-shop-linux-x86_64
sh tools/run.sh bin/rutz-game-shop-linux-x86_64
# → http://127.0.0.1:8080/
```

```powershell
# 2. End-to-end HTTP checks (default target http://127.0.0.1:18080)
powershell -ExecutionPolicy Bypass -File tools/smoke_test.ps1 -Base http://127.0.0.1:8080
```

## Build from source

The Rattle compiler has no official prebuilt binary for Windows, so builds run in a Linux environment (Alpine/WSL/VM) with the `rattle` compiler and the standard `.rti` libraries:

```sh
L=/opt/rt/rattle/lib
/opt/rt/rattle/bin/rattle build --unproved --crate-name shop --output /tmp/out/shop \
  --library-crates core,os,access,heap,global,alloc,std \
  core=$L/core.rti os=$L/os.rti access=$L/access.rti heap=$L/heap.rti \
  global=$L/global.rti alloc=$L/alloc.rti std=$L/std.rti \
  shop=src/main.rt,core,std
```

Or simply run `sh tools/build.sh` (override `RATTLE_BIN`, `RATTLE_LIB`, `OUT_DIR` if the toolchain lives elsewhere). The included `bin/rutz-game-shop-linux-x86_64` binary is a Linux x86_64 ELF built from this version of `src/main.rt` (MD5 `17df0c903bbf598ab20dcc90bae6757d`); on Windows run it through WSL/Linux or a VM.

## Project structure

```
rattle-game-shop/
├─ src/main.rt                 # Entire server & HTML templates (Rattle, ~3,049 lines)
├─ public/assets/
│  ├─ styles.css               # Blue theme (base #090d19 + blue-hair accents), background.jpg wallpaper, responsive
│  ├─ app.js                   # Game filter, order summary, copy VA, language switch (ID/EN), image retry
│  ├─ qris.png                 # Demo QRIS image
│  ├─ background.jpg           # Blue-haired character wallpaper photo
│  ├─ favicon.svg
│  └─ games/                   # Official logo + banner photo per game (16 files)
├─ bin/
│  └─ rutz-game-shop-linux-x86_64   # Prebuilt binary (Linux x86_64)
├─ docs/
│  ├─ cover.png                # README cover banner
│  └─ screenshots/             # 8 site screenshots used above
├─ tools/
│  ├─ build.sh                 # Build with the Rattle compiler (VM/Linux)
│  ├─ run.sh                   # Run the server from the project root
│  ├─ check_assets.py          # Asset validation (CSS classes, JS hooks, files)
│  ├─ make_qris.py             # Regenerates public/assets/qris.png (PIL)
│  └─ smoke_test.ps1           # 109 end-to-end HTTP tests
└─ data/                       # Created automatically at runtime
   ├─ orders.tsv
   └─ community.tsv
```

### Game logos & banner photos

Every game card and game-channel banner uses the **official logo** and **official key art** from each game's publisher, stored in `public/assets/games/` and served by the Rattle server through `/assets/games/...`:

| Game | Logo (`<slug>-logo.png`) | Banner (`<slug>-banner.jpg`) |
| --- | --- | --- |
| Mobile Legends: Bang Bang | "M" logo mark from the official mobilelegends.com share image | Official MLBB hero key art from mobilelegends.com |
| Free Fire | FREE FIRE wordmark from the official ff.garena.com site | Official character key visual from ff.garena.com |
| Genshin Impact | Official Genshin Impact icon (official Google Play) | Official Genshin Impact key art (HoYoverse official share image) |
| Valorant | Official VALORANT V logomark (official Riot Games channel/assets) | Official VALORANT agent key art (official Riot Games media page) |
| PUBG Mobile | PUBG MOBILE logo from the official pubgmobile.com site | Official PUBG Mobile key visual (iconic helmet, pubgmobile.com) |
| Honkai: Star Rail | Official Honkai: Star Rail icon (official Google Play) | Official Honkai: Star Rail YouTube channel banner |
| Roblox | Official Roblox icon (official Google Play) | Official Roblox YouTube channel banner |
| Steam Wallet | Steam logo (official Steam channel avatar) | Official Steam Store share image |

Logos render as `<img>` inside `.game-mark.has-logo` (`.is-wide` variant for wordmarks and `.is-contain` for transparent logos); banners render as `<img class="game-art-photo">` on cards and `<img class="game-banner-photo">` on channel heroes, with `object-fit: cover`, per-game `object-position`, and a gradient overlay from `.game-art.has-photo::after` / `.game-banner.has-photo::before`.

These logos and banners are trademarks / copyrighted works of their respective publishers and are used here for demo / product-identification purposes only.

## Data & security

- `data/orders.tsv` and `data/community.tsv` are written with tab separators; user input is escaped (`&`, `<`, `>`, `"`) before being rendered into HTML.
- Invoice IDs use the `RG-NNNNN-CCC` format (5-digit sequence + 3-digit checksum).
- Server-side validation: game, package, payment method and required fields are checked — including **Zone ID / Server required** for Mobile Legends, Genshin Impact and Honkai: Star Rail (matching the form's `required` attribute); invalid input is redirected back with `?error=invalid`.
- Invoice flash messages (`?created=1`, `?paid=1`) only appear when the status matches: `created` only while the invoice is still `Menunggu Pembayaran`, `paid` only after the status changed to `Menunggu Verifikasi` — adding those query params manually never shows a fake success message.
- No password/OTP is ever requested; the form only asks for public User ID, Zone/Server and contact.
- TCP connections opened by browsers without sending a request (e.g. preconnect) get a 2-second read timeout, so they do not block other requests on this single-threaded server.
- `tools/smoke_test.ps1` uses a unique `uji-NNNNN` stamp for test messages and records the order IDs it creates; when `data/` exists on the same host, those test rows are deleted again at the end of the run (optional: `-DataDir <path>`).

<p align="center">
  <sub>Built with <a href="https://github.com/anthropics/rattle">Rattle</a> · <a href="README.id.md">Baca dalam Bahasa Indonesia</a></sub>
</p>
