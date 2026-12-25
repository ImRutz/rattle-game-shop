#!/usr/bin/env python3
"""Generate the placeholder QRIS standee used on invoice pages.

The image is a visual demo (the QR payload is plain text saying it is a demo),
so replace public/assets/qris.png with the real merchant QRIS from your payment
provider before going live. Requires: pillow, qrcode.
"""
from pathlib import Path

import qrcode
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "public" / "assets" / "qris.png"

W, H = 480, 560
RED = (230, 32, 60)
DARK = (24, 24, 32)
GREY = (110, 112, 126)
FONTS = Path(r"C:\Windows\Fonts")


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    for candidate in (name, "arialbd.ttf", "arial.ttf"):
        path = FONTS / candidate
        if path.exists():
            return ImageFont.truetype(str(path), size)
    return ImageFont.load_default()


def centered(draw: ImageDraw.ImageDraw, y: int, text: str, fnt, fill) -> None:
    box = draw.textbbox((0, 0), text, font=fnt)
    draw.text(((W - (box[2] - box[0])) // 2, y), text, font=fnt, fill=fill)


def main() -> None:
    img = Image.new("RGB", (W, H), "white")
    d = ImageDraw.Draw(img)

    # Corner accents (QRIS red wedges)
    d.polygon([(0, 120), (0, 250), (62, 188)], fill=RED)
    d.polygon([(W, 120), (W, 250), (W - 62, 188)], fill=RED)
    d.polygon([(0, H - 70), (0, H - 170), (56, H - 120)], fill=RED)
    d.polygon([(W, H - 70), (W, H - 170), (W - 56, H - 120)], fill=RED)

    # Header: QRIS wordmark style
    d.text((34, 28), "QRIS", font=font("arialbd.ttf", 46), fill=DARK)
    d.text((178, 30), "QR Code Standar", font=font("arial.ttf", 17), fill=DARK)
    d.text((178, 50), "Pembayaran Nasional", font=font("arial.ttf", 17), fill=DARK)
    d.rectangle([34, 92, W - 34, 93], fill=(225, 228, 235))

    # Merchant block
    centered(d, 108, "RUTZ GAME", font("arialbd.ttf", 30), DARK)
    centered(d, 148, "NMID: ID2026122500001  (DEMO)", font("arial.ttf", 15), GREY)

    # QR code
    qr = qrcode.QRCode(error_correction=qrcode.constants.ERROR_CORRECT_M, box_size=10, border=2)
    qr.add_data("RUTZ GAME QRIS DEMO - bukan kode pembayaran asli")
    qr.make(fit=True)
    qr_img = qr.make_image(fill_color="black", back_color="white").convert("RGB")
    qr_size = 330
    qr_img = qr_img.resize((qr_size, qr_size), Image.NEAREST)
    img.paste(qr_img, ((W - qr_size) // 2, 182))

    centered(d, H - 34, "Contoh tampilan · ganti dengan QRIS resmi merchant", font("arial.ttf", 14), GREY)

    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.save(OUT, optimize=True)
    print(f"wrote {OUT} ({img.size[0]}x{img.size[1]})")


if __name__ == "__main__":
    main()
