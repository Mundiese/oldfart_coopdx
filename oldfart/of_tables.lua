local N=OF.bind("get_global_timer",0)
OF=OF or{}
OF.tables=OF.tables or{}
local T=OF.tables
local floor,aw,min=math.floor,math.max,math.min
T.camOverride=nil
local K={}T.K=K
K.SEATS=6
K.HOLD=5
K.AWAY_STAND=0
K.TABLE_TOP=52
T.PLACES={1,2,3,4,5,6,7,8}T.SEATS={6,6,4,4,4,4,4,4}T.FALLBACK={{x=-2550,y=0,z=-2750},{x=-1650,y=0,z=-2750},{x=-3450,y=0,z=-2750},{x=-750,y=0,z=-2750},{x=-3450,y=0,z=-1600},{x=-2550,y=0,z=-1600},{x=-1650,y=0,z=-1600},{x=-750,y=0,z=-1600},}T.SPAN=2*math.pi*5/7
local function P()return N()or 0 end
local function G()
local aD=OF.palace
return OF.util.asks(aD,"level")and aD.level()or nil
end
function T.place(k)
local want=T.PLACES[k]
local aA=OF.palace
if want~=nil and type(aA)=="table"and type(aA.places)=="function"then
for _,row in ipairs(aA.places("table"))do
if row.n==want then
return{x=row.x,y=row.y or 0,z=row.z,seats=T.SEATS[k]or K.SEATS,yaw=floor((row.yaw or 0)*0x10000/360+0.5)%0x10000}end
end
end
local f=T.FALLBACK[k]if f==nil then return nil end
return{x=f.x,y=f.y,z=f.z,yaw=0,seats=T.SEATS[k]or K.SEATS}end
function T.here(aB)
local level=G()
local ap=gNetworkPlayers[aB]return level~=nil and ap~=nil and ap.connected and ap.currLevelNum==level
end
function T.allows(ab)
local aE=OF.palace
if ab==nil or ab.house==nil or not OF.util.asks(aE,"shut")then return true end
return aE.shut(ab.house)~=true
end
T.owed={}T.purse={}
function T.purse.room(g,kind)
local CP=OF.coinpurse
if kind=="chips"then
if not OF.util.asks(CP,"chips")then return 0 end
return min(CP.chips(g),CP.BET_CAP or 20)end
return OF.util.asks(CP,"room")and CP.room(g)or 0
end
function T.purse.take(g,R,kind)
local ak=OF.coinpurse
if kind=="chips"then return OF.util.asks(ak,"chips_take")and ak.chips_take(g,R)==true end
return OF.util.asks(ak,"stake")and ak.stake(g,R)==true
end
function T.purse.give(g,U,kind)
local al=OF.coinpurse
if kind=="chips"then return OF.util.asks(al,"chips_give")and al.chips_give(g,U)end
return OF.util.asks(al,"pay")and al.pay(g,U)end
function T.purse.credit(ad,ae,kind)if kind=="chips"or ad==nil then return end
T.owed[ad]=(T.owed[ad]or 0)+floor(ae or 0)end
function T.on_back(tb,i,ax)
local ag=OF.util.player_id(ax)
local aa=ag~=nil and T.owed[ag]or nil
if aa==nil or aa<=0 then return end
T.owed[ag]=nil
local ay=gNetworkPlayers[ax]if ay~=nil then T.purse.give(ay.globalIndex,aa,"coins")end
end
T.LINE_FACE,T.LINE_H="heading",40
function T.hud(n,t,i,H2,sw,sh)
local az=OF.coinpurse
local g=OF.ttcore.my_global()
local row=g~=nil and OF.util.asks(az,"show")and az.show(g)or nil
if row==nil then return end
local ao=t.def
local O
if ao~=nil and ao.purse=="chips"then
O=OF.lang.fill("Play chips @ - coins @",tostring(row.chips),tostring(row.bal))else
O=OF.lang.fill("Coins @ - today's stake left @",tostring(row.bal),tostring(row.room))end
local w=H2.ink_width(O,"body")+40
local x,y=floor(sw-H2.MARGIN-w),floor(sh*0.24)H2.plate(x,y,w,34,{strip="gold"})H2.text_mid(O,x+20,y+17,"body","ink",255,"left")end
function T.venue_row()
local X={}for k=1,#T.PLACES do X[k]=T.place(k)end
return{group="FREE",first=1,tables=X,hold=K.HOLD,awayStand=K.AWAY_STAND,span=T.SPAN,dealer=true,felt="of_ct_felt_geo",level=G,here=T.here,table=T.place,purse=T.purse,allows=T.allows,on_back=T.on_back,hud=T.hud,}end
function T.host_visits()if not OF.util.is_host()or P()%30~=0 then return end
local am=OF.coinpurse
local aF=OF.palace
if not OF.util.asks(am,"visit_start")or not OF.util.asks(aF,"holds")or G()==nil then return end
for li=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[li]if np~=nil and np.connected then
if aF.holds(li)then
am.visit_start(li)elseif am.visiting(np.globalIndex)then
am.visit_end(np.globalIndex)end
end
end
end
T.SOUNDS={card={file="sound/of_ct_card.ogg",gain=0.8,fallback="SOUND_MENU_CHANGE_SELECT"},shuffle={file="sound/of_ct_shuffle.ogg",gain=0.8,fallback="SOUND_MENU_CLICK_FILE_SELECT"},chips={file="sound/of_ct_chips.ogg",gain=0.9,fallback="SOUND_GENERAL_COIN"},dice={file="sound/of_ct_dice.ogg",gain=1.0,fallback="SOUND_GENERAL_BOX_LANDING"},wheel={file="sound/of_ct_wheel.ogg",gain=0.8,fallback="SOUND_ENV_ELEVATOR1"},ball={file="sound/of_ct_ball.ogg",gain=0.9,fallback="SOUND_GENERAL_BOING1"},win={file="sound/of_ct_win.ogg",gain=0.9,fallback="SOUND_MENU_STAR_SOUND"},knock={file="sound/of_ct_knock.ogg",gain=0.8,fallback="SOUND_ACTION_HIT"},call={file="sound/of_ct_call.ogg",gain=1.0,fallback="SOUND_MENU_CAMERA_BUZZ"},}
function T.line_plate(aq,ah,y,aC,strip,av)
local w=aq.ink_width(ah,T.LINE_FACE)+40
local x=floor((aC-w)/2)aq.plate(x,y,w,T.LINE_H,{strip=strip,lit=strip~=nil})aq.text_mid(ah,x+20,y+T.LINE_H/2,T.LINE_FACE,av or"ink",255,"left")return w
end
local J=GRAPH_RENDER_HAS_ANIMATION or 32
function T.wear_static(o,name,frame)if o==nil or o.header==nil then return end
local A=OF.anim
local row=A~=nil and A.CLIPS~=nil and A.CLIPS[name]or nil
if row==nil then return end
OF.util.optional("smlua_anim_util_set_animation",nil,o,name)
local ai=o.header.gfx
local aj=ai.node
local flags=tonumber(aj.flags)or 0
if OF.util.has_flag(flags,J)then aj.flags=flags-J end
local f=floor(frame or 0)if row.flags==1 then f=aw(0,min(f,row.frames-1))else f=f%row.frames end
ai.animInfo.animAccel=0
ai.animInfo.animFrame=f
end
if type(OF.palace)=="table"and type(OF.palace.placer)=="function"then
OF.palace.placer("table",function()return nil end)end
T.fetched=false
hook_event(HOOK_UPDATE,function()T.host_visits()if not T.fetched and G()~=nil and T.here(0)and OF.util.asks(OF.cabinet,"prefetch")then
T.fetched=true
OF.cabinet.prefetch(T.SOUNDS)end
end)hook_event(HOOK_ON_LEVEL_INIT,function()T.fetched=false
end)
function T.ready()return true
end
