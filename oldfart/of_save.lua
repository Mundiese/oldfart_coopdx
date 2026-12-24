OF=OF or{}
OF.save=OF.save or{}
local save=OF.save
save.PACKET="save"
local function J()
local cv=get_current_save_file_num()if cv==nil or cv<1 then return 0 end
return cv-1
end
save.FLAGS={{key="wingcap",name="Wing Cap switch",flag=SAVE_FLAG_HAVE_WING_CAP,blurb="the red switch has been pressed, so wing cap boxes work"},{key="metalcap",name="Metal Cap switch",flag=SAVE_FLAG_HAVE_METAL_CAP,blurb="the green switch has been pressed, so metal cap boxes work"},{key="vanishcap",name="Vanish Cap switch",flag=SAVE_FLAG_HAVE_VANISH_CAP,blurb="the blue switch has been pressed, so vanish cap boxes work"},{key="key1",name="Basement key",flag=SAVE_FLAG_HAVE_KEY_1,blurb="the key Bowser drops in the Dark World"},{key="key2",name="Upstairs key",flag=SAVE_FLAG_HAVE_KEY_2,blurb="the key Bowser drops in the Fire Sea"},{key="basement",name="Basement door",flag=SAVE_FLAG_UNLOCKED_BASEMENT_DOOR,blurb="the door down to the basement stands unlocked"},{key="upstairs",name="Upstairs door",flag=SAVE_FLAG_UNLOCKED_UPSTAIRS_DOOR,blurb="the door up to the second floor stands unlocked"},{key="door50",name="50 star door",flag=SAVE_FLAG_UNLOCKED_50_STAR_DOOR,blurb="the door on the third floor stands unlocked"},{key="pss",name="Secret Slide door",flag=SAVE_FLAG_UNLOCKED_PSS_DOOR,blurb="the way into Princess's Secret Slide stands open"},{key="wf",name="Whomp's door",flag=SAVE_FLAG_UNLOCKED_WF_DOOR,blurb="the star door in front of Whomp's Fortress stands open"},{key="ccm",name="Cool Cool door",flag=SAVE_FLAG_UNLOCKED_CCM_DOOR,blurb="the star door in front of Cool, Cool Mountain stands open"},{key="jrb",name="Jolly Roger door",flag=SAVE_FLAG_UNLOCKED_JRB_DOOR,blurb="the star door in front of Jolly Roger Bay stands open"},{key="bitdw",name="Dark World door",flag=SAVE_FLAG_UNLOCKED_BITDW_DOOR,blurb="the star door to Bowser in the Dark World stands open"},{key="bitfs",name="Fire Sea door",flag=SAVE_FLAG_UNLOCKED_BITFS_DOOR,blurb="the star door to Bowser in the Fire Sea stands open"},{key="moat",name="Moat drained",flag=SAVE_FLAG_MOAT_DRAINED,blurb="the water is out of the castle moat - reload the area to see it"},{key="ddd",name="DDD moved back",flag=SAVE_FLAG_DDD_MOVED_BACK,blurb="the sub is gone from Dire, Dire Docks - reload the area to see it"},}save.CAP_FLAGS={SAVE_FLAG_HAVE_WING_CAP,SAVE_FLAG_HAVE_METAL_CAP,SAVE_FLAG_HAVE_VANISH_CAP}save.GEOMETRY_FLAGS={SAVE_FLAG_MOAT_DRAINED,SAVE_FLAG_DDD_MOVED_BACK,}save.DOOR_FLAGS={SAVE_FLAG_UNLOCKED_BASEMENT_DOOR,SAVE_FLAG_UNLOCKED_UPSTAIRS_DOOR,SAVE_FLAG_UNLOCKED_50_STAR_DOOR,SAVE_FLAG_UNLOCKED_PSS_DOOR,SAVE_FLAG_UNLOCKED_WF_DOOR,SAVE_FLAG_UNLOCKED_CCM_DOOR,SAVE_FLAG_UNLOCKED_JRB_DOOR,SAVE_FLAG_UNLOCKED_BITDW_DOOR,SAVE_FLAG_UNLOCKED_BITFS_DOOR,}
function save.find_flag(key)for _,entry in ipairs(save.FLAGS)do
if entry.key==key then return entry end
end
return nil
end
function save.has_flag(cN)return OF.util.has_flag(save_file_get_flags(),cN)end
local ae=0
local b2=false
local function ab()if ae>0 then
b2=true
return false
end
set_save_file_modified(true)save_file_do_save(J(),1)if save.sync_room~=nil then save.sync_room()end
return true
end
local function O()ae=ae+1
end
local function T()if ae>0 then ae=ae-1 end
if ae>0 then return false end
if not b2 then return false end
b2=false
return ab()end
function save.write_depth()return ae
end
local ak=nil
local function G(what,was,now)if not OF.util.asks(OF.ledger,"record")then return false end
OF.ledger.record(what,was,now,ak)return true
end
local function bi(cO)for _,entry in ipairs(save.FLAGS)do
if entry.flag==cO then return entry.name end
end
return nil
end
local function ad(list)
local on=0
for _,cP in ipairs(list)do
if save.has_flag(cP)then on=on+1 end
end
return on
end
function save.reload_level()
local np=gNetworkPlayers[0]if np==nil then return false end
local area=np.currAreaIndex
local aP=false
if area~=1 and OF.util.asks(OF.net,"entrance_into_here")and not OF.net.entrance_into_here(np.currLevelNum,area)then
area=1
aP=true
end
if not OF.net.warp_local(np.currLevelNum,area,np.currActNum,nil,"This map has no entrance, so it cannot be loaded again.")then
return false
end
if aP and OF.util.asks(OF.notify,"show")then
OF.notify.show("No entrance here, so the map reloads from its start.","info",6)end
return true
end
function save.can_edit()if not OF.util.is_host()then
return false,"The lobby plays on the host's save file - only the host can change it."end
if OF.util.asks(OF.split,"on")and OF.split.on()then
return false,"The Star count rule is holding the save file still -".." set it back to shared to edit."end
return true
end
function save.page_can_edit()if OF.util.is_host()then return save.menu_can_edit()end
if OF.perms.can("save_edit")then return true end
return save.menu_can_edit()end
save.ASK_ACTION="saveedit"
local bQ="|"
local function aY(text)return text=="true"end
save.ASKS={undo=function()return save.undo()end,apply=function(a,b)return save.apply(a,b~=""and b or nil)end,toggle_flag=function(a)return save.toggle_flag(tonumber(a))end,set_all_stars=function(a)return save.set_all_stars(aY(a))end,toggle_star=function(a,b)return save.toggle_star(tonumber(a),tonumber(b))end,toggle_bonus_star=function(a,b)return save.toggle_bonus_star(a,tonumber(b))end,set_every_star=function(a)return save.set_every_star(aY(a))end,set_vanilla_stars=function(a)return save.set_vanilla_stars(aY(a))end,set_all_bonus=function(a)return save.set_all_bonus(aY(a))end,}
function save.ask(op,a,b)if save.ASKS[op]==nil then return false,"No such edit."end
if not OF.perms.can("save_edit")then
return false,"Your rank cannot do that.","save_edit"end
if not OF.util.asks(OF.net,"host_does")then
return false,"No host to ask yet - try again in a second."end
return OF.net.host_does(save.ASK_ACTION,nil,nil,table.concat({op,tostring(a==nil and""or a),tostring(b==nil and""or b)},bQ))end
function save.run_ask(text)if not OF.util.is_host()then return false end
local op,a,b=string.match(tostring(text or""),"^([%w_]+)|([^|]*)|([^|]*)$")
local run=op~=nil and save.ASKS[op]or nil
if run==nil then return false,"No such edit."end
return run(a,b)end
function save.menu_can_edit()
local cg,why=save.can_edit()if not cg then return false,why end
if OF.groups.busy()then
return false,"A round or a run is playing on this save - try again after it."end
return true
end
save.before=nil
local aj=0
function save.reading()
local index=J()
local bG={file=index,stars=save.star_count(),castle=save_file_get_star_flags(index,-1),courses={},cannons={},flags={}}for bR=COURSE_MIN,COURSE_MAX do
local al=bR-1
bG.courses[al]=save_file_get_star_flags(index,al)bG.cannons[al]=OF.util.optional("save_file_is_cannon_unlocked",0,index,al)~=0
end
for _,entry in ipairs(save.FLAGS)do
bG.flags[entry.key]=save.has_flag(entry.flag)end
return bG
end
function save.snapshot()
local cw=save.reading()save.before=cw
return cw
end
local function am()aj=aj+1
if aj==1 then save.snapshot()end
end
local function aB()if aj>0 then aj=aj-1 end
end
function save.undo_stars()if save.before==nil then return nil end
return save.before.stars
end
function save.can_undo()if save.before==nil then
return false,"There is nothing to put back."end
local ch,why=save.menu_can_edit()if not ch then return false,why end
if save.before.file~=J()then
return false,"That was a different save file - this one never changed."end
return true
end
function save.set_flag(bb,value)
local ci,why=save.menu_can_edit()if not ci then return false,why end
if bi(bb)==nil then return false,"No such edit."end
if value then
save_file_set_flags(bb)else
save_file_clear_flags(bb)end
ab()save.note_door_box(bb,value)
local name=bi(bb)if name~=nil then
if value then
G(OF.lang.fill("Set @ on",name),
OF.lang.t("off"),OF.lang.t("on"))else
G(OF.lang.fill("Set @ off",name),
OF.lang.t("on"),OF.lang.t("off"))end
end
for _,b3 in ipairs(save.GEOMETRY_FLAGS)do
if bb==b3 then
OF.notify.show("Reload the area to see that change","info",5)return true
end
end
return true
end
function save.triple_jump_on()
local m=gMarioStates[0]return m~=nil and(tonumber(m.specialTripleJump)or 0)~=0 and m.specialTripleJump~=false
end
function save.set_triple_jump(on)
local m=gMarioStates[0]if m==nil then return false end
if not OF.perms.can("save_edit")then
return false,"Your rank cannot do that.","save_edit"end
OF.powerups.set_triple_byte(m,on and 1 or 0)
OF.notify.show(on and"Yoshi's triple jump: yours"or"Yoshi's triple jump: locked","info",3)return true
end
function save.toggle_flag(b4)if not OF.util.is_host()then return save.ask("toggle_flag",b4)end
return save.set_flag(b4,not save.has_flag(b4))end
local function a9(o)if o==nil then return nil,nil end
local params=tonumber(o.oBehParams)if params==nil then return nil,nil end
if params<0 then params=params+0x100000000 end
return math.floor(params/0x1000000)%0x100,params
end
local function bj(o,need)if need==1 then
if(tonumber(o.oPosY)or 0)>500.0 then
return SAVE_FLAG_UNLOCKED_PSS_DOOR
end
return SAVE_FLAG_UNLOCKED_WF_DOOR
elseif need==3 then
if(tonumber(o.oPosX)or 0)<0.0 then
return SAVE_FLAG_UNLOCKED_CCM_DOOR
end
return SAVE_FLAG_UNLOCKED_JRB_DOOR
elseif need==8 then
return SAVE_FLAG_UNLOCKED_BITDW_DOOR
elseif need==30 then
return SAVE_FLAG_UNLOCKED_BITFS_DOOR
elseif need==50 then
return SAVE_FLAG_UNLOCKED_50_STAR_DOOR
end
return nil
end
local bu=nil
local function bw()
local cQ=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if cQ==nil then return nil,nil end
return cQ.currLevelNum,cQ.currAreaIndex
end
local function aq()
local one=bu
bu=nil
if one==nil or one.obj==nil then return false end
local level,area=bw()if one.level~=level or one.area~=area then return false end
if one.obj.oBehParams==nil then return false end
one.obj.oBehParams=one.params
return true
end
function save.drop_held_door()bu=nil
end
function save.door_flag_of(o)
local need=a9(o)if need==nil or need<=0 then return nil end
return bj(o,need)end
save.DOOR_OWED_KEY="ofDoorOwed"
local aG=0
local aM={}
local function aQ()
local text=gGlobalSyncTable~=nil and gGlobalSyncTable[save.DOOR_OWED_KEY]or nil
local out={}if type(text)~="string"then return out end
for cR,serial in string.gmatch(text,"(%d+):(%d+)")do
out[tonumber(cR)]=tonumber(serial)end
return out
end
local function aR(list)
local parts={}for cS,serial in pairs(list)do
parts[#parts+1]=string.format("%.0f:%.0f",cS,serial)end
table.sort(parts)
local text=table.concat(parts,";")if text==""then text=nil end
if OF.util.asks(OF.util,"publish")then return OF.util.publish(save.DOOR_OWED_KEY,text)end
return false
end
local aC={}do
local list={SAVE_FLAG_UNLOCKED_PSS_DOOR,SAVE_FLAG_UNLOCKED_WF_DOOR,SAVE_FLAG_UNLOCKED_CCM_DOOR,SAVE_FLAG_UNLOCKED_JRB_DOOR,SAVE_FLAG_UNLOCKED_BITDW_DOOR,SAVE_FLAG_UNLOCKED_BITFS_DOOR,SAVE_FLAG_UNLOCKED_50_STAR_DOOR,}for i=1,7 do
if list[i]~=nil then aC[list[i]]=true end
end
end
local aS={}do
local list={ACT_ENTERING_STAR_DOOR,ACT_PUSHING_DOOR,ACT_PULLING_DOOR}for i=1,3 do
if list[i]~=nil then aS[list[i]]=true end
end
end
function save.note_door_box(bd,value)if bd==nil or not aC[bd]then return false end
if not OF.util.is_host()then return false end
local list=aQ()if value then
aG=math.max(aG,list[bd]or 0)%999999+1
list[bd]=aG
aR(list)return true
end
if list[bd]~=nil then
list[bd]=nil
aR(list)end
return false
end
function save.owes_ceremony(b5)if b5==nil then return false end
local serial=aQ()[b5]return serial~=nil and aM[b5]~=serial
end
local function bx(cx)aM[cx]=aQ()[cx]end
hook_event(HOOK_ALLOW_INTERACT,function(m,bS,bz)aq()if bz~=INTERACT_DOOR then return end
if m==nil or m.playerIndex~=0 then return end
if bS==nil then return end
local need,params=a9(bS)if need==nil or need<=0 then return end
local b6=bj(bS,need)if b6==nil or not save.has_flag(b6)then return end
local level,area=bw()bu={obj=bS,params=params,flag=b6,level=level,area=area}bS.oBehParams=params-need*0x1000000
end)hook_event(HOOK_ON_INTERACT,function(m,c0,cy,bH)
local one=bu
aq()if one==nil or one.flag==nil then return end
if bH~=true then return end
if m==nil or m.playerIndex~=0 then return end
if not save.owes_ceremony(one.flag)then return end
if not aS[m.action]then return end
bx(one.flag)set_mario_action(m,ACT_UNLOCKING_STAR_DOOR,m.actionArg or 0)end)hook_event(HOOK_ON_LEVEL_INIT,save.drop_held_door)
function save.set_flags(list,value)
local cj,why=save.can_edit()if not cj then return false,why end
am()O()for _,b7 in ipairs(list)do
if value then save_file_set_flags(b7)else save_file_clear_flags(b7)end
if not value then save.note_door_box(b7,false)end
end
ab()T()aB()return true
end
local bI={[COURSE_BITDW]=0x01,[COURSE_BITFS]=0x01,[COURSE_BITS]=0x01,[COURSE_PSS]=0x03,[COURSE_COTMC]=0x01,[COURSE_TOTWC]=0x01,[COURSE_VCUTM]=0x01,[COURSE_WMOTR]=0x01,[COURSE_SA]=0x01,[COURSE_CAKE_END]=0x00,}
local P=0x1F
local N=0x7F
local function U(ag)
local rh=OF.romhack
if rh~=nil and type(rh.star_mask)=="function"and type(ag)=="number"and ag>=1 and ag<=15 then
local level=OF.util.optional("get_level_num_from_course_num",nil,ag)if type(level)=="number"and not rh.vanilla(level)and rh.engine_vanilla~=nil
and not rh.engine_vanilla(level)then
local bT=rh.star_mask(ag)if bT~=nil then return bT end
end
end
local cz=bI[ag]if cz~=nil then return cz end
return N
end
save.course_mask=U
save.CASTLE_SECRET_MASK=P
function save.refresh_star_count()
local total=save_file_get_total_star_count(J(),COURSE_MIN-1,COURSE_MAX-1)for i=0,MAX_PLAYERS-1 do
if gMarioStates[i]~=nil then gMarioStates[i].numStars=total end
end
if gHudDisplay~=nil then gHudDisplay.stars=total end
return total
end
function save.erase_current()if save_file_erase==nil or gCurrSaveFileNum==nil then return false end
save_file_erase(gCurrSaveFileNum-1)return true
end
function save.set_all_stars(value)if not OF.util.is_host()then return save.ask("set_all_stars",value==true)end
local ck,why=save.menu_can_edit()if not ck then return false,why end
am()O()
local index=J()
local had=save.star_count()for bk=COURSE_MIN,COURSE_MAX do
local a0=bk-1
if value then
local cA=U(bk)if cA>0 then save_file_set_star_flags(index,a0,cA)end
else
save_file_remove_star_flags(index,a0,N)end
end
if value then
save_file_set_star_flags(index,-1,P)else
save_file_remove_star_flags(index,-1,N)end
if not value then
save.set_flags(save.DOOR_FLAGS,false)save.set_flags(save.CAP_FLAGS,false)save_file_clear_flags(SAVE_FLAG_HAVE_KEY_1)save_file_clear_flags(SAVE_FLAG_HAVE_KEY_2)else
save.set_flags(save.DOOR_FLAGS,true)save.set_flags(save.CAP_FLAGS,true)save_file_set_flags(SAVE_FLAG_HAVE_KEY_1)save_file_set_flags(SAVE_FLAG_HAVE_KEY_2)end
ab()save.refresh_star_count()T()aB()if value then
G(OF.lang.t("Gave every star, both keys, all caps and every door"),
OF.lang.fill("@ stars",had),OF.lang.fill("@ stars",save.star_count()))else
G(OF.lang.t("Wiped the save - stars, keys, caps and doors"),
OF.lang.fill("@ stars",had),OF.lang.fill("@ stars",save.star_count()))end
return true
end
function save.star_bit(X,ah)if type(ah)~="number"or ah<0 or ah>6
or math.floor(ah)~=ah then
return nil
end
if type(X)~="number"or math.floor(X)~=X then return nil end
if X~=-1 and(X<COURSE_MIN or X>COURSE_MAX)then return nil end
local bit=2^ah
local cT=X==-1 and P or U(X)if not OF.util.has_flag(cT,bit)then return nil end
return bit
end
function save.star_on(aT,bU)
local bit=save.star_bit(aT,bU)if bit==nil then return false end
local bD=aT==-1 and-1 or(aT-1)
local flags=save_file_get_star_flags(J(),bD)or 0
return OF.util.has_flag(flags,bit)end
function save.set_star(av,bl,value)
local cl,why=save.menu_can_edit()if not cl then return false,why end
local bit=save.star_bit(av,bl)if bit==nil then
return false,OF.lang.t("That course has no such star.")end
local a1=av==-1 and-1 or(av-1)
local had=save.star_count()O()if value then
save_file_set_star_flags(J(),a1,bit)else
save_file_remove_star_flags(J(),a1,bit)end
ab()save.refresh_star_count()T()
local where=av==-1 and OF.lang.t("the castle")or OF.util.course_name(av)G(OF.lang.fill(value and"Gave star @ of @"or"Took back star @ of @",bl+1,where),
OF.lang.fill("@ stars",had),OF.lang.fill("@ stars",save.star_count()))return true
end
function save.toggle_star(aU,aV)if not OF.util.is_host()then return save.ask("toggle_star",aU,aV)end
return save.set_star(aU,aV,not save.star_on(aU,aV))end
function save.course_stars(bn,total)
local on=0
for i=0,6 do
if save.star_bit(bn,i)~=nil and save.star_on(bn,i)then
on=on+1
end
end
return on,total
end
function save.star_total()if OF.util.asks(OF.ledger,"star_total")then return OF.ledger.star_total()end
return 120
end
function save.star_count()return save_file_get_total_star_count(J(),COURSE_MIN-1,COURSE_MAX-1)end
local az=0x80
save.MIRROR="savedown"
local aw=nil
local function bA()aw={}end
local function bJ(cB)save_file_clear_flags(cB)if aw~=nil then aw[cB]=true end
end
local function bK()
local cJ=aw
aw=nil
if cJ==nil then return false end
local word=0
for cU in pairs(cJ)do word=word+cU end
if word==0 then return false end
if not OF.util.is_host()then return false end
return OF.util.tell_all({ofp=save.MIRROR,off=word})end
save.SYNC="savesync"
function save.sync_room()if not OF.util.is_host()then return false end
local bV=save.world_pack(save.reading())if bV==nil then return false end
return OF.util.tell_all({ofp=save.SYNC,s=bV})end
local function bo(have,want)
local add,b8=0,0
for bit=0,6 do
local b=2^bit
local h,w=OF.util.has_flag(have,b),OF.util.has_flag(want,b)if w and not h then add=add+b end
if h and not w then b8=b8+b end
end
return math.floor(add),math.floor(b8)end
function save.match_host(a6)if type(a6)~="table"or a6.courses==nil then return 0 end
local index=J()if a6.file~=nil and a6.file~=index then return 0 end
local moved=0
for bW=COURSE_MIN,COURSE_MAX do
local ao=bW-1
local add,cC=bo(save_file_get_star_flags(index,ao)or 0,a6.courses[ao]or 0)if add>0 then save_file_set_star_flags(index,ao,add)moved=moved+1 end
if cC>0 then save_file_remove_star_flags(index,ao,cC)moved=moved+1 end
end
local add,cD=bo(save_file_get_star_flags(index,-1)or 0,a6.castle or 0)if add>0 then save_file_set_star_flags(index,-1,add)moved=moved+1 end
if cD>0 then save_file_remove_star_flags(index,-1,cD)moved=moved+1 end
for _,entry in ipairs(save.FLAGS)do
local want=a6.flags[entry.key]==true
if want~=save.has_flag(entry.flag)then
if want then save_file_set_flags(entry.flag)else save_file_clear_flags(entry.flag)end
moved=moved+1
end
end
save.refresh_star_count()return moved
end
local function bX(data)if data==nil then return end
if data.ofp==save.SYNC then
if not OF.util.from_host(data)then return end
save.match_host(save.world_unpack(data.s))return
end
if data.ofp~=save.MIRROR then return end
if not OF.util.from_host(data)then return end
local word=tonumber(data.off)if word==nil or word<=0 then return end
for _,entry in ipairs(save.FLAGS)do
if OF.util.has_flag(word,entry.flag)then
save_file_clear_flags(entry.flag)end
end
end
hook_event(HOOK_ON_PACKET_RECEIVE,bX)
local function aH(a7)
local index=a7.file
for bY=COURSE_MIN,COURSE_MAX do
local aa=bY-1
local cE=a7.courses[aa]or 0
save_file_remove_star_flags(index,aa,N)if cE>0 then save_file_set_star_flags(index,aa,cE)end
if a7.cannons~=nil then
save_file_remove_star_flags(index,aa,az)if a7.cannons[aa]then
save_file_set_star_flags(index,aa,az)end
end
end
save_file_remove_star_flags(index,-1,N)if a7.castle>0 then save_file_set_star_flags(index,-1,a7.castle)end
for _,entry in ipairs(save.FLAGS)do
if a7.flags[entry.key]then
save_file_set_flags(entry.flag)else
bJ(entry.flag)save.note_door_box(entry.flag,false)end
end
end
function save.undo()if not OF.util.is_host()then return save.ask("undo")end
local ok,why=save.can_undo()if not ok then return false,why end
local cV=save.before
local had=save.star_count()aH(cV)save.before=nil
ab()save.refresh_star_count()G(OF.lang.t("Put the save back to how it was"),
OF.lang.fill("@ stars",had),OF.lang.fill("@ stars",save.star_count()))return true
end
local function bt(index)
local bL={file=index,stars=0,castle=0,courses={},cannons={},flags={}}for bp=COURSE_MIN,COURSE_MAX do
bL.courses[bp-1]=0
bL.cannons[bp-1]=false
end
for _,entry in ipairs(save.FLAGS)do
bL.flags[entry.key]=false
end
return bL
end
local function R(run)
local cm=save.before
bA()run()bK()ab()save.refresh_star_count()save.before=cm
end
function save.world_take()
local cn,why=save.can_edit()if not cn then return nil,why end
local bM=save.reading()bM.borrow="fresh"
local had=bM.stars
O()R(function()aH(bt(bM.file))end)T()
local b9=ak
ak=OF.lang.t("a star-count run starting the castle fresh")G(OF.lang.t("Locked the castle for a run"),
OF.lang.fill("@ stars",had),OF.lang.fill("@ stars",save.star_count()))ak=b9
return bM
end
local bE={0x01,0x02,0x04,0x08,0x10,0x20,0x40}
local function ba(was,cW)
local out=math.floor(tonumber(was)or 0)for _,bit in ipairs(bE)do
if OF.util.has_flag(cW,bit)and not OF.util.has_flag(out,bit)then
out=out+bit
end
end
return out
end
local aZ={moat=true}
local function bB(bC)
local open={file=bC.file,stars=bC.stars,castle=ba(bC.castle,P),courses={},cannons={},flags={}}for bq=COURSE_MIN,COURSE_MAX do
local aD=bq-1
open.courses[aD]=ba(bC.courses[aD],U(bq))open.cannons[aD]=true
end
for _,entry in ipairs(save.FLAGS)do
if aZ[entry.key]then
open.flags[entry.key]=bC.flags[entry.key]==true
else
open.flags[entry.key]=true
end
end
return open
end
function save.world_open()
local co,why=save.can_edit()if not co then return nil,why end
local bN=save.reading()bN.borrow="open"
local had=bN.stars
O()R(function()aH(bB(bN))end)T()return bN
end
function save.world_give_back(a8)if type(a8)~="table"or a8.courses==nil or a8.flags==nil then
return false,"There is nothing to put back."end
local cp,why=save.can_edit()if not cp then return false,why end
if a8.file~=J()then
return false,"That was a different save file - this one never changed."end
local had=save.star_count()O()R(function()aH(a8)end)T()
local ca=ak
if a8.borrow=="stranded"then
ak=OF.lang.t("a round that never finished")G(OF.lang.t("Put the castle back after a round that did not end"),
OF.lang.fill("@ stars",had),
OF.lang.fill("@ stars",save.star_count()))elseif a8.borrow~="open"then
ak=OF.lang.t("a star-count run ending")G(OF.lang.t("Gave the castle back after a run"),
OF.lang.fill("@ stars",had),
OF.lang.fill("@ stars",save.star_count()))end
ak=ca
return true
end
local cY="0123456789abcdef"
local function aI(value,digits)
local n=math.floor(tonumber(value)or 0)if n<0 then n=0 end
local out=""for _=1,digits do
local cf=n%16
out=string.sub(cY,cf+1,cf+1)..out
n=math.floor(n/16)end
return out
end
function save.world_pack(aJ)if type(aJ)~="table"or aJ.courses==nil or aJ.flags==nil then
return nil
end
local word=0
for _,entry in ipairs(save.FLAGS)do
if aJ.flags[entry.key]then word=word+entry.flag end
end
local bytes={}for bZ=COURSE_MIN,COURSE_MAX do
local a2=bZ-1
local byte=(math.floor(tonumber(aJ.courses[a2])or 0))%0x80
if aJ.cannons~=nil and aJ.cannons[a2]then
byte=byte+az
end
table.insert(bytes,aI(byte,2))end
return"1:"..tostring(math.floor(tonumber(aJ.file)or 0))..":"..aI(word,8)..":"..aI((math.floor(tonumber(aJ.castle)or 0))%0x80,2)..":"..table.concat(bytes)end
function save.world_unpack(text)if type(text)~="string"then return nil end
local version,index,word,castle,bytes=string.match(text,"^(%d+):(%d+):(%x+):(%x+):(%x+)$")if version~="1"then return nil end
local courses=COURSE_MAX-COURSE_MIN+1
if#bytes~=courses*2 then return nil end
local aE={file=tonumber(index),stars=0,castle=tonumber(castle,16),courses={},cannons={},flags={}}word=tonumber(word,16)for aW=COURSE_MIN,COURSE_MAX do
local at=(aW-COURSE_MIN)*2+1
local byte=tonumber(string.sub(bytes,at,at+1),16)aE.courses[aW-1]=byte%0x80
aE.cannons[aW-1]=byte>=az
end
for _,entry in ipairs(save.FLAGS)do
aE.flags[entry.key]=OF.util.has_flag(word,entry.flag)end
for b_=COURSE_MIN,COURSE_MAX do
for bit=0,6 do
if OF.util.has_flag(aE.courses[b_-1],2^bit)then
aE.stars=aE.stars+1
end
end
end
for bit=0,6 do
if OF.util.has_flag(aE.castle,2^bit)then
aE.stars=aE.stars+1
end
end
return aE
end
function save.apply(ax,value)if not OF.util.is_host()then return save.ask("apply",ax,value)end
local cq,why=save.menu_can_edit()if not cq then return false,why end
if ax=="flag"then
local entry=save.find_flag(value)if entry==nil then return false end
return save.toggle_flag(entry.flag)elseif ax=="allstars"then
save.set_all_stars(true)elseif ax=="nostars"then
save.set_all_stars(false)elseif ax=="allcaps"then
local had=ad(save.CAP_FLAGS)save.set_flags(save.CAP_FLAGS,true)G(OF.lang.t("Gave all three caps"),
OF.lang.fill("@ of 3 caps",had),
OF.lang.fill("@ of 3 caps",ad(save.CAP_FLAGS)))elseif ax=="nocaps"then
local had=ad(save.CAP_FLAGS)save.set_flags(save.CAP_FLAGS,false)G(OF.lang.t("Took all three caps"),
OF.lang.fill("@ of 3 caps",had),
OF.lang.fill("@ of 3 caps",ad(save.CAP_FLAGS)))elseif ax=="alldoors"then
local had=ad(save.DOOR_FLAGS)O()save.set_flags(save.DOOR_FLAGS,true)save_file_set_flags(SAVE_FLAG_HAVE_KEY_1)save_file_set_flags(SAVE_FLAG_HAVE_KEY_2)ab()T()G(OF.lang.t("Unlocked every door and gave both keys"),
OF.lang.fill("@ of 9 doors",had),
OF.lang.fill("@ of 9 doors",ad(save.DOOR_FLAGS)))elseif ax=="nodoors"then
local had=ad(save.DOOR_FLAGS)O()save.set_flags(save.DOOR_FLAGS,false)save_file_clear_flags(SAVE_FLAG_HAVE_KEY_1)save_file_clear_flags(SAVE_FLAG_HAVE_KEY_2)ab()T()G(OF.lang.t("Locked every door and took both keys"),
OF.lang.fill("@ of 9 doors",had),
OF.lang.fill("@ of 9 doors",ad(save.DOOR_FLAGS)))else
return false
end
return true
end
function save.broadcast(b0,value)if not OF.perms.can("save_edit")then
return false,"Your rank cannot do that.","save_edit"end
if not OF.util.is_host()then
return false,"Only the host can edit save files."end
local had=save.star_count()ak=OF.lang.t("a race starting the lobby from scratch")
local ok,why=save.apply(b0,value)ak=nil
if ok and b0=="nostars"and had>0 then
OF.notify.show("The save is at zero - Fun, Save file editor puts @ stars back.","warn",8,had)end
return ok,why
end
function save.send_to(a3,cF,value)if not OF.perms.can("save_edit")then
return false,"Your rank cannot do that.","save_edit"end
if a3==network_global_index_from_local(0)then
return save.apply(cF,value)end
if not OF.util.is_host()then
return false,"Only the host can edit somebody else's save file."end
if OF.util.local_from_global(a3)==nil then
return false,"That player has left."end
return false,"There is one save file in a lobby and it is the host's - editing it changes it for everybody."end
local function a_(data)if data==nil then return end
if data.ofp~=save.PACKET then return end
if not OF.util.from_host(data)then return end
if not OF.settings.allowSaveEdits then return end
if not save.menu_can_edit()then return end
save.apply(data.act,data.val)
OF.notify.show("The host changed your save file","warn",5)end
hook_event(HOOK_ON_PACKET_RECEIVE,a_)
local aK=nil
function save.bonus_world()return aK
end
function save.pick_bonus_world(key)aK=key
return true
end
function save.bonus_worlds()if not OF.util.asks(OF.pause,"worlds")then return{}end
local out={}for _,world in ipairs(OF.pause.worlds())do
local place=OF.util.asks(OF.venues,"place_of")and OF.venues.place_of(world.key)or nil
out[#out+1]={key=world.key,number=world.number,name=(place~=nil and place.name)or world.key}end
return out
end
function save.bonus_ids(key)
local out={}
local layout=OF.venues~=nil and OF.venues.LAYOUTS~=nil and OF.venues.LAYOUTS[key]or nil
if layout==nil then return out end
for id=1,#(type(layout.stars)=="table"and layout.stars or{})do out[#out+1]=id end
if OF.util.asks(OF.venues,"coin_star")and OF.venues.coin_star(key)then
out[#out+1]=OF.venues.COIN_STAR_ID
end
if OF.util.asks(OF.venues,"red_star")and OF.venues.red_star(key)then
out[#out+1]=OF.venues.RED_STAR_ID
end
return out
end
function save.bonus_number(key,id)for i,other in ipairs(save.bonus_ids(key))do
if other==id then return i end
end
return id
end
function save.bonus_name(key,id)if OF.util.asks(OF.venues,"star_name")then return OF.venues.star_name(key,id)end
return OF.lang.fill("Star @",tostring(id))end
function save.bonus_on(key,id)return OF.util.asks(OF.venues,"bonus_taken")and OF.venues.bonus_taken(key,id)or false
end
function save.bonus_stars(key)
local on,cK=0,save.bonus_ids(key)for _,id in ipairs(cK)do
if save.bonus_on(key,id)then on=on+1 end
end
return on,#cK
end
function save.bonus_total()
local on,all=0,0
for _,world in ipairs(save.bonus_worlds())do
local got,have=save.bonus_stars(world.key)on,all=on+got,all+have
end
return on,all
end
local function bO(key)return math.floor(tonumber(OF.util.stored("bonus_"..key,"0"))or 0)end
local function a4(key,cX)
OF.util.store("bonus_"..key,tostring(math.floor(cX)))end
local function aN()if OF.util.asks(OF.venues,"bonus_publish")then OF.venues.bonus_publish()end
end
local function bP(key)
local cb=0
for _,id in ipairs(save.bonus_ids(key))do cb=cb+2^(id-1)end
return cb
end
local function aX()if not OF.util.asks(OF.venues,"bonus_publish")then
return false,OF.lang.t("No world has bonus stars to edit.")end
return true
end
local function bF(key)for _,world in ipairs(save.bonus_worlds())do
if world.key==key then return world.name end
end
return key
end
function save.set_bonus_star(key,id,value)
local bf,why=save.menu_can_edit()if not bf then return false,why end
bf,why=aX()if not bf then return false,why end
if not OF.venues.star_valid(key,id)then
return false,OF.lang.t("That world has no such star.")end
local had=save.bonus_total()
local bg=bO(key)
local bit=2^(id-1)
local on=math.floor(bg/bit)%2==1
if value and not on then bg=bg+bit end
if not value and on then bg=bg-bit end
a4(key,bg)aN()
local now=save.bonus_total()G(OF.lang.fill(value and"Gave bonus star @ of @"or"Took back bonus star @ of @",save.bonus_number(key,id),bF(key)),
OF.lang.fill("@ bonus stars",had),OF.lang.fill("@ bonus stars",now))return true
end
function save.toggle_bonus_star(key,id)if not OF.util.is_host()then return save.ask("toggle_bonus_star",key,id)end
if type(id)~="number"or id<1 or id>64 or math.floor(id)~=id then
return false,"No such edit."end
return save.set_bonus_star(key,id,not save.bonus_on(key,id))end
local function aA(value)for _,world in ipairs(save.bonus_worlds())do
a4(world.key,value and bP(world.key)or 0)end
aN()end
function save.set_all_bonus(value)if not OF.util.is_host()then return save.ask("set_all_bonus",value==true)end
local bh,why=save.menu_can_edit()if not bh then return false,why end
bh,why=aX()if not bh then return false,why end
local had=save.bonus_total()aA(value)G(OF.lang.t(value and"Gave every bonus star"or"Took back every bonus star"),
OF.lang.fill("@ bonus stars",had),OF.lang.fill("@ bonus stars",(save.bonus_total())))return true
end
local function aO(value)
local index=J()for br=COURSE_MIN,COURSE_MAX do
local a5=br-1
if value then
local cG=U(br)if cG>0 then save_file_set_star_flags(index,a5,cG)end
else
save_file_remove_star_flags(index,a5,N)end
end
if value then
save_file_set_star_flags(index,-1,P)else
save_file_remove_star_flags(index,-1,N)end
end
function save.set_vanilla_stars(value)if not OF.util.is_host()then return save.ask("set_vanilla_stars",value==true)end
local cr,why=save.menu_can_edit()if not cr then return false,why end
am()O()
local had=save.star_count()aO(value)ab()save.refresh_star_count()T()aB()G(OF.lang.t(value and"Gave every vanilla star"or"Took back every vanilla star"),
OF.lang.fill("@ stars",had),OF.lang.fill("@ stars",save.star_count()))return true
end
function save.set_every_star(value)if not OF.util.is_host()then return save.ask("set_every_star",value==true)end
local cs,why=save.menu_can_edit()if not cs then return false,why end
am()O()
local had=save.star_count()
local cc=save.bonus_total()aO(value)ab()save.refresh_star_count()T()aB()if OF.util.asks(OF.venues,"bonus_publish")then aA(value)end
G(OF.lang.t(value and"Gave every star, vanilla and bonus"or"Took back every star, vanilla and bonus"),
OF.lang.fill("@ stars",had+cc),
OF.lang.fill("@ stars",save.star_count()+(save.bonus_total())))return true
end
function save.build_page(panel)if OF.util.asks(OF.ledger,"build_rows")then
local reading=OF.ledger.build_rows(panel)if reading~=nil then return reading end
end
local rows={}table.insert(rows,panel.label_row(
OF.lang.fill("This lobby's save: @ of @ stars.",save.star_count(),save.star_total())))table.insert(rows,panel.label_row(
OF.lang.t("One file, the host's, shared by the lobby. The game keeps no backup.")))if OF.util.asks(OF.romhack,"active")and OF.romhack.active()and OF.romhack.name()~=nil then
table.insert(rows,panel.label_row(
OF.lang.fill("Romhack: @ - its own course and star names.",OF.romhack.name())))if OF.util.asks(OF.romhack,"credits")then
for _,line in ipairs(OF.romhack.credits(60,4))do
table.insert(rows,panel.label_row(line))end
end
end
if OF.util.asks(OF.ledger,"build_entry_row")then
table.insert(rows,OF.ledger.build_entry_row(panel))end
local back=save.undo_stars()if back~=nil then
table.insert(rows,panel.with_help(panel.gated_row("save_edit",
OF.lang.fill("Put the save back to @ stars, as it was",back),160,255,160,function()if OF.util.report(save.undo())then
OF.notify.show("The save is back to how it was","good")end
end),"one step, and only until the lobby restarts"))end
table.insert(rows,panel.with_help(panel.row(
OF.lang.t("Reload this area to show door and water changes"),255,255,255,function()save.reload_level()panel.close()end),
OF.lang.t("a drained moat and an unlocked door are built into the area")))table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Everything at once")),"one press writes the whole castle: every door, every cap switch, or ".."every star there is"))table.insert(rows,panel.with_help(panel.gated_row("save_edit",
OF.lang.t("Unlock every door and give both keys"),255,255,255,function()if OF.util.report(save.apply("alldoors"))then
OF.notify.show("Doors unlocked","good")end
end),
OF.lang.t("nine doors and both of Bowser's keys, in one press")))table.insert(rows,panel.with_help(panel.gated_confirm_row("save_edit","nodoors",
OF.lang.t("Lock every door and take both keys"),255,200,120,function()if OF.util.report(save.apply("nodoors"))then
OF.notify.show("Doors locked","warn")end
end),
OF.lang.t("puts the castle back behind its locks - stars are untouched")))table.insert(rows,panel.with_help(panel.gated_row("save_edit",
OF.lang.t("Unlock all caps"),255,255,255,function()
OF.util.report(save.apply("allcaps"))end),
OF.lang.t("all three switches count as pressed, so every cap box works")))table.insert(rows,panel.with_help(panel.gated_confirm_row("save_edit","nocaps",
OF.lang.t("Take all caps"),255,200,120,function()
OF.util.report(save.apply("nocaps"))end),
OF.lang.t("the three switches count as unpressed, so no cap box works")))table.insert(rows,panel.with_help(panel.gated_confirm_row("save_edit","allstars",
OF.lang.fill("Give every star: @ now, @ after, keys, caps and doors too",save.star_count(),save.star_total()),255,215,0,function()if OF.util.report(save.set_all_stars(true))then
OF.notify.show(OF.lang.fill("All @ stars",save.star_total()),"good")end
end),"writes over the host's own progress - only this mod's own way back undoes it"))table.insert(rows,panel.with_help(panel.gated_confirm_row("save_edit","nostars",
OF.lang.fill("Wipe the save: @ stars, both keys, every cap and door go",save.star_count()),255,140,90,function()if OF.util.report(save.set_all_stars(false))then
OF.notify.show("Save wiped to zero","warn")end
end),"the host's real file, on the host's disk - the game keeps no backup"))if OF.util.asks(save,"bulk_rows")then
for _,r in ipairs(save.bulk_rows(panel))do table.insert(rows,r)end
end
for _,r in ipairs(rows)do
if OF.util.plain(tostring(r.confirming or r.text or"")):find(OF.lang.t("Wipe the save"),1,true)==1 then
r.keepConfirm=true
end
end
rows=panel.pop_gather(rows,{panel.text_is(OF.lang.t("Unlock every door and give both keys")),panel.text_is(OF.lang.t("Lock every door and take both keys")),panel.text_is(OF.lang.t("Unlock all caps")),panel.text_is(OF.lang.t("Take all caps")),},OF.lang.t("Doors, keys and caps..."),OF.lang.t("every door and both keys, or every cap switch - given or taken"))rows=panel.pop_gather(rows,{panel.text_starts(OF.lang.t("Give every star")),
function(r)return r.bulkStar==1 end,function(r)return r.bulkStar==2 end,
function(r)return r.bulkStar==3 end,function(r)return r.bulkStar==4 end,
function(r)return r.bulkStar==5 end,function(r)return r.bulkStar==6 end,panel.text_starts(OF.lang.t("Wipe the save")),},OF.lang.t("Stars, all at once..."),OF.lang.t("every star with keys, caps and doors, only the stars, the vanilla or the bonus ones - or the wipe"))table.insert(rows,panel.with_help(panel.header_row(
OF.lang.fill("Stars, one at a time (@ of @)",save.star_count(),save.star_total())),"one course to a row, opened to reach the stars inside it"))
local courses=OF.util.asks(OF.ledger,"COURSES")and OF.ledger.COURSES or nil
for _,entry in ipairs(courses or{})do
if(entry.stars or 0)>0 then
local on=save.course_stars(entry.num,entry.stars)
local cH=OF.util.asks(OF.romhack,"course_name")and OF.romhack.course_name(entry.num)or nil
local name=cH or entry.name or OF.util.course_name(entry.num)
local cZ=entry.num
table.insert(rows,panel.with_help(panel.with_right(panel.row(OF.lang.fill("@ stars...",name),255,255,255,function()save.pick_star_course(cZ)panel.go("savestar")end),on.."/"..entry.stars),
OF.lang.t("opens this course's stars in the host's save file, ".."one box each")))end
end
table.insert(rows,panel.with_help(panel.with_right(panel.row(OF.lang.t("The castle itself..."),255,255,255,function()save.pick_star_course(-1)panel.go("savestar")end),save.course_stars(-1,5).."/5"),
OF.lang.t("the three Toads and the two stars MIPS gives up")))
local cd,ce=save.bonus_total()table.insert(rows,panel.with_help(panel.header_row(OF.lang.fill("Bonus stars (@ of @)",cd,ce)),"the extra stars of Studio and generated worlds - kept by the mod ".."beside the save, not in it"))
local b1=save.bonus_worlds()if#b1==0 then
table.insert(rows,panel.label_row(OF.lang.t("No world has bonus stars yet.")))end
for _,world in ipairs(b1)do
local key=world.key
local on,have=save.bonus_stars(key)table.insert(rows,panel.with_help(panel.with_right(panel.row(
OF.lang.fill("@. @ stars...",world.number,world.name),255,255,255,function()save.pick_bonus_world(key)panel.go("savebonus")end),on.."/"..have),
OF.lang.t("opens this world's bonus stars, one box each")))end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("One at a time")),"the doors, the keys and the cap switches, each ticked on its own"))table.insert(rows,panel.label_row(OF.lang.t("A door you tick opens at any star count, and unlocks in front of you ".."the first time you reach it.")))for _,entry in ipairs(save.FLAGS)do
local on=save.has_flag(entry.flag)
local r,g,b=200,200,200
if on then r,g,b=255,255,255 end
table.insert(rows,panel.with_help(panel.gated_row("save_edit",panel.tick(on,OF.lang.t(entry.name)),r,g,b,function()
OF.util.report(save.toggle_flag(entry.flag))end),
OF.lang.t(entry.blurb)))end
local spin=save.triple_jump_on()table.insert(rows,panel.with_help(panel.gated_row("save_edit",panel.tick(spin,OF.lang.t("Yoshi's triple jump (yours)")),spin and 255 or 200,spin and 255 or 200,spin and 255 or 200,function()
OF.util.report(save.set_triple_jump(not save.triple_jump_on()))end),
OF.lang.t("the spinning triple jump Yoshi gives on the roof - for your own Mario")))if OF.util.asks(OF.rules,"rows_for")then
for _,r in ipairs(OF.rules.rows_for(panel,"save",true))do
table.insert(rows,r)end
end
table.insert(rows,panel.back_row())return rows
end
local aL=nil
function save.star_course()return aL
end
function save.pick_star_course(c_)aL=c_
return true
end
function save.build_star_page(panel)
local rows={}
local bs=aL
if bs==nil then
rows[#rows+1]=panel.label_row(OF.lang.t("Pick a course first."))rows[#rows+1]=panel.back_row("save")return rows
end
local name=bs==-1 and OF.lang.t("The castle itself")or OF.util.course_name(bs)rows[#rows+1]=panel.label_row(name)
local ct,why=save.page_can_edit()if not ct and why~=nil then
rows[#rows+1]=panel.label_row(why)end
for i=0,6 do
if save.star_bit(bs,i)~=nil then
local cL=save.star_on(bs,i)
local r,g,b=200,200,200
if cL then r,g,b=255,255,255 end
local at=i
local label=OF.lang.fill("Star @",i+1)if bs~=-1 and OF.util.asks(OF.ledger,"star_name")then
label=(i+1)..". "..OF.ledger.star_name(bs,i+1)end
rows[#rows+1]=panel.with_help(panel.gated_row("save_edit",panel.tick(cL,label),r,g,b,
function()OF.util.report(save.toggle_star(bs,at))end),
OF.lang.t("writes this one star into the host's file"))end
end
rows[#rows+1]=panel.back_row("save")return rows
end
function save.build_bonus_page(panel)
local rows={}
local key=aK
local number,name
for _,world in ipairs(save.bonus_worlds())do
if world.key==key then number,name=world.number,world.name end
end
if name==nil then
rows[#rows+1]=panel.label_row(OF.lang.t("Pick a world first."))rows[#rows+1]=panel.back_row()return rows
end
rows[#rows+1]=panel.label_row(OF.lang.fill("@. @",number,name))
local cu,why=save.page_can_edit()if not cu and why~=nil then
rows[#rows+1]=panel.label_row(why)end
for _,id in ipairs(save.bonus_ids(key))do
local cM=save.bonus_on(key,id)
local r,g,b=200,200,200
if cM then r,g,b=255,255,255 end
local at=id
local label=save.bonus_number(key,id)..". "..save.bonus_name(key,id)rows[#rows+1]=panel.with_help(panel.gated_row("save_edit",panel.tick(cM,label),r,g,b,
function()OF.util.report(save.toggle_bonus_star(key,at))end),
OF.lang.t("writes this one star into the world's record - a star ".."put back shows when the world is entered again"))end
rows[#rows+1]=panel.back_row()return rows
end
function save.bulk_rows(panel)
local rows={}
local n=0
local function give(text,help,run)n=n+1
local built=panel.with_help(panel.gated_row("save_edit",
OF.lang.t(text),255,255,255,function()OF.util.report(run())end),
OF.lang.t(help))built.bulkStar=n
rows[#rows+1]=built
end
local function take(key,text,help,run)n=n+1
local built=panel.with_help(panel.gated_confirm_row("save_edit",key,
OF.lang.t(text),255,200,120,function()if OF.util.report(run())then OF.notify.show("Stars taken back","warn")end
end),
OF.lang.t(help))built.bulkStar=n
rows[#rows+1]=built
end
give("Unlock all stars","the 120 and every world's bonus stars",
function()return save.set_every_star(true)end)take("lockstars","Lock all stars","the 120 and every world's bonus stars go - doors, keys and caps stay",
function()return save.set_every_star(false)end)give("Unlock all vanilla stars","the 120 of the game's own courses and the castle",
function()return save.set_vanilla_stars(true)end)take("lockvanilla","Lock all vanilla stars","the host's real file - only this mod's own way back undoes it",
function()return save.set_vanilla_stars(false)end)give("Unlock all bonus stars","every star of every Studio and generated world",
function()return save.set_all_bonus(true)end)take("lockbonus","Lock all bonus stars","every world's stars stand open again - the 120 are untouched",
function()return save.set_all_bonus(false)end)return rows
end
save.EDITS_PER_SECOND=4
local ai,ay={},{}
local aF=false
function save.edit_due(ap)if ap==nil or ap==0 then return true end
if not aF and OF.util.asks(OF.util,"on_forget_seat")then
aF=true
OF.util.on_forget_seat("save edits",function(li)ai[li],ay[li]=nil,nil end)end
local now=(OF.util.optional("get_global_timer",0)or 0)/30
if ai[ap]==nil or now-ai[ap]>=1.0 or now<ai[ap]then
ai[ap],ay[ap]=now,0
end
ay[ap]=ay[ap]+1
return ay[ap]<=save.EDITS_PER_SECOND
end
hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.asks(OF.net,"register_action")then
OF.net.register_action(save.ASK_ACTION,"save_edit",function(cI,_,_,z)if not save.edit_due(cI)then return false,"Slow down a little."end
return save.run_ask(z)end)end
end)
