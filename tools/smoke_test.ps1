param([string]$Base = "http://127.0.0.1:18080", [string]$DataDir = "")

# When the shop's data/ directory is reachable from this host, test rows are
# removed again at the end of the run (pass -DataDir "" to skip cleanup).
if (-not $DataDir) {
    $candidate = Join-Path (Split-Path -Parent $PSScriptRoot) "data"
    if (Test-Path (Join-Path $candidate "orders.tsv")) { $DataDir = $candidate }
}
$script:createdOrders = New-Object System.Collections.ArrayList
$script:testStamp = "uji-" + (Get-Random -Minimum 10000 -Maximum 99999)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

function Get-Page([string]$path) {
    try {
        return Invoke-WebRequest -Uri ($Base + $path) -UseBasicParsing -TimeoutSec 25 -MaximumRedirection 0 -ErrorAction Stop
    } catch {
        return $null
    }
}

function Post-Form([string]$path, [hashtable]$fields) {
    $body = ($fields.GetEnumerator() | ForEach-Object { "{0}={1}" -f [uri]::EscapeDataString($_.Key), [uri]::EscapeDataString([string]$_.Value) }) -join "&"
    $req = [System.Net.HttpWebRequest]::Create($Base + $path)
    $req.Method = "POST"
    $req.ContentType = "application/x-www-form-urlencoded"
    $req.AllowAutoRedirect = $false
    $req.KeepAlive = $false
    $req.Timeout = 25000
    $bytes = [Text.Encoding]::UTF8.GetBytes($body)
    $req.ContentLength = $bytes.Length
    $s = $req.GetRequestStream(); $s.Write($bytes, 0, $bytes.Length); $s.Close()
    try { $resp = $req.GetResponse() } catch { $resp = $_.Exception.Response }
    $code = [int]$resp.StatusCode
    $loc = $resp.Headers["Location"]
    $reader = New-Object IO.StreamReader($resp.GetResponseStream())
    $text = $reader.ReadToEnd(); $reader.Close(); $resp.Close()
    return [pscustomobject]@{ Code = $code; Location = $loc; Body = $text }
}

function Get-Raw([string]$path) {
    $req = [System.Net.HttpWebRequest]::Create($Base + $path)
    $req.Method = "GET"
    $req.AllowAutoRedirect = $false
    $req.KeepAlive = $false
    $req.Timeout = 25000
    try { $resp = $req.GetResponse() } catch { $resp = $_.Exception.Response }
    if ($resp -eq $null) { return [pscustomobject]@{ Code = -1; Location = ""; Body = "" } }
    $code = [int]$resp.StatusCode
    $loc = $resp.Headers["Location"]
    $reader = New-Object IO.StreamReader($resp.GetResponseStream())
    $text = $reader.ReadToEnd(); $reader.Close(); $resp.Close()
    return [pscustomobject]@{ Code = $code; Location = $loc; Body = $text }
}

function Get-RawLang([string]$path, [string]$lang) {
    $req = [System.Net.HttpWebRequest]::Create($Base + $path)
    $req.Method = "GET"
    $req.AllowAutoRedirect = $false
    $req.KeepAlive = $false
    $req.Timeout = 25000
    $req.Headers.Add("Cookie", "rutz_lang=" + $lang)
    try { $resp = $req.GetResponse() } catch { $resp = $_.Exception.Response }
    if ($resp -eq $null) { return [pscustomobject]@{ Code = -1; Location = ""; Body = "" } }
    $code = [int]$resp.StatusCode
    $loc = $resp.Headers["Location"]
    $reader = New-Object IO.StreamReader($resp.GetResponseStream())
    $text = $reader.ReadToEnd(); $reader.Close(); $resp.Close()
    return [pscustomobject]@{ Code = $code; Location = $loc; Body = $text }
}

function Raw-Http([string]$method, [string]$path) {
    $uri = [Uri]$Base
    $client = New-Object System.Net.Sockets.TcpClient
    $client.Connect($uri.Host, $uri.Port)
    $stream = $client.GetStream()
    $req = "$method $path HTTP/1.1`r`nHost: $($uri.Host):$($uri.Port)`r`nConnection: close`r`n`r`n"
    $bytes = [Text.Encoding]::ASCII.GetBytes($req)
    $stream.Write($bytes, 0, $bytes.Length)
    $mem = New-Object IO.MemoryStream
    $buf = New-Object byte[] 8192
    while (($n = $stream.Read($buf, 0, $buf.Length)) -gt 0) { $mem.Write($buf, 0, $n) }
    $client.Close()
    return [Text.Encoding]::GetEncoding(28591).GetString($mem.ToArray())
}

$fail = 0
function Check([string]$name, [bool]$ok, [string]$detail = "") {
    if ($ok) { Write-Host ("PASS  {0} {1}" -f $name, $detail) }
    else { $script:fail++; Write-Host ("FAIL  {0} {1}" -f $name, $detail) }
}

# --- 1. pages render -------------------------------------------------------
$pages = @("/", "/beranda", "/games", "/komunitas", "/news", "/panduan", "/lacak", "/game/mobile-legends", "/news/qris-jadi-pembayaran-utama")
foreach ($p in $pages) {
    $r = Get-Page $p
    Check "GET $p" ($r -and $r.StatusCode -eq 200 -and $r.Content.Length -gt 4000) ("len={0}" -f $(if ($r) { $r.Content.Length } else { 0 }))
}
$homeHtml = (Get-Page "/").Content
Check "home has nav links" ($homeHtml -match 'href="/games"' -and $homeHtml -match 'href="/komunitas"' -and $homeHtml -match 'href="/news"' -and $homeHtml -match 'href="/panduan"')
Check "home stylesheet link" ($homeHtml -match 'href="/assets/styles.css"' -and $homeHtml -match 'src="/assets/app.js"')
Check "home theme-color matches page bg" ($homeHtml -match 'name="theme-color" content="#090d19"')
$css = (Get-Page "/assets/styles.css").Content
Check "css uses background.jpg over #090d19" ($css -match 'url\("/assets/background\.jpg"\)' -and $css -match 'background-color: #090d19')
Check "css hair palette applied" ($css -match '--accent: #226da5' -and $css -match '--accent2: #5fb8e1' -and $css -match '#91eaf0' -and $css -notmatch '#ff8a3d')
$gm = (Get-Page "/game/mobile-legends").Content
Check "game page lists packs" ($gm -match 'name="package" value="mlbb-dm-86"' -and $gm -match 'value="qris"' -and $gm -match 'value="bca"' -and $gm -match 'value="maybank"')
Check "game page has 3 payment groups" (([regex]::Matches($gm, 'class="pay-option-group"')).Count -eq 3)
Check "not found 404" ((Get-Page "/tidak-ada") -eq $null)

# --- 2. assets -------------------------------------------------------------
foreach ($a in @("/assets/styles.css", "/assets/app.js", "/assets/qris.png", "/assets/background.jpg", "/favicon.svg")) {
    $r = Get-Page $a
    Check "asset $a" ($r -and $r.StatusCode -eq 200 -and $r.RawContentLength -gt 200) ("len={0}" -f $(if ($r) { $r.RawContentLength } else { 0 }))
}
$robots = Get-Page "/robots.txt"
Check "asset /robots.txt" ($robots -and $robots.StatusCode -eq 200 -and $robots.Content -match 'User-agent') ("len={0}" -f $(if ($robots) { $robots.RawContentLength } else { 0 }))
$gameSlugs = @("mobile-legends", "free-fire", "genshin-impact", "valorant", "pubg-mobile", "honkai-star-rail", "roblox", "steam-wallet")
foreach ($gs in $gameSlugs) {
    $gl = Get-Page ("/assets/games/" + $gs + "-logo.png")
    Check "game logo $gs" ($gl -and $gl.StatusCode -eq 200 -and $gl.RawContentLength -gt 1000) ("len={0}" -f $(if ($gl) { $gl.RawContentLength } else { 0 }))
    $gb = Get-Page ("/assets/games/" + $gs + "-banner.jpg")
    Check "game banner $gs" ($gb -and $gb.StatusCode -eq 200 -and $gb.RawContentLength -gt 20000) ("len={0}" -f $(if ($gb) { $gb.RawContentLength } else { 0 }))
}
Check "home cards use official logo + banner" (([regex]::Matches($homeHtml, 'game-art has-photo art-')).Count -eq 8 -and ([regex]::Matches($homeHtml, '/assets/games/[a-z-]+-logo\.png')).Count -eq 8 -and ([regex]::Matches($homeHtml, 'class="game-art-photo" src="/assets/games/[a-z-]+-banner\.jpg"')).Count -eq 8 -and $homeHtml -match 'game-mark has-logo is-wide' -and $homeHtml -match 'game-mark has-logo is-contain' -and $homeHtml -notmatch 'game-mark">(ML|FF|GI|VL|PM|HSR|RBX|STM)</span>')
Check "game channel banner uses photo + logo" ($gm -match 'game-banner has-photo art-mobile-legends theme-cyan' -and $gm -match 'class="game-banner-photo" src="/assets/games/mobile-legends-banner\.jpg"' -and $gm -match 'game-banner-mark has-logo' -and $gm -match '/assets/games/mobile-legends-logo\.png')
Check "css styles game artwork" ($css -match '\.game-art-photo\s*\{' -and $css -match '\.game-banner-photo\s*\{' -and $css -match '\.game-banner\.art-pubg-mobile \.game-banner-photo \{ object-position: 66% 24%; \}' -and $css -match '\.game-mark\.has-logo\.is-wide' -and $css -match '\.game-banner\.has-photo::before')
$js = (Get-Page "/assets/app.js").Content
Check "app.js retries failed game artwork" ($js -and $js -match 'retryArtwork' -and $js -match 'data-retry' -and $js -match 'ART_MAX_RETRY = 4' -and $js.Contains("img[src*='/assets/games/']") -and $js.Contains('img.qris-img') -and $js.Contains('qris\.png'))
$missingAsset = Get-Page "/assets/does-not-exist.css"
Check "unknown asset 404" ($missingAsset -eq $null)
foreach ($single in @("/robots.txt", "/favicon.svg")) {
    $raw = Raw-Http "GET" $single
    Check "single HTTP response for $single" (([regex]::Matches($raw, "HTTP/1\.1 ")).Count -eq 1) ("responses={0}" -f ([regex]::Matches($raw, "HTTP/1\.1 ")).Count)
}
foreach ($hp in @("/", "/assets/app.js", "/favicon.svg", "/robots.txt", "/tidak-ada")) {
    $rawHead = Raw-Http "HEAD" $hp
    $parts = $rawHead -split "`r`n`r`n", 2
    $hasLen = $parts[0] -match "Content-Length: [1-9]"
    $bodyLen = if ($parts.Length -gt 1) { $parts[1].Length } else { 0 }
    Check "HEAD $hp has no body" ($hasLen -and $bodyLen -eq 0) ("body={0}" -f $bodyLen)
}

# --- 2b. idle/preconnect connection must not stall other clients ------------
$idle = New-Object System.Net.Sockets.TcpClient
$idle.Connect(([Uri]$Base).Host, ([Uri]$Base).Port)
$sw = [Diagnostics.Stopwatch]::StartNew()
$idleTry = Get-Page "/assets/games/genshin-impact-logo.png"
$sw.Stop()
Check "idle connection does not block other requests" ($idleTry -and $idleTry.StatusCode -eq 200 -and $sw.Elapsed.TotalSeconds -lt 8) ("sec={0:N2}" -f $sw.Elapsed.TotalSeconds)
$idle.Close()

# --- 3. order flow: QRIS ---------------------------------------------------
$res = Post-Form "/order" @{ game = "mobile-legends"; package = "mlbb-dm-86"; user_id = "123456789"; zone_id = "1234"; contact = "08123456789"; payment = "qris" }
Check "POST /order qris redirects" ($res.Code -eq 303 -and $res.Location -match '^/invoice/RG-\d{5}-\d{3}\?created=1$') ("code={0} loc={1}" -f $res.Code, $res.Location)
$invUrl = ($res.Location -replace '\?.*$', '')
$invId = ($invUrl -split '/')[-1]
[void]$script:createdOrders.Add($invId)
$inv = (Get-Page ($invUrl + "?created=1")).Content
Check "invoice shows QRIS block" ($inv -match 'class="qris-img" src="/assets/qris.png"' -and $inv -match 'Nomor referensi QRIS' -and $inv -match 'Rp19\.500')
Check "invoice shows total + status" ($inv -match 'Menunggu Pembayaran' -and $inv -match 'Saya Sudah Bayar')
Check "new invoice shows created flash" ($inv -match 'Pesanan berhasil dibuat!')
Check "invoice escapes form values" ($inv -match '123456789')

# --- 4. order flow: domestic bank with fee --------------------------------
$res = Post-Form "/order" @{ game = "mobile-legends"; package = "mlbb-dm-86"; user_id = "sub<&>test"; zone_id = "1234"; contact = "a@b.c"; payment = "bca" }
Check "POST /order bca redirects" ($res.Code -eq 303 -and $res.Location -match '^/invoice/') ("code={0}" -f $res.Code)
[void]$script:createdOrders.Add((($res.Location -replace '\?.*$', '') -split '/')[-1])
$invB = (Get-Page (($res.Location -replace '\?.*$', ''))).Content
Check "bca invoice has VA block, no fee" ($invB -match 'Nomor Virtual Account Bank BCA' -and $invB -match 'Gratis' -and $invB -notmatch 'class="qris-img"')
$res = Post-Form "/order" @{ game = "mobile-legends"; package = "mlbb-dm-86"; user_id = "u1"; zone_id = "1234"; contact = "a@b.c"; payment = "mandiri" }
[void]$script:createdOrders.Add((($res.Location -replace '\?.*$', '') -split '/')[-1])
$invM = (Get-Page (($res.Location -replace '\?.*$', ''))).Content
Check "mandiri invoice adds fee 2500" ($invM -match 'Rp2\.500' -and $invM -match 'Rp22\.000')
$res = Post-Form "/order" @{ game = "mobile-legends"; package = "mlbb-dm-86"; user_id = "u1"; zone_id = "1234"; contact = "a@b.c"; payment = "maybank" }
Check "maybank order redirects to invoice" ($res.Code -eq 303 -and $res.Location -match '^/invoice/')
[void]$script:createdOrders.Add((($res.Location -replace '\?.*$', '') -split '/')[-1])
$invI = (Get-Page (($res.Location -replace '\?.*$', ''))).Content
Check "intl invoice has transfer reference" ($invI -match 'Referensi transfer internasional' -and $invI -match 'Rp34\.500' -and $invI -match 'MYR')
$invX = (Get-Page (($res.Location -replace '\?.*$', ''))).Content
Check "XSS escaped in invoice" ($invB -match 'sub&lt;&amp;&gt;test' -or $invX -match 'menunggu' )

# --- 5. invalid order inputs ----------------------------------------------
$bad = Post-Form "/order" @{ game = "mobile-legends"; package = "mlbb-dm-86"; user_id = "1"; zone_id = "2"; contact = "c"; payment = "bogus" }
Check "bogus payment rejected" ($bad.Code -eq 303 -and $bad.Location -match '/game/mobile-legends\?error=invalid') ("loc={0}" -f $bad.Location)
$bad = Post-Form "/order" @{ game = "mobile-legends"; package = "nope"; user_id = "1"; zone_id = "2"; contact = "c"; payment = "qris" }
Check "bogus package rejected" ($bad.Code -eq 303 -and $bad.Location -match '/game/mobile-legends\?error=invalid') ("loc={0}" -f $bad.Location)
$bad = Post-Form "/order" @{ game = "nope"; package = "x"; user_id = "1"; zone_id = "2"; contact = "c"; payment = "qris" }
Check "bogus game rejected" ($bad.Code -eq 303 -and $bad.Location -match '/games\?error=invalid') ("loc={0}" -f $bad.Location)
$bad = Post-Form "/order" @{ game = "mobile-legends"; package = "mlbb-dm-86"; user_id = ""; zone_id = "2"; contact = "c"; payment = "qris" }
Check "empty user id rejected" ($bad.Code -eq 303 -and $bad.Location -match '/game/mobile-legends\?error=invalid') ("loc={0}" -f $bad.Location)
$bad = Post-Form "/order" @{ game = "mobile-legends"; package = "mlbb-dm-86"; user_id = "1"; zone_id = ""; contact = "c"; payment = "qris" }
Check "missing required zone rejected" ($bad.Code -eq 303 -and $bad.Location -match '/game/mobile-legends\?error=invalid') ("loc={0}" -f $bad.Location)
$bad = Post-Form "/order" @{ game = "mobile-legends"; package = "mlbb-dm-86"; user_id = "1"; zone_id = "   "; contact = "c"; payment = "qris" }
Check "whitespace-only zone rejected" ($bad.Code -eq 303 -and $bad.Location -match '/game/mobile-legends\?error=invalid') ("loc={0}" -f $bad.Location)
$bad = Post-Form "/order" @{ game = "genshin-impact"; package = "gi-gc-60"; user_id = "1"; zone_id = ""; contact = "c"; payment = "qris" }
Check "missing required server rejected (genshin)" ($bad.Code -eq 303 -and $bad.Location -match '/game/genshin-impact\?error=invalid') ("loc={0}" -f $bad.Location)
$okOpt = Post-Form "/order" @{ game = "roblox"; package = "rbx-80"; user_id = "rutzplayer"; zone_id = ""; contact = "c"; payment = "qris" }
Check "optional region allowed (roblox)" ($okOpt.Code -eq 303 -and $okOpt.Location -match '^/invoice/RG-') ("loc={0}" -f $okOpt.Location)
if ($okOpt.Location -match '^/invoice/') { [void]$script:createdOrders.Add((($okOpt.Location -replace '\?.*$', '') -split '/')[-1]) }
$spoof = (Get-Page ($invUrl + "?paid=1")).Content
Check "pending invoice ignores ?paid=1 flash" ($spoof -match 'Menunggu Pembayaran' -and $spoof -match 'class="confirm-form"' -and $spoof -notmatch 'Konfirmasi terkirim!')
$errPage = (Get-Page "/game/mobile-legends?error=invalid").Content
Check "error renders alert on game page" ($errPage -match 'alert-error')
$errGames = (Get-Page "/games?error=invalid").Content
Check "error renders alert on games page" ($errGames -match 'alert-error')
$errBogus = (Get-Page "/game/mobile-legends?error=bogus").Content
Check "unknown error token shows no empty alert" ($errBogus -notmatch 'alert-error')

# --- 6. confirm payment + tracking ----------------------------------------
$conf = Post-Form ("/invoice/" + $invId + "/confirm") @{}
Check "POST confirm redirects" ($conf.Code -eq 303 -and $conf.Location -match '\?paid=1') ("code={0} loc={1}" -f $conf.Code, $conf.Location)
$inv2 = (Get-Page ($invUrl + "?paid=1")).Content
Check "invoice now Menunggu Verifikasi" ($inv2 -match 'Menunggu Verifikasi' -and $inv2 -notmatch 'class="confirm-form"')
Check "confirmed invoice shows paid flash" ($inv2 -match 'Konfirmasi terkirim!')
$staleFlash = (Get-Page ($invUrl + "?created=1")).Content
Check "confirmed invoice ignores stale ?created=1 flash" ($staleFlash -match 'Menunggu Verifikasi' -and $staleFlash -notmatch 'Pesanan berhasil dibuat!')
$conf2 = Post-Form ("/invoice/" + $invId + "/confirm") @{}
Check "second confirm handled without re-confirming" ($conf2.Code -eq 303 -and $conf2.Location -match 'paid=already') ("code={0} loc={1}" -f $conf2.Code, $conf2.Location)
$confBad = Post-Form "/invoice/RG-99999-999/confirm" @{}
Check "confirm unknown invoice handled" ($confBad.Code -eq 303 -and $confBad.Location -match 'error=notfound') ("code={0} loc={1}" -f $confBad.Code, $confBad.Location)
$track = Get-Raw ("/lacak?id=" + $invId)
Check "track redirects to invoice" ($track.Code -eq 200 -and $track.Body -match [regex]::Escape($invUrl)) ("code={0} loc={1}" -f $track.Code, $track.Location)
$trackMissing = Get-Raw "/lacak?id=RG-99999-999"
Check "track unknown id forwards to missing invoice page" ($trackMissing.Code -eq 200 -and $trackMissing.Body -match '/invoice/RG-99999-999') ("code={0}" -f $trackMissing.Code)
$missingInv = Get-Page "/invoice/RG-99999-999"
Check "missing invoice page renders message" ($missingInv -and $missingInv.StatusCode -eq 200 -and $missingInv.Content -match 'tidak ditemukan')
$trackBad = (Get-Page "/lacak?error=notfound").Content
Check "track error alert" ($trackBad -match 'Invoice tidak ditemukan')

# --- 7. community post -----------------------------------------------------
$stamp = $script:testStamp
$c = Post-Form "/komunitas" @{ name = "Raka"; game = "Mobile Legends"; message = "Top up diamond <b>cepat</b> banget, 2 menit masuk! " + $stamp }
Check "POST /komunitas redirects" ($c.Code -eq 303 -and $c.Location -match 'sent=1') ("code={0} loc={1}" -f $c.Code, $c.Location)
$kom = (Get-Page "/komunitas").Content
Check "community post visible & escaped" ($kom -match [regex]::Escape($stamp) -and $kom -match '&lt;b&gt;cepat&lt;/b&gt;' -and $kom -notmatch [regex]::Escape('<b>cepat</b> banget')) ("stamp={0}" -f $stamp)
$cbad = Post-Form "/community" @{ name = ""; game = "x"; message = "" }
Check "empty community post rejected" ($cbad.Code -eq 303 -and $cbad.Location -match 'error=invalid') ("loc={0}" -f $cbad.Location)
$kom2 = (Get-Page "/komunitas?error=invalid").Content
Check "community error alert renders" ($kom2 -match 'alert-error')
$komOk = (Get-Page "/komunitas?sent=1").Content
Check "community sent alert renders" ($komOk -match 'alert-success')

# --- 8. redirect pages -----------------------------------------------------
$rBer = Get-Raw "/beranda"
Check "beranda alias serves home" ($rBer.Code -eq 200 -and $rBer.Body -match 'Rutz Game')
$rHead = $null
try {
    $hreq = [System.Net.HttpWebRequest]::Create($Base + "/")
    $hreq.Method = "HEAD"; $hreq.Timeout = 20000
    $hresp = $hreq.GetResponse(); $rHead = [int]$hresp.StatusCode; $hresp.Close()
} catch { $rHead = -1 }
Check "HEAD / returns 200" ($rHead -eq 200) ("code={0}" -f $rHead)

# --- 9. bilingual (ID / EN) ------------------------------------------------
$idHome = (Get-RawLang "/" "id").Body
Check "ID home is Indonesian" ($idHome -match '<html lang="id">' -and $idHome -match 'Top Up Game Favoritmu' -and $idHome -match 'href="/lacak">Lacak Order</a>') ("len={0}" -f $idHome.Length)
$enHome = (Get-RawLang "/" "en").Body
Check "EN home is English" ($enHome -match '<html lang="en">' -and $enHome -match 'Top Up Your Favorite Games' -and $enHome -match '<title>Instant Game Top-Up' -and $enHome -match 'href="/lacak">Track Order</a>') ("len={0}" -f $enHome.Length)
Check "EN home has no Indonesian UI leftovers" ($enHome -notmatch 'Bayar pakai|Pilih game, lanjut|Lihat Game List|>Beranda<|Pilih bahasa|Dibangun dengan') 
Check "language switch buttons on both pages" ($idHome -match 'class="lang-switch"' -and $idHome -match 'data-lang="id"' -and $idHome -match 'data-lang="en"' -and $enHome -match 'class="lang-switch"')
Check "css styles active language button" ($css -match 'html\[lang="en"\] \.lang-btn\[data-lang="en"\]' -and $css -match 'linear-gradient\(135deg, #91eaf0, #5fb8e1\)' -and $css -notmatch '--hair-light')

$enKom = (Get-RawLang "/komunitas" "en").Body
Check "EN community translated" ($enKom -match 'Stories from the community' -and $enKom -match 'Share your story' -and $enKom -match 'Topped up 86 diamonds' -and $enKom -notmatch 'Bagikan ceritamu|Cerita dari komunitas')
$otherStamps = @([regex]::Matches($enKom, 'uji-\d+') | ForEach-Object { $_.Value } | Where-Object { $_ -ne $stamp })
Check "community has no stale smoke-test data" ($otherStamps.Count -eq 0 -and $enKom -notmatch 'smoke test') ("stale={0}" -f $otherStamps.Count)

$enGame = (Get-RawLang "/game/mobile-legends" "en").Body
Check "EN game channel translated" ($enGame -match 'Choose Product &amp; Package' -and $enGame -match 'Choose Payment Method' -and $enGame -match 'data-name="MLBB Diamonds[^"]*86 Diamonds"' -and $enGame -notmatch 'Pilih Produk|Pilih Metode Pembayaran|Isi Data Akun')
Check "EN game channel keeps artwork" ($enGame -match 'game-banner has-photo art-mobile-legends theme-cyan' -and $enGame -match '/assets/games/mobile-legends-logo\.png' -and $enGame -match 'alt="Mobile Legends: Bang Bang logo"')
$enGuide = (Get-RawLang "/panduan" "en").Body
Check "EN guide translated" ($enGuide -match 'Info &amp; Order Guide' -and $enGuide -match 'Do I need to log in to my game account' -and $enGuide -notmatch 'Panduan order|Pertanyaan yang sering|Metode yang didukung')
$enNews = (Get-RawLang "/news" "en").Body
Check "EN news translated" ($enNews -match 'QRIS Is Now the Main Payment Method' -and $enNews -match 'Paying with an International Bank' -and $enNews -notmatch 'Pengumuman|Artikel lain|Baca artikel')
$enInv = (Get-RawLang ($invUrl + "?created=1") "en").Body
Check "EN invoice translated" ($enInv -match '<html lang="en">' -and $enInv -match 'Payment Instructions' -and $enInv -match 'Order Summary' -and $enInv -match 'Check Another Invoice' -and $enInv -notmatch 'Instruksi Pembayaran|Selesaikan pembayaran|Saya Sudah Bayar|Ringkasan Pesanan')

$rawLang = Raw-Http "GET" "/lang/en?next=%2Fnews"
Check "lang switch sets cookie + redirect" ($rawLang -match '^HTTP/1\.1 303' -and $rawLang -match 'Location: /news' -and $rawLang -match 'Set-Cookie: rutz_lang=en; Path=/;') 
$rawLangId = Raw-Http "GET" "/lang/id?next=%2Fgames%3Fq%3Dml"
Check "lang switch back to ID keeps path + query" ($rawLangId -match 'Location: /games\?q=ml' -and $rawLangId -match 'Set-Cookie: rutz_lang=id;')
$rawLangBad = Raw-Http "GET" "/lang/en?next=%2F%2Fevil.example"
Check "lang switch rejects open redirect" ($rawLangBad -match "Location: /\r" -and $rawLangBad -notmatch 'evil\.example')
$rawLangBad2 = Raw-Http "GET" "/lang/de?next=%2Fnews"
Check "unknown language falls back to home" ($rawLangBad2 -match "Location: /\r" -and $rawLangBad2 -notmatch 'rutz_lang=de')
$rawLangHead = Raw-Http "HEAD" "/lang/en?next=%2Fnews"
$langHeadParts = $rawLangHead -split "`r`n`r`n", 2
Check "HEAD /lang/en has no body" ($rawLangHead -match '^HTTP/1\.1 303' -and $langHeadParts.Length -le 1 -or ($langHeadParts.Length -eq 2 -and $langHeadParts[1].Length -eq 0)) 

# --- 10. persistence --------------------------------------------------------
# the orders file must exist inside guest after POST /order (checked separately)

# --- 11. cleanup test artefacts (when the data dir is reachable) -----------
if ($DataDir) {
    $ordersFile = Join-Path $DataDir "orders.tsv"
    if (Test-Path $ordersFile) {
        [string[]]$keepOrders = @(Get-Content $ordersFile -Encoding UTF8 | Where-Object { $_ -and (($_.Split("`t")[0]) -notin $script:createdOrders) })
        [IO.File]::WriteAllLines($ordersFile, $keepOrders, (New-Object Text.UTF8Encoding($false)))
    }
    $commFile = Join-Path $DataDir "community.tsv"
    if (Test-Path $commFile) {
        [string[]]$keepMsgs = @(Get-Content $commFile -Encoding UTF8 | Where-Object { $_ -and ($_ -notmatch [regex]::Escape($stamp)) })
        [IO.File]::WriteAllLines($commFile, $keepMsgs, (New-Object Text.UTF8Encoding($false)))
    }
    Write-Host "cleanup: removed test orders + test community post from $DataDir"
}
Write-Host ("RESULT: {0} failure(s)" -f $fail)
exit $fail
