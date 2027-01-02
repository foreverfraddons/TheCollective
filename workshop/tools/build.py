"""Puts every addon together: kit + its own files + pictures -> dist/<Addon>. addons/<Addon>/addon.json says name, notes, version."""
import json, os, shutil, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KIT = ["Core", "Widgets", "Arrange", "Editor", "Window"]
LICENSE = open(f"{ROOT}/kit/LICENSE.txt").read()
def build(a):
    src, dst = f"{ROOT}/addons/{a}", f"{ROOT}/dist/{a}"
    j = json.load(open(f"{src}/addon.json"))
    shutil.rmtree(dst, ignore_errors=True); os.makedirs(f"{dst}/Kit"); os.makedirs(f"{dst}/Media")
    shutil.copytree(f"{ROOT}/media/Kit", f"{dst}/Media/Kit")
    if j.get("bars"): shutil.copytree(f"{ROOT}/media/Bars", f"{dst}/Media/Bars")
    if "Menu" in j.get("kit", []): shutil.copy(f"{ROOT}/media/menu.tga", f"{dst}/Media/menu.tga")
    if os.path.isdir(f"{src}/Media"): shutil.copytree(f"{src}/Media", f"{dst}/Media", dirs_exist_ok=True)
    ic = f"{ROOT}/media/icons/{a}.tga"
    if os.path.exists(ic): shutil.copy(ic, f"{dst}/Media/icon.tga")
    kit = KIT + j.get("kit", [])
    for k in kit: shutil.copy(f"{ROOT}/kit/{k}.lua", f"{dst}/Kit/{k}.lua")
    for f in j["files"]: shutil.copy(f"{src}/{f}", f"{dst}/{f}")
    lines = ["## Interface: 16001, 16002", f"## Title: |cffe0a87f{j['name']}|r", f"## Notes: {j['notes']}", "## Author: Fatedfr", f"## Version: {j['version']}",
      f"## SavedVariables: {a}DB", f"## IconTexture: Interface\\AddOns\\{a}\\Media\\icon", "## OptionalDeps: " + ", ".join(["CommandCenter"] + j.get("optional", [])), "## X-License: All rights reserved"] + ([] if a == "TheCollective" else ["## Group: TheCollective"]) + [""]          # (the game's addon list folds them under CollectiveUI; without it each stands alone)
    lines += [f"Kit\\{k}.lua" for k in kit] + [f.replace("/", "\\") for f in j["files"]]
    open(f"{dst}/{a}.toc", "w", newline="\n").write("\n".join(lines) + "\n")
    open(f"{dst}/LICENSE.txt", "w").write(LICENSE.replace("NAME", j["name"]))
def cattoy():          # (Cat Toy has its own repository and its own kit: taken as it is)
    src = "/home/claude/cattoy/CatToy"
    if os.path.isdir(src): shutil.rmtree(f"{ROOT}/dist/CatToy", ignore_errors=True); shutil.copytree(src, f"{ROOT}/dist/CatToy")
if __name__ == "__main__":
    cattoy()
    for a in sys.argv[1:] or sorted(x for x in os.listdir(f"{ROOT}/addons") if os.path.exists(f"{ROOT}/addons/{x}/addon.json")): build(a)
