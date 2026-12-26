<div align="center">
  <img src="docs/cover.png" alt="RutzGame Store — toko top up game online yang ditulis sepenuhnya dengan Rattle" width="100%">
</div>

<p align="center">
  <img src="https://img.shields.io/badge/bahasa-Rattle-5fb8e1?style=for-the-badge" alt="Ditulis dengan Rattle">
  <img src="https://img.shields.io/badge/platform-Linux%20x86__64-226da5?style=for-the-badge&logo=linux&logoColor=white" alt="Linux x86_64">
  <img src="https://img.shields.io/badge/UI-Bahasa%20Indonesia%20%2F%20English-91eaf0?style=for-the-badge" alt="Dua bahasa ID / EN">
</p>
<p align="center">
  <img src="https://img.shields.io/badge/pembayaran-QRIS%20%2B%2016%20bank-226da5?style=for-the-badge" alt="17 metode pembayaran">
  <img src="https://img.shields.io/badge/katalog-8%20game%20%C2%B7%2081%20paket-15243a?style=for-the-badge" alt="8 game, 81 paket">
  <img src="https://img.shields.io/badge/tes-109%20smoke%20check%20lulus-2ea043?style=for-the-badge&logo=checkmarx&logoColor=white" alt="109 smoke check lulus">
</p>

<p align="center">
  <a href="README.md">English</a> · <b>Bahasa Indonesia</b> · <a href="https://github.com/ImRutz/rattle-game-shop">github.com/ImRutz/rattle-game-shop</a>
</p>

> **RutzGame Store** adalah toko top up game online lengkap yang ditulis sepenuhnya dengan **Rattle** — satu file sumber, tanpa framework web, tanpa Node modules, tanpa server database.
> Satu biner Linux mem-parse request HTTP, merutekan halaman, mengatur cookie, menyajikan file statis, merender HTML dua bahasa, dan menyimpan order + cerita komunitas ke TSV.

## Sorotan

- **Backend Rattle murni** — parser request, router, redirect, cookie, file statis, template HTML, dan penyimpanan TSV dalam satu file `src/main.rt` (~3.049 baris), berjalan langsung di atas `std::net::TcpListener`.
- **Alur toko lengkap** — pilih game → pilih produk & paket → isi User ID / Zone / kontak → pilih metode pembayaran → dapat invoice `RG-NNNNN-CCC` → konfirmasi bayar → lacak lewat `/lacak`.
- **17 metode pembayaran** — QRIS (biaya Rp0), 8 bank Indonesia (virtual account), 8 bank internasional (transfer + estimasi kurs).
- **8 channel game · 81 paket** — Mobile Legends: Bang Bang, Free Fire, Genshin Impact, Valorant, PUBG Mobile, Honkai: Star Rail, Roblox, dan Steam Wallet, lengkap dengan logo resmi dan key art resmi sebagai banner.
- **Dua bahasa ID / EN** — satu klik di header mengganti seluruh halaman, alert, atribut, dan invoice antara Bahasa Indonesia dan English (terjemahan di sisi server + cookie `rutz_lang`).
- **Komunitas & berita** — cerita pengunjung (di-escape, dibatasi panjangnya, disimpan ke `data/community.tsv`), 6 artikel berita, panduan order, FAQ, dan pelacak invoice.
- **Terverifikasi** — 109 cek HTTP end-to-end di `tools/smoke_test.ps1` plus `tools/check_assets.py` (integritas CSS/JS terhadap halaman yang dirender).

## Pratinjau

| Beranda — Bahasa Indonesia | Beranda — English |
| :---: | :---: |
| [![Halaman beranda Bahasa Indonesia](docs/screenshots/home.jpg)](docs/screenshots/home.jpg) | [![Halaman beranda English](docs/screenshots/home-en.jpg)](docs/screenshots/home-en.jpg) |

| Game List | Channel Game |
| :---: | :---: |
| [![Daftar game dengan logo resmi dan key art](docs/screenshots/games.jpg)](docs/screenshots/games.jpg) | [![Halaman channel Mobile Legends: Bang Bang](docs/screenshots/game-channel.jpg)](docs/screenshots/game-channel.jpg) |

| Paket & ringkasan pesanan live | Invoice dengan instruksi QRIS |
| :---: | :---: |
| [![Pilihan paket dan ringkasan pesanan live](docs/screenshots/game-packages.jpg)](docs/screenshots/game-packages.jpg) | [![Halaman invoice QRIS](docs/screenshots/invoice-qris.jpg)](docs/screenshots/invoice-qris.jpg) |

| Komunitas | News |
| :---: | :---: |
| [![Cerita komunitas dan formulir kirim](docs/screenshots/community.jpg)](docs/screenshots/community.jpg) | [![Berita dan artikel tutorial](docs/screenshots/news.jpg)](docs/screenshots/news.jpg) |

## Halaman & route

| Halaman | Path | Isi |
| --- | --- | --- |
| Beranda | `/` atau `/beranda` | Hero, statistik, game populer, artikel terbaru, metode pembayaran, CTA |
| Game List | `/games` | Katalog 8 game, pencarian & filter kategori (client-side), kartu game |
| Channel Game | `/game/<slug>` | Nama produk, pilihan paket (harga, harga coret, badge), info produk, formulir order, ringkasan pesanan live, panduan order |
| Komunitas | `/komunitas` (alias `/community`) | Cerita pembeli + formulir kirim cerita (tersimpan ke `data/community.tsv`, menerima `POST`) |
| News | `/news` dan `/news/<slug>` | Daftar artikel + 6 artikel lengkap |
| Panduan / Info | `/panduan` | Langkah order, FAQ, tabel metode pembayaran, kebijakan |
| Lacak Order | `/lacak` | Cari invoice lewat nomor `RG-XXXXX-XXX` |
| Invoice | `/invoice/<id>` | Instruksi bayar (QRIS / VA / transfer internasional), status, tombol "Saya Sudah Bayar" |
| Ganti bahasa | `/lang/<id\|en>?next=<path>` | Menyimpan cookie bahasa lalu kembali ke halaman asal |
| Aset | `/assets/...` dan `/assets/games/...` | Stylesheet, JS, gambar QRIS, wallpaper, favicon, dan 16 file logo/banner resmi game |

### Game yang tersedia

| Game | Publisher | Kategori | Mulai dari |
| --- | --- | --- | --- |
| Mobile Legends: Bang Bang | Moonton | MOBA | Rp1.500 |
| Free Fire | Garena | Battle Royale | Rp1.000 |
| Genshin Impact | HoYoverse | RPG | Rp15.000 |
| Valorant | Riot Games | FPS | Rp14.000 |
| PUBG Mobile | Level Infinite | Battle Royale | Rp15.000 |
| Honkai: Star Rail | HoYoverse | RPG | Rp15.000 |
| Roblox | Roblox Corporation | Sandbox | Rp15.000 |
| Steam Wallet | Valve | Wallet | Rp15.000 |

**81 paket di 8 game**, 2 produk per game. Setiap paket menampilkan harga, harga coret (bila diskon), badge diskon, dan bonus (mis. "Bonus 8", "Total 80 Diamond + hadiah").

## Metode pembayaran (17)

| Grup | Metode | Keterangan |
| --- | --- | --- |
| **QRIS** | QRIS | Satu QR untuk semua bank & e-wallet Indonesia, **biaya admin Rp0**, gambar QR demo statis |
| **Bank Indonesia (8)** | BCA, Mandiri, BNI, BRI, BSI, Permata, CIMB Niaga, Danamon | Nomor Virtual Account, fee tergantung bank (BCA Rp0, lainnya Rp2.500 di demo ini) |
| **Bank internasional (8)** | Maybank, OCBC, UOB, DBS, HSBC, Standard Chartered, Citibank, Wise | Referensi transfer + estimasi kurs, fee Rp10.000–Rp20.000 |

## Alur order

```mermaid
flowchart LR
    A[Pilih game] --> B[Pilih paket]
    B --> C[Isi User ID / Zone / kontak]
    C --> D[Pilih metode pembayaran]
    D --> E[POST /order]
    E --> F[Invoice RG-NNNNN-CCC<br/>disimpan ke data/orders.tsv]
    F --> G[Bayar via QRIS / VA /<br/>transfer internasional]
    G --> H[Saya Sudah Bayar]
    H --> I[Status: Menunggu Verifikasi]
    I --> J[Cek lagi lewat /lacak]
```

1. Pilih game → isi User ID / Zone / kontak → pilih paket & metode pembayaran → **Lanjutkan ke Invoice**.
2. Server membuat invoice `RG-NNNNN-CCC` (5 digit urutan + 3 digit checksum) dengan total = harga paket + biaya admin, lalu menyimpannya ke `data/orders.tsv`.
3. Invoice menampilkan instruksi pembayaran (QRIS / virtual account / transfer internasional) dan badge status.
4. Setelah bayar, tekan **Saya Sudah Bayar** → status berubah dari `Menunggu Pembayaran` menjadi `Menunggu Verifikasi`.
5. Status bisa dicek ulang lewat `/lacak` atau langsung di halaman invoice.

> [!NOTE]
> Ini toko demo: pembayaran dan verifikasi disimulasikan. Tombol konfirmasi hanya memindahkan status ke "Menunggu Verifikasi" tanpa mengecek transfer dana sungguhan, dan gambar QRIS adalah sampel, bukan QR pembayaran live.

## Multi-bahasa (ID / EN)

- Tombol **ID / EN** ada di header setiap halaman. Memilih bahasa memanggil `/lang/<kode>?next=<path>` yang menyimpan cookie `rutz_lang` (berlaku 1 tahun, `Path=/`, `SameSite=Lax`) lalu mengalihkan kembali ke halaman asal (`next` hanya menerima path internal; URL eksternal ditolak dan jatuh ke `/`).
- Tanpa cookie (atau cookie `rutz_lang=id`), seluruh halaman tampil dalam bahasa Indonesia dengan `<html lang="id">`.
- Bila `rutz_lang=en`, server menerjemahkan seluruh teks tampilan: navigasi, footer, beranda, katalog game, produk/paket (nama, bonus, deskripsi, badge), halaman channel + formulir order, komunitas (termasuk 5 cerita awal), news + 6 artikel, panduan, lacak order, invoice (QRIS/VA/transfer internasional), pesan error, serta atribut `placeholder` / `aria-label` / `title` / meta description.
- Penerjemahan dilakukan per simpul teks HTML dan per atribut (bukan replace global), sehingga tag, atribut, harga, nomor invoice, dan data pengguna tidak berubah. Pesan komunitas kiriman pengunjung ditampilkan apa adanya (tidak diterjemahkan).
- Bahasa aktif diatur di HTML (`lang="id"` / `lang="en"`) dan disinkronkan dengan `app.js` (label ringkasan pesanan live, tombol salin, `aria-label`).

## Cara kerja

- **HTTP/1.1 buatan sendiri** — `TcpListener::bind("0.0.0.0:8080")`; setiap `TcpStream` yang diterima diberi batas waktu baca 2 detik agar koneksi diam/preconnect tidak memblokir loop single-threaded.
- **Routing** — halaman `GET`, `POST /order`, `POST /komunitas`, `/invoice/<id>/confirm`, `/lang/<code>`, `/robots.txt`, `/favicon.svg`, `/assets/...`, dan `/assets/games/...`.
- **Rendering** — template HTML dibangun di Rattle; input pengguna di-escape (`&`, `<`, `>`, `"`) sebelum ditulis ke halaman; request `HEAD` hanya mengirim header dengan `Content-Length` yang benar.
- **Penyimpanan** — file TSV datar (`data/orders.tsv`, `data/community.tsv`); folder `data/` dibuat otomatis saat startup.
- **Aset** — 16 file logo/banner resmi game (`<slug>-logo.png`, `<slug>-banner.jpg`); bila request gambar gagal di koneksi tidak stabil, `app.js` mengulanginya sampai 4× dengan `?retry=N`.

## Jalankan cepat

```sh
# 1. Jalankan biner Linux x86_64 siap pakai dari root proyek
chmod +x bin/rutz-game-shop-linux-x86_64
sh tools/run.sh bin/rutz-game-shop-linux-x86_64
# → http://127.0.0.1:8080/
```

```powershell
# 2. Cek HTTP end-to-end (target default http://127.0.0.1:18080)
powershell -ExecutionPolicy Bypass -File tools/smoke_test.ps1 -Base http://127.0.0.1:8080
```

## Build dari source

Compiler Rattle belum punya biner resmi siap pakai untuk Windows, jadi build dilakukan di lingkungan Linux (Alpine/WSL/VM) dengan compiler `rattle` dan library standar `.rti`:

```sh
L=/opt/rt/rattle/lib
/opt/rt/rattle/bin/rattle build --unproved --crate-name shop --output /tmp/out/shop \
  --library-crates core,os,access,heap,global,alloc,std \
  core=$L/core.rti os=$L/os.rti access=$L/access.rti heap=$L/heap.rti \
  global=$L/global.rti alloc=$L/alloc.rti std=$L/std.rti \
  shop=src/main.rt,core,std
```

Atau cukup jalankan `sh tools/build.sh` (timpa `RATTLE_BIN`, `RATTLE_LIB`, `OUT_DIR` bila toolchain ada di lokasi lain). Biner `bin/rutz-game-shop-linux-x86_64` yang disertakan adalah ELF Linux x86_64 hasil build dari `src/main.rt` versi ini (MD5 `17df0c903bbf598ab20dcc90bae6757d`); di Windows jalankan lewat WSL/Linux atau VM.

## Struktur proyek

```
rattle-game-shop/
├─ src/main.rt                 # Seluruh server & template HTML (Rattle, ~3.049 baris)
├─ public/assets/
│  ├─ styles.css               # Tema biru (base #090d19 + aksen rambut biru), wallpaper background.jpg, responsif
│  ├─ app.js                   # Filter game, ringkasan order, salin VA, ganti bahasa (ID/EN), retry gambar
│  ├─ qris.png                 # Gambar QRIS demo
│  ├─ background.jpg           # Wallpaper foto karakter berambut biru
│  ├─ favicon.svg
│  └─ games/                   # Logo resmi + banner per game (16 file)
├─ bin/
│  └─ rutz-game-shop-linux-x86_64   # Biner siap pakai (Linux x86_64)
├─ docs/
│  ├─ cover.png                # Banner cover README
│  └─ screenshots/             # 8 screenshot situs di atas
├─ tools/
│  ├─ build.sh                 # Build dengan compiler Rattle (VM/Linux)
│  ├─ run.sh                   # Jalankan server dari root proyek
│  ├─ check_assets.py          # Validasi aset (kelas CSS, hook JS, file)
│  ├─ make_qris.py             # Membuat ulang public/assets/qris.png (PIL)
│  └─ smoke_test.ps1           # 109 tes HTTP end-to-end
└─ data/                       # Dibuat otomatis saat runtime
   ├─ orders.tsv
   └─ community.tsv
```

### Logo & banner game

Setiap kartu game dan banner channel game memakai **logo resmi** dan **key art resmi** dari publisher masing-masing game, disimpan di `public/assets/games/` dan disajikan server Rattle lewat route `/assets/games/...`:

| Game | Logo (`<slug>-logo.png`) | Banner (`<slug>-banner.jpg`) |
| --- | --- | --- |
| Mobile Legends: Bang Bang | Logo mark "M" dari share image resmi mobilelegends.com | Key art hero MLBB resmi dari mobilelegends.com |
| Free Fire | Wordmark FREE FIRE dari situs resmi ff.garena.com | Key visual karakter resmi dari ff.garena.com |
| Genshin Impact | Ikon resmi Genshin Impact (Google Play resmi) | Key art resmi Genshin Impact (share image resmi HoYoverse) |
| Valorant | Logomark V resmi VALORANT (channel/aset resmi Riot Games) | Key art agen VALORANT resmi (halaman media Riot Games) |
| PUBG Mobile | Logo PUBG MOBILE dari situs resmi pubgmobile.com | Key visual resmi PUBG Mobile (helm ikonik, pubgmobile.com) |
| Honkai: Star Rail | Ikon resmi Honkai: Star Rail (Google Play resmi) | Banner channel YouTube resmi Honkai: Star Rail |
| Roblox | Ikon resmi Roblox (Google Play resmi) | Banner channel YouTube resmi Roblox |
| Steam Wallet | Logo Steam (avatar channel resmi Steam) | Share image resmi Steam Store |

Logo dirender sebagai `<img>` di dalam `.game-mark.has-logo` (varian `.is-wide` untuk wordmark dan `.is-contain` untuk logo transparan); banner dirender sebagai `<img class="game-art-photo">` di kartu dan `<img class="game-banner-photo">` di hero channel, dengan `object-fit: cover`, `object-position` per game, dan overlay gradien dari `.game-art.has-photo::after` / `.game-banner.has-photo::before`.

Logo dan banner tersebut adalah merek dagang / karya berhak cipta publishernya masing-masing dan dipakai di sini untuk keperluan demo / identifikasi produk saja.

## Data & keamanan

- `data/orders.tsv` dan `data/community.tsv` ditulis dengan pemisah tab; input pengguna di-escape (`&`, `<`, `>`, `"`) sebelum dirender ke HTML.
- ID invoice memakai format `RG-NNNNN-CCC` (5 digit urutan + 3 digit checksum).
- Validasi server-side: game, paket, metode pembayaran, dan field wajib dicek — termasuk **Zone ID / Server wajib** untuk Mobile Legends, Genshin Impact, dan Honkai: Star Rail (sesuai atribut `required` di formulir); input tidak valid diarahkan balik dengan `?error=invalid`.
- Flash message invoice (`?created=1`, `?paid=1`) hanya muncul bila statusnya cocok: `created` hanya saat invoice masih `Menunggu Pembayaran`, `paid` hanya setelah status berubah menjadi `Menunggu Verifikasi` — menambahkan query itu manual tidak pernah menampilkan pesan sukses palsu.
- Tidak pernah meminta password/OTP; formulir hanya meminta User ID publik, Zone/Server, dan kontak.
- Koneksi TCP yang dibuka browser tanpa mengirim request (mis. preconnect) mendapat batas waktu baca 2 detik, sehingga tidak memblokir request lain di server single-threaded ini.
- `tools/smoke_test.ps1` memakai stempel unik `uji-NNNNN` untuk pesan uji dan mencatat ID order yang dibuatnya; bila `data/` tersedia di host yang sama, baris uji tersebut dihapus lagi di akhir run (opsional: `-DataDir <path>`).

<p align="center">
  <sub>Dibangun dengan <a href="https://github.com/anthropics/rattle">Rattle</a> · <a href="README.md">Read in English</a></sub>
</p>
