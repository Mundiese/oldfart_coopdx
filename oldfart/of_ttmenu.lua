OF=OF or{}
OF.ttmenu=OF.ttmenu or{}
local M=OF.ttmenu
local function J()return OF.ttcore end
local floor,U,min,aq=math.floor,math.max,math.min,math.abs
M.FAMILY_WORD={card="Cards",dice="Dice and the wheel",board="Boards"}M.STAKE_WORD={chips="Plays for play chips (the house's, never coins)",coins="Plays for coins of your purse - the house takes nothing",}M.ROW_H=34
M.SHEET_H=30
M.TOAD_REACH=150
M.BROWSE_FAR=260
M.S={peek=nil,peekGame=nil,browse=nil,stick=false}
local function G(c,bit)return OF.util.has_flag(c.buttonPressed or 0,bit)end
function M.list(n)
local v=J().venue_of(n)if v==nil then return{}end
return J().games_for(v.key)end
local function ah(list,key)for k,d in ipairs(list)do if d.key==key then return k end end
return 1
end
local function O(t)
local c=0
if t==nil then return 0 end
for k=1,t.n do if t.seats[k]~=nil and t.st[k]~="h"then c=c+1 end end
return c
end
M.seated_count=O
function M.players_word(aI)
local lo,hi=aI.seats[1]or 1,aI.seats[2]or aI.seats[1]or 1
if lo==hi then return OF.lang.fill("@ players",tostring(lo))end
return OF.lang.fill("@-@ players",tostring(lo),tostring(hi))end
function M.sheet_input(c)
local S=M.S
if G(c,U_CBUTTONS or 0x0008)then S.sheetTop=U(1,(S.sheetTop or 1)-2)end
if G(c,D_CBUTTONS or 0x0004)then S.sheetTop=min(S.sheetMax or 1,(S.sheetTop or 1)+2)end
end
function M.input(n,t,i,c,dx,dy)
local mine=t.st[i]
local S=M.S
M.sheet_input(c)if G(c,A_BUTTON or 0x8000)and(mine=="w"or mine=="r")then
J().ask(n,"ready",mine=="r"and 0 or 1)end
if t.cap==i then
S.peek=nil
if dy~=0 then J().ask(n,"game",-dy)end
if dx~=0 then J().ask(n,"rs",dx)end
if G(c,Z_TRIG or 0x2000)then
if M.ai_count(t)>0 then J().ask(n,"ailvl",1)elseif t.def~=nil and t.def.family=="board"then J().ask(n,"stake",1)end
end
local aZ=M.ai_word(n,t)if aZ~=nil and G(c,L_TRIG or 0x0020)then J().ask(n,"fill",aZ.add and 1 or-1)end
return
end
if S.peekGame~=t.game then S.peek,S.peekGame=nil,t.game end
if dy~=0 then
local list=M.list(n)
local at=S.peek or ah(list,t.game)S.peek=(at-1-dy)%U(1,#list)+1
end
end
function M.ai_word(n,t)
local v=n~=nil and J().venue_of(n)or nil
if v==nil or v.managed or t==nil then return nil end
local ak,aV=0,0
for k=1,t.n do
local g=t.seats[k]if g~=nil then
ak=ak+1
if g>=J().K.STANDIN then aV=aV+1 end
end
end
local aJ=t.def
local most=min(t.n,aJ~=nil and(aJ.seats[2]or aJ.seats[1])or t.n)if ak<most then return{add=true,word=OF.lang.t("Add an AI player")}end
if aV>0 then return{add=false,word=OF.lang.t("Send the AI players away")}end
return nil
end
function M.ai_count(t)
local aW=0
for k=1,t.n do
local g=t.seats[k]if g~=nil and g>=J().K.STANDIN then aW=aW+1 end
end
return aW
end
function M.hints(t,i)
local out={}
local mine=t.st[i]if mine=="w"or mine=="r"then out[#out+1]={"A",mine=="r"and OF.lang.t("Not ready")or OF.lang.t("Ready")}end
if t.cap==i then
out[#out+1]={"Stick",OF.lang.t("Game and rules")}if M.ai_count(t)>0 then
out[#out+1]={"Z",OF.lang.fill("AI level: @",OF.lang.t(J().K.AI_LEVELS[t.aiLvl or 2]or"Normal"))}elseif t.def~=nil and t.def.family=="board"then out[#out+1]={"Z",OF.lang.t("Friendly stake")}end
local a_=M.ai_word(J().my_seat(),t)if a_~=nil then out[#out+1]={"L",a_.word}end
else
out[#out+1]={"Stick",OF.lang.t("Look through the games")}end
if(M.S.sheetMax or 1)>1 then out[#out+1]={"camera",OF.lang.t("Scroll the rules")}end
return out
end
local function X(aK,x,y,h,first,ae,total)if total<=ae then return end
aK.rect(x,y,4,h,"ink2",60)
local th=U(18,floor(h*ae/total))
local ty=y+floor((h-th)*(first-1)/U(1,total-ae))aK.rect(x-1,ty,6,th,"gold",230)if OF.util.asks(aK,"chevron")then
if first>1 then aK.chevron(x+2,y-4,-math.pi/2,8,3,"gold",220)end
if first+ae-1<total then aK.chevron(x+2,y+h+4,math.pi/2,8,3,"gold",220)end
end
end
local function av(aw,list,ax,ai,count,x,y,w,h)
local rows,aL,focus={},nil,1
for _,aB in ipairs(list)do
if aB.family~=aL then
aL=aB.family
rows[#rows+1]={head=M.FAMILY_WORD[aL]or"Games",h=28}end
rows[#rows+1]={def=aB,h=M.ROW_H}if aB.key==(ai or ax)then focus=#rows end
end
local function fits(first)
local used,aM=0,first-1
for k=first,#rows do
if used+rows[k].h>h then break end
used,aM=used+rows[k].h,k
end
return aM
end
local first=1
if fits(1)<#rows then
local al=0
first=focus
while first>1 and al+rows[first-1].h<=h/2-M.ROW_H do
first=first-1
al=al+rows[first].h
end
if first>1 and rows[first-1].head~=nil and rows[first].head==nil then first=first-1 end
while first>1 and fits(first-1)==#rows do first=first-1 end
end
local az=fits(first)
local cy=y
local rw=(az-first+1<#rows)and w-14 or w
for k=first,az do
local r=rows[k]if r.head~=nil then
aw.text_mid(OF.lang.t(r.head),x+14,cy+14,"caption","ink2",255,"left")else
local ay=r.def
local aR=ay.key==ax
local need=ay.seats[1]or 1
local short=count<need
local aC=short and 130 or 255
if aR then
aw.plate(x,cy,rw,M.ROW_H-4,{strip="gold",lit=true})elseif ay.key==ai then
aw.plate(x,cy,rw,M.ROW_H-4,{strip="info"})end
local aN=short and OF.lang.fill("needs @+",tostring(need))or M.players_word(ay)
local name=OF.lang.t(ay.name)if OF.util.asks(aw,"fit")then name=aw.fit(name,"body",floor(rw*0.62))end
aw.text_mid(name,x+16,cy+(M.ROW_H-4)/2,"body",aR and"gold"or"ink",aC,"left")aw.text_mid(aN,x+rw-12,cy+(M.ROW_H-4)/2,"caption",short and"warn"or"ink2",aC,"right")end
cy=cy+r.h
end
X(aw,x+w-6,y+4,h-8,first,az-first+1,#rows)return cy
end
local function am(H2,N,rs,aD,x,y,w,h,aE)
local row=N.rulesets[rs]or N.rulesets[1]
local T=y+8
local thumb=N.thumb~=nil and H2.art("of_tt_thumb_"..N.thumb)or nil
if thumb~=nil and type(djui_hud_render_texture_tile)=="function"then
local pw,ph=256,144
local tw,a1=192,108
local restore=djui_hud_get_filter~=nil and djui_hud_get_filter()or nil
if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
djui_hud_set_color(255,255,255,255)djui_hud_render_texture_tile(thumb,x+w-tw-8,T,tw*ph/(pw*pw),a1/ph,0,0,pw,ph)if djui_hud_set_filter~=nil and restore~=nil then djui_hud_set_filter(restore)end
end
H2.text_mid(OF.lang.t(N.name),x+12,T+18,"heading","gold",255,"left")T=T+44
local aa=OF.lang.t(row.name)if#N.rulesets>1 then
aa=OF.lang.fill("Rules: @ - @",OF.lang.t(row.name),OF.lang.fill("@ of @",tostring(rs),tostring(#N.rulesets)))else
aa=OF.lang.fill("Rules: @",aa)end
H2.text_mid(aa,x+12,T+12,"body","ink2",255,"left")T=T+30
H2.text_mid(M.players_word(N),x+12,T+12,"body","ink2",255,"left")T=T+40
local room=w-24
local bottom=y+h-70
local lines={}for _,line in ipairs(row.sheet or{})do
for _,l in ipairs(H2.wrap(OF.lang.t(line),"body",room-10,4))do lines[#lines+1]=l end
end
local ag=U(1,floor((bottom-T)/M.SHEET_H)+1)
local S=M.S
local key=N.key.."/"..tostring(rs)if S.sheetKey~=key then S.sheetKey,S.sheetTop=key,1 end
S.sheetMax=U(1,#lines-ag+1)S.sheetTop=U(1,min(S.sheetTop or 1,S.sheetMax))
local aX=T
for k=S.sheetTop,min(#lines,S.sheetTop+ag-1)do
H2.text_mid(lines[k],x+12,T+12,"body","ink",255,"left")T=T+M.SHEET_H
end
X(H2,x+w-6,aX,ag*M.SHEET_H-6,S.sheetTop,ag,#lines)
local ad
if N.purse~=nil then
ad=OF.lang.t(M.STAKE_WORD[N.purse]or M.STAKE_WORD.coins)elseif N.family=="board"then
ad=(aD or 0)>0 and OF.lang.fill("Friendly stake: @ coins each - the winner takes them",tostring(aD))or OF.lang.t("Friendly stake: none")if aE then ad=ad.."  (Z)"end
end
if ad~=nil then
H2.rect(x+12,y+h-62,w-24,1,"gold",120)H2.text_mid(ad,x+12,y+h-40,"body","gold",255,"left")end
end
local function ao(aO,n,t,x,y,w)
local cells={}for k=1,t.n do
local g=t.seats[k]if g~=nil then cells[#cells+1]=k end
end
if#cells==0 then return end
local cw=floor(w/U(1,#cells))for j,k in ipairs(cells)do
local cx=x+(j-1)*cw
local st=t.st[k]
local ap=st=="r"aO.plate(cx+4,y,cw-8,56,{strip=ap and"good"or nil,lit=ap})
local name=aO.fit(J().name_of(t.seats[k]),"body",cw-28)aO.text_mid(name,cx+16,y+17,"body","ink",255,"left")
local word
if st=="r"then word=OF.lang.t("Ready")elseif st=="h"then word=OF.lang.t("Left - seat kept")elseif st=="n"then word=OF.lang.t("Next game")else word=OF.lang.t("Not ready")end
if t.cap==k then word=OF.lang.fill("@ - captain",word)end
aO.text_mid(word,cx+16,y+40,"caption",ap and"good"or"ink2",255,"left")end
end
local function frame(sw,sh)
local w=min(sw-2*40,1180)
local x=floor((sw-w)/2)
local y=floor(sh*0.13)
local h=floor(sh*0.62)return x,y,w,h
end
local function ab(aF,n,t,a2,a3,P,aj,a4,aP,title,aG)
local list=M.list(n)
local x,y,w,h=frame(a2,a3)aF.plate(x,y,w,h,{strip="gold"})aF.text_mid(title,x+24,y+26,"heading","gold",255,"left")
local sub=OF.lang.fill("Table @",tostring(J().venue_of(n)~=nil and select(2,J().venue_of(n))or n))aF.text_mid(sub,x+w-24,y+26,"body","ink2",255,"right")
local lw=floor(w*0.38)
local top=y+56
av(aF,list,P,aj,O(t),x+12,top,lw,h-70)
local R=aj or P
local aS=J().GAMES[R or""]if aS~=nil then
local a0=x+lw+28
aF.rect(a0-10,top,1,h-70,"gold",90)am(aF,aS,R==P and a4 or 1,R==P and aP or 0,a0,top,w-lw-40,h-62,aG and R==P)end
return x,y,w,h
end
function M.hud(n,t,i,aQ,a5,a6)
local S=M.S
local aA=nil
if t.cap~=i and S.peek~=nil and S.peekGame==t.game then
local d=M.list(n)[S.peek]if d~=nil and d.key~=t.game then aA=d.key end
end
local aH=t.cap>0 and t.seats[t.cap]~=nil and J().name_of(t.seats[t.cap])or"?"
local title=OF.lang.t("Luigi's games")
local x,y,w,h=ab(aQ,n,t,a5,a6,t.game,aA,t.rs,t.stake,title,t.cap==i)if aA~=nil then
aQ.text_mid(OF.lang.fill("@ picks the game",aH),x+w-24,y+h-18,"caption","info",255,"right")end
if t.gid>0 and t.def~=nil then
aQ.text_mid(OF.lang.fill("Again? @ is lit - A when you are ready",OF.lang.t(t.def.name)),x+24,y+h-18,"caption","good",255,"left")end
ao(aQ,n,t,x,y+h+10,w)end
function M.toad_in_reach(m)if m==nil or m.heldObj~=nil then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)then return nil end
if OF.util.has_flag(m.action or 0,ACT_FLAG_SWIMMING or 0x2000)then return nil end
if OF.util.asks(OF.cabinet,"at")and OF.cabinet.at(0)then return nil end
local best,bd=nil,M.TOAD_REACH*M.TOAD_REACH
for _,n in ipairs(J().here())do
local d=J().dealer_spot(n)if d~=nil and aq(m.pos.y-d.y)<150 then
local dd=(m.pos.x-d.x)^2+(m.pos.z-d.z)^2
if dd<bd then best,bd=n,dd end
end
end
return best
end
function M.use_label(m)if M.S.browse~=nil then return nil end
local n=M.toad_in_reach(m)if n==nil then return nil end
local d=J().dealer_spot(n)return{x=d.x,y=d.y,z=d.z,word="Luigi's games",glyph="jump"}end
function M.browse_frame(m,c)
local S=M.S
if S.browse==nil then
if not G(c,A_BUTTON or 0x8000)then return false end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then return false end
local n=M.toad_in_reach(m)if n==nil then return false end
if OF.util.asks(OF.input,"take")then OF.input.take(m,A_BUTTON or 0x8000)end
local t=J().view(n)
local list=M.list(n)S.browse={n=n,at=ah(list,t~=nil and t.game or(list[1]~=nil and list[1].key or"")),rs=1}S.stick=true
return true
end
local b=S.browse
local d=J().dealer_spot(b.n)if d==nil or(m.pos.x-d.x)^2+(m.pos.z-d.z)^2>M.BROWSE_FAR*M.BROWSE_FAR or G(c,B_BUTTON or 0x4000)then
if OF.util.asks(OF.input,"take")then OF.input.take(m,B_BUTTON or 0x4000)end
S.browse=nil
if OF.util.asks(OF.input,"freeze")then OF.input.freeze(m)end
return true
end
local list=M.list(b.n)
local sx,sy=c.stickX or 0,c.stickY or 0
local dx,dy=0,0
if aq(sx)>45 or aq(sy)>45 then
if not S.stick then
if aq(sx)>=aq(sy)then dx=sx>0 and 1 or-1 else dy=sy>0 and 1 or-1 end
end
S.stick=true
else
S.stick=false
end
M.sheet_input(c)if dy~=0 then
b.at=(b.at-1-dy)%U(1,#list)+1
b.rs=1
end
local aT=list[b.at]if dx~=0 and aT~=nil then b.rs=(b.rs-1+dx)%#aT.rulesets+1 end
if G(c,Y_BUTTON or 0x0080)then
if OF.util.asks(OF.input,"take")then OF.input.take(m,Y_BUTTON or 0x0080)end
local t=J().view(b.n)
local free=nil
for k=1,(J().spot(b.n)or{seats=0}).seats do
if t==nil or t.seats[k]==nil then free=k break end
end
S.browse=nil
if free~=nil then J().ask(b.n,"sit",free)end
if OF.util.asks(OF.input,"freeze")then OF.input.freeze(m)end
return true
end
if OF.util.asks(OF.input,"freeze")then OF.input.freeze(m)end
return true
end
function M.browse_hud(aY,a7,a8)
local b=M.S.browse
if b==nil then return false end
local list=M.list(b.n)
local aU=list[b.at]if aU==nil then return false end
local t=J().view(b.n)
local x,y,w,h=ab(aY,b.n,t,a7,a8,aU.key,nil,b.rs,0,OF.lang.t("Luigi's games"),false)
local now=t~=nil and t.def~=nil and t.state~="O"and OF.lang.fill("This table: @",OF.lang.t(t.def.name))or OF.lang.t("This table is free")aY.text_mid(now,x+w-24,y+h-18,"caption","info",255,"right")aY.hints({{"Stick",OF.lang.t("Games and rules")},{"Y",OF.lang.t("Sit down")},{"B",OF.lang.t("Close")}})return true
end
function M.browsing()return M.S.browse~=nil end
hook_event(HOOK_ON_LEVEL_INIT,function()M.S.browse,M.S.peek=nil,nil
end)
function M.ready()return true
end
