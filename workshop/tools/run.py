"""Loads an addon (toc order) in the stand-in client and runs its tests. usage: run.py Addon [Addon ...]  (tests/<Addon>.lua)"""
import os, re, sys
from lupa import lua51 as L
from PIL import ImageFont
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
_f = {}
def measure(text, size, font):
    if not text: return 0
    f = "Bold" if "Bold" in str(font) else "Regular"
    k = (f, 40)
    if k not in _f: _f[k] = ImageFont.truetype(f"{ROOT}/media/Kit/Overpass-{f}.ttf", 40, layout_engine=ImageFont.Layout.BASIC)
    return _f[k].getlength(str(text)) * float(size) / 40
def toc(addon):
    out, meta = [], {}
    for l in open(f"{ROOT}/dist/{addon}/{addon}.toc"):
        l = l.strip()
        m = re.match(r"## ([\w-]+): (.*)", l)
        if m: meta[m[1]] = m[2]
        elif l and not l.startswith("#"): out.append(l.replace("\\", "/"))
    return out, meta
# the game stops at a division by zero, plain Lua does not: every divisor goes through NZ
def strict(src):
    out, i, n = [], 0, len(src)
    def skip(j):          # past a string or a comment that starts at j, else j
        if src.startswith("--", j):
            m = re.match(r"--\[(=*)\[", src[j:])
            if m: return src.index("]" + m[1] + "]", j) + 2 + len(m[1])
            e = src.find("\n", j); return n if e < 0 else e
        m = re.match(r"\[(=*)\[", src[j:j + 20])
        if m and src[j] == "[": return src.index("]" + m[1] + "]", j) + 2 + len(m[1])
        if src[j] in "\"'":
            q, j = src[j], j + 1
            while src[j] != q: j += 2 if src[j] == "\\" else 1
            return j + 1
        return j
    def group(j):         # past a bracketed part that opens at j
        depth = 0
        while True:
            k = skip(j)
            if k != j: j = k; continue
            if src[j] in "([{": depth += 1
            elif src[j] in ")]}":
                depth -= 1
                if depth == 0: return j + 1
            j += 1
    while i < n:
        k = skip(i)
        if k != i: out.append(src[i:k]); i = k; continue
        ch = src[i]; i += 1; out.append(ch)
        if ch in "/%":
            j = i
            while src[j] in " \n": j += 1
            a = j
            if src[j] == "#": j += 1
            m = re.match(r"[A-Za-z_]\w*", src[j:])
            if m: j += len(m[0])
            elif src[j] == "(": j = group(j)
            else: continue          # (a number)
            while j < n:
                m = re.match(r"[.:][A-Za-z_]\w*", src[j:])
                if m and not src.startswith("..", j): j += len(m[0])
                elif src[j] in "([" and not re.match(r"\[=*\[", src[j:]): j = group(j)
                else: break
            out.append(" NZ(" + strict(src[a:j]) + ")"); i = j
    return "".join(out)
class Client:
    def __init__(self, sv=None):
        self.lua = L.LuaRuntime(unpack_returned_tuples=True)
        self.lua.execute(open(f"{ROOT}/tools/client.lua").read())
        self.lua.execute(open(f"{ROOT}/tools/mail.lua").read())
        self.lua.execute("function NZ(v) if v == 0 then error('Division by zero', 2) end return v end")
        self.g = self.lua.globals()
        self.lua.eval("function(f) W.measure = f end")(measure)
        self.names = []
    def maybe(self, *names): 
        for n in names: self.lua.execute(f"W.maybe['{n}'] = 1")
    def load(self, addon, before=""):
        files, meta = toc(addon)
        for v in meta.get("SavedVariables", "").split(","):
            if v.strip(): self.maybe(v.strip())
        self.maybe(addon + "Window")
        if before: self.lua.execute(before)
        self.lua.execute(f"NS = NS or {{}}; NS['{addon}'] = {{}}")
        load = self.lua.eval("""function(src, name, addon) local fn, e = loadstring(src, "@" .. name); if not fn then error(e, 0) end fn(addon, NS[addon]) end""")
        for f in files: load(strict(open(f"{ROOT}/dist/{addon}/{f}", encoding="utf8").read()), f"{addon}/{f}", addon)
        self.names.append(addon)
        return self
    def start(self):
        for n in self.names: self.lua.execute(f"W.Event('ADDON_LOADED', '{n}')")
        self.lua.execute("W.Event('PLAYER_LOGIN'); W.Event('PLAYER_ENTERING_WORLD', true, false); W.Wait(0.2)")
        return self
def errors(c): return list(c.lua.eval("W.errors").values())
if __name__ == "__main__":
    bad = 0
    names = sys.argv[1:] or sorted(os.listdir(f"{ROOT}/dist"))
    for addon in names:
        src = open(f"{ROOT}/kit/test.lua").read() if addon != "TheCollective" else ""
        own = f"{ROOT}/addons/{addon}/tests.lua"
        own = open(own).read() if os.path.exists(own) else ""
        blocks = re.findall(r"^--# (.*?)\n(.*?)(?=^--# |\Z)", src + "\n" + own, re.S | re.M)
        n = 0
        only = os.environ.get("ONLY")
        if only: blocks = [q for q in blocks if re.search(only, q[0])]
        for title, body in blocks:
            c = Client()
            try:
                pre = ""
                if "--START" in body: pre, body = body.split("--START", 1)
                extra = re.findall(r"--LOAD (\w+)", pre)
                for e in extra: c.load(e)
                c.load(addon, pre)
                c.start()
                c.lua.execute(f"A = NS['{addon}']; A.db.on = true; A:Switch(); W.Wait(.1)\n" + body)
                es = errors(c)
                if es: raise Exception("quiet errors: " + " | ".join(map(str, es[:4])))
                n += 1
            except Exception as e:
                bad += 1
                print(f"  FAIL {addon}: {title}\n       {str(e).split("stack traceback")[0].strip()[:500]}")
        print(f"{addon}: {n}/{len(blocks)} passed")
    sys.exit(1 if bad else 0)
