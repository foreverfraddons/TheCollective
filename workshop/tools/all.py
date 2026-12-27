"""all.py out.png [lua] : every addon in one client, on one screen"""
import sys, os; sys.path.insert(0, __import__("os").path.dirname(__import__("os").path.abspath(__file__)))
from run import *; from shot import draw
SCENE = """
W.units.target = { name = "Ashmaw Matriarch", class = "WARRIOR", level = 44, npc = true, enemy = true, hp = 46, hpMax = 100, kind = "elite", power = { [0] = 80 }, powerMax = { [0] = 100 } }; W.units.targettarget = W.player
W.units.party1 = { name = "Borin", class = "WARRIOR", level = 43, hp = 80, hpMax = 100 }; W.units.party2 = { name = "Tamsin", class = "PRIEST", level = 42, hp = 95, hpMax = 100 }; W.units.party3 = { name = "Elspeth", class = "MAGE", level = 44, hp = 60, hpMax = 100 }; W.units.party4 = { name = "Rook", class = "ROGUE", level = 42, hp = 100, hpMax = 100 }; W.group = 5
"""
def world(before="", names=None, skip=()):
    c = Client(); first = True
    c.lua.execute(before)
    for a in names or sorted(os.listdir(f"{ROOT}/addons")):
        if a not in skip: c.load(a, "")
    return c.start()
if __name__ == "__main__":
    c = world(SCENE, skip=() if os.path.exists(f"{ROOT}/dist/TheCollective") else ("TheCollective",))
    if len(sys.argv) > 2: c.lua.execute(sys.argv[2])
    c.lua.execute("W.Wait(.4)")
    draw(c, sys.argv[1], (0, 0, 1920, 1080))
    for e in errors(c)[:12]: print("ERR", e)
