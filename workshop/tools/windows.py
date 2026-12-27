# Which windows does the Forever client have? Read from the game's own interface source (branch "forever").
import os, re, sys, xml.etree.ElementTree as E
R = sys.argv[1]
def ok(tag): return tag is None or bool({"camelot", "mainline"} & {x.strip().lower() for x in re.split("[ ,]+", tag)})          # (Forever = "camelot", which counts as "mainline" unless it is excluded)
seen, out, tpl, prefix = set(), [], {}, "{http://www.blizzard.com/wow/ui/}"
def tail(t): return t.split("}")[-1]
def path(d, l):
    l = l.replace("\\", "/").replace("[Family]", "Mainline").replace("[Game]", "Camelot"); p = os.path.join(d, l)
    if os.path.exists(p): return p
    cur = d
    for part in l.split("/"):
        if part == "..": cur = os.path.dirname(cur); continue
        m = [x for x in (os.listdir(cur) if os.path.isdir(cur) else []) if x.lower() == part.lower()]
        if not m: return None
        cur = os.path.join(cur, m[0])
    return cur
def xml(p, addon, lod):
    if not p or p in seen: return
    seen.add(p)
    try: t = E.parse(p).getroot()
    except Exception as e: print("bad", p, e, file=sys.stderr); return
    for e in t:
        k = tail(e.tag)
        if k == "Include": xml(path(os.path.dirname(p), e.get("file")), addon, lod)
        elif e.get("name"):
            a = {"name": e.get("name"), "kind": k, "inh": e.get("inherits") or "", "parent": e.get("parent"), "hidden": e.get("hidden"), "addon": addon, "lod": lod, "strata": e.get("frameStrata") or "", "prot": e.get("protected"), "file": p[len(R):]}
            s = e.find(prefix + "Size"); a["w"], a["h"] = (float(s.get("x") or 0), float(s.get("y") or 0)) if s is not None else (0, 0)
            if e.get("virtual") == "true": tpl[a["name"]] = a
            else: out.append(a)
for d in sorted(os.listdir(R)):
    f = os.path.join(R, d, d + ".toc")
    if not os.path.exists(f): continue
    s = open(f, errors="ignore").read(); g = re.search(r"## AllowLoadGameType: *(.+)", s)
    if g and not ok(g.group(1)): continue
    if re.search(r"## AllowLoad: *Glue", s): continue
    for l in s.splitlines():
        l = l.strip()
        if not l or l[0] == "#": continue
        m = re.search(r"\[AllowLoadGameType ([^\]]+)\]", l)
        if m and not ok(m.group(1)): continue
        if re.search(r"\[AllowLoad Glue\]", l) or re.search(r"\[ExcludeLoadGameType [^\]]*camelot", l): continue
        l = re.sub(r"\[(?:Allow|Exclude)[^\]]*\]", "", l).strip()
        if l.lower().endswith(".xml"): xml(path(os.path.join(R, d), l), d, "LoadOnDemand: 1" in s)
def up(a, k, n=0):
    if a.get(k) or n > 8: return a.get(k)
    for i in a["inh"].split(","):
        t = tpl.get(i.strip())
        if t: 
            v = up(t, k, n + 1)
            if v: return v
def chain(a, n=0):
    o = [a["inh"]] if a["inh"] else []
    if n < 8:
        for i in a["inh"].split(","):
            t = tpl.get(i.strip())
            if t: o += chain(t, n + 1)
    return o
for a in out:
    if (a["kind"].endswith("Frame") or a["kind"] == "GameTooltip") and (a["parent"] in (None, "UIParent", "GlobalFXDialogModelScene") or a["parent"] == ""):
        w, h = up(a, "w") or 0, up(a, "h") or 0
        print("%-34s %-30s %4dx%-4d hid=%s lod=%d %s | %s" % (a["name"], a["addon"][9:], w, h, up(a, "hidden"), a["lod"], a["strata"], ",".join(chain(a))[:110]))
