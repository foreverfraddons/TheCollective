"""writes testing/tests-<slug>.json for every new addon"""
import json, os
R=__import__("os").path.dirname(__import__("os").path.dirname(__import__("os").path.abspath(__file__)))
# slug: [(id, title, prio, (minutes,difficulty,travel,group), proof, steps, expect, needs)]
T={
"eyecontact":[
 ("fight-numbers","Frames keep counting in a fight",1,(6,2,1,0),["fight:3"],["Target an enemy and fight it to the end.","Watch your own frame and the target's: health, mana and the percent.","Do it two more times."],"Both frames follow every hit without errors. Percent and bar say the same thing.",None),
 ("casts","Cast bars, and casts you can't stop",1,(8,2,1,0),["fight:2"],["Fight an enemy that casts.","Watch the bar under its frame.","Cast something yourself."],"Gold bar for a cast that can be stopped, grey with a cross for one that can't. The bar ends when the cast ends.","An enemy that casts"),
 ("auras","Buffs and debuffs on the target in a fight",1,(6,2,1,0),["fight:2"],["Put a debuff on an enemy.","Keep fighting while it runs.","Switch to another enemy and back."],"The debuff shows above the frame with its time, and it is the right one after switching.","A class with a debuff"),
 ("eye","The eye opens when they look at you",2,(5,1,1,0),["fight"],["Target an enemy that isn't fighting.","Attack it."],"A small eye shows at its picture as soon as it goes for you.",None),
 ("low","Red edge when almost dead",2,(5,2,1,0),["fight:2"],["Fight an enemy down slowly.","Watch its bar below a fifth of its health."],"A slowly beating red edge comes up at 20 percent and not before.",None),
 ("looks","The three looks and your own places",2,(8,2,0,0),["window:EyeContactWindow=the settings"],["Type /eye and open Looks.","Use each look.","Type /eye move, drag a frame, click Done.","Reload."],"Each look fits without overlaps, and the frame stays where you put it.",None),
 ("bosses","Boss frames",2,(30,3,2,1),["dungeon","boss"],["Fight a boss in a dungeon with a group."],"Its frame shows at the right with health and casts, and goes away afterwards.","A group")],
"everybodyin":[
 ("party","Party frames",1,(15,2,2,1),["group","fight:3"],["Join a party.","Click each frame once to target.","Right-click one for the menu.","Fight together."],"Everybody shows with the right health. Clicks target, right click opens the menu, nothing is blocked in a fight.","A party. HealAssist and other group frames off, or \"Use Everybody In all the same\" on"),
 ("join-fight","Somebody joins during a fight",2,(10,3,1,1),["group","fight"],["Start a fight in a party of three or four.","Let somebody join during it."],"The new person gets a frame right away.","A party"),
 ("dispel","Something you can remove lights up",1,(15,3,2,1),["group","fight"],["Fight enemies that curse, poison or cast magic on the group as a class that can remove it."],"The frame gets a coloured edge and a letter for the kind. It goes away when you remove it.","A class that can remove debuffs"),
 ("raid","Raid sizes",2,(30,4,2,2),["raid"],["Join a raid of more than 10."],"The seats layout shows everybody by group.","A raid"),
 ("ready","Everybody in?",2,(5,2,0,1),["group"],["Start a ready check with /readycheck.","Let one person not answer."],"A bar counts who is ready and names who isn't.","A party")],
"keyline":[
 ("bars","The bars press what they show",1,(10,2,1,0),["fight:2"],["Press 1 to = in and out of a fight.","Click a few with the mouse.","Drag a spell to a free place."],"Every key does what its button shows, cooldowns run, nothing is blocked.","Other action bar addons off, or \"Use Keyline all the same\" on"),
 ("forms","Forms, stances and stealth change the bar",1,(8,2,0,0),[],["Change form, stance or stealth in and out of a fight."],"The first bar changes to the right page every time.","Warrior, druid or rogue"),
 ("range","Too far away turns red",2,(4,1,1,0),["fight"],["Target an enemy far away.","Walk closer."],"Buttons you can't reach with are red and turn normal in range.",None),
 ("ranks","The star on old ranks",2,(4,2,0,0),[],["Put a lower rank of a spell on a bar.","Look for the star.","Type /keyline and use the button for the newest ranks."],"The old rank has a star; afterwards the newest rank is on the bar.","A spell with two ranks"),
 ("bind","Setting keys",2,(5,2,0,0),[],["Type /keyline keys.","Point at a button and press a key.","Finish and reload."],"The key works and is still there after the reload.",None)],
"anysecond":[
 ("cooldowns","Cooldowns run right in a fight",1,(8,2,1,0),["fight:3"],["Use three spells with a cooldown in a fight."],"Each icon counts down like the button does and flashes when ready.","Level 10 or more"),
 ("buffs","Own buffs run down",2,(6,2,1,0),["fight:2"],["Use a short buff during a fight."],"It shows while it lasts and goes when it ends.","A class with a short buff"),
 ("runway","Runway and wings",3,(6,1,1,0),["fight:2"],["Type /any, open Looks and try Runway and Wings in a fight."],"The icons slide towards Ready and arrive on time.",None),
 ("lastfight","Look back at the last fight",2,(5,2,1,0),["fight","window:AnySecondWindow=the settings"],["Finish a fight that takes a minute.","Type /any and look at the last fight."],"It says how long each spell stood ready without being used.",None)],
"runningonempty":[
 ("power","Mana, rage or energy in a fight",1,(6,1,1,0),["fight:3"],["Fight three enemies and watch the bars under your character."],"They match your own frame. They go away after the fight.",None),
 ("cost","What your cast will use",1,(5,2,1,0),["fight"],["Cast a spell with a cast time.","Watch the end of the mana bar."],"The part it will use is marked, and is gone from the bar after the cast.","A class with cast times"),
 ("swing","Swing timer",2,(6,2,1,0),["fight:2"],["Hit an enemy with your weapon and watch the thin bar."],"It ends exactly when you hit.","A class that hits with weapons"),
 ("totems","Totems",2,(6,2,1,0),["fight"],["Put down four totems."],"Four little bars count down, each in the colour of its element.","A shaman"),
 ("points","Combo points",2,(6,2,1,0),["fight:2"],["Build five points and use them."],"The blocks fill and light up at five.","Rogue or druid")],
"badidea":[
 ("threat","Threat in a group",1,(20,3,2,1),["group","fight:3"],["Fight in a party with a tank.","Watch the list and the room to spare."],"The tank is on top; your number rises as you do damage. No errors when the game hides a number.","A party with a tank"),
 ("warn","The warning before you pull",1,(10,3,2,1),["group","fight:2"],["Do as much damage as you can right after the pull."],"\"You are about to pull\" with a sound comes before the enemy turns to you.","A party with a tank"),
 ("loose","Somebody loose",2,(15,3,2,1),["group","fight:3"],["Pull more enemies than the tank holds."],"The list of other enemies names who each one is after.","A party")],
"baseline":[
 ("missing","What is missing, one click each",1,(5,1,0,0),[],["Take off a buff of your own.","Click its icon."],"The buff is cast and the icon goes away. A flat line means nothing is missing.","A class with a long buff"),
 ("food","Food, elixirs and weapon buffs",2,(6,2,0,0),[],["Have food or a sharpening stone in your bags.","Click it in Baseline."],"It is used on you or your weapon.","Buff food or a weapon stone"),
 ("raidlist","Who is missing what",2,(10,2,0,1),["group"],["Join a group with a priest or mage.","Look at the raid list."],"It names who has no Fortitude or Intellect. It empties as people get them.","A group"),
 ("supplies","How long supplies last",3,(4,1,0,0),["window:BaselineWindow=the settings"],["Type /baseline and look at the supplies."],"The numbers match what is in your bags.",None)],
"convene":[
 ("collect","Collecting 123",1,(10,3,1,1),["group"],["Open /convene as a warlock.","Let two people in the group write 123.","Click a name."],"Both come on the list once, and a click targets the right person.","A warlock with a group"),
 ("summon","A whole summons",1,(15,3,2,1),["group"],["Summon somebody from the list to the end."],"The person goes off the list on arrival, and the time until everybody is here becomes shorter.","A warlock, two helpers and somebody far away"),
 ("line","Your place in line",2,(5,2,0,1),["group"],["Write 123 to a warlock who uses Convene."],"A card says which number you are.","Two players with Convene")],
"blahblah":[
 ("type","Typing stays normal",1,(8,1,0,0),["whisper"],["Write in say, party or guild, and whisper somebody.","Answer a whisper with R.","Do it once more after a fight."],"The game's own typing box opens where it always does. Nothing is blocked.","Other chat addons off, or \"Use Blah Blah all the same\" on"),
 ("dungeon","Chat inside a dungeon",1,(20,3,2,1),["dungeon","fight:3"],["Chat with your group during a dungeon."],"Lines keep coming with the right names. No errors.","A group"),
 ("tabs","Tabs and counts",2,(6,1,0,0),[],["Stay on the tab All, then on Group.","Wait for guild chat.","Click the Guild tab."],"New lines are counted on the tab until you look.","A guild"),
 ("left","Where you left off",2,(6,1,0,0),[],["Type /afk.","Wait for a few lines.","Move."],"A line marks where you left and a button takes you there.",None),
 ("copy","Copy, search and links",2,(5,1,0,0),["window:BlahBlahCopy=the copy window"],["Click the top button at the side of the chat.","Search for a word.","Click a web link somebody posted."],"The text is selected and Ctrl+C copies it.",None)],
"buddysystem":[
 ("list","Everybody once",1,(5,1,0,0),["window:BuddySystemList=the friends window"],["Type /buddy.","Compare it with the game's own friends window."],"Everybody who is on shows once, with the right place and level.","Some friends"),
 ("invite","Message and invite",1,(5,1,0,1),["whisper"],["Message a friend from the window.","Invite the friend."],"The message line opens with the name, and the invitation arrives.","A friend who is on"),
 ("popup","Somebody comes on",2,(10,1,0,0),[],["Give a friend a star.","Let the friend log in."],"A small pop-up says so, not in the middle of a fight.","A friend")],
"freshpaint":[
 ("windows","The windows in our look",1,(12,2,1,0),["vendor","talk"],["Open your character, a vendor, mail, a quest and a trainer.","Press the buttons in them."],"All in one dark look, every button works, nothing is missing or doubled.","EllesmereUI's window skin off, or \"Use Fresh Paint all the same\" on"),
 ("careful","The careful ones",1,(10,3,0,0),["fight"],["Type /paint and switch on Spells and talents, Friends and guild, Game menu and Questions.","Use each of them, also right after a fight."],"Everything can still be clicked and the game never says an addon blocked something.",None),
 ("gear","Levels on your gear",2,(4,1,0,0),[],["Open your character.","Compare a few numbers with the tooltips."],"The numbers match, and the three weakest pieces have a gold mark.",None),
 ("vendor","Search at a vendor",2,(4,1,1,0),["vendor"],["Type part of a name above the vendor's window."],"Everything else is dimmed, nothing moves.",None)],
"goodhabits":[
 ("sell","Sells grey things and repairs",1,(6,1,1,0),["vendor"],["Have grey items and damaged gear.","Open a vendor who repairs.","Check your money."],"Only grey things are sold, gear is repaired, and the note says how much it cost or brought.","Grey items"),
 ("restock","Keeps you stocked",1,(6,2,1,0),["vendor"],["Type /habits and set 20 of something the vendor sells.","Open the vendor."],"It buys up to 20 and not more, once.",None),
 ("quests","Quests and talking",2,(10,2,1,0),["talk","quest"],["Switch on accepting and handing in.","Do a quest with a choice of rewards."],"It takes and hands in, but never chooses a reward for you.",None)],
"stagename":[
 ("cover","Nobody sees your name",1,(10,2,1,0),["screenshot"],["Type /stage live.","Look at your frame, chat, the game's windows and over your head.","Take a screenshot."],"Your stage name is everywhere your name was. The red light is on.",None),
 ("curtain","The curtain",1,(3,1,0,0),[],["Type /curtain.","Double-click it."],"The whole screen is covered at once, also in a fight, and comes back.",None),
 ("off","Back to normal",2,(4,1,0,0),["reload"],["Type /stage live again.","Reload."],"Your real name is back everywhere and the names over heads are as before.",None)],
"shelflife":[
 ("click","Every icon opens its thing",1,(5,1,0,0),[],["Click each icon on the shelf, also in a fight."],"Each opens and closes what its picture shows.",None),
 ("drag","Put things on and take them off",1,(5,2,0,0),[],["Drag a potion from your bags on the shelf.","Click it.","Drag it off again and press Put it back."],"It is used by a click, and comes back after Put it back.","A potion"),
 ("few","Running low",3,(4,1,0,0),[],["Have fewer than five of something on the shelf."],"Its number is red.",None)],
"tidbits":[
 ("facts","The facts are right",1,(5,1,0,0),[],["Compare money, free places, durability and clock with the game."],"They match and change right away.",None),
 ("since","Since you logged in",2,(20,1,1,0),["fight:3","loot:3"],["Play for a while.","Point at the money and the experience."],"It says what you earned since you logged in and how long until the next level.","Below level 60"),
 ("quiet","The quiet line",3,(4,1,0,0),["window:TidbitsWindow=the settings"],["Type /tidbits and use the look Quiet line.","Move the mouse to it."],"Only a line until your mouse comes near.",None)],
"happydance":[
 ("level","A level",1,(30,1,1,0),["fight:3"],["Switch it on with /happydance on.","Gain a level."],"It celebrates after the fight, not in the middle of it, and doesn't cover what you do.","Below level 60"),
 ("example","Try them all",2,(5,1,0,0),["window:HappyDanceWindow=the settings"],["Type /happydance and play each example."],"Paper, light and sound play and end by themselves.",None)],
"thecollective":[
 ("setup","The questions the first time",1,(6,1,0,0),["window:TheCollectiveWindow=the settings"],["Log in with The Collective.","Answer the three questions.","Type /tc."],"The screen changes while you choose, and the window lists every addon with its state.",None),
 ("layouts","Layouts and the way back",1,(10,2,0,0),["window:TheCollectiveWindow=the settings"],["Type /tc and use each layout.","Look for things on top of each other.","Go back with /tc back."],"Every layout fits your screen, and Go back brings the old one.",None),
 ("move","Moving everything at once",1,(10,2,0,0),[],["Press Move things.","Drag five pieces, tie one to another, press One step back.","Press Done and reload."],"Everything stays where you put it. A fight ends the moving.",None),
 ("moments","A profile for a moment",2,(10,2,1,0),[],["Make a profile Town under Profiles, change something in it and go back to Default.","Choose it under Moments for a town and switch Moments on.","Walk into an inn and out again."],"The screen changes inside and changes back outside.",None),
 ("map","The minimap",1,(6,1,0,0),[],["Look at the map, zoom with the wheel, open mail and tracking.","Move it with Move things and reload."],"Square, with place, coordinates and clock. Every button still works.","Other minimap addons off"),
 ("flight","The flight timer",1,(12,1,2,0),["flightmap"],["Take a flight.","Take the same flight again another time."],"The bar counts. The second time it knows how long it takes, give or take two seconds.",None),
 ("fight","A whole evening",1,(60,2,2,0),["fight:10"],["Play an hour with everything on.","Type /tc debug at the end."],"No blocked actions, no errors, and it says 0 problems.",None)],
}
kinds={}
for slug, L in T.items():
    for a in os.listdir(f"{R}/addons"):
        if a.lower()==slug: folder=a
    name=json.load(open(f"{R}/addons/{folder}/addon.json"))["name"]
    tests=[]
    for (i,title,pr,(m,d,tr,gr),proof,steps,exp,needs) in L:
        t={"id":f"{slug}-{i}","rev":1,"kind":"new","priority":pr,"version":"0.1.0","added":"2026-12-26","title":title}
        if needs: t["needs"]=needs
        t["effort"]={"minutes":m,"difficulty":d,"travel":tr,"group":gr}
        if proof: t["proof"]=proof
        t["steps"]=steps; t["expect"]=exp; tests.append(t)
    json.dump({"addon":name,"folder":folder,"tests":tests},open(f"{R}/testing/tests-{slug}.json","w"),indent=1,ensure_ascii=False)
print(sum(len(x) for x in T.values()),"tests in",len(T),"lists")
