"""Draws the ten plain icons of the chat side bar (our own drawings) -> addons/BlahBlah/Media/s-<name>.tga"""
import io, os
from PIL import Image
from playwright.sync_api import sync_playwright
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "addons/BlahBlah/Media"); os.makedirs(OUT, exist_ok=True)
D = {
  "friends": "M9 11a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM3.500 19c0-3.500 2.500-5.500 5.500-5.500s5.500 2 5.500 5.500M16 11.500a2.500 2.500 0 1 0 0-5M17 14c2.200.4 3.500 2.200 3.500 5",
  "guild": "M6 3h12v11c0 3-3 5-6 7-3-2-6-4-6-7zM9 8h6M9 12h6",
  "whisper": "M4 5h16v11H11l-5 4v-4H4zM8 9h8M8 12h5",
  "mail": "M3 6h18v12H3zM3 7l9 7 9-7",
  "gear": "M12 3l7 3v5c0 5-3 8-7 10-4-2-7-5-7-10V6zM12 7v9",
  "bags": "M5 9h14l1 11H4zM8 9V7a4 4 0 0 1 8 0v2M9 13h6",
  "gold": "M12 8c4 0 7-1 7-2.500S16 3 12 3 5 4 5 5.500 8 8 12 8zM5 5.500V12c0 1.500 3 2.500 7 2.500s7-1 7-2.500V5.500M5 12v6c0 1.500 3 2.500 7 2.500s7-1 7-2.500v-6",
  "copy": "M9 9h10v11H9zM5 15V4h10",
  "find": "M11 5a6 6 0 1 0 0 12 6 6 0 0 0 0-12zM15.500 15.500 20 20",
  "set": "M12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6zM12 3v3M12 18v3M3 12h3M18 12h3M5.600 5.600l2.200 2.200M16.200 16.200l2.200 2.200M18.400 5.600l-2.200 2.200M7.800 16.200l-2.200 2.200",
}
with sync_playwright() as p:
    b = p.chromium.launch(); g = b.new_page(viewport={"width": 256, "height": 256})
    for n, d in D.items():
        g.set_content(f'<body style="margin:0;background:#000"><svg width="256" height="256" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="{d}"/></svg>')
        a = Image.open(io.BytesIO(g.screenshot())).convert("L").resize((64, 64), Image.LANCZOS)
        im = Image.new("RGBA", (64, 64), (255, 255, 255, 0)); im.putalpha(a); im.save(f"{OUT}/s-{n}.tga")
    b.close()
