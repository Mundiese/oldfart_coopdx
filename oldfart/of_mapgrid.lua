OF=OF or{}
OF.mapgrid=OF.mapgrid or{}
local G=OF.mapgrid
G.MIN=3
G.S=nil
local function now()if get_global_timer==nil then return 0 end
return get_global_timer()or 0
end
local function aj(word)if OF.hud~=nil and type(OF.hud.sound)=="function"then OF.hud.sound(word)end
end
G.memo={rows=nil,keys=nil,cards=nil,mine=nil,sig={},random=nil,made=0}
local function al(M,rows)if M.rows~=rows or M.keys==nil then return false end
local ak,j=M.sig,0
for i=1,#rows do
local r=rows[i]
local card=r.mapCard
if type(card)=="table"and r.key~=nil then
if ak[j+1]~=r.key or ak[j+2]~=card or ak[j+3]~=(card.name or false)or ak[j+4]~=(card.tags or false)or ak[j+5]~=(card.on and true or false)then
return false
end
j=j+5
end
end
if j~=#ak then return false end
if M.random~=nil and M.random~=OF.lang.t("Random")then return false end
return true
end
function G.cards_of(rows)
local M=G.memo
if rows~=nil and al(M,rows)then return M.keys,M.cards,M.mine end
local keys,aA,mine=G.make_cards(rows)if rows~=nil then
local O={}for _,r in ipairs(rows)do
local card=r.mapCard
if type(card)=="table"and r.key~=nil then
O[#O+1]=r.key
O[#O+1]=card
O[#O+1]=card.name or false
O[#O+1]=card.tags or false
O[#O+1]=card.on and true or false
end
end
M.rows,M.keys,M.cards,M.mine,M.sig=rows,keys,aA,mine,O
M.random=#keys>=G.MIN and OF.lang.t("Random")or nil
end
M.made=M.made+1
return keys,aA,mine
end
function G.make_cards(rows)
local keys,P,mine,ad={},{},nil,false
for _,r in ipairs(rows or{})do
local card=r.mapCard
if type(card)=="table"and r.key~=nil then
keys[#keys+1]=r.key
P[#P+1]={name=card.name,level=card.level,area=card.area,tags=card.tags,tone=card.tone,art=card.art,hack=card.hack,ours=card.ours}if card.on then mine=#P end
if card.noRandom then ad=true end
end
end
if#keys>=G.MIN and not ad then
keys[#keys+1]=G.RANDOM
P[#P+1]={name=OF.lang.t("Random"),random=true,tags=OF.lang.t("one of these maps")}end
return keys,P,mine
end
G.RANDOM="mapgrid:random"
function G.random_index(count,t)if count<=0 then return nil end
local aM=(math.floor(t or now())*1103515245+12345)%2147483648
return(aM//65536)%count+1
end
G.COPIES={quick=true,find=true,search=true,active=true}
function G.offer(panel,rows)if type(rows)~="table"or G.COPIES[panel.page]then return false end
local keys=G.cards_of(rows)if#keys<G.MIN then return false end
for i,r in ipairs(rows)do
if type(r.mapCard)=="table"then
local aq=r.mapCard.art=="travel"
local aH=panel.with_key(panel.with_help(panel.row(OF.lang.t("See every map as a grid..."),255,255,255,
function()G.open(panel)end),aq and OF.lang.t("every place on this page, with its picture")or OF.lang.t("every map this mode can use, with its picture")),"mapgrid:door")aH.notAShortcut=true
local at=i
if aq and i>1 and rows[i-1].action==nil and rows[i-1].mapCard==nil then at=i-1 end
table.insert(rows,at,aH)return true
end
end
return false
end
function G.open(panel)panel=panel or OF.panel
local _,aB,mine=G.cards_of(panel.rows)if#aB==0 then return false end
G.S={page=panel.page,selected=mine or 1,first=0,at=now()}G.warm_shown(aB,G.S.selected)aj("open")return true
end
G.kept=nil
function G.stash(S)
local panel=OF.panel
if S==nil or panel==nil or not G.TRAVEL_MODES[panel.levelMode]then return false end
local keys,aN=G.cards_of(panel.rows)
local card=aN[S.selected]if card==nil or card.art~="travel"then return false end
G.kept={page=S.page,group=panel.group,mode=panel.levelMode,key=keys[S.selected],first=S.first}return true
end
function G.restore(panel)
local k=G.kept
G.kept=nil
panel=panel or OF.panel
if k==nil or panel==nil or panel.page~=k.page or panel.group~=k.group or panel.levelMode~=k.mode then
return false
end
local keys,aC,mine=G.cards_of(panel.rows)if#aC==0 then return false end
local at=nil
for i=1,#keys do
if keys[i]==k.key then at=i break end
end
G.S={page=panel.page,selected=at or mine or 1,first=k.first or 0,at=now()}G.warm_shown(aC,G.S.selected)return true
end
function G.close(aO,menu)if G.S==nil then return false end
if menu then G.stash(G.S)else G.kept=nil end
if not menu and G.holds_rows()then OF.panel.dirty=true end
G.S=nil
if not aO then aj("back")end
return true
end
function G.is_open()
local panel=OF.panel
if G.S==nil then return false end
if panel==nil or not panel.open then G.S=nil return false end
if G.S.page~=panel.page then G.S=nil return false end
return true
end
function G.holds_rows()if G.S==nil or not G.is_open()then return false end
local panel=OF.panel
return panel.page=="levels"and G.TRAVEL_MODES[panel.levelMode]==true
end
function G.pick(i)
local panel=OF.panel
local keys=G.cards_of(panel.rows)
local key=keys[i]if key==G.RANDOM then
key=keys[G.random_index(#keys-1)or 0]end
if key==nil then return false end
for index,r in ipairs(panel.rows or{})do
if r.key==key then
local S=G.S
G.S=nil
G.kept=nil
if r.action==nil then aj("denied")return false end
panel.cursor=index
aj("choose")if OF.util.asks(OF.shortcuts,"used")then OF.shortcuts.used(panel.page,r)end
G.stash(S)panel.run(r.action)if panel.open then G.kept=nil end
return true
end
end
return false
end
local function T(count)if OF.edgegrid==nil then return 1 end
return OF.edgegrid.map_cols(count)end
local function move(step,count)
local S=G.S
local to=math.max(1,math.min(count,S.selected+step))if to~=S.selected then
S.selected=to
aj("move")end
end
function G.input(m,input,U,N)if not G.is_open()then return false end
local panel=OF.panel
local _,aP=G.cards_of(panel.rows)
local n=#aP
if n==0 then G.close(true)return false end
local av=T(n)if N(R_JPAD)then move(1,n)elseif N(L_JPAD)then move(-1,n)elseif N(D_JPAD)then move(av,n)elseif N(U_JPAD)then move(-av,n)end
local ae=input.stick_step(m)if ae~=0 then move(ae*av,n)end
if type(panel.stick_slide)=="function"then
local aw=panel.stick_slide(m)if aw~=nil and aw~=0 then move(aw,n)end
end
if U(A_BUTTON)then G.pick(G.S.selected)elseif U(B_BUTTON)then G.close()elseif U(START_BUTTON)then panel.close()end
return true
end
local function inside(r,x,y)return r~=nil and x>=r.x and x<=r.x+r.w and y>=r.y and y<=r.y+r.h
end
function G.render(aI,aJ,aG,ag,moved)if not G.is_open()then return false end
G.frame=G.frame+1
if OF.edgegrid==nil then return false end
local panel=OF.panel
local _,aD,mine=G.cards_of(panel.rows)
local S=G.S
local aQ,first=OF.edgegrid.map_grid(aD,{selected=S.selected,mine=mine,first=S.first},now()-S.at)S.first=first or S.first
G.warm_ahead(aD,S.first)for i,r in pairs(aQ or{})do
if inside(r,aI,aJ)then
if moved and S.selected~=i then S.selected=i aj("move")end
if aG then G.pick(i)return true end
end
end
if ag then G.close()end
return true
end
G.ALL="Every map"G.OWN_ART={}if LEVEL_TTC~=nil then G.OWN_ART[tostring(LEVEL_TTC)..".1"]=true end
G.TRAVEL_MODES={self=true,everyone=true,selected=true,player=true}G.LOADS_PER_FRAME=3
G.frame=G.frame or 0
G.loads={frame=-1,n=0}G.hackShips=nil
function G.hack_ships(name)if G.hackShips==nil then
local ships={}
local mods=rawget(_G,"gActiveMods")if mods~=nil and type(get_mod_files)=="function"and OF.romhack~=nil then
for index=0,63 do
local mod=mods[index]if mod==nil then break end
if OF.romhack.declares(mod.incompatible)then
local ok,files=pcall(get_mod_files,mod,"textures")for _,path in ipairs(ok and type(files)=="table"and files or{})do
local base=string.match(tostring(path),"([^/\\]+)%.tex$")if base~=nil then ships[base]=true end
end
end
end
end
G.hackShips=ships
end
return G.hackShips[name]==true
end
function G.hack_painting(level,area)
local ax=OF.util
local key=ax.vanilla_art_of_place(level,area)
local course=key~=nil and ax.VANILLA_ART_BY_KEY[key]or nil
local ah=course~=nil and ax.PAINTINGS[course]or nil
if ah==nil then return nil end
if G.hack_ships(ah.top)and G.hack_ships(ah.bottom)then return key end
return nil
end
function G.hack_replaced(level)
local rh=OF.romhack
if type(level)~="number"or level>=(LEVEL_COUNT or 39)or rh==nil then return false end
if type(rh.active)~="function"or not rh.active()then return false end
return rh.engine_vanilla(rh.level_of(level))==false
end
function G.travel_card(entry,group)
local aE=OF.hud
if aE~=nil then
aE.CARD_ART=aE.CARD_ART or{}aE.CARD_ART.travel=G.draw_travel
end
local card={name=entry.name,level=entry.level,area=entry.area or 1,art="travel",tags=group~=nil and OF.lang.t(group)or nil,noRandom=true}if entry.level~=nil and G.OWN_ART[tostring(entry.level).."."..tostring(entry.area or 1)]then
card.ours=true
end
if G.hack_replaced(entry.level)then
card.hack=G.hack_painting(entry.level,entry.area)card.level=nil
end
return card
end
local function X(first,count)
local ay=T(count)
local rows=OF.edgegrid~=nil and OF.edgegrid.MAP.rows or 2
return(first or 0)*ay+1,((first or 0)+rows)*ay,ay*rows
end
local function aa(card)if card==nil or card.art~="travel"or card.hack~=nil or card.level==nil then return false end
return OF.util.warm_place_painting(card.level,card.area or 1,card.ours)end
function G.warm_shown(ab,az)if OF.util==nil or type(OF.util.warm_place_painting)~="function"then return 0 end
local aT=T(#ab)
local rows=OF.edgegrid~=nil and OF.edgegrid.MAP.rows or 2
local first=math.floor(math.floor(((az or 1)-1)/aT)/rows)*rows
local a,b=X(first,#ab)
local n=0
for i=a,math.min(b,#ab)do
if aa(ab[i])then n=n+1 end
end
return n
end
function G.warm_ahead(am,first)if OF.util==nil or type(OF.util.warm_place_painting)~="function"then return 0 end
local L=G.loads
if L.frame~=G.frame then L.frame,L.n=G.frame,0 end
local a,b,per=X(first,#am)
local n=0
for _,from in ipairs({b+1,a-per})do
for i=math.max(1,from),math.min(#am,from+per-1)do
if L.n>=G.LOADS_PER_FRAME then return n end
if aa(am[i])then
L.n=L.n+1
n=n+1
end
end
end
return n
end
function G.draw_travel(x,y,w,h,ao,card)
local ai=OF.util
if card.hack~=nil then
return ai.draw_vanilla_painting(card.hack,x+(w-h)/2,y,h/64,ao)==true
end
if card.level==nil then return false end
if not card.ours and ai.vanilla_art_of_place(card.level,card.area)==nil
and not ai.has_painting_for_place(card.level,card.area)then
return G.draw_made(x,y,w,h,ao,card)end
local aR=ai.painting_ready(card.level,card.area,card.ours)if not aR then
local L=G.loads
if L.frame~=G.frame then L.frame,L.n=G.frame,0 end
if L.n>=G.LOADS_PER_FRAME then return true end
L.n=L.n+1
if not card.ours then return false end
end
if card.ours then
local aK=math.min(w,h)return ai.painting_for_place(card.level,card.area or 1,x+(w-aK)/2,y,aK/64,ao,true)==true
end
return false
end
G.MADE_TONES={sand={sky={120,176,232},haze={250,222,168},a={232,200,132},b={206,170,104}},grass={sky={96,160,236},haze={200,230,250},a={104,178,76},b={78,150,60}},stone={sky={120,150,200},haze={226,214,196},a={170,160,148},b={140,130,120}},snow={sky={150,184,226},haze={236,244,252},a={240,246,252},b={206,220,236}},studio={sky={228,228,236},haze={250,250,252},a={236,236,240},b={214,214,222}},tiles={sky={70,110,190},haze={190,210,236},a={178,172,160},b={150,144,134}},}G.MADE_WORDS={{"sand","sand"},{"court","sand"},{"grass","grass"},{"stadium","grass"},{"stone","stone"},{"snow","snow"},{"studio","studio"},{"tiles","tiles"}}
function G.made_tones(name)
local low=string.lower(OF.util.asks(OF.util,"plain")and OF.util.plain(tostring(name or""))or tostring(name or""))for _,w in ipairs(G.MADE_WORDS)do
if string.find(low,w[1],1,true)~=nil then return G.MADE_TONES[w[2]],w[2]end
end
local h=7
for i=1,#low do h=(h*31+string.byte(low,i))%65521 end
local aU=h%360
local function ap(k,light)
local c={}for j,off in ipairs({0,120,240})do
local d=math.abs(((aU+off)%360)-180)/180
c[j]=math.floor(light+k*d)end
return c
end
return{sky=ap(110,90),haze=ap(50,190),a=ap(90,120),b=ap(80,95)},"dealt"end
local function J(r,g,b,a,x,y,w,h)djui_hud_set_color(r,g,b,a)djui_hud_render_rect(x,y,w,h)end
function G.draw_made(x,y,w,h,aF,card)if djui_hud_render_rect==nil or djui_hud_set_color==nil then return false end
local aL=G.made_tones(card~=nil and card.name or"")
local s=math.min(w,h)
local ox,a=x+(w-s)/2,math.floor(aF==nil and 255 or aF)
local R=s*0.52
for i=0,7 do
local k=i/7
J(math.floor(aL.sky[1]+(aL.haze[1]-aL.sky[1])*k),math.floor(aL.sky[2]+(aL.haze[2]-aL.sky[2])*k),math.floor(aL.sky[3]+(aL.haze[3]-aL.sky[3])*k),a,ox,y+R*i/8,s,R/8+1)end
J(255,255,255,math.floor(a*0.8),ox+s*0.14,y+s*0.14,s*0.26,s*0.05)J(255,255,255,math.floor(a*0.8),ox+s*0.20,y+s*0.11,s*0.12,s*0.04)J(255,255,255,math.floor(a*0.7),ox+s*0.58,y+s*0.26,s*0.22,s*0.04)
local rows,top=6,y+R
local aS=s-R
local at=0
for r=0,rows-1 do
local aV=aS*(r+1)/(rows*(rows+1)/2)
local n=12-r*2
if n<3 then n=3 end
local tw=s/n
for k=0,n-1 do
local c=((r+k)%2==0)and aL.a or aL.b
J(c[1],c[2],c[3],a,ox+k*tw,top+at,tw+0.5,aV+0.5)end
at=at+aV
end
local f=math.max(1,s*0.03)J(70,50,30,a,ox,y,s,f)J(70,50,30,a,ox,y+s-f,s,f)J(70,50,30,a,ox,y,f,s)J(70,50,30,a,ox+s-f,y,f,s)return true
end
