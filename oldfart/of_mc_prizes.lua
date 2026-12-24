OF=OF or{}
OF.prizes=OF.prizes or{}
local G=OF.prizes
local J=OF.machines
local floor,aX,min=math.floor,math.max,math.min
G.DIM={halfW=190,depth=50,top=105,back=-110,shelfH=300}
local D=G.DIM
G.TITLES={{name="Palace Regular",price=40},{name="Lucky Toad",price=60},{name="Night Owl",price=60},{name="Star Roller",price=80},{name="Arcade Ace",price=100},{name="Pinball King",price=120},{name="Cue Ace",price=120},{name="Strike Star",price=120},{name="Golden Glove",price=150},{name="Coin Baron",price=300},}G.BADGES={{name="Gold Coin",price=50},{name="Mushroom",price=80},{name="Eight Ball",price=100},{name="Bowling Pin",price=100},{name="Power Star",price=150},{name="Crown",price=250},}G.PREFIX="ofPz"G.BUCKETS=64
G.BUCKET_MOST=1000
G.TRADE_GAP=15
G.CONFIRM=120
G.TITLE_COLOUR={255,210,74}G.SOUNDS={trade={file="sound/of_cg_trade.ogg",gain=0.9,fallback="SOUND_GENERAL_COIN"},wear={file="sound/of_ct_chips.ogg",gain=0.7,fallback="SOUND_MENU_CLICK_FILE_SELECT"},no={file="sound/of_cm_miss.ogg",gain=0.7,fallback="SOUND_MENU_CAMERA_BUZZ"},}
local function N(tab)return G.TITLES end
local function has(aH,k)return floor((aH or 0)/(2^(k-1)))%2==1 end
G.has=has
local H={rec={},session={},loaded={},lastTrade={},checkAt=0}G.H=H
local function U(id)
local aO=OF.coinpurse
if OF.util.asks(aO,"bucket")then return aO.bucket(id)end
local h=5381
for k=1,#id do h=(h*33+string.byte(id,k))%2147483647 end
return h%G.BUCKETS
end
local function aj(b)return string.format("%s%02.0f",G.PREFIX,b)end
function G.parse(text)
local out={}for entry in string.gmatch(text or"","[^;]+")do
local id,t,b,wt,wb=string.match(entry,"^([%w_]+):(%d+):(%d+):(%d+):(%d+)$")if id~=nil then
out[id]={t=tonumber(t),b=tonumber(b),wt=tonumber(wt),wb=tonumber(wb)}end
end
return out
end
function G.format(av)
local ap={}for id in pairs(av)do ap[#ap+1]=id end
table.sort(ap)
local parts,aw={},0
for _,id in ipairs(ap)do
local r=av[id]
local s=string.format("%s:%.0f:%.0f:%.0f:%.0f",id,r.t,r.b,r.wt,r.wb)if aw+#s+1>G.BUCKET_MOST then break end
parts[#parts+1]=s
aw=aw+#s+1
end
return table.concat(parts,";")end
local function ad(b)if H.loaded[b]then return end
H.loaded[b]=true
local text=OF.util.asks(OF.util,"stored")and OF.util.stored(aj(b))or nil
for id,r in pairs(G.parse(text))do
if H.rec[id]==nil then H.rec[id]=r end
end
end
local function save(id)if H.session[id]then return end
local b=U(id)
local ax={}for ay,r in pairs(H.rec)do
if not H.session[ay]and U(ay)==b then ax[ay]=r end
end
if OF.util.asks(OF.util,"store_soon")then OF.util.store_soon(aj(b),G.format(ax))end
end
function G.record_of(aU)
local ag,named=OF.util.player_identities(aU)
local id=ag or named
if id==nil then return nil,nil end
if ag==nil then H.session[id]=true end
if not H.session[id]then ad(U(id))end
local r=H.rec[id]if r==nil then
r={t=0,b=0,wt=0,wb=0}H.rec[id]=r
end
return r,id
end
local function P(aI,r)
local row=gPlayerSyncTable[aI]if row==nil then return end
if(row.ofTitle or 0)~=r.wt then OF.util.publish_row(aI,"ofTitle",r.wt)end
if(row.ofBadge or 0)~=r.wb then OF.util.publish_row(aI,"ofBadge",r.wb)end
end
function G.host_frame()
local f=J.now()if f-H.checkAt<45 and f>=H.checkAt then return end
H.checkAt=f
for aJ=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[aJ]if np~=nil and np.connected then
local r=G.record_of(aJ)if r~=nil then P(aJ,r)end
end
end
end
function G.host_ask(g,aK,n,aV,ak,a,b)
local r,id=G.record_of(aK)if r==nil then return false end
if ak=="hello"then
J.tell(g,n,"owned",r.t,r.b,tostring(r.wt*100+r.wb))return true
end
local tab,R=floor(a/100),floor(a%100)
local list=N(tab)if tab~=1 then return false end
if ak=="buy"then
local ah=list[R]
local f=J.now()if ah==nil then return false end
if f-(H.lastTrade[g]or-999)<G.TRADE_GAP and f>=(H.lastTrade[g]or 0)then
J.tell(g,n,"refused",1,0)return false
end
local aL=tab==1 and r.t or r.b
if has(aL,R)then J.tell(g,n,"refused",2,0)return false end
local CP=OF.coinpurse
if not(OF.util.asks(CP,"spend")and CP.spend(g,ah.price))then
J.tell(g,n,"refused",3,ah.price)return false
end
H.lastTrade[g]=f
if tab==1 then r.t=r.t+2^(R-1);r.wt=R else r.b=r.b+2^(R-1);r.wb=R end
r.t,r.b=floor(r.t),floor(r.b)save(id)P(aK,r)if OF.util.asks(CP,"flush")then CP.flush()end
J.tell(g,n,"bought",a,ah.price)J.tell(g,n,"owned",r.t,r.b,tostring(r.wt*100+r.wb))return true
end
if ak=="wear"then
if R~=0 and(list[R]==nil or not has(tab==1 and r.t or r.b,R))then return false end
if tab==1 then r.wt=R else r.wb=R end
save(id)P(aK,r)J.tell(g,n,"owned",r.t,r.b,tostring(r.wt*100+r.wb))return true
end
return false
end
local function X(aP)
local aY=OF.tags
if OF.util.asks(aY,"in_a_round")then return aY.in_a_round(aP)==true end
local aT=OF.groups
return aT~=nil and type(aT.of)=="function"and aT.of(aP)==aT.MODE
end
local aa={}
function G.title_name(li,name)
local row=gPlayerSyncTable[li]
local k=row~=nil and floor(tonumber(row.ofTitle)or 0)or 0
local az=G.TITLES[k]if az==nil or type(name)~="string"or name==""then return nil end
if X(li)then return nil end
local ai=aa[li]if ai~=nil and ai.name==name and ai.k==k then return ai.drawn end
local aQ=OF.util.asks(OF.util,"colour_escape")and OF.util.colour_escape(G.TITLE_COLOUR[1],G.TITLE_COLOUR[2],G.TITLE_COLOUR[3])or""
local drawn=name.." "..aQ..az.name
aa[li]={name=name,k=k,drawn=drawn}return drawn
end
function G.title_of(aR)
local row=gPlayerSyncTable[aR]
local aA=G.TITLES[row~=nil and floor(tonumber(row.ofTitle)or 0)or 0]if aA==nil or X(aR)then return nil end
return aA.name
end
local O={key="prizes",name="Prize Counter",word="Prizes",body="of_cg_prizes_geo",col="of_cg_prizes_col",seats={{-80,D.depth+46,180},{80,D.depth+46,180}},labelUp=170,sounds=G.SOUNDS,}G.def=O
function O.start(me)me.tab,me.sel,me.confirm,me.owned=1,1,nil,nil
me.stickHeld=0
me.helloAt=J.now()J.ask("hello",0,0)end
local ae=15
function O.frame(m,me,aF)
local T=aF.pressed
if me.owned==nil and J.now()-(me.helloAt or 0)>=ae then
me.helloAt=J.now()J.ask("hello",0,0)end
local list=N(me.tab)
local sy=aF.stickY
local dir=0
if sy>40 then dir=-1 elseif sy<-40 then dir=1 end
if dir==0 then
me.stickHeld=0
elseif me.stickHeld==0 then
me.stickHeld=1
me.sel=(me.sel-1+dir)%#list+1
me.confirm=nil
end
if OF.util.has_flag(T,B_BUTTON or 0x4000)then me.confirm=nil end
if OF.util.has_flag(T,A_BUTTON or 0x8000)and me.owned==nil then
me.said={text=OF.lang.t("Asking the books - a moment"),at=J.now(),tone="ink"}end
if OF.util.has_flag(T,A_BUTTON or 0x8000)and me.owned~=nil then
list=N(me.tab)
local aM=me.tab==1 and me.owned.t or me.owned.b
local aN=me.tab==1 and me.owned.wt or me.owned.wb
if has(aM,me.sel)then
J.ask("wear",me.tab*100+(aN==me.sel and 0 or me.sel),0)J.sound(me.sp,"wear",0,D.top,D.depth)elseif me.confirm==me.sel and J.now()-(me.confirmAt or 0)<G.CONFIRM then
J.ask("buy",me.tab*100+me.sel,0)me.confirm=nil
else
me.confirm,me.confirmAt=me.sel,J.now()end
end
if me.confirm~=nil and J.now()-(me.confirmAt or 0)>=G.CONFIRM then me.confirm=nil end
end
function O.tell(n,al,a,b,c)
local me=J.me()if me==nil or me.n~=n then return end
if al=="owned"then
local w=tonumber(c)or 0
me.owned={t=a,b=b,wt=floor(w/100),wb=w%100}elseif al=="bought"then
me.said={text=OF.lang.fill("Traded @ coins - wear it with pride",tostring(b)),at=J.now(),tone="gold"}J.sound(me.sp,"trade",0,D.top,D.depth)elseif al=="refused"then
local why=a==3 and OF.lang.fill("Not enough coins - it takes @",tostring(b))or(a==2 and OF.lang.t("You have that one already")or OF.lang.t("One trade at a time"))me.said={text=why,at=J.now(),tone="warn"}J.sound(me.sp,"no",0,D.top,D.depth)end
end
function O.camera(me)
local sp=me.sp
local st=O.seats[me.seat]
local px,py,pz=J.to_world(sp,st[1]*0.6,190,D.depth+260)
local fx,fy,fz=J.to_world(sp,st[1]*0.3,150,D.back)return px,py,pz,fx,fy,fz,0.15
end
function O.pose(m,aZ,aW)return CHAR_ANIM_IDLE_HEAD_CENTER end
function O.hud(me)
local HU,sw,sh=J.hud_begin()if HU==nil then return end
local aS=OF.coinpurse
local g=gNetworkPlayers[0].globalIndex
local aq=OF.util.asks(aS,"show")and aS.show(g)or nil
local aG=aq~=nil and aq.bal or 0
local owned=me.owned
local count=0
if owned~=nil then
for k=1,#G.TITLES do if has(owned.t,k)then count=count+1 end end
end
local bottom=J.top(HU,{label=OF.lang.t("Your coins"),score=aG},{label=OF.lang.t("Titles"),score=count},OF.lang.t("Prize Counter"))
local am,ab=OF.lang.t("Stick: choose - A: trade or wear"),"ink"if me.said~=nil and J.now()-me.said.at<120 then am,ab=me.said.text,me.said.tone end
if me.confirm~=nil then
local aB=N(me.tab)[me.confirm]if aB~=nil then
am,ab=OF.lang.fill("Trade @ coins for this? A again to confirm, B no",tostring(aB.price)),"gold"end
end
J.line(HU,sw,bottom+10,am,ab=="gold"and"gold"or(ab=="warn"and"warn"or"accent"),ab)
local list=N(me.tab)
local x,y=floor(sw*0.03),floor(sh*0.22)
local w=330
HU.plate(x,y,w,34,{strip="gold",lit=true})HU.text_mid(OF.lang.t("Titles"),x+16,y+17,"body","gold",255,"left")y=y+38
for k,ao in ipairs(list)do
local mine=owned~=nil and has(me.tab==1 and owned.t or owned.b,k)
local aC=owned~=nil and(me.tab==1 and owned.wt or owned.wb)==k
local aD=me.sel==k
HU.plate(x,y,w,30,{strip=aD and"gold"or nil,lit=aD})HU.text_mid(OF.lang.t(ao.name),x+16,y+15,"body",aD and"gold"or"ink",255,"left")
local aE=aC and OF.lang.t("worn")or(mine and OF.lang.t("yours")or OF.lang.fill("@ coins",tostring(ao.price)))
local rt=aC and"gold"or(mine and"ink2"or((owned~=nil and aG<ao.price)and"mute"or"ink"))HU.text_mid(aE,x+w-14,y+15,"body",rt,255,"right")y=y+32
end
J.card(HU,sw,sh,OF.lang.t("The counter's rules"),{{OF.lang.t("Prizes are for show - none changes a game")},{OF.lang.t("Your title: gold, after your name over your head"),"gold"},{OF.lang.t("and on the player list (hold the Players key)"),"gold"},{OF.lang.t("Fixed prices - no draws, no boxes, no time limits")},{OF.lang.t("Coins are never sold and never cashed out")},{OF.lang.t("A prize cannot be traded or given away")},{OF.lang.t("Titles rest during a round"),"mute"}})HU.hints({{"move",OF.lang.t("Choose")},{"jump",OF.lang.t("Trade, wear")},{"use",OF.lang.t("Step off")}})end
function O.forget()aa={}end
O.host_ask=G.host_ask
O.host_frame=G.host_frame
J.register_kind(O)
function G.ready()return true
end
