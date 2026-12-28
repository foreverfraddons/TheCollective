"""Draws the six plain icons of the character window's pages (our own drawings) -> addons/FreshPaint/Media/page1..6.tga"""
import io, os
from PIL import Image
from playwright.sync_api import sync_playwright
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "addons/FreshPaint/Media")
D = ["M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21c0-5 3.5-7 8-7s8 2 8 7", "M3 9l5-3 4 2 4-2 5 3v7l-4 1-5 4-5-4-4-1zM8 12l3 2 4-4", "M14 4l6 6-3 3-6-6zM11 9 4 16l4 4 7-7", "M12 3l8 3v6c0 5-4 8-8 9-4-1-8-4-8-9V6zM12 7v9M9 10h6",
  "M12 8c4 0 7-1 7-2.5S16 3 12 3 5 4 5 5.5 8 8 12 8zM5 5.5V12c0 1.5 3 2.5 7 2.5s7-1 7-2.5V5.5M5 12v6c0 1.5 3 2.5 7 2.5s7-1 7-2.5v-6", "M6 3h9l4 4v14H6zM9 17v-4M12.5 17V9M16 17v-6"]
with sync_playwright() as p:
    b = p.chromium.launch(); g = b.new_page(viewport={"width": 256, "height": 256})
    for i, d in enumerate(D, 1):
        g.set_content(f'<body style="margin:0;background:#000"><svg width="256" height="256" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="{d}"/></svg>')
        a = Image.open(io.BytesIO(g.screenshot())).convert("L").resize((64, 64), Image.LANCZOS)
        im = Image.new("RGBA", (64, 64), (255, 255, 255, 0)); im.putalpha(a); im.save(f"{OUT}/page{i}.tga")
    b.close()
