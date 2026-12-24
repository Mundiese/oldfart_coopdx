OF=OF or{}
OF.modeworld=OF.modeworld or{}
local G=OF.modeworld
local function R()
local g=OF.groups
return g~=nil and g.in_mode~=nil and g.in_mode()==true
end
local function aB()
local g=OF.groups
return g~=nil and g.in_run~=nil and g.in_run()==true
end
G.in_mode,G.in_run=R,aB
local function ay()
local modes=OF.gamemodes
return modes~=nil and modes.state~=nil and modes.state()~=modes.OFF
end
local function aO()
local aJ=OF.speedrun
return aJ~=nil and aJ.is_running~=nil and aJ.is_running()==true
end
G.round_on,G.run_on=ay,aO
local function bw(line,value)if not OF.util.asks(OF.actionlog,"auto")then return end
if value~=nil then
OF.actionlog.auto(OF.lang.fill(line,value))return
end
OF.actionlog.auto(OF.lang.t(line))end
local O=nil
local ak=false
local av={open=false,timer=nil,seat=-1,memo=nil,own=false,ownMemo=nil,ownTimer=nil}
function G.tag_pass_open(a_)
local now=get_global_timer~=nil and get_global_timer()or nil
a_=type(a_)=="number"and a_ or-1
local pass=av
if not pass.open or pass.timer~=now or a_<=pass.seat then
pass.open,pass.timer,pass.memo=true,now,{}end
pass.seat=a_
end
function G.tag_pass_close()
local pass=av
pass.open,pass.timer,pass.seat,pass.memo=false,nil,-1,nil
end
function G.tag_pass()
local pass=av
if pass.own then
if get_global_timer~=nil and get_global_timer()==pass.ownTimer then return pass.ownMemo end
pass.own,pass.ownMemo=false,nil
end
if not pass.open or get_global_timer==nil or get_global_timer()~=pass.timer then return nil end
if djui_hud_get_resolution==nil or djui_hud_get_resolution()~=RESOLUTION_N64 then return nil end
if djui_hud_get_font==nil or djui_hud_get_font()~=FONT_SPECIAL then return nil end
return pass.memo
end
function G.own_pass_begin()
local pass=av
pass.own,pass.ownMemo=true,{}pass.ownTimer=get_global_timer~=nil and get_global_timer()or nil
return pass.ownMemo
end
function G.own_pass_end()
local pass=av
pass.own,pass.ownMemo,pass.ownTimer=false,nil,nil
end
hook_event(HOOK_ON_NAMETAGS_RENDER,function(a8)G.tag_pass_open(a8)end)hook_event(HOOK_ON_HUD_RENDER_BEHIND,function()G.tag_pass_close()end,{group="any"})
local bJ=nil
function G.caps_unlocked()
local bV=OF.groups
if bV==nil or type(bV.round_here)~="function"or not bV.round_here(true)then return false end
if bV.mine~=nil and bV.mine()~=bV.MODE then return false end
if not OF.util.asks(OF.gamemodes,"current")then return false end
local mode=OF.gamemodes.current()return mode~=nil and(mode.capsUnlocked==true or mode.castleOpen==true)end
function G.hold_caps()return nil
end
local U=nil
local ad="ofRoundCastle"
local ag=false
function G.castle_held()return U
end
function G.hold_castle()if not OF.util.is_host()then return end
if not OF.util.asks(OF.save,"world_give_back")then return end
if U~=nil then
local bR=U
U=nil
local ok,why=OF.save.world_give_back(bR)if ok then
OF.util.clear(ad)
OF.notify.show("The castle is back to how the lobby had it","info",6)bw("the castle went back to how the lobby had it")return
end
OF.notify.show("The castle could not go back yet and is still held: @","warn",8,tostring(why))return
end
if ag then return end
ag=true
if not OF.util.asks(OF.save,"world_unpack")then return end
local bx=OF.save.world_unpack(OF.util.stored(ad,""))if bx==nil then return end
bx.borrow="stranded"
local ok,why=OF.save.world_give_back(bx)if ok then
OF.util.clear(ad)
OF.notify.show("A round did not finish - the castle is back to how it was","info",8)else
OF.notify.show("A round left the castle open and it is still waiting: @","warn",8,tostring(why))end
end
local N,X=false,false
local function az(aT)if not OF.util.is_host()then return false end
if aT then
if N then return false end
elseif X then
return false
end
local was=N or X
if aT then N=true else X=true end
if not was then
if OF.util.asks(OF.rules,"pin_the_room")then OF.util.report(OF.rules.pin_the_room())end
if OF.util.asks(OF.rules,"apply")then OF.rules.apply()end
end
if aT and OF.util.asks(OF.modifiers,"publish_round")then
local bQ=OF.util.asks(OF.gamemodes,"round_mods")and OF.gamemodes.round_mods()or""
OF.modifiers.publish_round(bQ or"")end
return true
end
local function aK(bd)if not OF.util.is_host()then return false end
if bd then
if not N then return false end
N=false
else
if not X then return false end
X=false
end
if OF.util.asks(OF.rules,"round_release")then
if bd then OF.rules.round_release()else OF.rules.with_run_dress(OF.rules.round_release)end
end
if N or X then
if OF.util.asks(OF.rules,"apply")then OF.rules.apply()end
return true
end
if OF.util.asks(OF.modifiers,"publish_round")then OF.modifiers.publish_round("")end
if OF.util.asks(OF.rules,"apply")then OF.rules.apply()end
return true
end
function G.round_began()return az(true)end
function G.round_ended()return aK(true)end
function G.holds_round()return N end
function G.holds_run()return X end
function G.settle_rules()if not OF.util.is_host()then return false end
if not OF.util.asks(OF.rules,"round_release")then return false end
if ay()or aO()then return false end
local a0,bk=gGlobalSyncTable[OF.rules.ROUND_KEY],gGlobalSyncTable[OF.rules.RUN_KEY]if(a0==nil or a0=="")and(bk==nil or bk=="")then return false end
OF.rules.round_release()
OF.rules.with_run_dress(OF.rules.round_release)if OF.util.asks(OF.rules,"apply")then OF.rules.apply()end
return true
end
local function bl()if not OF.util.is_host()then return end
local r,s=ay(),aO()if r and not N then az(true)elseif not r and N then aK(true)end
if s and not X then az(false)elseif not s and X then aK(false)end
if OF.util.asks(OF.perms,"set_round_hold")then
local want=ay()or aO()if OF.perms.roundHold~=want then OF.perms.set_round_hold(want)end
end
G.hold_palettes()G.hold_movesets()G.hold_castle()G.hold_caps()end
function G.hold_palettes()if not OF.util.is_host()then return nil end
if not OF.util.asks(OF.charselect,"palettes_restricted")then return nil end
local is=OF.charselect.palettes_restricted()if is==nil then
O=nil
return nil
end
local want=OF.util.asks(OF.teams,"painting_anybody")and OF.teams.painting_anybody()or false
if want then
if O==nil then O=is end
if is then return false end
OF.charselect.restrict_palettes(true)return true
end
if O==nil then return false end
local was=O
O=nil
if is==was then return false end
OF.charselect.restrict_palettes(was)if OF.util.asks(OF.teams,"repaint")then OF.teams.repaint()end
return true
end
function G.hold_movesets()if not OF.util.is_host()then return nil end
if not OF.util.asks(OF.charselect,"movesets_restricted")then return nil end
if OF.charselect.movesets_restricted()==nil then
ak=false
return nil
end
local want=false
if want==ak then return false end
ak=want
OF.charselect.restrict_movesets(want)return true
end
function G.vanilla_now()return OF.groups.round_here(true)==true
end
function G.hold_vanilla_moves()
local cs=OF.charselect
if cs==nil or type(cs.hold_vanilla_moves)~="function"then return false end
return cs.hold_vanilla_moves(G.vanilla_now())end
hook_event(HOOK_UPDATE,function()
local bn=G.answer_the_waiting_fight
if bn~=nil then bn()end
bl()G.hold_vanilla_moves()
local bo=G.shelve_stars
if bo~=nil then bo()end
end)
local function aA()return R()or aB()end
G.round_or_race=aA
local function aa()if aB()and OF.util.asks(OF.speedrun,"keeps_text")and OF.speedrun.keeps_text()then
return false
end
return aA()end
G.text_is_taken=aa
local function aP(a1)
local bp=gBehaviorValues
local list=bp~=nil and bp.dialogs or nil
if list==nil then return false end
return a1==list.CollectedStarDialog
or a1==list.HundredCoinsDialog
end
local function ae(a2)if aP(a2)then return true end
local m=gMarioStates[0]
local camera=m~=nil and m.area~=nil and m.area.camera or nil
if camera~=nil
and(camera.cutscene==CUTSCENE_CAP_SWITCH_PRESS
or camera.cutscene==CUTSCENE_RACE_DIALOG)then
return true
end
local bq=gBehaviorValues
local list=bq~=nil and bq.dialogs or nil
return list~=nil and a2==list.UkikiHeldDialog
end
G.dialog_is_a_response=ae
function G.refuses_dialog(bz)if not aa()then return false end
return not ae(bz)end
hook_event(HOOK_ON_DIALOG,function(bA)if G.refuses_dialog(bA)then return false end
end)
local a3={id_bhvWingCap,id_bhvMetalCap,id_bhvVanishCap}
function G.refuses_cap(o)if o==nil then return false end
if not G.cap_rule_applies()then return false end
local kind=G.cap_kind(o)if kind==nil then return false end
return not G.round_allows_cap(kind)end
function G.cap_kind(o)if o==nil then return nil end
local names={"wing","metal","vanish"}for index,id in ipairs(a3)do
if id~=nil
and OF.util.optional("obj_has_behavior_id",0,o,id)~=0 then
return names[index]end
end
return nil
end
function G.cap_rule_applies()return R()end
G.CAP_STAGES={}for _,level in ipairs({LEVEL_TOTWC,LEVEL_COTMC,LEVEL_VCUTM})do
if level~=nil then G.CAP_STAGES[level]=true end
end
function G.cap_stage_is_the_map()
local bW=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if bW==nil or G.CAP_STAGES[bW.currLevelNum]~=true then
return false
end
if not OF.util.asks(OF.gamemodes,"current")then return false end
local mode=OF.gamemodes.current()if mode==nil then return true end
local modes=OF.gamemodes
if OF.util.asks(modes,"owns_its_place")and modes.owns_its_place(mode)then
return false
end
if OF.util.asks(modes,"maps_of")and modes.maps_of(mode)=="own"then
return false
end
return true
end
function G.round_allows_cap(kind)if kind~="wing"then return false end
if G.cap_stage_is_the_map()then return false end
if not OF.util.asks(OF.gamemodes,"current")then return false end
local mode=OF.gamemodes.current()return mode~=nil and mode.wingCap==true
end
local bB={{kind="wing",flag=function()return MARIO_WING_CAP end},{kind="metal",flag=function()return MARIO_METAL_CAP end},{kind="vanish",flag=function()return MARIO_VANISH_CAP end},}
function G.strip_refused_caps(m)if m==nil or m.playerIndex~=0 then return false end
if(m.capTimer or 0)<=1 then return false end
if not G.cap_rule_applies()then return false end
local bK,kept=false,false
for _,bit in ipairs(bB)do
local bC=bit.flag()if bC~=nil and OF.util.has_flag(m.flags or 0,bC)then
if G.round_allows_cap(bit.kind)then
kept=true
else
m.flags=m.flags-bC
bK=true
end
end
end
if not bK then return false end
if not kept then
m.capTimer=0
OF.util.optional("stop_cap_music",nil)end
return true
end
local aX=90
local ai=0
local aQ=false
hook_event(HOOK_ON_LEVEL_INIT,function()ai=aX end)
function G.watch_caps(m)if m==nil or m.playerIndex~=0 then return false end
local aU=G.cap_rule_applies()
local bL=aU and not aQ
aQ=aU
if ai>0 then
ai=ai-1
if aU then bL=true end
end
if not bL then return false end
return G.strip_refused_caps(m)end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)G.watch_caps(m)
local bS=OF.charselect
if bS~=nil and type(bS.vanilla_action)=="function"then bS.vanilla_action(m)end
end,OF.LOCAL_MARIO)
local aw=1
local aI=3
function G.holds_cap_switches()return G.cap_rule_applies()end
local function ao(o)if o==nil then return end
local bT=o.header~=nil and o.header.gfx~=nil
and o.header.gfx.scale~=nil and o.header.gfx.scale.y~=nil
and o.header.gfx.scale.y<0.3
if G.holds_cap_switches()then
if o.oAction==aw then o.oAction=aI end
elseif o.oAction==aI and not bT then
o.oAction=aw
end
end
G.cap_switch_loop=ao
if id_bhvCapSwitch~=nil and type(hook_behavior)=="function"then
hook_behavior(id_bhvCapSwitch,OBJ_LIST_SURFACE,false,nil,ao)end
function G.cap_allow(m,o,a4)if a4~=INTERACT_CAP then return end
if m==nil or m.playerIndex~=0 then return end
if G.refuses_cap(o)then return false end
end
local aY={"ACT_WAITING_FOR_DIALOG","ACT_READING_NPC_DIALOG"}
local br=1
function G.instead_of_talking(bs)if bs==nil then return nil end
if not aa()then return nil end
for _,name in ipairs(aY)do
local bM=_G[name]if bM~=nil and bs==bM then return br end
end
return nil
end
hook_event(HOOK_BEFORE_SET_MARIO_ACTION,function(m,bN)if m==nil or m.playerIndex~=0 then return end
return G.instead_of_talking(bN)end)
local a5={"id_bhvKingBobomb","id_bhvWhompKingBoss","id_bhvGhostHuntBigBoo","id_bhvMerryGoRoundBooManager","id_bhvBalconyBigBoo","id_bhvBigBully","id_bhvBigBullyWithMinions","id_bhvBigChillBully","id_bhvEyerokBoss","id_bhvEyerokHand","id_bhvWigglerHead","id_bhvWigglerBody","id_bhvBowser",}
local function ah()if not OF.util.asks(OF.gamemodes,"current")then return false end
local mode=OF.gamemodes.current()return mode~=nil and mode.fightsBosses==true
end
G.round_fights_bosses=ah
function G.refuses_boss(o)if o==nil then return false end
if not R()then return false end
if ah()then return false end
for _,name in ipairs(a5)do
local id=_G[name]if id~=nil
and OF.util.optional("obj_has_behavior_id",0,o,id)~=0 then
return true
end
end
return false
end
function G.boss_count()
local bD=0
for _,name in ipairs(a5)do
if _G[name]~=nil then bD=bD+1 end
end
return bD,#a5
end
function G.boss_allow(m,o,bO)if m==nil or m.playerIndex~=0 then return end
if G.refuses_boss(o)then return false end
end
local bh=1
local ab=3
local aR=4
local bi=1
local function J(object)return not G.refuses_boss(object)end
local function ax()return aB()end
local function al()return true
end
local aL={{name="id_bhvKingBobomb",ends=ab,allowed=J},{name="id_bhvWhompKingBoss",ends=ab,allowed=J},{name="id_bhvWigglerHead",ends=ab,allowed=J},{name="id_bhvBowser",ends=aR,allowed=J},{name="id_bhvGhostHuntBoo",ends=aR,allowed=al},{name="id_bhvKoopa",ends=ab,allowed=ax},}
function G.answer_the_waiting_fight()if not aa()then return 0 end
local bf=OF.util.binding("obj_get_first_with_behavior_id")
local bt=OF.util.binding("obj_get_next_with_same_behavior_id")if bf==nil or bt==nil then return 0 end
local aM=0
for _,row in ipairs(aL)do
local id=_G[row.name]if id~=nil then
local object=bf(id)while object~=nil do
if object.oDialogState==bh and row.allowed(object)then
object.oDialogResponse=bi
object.oDialogState=row.ends
aM=aM+1
end
object=bt(object)end
end
end
return aM
end
function G.answered_count()
local bE=0
for _,row in ipairs(aL)do
if _G[row.name]~=nil then bE=bE+1 end
end
return bE,#aL
end
local function P()if not R()then return false end
if not OF.util.asks(OF.gamemodes,"current")then return false end
local mode=OF.gamemodes.current()return mode~=nil and mode.inertStarsAndCaps==true
end
G.round_keeps_the_level=P
function G.refuses_star(aC)if aC==nil then return false end
local star=INTERACT_STAR_OR_KEY
if star==nil or aC~=star then return false end
if P()then return true end
return G.round_withholds_stars()end
function G.round_withholds_stars()
local modes=OF.gamemodes
if modes==nil or modes.state==nil or modes.state()==modes.OFF then
return false
end
if not OF.util.asks(modes,"current")then return false end
local mode=modes.current()if mode==nil or mode.collectsStars==true then return false end
if not R()then return false end
return true
end
local a9={"id_bhvStar","id_bhvSpawnedStar","id_bhvSpawnedStarNoLevelExit","id_bhvStarSpawnCoordinates","id_bhvGrandStar"}
local shelf={level=nil,area=nil}G.shelf=shelf
function G.round_shelves_stars()if not G.round_withholds_stars()then return false end
local mode=OF.gamemodes.current()return mode~=nil and mode.hidesStars==true
end
local function aV(hide)
local hidden=GRAPH_RENDER_INVISIBLE or 16
local count=0
for _,name in ipairs(a9)do
local id=rawget(_G,name)
local o=id~=nil and obj_get_first_with_behavior_id(id)or nil
local bF=0
while o~=nil and bF<256 do
bF=bF+1
local aN=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
local a6=aN~=nil and OF.util.has_flag(aN.flags or 0,hidden)if hide then
if aN~=nil and not a6 then aN.flags=(aN.flags or 0)+hidden end
o.oIntangibleTimer=-1
count=count+1
elseif a6 then
aN.flags=aN.flags-hidden
o.oIntangibleTimer=0
count=count+1
end
o=obj_get_next_with_same_behavior_id(o)end
end
return count
end
function G.shelve_stars()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil or OF.util.binding("obj_get_first_with_behavior_id")==nil then return 0 end
if G.round_shelves_stars()then
shelf.level,shelf.area=np.currLevelNum,np.currAreaIndex
return aV(true)end
if shelf.level==nil then return 0 end
local bH=0
if shelf.level==np.currLevelNum and shelf.area==np.currAreaIndex then
bH=aV(false)end
shelf.level,shelf.area=nil,nil
return bH
end
local aZ={0,1,2}
local aD=2
local ba=3
function G.refuses_cap_box(o)if o==nil then return false end
if not P()then return false end
if G.caps_unlocked()then return false end
if id_bhvExclamationBox==nil then return false end
local box=OF.util.optional("obj_has_behavior_id",0,o,id_bhvExclamationBox)if box==nil or box==0 or box==false then return false end
local which=o.oBehParams2ndByte
if type(which)~="number"then return false end
for _,byte in ipairs(aZ)do
if which==byte then return true end
end
return false
end
function G.star_allow(m,o,aE)if m==nil or m.playerIndex~=0 then return end
if G.refuses_star(aE)then return false end
local aW=INTERACT_BREAKABLE
if aW~=nil and aE==aW
and G.refuses_cap_box(o)then
return false
end
end
OF.add_interact("of_modeworld.lua",function(m,o,am)
local bX=G.cap_allow(m,o,am)
local bU=G.boss_allow(m,o,am)
local star=G.star_allow(m,o,am)if bX==false or bU==false or star==false then return false end
end,{group="ROUND"})
local ap,a7=1,0
local bb={[0]=SAVE_FLAG_HAVE_WING_CAP or 0x02,[1]=SAVE_FLAG_HAVE_METAL_CAP or 0x04,[2]=SAVE_FLAG_HAVE_VANISH_CAP or 0x08,}
function G.foreign_switch(o)
local bit=bb[o.oBehParams2ndByte]if bit==nil or((o.oBehParams>>24)&0xFF)~=0 then return false end
local rs=OF.runsave
if rs==nil or type(rs.active)~="function"or not rs.active()or type(rs.record)~="function"then
return false
end
local bP=rs.record()if type(bP)~="table"or type(bP.flags)~="number"then return false end
if G.caps_unlocked()then return false end
return(bP.flags&bit)==0
end
local function aF(o)if o==nil then return end
if o.oAction==aD and(o.oPrevAction==ap or o.oPrevAction==a7)and G.foreign_switch(o)then
if o.oPrevAction==ap then
o.oAction=ap
if E_MODEL_EXCLAMATION_BOX_OUTLINE~=nil then
obj_set_model_extended(o,E_MODEL_EXCLAMATION_BOX_OUTLINE)end
else
o.oAction=a7
end
return
end
if o.oAction~=ba then return end
if not G.refuses_cap_box(o)then return end
o.oAction=aD
o.oPrevAction=-1
end
G.cap_box_loop=aF
if id_bhvExclamationBox~=nil and type(hook_behavior)=="function"then
hook_behavior(id_bhvExclamationBox,OBJ_LIST_SURFACE,false,nil,aF)end
local T=30
local aq=0
local aj=3
function G.round_drops_no_water_bombs()if not R()then return false end
if not OF.util.asks(OF.gamemodes,"current")then return false end
local mode=OF.gamemodes.current()return mode~=nil and mode.noWaterBombs==true
end
function G.water_bomb_spawner_loop(o)if o==nil or not G.round_drops_no_water_bombs()then return end
local left=o.oWaterBombSpawnerTimeToSpawn
if type(left)~="number"or left<T then
o.oWaterBombSpawnerTimeToSpawn=T
end
end
function G.water_bomb_loop(o)if o==nil or not G.round_drops_no_water_bombs()then return end
local bu=o.oAction
if bu==aq then
obj_mark_for_deletion(o)elseif bu~=aj then
o.oAction=aj
end
end
function G.water_bomb_cannon_loop(o)if o==nil or not G.round_drops_no_water_bombs()then return end
o.oWaterCannonUnkF4=0
if type(o.oWaterCannonUnkF8)~="number"or o.oWaterCannonUnkF8<T then
o.oWaterCannonUnkF8=T
end
end
if type(hook_behavior)=="function"then
if id_bhvWaterBombSpawner~=nil then
hook_behavior(id_bhvWaterBombSpawner,OBJ_LIST_GENACTOR,false,nil,G.water_bomb_spawner_loop)end
if id_bhvWaterBomb~=nil then
hook_behavior(id_bhvWaterBomb,OBJ_LIST_GENACTOR,false,nil,G.water_bomb_loop)end
if id_bhvWaterBombCannon~=nil then
hook_behavior(id_bhvWaterBombCannon,OBJ_LIST_DEFAULT,false,nil,G.water_bomb_cannon_loop)end
end
G.CALM_WIND_GROUPS={"Catch somebody","Hide from them"}G.CALM_WIND_ALSO={assassins=true}G.CALM_WIND_NOT={manhunt=true,hotpotato=true}
function G.calms_the_wind(aH)if type(aH)~="string"then return false end
if G.CALM_WIND_NOT[aH]then return false end
if G.CALM_WIND_ALSO[aH]then return true end
local groups=OF.gamemodes~=nil and OF.gamemodes.GROUPS or nil
if type(groups)~="table"then return false end
for _,group in ipairs(groups)do
for _,name in ipairs(G.CALM_WIND_GROUPS)do
if group.name==name then
for _,key in ipairs(group.keys or{})do
if key==aH then return true end
end
end
end
end
return false
end
function G.round_calms_the_snowman()if not R()then return false end
if not OF.util.asks(OF.gamemodes,"current")then return false end
local mode=OF.gamemodes.current()if mode==nil or not G.calms_the_wind(mode.key)then return false end
return true
end
local aG=100000
function G.snowman_wind_loop(o)if o==nil or type(o.oPosY)~="number"then return end
if G.round_calms_the_snowman()then
o.oHomeY=o.oPosY+aG
elseif type(o.oHomeY)=="number"and o.oHomeY-o.oPosY>aG/2 then
o.oHomeY=o.oPosY
end
end
if type(hook_behavior)=="function"and id_bhvSLSnowmanWind~=nil then
hook_behavior(id_bhvSLSnowmanWind,OBJ_LIST_DEFAULT,false,nil,G.snowman_wind_loop)end
function G.round_refills_enemies()if not R()then return nil end
if not OF.util.asks(OF.gamemodes,"current")then return nil end
local mode=OF.gamemodes.current()if mode==nil then return nil end
local bG=mode.enemiesBack
if type(bG)~="number"or bG<0 then return nil end
return bG
end
G.CASTLE={LEVEL_CASTLE,LEVEL_CASTLE_GROUNDS,LEVEL_CASTLE_COURTYARD}
local aS={}for _,level in ipairs(G.CASTLE)do
if level~=nil then aS[level]=true end
end
function G.in_the_castle(level)return level~=nil and aS[level]==true
end
G.CASTLE_ROAM={inkrelay={roam=false,why="The ring of easels and the show's easel stand on one arena; the round ".."holds every body where it stands."},lostlakitu={roam=false,why="Every place is in the one course the round is played in; the round ".."holds every body at the place."},giltframe={roam=false,why="The easels and the guessers' spots are one attic; the round holds ".."every body where it stands."},plankpanic={roam=false,why="The towers stand in one loft. A player through a door has left the ".."only place a plank can be pulled or a gust sent."},lastspark={roam=false,why="The table stands in the middle of The Plate. A player through a ".."door has left the only place a turn can be taken or a bet placed."},tabletop={roam=false,why="The tables stand on The Plate. A player through a door has left ".."the only place a game can be played or watched."},crookedhand={roam=false,why="The tables stand on The Plate. A player through a door has left ".."the only place a card can be laid or a bet placed."},splitsecond={roam=false,why="The stage is built in one level and rebuilt for every call; a player through a ".."door has left the only place the next call is played."},molepatch={roam=false,why="The arena and its holes are one level. A player through a door has ".."left the only place a mole comes up."},oneflag={roam=false,why="One flag and two bases pinned in one level, Capture the Flag's ".."reason."},skytumble={roam=false,why="The courses float over the void on the mode's own maps; a player elsewhere has no ".."grid, no gates and no orb."},downhill={roam=false,why="One slide in one level, its top and its foot; a rider elsewhere ".."has nothing to come down."},shellrace={roam=false,why="A track is one room: its gates, boxes and grid are read from ".."that level. Spread it over three levels and it stops being a ".."race and becomes a walk between two of them."},wallrush={roam=false,why="The lanes stand over one arena and the round is the belt on ".."them. A player through a door has left the only place the ".."round exists."},booksquirm={roam=false,why="The box is one object standing over one arena and the round is ".."the sixteen cells inside it. Spread it over three levels and ".."there is no box at all."},bank={roam=false,why="The vault is one object in one room and a coin only counts once ".."it is carried home. Five levels of walk-in is five different ".."lengths of the same errand."},bossrush={roam=false,why="Every runner is in their own copy of their own Bowser arena, ".."and the hold already carries the stage's second level. No part ".."of this round is ever in the castle."},shooter={roam=false,why="The round is a fight in one arena, and the arenas are the only ".."courses it is offered on. A shot is a line of sight, so a ".."castle nobody can be seen across is a round nobody can play."},fuserush={roam=false,why="A fight in one arena - Deathmatch's reason: a shot needs the ".."line of sight, and a fuse's blast the same level."},bounty={roam=false,why="A death drops a tag where it fell and the race to it is the ".."round. A tag lying in a room nobody is in is a kill nobody can ".."confirm or deny."},coinrush={roam=false,why="Kept to one place. The rain falls on the level the ".."round is pinned to, so anybody in the courtyard is standing ".."where no coins land."},crown={roam=false,why="The crown is worn in the open and taken with a fist. Given ".."three levels the wearer keeps it by being somewhere else, which ".."is a different game from wearing it the longest."},football={roam=false,why="One pitch in one room; a ball in a level nobody is standing in ".."is never kicked."},turbosoccer={roam=false,why="One field in one level; a car in a level nobody is driving in ".."never meets the ball."},breakthrough={roam=false,why="One field in one level; a car in a level nobody is driving in ".."never meets the ball."},rimrush={roam=false,why="One field in one level; a car in a level nobody is driving in ".."never meets the ball."},shellpuck={roam=false,why="One field in one level; a car in a level nobody is driving in ".."never meets the ball."},dodgeball={roam=false,why="One court in one level, Volleyball's reason."},fastbreak={roam=false,why="One court in one level, Dodgeball's reason."},icehockey={roam=false,why="One rink in one level, Basketball's reason."},tennis={roam=false,why="Four courts in one level; a ball in a level nobody plays it in ".."is never returned."},golf={roam=false,why="One course in one level; a ball in a level nobody plays it in ".."is never holed."},volleyball={roam=false,why="One court in one level, Football's reason."},ctf={roam=false,why="Two bases, both pinned in one level. A flag carried out of the ".."front door is a flag on a walk nobody can cut off."},railhaul={roam=false,why="A cart on its own map's track; a cart in a level nobody ".."stands in is pushed by nobody."},domination={roam=false,why="Three points laid on the room everybody is in. A point in a ".."level nobody is in scores for whoever last wandered past it."},silverfive={roam=false,why="Every player's five are dealt from one course's points; a ".."racer elsewhere could never reach theirs."},wanted={roam=false,why="The wanted player is hunted on one course; a hunter elsewhere ".."could never land the hit."},rabbitchase={roam=false,why="The rabbits hop about one course's points; a chaser elsewhere ".."could never reach one."},bombsort={roam=false,why="The Bob-ombs and both pens are on one floor; a sorter ".."elsewhere could never carry one."},trapline={roam=false,why="The course stands out over one arena's edge; a runner elsewhere ".."could never reach the flag."},tethertower={roam=false,why="The tower and its chains stand over one arena floor; a climber ".."elsewhere is a link nobody can climb with."},noodlebrawl={roam=false,why="The stage floats over one arena; a player elsewhere has no spot on it ".."and nobody to fight."},beaconwar={roam=false,why="The war is the sky map's islands and the void between them; a player ".."elsewhere has no base, no beacon and nobody to throw."},swingback={roam=false,why="The courts float closed over one arena; a player elsewhere has no ".."seat on any of them and no ball to hit."},onoffclimb={roam=false,why="The spiral and its switches stand over one floor; a climber ".."elsewhere could never reach the star."},plunge={roam=false,why="The five shafts stand in the sky of their own map; a faller elsewhere has no ".."shaft to fall and no pool to land in."},skyrally={roam=false,why="The ring course stands in the sky of its own map; a flier elsewhere has no ".."ring to fly through and no goal to reach."},vaultline={roam=false,why="The course stands over the void of its own map; a runner ".."elsewhere could never reach a flag."},lakitu={roam=false,why="The cloud and its Spinies are over one floor; a runner ".."elsewhere could never be reached or reach it."},snd={roam=false,why="Two sites and two spawns in one level; a player elsewhere ".."could neither plant nor stop a plant."},flyguy={roam=false,why="The trampoline and its Fly Guys are on one floor; a bouncer ".."elsewhere could never stomp one."},megarampage={roam=false,why="The giant hunts on one floor; a runner elsewhere could never be ".."flattened and a giant elsewhere could never flatten anybody."},frosttag={roam=false,why="The sides meet on one course; a player in another level could ".."neither be frozen nor thaw anybody."},copsandrobbers={roam=false,why="The cell is one point in one level; a robber on another level ".."could never be caught or free anybody."},rocketarena={roam=false,why="A fight in one arena - Deathmatch's reason: a rocket needs ".."the same line of sight a rifle shot does."},blastgrid={roam=false,why="The field is built in one room and every blast is judged on ".."it. A player in another level is never in a cross."},shellbattle={roam=false,why="The bombs lie at the points of one level and a throw is a ".."flight over that level's ground. Spread it over three levels ".."and nobody can reach anybody to pop a balloon."},assassins={roam=false,why="A ring is dealt to one arena and a hit is close-range; spread ".."over five levels half the ring could never reach its pair."},flood={roam=false,why="The water is a height in one level and there is no water ".."anywhere else in the castle. A player on the grounds is not in ".."the round at all."},lasttile={roam=false,why="The floor is built above one room and taken away tile by tile. ".."There is no floor to lose in the basement."},hexheat={roam=false,why="The board is seven platforms built over one arena and the ".."colour is called to the people standing on them. A player who ".."walked to the courtyard is not late for the call, they are ".."outside the only place the round happens."},glassbridge={roam=false,why="The bridge is built over one arena and the queue waits on it. ".."A player in the courtyard is not late for their turn, they are ".."outside the only place the round happens."},hideseek={roam=true,why="Played as the whole game, the castle or one course. ".."The whole game publishes no place and is never held; the castle ".."is one place of three levels, so a hider may run from the grounds ".."to the basement and a painting into a course puts them back; a ".."course is not in the castle and is held alone."},greendemon={roam=false,why="The 1-UPs chase people through the round's own level. A player ".."in the courtyard is out of reach of every demon, and a round ".."anybody can win by leaving is not a chase."},gungame={roam=false,why="Deathmatch's own reason: every gun on the ladder is only worth ".."anything with somebody in front of it, and a castle nobody can ".."be seen across is a round where nobody climbs."},infected={roam=false,why="Deathmatch's own reason: the hunt is in one level, and a survivor ".."through a door has left the only place the zombies can reach."},oitc={roam=false,why="Deathmatch's own reason: one round in the rifle is only worth ".."anything with somebody in front of it, and a castle nobody can ".."be seen across is a round where the one bullet is never fired."},hotpotato={roam=false,why="The bomb is passed by getting close to somebody. Across three ".."levels there is nobody to pass it to and the fuse decides the ".."round on its own."},koth={roam=false,why="Kept to one place, and it is the clearest case: you ".."cannot contest a hill you cannot find. The circle is drawn on ".."one room and standing in it is the whole mode."},laststanding={roam=false,why="Kept to one place. Three lives and fists means the ".."fight has to happen; five levels of never meeting anybody is a ".."round decided by the clock."},line={roam=false,why="The finish line is pinned where the host stood and the light is ".."judged against it. There is nothing to run to in the ".."courtyard."},drumroll={roam=false,why="One log, one podium and a gap between them, all built in the air ".."over the one arena the round is pinned to. There is nothing to ".."walk to and nothing to find: a player who leaves for the ".."courtyard is not late for the log, they are outside the only ".."place this round exists in."},manhunt={roam=true,why="One runs and everybody else hunts, which is the finding test ".."exactly. A hunt is ground to cover: a runner with one room to ".."use is cornered in the first minute rather than hunted. The ".."second mode with `wholeGame`, so like Hide and Seek there is no ".."hold left here to widen - kept rather than dropped, because a ".."missing row is a decision nobody made."},turncoat={roam=false,why="A body is one synced spawn that never streams again, so a body ".."left upstairs is never laid on a machine that was downstairs; ".."each castle floor is its own map in this round."},spots={roam=false,why="One circle too few, laid on the room when the music stops. A ".."circle in a level you are not in is a circle you have already ".."lost."},sumo={roam=false,why="The ring is the mode and it closes. Everything outside the ring ".."is already out, which makes the rest of the castle a very large ".."way of losing."},knockout={roam=false,why="The stage is the mode and the edge of it is the whole ending. ".."Spread over five levels there is no edge to be knocked off, and ".."a percentage nobody can cash in is a number that counts up for ".."five minutes and decides nothing."},horde={roam=false,why="The horde walks the one place the host scanned, and its ".."windows are in it: a player in another level is out of the ".."game rather than safe."},balloonbrawl={roam=false,why="The floor and its platforms are one level and every chain is ".."on it. A player through a door has left the only place the ".."round exists."},orbfeast={roam=false,why="The field is one square in one level and every pellet and every ".."orb is on it. A player through a door has left the only place ".."the round exists."},coilclash={roam=false,why="The field is one circle in one level and every pellet and every ".."coil is on it. A player through a door has left the only place ".."the round exists."},patchwork={roam=false,why="The quilt is one square in one level and every patch and every ".."line is on it. A player through a door has left the only place ".."the round exists."},teeter={roam=false,why="Every tower stands on its pad in one level and every builder ".."rides a cloud beside one. A player through a door has left the ".."only place the round exists."},swarmblaster={roam=false,why="The swarm is the host's, in one walled yard. A player through ".."a door has left the only place the round exists."},neonwake={roam=false,why="The arena is one ring in one level and every wall of light is ".."in it. A rider through a door has left the only place the ".."round exists."},bumperballs={roam=false,why="The island is one circle in one arena and the sea round it is ".."the ending. There is no shore to cross in the basement, and a ".."round whose only force is two bodies touching needs the bodies ".."in the same arena to have a round at all."},bombxing={roam=false,why="The Bob-ombs walk onto one arena and chase the people on it. A ".."player in another level is never chased, which is not dodging."},blizzard={roam=false,why="The throwers stand round one arena and aim at the people on ".."it. A player in another level is never aimed at, which is not ".."dodging."},bombsaway={roam=false,why="One island under one ship, and the shells fall on the island. ".."A player on the grounds is standing where nothing is ever going ".."to land, which is not a safer place in this round - it is being ".."outside it while the clock pays everybody who stayed."},deflect={roam=false,why="The flame is sent from the middle of one arena and chases ".."whoever it picks across that floor. A target who could walk ".."through a door would be a target it cannot reach."},chompfever={roam=false,why="The platform is laid over one arena and the Chomps are loose on ".."that platform. A hazard that cannot follow anybody through a ".."door is a hazard the courtyard beats, and the round is nothing ".."but the hazard."},lavaleave={roam=false,why="The plateau is one rock in one arena and the fireballs split on ".."it. Spread over three levels the round becomes a walk away from ".."the only thing in it, and the rock narrows for whoever stayed ".."on it."},hotrope={roam=false,why="One rope over one floor in one arena, and the rope is the ".."whole round. A player on the grounds is standing where nothing ".."will ever turn, which is not a safer place in this round - it ".."is being outside it while the clock pays everybody who stayed ".."under the rope."},blast={roam=false,why="Nothing in this round is a place: the row of detonators is a ".."HUD and the turn order is a number on the wire. The row is ".."false rather than absent because roaming would not widen the ".."round, it would only scatter the lobby that is watching it - ".."and the four arenas this mode is offered on are one place by ".."his own instruction."},camohunt={roam=false,why="Hide and Seek's one-course hunt, as Prop Hunt plays it: a block ".."is painted into one level's walls, and in another level its ".."paint matches nothing and no seeker can look for it."},prophunt={roam=false,why="The furniture is one course's furniture and the hiders are ".."dressed as it. A prop standing in a level with none of the ".."furniture it came from is the one thing a prop must never be - ".."the only crate in sight - and the seekers have one course to ".."walk rather than a castle to sweep."},hideballoon={roam=false,why="Every balloon is hidden and hunted on the one course the ".."round picked; a player who left it for the grounds would be ".."looking in a level with no balloons in it."},sardines={roam=false,why="The whole castle already, the same as Hide and Seek: ".."`wholeGame` publishes no place, so there is no hold here to ".."widen."},skyaces={roam=false,why="The dogfight is one sky over one level, and every plane hunts ".."the others in it: a pilot who flew through a door into another ".."level is out of the fight rather than hiding."},}
function G.roams_the_castle(bg)if type(bg)~="string"then return false end
local row=G.CASTLE_ROAM[bg]return row~=nil and row.roam==true
end
function G.castle_also(bI,level,bj)
local list={}for _,other in ipairs(bj or{})do table.insert(list,other)end
if not G.roams_the_castle(bI)then return list end
if not G.in_the_castle(level)then return list end
for _,other in ipairs(G.CASTLE)do
if other~=level then table.insert(list,other)end
end
return list
end
function G.report()return R()or aB()end
