"""Writes one folder per addon that is ready to be its GitHub repository: <out>/<Addon>/{<Addon>/, README, LICENSE, .pkgmeta, workflows}.
python3 tools/repos.py <out> [Addon ...]   (run tools/build.py first; an existing clone in <out> keeps its .git)"""
import json, os, re, shutil, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FULL = """{n}
Copyright (c) 2026 Fatedfr. All rights reserved.

This is not open-source software. The code can be seen here so that players
can check and install the addon. Seeing it gives you no licence to reuse it.

You may:
- download, install and use {n}, unchanged, for your own play in
  World of Warcraft;
- look at the code to see what the addon does, and report problems with it.

Without written permission from the author you may not:
- copy, change, translate or build on the code, or put any part of it into
  another addon, program, website or repository;
- copy or recreate its window designs, layouts, artwork, animations or texts;
- upload, share, sell or publish {n} or a changed version of it anywhere,
  under this name or another one;
- remove or change this notice;
- use the code, artwork or texts to train or feed AI models.

Forking this repository through GitHub, where GitHub's own terms allow it,
gives you no further rights to the code or its designs.

Parts made by others belong to them and stay under their own terms. This
notice does not cover or limit those parts:
- the Overpass typeface (Media/Kit/Overpass-*.ttf): SIL Open Font License 1.1,
  see {f}/Media/Kit/Overpass-LICENSE.txt.
"""
CHECK = """name: Check
on:
  push:
    branches: [main]
  pull_request:
permissions:
  contents: read
jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - name: Lua syntax
        run: |
          sudo apt-get update -qq && sudo apt-get install -y -qq lua5.1 > /dev/null
          find {f} -name '*.lua' -print0 | xargs -0 -n1 luac5.1 -p
      - name: Every file the toc lists exists
        run: |
          cd {f}
          missing=0
          while IFS= read -r line; do
            line="${{line%$'\\r'}}"; line="${{line//\\\\//}}"
            case "$line" in ""|"#"*) continue ;; esac
            [ -f "$line" ] || {{ echo "missing: $line"; missing=1; }}
          done < {f}.toc
          exit $missing
"""
def write(p, t): os.makedirs(os.path.dirname(p), exist_ok=True); open(p, "w", newline="\n").write(t)
def make(out, f):
    j = json.load(open(f"{ROOT}/addons/{f}/addon.json")); n, d = j["name"], f"{out}/{f}"
    main = open(f"{ROOT}/addons/{f}/Main.lua").read(); cmd = re.search(r'slash = \{ ([^}]*)\}', main).group(1).replace('"', "").replace(" ", "").split(",")
    os.makedirs(d, exist_ok=True); shutil.rmtree(f"{d}/{f}", ignore_errors=True); shutil.copytree(f"{ROOT}/dist/{f}", f"{d}/{f}")
    hub = f == "TheCollective"
    write(f"{d}/LICENSE", FULL.format(n=n, f=f)); write(f"{d}/.gitignore", "__pycache__/\n*.pyc\nworkshop/dist/\n" if hub else "__pycache__/\n*.pyc\n"); write(f"{d}/.github/workflows/check.yml", CHECK.format(f=f))
    write(f"{d}/.pkgmeta", f"package-as: {f}\n\nmove-folders:\n  {f}/{f}: {f}\n\nignore:\n  - README.md\n  - LICENSE\n  - .github\n" + ("  - workshop\n" if hub else ""))
    r = f"""# {n}

> **All rights reserved.** You may install {n} and use it for your own play. Copying, changing or reusing its code, designs, artwork or texts, or uploading it anywhere else, is not allowed without written permission. See [LICENSE](LICENSE).

An addon for **World of Warcraft: Forever**. {j['notes']}

## Using it
- {" or ".join("`/" + c + "`" for c in cmd)} opens the settings. Also: `on`, `off`, `move`, `reset`, `debug`.
- Install the `{f}/` folder as `Interface\\AddOns\\{f}`, then close the game fully and start it again.

## Repository
- `{f}/` is the addon.
"""
    if hub:
        r += "- `workshop/` is where The Collective and its addons are made: `kit/` (what they all share), `addons/` (each addon's own files), `tools/` (build, tests, drawings). `workshop/README.md` says how.\n"
        shutil.rmtree(f"{d}/workshop", ignore_errors=True)
        shutil.copytree(ROOT, f"{d}/workshop", ignore=shutil.ignore_patterns(".git", "dist", "__pycache__", "*.pyc"))
        write(f"{d}/workshop/README.md", "# Workshop\n\nThe Collective and 16 of its addons are built here. Change the files here, not in the addons' own repositories: those hold the built result. Cat Toy has its own repository and its own files; put it at `/home/claude/cattoy` to have it in the build.\n\n- `python3 tools/build.py` puts every addon together in `dist/` (kit + own files + pictures).\n- `./all.sh` builds and tests everything (`pip install lupa`). It prints only what failed, then `checked`.\n- `python3 tools/repos.py <folder>` writes the built addons into clones of their repositories.\n- `testing/` holds the lists of things to try in the game. They are sent only when Jeffrey says so.\n")
    else: r += "- It is built from the workshop in The Collective's repository. Changes are made there, not here.\n"
    write(f"{d}/README.md", r)
if __name__ == "__main__":
    out = sys.argv[1]
    for f in sys.argv[2:] or sorted(os.listdir(f"{ROOT}/addons")): make(out, f)
