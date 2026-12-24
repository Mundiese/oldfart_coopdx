OF=OF or{}
OF.reserve=OF.reserve or{}
local G=OF.reserve
local aJ=15
local aO=8
local T={}
local function U()
local me=gNetworkPlayers[0]if me==nil then return-1 end
return me.currAreaIndex or-1
end
G.served=G.served or 0
function G.waiting()return#T
end
local function snapshot(ae)if ae==nil then return nil end
if ae.oPosX==nil or ae.oPosY==nil or ae.oPosZ==nil then return nil end
local aN=OF.util.optional("obj_has_behavior_id",0,ae,id_bhvBowserKey)~=0
return{wait=aJ,x=ae.oPosX,y=ae.oPosY,z=ae.oPosZ,params=ae.oBehParams or 0,key=aN,}end
local J=nil
local P=150
local av=320
local aw=150
local function ay(entry)J={x=entry.x,y=entry.y,z=entry.z,sign=aJ+aw,told=false}end
local function near(x,y,z,aF)
local m=gMarioStates[0]if m==nil or m.pos==nil then return false end
local dx,dy,dz=m.pos.x-x,m.pos.y-y,m.pos.z-z
return(dx*dx+dy*dy+dz*dz)<=(aF*aF)end
hook_event(HOOK_UPDATE,function()if J==nil then return end
if not near(J.x,J.y,J.z,av)then
J=nil
return
end
if J.sign>0 then J.sign=J.sign-1 end
end,{group="FREE",lend="of_reserve.lua"})hook_event(HOOK_ON_LEVEL_INIT,function()J=nil end,{group="FREE",lend="of_reserve.lua"})
local function az()if J==nil or J.sign<=0 then return end
if not near(J.x,J.y,J.z,P)then return end
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
OF.util.banner(OF.lang.t("This one is for the others"),0.8,
OF.util.gold().r,OF.util.gold().g,OF.util.gold().b,nil,{under={{text=OF.lang.t("Step off the spot - you already took it"),r=200,g=200,b=200}}})end
hook_event(HOOK_ON_HUD_RENDER,az,{group="FREE",lend="of_reserve.lua"})
OF.add_interact("of_reserve.lua",function(m,aG,ao)if ao~=INTERACT_STAR_OR_KEY then return end
if m==nil or m.playerIndex~=0 then return end
if J==nil then return end
if aG==nil or aG.oPosX==nil then return end
local dx=aG.oPosX-J.x
local dy=(aG.oPosY or 0)-J.y
local dz=(aG.oPosZ or 0)-J.z
if(dx*dx+dy*dy+dz*dz)>(P*P)then return end
if not J.told then
J.told=true
return OF.util.report(false,"You already took that one - step away and it is theirs.")end
return false
end,{group="FREE",lend="of_reserve.lua"})
function G.blocked_spot()return J
end
local O={}
local ag=8
function G.until_exit()return#O
end
local function aa(entry)if#O>=ag then return end
local area=U()for index=1,#O do
local aA=O[index]if aA.area==area then
local dx,dy,dz=entry.x-aA.x,entry.y-aA.y,entry.z-aA.z
if(dx*dx+dy*dy+dz*dz)<=(P*P)then
return
end
end
end
table.insert(O,{area=area,x=entry.x,y=entry.y,z=entry.z})end
function G.put_away()if#O==0 then return 0 end
local area=U()
local ap={}
local object=OF.util.optional("obj_get_first_with_behavior_id",nil,id_bhvStar)while object~=nil do
if object.oPosX~=nil then
for index=1,#O do
local aB=O[index]if aB.area==area then
local dx=object.oPosX-aB.x
local dy=(object.oPosY or 0)-aB.y
local dz=(object.oPosZ or 0)-aB.z
if(dx*dx+dy*dy+dz*dz)<=(P*P)then
table.insert(ap,object)break
end
end
end
end
object=OF.util.optional("obj_get_next_with_same_behavior_id",nil,object)end
for _,star in ipairs(ap)do
OF.util.optional("obj_mark_for_deletion",nil,star)end
O={}return#ap
end
if OF.groups~=nil and type(OF.groups.on)=="function"then
OF.groups.on("warp",function()G.put_away()end)end
function G.free_here()
local aP=OF.groups
if aP==nil or type(aP.free_here)~="function"or aP.free_here()then return true end
return type(aP.lends)=="function"and aP.lends("of_reserve.lua")==true
end
function G.again(aQ,ab,ah,aj)if not G.free_here()then return false end
if ab==nil or ab<=0 then return false end
if not ah and#T>=aO then return false end
local entry=snapshot(aQ)if entry==nil then return false end
entry.untilExit=aj==true
entry.need=ab
ay(entry)if ah then return G.now(entry)end
table.insert(T,entry)return true
end
local function serve(entry)
local aC=entry.key and id_bhvBowserKey or id_bhvStar
local aM=entry.key and E_MODEL_BOWSER_KEY or E_MODEL_STAR
local spawned=OF.slots.spawn_sync(aC,aM,entry.x,entry.y,entry.z,
function(o)o.oBehParams=entry.params
end)if spawned==nil then return false end
G.served=G.served+1
if entry.untilExit then aa(entry)end
local line=entry.key
and"A Bowser key is back where it was taken. Still needed by @."or"A star is back where it was taken. Still needed by @."
OF.notify.show(line,"info",5,tostring(entry.need or 0))return true
end
function G.tick()if#T==0 then return end
for i=#T,1,-1 do
local entry=T[i]entry.wait=entry.wait-1
if entry.wait<=0 then
table.remove(T,i)serve(entry)end
end
end
function G.now(entry)if entry==nil then return false end
return serve(entry)end
local function X(ax)if ax==nil then return false end
if ax.oPosX==nil or ax.oPosY==nil or ax.oPosZ==nil then return false end
if OF.util.optional("obj_has_behavior_id",0,ax,id_bhvYellowCoin)==0 then
return false
end
return ax.oDamageOrCoinValue==1
end
local al=30
local aH=24
local ak=400
local N={}
local R={}
local ad=false
G.coinsServed=G.coinsServed or 0
function G.coins_waiting()return#N
end
function G.coin_spots()return#R
end
local function ai(area,x,y,z)for index=1,#R do
local aD=R[index]if aD.area==area then
local dx,dy,dz=x-aD.x,y-aD.y,z-aD.z
if(dx*dx+dy*dy+dz*dz)<=(al*al)then
return true
end
end
end
return false
end
function G.coin_again(aK,am)if not G.free_here()then return false end
if am==nil or am<=0 then return false end
if not X(aK)then return false end
if#N>=aH then return false end
if#R>=ak then return false end
local area=U()
local x,y,z=aK.oPosX,aK.oPosY,aK.oPosZ
if ai(area,x,y,z)then return false end
table.insert(R,{area=area,x=x,y=y,z=z})table.insert(N,{wait=aJ,area=area,x=x,y=y,z=z})return true
end
local function aE(entry)
local spawned=OF.util.optional("spawn_sync_object",nil,id_bhvYellowCoin,E_MODEL_YELLOW_COIN,entry.x,entry.y,entry.z,
OF.util.spawn_setup(function(_)end))if spawned==nil then return false end
G.coinsServed=G.coinsServed+1
return true
end
local function aI()if#N==0 then return end
for index=#N,1,-1 do
local entry=N[index]entry.wait=entry.wait-1
if entry.wait<=0 then
table.remove(N,index)aE(entry)end
end
end
OF.add_interact("of_reserve.lua",function(m,aL,aq)if aq~=INTERACT_COIN then return end
if m==nil or m.playerIndex~=0 then return end
if#R==0 then return end
if not X(aL)then return end
if not ai(U(),aL.oPosX,aL.oPosY or 0,aL.oPosZ or 0)then
return
end
if not ad then
ad=true
return OF.util.report(false,"You already took that coin - it is back for the others.")end
return false
end,{group="FREE",lend="of_reserve.lua"})
function G.forget()T={}N={}R={}ad=false
O={}end
hook_event(HOOK_UPDATE,function()G.tick()aI()end,{group="FREE",lend="of_reserve.lua"})hook_event(HOOK_ON_LEVEL_INIT,function()G.forget()end,{group="FREE",lend="of_reserve.lua"})
