local ad=OF.bind("get_global_timer",0)
OF=OF or{}
OF.ttdraw=OF.ttdraw or{}
local D=OF.ttdraw
local O=OF.tablekit
local floor,aa,min,ah,aJ,pi,a5,ax=math.floor,math.max,math.min,math.sin,math.cos,math.pi,math.abs,math.sqrt
local function G()return OF.ttcore end
local function J()return ad()or 0 end
D.MODEL_K=0.25
D.TABLE_TOP=52
D.LAMP_UP=300
D.LAMP_FAR=20000
D.REST_FAR=1800
D.SEAT_TOP={30,35,31,47,30}D.STOOL_TOP=30
D.STANDIN_BODIES={{"E_MODEL_WARIO",4},{"E_MODEL_TOAD_PLAYER",2},{"E_MODEL_WALUIGI",3},{"E_MODEL_MARIO",0}}D.SIT_CLIP="of_ls_sit"D.SOUNDS={sit={file="sound/of_ct_knock.ogg",gain=0.6,fallback="SOUND_MENU_CHANGE_SELECT"},move={file="sound/of_ct_chips.ogg",gain=0.9,fallback="SOUND_GENERAL_COIN"},card={file="sound/of_ct_card.ogg",gain=0.8,fallback="SOUND_MENU_CHANGE_SELECT"},shuffle={file="sound/of_ct_shuffle.ogg",gain=0.8,fallback="SOUND_MENU_CLICK_FILE_SELECT"},dice={file="sound/of_ct_dice.ogg",gain=1.0,fallback="SOUND_GENERAL_BOX_LANDING"},win={file="sound/of_ct_win.ogg",gain=0.9,fallback="SOUND_MENU_STAR_SOUND"},call={file="sound/of_ct_call.ogg",gain=1.0,fallback="SOUND_MENU_CAMERA_BUZZ"},chips={file="sound/of_ct_chips.ogg",gain=0.9,fallback="SOUND_GENERAL_COIN"},knock={file="sound/of_ct_knock.ogg",gain=0.8,fallback="SOUND_ACTION_HIT"},wheel={file="sound/of_ct_wheel.ogg",gain=0.8,fallback="SOUND_ENV_ELEVATOR1"},ball={file="sound/of_ct_ball.ogg",gain=0.9,fallback="SOUND_GENERAL_BOING1"},}D.WIN_CLIP,D.LOSE_CLIP="of_ls_win","of_ls_lose"D.REACT=75
D.DEALER_MODEL="E_MODEL_LUIGI"D.DEALER_CT=1
D.DEALER_SIT,D.DEALER_REACH="of_ls_sit","of_ls_reach"D.SEAT_TONE={{214,48,48},{246,200,40},{70,140,230},{80,190,110},{190,100,220},{240,140,50},{90,200,210},{230,230,230}}D.GOLD={236,196,70}
local bl={}
function D.model(geo,fallback)if geo==nil then return fallback end
if bl[geo]==nil then bl[geo]=OF.util.optional("smlua_model_util_get_id",nil,geo)or false end
return bl[geo]or fallback
end
D.FELT_COL="of_ct_felt_col"D.FELT_NEAR=700
D.felts={}
local function aK(o)if o==nil then return end
o.oInteractType=0
o.oIntangibleTimer=-1
o.oDrawingDistance=9000
o.oCollisionDistance=600
end
do
local hb=(OF.shadowed~=nil and OF.shadowed.hook_behavior)or rawget(_G,"hook_behavior")if type(hb)=="function"then
local ok,id=pcall(hb,nil,OBJ_LIST_SURFACE or 9,false,aK,nil,"of table felt")if ok then D.FELT_BHV=id end
end
if D.FELT_BHV~=nil and type(OF.cabinet)=="table"and type(OF.cabinet.solid_kind)=="function"then
OF.cabinet.solid_kind(D.FELT_BHV,D.FELT_NEAR,D.FELT_COL,nil,D.MODEL_K)end
end
D.pools={}
local function ay(n)
local p=D.pools[n]if p==nil then
p=O.props()D.pools[n]=p
end
return p
end
D.pool=ay
function D.put(n,name,geo,x,y,z,scale,yaw,bL,b3,bhv)
local o=ay(n):put(name,D.model(geo),x,y,z,scale,yaw,bhv)if o~=nil then
o.oFaceAnglePitch=floor(bL or 0)o.oFaceAngleRoll=floor(b3 or 0)end
return o
end
function D.at(n,lx,ly,lz,yaw)
local c=G().spot(n)if c==nil then return 0,0,0 end
local a=(yaw or c.yaw or 0)*pi/0x8000
local cu,sa=aJ(a),ah(a)return c.x+lx*cu+lz*sa,c.y+D.TABLE_TOP+ly,c.z-lx*sa+lz*cu
end
function D.yaw_between(n,a,b)
local c=G().spot(n)
local sa,sb=G().seat_spot(n,a),G().seat_spot(n,b)if c==nil or sa==nil then return c~=nil and c.yaw or 0 end
local bM,bN=sa.x-c.x,sa.z-c.z
if sb~=nil then bM,bN=bM-(sb.x-c.x),bN-(sb.z-c.z)end
if a5(bM)+a5(bN)<1 then return c.yaw or 0 end
return O.yaw_to(bM,bN)end
function D.move(fx,fy,fz,tx,c0,tz,cv,frames,b4)
local k=O.ease((cv or frames)/aa(1,frames or 1))return fx+(tx-fx)*k,fy+(c0-fy)*k+ah(k*pi)*(b4 or 0),fz+(tz-fz)*k,k
end
function D.toward(n,i,a6,bn,up)
local c=G().spot(n)if c==nil then return 0,0,0 end
local a=(c.yaw or 0)*pi/0x8000
local b5,b6=ah(a),aJ(a)
local s=nil
if i~=nil and i>0 then s=G().seat_spot(n,i)elseif i==-1 then s=G().dealer_spot(n)end
if s~=nil then
local dx,dz=s.x-c.x,s.z-c.z
local bo=ax(dx*dx+dz*dz)if bo>1 then b5,b6=dx/bo,dz/bo end
end
return c.x+b5*(a6 or 0)+b6*(bn or 0),c.y+D.TABLE_TOP+(up or 0),c.z+b6*(a6 or 0)-b5*(bn or 0)end
D.FELT_RIM=156
D.HAND_IN=43
D.HAND_W=60
function D.radius(n)
local _=n
return D.FELT_RIM-D.HAND_IN+60
end
function D.hand_gap(n,i,count)if count<=1 then return 0 end
local c,s=G().spot(n),G().seat_spot(n,i)
local key=i*100+count
if c~=nil and c.handGap~=nil and c.handGap[key]~=nil then return c.handGap[key]end
local width=D.HAND_W
if c~=nil and s~=nil then
local a=math.atan(s.x-c.x,s.z-c.z)
local near=pi
for k=1,c.seats or 0 do
local o=k~=i and G().seat_spot(n,k)or nil
if o~=nil then
local d=a5(((math.atan(o.x-c.x,o.z-c.z)-a)+pi)%(2*pi)-pi)if d<near then near=d end
end
end
local bO=D.FELT_RIM-D.HAND_IN
width=min(width,0.6*2*bO*ah(near/2)-18)end
local bZ=aa(4,min(12,width/(count-1)))if c~=nil then
c.handGap=c.handGap or{}c.handGap[key]=bZ
end
return bZ
end
function D.seat_hand(n,i,ai,up,most,back,bp,name)
local count=type(ai)=="number"and ai or#(ai or"")
local aj=min(count,most or 8)if aj<=0 then return 0 end
local sp=G().seat_spot(n,i)if sp==nil then return 0 end
local cw=D.hand_gap(n,i,aj)
local bP=D.FELT_RIM-D.HAND_IN-(back or 0)
local DK=bp~=nil and OF.tgdecks or nil
for k=1,aj do
local cx=type(ai)=="table"and ai[k]or nil
local x,y,z=D.toward(n,i,bP,(k-(aj+1)/2)*cw,0.5+(k-1)*O.CARD_STEP)
local nm=(name or("h"..i.."c"))..k
if DK~=nil then
DK.card(n,nm,bp,cx,x,y,z,sp.yaw,up,k>1 and O.FAN_ROLL or 0)else
D.card(n,nm,cx,x,y,z,sp.yaw,up,k>1 and O.FAN_ROLL or 0)end
end
return aj
end
function D.fall(cy,c1,cz,frames)
local k=O.clamp01((cz or frames)/aa(1,frames or 1))return cy+(c1-cy)*k*k,k
end
function D.cell(i,j,b7,rows,sq)return(i-(b7-1)/2)*sq,(j-(rows-1)/2)*sq
end
D.CARD_SIZE=1.5
local aL={"2","3","4","5","6","7","8","9","10","j","q","k","a"}
local aM={"s","h","d","c"}
function D.back_tag(n)return(n~=nil and n%2==0)and"_t"or""end
function D.card_geo(cA,n)if cA=="0"then return"of_ct_card_jk1"..D.back_tag(n).."_geo"end
local r,s=O.card(cA)if r==nil then return"of_ct_card_back"..D.back_tag(n).."_geo"end
return"of_ct_card_"..aL[r+1]..aM[s+1]..D.back_tag(n).."_geo"end
function D.card(n,name,c2,x,y,z,yaw,up,b8)
local face=c2
if up==false then face=nil end
local geo=D.card_geo(face,n)return D.put(n,name,geo,x,y,z,O.CARD_MODEL_K*D.CARD_SIZE,yaw,0,b8 or 0)end
D.FAN_GAP=11
function D.fan(n,name,a7,x,y,z,yaw,up)
local count=#a7
local a=(yaw or 0)*pi/0x8000
local c3,c4=aJ(a),-ah(a)for k=1,count do
local off=(k-(count+1)/2)*D.FAN_GAP
D.card(n,name..k,a7[k],x+c3*off,y+(k-1)*O.CARD_STEP,z+c4*off,yaw,up,k>1 and O.FAN_ROLL or 0)end
end
D.FLY,D.FLY_GAP=12,6
D.flights={}
function D.flight(n,name,x,y,z,from)
local key=n..":"..name
local f=D.flights[key]
local now=J()if f==nil then
local T=D.flightBatch
if T==nil or T.at~=now or T.n~=n then
T={at=now,n=n,k=0}D.flightBatch=T
end
f={at=now+T.k*D.FLY_GAP,fx=from~=nil and from.x or x,fy=from~=nil and from.y or y,fz=from~=nil and from.z or z,seen=now}T.k=T.k+1
D.flights[key]=f
end
f.seen=now
local k=now<f.at and 0 or O.ease((now-f.at)/D.FLY)return f.fx+(x-f.fx)*k,f.fy+(y-f.fy)*k+ah(k*pi)*26,f.fz+(z-f.fz)*k,k
end
function D.forget_flights()
local now=J()for key,f in pairs(D.flights)do
if now-f.seen>2 then D.flights[key]=nil end
end
end
function D.dealt(n,name,c5,x,y,z,yaw,from,b9,up)
local px,py,pz,k=x,y,z,1
if from~=nil then px,py,pz,k=D.flight(n,name,x,y,z,from)end
local o=D.card(n,name,c5,px,py,pz,yaw,up,0)if o~=nil then o.oFaceAngleRoll=floor((1-k)*0x8000)+(b9 or 0)end
return o
end
D.PILE_MOST=4
function D.stakes(n,name,ab,x,y,z,coins)ab=floor(ab or 0)if ab<=0 then return end
local bQ,ones=floor(ab/5),ab%5
local bq=coins and"of_ct_coins_geo"or"of_ct_chips_b_geo"
local br=coins and"of_ct_coins_geo"or"of_ct_chips_r_geo"
local k=0
local function a8(model,count)
local ox=(k%2)*9-4.5
local oz=floor(k/2)*9-4.5
local o=D.put(n,name..k,model,x+ox,y,z+oz,D.MODEL_K,0)if o~=nil then OF.util.optional("obj_scale_xyz",nil,o,D.MODEL_K,D.MODEL_K*count/5,D.MODEL_K)end
k=k+1
end
for _=1,min(bQ,D.PILE_MOST-(ones>0 and 1 or 0))do a8(bq,5)end
if ones>0 and k<D.PILE_MOST then a8(br,ones)end
end
local bs={}
function D.pile(n,name,count,x,y,z,yaw,bt)
local f=bs[n]if f==nil then
f=function(c6,model,c7,py,c8,scale,ca)return ay(n):put(c6,model,c7,py,c8,scale,ca)end
bs[n]=f
end
return O.put_pile_of_cards(f,name,count,x,y,z,yaw,D.model(D.card_geo(nil,n)),D.model("of_tt_deckblock"..D.back_tag(n).."_geo"),D.CARD_SIZE,bt)end
D.DIE_FACE={{0,0},{-0x4000,0},{0,0x4000},{0,-0x4000},{0x4000,0},{0x8000,0}}D.DIE_K=0.05*1.6
D.DIE_HALF=4*1.6
D.ROLL=30
function D.die(n,name,value,x,y,z,yaw,bu,red)
local f=D.DIE_FACE[value]or D.DIE_FACE[1]
local az,aY=f[1],f[2]
local up=0
if bu~=nil and bu<D.ROLL then
local k=1-bu/D.ROLL
az=az+floor(k*k*0x30000)aY=aY+floor(k*0x18000)up=a5(ah(k*pi*2.5))*14*k
end
return D.put(n,name,red and"of_tt_die_red_geo"or"of_tt_die_ivory_geo",x,y+D.DIE_HALF+up,z,D.DIE_K,yaw,az,aY)end
D.CARD_INK,D.BACK={26,24,38},{96,34,124}
function D.hud_card(bR,cB,x,y,w,U,bw,cC)
local h=floor(w*180/128)y=y-(bw or 0)U=U or 255
local r,s=O.card(cB)if cC then U=floor(U*0.45)end
if(bw or 0)>0 then bR.rect(x-3,y-3,w+6,h+6,D.GOLD,U)end
local cb=r~=nil and(s*13+r)or(cB=="0"and 52 or O.BACK_CELL)if O.draw_deck_cell(bR,"palace",cb,x,y,w,U)~=nil then return h end
bR.rect(x,y,w,h,r==nil and D.BACK or D.CARD_INK,U)if r~=nil then bR.text(O.RANKS[r+1],x+5,y+3,"body",O.SUIT_RED[s+1]and"bad"or"ink",U,"left")end
return h
end
function D.hud_cards(cD,a9,c9,y,w,ba,bb,aN,cursor,aO)
local count=#a9
if count==0 then return 0,0 end
ba=ba or 6
local step=w+ba
local total=count*step-ba
local x=floor(c9-total/2)
local h=0
for k=1,count do
local bx=(aN~=nil and aN[k])and 14 or 0
h=D.hud_card(cD,a9[k],x+(k-1)*step,y,w,bb,bx,aO~=nil and aO[k])if cursor==k then cD.rect(x+(k-1)*step,y+h+8-bx,w,6,D.GOLD,bb or 255)end
end
return total,h
end
D.HAND_W=84
function D.hand_base(da,db)return floor(db-da.MARGIN-214)end
function D.hand_bar(bz,aZ,aq,cE,dc,cursor,aP,aQ)
local count=#aq
D.seen_hand=nil
if count==0 then return 0,0 end
local bd=8
local w=aa(28,min(D.HAND_W,floor((cE*0.72-40+bd)/count)-bd))
local step=w+bd
local total=count*step-bd
local h=floor(w*180/128)
local base=D.hand_base(bz,dc)
local x=floor(cE/2-total/2)bz.plate(x-18,base-6,total+36,h+52,{strip="gold"})
local cF=OF.tgdecks
for k=1,count do
local bA=(aP~=nil and aP[k])and 14 or((cursor==k)and 8 or 0)
local b_=aQ~=nil and aQ[k]if aZ~=nil and cF~=nil then
cF.hud_card(bz,aZ,aq[k],x+(k-1)*step,base+14,w,255,bA,b_)else
D.hud_card(bz,aq[k],x+(k-1)*step,base+14,w,255,bA,b_)end
if cursor==k then bz.rect(x+(k-1)*step,base+14+h+6,w,6,D.GOLD,255)end
end
D.seen_hand={deck=aZ,cards=aq,cursor=cursor}return total,h
end
function D.draw_zoom(bj,bS,cc)
local v=D.seen_hand
if v==nil or not G().zoom_open()then return end
local k=v.cursor or((G().zoom_index()-1)%#v.cards+1)
local ch=v.cards[k]if ch==nil then return end
bj.rect(0,0,bS,cc,D.CARD_INK,170)
local w=floor(cc*0.62*128/180)
local h=floor(w*180/128)
local x,y=floor((bS-w)/2),floor(cc*0.07)bj.rect(x-6,y-6,w+12,h+12,D.GOLD,255)
local aA,help=nil,nil
if v.deck~=nil and OF.tgdecks~=nil then
OF.tgdecks.hud_card(bj,v.deck,ch,x,y,w,255)
local id=OF.tgdecks.id(ch)if id~=nil then
aA,help=OF.lang.t(OF.tgdecks.label(v.deck,id)),OF.tgdecks.help(v.deck,id)end
else
D.hud_card(bj,ch,x,y,w,255)end
local ty=y+h+34
if aA~=nil and aA~=""then
bj.text_mid(aA,bS/2,ty,"heading","gold",255,"center")ty=ty+34
end
if help~=nil then bj.text_mid(OF.lang.t(help),bS/2,ty,"body","ink",255,"center")end
end
D.LINE_FACE,D.LINE_H="heading",40
function D.line(cd,bB,y,dd,strip,ce)
local w=cd.ink_width(bB,D.LINE_FACE)+40
local x=floor((dd-w)/2)cd.plate(x,y,w,D.LINE_H,{strip=strip,lit=strip~=nil})cd.text_mid(bB,x+20,y+D.LINE_H/2,D.LINE_FACE,ce or"ink",255,"left")return w
end
function D.hand(de,bT,x,y,w,cG)
local h=0
for k,df in ipairs(bT)do
local r,s=O.card(df)
local cf=r~=nil and(s*13+r)or O.BACK_CELL
h=O.draw_deck_cell(de,"palace",cf,x+(k-1)*(w+(cG or 6)),y,w)or h
end
return h
end
local function a_(c,t)if t==nil then return"of_ct_lamp_g_geo"end
local taken=0
for i=1,t.n do if t.seats[i]~=nil then taken=taken+1 end end
if taken>=c.seats then return"of_ct_lamp_r_geo"end
if t.state~="M"and t.state~="O"then return"of_ct_lamp_y_geo"end
return"of_ct_lamp_g_geo"end
local function a0(name,dg)
local LS=OF.lastspark
if OF.util.asks(LS,"clip_row")then return LS.clip_row(name,dg)end
return name
end
local function X(o,name,frame)
local dJ=OF.tables
if OF.util.asks(dJ,"wear_static")then dJ.wear_static(o,name,frame)end
end
D.BODY_MARK=0x54
local N=nil
local function aR(dh)
local cH=OF.charbox
for _,c in ipairs(cH~=nil and cH.CHARS or{})do if c.ct==dh then return c end end
return nil
end
function D.calm_body(o,di)if o==nil or gNetworkPlayers[0]==nil then return end
o.globalPlayerIndex=gNetworkPlayers[0].globalIndex
o.hookRender=1
o.oBehParams2ndByte=di or 0
local a1=o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if a1~=nil and(a1.hookProcess or 0)==0 then a1.hookProcess=D.BODY_MARK end
end
function D.body_render(o)if o==nil or o.header.gfx.node.hookProcess~=D.BODY_MARK or N~=nil then return false end
local cg=OF.charbox
local bC=aR(o.oBehParams2ndByte or 0)
local bk=cg~=nil and cg.PALETTES~=nil and bC~=nil and cg.PALETTES[bC.key]or nil
N=OF.util.body_hold(gMarioStates[0],gNetworkPlayers[0],nil,bk)return N~=nil
end
function D.body_unrender(bD)if bD==nil or bD.hookProcess~=D.BODY_MARK or N==nil then return false end
local saved=N
N=nil
OF.util.body_back(saved)return true
end
hook_event(HOOK_ON_OBJECT_RENDER,D.body_render,{route="other"})hook_event(HOOK_ON_GEO_PROCESS,D.body_unrender,{route={marks={D.BODY_MARK}}})D.drawn={}
function D.draw_table(n,t)
local c=G().spot(n)if c==nil then return end
local now=J()
local L=gLakituState
local p=ay(n)if t==nil and D.drawn[n]~=nil and L~=nil and L.pos~=nil
and(L.pos.x-c.x)^2+(L.pos.z-c.z)^2>D.REST_FAR*D.REST_FAR then
return
end
D.drawn[n]=now
local v=G().venue_of(n)
local ae=D.put(n,"felt",(v~=nil and v.felt)or"of_ct_felt_geo",c.x,c.y,c.z,D.MODEL_K,c.yaw,0,0,D.FELT_BHV)if ae~=nil and D.felts[n]~=ae then
D.felts[n]=ae
ae.oMoveAngleYaw=ae.oFaceAngleYaw
if OF.util.asks(OF.cabinet,"solid_dirty")then OF.cabinet.solid_dirty()end
end
local d=G().dealer_spot(n)if d~=nil then
local ag=p:put("dealer",_G[D.DEALER_MODEL]or E_MODEL_MARIO,d.x,d.y,d.z,1,d.yaw)if ag~=nil then
ag.oIntangibleTimer=-1
ag.oInteractType=0
ag.header.gfx.angle.y=d.yaw
D.calm_body(ag,D.DEALER_CT)
local e=t~=nil and t.ev or nil
local b0=G().event_age(n)
local bf=t~=nil and t.def~=nil and t.def.reach or nil
if e~=nil and b0<40 and bf~=nil and string.find(bf,e.kind,1,true)then
X(ag,D.DEALER_REACH,b0)else
X(ag,D.DEALER_SIT,now)end
end
local ds=D.put(n,"dealerStool","of_ct_stool_geo",d.x,d.y,d.z,D.MODEL_K,d.yaw)if ds~=nil then
OF.util.optional("obj_scale_xyz",nil,ds,D.MODEL_K,D.MODEL_K*D.SEAT_TOP[D.DEALER_CT+1]/D.STOOL_TOP,D.MODEL_K)end
end
local bE=D.put(n,"lamp",a_(c,t),c.x,c.y+D.TABLE_TOP+D.LAMP_UP,c.z,D.MODEL_K,c.yaw)if bE~=nil then bE.oDrawingDistance=D.LAMP_FAR end
if ae~=nil then ae.oDrawingDistance=D.LAMP_FAR end
for i=1,c.seats do
local s=G().seat_spot(n,i)
local g=t~=nil and t.seats[i]or nil
local cI=0
if g~=nil and g<G().K.STANDIN then
local li=OF.util.local_from_global(g)
local m=li~=nil and gMarioStates[li]or nil
if m~=nil and m.character~=nil then cI=tonumber(m.character.type)or 0 end
end
local top=D.SEAT_TOP[cI+1]or D.STOOL_TOP
local bg=D.put(n,"stool"..i,"of_ct_stool_geo",s.x,s.y,s.z,D.MODEL_K,s.yaw)if bg~=nil then
OF.util.optional("obj_scale_xyz",nil,bg,D.MODEL_K,D.MODEL_K*top/D.STOOL_TOP,D.MODEL_K)end
if g~=nil and g>=G().K.STANDIN then
local B=D.STANDIN_BODIES[(g-G().K.STANDIN)%#D.STANDIN_BODIES+1]
local ao=p:put("body"..i,_G[B[1]]or E_MODEL_MARIO,s.x,s.y,s.z,1,s.yaw)if ao~=nil then
ao.oIntangibleTimer=-1
ao.oInteractType=0
ao.header.gfx.angle.y=s.yaw
D.calm_body(ao,B[2])X(ao,a0(D.SIT_CLIP,B[2]),now)end
end
if t~=nil and t.turn==i and t.state=="T"then
local k=0.62
D.put(n,"turnlamp","of_tt_turnlamp_geo",c.x+(s.x-c.x)*k,c.y+D.TABLE_TOP+0.3,c.z+(s.z-c.z)*k,O.PIECE_MODEL_K*1.6,s.yaw)end
end
if t~=nil and t.def~=nil and type(t.def.props)=="function"and t.state~="O"and t.state~="M"then
local ok,cJ=pcall(t.def.props,n,t,D,now)if not ok then D.err(n,cJ)end
end
p:sweep()end
D.errs={}
function D.err(n,bF)if D.errs[n]==tostring(bF)then return end
D.errs[n]=tostring(bF)
OF.util.optional("log_to_console",nil,"Table game draw: "..tostring(bF))end
function D.drop_all()for n,p in pairs(D.pools)do p:drop()end
D.drawn={}D.flights={}D.hold_hud(false)end
D.reacts,D.worn={},{}
function D.react(cK,won)if cK==nil then return end
D.reacts[cK]={clip=won and D.WIN_CLIP or D.LOSE_CLIP,at=J()}end
function D.react_seat(t,i,won)
local g=t~=nil and t.seats[i]or nil
if g==nil or g>=G().K.STANDIN then return end
D.react(OF.util.local_from_global(g),won)end
local function R(m,cL)if not D.worn[cL]then return end
D.worn[cL]=nil
if OF.util.asks(OF.anim,"let_go")then OF.anim.let_go(m)end
end
function D.body_update(m)
local i0=m.playerIndex or 0
if not G().is_sit_action(m.action)then
if D.worn[i0]then R(m,i0)end
return
end
local A=OF.anim
if A==nil or not OF.util.asks(A,"wear")then return R(m,i0)end
local np=gNetworkPlayers[i0]if np==nil or not np.connected then return R(m,i0)end
local ap=nil
for _,n in ipairs(G().here())do
local t=G().view(n)
local i=G().seat_of(t,np.globalIndex)if i~=nil then ap=G().seat_spot(n,i)break end
end
if ap==nil then return R(m,i0)end
local name,frame=D.SIT_CLIP,J()
local r=D.reacts[i0]if r~=nil and J()-r.at<D.REACT then name,frame=r.clip,J()-r.at end
if not A.wear(m,name,frame)then return R(m,i0)end
D.worn[i0]=true
local dj=m.character~=nil and tonumber(m.character.type)or 0
local cM=OF.lastspark
local row=nil
if OF.util.asks(cM,"clip_row")then
local _,rr=cM.clip_row(name,dj)row=rr
end
if row~=nil and OF.util.asks(A,"dress")then
A.dress(m,row,row.flags==1 and min(frame,row.frames-1)or frame%row.frames)end
local aS=m.marioObj~=nil and m.marioObj.header.gfx or nil
if aS~=nil then
aS.angle.y=ap.yaw
aS.pos.x,aS.pos.y,aS.pos.z=ap.x,ap.y,ap.z
end
end
function D.play(n,name)
local c=G().spot(n)if c==nil then return false end
return O.play_at(D.SOUNDS[name],c.x,c.y+D.TABLE_TOP,c.z)end
function D.hear(n,t,e)
local bh=t.def
if e.kind=="W"or e.kind=="L"then
if e.seat>0 then D.react_seat(t,e.seat,e.kind=="W")end
if e.kind=="W"and e.seat>0 then D.play(n,"win")end
return
end
if e.kind=="s"or e.kind=="u"or e.kind=="b"then
D.play(n,"sit")elseif e.kind=="m"then
D.play(n,bh~=nil and bh.moveSound or"move")elseif e.kind=="S"then
D.play(n,bh~=nil and bh.family=="card"and"shuffle"or"sit")elseif e.kind=="G"then
D.play(n,e.val==1 and"call"or"win")end
end
function D.camera(n,t,i)
local aT=t~=nil and t.def or nil
if aT~=nil and type(aT.camera)=="function"and t.state~="M"then
local ok,beat,dm,py,dn,dp,dq,dr=pcall(aT.camera,n,t,i,D)if ok and beat~=nil then return beat,dm,py,dn,dp,dq,dr end
end
local c,s=G().spot(n),G().seat_spot(n,i)if c==nil or s==nil then return nil end
local aB,aC=c.x-s.x,c.z-s.z
local b1=aa(1,ax(aB*aB+aC*aC))aB,aC=aB/b1,aC/b1
local family=aT~=nil and aT.family or"card"if t==nil or t.state=="M"then family="card"end
if family=="board"then
return"board"..i,s.x-aB*40,c.y+D.TABLE_TOP+230,s.z-aC*40,c.x,c.y+D.TABLE_TOP,c.z
elseif family=="dice"then
return"dice"..i,s.x+aB*60,c.y+D.TABLE_TOP+150,s.z+aC*60,c.x,c.y+D.TABLE_TOP,c.z
end
return"seat"..i,s.x-aB*30-aC*62,s.y+250,s.z-aC*30+aB*62,c.x+aB*30,c.y+D.TABLE_TOP,c.z+aC*30
end
D.AIM={150,110,200,60}
function D.aim_camera(n,i,target)if target==nil or target==i then return nil end
local s,ts=G().seat_spot(n,i),G().seat_spot(n,target)if s==nil or ts==nil then return nil end
local dx,dz=s.x-ts.x,s.z-ts.z
local dl=aa(1,ax(dx*dx+dz*dz))dx,dz=dx/dl,dz/dl
local rx,rz=dz,-dx
local o=D.AIM
return"aim"..target,s.x+dx*o[1]+rx*o[2],s.y+o[3],s.z+dz*o[1]+rz*o[2],ts.x+(s.x-ts.x)*0.15,ts.y+o[4],ts.z+(s.z-ts.z)*0.15
end
function D.screen_order(n,i,list)
local out={}for k,v in ipairs(list or{})do out[k]=v end
local c,s=G().spot(n),G().seat_spot(n,i)if c==nil or s==nil then return out end
local cN,cO=c.x-s.x,c.z-s.z
local P={}for _,k in ipairs(out)do
local ci=G().seat_spot(n,k)if ci~=nil then
local dx,dz=ci.x-s.x,ci.z-s.z
P[k]=math.atan(dx*-cO+dz*cN,dx*cN+dz*cO)else
P[k]=0
end
end
table.sort(out,function(a,b)if P[a]~=P[b]then return P[a]<P[b]end
return a<b
end)return out
end
function D.step_in(list,cP,dir)if#list==0 then return nil end
local at=0
for k,v in ipairs(list)do if v==cP then at=k end end
if at==0 then return list[1]end
return list[((at-1+(dir or 0))%#list)+1]end
D.HUD_BITS={HUD_DISPLAY_FLAG_LIVES or 0x0001,HUD_DISPLAY_FLAG_COIN_COUNT or 0x0002,HUD_DISPLAY_FLAG_STAR_COUNT or 0x0004,HUD_DISPLAY_FLAG_CAMERA or 0x0080,HUD_DISPLAY_FLAG_POWER or 0x0100}
function D.hold_hud(on)if not OF.util.asks(OF.util,"hud_hide")then return end
if not on and not D.hudHeld then return end
if on==D.hudHeld then return end
D.hudHeld=on
for _,bit in ipairs(D.HUD_BITS)do OF.util.hud_hide(bit,"tabletop",on)end
end
function D.disc(dt,du,dv,r,cj,bU)
local rows=aa(4,floor(r))for k=-rows,rows-1 do
local y0=k+0.5
local half=ax(aa(0,r*r-y0*y0))dt.rect(floor(du-half),floor(dv+k),floor(half*2+0.5),1,cj,bU or 255)end
end
function D.ring(dw,cQ,cR,r,ck,cl,bV)
local segs=32
local cS=floor(segs*O.clamp01(ck)+0.5)for k=0,segs-1 do
local cT,cU=(k/segs)*2*pi,((k+1)/segs)*2*pi
local x0,dA=cQ+ah(cT)*r,cR-aJ(cT)*r
local x1,y1=cQ+ah(cU)*r,cR-aJ(cU)*r
dw.line(x0,dA,x1,y1,4,k<cS and cl or{60,60,70},bV or 255)end
end
function D.seat_word(t,i)
local st=t.st[i]if t.state=="G"and t.place[i]~=nil then
if t.aux=="draw"then return OF.lang.t("Draw")end
return OF.lang.fill("Place @",tostring(t.place[i]))end
if st=="r"then return OF.lang.t("Ready")end
if st=="w"then return OF.lang.t("Not ready")end
if st=="n"then return OF.lang.t("Next game")end
if st=="a"then return OF.lang.t("Away")end
if st=="h"then return OF.lang.t("Left - seat kept")end
if t.def~=nil and type(t.def.seat_word)=="function"then
local ok,w=pcall(t.def.seat_word,t,i)if ok and w~=nil then return w end
end
return""end
local function ak(n,t,i,dB,dC)
local rows={}for k=1,t.n do
local g=t.seats[k]if g~=nil then
rows[#rows+1]={name=G().name_of(g),right=D.seat_word(t,k),dim=t.st[k]=="w"or t.st[k]=="h"or t.st[k]=="n",localIndex=g<G().K.STANDIN and OF.util.local_from_global(g)or nil,hot=t.turn==k}end
end
local title=OF.lang.t(t.def~=nil and t.def.name or"Table")
OF.util.board(dB*0.03,dC*0.24,title,rows,{width=220,column=170})end
function D.status(n,t,i)
local aU=t.def
if t.state=="M"then
local al,aV=0,0
for k=1,t.n do
if t.st[k]=="r"then al=al+1 end
if t.st[k]=="r"or t.st[k]=="w"then aV=aV+1 end
end
local need=aU~=nil and aU.seats[1]or 2
if al<need then
return OF.lang.fill("@ ready - this game needs @",tostring(al),tostring(need)),"gold"end
local left=tonumber(t.aux)if left~=nil then
return OF.lang.fill("Starting in @ s - @ ready",tostring(floor(left/30+0.99)),tostring(al)),"gold"end
return OF.lang.t("Everybody is ready"),"gold"end
if t.state=="S"then return OF.lang.t("Setting up"),"gold"end
if t.state=="G"then
if t.aux=="draw"then return OF.lang.t("Draw"),"gold"end
local w=tonumber(string.sub(t.aux,4))if w==i then return OF.lang.t("You win!"),"good"end
if w~=nil and t.seats[w]~=nil then return OF.lang.fill("@ wins",G().name_of(t.seats[w])),"gold"end
return OF.lang.t("Game over"),"gold"end
if t.state=="E"then return OF.lang.t("Round over"),"gold"end
if aU~=nil and type(aU.status)=="function"then
local ok,bG,cm=pcall(aU.status,n,t,i)if ok and bG~=nil then return bG,cm end
end
if i~=nil and i>0 and t.turn==i then return OF.lang.t("Your turn"),"good"end
if t.turn>0 and t.seats[t.turn]~=nil then return OF.lang.fill("@ to play",G().name_of(t.seats[t.turn])),"ink"end
return"","ink"end
local function av(a2,n,t,i,dD)
local aD,cn=D.status(n,t,i)if aD==nil or aD==""then return end
local face="heading"
local w=a2.ink_width(aD,face)+40
local bH=t.state=="T"and(t.turn>0 or(t.total or 0)>0)
local aE=bH and 56 or 0
local x,y=floor((dD-w-aE)/2),floor(a2.MARGIN+6)a2.plate(x,y,w+aE,44,{strip=t.turn==i and"good"or"gold",lit=t.turn==i})a2.text_mid(aD,x+20,y+22,face,cn or"ink",255,"left")if bH then
local total=(t.total or 0)>0 and t.total or(t.def~=nil and G().turn_clock(t.def,t.rs)or 900)
local left=G().left(t)if t.turn>0 and(t.st[t.turn]=="a"or t.st[t.turn]=="h")then total=min(total,G().K.AWAY_TURN)end
local bi=(t.turn<=#D.SEAT_TONE and D.SEAT_TONE[t.turn])or D.GOLD
if t.def~=nil and type(t.def.seat_tone)=="function"then
local ok,c=pcall(t.def.seat_tone,t,t.turn)if ok and c~=nil then bi=c end
end
D.ring(a2,x+w+26,y+22,15,left/aa(1,total),bi,255)
local a3=aa(0,min(1,left/aa(1,total)))a2.rect(x,y+48,floor((w+aE)*a3),4,a3>0.5 and"good"or(a3>0.25 and"gold"or"warn"),255)a2.text_mid(tostring(floor(left/30+0.99)),x+w+26,y+22,"caption","ink",255,"center")end
end
D.mem=D.mem or{}D.BANNER_FRAMES=84
local function aw(co,n,t,i,cV,dE)
local now=J()
local m=D.mem[n]if m==nil then m={};D.mem[n]=m end
local key=t.state..":"..t.turn..":"..t.gid
if m.key~=key then
m.key,m.at,m.said,m.tone=key,now,nil,nil
if t.state=="T"and i~=nil and i>0 and t.turn==i and(m.state=="T"or m.gid~=t.gid)then
m.said,m.tone=OF.lang.t("Your turn"),"good"elseif t.state=="G"then
m.said,m.tone=D.status(n,t,i)end
m.state,m.gid=t.state,t.gid
end
if m.said==nil or m.said==""then return end
local b2=now-(m.at or now)if b2>D.BANNER_FRAMES then return end
local k=min(1,b2/12)
local cp=floor((1-(1-(1-k)*(1-k)))*70)
local w=co.ink_width(m.said,"heading")+80
local x,y=floor((cV-w)/2),floor(dE*0.30)-cp
co.plate(x,y,w,58,{strip=m.tone=="good"and"good"or"gold",lit=true})co.text_mid(m.said,cV/2,y+29,"heading",m.tone or"ink",255,"center")end
local function aW(bI,n,t,i,cq,dF)
local am=t.def
if am==nil then return end
local dG=am.rulesets[t.rs]or am.rulesets[1]
local title=OF.lang.fill("@ - @",am.name,dG.name)
local need=am.seats[1]==am.seats[2]and OF.lang.fill("@ players",tostring(am.seats[1]))or OF.lang.fill("@ to @ players",tostring(am.seats[1]),tostring(am.seats[2]))
local w=aa(bI.ink_width(title,"heading"),bI.ink_width(need,"body"))+48
local x,y=floor((cq-w)/2),floor(dF*0.70)bI.plate(x,y,w,76,{strip="gold"})bI.text_mid(title,cq/2,y+22,"heading","gold",255,"center")bI.text_mid(need,cq/2,y+54,"body","ink2",255,"center")end
local function aF(bJ,t,cW,dH)
local aX=t.def
if aX==nil then return end
local rs=aX.rulesets[t.rs]or aX.rulesets[1]
local lines={}for k,l in ipairs(rs.sheet or{})do lines[k]=OF.lang.t(l)end
local w=bJ.ink_width(OF.lang.t(aX.name),"heading")for _,l in ipairs(lines)do w=aa(w,bJ.ink_width(l,"body"))end
w=min(cW-80,w+48)
local h=56+#lines*30+12
local x,y=floor((cW-w)/2),floor(dH*0.22)bJ.plate(x,y,w,h,{strip="gold"})bJ.text_mid(OF.lang.fill("@ - @",aX.name,rs.name),x+24,y+26,"heading","gold",255,"left")for k,l in ipairs(lines)do bJ.text_mid(l,x+24,y+56+(k-1)*30+12,"body","ink",255,"left")end
end
local function bW(t,i)
local bK=t.st[i]
local running=t.state=="S"or t.state=="T"or t.state=="R"or t.state=="E"
local list={}
local M=OF.ttmenu
if t.state=="M"and OF.util.asks(M,"hints")then
for _,r in ipairs(M.hints(t,i))do list[#list+1]=r end
elseif t.state=="M"then
list[#list+1]={"A",bK=="r"and OF.lang.t("Not ready")or OF.lang.t("Ready")}if t.cap==i then list[#list+1]={"Stick",OF.lang.t("Game and rules")}end
elseif running and(bK=="p"or bK=="a")and t.def~=nil and type(t.def.hints)=="function"then
local ok,rows=pcall(t.def.hints,t,i)if ok and type(rows)=="table"then for _,r in ipairs(rows)do list[#list+1]=r end end
end
if D.seen_hand~=nil and running then list[#list+1]={"R",OF.lang.t("Zoom card")}end
list[#list+1]={"X",OF.lang.t("Rules")}
local n=G().my_seat()
local v=n~=nil and G().venue_of(n)or nil
if v~=nil and v.managed then return list end
if running and(bK=="p"or bK=="a")then
list[#list+1]={"B",OF.lang.t("Hold: leave")}elseif t.state=="M"then
list[#list+1]={"B",OF.lang.t("Close the menu")}else
list[#list+1]={"Y",OF.lang.t("Stand up")}end
return list
end
D.WATCH_R=520
local function aG(bX,dI)
local m=gMarioStates[0]if m==nil then return end
for _,n in ipairs(G().here())do
local c=G().spot(n)
local t=G().view(n)if c~=nil and t~=nil and t.def~=nil and t.state~="M"and t.state~="O"and(m.pos.x-c.x)^2+(m.pos.z-c.z)^2<D.WATCH_R*D.WATCH_R then
local cr=D.status(n,t,0)
local line=OF.lang.fill("Watching @ - @",t.def.name,cr)
local w=bX.ink_width(line,"body")+40
local x,y=floor((dI-w)/2),floor(bX.MARGIN+6)bX.plate(x,y,w,36,{strip="gold"})bX.text_mid(line,x+20,y+18,"body","ink",255,"left")return n
end
end
end
function D.watch_hud(aH,n,i,t,bY,cs)ak(n,t,i,bY,cs)
local aI,ct=D.status(n,t,0)if aI~=nil and aI~=""then
local w=aH.ink_width(aI,"heading")+40
local x,y=floor((bY-w)/2),floor(aH.MARGIN+6)aH.plate(x,y,w,44,{strip="gold"})aH.text_mid(aI,x+20,y+22,"heading",ct or"ink",255,"left")end
if t.def~=nil and type(t.def.hud)=="function"and t.state~="M"then
local ok,cX=pcall(t.def.hud,n,t,i,aH,bY,cs,D)if not ok then D.err(n,cX)end
end
local line=OF.lang.fill("Watching @ - @",G().name_of(t.seats[i]),OF.lang.t(t.def.name))
local w=aH.ink_width(line,"body")+40
local x,y=floor((bY-w)/2),floor(cs*0.16)aH.plate(x,y,w,36,{strip="info"})aH.text_mid(line,x+20,y+18,"body","ink",255,"left")aH.hints({{"Stick",OF.lang.t("Next seat")},{"Y",OF.lang.t("Stop watching")}})end
function D.hud()
local H2=OF.hud
if H2==nil or#G().here()==0 then return end
if OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local sw,sh=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local n,i,t=G().my_seat()D.seen_hand=nil
if n==nil then
local wn,wi,wt=G().watching()if wn~=nil then D.watch_hud(H2,wn,wi,wt,sw,sh)return end
end
if n==nil then
local M=OF.ttmenu
if OF.util.asks(M,"browse_hud")and M.browse_hud(H2,sw,sh)then return end
if aG(H2,sw)==nil and#G().watch_list()>0 then
local line=OF.lang.t("Y: watch a table from a seat")
local w=H2.ink_width(line,"body")+40
H2.plate(floor((sw-w)/2),floor(H2.MARGIN+6),w,36,{strip="gold"})H2.text_mid(line,floor((sw-w)/2)+20,floor(H2.MARGIN+6)+18,"body","ink",255,"left")end
return
end
local M=OF.ttmenu
local menu=t.state=="M"and OF.util.asks(M,"hud")if not menu then ak(n,t,i,sw,sh)end
av(H2,n,t,i,sw)if t.state~="M"then aw(H2,n,t,i,sw,sh)end
if t.state=="M"then
if menu then M.hud(n,t,i,H2,sw,sh)else aW(H2,n,t,i,sw,sh)end
end
local v=G().venue_of(n)if v~=nil and type(v.hud)=="function"then
local ok,cY=pcall(v.hud,n,t,i,H2,sw,sh)if not ok then D.err(n,cY)end
end
if t.def~=nil and type(t.def.hud)=="function"and t.state~="M"then
local ok,cZ=pcall(t.def.hud,n,t,i,H2,sw,sh,D)if not ok then D.err(n,cZ)end
end
if G().sheet_open()and not menu then aF(H2,t,sw,sh)end
D.draw_zoom(H2,sw,sh)
local a4,need=G().leave_hold()if a4>0 and a4<need then
local c_=180
H2.rect(floor(sw-H2.MARGIN-c_),floor(sh-H2.MARGIN-44),floor(c_*a4/need),6,"warn",255)end
H2.hints(bW(t,i))end
function D.ready()return true
end
