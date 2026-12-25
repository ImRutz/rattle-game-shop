/* Rutz Game — progressive enhancement for the Rattle-rendered pages.
   Everything works without JS except: mobile nav toggle, game search/filter,
   live order summary, copy buttons and back-to-top. */
(function () {
    "use strict";

    /* ---------------------------------------------------------------------
       0. Language helpers (ID / EN — the server swaps the page language
          when /lang/en or /lang/id is opened; ids of data stay stable).
       --------------------------------------------------------------------- */
    var IS_EN = document.documentElement.lang === "en";
    function T(id, en) {
        return IS_EN ? en : id;
    }

    var langBtns = $all(".lang-btn");
    langBtns.forEach(function (btn) {
        var code = btn.getAttribute("data-lang");
        if (!code) return;
        var next = window.location.pathname + window.location.search;
        btn.setAttribute("href", "/lang/" + code + "?next=" + encodeURIComponent(next));
        btn.classList.toggle("active", code === (IS_EN ? "en" : "id"));
        btn.setAttribute("aria-pressed", btn.classList.contains("active") ? "true" : "false");
    });

    function $(sel, root) {
        return (root || document).querySelector(sel);
    }

    function $all(sel, root) {
        return Array.prototype.slice.call((root || document).querySelectorAll(sel));
    }

    /* ---------------------------------------------------------------------
       0b. Game artwork retry — transient network resets (e.g. a flaky tunnel or
           heavy parallel loading) must not leave broken logos/banners. Each
           failed /assets/games/ image is retried with a cache-busting query.
       --------------------------------------------------------------------- */
    var ART_MAX_RETRY = 4;
    var ART_SRC_RE = /\/assets\/(?:games\/[a-z-]+-(?:logo\.png|banner\.jpg)|qris\.png)(?:\?|$)/;

    function retryArtwork(img) {
        if (!img || img.tagName !== "IMG") return false;
        var src = img.getAttribute("src") || "";
        if (!ART_SRC_RE.test(src)) return false;
        var n = parseInt(img.getAttribute("data-retry") || "0", 10);
        if (n >= ART_MAX_RETRY) return false;
        n += 1;
        img.setAttribute("data-retry", String(n));
        var base = src.split("?")[0];
        img.setAttribute("src", base + "?retry=" + n + "&t=" + Date.now());
        return true;
    }

    document.addEventListener("error", function (e) {
        var t = e.target;
        if (t && t.tagName === "IMG") retryArtwork(t);
    }, true);
    /* Images that failed before this script attached */
    $all("img[src*='/assets/games/'], img.qris-img").forEach(function (img) {
        if (img.complete && img.naturalWidth === 0) retryArtwork(img);
    });

    /* ---------------------------------------------------------------------
       1. Mobile navigation toggle
       --------------------------------------------------------------------- */
    var navToggle = $("[data-nav-toggle]");
    var navLinks = $("#navLinks");

    function setNav(open) {
        if (!navToggle || !navLinks) return;
        navLinks.classList.toggle("open", open);
        document.body.classList.toggle("nav-open", open);
        navToggle.setAttribute("aria-expanded", open ? "true" : "false");
        navToggle.setAttribute("aria-label", open ? T("Tutup menu", "Close menu") : T("Buka menu", "Open menu"));
    }

    if (navToggle && navLinks) {
        navToggle.setAttribute("aria-expanded", "false");
        navToggle.addEventListener("click", function () {
            setNav(!navLinks.classList.contains("open"));
        });
        navLinks.addEventListener("click", function (e) {
            if (e.target.closest && e.target.closest("a")) setNav(false);
        });
        document.addEventListener("click", function (e) {
            if (!navLinks.classList.contains("open")) return;
            if (navLinks.contains(e.target) || navToggle.contains(e.target)) return;
            setNav(false);
        });
        document.addEventListener("keydown", function (e) {
            if (e.key === "Escape") setNav(false);
        });
        window.addEventListener("resize", function () {
            if (window.innerWidth > 960) setNav(false);
        });
    }

    /* ---------------------------------------------------------------------
       2. Back-to-top button
       --------------------------------------------------------------------- */
    var toTop = $("[data-to-top]");
    if (toTop) {
        var onScroll = function () {
            toTop.classList.toggle("show", window.scrollY > 480);
        };
        window.addEventListener("scroll", onScroll, { passive: true });
        onScroll();
        toTop.addEventListener("click", function () {
            try {
                window.scrollTo({ top: 0, behavior: "smooth" });
            } catch (err) {
                window.scrollTo(0, 0);
            }
        });
    }

    /* ---------------------------------------------------------------------
       3. Game list: live search + category tabs
       --------------------------------------------------------------------- */
    var grid = $("#gameGrid");
    if (grid) {
        var search = $("#gameSearch");
        var tabs = $("#filterTabs");
        var noResult = $("#noResult");
        var cells = $all(".game-cell", grid);
        var activeFilter = "Semua";

        var applyFilter = function () {
            var q = search ? search.value.trim().toLowerCase() : "";
            var visible = 0;
            cells.forEach(function (cell) {
                var hay = [
                    cell.getAttribute("data-name") || "",
                    cell.getAttribute("data-publisher") || "",
                    cell.getAttribute("data-genre") || "",
                    cell.getAttribute("data-cat") || ""
                ].join(" ").toLowerCase();
                var matchesText = q === "" || hay.indexOf(q) !== -1;
                var matchesCat = activeFilter === "Semua" || cell.getAttribute("data-cat") === activeFilter;
                var ok = matchesText && matchesCat;
                cell.hidden = !ok;
                if (ok) visible += 1;
            });
            if (noResult) noResult.hidden = visible !== 0;
            if (search) search.setAttribute("aria-label", (IS_EN ? visible + " games found" : visible + " game ditemukan"));
        };

        if (search) {
            search.addEventListener("input", applyFilter);
            search.addEventListener("search", applyFilter);
            /* keep the query if the user navigates back to the page */
            try {
                var saved = window.sessionStorage.getItem("rutz-game-q");
                if (saved) {
                    search.value = saved;
                    applyFilter();
                }
                search.addEventListener("input", function () {
                    window.sessionStorage.setItem("rutz-game-q", search.value);
                });
            } catch (err) { /* storage blocked — ignore */ }
        }

        if (tabs) {
            tabs.addEventListener("click", function (e) {
                var btn = e.target.closest(".filter-tab");
                if (!btn) return;
                activeFilter = btn.getAttribute("data-filter") || "Semua";
                $all(".filter-tab", tabs).forEach(function (b) {
                    var on = b === btn;
                    b.classList.toggle("active", on);
                    b.setAttribute("aria-pressed", on ? "true" : "false");
                });
                applyFilter();
            });
        }

        applyFilter();
    }

    /* ---------------------------------------------------------------------
       4. Order form: live price summary
       --------------------------------------------------------------------- */
    var form = $("#orderForm");
    if (form) {
        var sumPackage = $("#sumPackage");
        var sumSubtotal = $("#sumSubtotal");
        var sumFee = $("#sumFee");
        var sumPayment = $("#sumPayment");
        var sumTotal = $("#sumTotal");
        var submitBtn = $("#submitOrder");

        var parseRp = function (text) {
            var digits = String(text || "").replace(/[^0-9]/g, "");
            return digits ? parseInt(digits, 10) : 0;
        };
        var formatRp = function (n) {
            return "Rp" + String(n).replace(/\B(?=(\d{3})+(?!\d))/g, ".");
        };

        var updateSummary = function () {
            var pack = form.querySelector('input[name="package"]:checked');
            var pay = form.querySelector('input[name="payment"]:checked');
            var price = pack ? parseRp(pack.getAttribute("data-price")) : 0;
            var fee = pay ? parseRp(pay.getAttribute("data-fee")) : 0;

            if (sumPackage) {
                sumPackage.textContent = pack
                    ? (pack.getAttribute("data-name") || T("Paket dipilih", "Selected package"))
                    : T("Belum dipilih", "Not selected");
            }
            if (sumSubtotal) sumSubtotal.textContent = formatRp(price);
            if (sumFee) sumFee.textContent = fee > 0 ? formatRp(fee) : T("Gratis", "Free");
            if (sumPayment) {
                sumPayment.textContent = pay ? (pay.getAttribute("data-name") || "—") : T("Belum dipilih", "Not selected");
            }
            if (sumTotal) sumTotal.textContent = formatRp(price + fee);
        };

        form.addEventListener("change", updateSummary);
        updateSummary();

        form.addEventListener("submit", function () {
            if (submitBtn && !submitBtn.disabled && !submitBtn.classList.contains("is-loading")) {
                submitBtn.disabled = true;
                submitBtn.classList.add("is-loading");
                submitBtn.textContent = T("Memproses pesanan…", "Placing order…");
                /* allow the browser to paint the loading state before navigation */
                window.setTimeout(function () {
                    submitBtn.disabled = false;
                }, 8000);
            }
        });

        /* if the page is restored from bfcache, reset the button */
        window.addEventListener("pageshow", function () {
            if (!submitBtn) return;
            submitBtn.classList.remove("is-loading");
            submitBtn.disabled = false;
            submitBtn.textContent = T("Lanjutkan ke Invoice →", "Continue to Invoice →");
        });
    }

    /* ---------------------------------------------------------------------
       5. Copy-to-clipboard buttons (VA number, QRIS reference, …)
       --------------------------------------------------------------------- */
    var fallbackCopy = function (text) {
        try {
            var ta = document.createElement("textarea");
            ta.value = text;
            ta.setAttribute("readonly", "");
            ta.style.position = "fixed";
            ta.style.top = "-1000px";
            ta.style.opacity = "0";
            document.body.appendChild(ta);
            ta.select();
            var ok = document.execCommand("copy");
            document.body.removeChild(ta);
            return ok;
        } catch (err) {
            return false;
        }
    };

    document.addEventListener("click", function (e) {
        var btn = e.target.closest ? e.target.closest(".copy-btn") : null;
        if (!btn) return;
        var value = btn.getAttribute("data-copy-value") || "";
        if (!value) return;
        var original = btn.getAttribute("data-label") || btn.textContent;

        var done = function (ok) {
            btn.setAttribute("data-label", original);
            btn.textContent = ok ? T("Tersalin ✓", "Copied ✓") : T("Gagal menyalin", "Copy failed");
            btn.classList.toggle("is-copied", !!ok);
            window.setTimeout(function () {
                btn.textContent = original;
                btn.classList.remove("is-copied");
            }, 1800);
        };

        if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(value).then(
                function () { done(true); },
                function () { done(fallbackCopy(value)); }
            );
        } else {
            done(fallbackCopy(value));
        }
    });
})();
