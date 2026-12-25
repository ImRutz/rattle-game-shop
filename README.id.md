# RutzGame Store

**Bahasa Indonesia** | [English](README.md)

Website jualan online untuk top up game dan voucher, ditulis sepenuhnya dengan bahasa pemrograman **Rattle** (`src/main.rt`, ±3.049 baris). Server HTTP-nya berjalan di atas `std::net::TcpListener` milik library standar Rattle - tanpa framework web eksternal. Antarmuka tersedia dalam **dua bahasa: Indonesia (default) dan Inggris**.

**Repo:** https://github.com/ImRutz/rattle-game-shop

## Fitur

| Halaman | Path | Isi |
| --- | --- | --- |
| Beranda | `/` atau `/beranda` | Hero, statistik, game populer, artikel terbaru, metode pembayaran, CTA |
| Game List | `/games` | Katalog 8 game, pencarian & filter kategori (client-side), kartu game |
| Channel Game | `/game/<slug>` | Nama produk, pilihan paket (harga, coret, badge), info produk, form order, ringkasan pesanan live, panduan order |
| Komunitas | `/komunitas` | Cerita pembeli, form kirim cerita (tersimpan ke `data/community.tsv`) |
| News | `/news` | Daftar artikel + halaman artikel `/news/<slug>` |
| Panduan / Info | `/panduan` | Langkah order, FAQ, tabel metode pembayaran, kebijakan |
| Lacak Order | `/lacak` | Cari invoice lewat nomor `RG-XXXXX-XXX` |
| Invoice | `/invoice/<id>` | Instruksi bayar, nomor VA / referensi transfer / QRIS, tombol konfirmasi "Saya Sudah Bayar" |

### Game yang tersedia

Mobile Legends: Bang Bang, Free Fire, Genshin Impact, Valorant, PUBG Mobile, Honkai: Star Rail, Roblox, dan Steam Wallet (total 81 paket di 8 game, masing-masing 2 produk).

### Metode pembayaran (17)

- **QRIS** — satu QR untuk semua bank & e-wallet, biaya admin Rp0.
- **Bank Indonesia (domestik)** — BCA, Mandiri, BNI, BRI, BSI, Permata, CIMB Niaga, Danamon (nomor Virtual Account, fee sesuai bank).
- **Bank luar negeri / internasional** — Maybank, OCBC, UOB, DBS, HSBC, Standard Chartered, Citibank, Wise (referensi transfer + estimasi kurs).

### Alur order

1. Pilih game → isi User ID / Zone / kontak → pilih paket & metode pembayaran → **Lanjutkan ke Invoice**.
2. Server membuat invoice (`RG-NNNNN-CCC`) dengan total = harga paket + biaya admin, lalu menyimpannya ke `data/orders.tsv`.
3. Invoice menampilkan instruksi pembayaran (QRIS / VA / transfer internasional).
4. Setelah bayar, tekan **Saya Sudah Bayar** → status berubah dari `Menunggu Pembayaran` menjadi `Menunggu Verifikasi`.
5. Status bisa dicek ulang lewat `/lacak` atau langsung di halaman invoice.

### Multi-bahasa (ID / EN)

- Tombol **ID / EN** ada di header setiap halaman. Memilih bahasa memanggil `/lang/<kode>?next=<path>` yang menyimpan cookie `rutz_lang` (berlaku 1 tahun, `Path=/`, `SameSite=Lax`) lalu mengalihkan kembali ke halaman asal (`next` hanya menerima path internal; URL eksternal ditolak dan jatuh ke `/`).
- Tanpa cookie (atau cookie `rutz_lang=id`), seluruh halaman tampil dalam bahasa Indonesia dengan `<html lang="id">`.
- Bila `rutz_lang=en`, server menerjemahkan seluruh teks tampilan: navigasi, footer, beranda, katalog game, produk/paket (nama, bonus, deskripsi, badge), halaman channel + formulir order, komunitas (termasuk 5 cerita awal), news + 6 artikel, panduan, lacak order, invoice (QRIS/VA/transfer internasional), pesan error, serta atribut `placeholder` / `aria-label` / `title` / meta description.
- Penerjemahan dilakukan per simpul teks HTML dan per atribut (bukan replace global), sehingga tag, atribut, harga, nomor invoice, dan data pengguna tidak berubah. Pesan komunitas kiriman pengunjung ditampilkan apa adanya (tidak diterjemahkan).
- Bahasa aktif diatur di HTML (`lang="id"` / `lang="en"`) dan disinkronkan dengan `app.js` (label ringkasan pesanan live, tombol salin, `aria-label`).

## Struktur proyek

```
rattle-game-shop/
├─ src/main.rt                 # Seluruh server & template HTML (Rattle)
├─ public/assets/
│  ├─ styles.css               # Tema biru (dasar #090d19 + aksen rambut biru), wallpaper background.jpg, responsif
│  ├─ app.js                   # Filter game, ringkasan pesanan, copy VA, toggle bahasa (ID/EN)
│  ├─ qris.png                 # Gambar QRIS demo
│  ├─ background.jpg           # Foto latar karakter berambut biru
│  ├─ favicon.svg
│  └─ games/                   # Logo resmi + banner foto tiap game (16 file: <slug>-logo.png, <slug>-banner.jpg)
├─ bin/
│  └─ rutz-game-shop-linux-x86_64   # Biner hasil build (Linux x86_64, siap jalan)
├─ tools/
│  ├─ build.sh                 # Build di dalam VM/Linux dengan compiler Rattle
│  ├─ run.sh                   # Jalankan server dari root proyek
│  ├─ check_assets.py          # Validasi aset (tautan CSS/JS, ukuran, gambar)
│  ├─ make_qris.py             # Generator ulang public/assets/qris.png (PIL)
│  └─ smoke_test.ps1           # Uji HTTP end-to-end (halaman, order, invoice, komunitas, ID/EN)
└─ data/                       # Dibuat otomatis saat runtime
   ├─ orders.tsv
   └─ community.tsv
```

### Logo & banner foto game

Setiap kartu game dan banner channel game memakai **logo resmi** dan **foto banner resmi** dari penerbit masing-masing game (disimpan di `public/assets/games/` dan disajikan server Rattle lewat route `/assets/games/...`):

| Game | Logo (`<slug>-logo.png`) | Banner (`<slug>-banner.jpg`) |
| --- | --- | --- |
| Mobile Legends: Bang Bang | Logo mark "M" dari gambar share resmi mobilelegends.com | Key art resmi hero MLBB dari mobilelegends.com |
| Free Fire | Wordmark FREE FIRE dari situs resmi ff.garena.com | Key visual resmi karakter dari ff.garena.com |
| Genshin Impact | Ikon resmi Genshin Impact (Google Play resmi) | Key art resmi Genshin Impact (gambar share resmi HoYoverse) |
| Valorant | Logomark V resmi Valorant (channel/aset resmi Riot Games) | Key art resmi agen VALORANT (halaman media resmi Riot Games) |
| PUBG Mobile | Logo PUBG MOBILE dari situs resmi pubgmobile.com | Key visual resmi PUBG Mobile (helm legendaris, pubgmobile.com) |
| Honkai: Star Rail | Ikon resmi Honkai: Star Rail (Google Play resmi) | Banner channel YouTube resmi Honkai: Star Rail |
| Roblox | Ikon resmi Roblox (Google Play resmi) | Banner channel YouTube resmi Roblox |
| Steam Wallet | Logo Steam (avatar channel resmi Steam) | Gambar share resmi Steam Store |

Logo dan banner tersebut adalah merek dagang / karya berhak cipta penerbit masing-masing dan dipakai di sini untuk keperluan demo/identifikasi produk. Logo tampil sebagai `<img>` di dalam `.game-mark.has-logo` (varian `.is-wide` untuk wordmark dan `.is-contain` untuk logo transparan); banner tampil sebagai elemen `<img class="game-art-photo">` di kartu dan `<img class="game-banner-photo">` di hero channel (CSS `object-fit: cover` + `object-position` per game, dengan lapisan gradien `.game-art.has-photo::after` / `.game-banner.has-photo::before`).
Karena koneksi bisa terputus sesaat saat banyak gambar dimuat bersamaan, `app.js` memasang penangkap event `error` untuk gambar `/assets/games/...`: setiap logo/banner yang gagal dimuat ulang otomatis dengan query `?retry=N` hingga 4 kali (termasuk gambar yang gagal sebelum skrip terpasang).

## Build

Compiler Rattle tidak punya rilis biner resmi untuk Windows; build dilakukan di lingkungan Linux dengan compiler `rattle` dan `.rti` library standar.

```sh
# from the project root, di Linux/Alpine/WSL/VM:
L=/opt/rt/rattle/lib
/opt/rt/rattle/bin/rattle build --unproved --crate-name shop --output /tmp/out/shop \
  --library-crates core,os,access,heap,global,alloc,std \
  core=$L/core.rti os=$L/os.rti access=$L/access.rti heap=$L/heap.rti \
  global=$L/global.rti alloc=$L/alloc.rti std=$L/std.rti \
  shop=src/main.rt,core,std
```

Atau jalankan `sh tools/build.sh` (sesuaikan `RATTLE_BIN` dan `RATTLE_LIB` bila perlu).

## Menjalankan

```sh
# jalankan dari root proyek agar aset (public/assets) dan data/ ditemukan
chmod +x bin/rutz-game-shop-linux-x86_64
sh tools/run.sh bin/rutz-game-shop-linux-x86_64
# server listen di 0.0.0.0:8080
```

Biner `bin/rutz-game-shop-linux-x86_64` adalah ELF Linux x86_64 hasil build dari `src/main.rt` versi ini (MD5 biner `17df0c903bbf598ab20dcc90bae6757d`); di Windows jalankan lewat WSL/Linux atau VM Alpine yang dipakai saat pengembangan.

Buka `http://127.0.0.1:8080/`.

## Data & keamanan

- `data/orders.tsv` dan `data/community.tsv` ditulis dengan pemisah tab; input pengguna di-escape (`&`, `<`, `>`, `"`) sebelum ditampilkan ke HTML.
- ID invoice berformat `RG-NNNNN-CCC` (5 digit urutan + 3 digit checksum).
- Validasi server: game, paket, metode pembayaran, dan field wajib diperiksa — termasuk **Zone ID / Server wajib** untuk Mobile Legends, Genshin Impact, dan Honkai: Star Rail (sama seperti atribut `required` di formulir); input tidak valid dialihkan kembali dengan `?error=invalid`.
- Pesan kilat di invoice (`?created=1`, `?paid=1`) hanya tampil bila statusnya cocok: `created` hanya saat invoice masih `Menunggu Pembayaran`, `paid` hanya setelah status berubah menjadi `Menunggu Verifikasi` — menambahkan query itu manual ke invoice yang belum/sudah dibayar tidak memunculkan pesan sukses palsu.
- Tidak ada password/OTP yang diminta; form hanya meminta User ID publik, Zone/Server, dan kontak.
- Koneksi TCP yang dibuka browser tanpa mengirim request (mis. preconnect) diberi batas waktu baca 2 detik, sehingga tidak memblokir request lain pada server single-threaded ini.
- `tools/smoke_test.ps1` memakai stempel unik `uji-NNNNN` untuk pesan uji dan mencatat ID order yang dibuat; bila `data/` ada di host yang sama, baris uji tersebut dihapus lagi di akhir pengujian (opsional: `-DataDir <path>`).

> Demo: pembayaran dan verifikasi bersifat simulasi — tombol konfirmasi mengubah status menjadi "Menunggu Verifikasi" tanpa mengecek mutasi dana sungguhan. Gambar QRIS adalah contoh, bukan QR pembayaran aktif.
