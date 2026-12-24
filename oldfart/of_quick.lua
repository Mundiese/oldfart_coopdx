OF=OF or{}
OF.quick=OF.quick or{}
local quick=OF.quick
quick.SHOWN=6
quick.KEPT=12
local ad="of_quick"
local ah=1000
local T="2 "quick.list=quick.list or{}quick.MOVED={screen={screen={["Who is away or muted, over their head (not in a round)"]="Who is away or muted, over their head",},},arena={forgeclearing={["Bosses"]=true,["Hazards"]=true,["Enemies"]=true,["In flight"]=true,["Spawners"]=true,["Bystanders"]=true,["Currents"]=true,["Cannons"]=true,["Pickups"]=true,["Stop sweeping (reload to bring them back)"]=true,},},sweep={forgeclearing={["Bosses"]=true,["Hazards"]=true,["Enemies"]=true,["In flight"]=true,["Spawners"]=true,["Bystanders"]=true,["Currents"]=true,["Cannons"]=true,["Pickups"]=true,["Stop sweeping (reload to bring them back)"]=true,},},rules={rules={["The stopwatch"]="The course clock",["Room size"]="Lobby size",},cheats={["Walk in water"]=true,["Swim anywhere"]=true,["The water is gone"]="Walk in water",},powerups={["Cloud flower"]=true,["Cap length"]=true,["What the boxes hold"]=true,},enemies={["Enemies"]=true,["Wet-Dry World's water"]=true,["Koopa the Quick"]=true,["King Bob-omb"]=true,["King Whomp"]=true,},moves={["Moves"]=true},harsh={["The level's hazards"]=true,["What a hit takes off"]=true,["The air down there"]=true,["Wind"]=true,["Lives"]=true,},collision={["Bouncy level bounds"]=true,["Collision"]="Invisible walls",["The lid"]=true,["Every climb is that staircase"]=true,["How steep the ground can be"]=true,["What counts as a ceiling"]=true,["How wide you stand"]=true,},save={["Endless stairs"]=true},body={["Poles and trees"]=true},vision={["Hidden entrance paintings"]=true},lens={["The ground shakes"]=true},},filter={filter={["What a filtered word does"]="Hold back filtered words",},},control={order={["Lift every mute and sentence"]=true,["What just happened..."]="Reports...",["What just happened"]="Reports...",["Who is protected..."]=true,},lobbytalk={["Vote - ask the lobby a question..."]="Answer the open vote...",},roomrules={["Rapid fire - your own buttons..."]="Controls editor...",},},room={roomrules={["Harsh rules - make it worse on purpose..."]="What a mistake costs - make it worse on purpose...",["Controls editor - the pad and the camera..."]="Controls editor...",},chance={["Randomizer..."]=true,["Chaos"]="Chaos...",["Chaos..."]=true,["The Green Demon"]=true,},looksound={["Music"]=true,["Visuals - how the room looks..."]="Visuals - how the lobby looks...",},room={["The rules of the room..."]="What the lobby changes...",["The rules of the lobby..."]="What the lobby changes...",["What the lobby changes..."]="Lobby settings...",["Lobby settings..."]="Lobby rules...",["The size of the landscape..."]="Level scale - stretch the level...",["Rando, Chaos & Demon..."]="Twists...",},},chance={shapes={["Spray paint..."]=true,["Spray paint"]="Spray paint...",},},roomrules={harsh={["What a death leaves behind..."]="A body where you died",},roomrules={["Controls editor - the pad and the camera..."]="Controls editor...",["Lobby rules..."]="How the game plays...",["Harsh rules - make it worse on purpose..."]="What a mistake costs - make it worse on purpose...",["What a mistake costs - make it worse on purpose..."]="Hard mode - what a mistake costs...",["Hard mode - what a mistake costs..."]="Difficulty - easier or harder...",},},corpse={harsh={["A body where you died"]=true,},},moves={lens={["Fisheye"]=true,["Where the camera sits"]=true,["The camera shakes"]=true,["The camera drags"]=true,["The view never sits still"]=true,["How hard the camera chases"]=true,["How far the camera leads"]=true,["How the camera stops"]=true,["The camera goes through walls"]=true,["The camera never re-centres"]=true,["The level's own cameras"]=true,["Nobody may switch camera style"]=true,["How fast the camera turns"]=true,["The camera is inverted"]=true,["What moves the camera"]=true,["The horizon"]=true,["What you see of the screen"]=true,["How close you can see"]=true,},harsh={["Earn your moveset"]=true,["Your A presses"]=true,["The buttons"]=true,["The controls"]=true,["The controls arrive late"]=true,["Moves"]=true,},},lens={harsh={["Mirror"]=true}},body={harsh={["Coins on hit"]=true}},harsh={harsh={["Turn every harsh rule off"]="Turn every harsh setting off"},enemies={["Koopa the Quick"]=true,["King Bob-omb"]=true,["King Whomp"]=true,},},vision={looksound={["How everybody is drawn"]=true,},},enemies={roomrules={["Clear the level out..."]=true},},looksound={room={["Music..."]=true,["Visuals - how the lobby looks..."]=true,["How players look..."]=true,},looksound={["Visuals - how the room looks..."]="Visuals - how the lobby looks...",["Music"]="Music...",["How everybody is drawn"]="How everybody is drawn...",["How everybody is drawn..."]="How players look...",},},perms={perms={["Build the room's picture"]="Build the lobby's picture",["Change the lobby's rules"]="Change how the game plays",},},permladder={perms={["Build the room's picture"]="Build the lobby's picture",["Change the lobby's rules"]="Change how the game plays",},},rando={rando={["What the room hears"]="What the levels play",},},speedrun={speedrun={["Bingo - deal the room a card..."]="Bingo - deal the lobby a card...",["Bingo - the room's card..."]="Bingo - the lobby's card...",["Sit rounds out"]="Join game modes / speedruns",["Join game modes"]="Join game modes / speedruns",["Practice, TAS and ghost..."]="Practice and TAS...",["Stop the run"]="Stop the speedrun",},},together={together={["Tie the room into pairs"]="Tie the lobby into pairs"},},forge={forge={["   1   -   empty"]="   1",["   2   -   empty"]="   2",["   3   -   empty"]="   3",["   4   -   empty"]="   4",["   5   -   empty"]="   5",["   6   -   empty"]="   6",},},order={order={["Somebody's rank..."]="Promote or demote somebody..."},},powerups={powerups={["Coins"]="Hand them coins"},doto={["Play them a fanfare"]=true},},cheats={powerups={["The spinning triple jump"]="The winged triple jump",["Wings"]="Wing Cap",["Ghost"]="Vanish Cap",["Metal body"]="Metal Cap",},cheats={["Giants"]="Giant",["Everybody's gravity"]="Fall speed",["Everybody is giant"]="Giant",["Everybody is tiny"]="Tiny",},},hats={hats={["Caps..."]="Caps you wear..."},},costumes={costumes={["Caps..."]="Caps you become..."},},controls={forge={["Reach and turn sensitivity"]=true,["Invert turning up and down (not the camera)"]=true,["Hold the camera still"]=true,},controls={["...and stop me dead, rather than letting me slide on"]="Stop me dead, rather than letting me slide on",},roomrules={["Rapid fire - your own buttons..."]="Controls editor...",},},}do
local J=quick.MOVED.cheats
if J~=nil then
J.readouts=J.readouts or{}J.body=J.body or{}if OF.cheats~=nil and type(OF.cheats.grouped)=="function"then
for _,group in ipairs(OF.cheats.grouped("readouts"))do
for _,entry in ipairs(group.entries)do
J.readouts[entry.name]=true
end
end
end
if OF.modifiers~=nil and type(OF.modifiers.GROUPS)=="table"and type(OF.modifiers.BY_KEY)=="table"then
for _,group in ipairs(OF.modifiers.GROUPS)do
if group.home=="body"then
for _,key in ipairs(group.keys or{})do
local entry=OF.modifiers.BY_KEY[key]if entry~=nil then J.body[entry.name]=true end
end
end
end
end
end
end
do
local function onto(page,was,now)quick.MOVED[page]=quick.MOVED[page]or{}quick.MOVED[page][page]=quick.MOVED[page][page]or{}quick.MOVED[page][page][was]=now
end
for _,page in ipairs({"chaos","clones","demon","rando"})do
onto(page,"Put every setting back","Reset this page")end
onto("enemies","Put the course back as it was","Reset this page")onto("harsh","Turn every harsh setting off","Reset this page")onto("vision","Put every dial back to normal","Reset the dials")onto("moves","Put every move back","Reset this page")onto("moves","Put your own moves back","Reset this page, your own boxes only")onto("permrungs","Put the rungs back as they ship","Reset this page")onto("perms","Put every rank back where it ships","Reset this page")for aG=1,60 do
onto("arrivals","Banner seconds  -  "..aG,"Banner seconds")end
for at=1,9 do
for of=1,9 do
onto("forge","Inventory  -  "..at.." / "..of,"Inventory")end
end
onto("gamemodes","ON/OFF Climb...","Spiral to the Star...")onto("gamemodes","ON/OFF Climb","Spiral to the Star...")onto("queue","+ ON/OFF Climb","+ Spiral to the Star")onto("powerups","Sniper rifle","Weapon...")onto("powerups","Weapon","Weapon...")onto("collision","Collision","Invisible walls")onto("harsh","The level fights back","Moving object speed")onto("multi","Send them to the moon","Launch them into the sky")onto("player","Reason for this","Reason...")onto("ban_confirm","Reason","Reason...")for _,from in ipairs({"forge","forgemore"})do
quick.MOVED[from]=quick.MOVED[from]or{}quick.MOVED[from].forgepick=quick.MOVED[from].forgepick or{}quick.MOVED[from].forgepick["Empty this inventory"]=true
quick.MOVED[from].forgepick["Empty every inventory"]=true
quick.MOVED[from].forgepick["Inventory"]="Next inventory"end
end
quick.MOVED.cheats=quick.MOVED.cheats or{}quick.MOVED.cheats.powerups=quick.MOVED.cheats.powerups or{}quick.MOVED.cheats.powerups["Sniper rifle"]=true
quick.MOVED.cheats.powerups["Blast fists"]=true
quick.MOVED.cheats.powerups["Weapon"]=true
quick.MOVED.cheats.moves=quick.MOVED.cheats.moves or{}for _,name in ipairs({"Mid-air jumps","Strong stroke","Pound cancel","Twirl down","Every jump is the third one","Quick ledge climbs"})do
quick.MOVED.cheats.moves[name]=true
end
quick.MOVED.powerups=quick.MOVED.powerups or{}quick.MOVED.powerups.harsh=quick.MOVED.powerups.harsh or{}quick.MOVED.powerups.harsh["Gas mask"]=true
if OF.cheats~=nil and type(OF.cheats.HOMES)=="table"and type(OF.cheats.find)=="function"then
local function file(page,key)
local entry=OF.cheats.find(key)if entry==nil then return end
quick.MOVED.cheats[page]=quick.MOVED.cheats[page]or{}quick.MOVED.cheats[page][entry.name]=true
end
for page,groups in pairs(OF.cheats.HOMES)do
for _,group in ipairs(groups)do
for _,key in ipairs(group.keys)do file(page,key)end
end
end
for key,page in pairs(OF.cheats.DRAWN_ON or{})do file(page,key)end
end
quick.MOVED.cheats.harsh=quick.MOVED.cheats.harsh or{}quick.MOVED.cheats.harsh["Walk in water"]=true
quick.MOVED.cheats.harsh["Swim anywhere"]=true
quick.MOVED.weapons=quick.MOVED.weapons or{}quick.MOVED.weapons.powerups=quick.MOVED.weapons.powerups or{}quick.MOVED.weapons.powerups["Warp gun"]=true
quick.MOVED.weapons.powerups["Paintball gun"]=true
quick.MOVED.screen=quick.MOVED.screen or{}quick.MOVED.screen.readouts=quick.MOVED.screen.readouts or{}quick.MOVED.screen.readouts["A minimap of who is near"]=true
quick.MOVED.shapes=quick.MOVED.shapes or{}quick.MOVED.shapes.shapes=quick.MOVED.shapes.shapes or{}quick.MOVED.shapes.shapes["Your own name tag"]="Show your own name tag"quick.MOVED.cheats=quick.MOVED.cheats or{}quick.MOVED.cheats.shapes=quick.MOVED.cheats.shapes or{}quick.MOVED.cheats.shapes["Giant"]=true
quick.MOVED.cheats.shapes["Tiny"]=true
quick.MOVED.wear=quick.MOVED.wear or{}quick.MOVED.wear.shapes=quick.MOVED.wear.shapes or{}for _,aH in ipairs({"Costumes - be something else...","Hats - wear something on your head...","Pets - a friend at your heels..."})do
quick.MOVED.wear.shapes[aH]=true
end
quick.MOVED.room=quick.MOVED.room or{}quick.MOVED.room.shapes=quick.MOVED.room.shapes or{}quick.MOVED.room.shapes["What you wear - costumes, hats and pets..."]="Costumes - be something else..."quick.MOVED.rando=quick.MOVED.rando or{}quick.MOVED.rando.rando=quick.MOVED.rando.rando or{}quick.MOVED.rando.rando["Set the run up now"]="Randomizer"quick.MOVED.room=quick.MOVED.room or{}quick.MOVED.room.chance=quick.MOVED.room.chance or{}quick.MOVED.room.world=quick.MOVED.room.world or{}quick.MOVED.room.world["Level scale - stretch the level..."]="Size..."quick.MOVED.chance=quick.MOVED.chance or{}quick.MOVED.chance.world={["Level scale - stretch the level..."]="Size...",["Gravity Swap..."]="Gravity...",}quick.MOVED.roomrules=quick.MOVED.roomrules or{}quick.MOVED.roomrules.world={["Collision Editor..."]="Walls and edges..."}quick.MOVED.roomrules.chance={["World physics..."]=true}quick.MOVED.body=quick.MOVED.body or{}quick.MOVED.body.ground={["The floor"]=true}quick.MOVED.music=quick.MOVED.music or{}quick.MOVED.music.ground={["The ground underfoot"]=true}quick.MOVED.harsh=quick.MOVED.harsh or{}quick.MOVED.harsh.ground={["Trampoline world"]=true}quick.MOVED.harsh.collision={["Rubber walls"]=true}quick.MOVED.ground=quick.MOVED.ground or{}quick.MOVED.ground.collision={["Rubber walls"]=true}quick.MOVED.harsh.forgeclearing={["Mend the world"]="Reset terrain modifications"}quick.MOVED.cheats=quick.MOVED.cheats or{}quick.MOVED.cheats.world=quick.MOVED.cheats.world or{}quick.MOVED.cheats.world["Low gravity"]="Fall speed"quick.MOVED.cheats.world["Gravity"]="Fall speed"quick.MOVED.chance=quick.MOVED.chance or{}quick.MOVED.chance.demon=quick.MOVED.chance.demon or{}quick.MOVED.chance.demon["The Green Demon"]=true
quick.MOVED.control=quick.MOVED.control or{}quick.MOVED.control.control=quick.MOVED.control.control or{}quick.MOVED.control.control["Hold the whole lobby"]="Freeze the lobby - only you can act"quick.MOVED.control.control["Moderation..."]="Moderation and logs..."quick.MOVED.control.locks={["Freeze the lobby - only you can act"]="Freeze everything now - only you can act"}quick.MOVED.control.order=quick.MOVED.control.order or{}for key,now in pairs({["Chat log..."]=true,["Other mods in this lobby..."]=true,["Automatic actions..."]=true})do
quick.MOVED.control.order[key]=now
end
quick.MOVED.order=quick.MOVED.order or{}quick.MOVED.order.control={["Locks..."]=true,["Rank for new joiners"]=true}quick.MOVED.order.rankhub={["Ranks and permissions..."]="Permissions...",["What each rank can do..."]=true,["Promote or demote somebody..."]=true,["The rungs of the ladder..."]=true,["Who is protected..."]=true}quick.MOVED.control.resets={["Put the lobby back, keep personal things"]="Reset the lobby, keep what players chose",["Start the lobby fresh"]="Reset everything",["Reset the lobby, keep what players chose"]=true,["Reset everything"]=true,["Reset the saved lobby settings"]=true,}quick.MOVED.wbreak=quick.MOVED.wbreak or{}quick.MOVED.wbreak.forgeclearing={["Mend the world"]="Reset terrain modifications"}quick.MOVED.resets=quick.MOVED.resets or{}quick.MOVED.resets.forgeclearing={["Mend the world"]="Reset terrain modifications"}quick.MOVED.resets.resets=quick.MOVED.resets.resets or{}quick.MOVED.resets.resets["Reset every game mode's settings"]="Reset Game modes' settings"quick.MOVED.resets.resets["Reset Game modes"]="Reset the round and queue"quick.MOVED.resets.resets["Reset game mode settings"]="Reset Game modes' settings"quick.MOVED.resets.resets["Reset Cheats"]="Reset every cheat"quick.MOVED.resets.resets["Reset Players and fun"]="Reset hats, costumes, rides and doorways"quick.MOVED.resets.resets["Reset World size"]="Reset World physics"quick.MOVED.resets.forgeclearing["Reset Forge"]="Take down every level's build"quick.MOVED.resets.forgeclearing["Reset Enemy spawner"]="Take down every enemy placed"quick.MOVED.control.control["Who did what..."]="Action log..."quick.MOVED.control.control["What else is loaded here..."]="Other mods in this lobby..."quick.MOVED.control.control["What the mod does on its own..."]="Automatic actions..."quick.MOVED.rules=quick.MOVED.rules or{}quick.MOVED.rules.readouts=quick.MOVED.rules.readouts or{}for _,name in ipairs({"Red coin radar","Secret radar","Secrets you can see","Cap timer","The HUD","The course clock"})do
quick.MOVED.rules.readouts[name]=true
end
quick.MOVED.readouts=quick.MOVED.readouts or{}quick.MOVED.readouts.readouts=quick.MOVED.readouts.readouts or{}quick.MOVED.readouts.readouts["The HUD"]="Hide the HUD"quick.MOVED.harsh=quick.MOVED.harsh or{}quick.MOVED.harsh.rules=quick.MOVED.harsh.rules or{}for _,name in ipairs({"The water is gone","Cloud flower"})do
quick.MOVED.harsh.rules[name]=true
end
quick.MOVED.powerups=quick.MOVED.powerups or{}quick.MOVED.powerups.powerups=quick.MOVED.powerups.powerups or{}quick.MOVED.powerups.powerups["Cloud flower"]="Cloud"quick.MOVED.lobbytalk=quick.MOVED.lobbytalk or{}quick.MOVED.lobbytalk.multi=quick.MOVED.lobbytalk.multi or{}if OF.perms~=nil and type(OF.perms.LABELS)=="table"then
for ay,label in pairs(OF.perms.LABELS)do
if quick.MOVED.perms.perms[label]==nil then
quick.MOVED.perms.perms[label]="perm:"..ay
end
end
end
quick.MOVED.forge=quick.MOVED.forge or{}quick.MOVED.forge.forgemore=quick.MOVED.forge.forgemore or{}for _,name in ipairs({"Aim with the mouse","  Mouse aims with","Show the jump's reach","Turn the next block","Upside down","Symmetry","Brush","B does","Put down a rolling log on a path","Put down a wide rolling log on a path","Edit the path of the one you aim at","Reach and turn sensitivity","Invert turning up and down (not the camera)","Hold the camera still"})do
quick.MOVED.forge.forgemore[name]=true
end
local ae={["Mark a box"]="Select - mark a box",}quick.MOVED.forgemore=quick.MOVED.forgemore or{}quick.MOVED.forgemore.forgemore=quick.MOVED.forgemore.forgemore or{}for was,now in pairs(ae)do
quick.MOVED.forge.forgemore[was]=now
quick.MOVED.forgemore.forgemore[was]=now
end
quick.MOVED.forge.forgelevel={["Keep what I build in each level"]=true,["Signposts players leave..."]=true}quick.MOVED.forge.resets={["Clearing..."]="Forge clearing..."}quick.MOVED.forgelevel=quick.MOVED.forgelevel or{}quick.MOVED.forgelevel.resets={["Clearing..."]="Forge clearing..."}quick.MOVED.forge.forge=quick.MOVED.forge.forge or{}quick.MOVED.forge.forge["Shape of the next block"]="Spawn..."quick.MOVED.forge.forge["Block in hand"]="Spawn..."quick.MOVED.forge.forge["Things to place..."]="Spawn..."quick.MOVED.forge.forge["Choose a block..."]="Spawn..."quick.MOVED.forge.forge["Rules..."]="Who builds..."for aI=1,6 do quick.MOVED.forge.forgemore["   "..aI]=true end
quick.MOVED.forgeclearing=quick.MOVED.forgeclearing or{}quick.MOVED.forgeclearing.forgeclearing={["Put the level back the way it was"]="Bring back the level's own objects",}quick.MOVED.shapes=quick.MOVED.shapes or{}quick.MOVED.shapes.vision=quick.MOVED.shapes.vision or{}quick.MOVED.shapes.vision["How everybody is lit"]="B3313 lighting"quick.MOVED.shapes.vision["Everybody in their own light"]="B3313 lighting"quick.MOVED.vision=quick.MOVED.vision or{}quick.MOVED.vision.vision=quick.MOVED.vision.vision or{}quick.MOVED.vision.vision["How everybody is lit"]="B3313 lighting"quick.MOVED.vision.vision["Everybody in their own light"]="B3313 lighting"quick.MOVED.vision.vision["The hour"]="Sun direction"quick.MOVED.vision.vision["Fog density"]="Fog"quick.MOVED.vision.vision["Disco"]="Disco light show"quick.MOVED.vision.vision["Light show"]="Disco light show"quick.MOVED.shapes.room=quick.MOVED.shapes.room or{}quick.MOVED.shapes.room["Spray paint..."]=true
quick.MOVED.shapes.room["Spray paint"]="Spray paint..."quick.MOVED.screen=quick.MOVED.screen or{}quick.MOVED.screen.camset=quick.MOVED.screen.camset or{}quick.MOVED.screen.camset["Hold my camera steady"]=true
quick.MOVED.vision=quick.MOVED.vision or{}quick.MOVED.vision.vision=quick.MOVED.vision.vision or{}quick.MOVED.vision.vision["Reset the dials"]="Reset the look"
local function G(from,to,was,now)quick.MOVED[from]=quick.MOVED[from]or{}for aJ,names in pairs(quick.MOVED[from])do
if aJ~=to then names[was]=nil end
end
quick.MOVED[from][to]=quick.MOVED[from][to]or{}quick.MOVED[from][to][was]=now or true
end
local function N(from,was)for _,names in pairs(quick.MOVED[from]or{})do names[was]=nil end
end
quick.slim_hop,quick.slim_drop=G,N
G("room","room","Lobby rules...","How the game plays...")G("roomrules","room","How the game plays...")G("roomrules","room","Controls editor...","Moves...")G("roomrules","room","How everybody moves...","Moves...")G("roomrules","room","Difficulty - easier or harder...")G("roomrules","room","The course's own enemies...")G("roomrules","resets","Clearing...","Forge clearing...")G("roomrules","resets","Clear the level out...","Forge clearing...")G("roomrules","room","World physics...")for _,name in ipairs({"Where the camera sits","The camera shakes","The view never sits still","What you see of the screen","The horizon"})do
G("moves","harsh",name)G("lens","harsh",name)end
G("lens","harsh","Keep your camera")for _,name in ipairs({"Fisheye","How close you can see","How far the camera leads","How fast the camera turns","How hard the camera chases","How the camera stops","Nobody may switch camera style","The camera drags","The camera goes through walls","The camera is inverted","The camera never re-centres","The level's own cameras","What moves the camera"})do
N("moves",name)end
N("rules","The ground shakes")N("roomrules","The camera...")G("moves","moves","Reset this page","Reset...")G("moves","moves","Reset this page, your own boxes only","Reset...")for _,name in ipairs({"Turbo A","Turbo B","Repeat rate"})do
G("moves","controls",name)end
G("control","client","Rapid fire - your own buttons...","Your controls - the pad and this menu...")G("controls","client","Rapid fire - your own buttons...","Your controls - the pad and this menu...")for _,name in ipairs({"How fast everybody moves","Endless momentum","Shared momentum","Poles and trees","Noclip"})do
G("body","moves",name)end
G("body","moves","Reset this page","Reset...")G("chance","room","World physics...")G("chance","chance","Green Demon...","The Green Demon")G("chance","chance","Cosmic Clones...","Cosmic Clones")N("chance","The Green Demon")for _,name in ipairs({"The Green Demon","Where it hunts","When it catches you","When it starts","Where it appears","After a catch","Its sparkle trail"})do
G("demon","chance",name)end
G("demon","chance","Reset this page","Reset the Green Demon")for _,name in ipairs({"Cosmic Clones","How many each","How far behind","What a touch costs","Where they follow"})do
G("clones","chance",name)end
G("clones","chance","Reset this page","Reset the Cosmic Clones")G("chance","world","Level scale - stretch the level...","World size")G("chance","world","Gravity Swap...","Gravity Swap")G("room","world","Level scale - stretch the level...","World size")G("world","world","Size...","World size")G("world","world","Gravity...","Gravity")G("world","world","Low gravity","Fall speed")G("world","world","Ground...","The floor")for _,name in ipairs({"World size","Wide (x)","Tall (y)","Deep (z)"})do
G("warp","world",name)end
for _,name in ipairs({"Heavy","Gravity Swap","Auto grav"})do
G("gravity","world",name)end
G("gravity","world","Low gravity","Fall speed")G("warp","camset","The size may steady your camera")G("gravity","camset","The camera turns with it")G("gravity","world","pagereset")G("gravity","world","Reset this page","pagereset")for _,name in ipairs({"The floor","The ground underfoot","Trampoline world","Sure feet","Walls give it back"})do
G("ground","world",name)end
G("ground","world","pagereset")G("ground","world","Reset this page","pagereset")G("enemies","enemies","Enemy damage","What an enemy hit costs")G("harsh","enemies","Enemies hurt you less","What an enemy hit costs")for _,name in ipairs({"Enemies","Wet-Dry World's water","Koopa the Quick","King Bob-omb","King Whomp"})do
N("rules",name)N("harsh",name)end
for _,name in ipairs({"Where a hit counts","Which way a hit throws you","A door needs everybody at it"})do
N("rules",name)end
G("shapes","shapes","Giant","Giant or tiny")G("shapes","shapes","Tiny","Giant or tiny")G("players","players","Unselect everybody","Select nobody")G("players","together","Shuffle everybody")G("training","speedrun","Practice room - drill a trick...")G("training","speedrun","TAS tools - record and replay inputs...")for _,wall in ipairs({"Green screen","Blue screen","Magenta","White","Black"})do
G("studio","studio",wall,"Walls")end
G("autorules","order","Offer a stuck player the way out")G("autorules","filter","Hold back filtered words")G("order","order","Automatic actions...","Offer a stuck player the way out")G("rankhub","rankhub","What each rank can do...","Permissions...")G("permladder","perms","What can this rank do?","Read it by")G("vote","lobbytalk","+ Poll the lobby on the next mode")G("save","save","All stars...","Stars, all at once...")for _,name in ipairs({"Unlock all stars","Lock all stars","Unlock all vanilla stars","Lock all vanilla stars","Unlock all bonus stars","Lock all bonus stars"})do
G("savebulk","save",name)end
G("client","client","Theme...","The menu, marks and notices...")G("client","client","Marks over players, and the notices...","The menu, marks and notices...")G("client","client","When somebody arrives...","The menu, marks and notices...")G("theme","soundset","Menu sounds","soundset:ui")G("screen","soundset","Menu sounds","soundset:ui")G("theme","screen","How solid the menu is","   How solid the menu is")G("theme","soundset","Menu sounds volume","soundset:ui")G("queue","queue","Loop the queue","rounds:ends")G("queue","queue","Run the lobby around the clock","rounds:ends")G("queue","queue","The lobby picks when this runs out","rounds:ends")for _,name in ipairs({"Welcome banner","Banner seconds","Announce joins and leaves","Preview the welcome banner"})do
G("arrivals","screen",name)end
local aC=quick.MOVED
function quick.moved_to(page,key)
local from=aC[page]if from==nil then return page,key end
for to,keys in pairs(from)do
local now=keys[key]if now~=nil then
if type(now)=="string"then return to,now end
return to,key
end
end
return page,key
end
function quick.settled(page,key)
local aA={}for _=1,8 do
local mark=tostring(page).."\0"..tostring(key)if aA[mark]then break end
aA[mark]=true
local ak,ax=quick.moved_to(page,key)if ak==page and ax==key then break end
page,key=ak,ax
end
return page,key
end
local al=false
local function am()if al then return end
al=true
quick.load()end
local function same(entry,page,key,aN)return entry.page==page and entry.key==key and entry.sel==aN
end
function quick.identity(row)if row==nil then return nil end
if row.key~=nil and row.key~=""then return row.key end
local text=OF.util.row_key(row.text or"")if text==""then return nil end
return text
end
local U=0
function quick.remember(page,key,aD)if page==nil or key==nil or key==""then return end
am()for _,entry in ipairs(quick.list)do
if same(entry,page,key,aD)then
entry.count=entry.count+1
quick.save()return
end
end
table.insert(quick.list,{page=page,key=key,sel=aD,count=1})
local ab=#quick.list
while#quick.list>quick.KEPT do
local aj,at=nil,nil
for index,entry in ipairs(quick.list)do
if index~=ab and(aj==nil or entry.count<aj)then
aj,at=entry.count,index
end
end
if at==nil then break end
table.remove(quick.list,at)if at<ab then ab=ab-1 end
U=U+1
if U>=quick.KEPT then
U=0
for _,entry in ipairs(quick.list)do
if entry.count>1 then
entry.count=math.floor(entry.count/2)if entry.count<1 then entry.count=1 end
end
end
end
end
quick.save()end
function quick.forget_all()quick.list={}quick.save()return true
end
function quick.top()am()
local order={}for index,entry in ipairs(quick.list)do
table.insert(order,{entry=entry,at=index})end
table.sort(order,function(a,b)if a.entry.count~=b.entry.count then
return a.entry.count>b.entry.count
end
return a.at<b.at
end)
local out={}for _,aK in ipairs(order)do
table.insert(out,aK.entry)if#out>=quick.SHOWN then break end
end
return out
end
function quick.save()
local order={}for _,entry in ipairs(quick.list)do table.insert(order,entry)end
table.sort(order,function(a,b)return a.count>b.count end)
local text=T
for _,entry in ipairs(order)do
local key=tostring(entry.key)
local aE=entry.sel~=nil and tostring(entry.sel)or""
local record=entry.page.." "..entry.count.." "..#aE.." "..#key.." "..aE..key
if#text+#record>ah then break end
text=text..record
end
OF.util.store(ad,text)end
function quick.load()quick.list={}
local text=OF.store.load(ad,"")if text==nil or text==""then return end
local ao=string.sub(text,1,#T)==T
local at=ao and(#T+1)or 1
while at<=#text do
local page,count,P,length,after
if ao then
page,count,P,length,after=string.match(text,"^([%w_]+) (%d+) (%d+) (%d+) ()",at)else
page,count,length,after=string.match(text,"^([%w_]+) (%d+) (%d+) ()",at)P=0
end
if page==nil then break end
P=tonumber(P)length=tonumber(length)
local aa=string.sub(text,after,after+P-1)after=after+P
local key=string.sub(text,after,after+length-1)if#aa<P or#key<length then break end
if aa==""then aa=nil elseif tonumber(aa)~=nil then
aa=tonumber(aa)elseif OF.savemig~=nil and type(OF.savemig.mode)=="function"then
aa=OF.savemig.mode(aa)end
key=OF.util.row_key(key)if OF.savemig~=nil and type(OF.savemig.text)=="function"then key=OF.savemig.text(key)end
page,key=quick.settled(page,key)
local ap=false
for _,entry in ipairs(quick.list)do
if entry.page==page and entry.key==key and entry.sel==aa then
entry.count=entry.count+tonumber(count)ap=true
break
end
end
if not ap then
table.insert(quick.list,{page=page,key=key,sel=aa,count=tonumber(count)})end
at=after+length
end
end
local X=false
function quick.rows(panel)if X then return{}end
X=true
local found={}
local was,az=panel.page,panel.rows
local aq,av,aB=panel.cursor,panel.scroll,panel.tab
for _,entry in ipairs(quick.top())do
if panel.PAGES[entry.page]~=nil and entry.page~=was then
local sweep=OF.util.asks(OF.find,"selections_of")and OF.find.selections_of(panel.PAGES[entry.page])or nil
local ai,aw=nil,false
if sweep~=nil and entry.sel~=nil then
local aL,got=pcall(sweep.held)if aL then ai,aw=got,true end
pcall(sweep.pick,entry.sel)end
panel.page=entry.page
local ok=pcall(panel.rebuild)
local got=nil
if ok and panel.rows~=nil then
for _,r in ipairs(panel.rows)do
if quick.identity(r)==entry.key then got=r break end
end
end
if got==nil and ok and type(panel.pop_item_of)=="function"then
local _,_,it=panel.pop_item_of(panel.rows,entry.key,quick.identity)got=it
end
if got==nil then
local aF=panel.PAGES[entry.page]
local build=aF~=nil and aF.build or nil
if type(build)=="function"then
local aM,raw=pcall(build)if aM and type(raw)=="table"then
for _,r in ipairs(raw)do
if quick.identity(r)==entry.key then got=r break end
end
end
end
end
if got~=nil then
got.from=entry.page
table.insert(found,got)end
if aw then pcall(sweep.pick,ai)end
end
end
panel.page,panel.rows=was,az
panel.cursor,panel.scroll,panel.tab=aq,av,aB
X=false
return found
end
quick.USED_HEADING="The rows you press most"
function quick.build_page(panel)
local rows={}
local found=quick.rows(panel)if OF.util.asks(OF.shortcuts,"wheel_rows")then
for _,r in ipairs(OF.shortcuts.wheel_rows(panel))do table.insert(rows,r)end
end
table.insert(rows,panel.header_row(OF.lang.t(quick.USED_HEADING)))if#found==0 then
table.insert(rows,panel.label_row(OF.lang.t("Nothing yet. Press something twice and it turns up here.")))if OF.util.asks(OF.find,"open")then
table.insert(rows,panel.with_help(panel.with_right(panel.with_tone(panel.row(OF.lang.t("Find anything..."),255,220,120,
function()OF.find.open()end),"key"),"/find"),
OF.lang.t("every row in the menu, searched for a word you type")))else
table.insert(rows,panel.label_row(OF.lang.t("/find <word>  -  puts you on the row for it")))end
table.insert(rows,panel.back_row("client"))return rows
end
for _,r in ipairs(found)do
local R=OF.util.asks(panel,"page_is_open")and not panel.page_is_open(r.from)
local ag=r.text
if R then
ag=tostring(r.text).."   "..OF.lang.t("(until the round ends)")end
local O={text=ag,key=r.key,r=R and 130 or r.r,g=R and 130 or r.g,b=R and 130 or r.b,right=r.right,help=r.help,action=(not R)and r.action or nil,altAction=(not R)and r.altAction or nil,altMine=(not R)and r.altMine or nil,altBox=(not R)and r.altBox or nil,altPad=(not R)and r.altPad or nil,actionLabel=(not R)and r.actionLabel or nil,altLabel=(not R)and r.altLabel or nil,from=r.from,feature=r.feature,mine=(not R)and r.mine or nil,ticks=(not R)and r.ticks or nil,slider=(not R)and r.slider or nil,denied=r.denied,}if O.right==nil or O.right==""then
local page=panel.PAGES[r.from]O.right=page~=nil and OF.lang.t(page.title)or""end
if O.help==nil or O.help==""then
O.help=OF.lang.fill("a row you press often, kept here - it lives on @",O.right~=""and O.right or OF.lang.t("another page"))end
table.insert(rows,O)end
table.insert(rows,panel.with_help(panel.row(OF.lang.t("Forget these"),255,180,90,
function()OF.util.report(quick.forget_all())end),
OF.lang.t("empties this page - the rows themselves stay where they live")))table.insert(rows,panel.back_row("client"))return rows
end
