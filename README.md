# RutzGame Store

[Bahasa Indonesia](README.id.md) | **English**

An online store for game top-ups and vouchers, written entirely in the **Rattle** programming language (`src/main.rt`, ~3,049 lines). Its HTTP server runs directly on Rattle's standard library `std::net::TcpListener` — no external web framework. The interface is available in **two languages: Indonesian (default) and English**.

**Repo:** https://github.com/ImRutz/rattle-game-shop

## Features

| Page | Path | Contents |
| --- | --- | --- |
| Home | `/` or `/beranda` | Hero, stats, popular games, latest articles, payment methods, CTA |
| Game List | `/games` | Catalog of 8 games, client-side search & category filter, game cards |
| Game Channel | `/game/<slug>` | Product names, package tiers (price, strike-through price, badge), product info, order form, live order summary, order guide |
| Community | `/komunitas` | Buyer stories, submit-story form (saved to `data/community.tsv`) |
| News | `/news` | Article list + article pages at `/news/<slug>` |
| Guide / Info | `/panduan` | Order steps, FAQ, payment-method table, policies |
| Track Order | `/lacak` | Look up an invoice by its `RG-XXXXX-XXX` number |
| Invoice | `/invoice/<id>` | Payment instructions, VA number / transfer reference / QRIS, "Saya Sudah Bayar" (I've Paid) confirmation button |

### Available games

Mobile Legends: Bang Bang, Free Fire, Genshin Impact, Valorant, PUBG Mobile, Honkai: Star Rail, Roblox and Steam Wallet (81 packages across 8 games, 2 products each).

### Payment methods (17)

- **QRIS** — one QR for all banks & e-wallets, Rp0 admin fee.
- **Indonesian banks (domestic)** — BCA, Mandiri, BNI, BRI, BSI, Permata, CIMB Niaga, Danamon (Virtual Account number, fee depends on the bank).
- **International banks** — Maybank, OCBC, UOB, DBS, HSBC, Standard Chartered, Citibank, Wise (transfer reference + exchange-rate estimate).

### Order flow

1. Pick a game → fill User ID / Zone / contact → choose package & payment method → **Continue to Invoice**.
2. The server creates an invoice (`RG-NNNNN-CCC`) with total = package price + admin fee, then saves it to `data/orders.tsv`.
3. The invoice shows payment instructions (QRIS / VA / international transfer).
4. After paying, press **Saya Sudah Bayar** (I've Paid) → status changes from `Menunggu Pembayaran` (Waiting for Payment) to `Menunggu Verifikasi` (Waiting for Verification).
5. Check the status again via `/lacak` or directly on the invoice page.

### Bilingual (ID / EN)

- The **ID / EN** switch sits in the header of every page. Choosing a language calls `/lang/<code>?next=<path>`, which stores the `rutz_lang` cookie (valid for 1 year, `Path=/`, `SameSite=Lax`) and redirects back to the original page (`next` only accepts internal paths; external URLs are rejected and fall back to `/`).
- Without a cookie (or with `rutz_lang=id`), every page renders in Indonesian with `<html lang="id">`.
- When `rutz_lang=en`, the server translates all UI text: navigation, footer, home, game catalog, products/packages (name, bonus, description, badge), channel pages + order form, community (including the 5 starter stories), news + 6 articles, guide, order tracking, invoices (QRIS/VA/international transfer), error messages, plus `placeholder` / `aria-label` / `title` attributes and the meta description.
- Translation happens per HTML text node and per attribute (not a global replace), so tags, attributes, prices, invoice numbers and user data stay untouched. Community messages posted by visitors are shown as-is (not translated).
- The active language is set on the HTML element (`lang="id"` / `lang="en"`) and kept in sync with `app.js` (live order summary labels, copy buttons, `aria-label`).

## Project structure

```
rattle-game-shop/
├─ src/main.rt                 # Entire server & HTML templates (Rattle)
├─ public/assets/
│  ├─ styles.css               # Blue theme (base #090d19 + blue-hair accents), background.jpg wallpaper, responsive
│  ├─ app.js                   # Game filter, order summary, copy VA, language switch (ID/EN)
│  ├─ qris.png                 # Demo QRIS image
│  ├─ background.jpg           # Blue-haired character wallpaper photo
│  ├─ favicon.svg
│  └─ games/                   # Official logo + banner photo per game (16 files: <slug>-logo.png, <slug>-banner.jpg)
├─ bin/
│  └─ rutz-game-shop-linux-x86_64   # Prebuilt binary (Linux x86_64, ready to run)
├─ tools/
│  ├─ build.sh                 # Build inside a VM/Linux with the Rattle compiler
│  ├─ run.sh                   # Run the server from the project root
│  ├─ check_assets.py          # Asset validation (CSS/JS links, sizes, images)
│  ├─ make_qris.py             # Regenerates public/assets/qris.png (PIL)
│  └─ smoke_test.ps1           # End-to-end HTTP tests (pages, orders, invoices, community, ID/EN)
└─ data/                       # Created automatically at runtime
   ├─ orders.tsv
   └─ community.tsv
```

### Game logos & banner photos

Every game card and game-channel banner uses the **official logo** and **official banner photo** from each game's publisher (stored in `public/assets/games/` and served by the Rattle server through the `/assets/games/...` route):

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

These logos and banners are trademarks / copyrighted works of their respective publishers and are used here for demo / product-identification purposes. Logos render as `<img>` inside `.game-mark.has-logo` (`.is-wide` variant for wordmarks and `.is-contain` for transparent logos); banners render as `<img class="game-art-photo">` on cards and `<img class="game-banner-photo">` on channel heroes (CSS `object-fit: cover` + per-game `object-position`, with a gradient overlay from `.game-art.has-photo::after` / `.game-banner.has-photo::before`).
Because connections can drop briefly while many images load at once, `app.js` installs an `error` event listener for `/assets/games/...` images: any logo/banner that fails to load is retried automatically with a `?retry=N` query up to 4 times (including images that failed before the script ran).

## Build

The Rattle compiler has no official prebuilt binary for Windows; builds are done in a Linux environment with the `rattle` compiler and the standard `.rti` libraries.

```sh
# from the project root, on Linux/Alpine/WSL/VM:
L=/opt/rt/rattle/lib
/opt/rt/rattle/bin/rattle build --unproved --crate-name shop --output /tmp/out/shop \
  --library-crates core,os,access,heap,global,alloc,std \
  core=$L/core.rti os=$L/os.rti access=$L/access.rti heap=$L/heap.rti \
  global=$L/global.rti alloc=$L/alloc.rti std=$L/std.rti \
  shop=src/main.rt,core,std
```

Or run `sh tools/build.sh` (adjust `RATTLE_BIN` and `RATTLE_LIB` if needed).

## Running

```sh
# run from the project root so public/assets and data/ are found
chmod +x bin/rutz-game-shop-linux-x86_64
sh tools/run.sh bin/rutz-game-shop-linux-x86_64
# server listens on 0.0.0.0:8080
```

The `bin/rutz-game-shop-linux-x86_64` binary is a Linux x86_64 ELF built from this version of `src/main.rt` (binary MD5 `17df0c903bbf598ab20dcc90bae6757d`); on Windows run it through WSL/Linux or the Alpine VM used during development.

Open `http://127.0.0.1:8080/`.

## Data & security

- `data/orders.tsv` and `data/community.tsv` are written with tab separators; user input is escaped (`&`, `<`, `>`, `"`) before being rendered into HTML.
- Invoice IDs use the `RG-NNNNN-CCC` format (5-digit sequence + 3-digit checksum).
- Server-side validation: game, package, payment method and required fields are checked — including **Zone ID / Server required** for Mobile Legends, Genshin Impact and Honkai: Star Rail (matching the form's `required` attribute); invalid input is redirected back with `?error=invalid`.
- Invoice flash messages (`?created=1`, `?paid=1`) only appear when the status matches: `created` only while the invoice is still `Menunggu Pembayaran`, `paid` only after the status has changed to `Menunggu Verifikasi` — adding those query params manually to an unpaid/paid invoice never shows a fake success message.
- No password/OTP is ever requested; the form only asks for public User ID, Zone/Server and contact.
- TCP connections opened by browsers without sending a request (e.g. preconnect) get a 2-second read timeout, so they do not block other requests on this single-threaded server.
- `tools/smoke_test.ps1` uses a unique `uji-NNNNN` stamp for test messages and records the order IDs it creates; when `data/` exists on the same host, those test rows are deleted again at the end of the run (optional: `-DataDir <path>`).

> Demo: payments and verification are simulated — the confirmation button moves the status to "Menunggu Verifikasi" without checking actual fund transfers. The QRIS image is a sample, not a live payment QR.
