OF=OF or{}
OF.flat=OF.flat or{}
local G=OF.flat
local K={}G.K=K
K.PACKET_ATE="fle"K.PACKET_DROP="fld"K.CELL=400
K.SLOTS_MAX=480
K.LOOSE_MAX=320
K.LOOSE_SECONDS=40
K.SEND_EVERY=6
K.SEND_MOST=48
K.REFRESH=16
K.FLIGHT=10
K.DROP_MOST=6
K.HUES={{255,96,96},{255,176,64},{250,232,88},{120,232,112},{88,220,232},{112,152,255},{196,128,255},{255,128,208},}K.SEATS={{255,84,84},{72,160,255},{255,208,56},{96,224,112},{255,132,40},{168,112,255},{64,228,224},{255,112,196},{200,232,64},{232,72,140},{72,208,160},{255,176,136},{120,132,255},{232,196,132},{56,184,96},{220,220,232},}K.FLOORS={sheet={out={8,10,20},ground={18,24,44},minor={30,40,68},major={46,62,104},edge={120,170,255},step=200,every=5},weave={out={6,10,8},ground={14,24,20},minor={28,48,38},major={40,72,54},edge={130,240,170},step=260,every=3},quilt={out={38,32,46},ground={232,224,206},minor={216,206,186},major={198,186,162},edge={150,112,196},step=100,every=5},}
function G.mix(a,b,c)
local h=((a or 0)*374761393+(b or 0)*668265263+(c or 0)*2246822519+0x9E3779B9)&0xFFFFFFFF
h=((h~(h>>13))*1274126177)&0xFFFFFFFF
h=((h~(h>>16))*2654435761)&0xFFFFFFFF
return h~(h>>15)end
function G.unit(a,b,c)return(G.mix(a,b,c)%1000003)/1000003
end
function G.my_global()
local bq=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
return bq~=nil and bq.globalIndex or 0
end
function G.seat_colour(bf)
local c=K.SEATS[(((bf or 1)-1)%#K.SEATS)+1]return c[1],c[2],c[3]end
G.cam=G.cam or{x=0,z=0,k=0.1}G.was=G.was or{x=0,z=0,k=0.1}G.screen=G.screen or{w=1280,h=720}
function G.look(x,z,bg,cut)
local ah,was=G.cam,G.was
local bN=OF.util.optional("djui_hud_get_screen_width",1280)or 1280
local sh=OF.util.optional("djui_hud_get_screen_height",720)or 720
G.screen.w,G.screen.h=bN,sh
was.x,was.z,was.k=ah.x,ah.z,ah.k
ah.x,ah.z,ah.k=x,z,sh/(2*math.max(100,bg or 1000))if cut then was.x,was.z,was.k=ah.x,ah.z,ah.k end
return ah
end
function G.to_screen(x,z)
local aO,s=G.cam,G.screen
return s.w/2+(x-aO.x)*aO.k,s.h/2+(z-aO.z)*aO.k
end
function G.to_world(bO,bP)
local aP,s=G.cam,G.screen
return aP.x+(bO-s.w/2)/aP.k,aP.z+(bP-s.h/2)/aP.k
end
function G.on_screen(x,z,r)
local aJ,s=G.cam,G.screen
local br,bs=s.w/2+(x-aJ.x)*aJ.k,s.h/2+(z-aJ.z)*aJ.k
local rr=(r or 0)*aJ.k
return br+rr>=0 and br-rr<=s.w and bs+rr>=0 and bs-rr<=s.h
end
G.art=G.art or{}
local function picture(name)
local got=G.art[name]if got==nil then
got=false
local aN=OF.util.optional("get_texture_info",nil,name)if type(aN)=="table"or type(aN)=="userdata"then got=aN end
G.art[name]=got
end
return got or nil
end
G.picture=picture
G.drawn=0
function G.begin()G.drawn=0
G.labelsAt=0
G.labelStamp=(G.labelStamp or 0)+1
G.drawing=true
if OF.hud_reset_params~=nil then OF.hud_reset_params()end
if djui_hud_set_filter~=nil and FILTER_LINEAR~=nil then djui_hud_set_filter(FILTER_LINEAR)end
end
function G.finish()G.drawing=false
if OF.hud_reset_params~=nil then OF.hud_reset_params()end
end
function G.sprite(name,x,z,r,cr,cg,cb,a1,bQ,pz,pr)
local aU,was,s=G.cam,G.was,G.screen
local k=aU.k
local size=2*r*k/0.96
local sx,sy=s.w/2+(x-aU.x)*k,s.h/2+(z-aU.z)*k
local half=size/2
if sx+half<0 or sx-half>s.w or sy+half<0 or sy-half>s.h then return false end
G.drawn=G.drawn+1
djui_hud_set_color(cr,cg,cb,a1 or 255)
local av=picture(name)if av==nil then
djui_hud_render_rect(sx-half*0.8,sy-half*0.8,size*0.8,size*0.8)return true
end
local tw,th=av.width or 64,av.height or 64
local aK=rawget(_G,"djui_hud_render_texture_interpolated")if aK~=nil then
local wk=was.k
local ap=2*(pr or r)*wk/0.96
local bt=s.w/2+((bQ or x)-was.x)*wk
local bu=s.h/2+((pz or z)-was.z)*wk
aK(av,bt-ap/2,bu-ap/2,ap/tw,ap/th,sx-half,sy-half,size/tw,size/th)else
djui_hud_render_texture(av,sx-half,sy-half,size/tw,size/th)end
return true
end
local aa={x=0,y=0,width=0,height=0}
function G.bar(bh,z0,bw,z1,bR,bS,bT,a2)
local ao,was,s=G.cam,G.was,G.screen
local bi,bj=s.w/2+(bh-ao.x)*ao.k,s.h/2+(z0-ao.z)*ao.k
local bx,by=s.w/2+(bw-ao.x)*ao.k,s.h/2+(z1-ao.z)*ao.k
if bx<0 or bi>s.w or by<0 or bj>s.h then return false end
aa.x,aa.y=s.w/2+(bh-was.x)*was.k,s.h/2+(z0-was.z)*was.k
aa.width,aa.height=(bw-bh)*was.k,(z1-z0)*was.k
OF.util.rect(bi,bj,bx-bi,by-bj,bR,bS,bT,a2 or 255,aa)return true
end
G.LABEL={INK_A=0.78,PAD=0.35,STEPS=2}
local O={}
local X,R={},0
local P=128
local ae={}G.labelStamp=G.labelStamp or 0
local floor=math.floor
local function aA(bz,bA,bB,bC)
local stamp=G.labelStamp
for cx=floor(bz/P),floor(bB/P)do
for cy=floor(bA/P),floor(bC/P)do
local list=ae[cx*4096+cy]if list~=nil and list.at==stamp then
for k=1,list.n do
local i=list[k]if bz<O[i+2]and bB>O[i]and bA<O[i+3]and bC>O[i+1]then
return false
end
end
end
end
end
return true
end
local function aB(i,bU,bV,bW,bX)
local stamp=G.labelStamp
for bY=floor(bU/P),floor(bW/P)do
for bZ=floor(bV/P),floor(bX/P)do
local key=bY*4096+bZ
local list=ae[key]if list==nil then list={at=stamp,n=0}ae[key]=list end
if list.at~=stamp then list.at,list.n=stamp,0 end
list.n=list.n+1
list[list.n]=i
end
end
end
function G.label(text,x,z,height,b_,b0,b1,a3,room,least,most)if text==nil or text==""then return false end
local modes=OF.gamemodes
if modes~=nil and type(modes.state)=="function"and modes.state()==modes.MOMENT then return false end
if OF.util.asks(OF.hud,"card_up")and OF.hud.card_up()then return false end
local b2,b3=G.to_screen(x,z)
local b4=math.max(least or 9,math.min(most or 64,(height or 40)*G.cam.k))djui_hud_set_font(FONT_ALIASED or FONT_NORMAL)
local scale=b4/32
local w1=X[text]if w1==nil then
if R>=512 then X,R={},0 end
w1=djui_hud_measure_text(text)X[text]=w1
R=R+1
end
local w=w1*scale
if room~=nil then
local aV=room*G.cam.k
if w>aV and w>0 then
scale=scale*aV/w
w=aV
end
end
if scale*32<6 then return false end
if OF.util.asks(OF.edge,"lift")then
local aw=OF.edge.lift(scale,OF.edge.CAP_ROW)if aw~=scale then
w=w*aw/scale
scale=aw
end
end
local L=G.LABEL
local pad=20*scale*L.PAD
local tx,ty=b2-w/2,b3-scale*16
local sw=G.screen.w or 1280
if w+pad*2<=sw then tx=math.max(pad,math.min(sw-w-pad,tx))end
local x0,x1=tx-pad,tx+w+pad
local y0,y1=ty+6*scale-pad,ty+26*scale+pad
local tries=0
while not aA(x0,y0,x1,y1)do
tries=tries+1
if tries>L.STEPS then return false end
local step=y1-y0+2
ty,y0,y1=ty+step,y0+step,y1+step
end
local n=(G.labelsAt or 0)O[n*4+1],O[n*4+2],O[n*4+3],O[n*4+4]=x0,y0,x1,y1
aB(n*4+1,x0,y0,x1,y1)G.labelsAt=n+1
local a=a3 or 255
OF.util.rect(x0,y0,x1-x0,y1-y0,13,11,18,math.floor(a*L.INK_A))djui_hud_set_font(FONT_ALIASED or FONT_NORMAL)djui_hud_set_color(b_ or 255,b0 or 255,b1 or 255,a)djui_hud_print_text(text,tx,ty,scale)return true
end
function G.plain_name(name)if type(name)~="string"then return""end
local mark=string.char(92)
local out=string.gsub(name,mark.."#%x+"..mark,"")return out
end
function G.floor(style,shape)
local N=K.FLOORS[style]or K.FLOORS.sheet
local aL,s=G.cam,G.screen
local ox,oz=shape.x or 0,shape.z or 0
OF.util.rect(0,0,s.w+2,s.h+2,N.out[1],N.out[2],N.out[3],255)
local J=shape.half or shape.radius or 4000
if shape.radius~=nil then
G.sprite("of_flat_disc",ox,oz,J,N.ground[1],N.ground[2],N.ground[3],255)else
G.bar(ox-J,oz-J,ox+J,oz+J,N.ground[1],N.ground[2],N.ground[3],255)end
local step=N.step
while step*aL.k<26 do step=step*N.every end
local b5,z0=G.to_world(0,0)
local b6,b7=G.to_world(s.w,s.h)
local aq=math.max(1,1.5/aL.k)
local lo,hi=math.max(b5,ox-J),math.min(b6,ox+J)
local aW,aX=math.max(z0,oz-J),math.min(b7,oz+J)
local lines=0
if shape.radius==nil then
local first=math.ceil((lo-ox)/step)for i=first,math.floor((hi-ox)/step)do
local c=(i%N.every==0)and N.major or N.minor
local x=ox+i*step
G.bar(x-aq/2,aW,x+aq/2,aX,c[1],c[2],c[3],255)lines=lines+1
end
first=math.ceil((aW-oz)/step)for i=first,math.floor((aX-oz)/step)do
local c=(i%N.every==0)and N.major or N.minor
local z=oz+i*step
G.bar(lo,z-aq/2,hi,z+aq/2,c[1],c[2],c[3],255)lines=lines+1
end
local e=math.max(12,4/aL.k)
local c=N.edge
G.bar(ox-J-e,oz-J-e,ox+J+e,oz-J,c[1],c[2],c[3],255)G.bar(ox-J-e,oz+J,ox+J+e,oz+J+e,c[1],c[2],c[3],255)G.bar(ox-J-e,oz-J,ox-J,oz+J,c[1],c[2],c[3],255)G.bar(ox+J,oz-J,ox+J+e,oz+J,c[1],c[2],c[3],255)else
local b8=(J-step*0.3)^2
local a8=math.max(step*0.07,1.6/aL.k)
local am=step*0.866
for j=math.ceil((aW-oz)/am),math.floor((aX-oz)/am)do
local z=oz+j*am
local aC=(j%2==0)and 0 or step/2
for i=math.ceil((lo-ox-aC)/step),math.floor((hi-ox-aC)/step)do
local x=ox+aC+i*step
if(x-ox)^2+(z-oz)^2<b8 then
local aM=(i%N.every==0)and(j%N.every==0)
local c=aM and N.major or N.minor
G.sprite("of_flat_disc",x,z,aM and a8*1.5 or a8,c[1],c[2],c[3],255)lines=lines+1
end
end
end
local c=N.edge
local n=96
local bk=math.max(J*math.pi/n*0.55,3/aL.k)for i=0,n-1 do
local a=i*2*math.pi/n
G.sprite("of_flat_disc",ox+math.cos(a)*J,oz+math.sin(a)*J,bk,c[1],c[2],c[3],255)end
end
G.floorLines=lines
return lines
end
G.field=G.field or nil
function G.open(spec)
local F={seed=math.floor(spec.seed or 1),n=math.max(0,math.min(K.SLOTS_MAX,math.floor(spec.slots or 200))),half=spec.half,radius=spec.radius,x=spec.x or 0,z=spec.z or 0,period=spec.period or 20,value=spec.value or 1,margin=spec.margin or 60,px={},pz={},gen={},gone={},cellOf={},hue={},cells={},cursor=0,frame=0,queue={},looseQueue={},loose={},looseCount=0,looseOrder={},batch=0,sent=0,heard=0,}G.field=F
return F
end
function G.close()G.field=nil
end
function G.generation(F,s,t)
local phase=G.unit(F.seed,s,77)*F.period
return math.floor(((t or 0)+phase)/F.period)end
function G.pellet_spot(F,s,g)
local u,v=G.unit(F.seed,s,g*2+1),G.unit(F.seed,s,g*2+2)
local a9=(G.mix(F.seed,s,g)%#K.HUES)+1
if F.radius~=nil then
local r=(F.radius-F.margin)*math.sqrt(u)
local a=v*2*math.pi
return F.x+math.cos(a)*r,F.z+math.sin(a)*r,a9
end
local aQ=(F.half or 4000)-F.margin
return F.x+(u*2-1)*aQ,F.z+(v*2-1)*aQ,a9
end
local function ax(x,z)return math.floor(x/K.CELL)*4096+math.floor(z/K.CELL)end
G.cell_key=ax
local function place(F,s,g)
local x,z,bD=G.pellet_spot(F,s,g)
local old=F.cellOf[s]
local key=ax(x,z)if old~=key then
if old~=nil and F.cells[old]~=nil then F.cells[old][s]=nil end
local aD=F.cells[key]if aD==nil then
aD={}F.cells[key]=aD
end
aD[s]=true
F.cellOf[s]=key
end
F.px[s],F.pz[s],F.gen[s],F.hue[s]=x,z,g,bD
F.gone[s]=nil
end
function G.tick(F,t)if F==nil then return end
F.frame=F.frame+1
F.now=t or 0
local count=F.frame==1 and F.n or math.min(F.n,K.REFRESH)for _=1,count do
F.cursor=(F.cursor%F.n)+1
local s=F.cursor
local g=G.generation(F,s,F.now)if F.gen[s]~=g then place(F,s,g)end
end
if F.frame%15==0 then G.age_loose(F)end
if F.frame%K.SEND_EVERY==0 then G.flush(F)end
end
function G.eat(F,x,z,r)if F==nil then return 0 end
local got=0
local r2=r*r
local bE,bF=math.floor((x-r)/K.CELL),math.floor((x+r)/K.CELL)
local bG,bH=math.floor((z-r)/K.CELL),math.floor((z+r)/K.CELL)for b9=bE,bF do
for cz=bG,bH do
local aY=F.cells[b9*4096+cz]if aY~=nil then
for s in pairs(aY)do
if not F.gone[s]then
local dx,dz=F.px[s]-x,F.pz[s]-z
if dx*dx+dz*dz<r2 then
F.gone[s]=true
F.queue[#F.queue+1]=s
got=got+F.value
end
end
end
end
end
end
if F.looseCount>0 then
for id,p in pairs(F.loose)do
if F.frame-p.born>=K.FLIGHT then
local dx,dz=p.x-x,p.z-z
if dx*dx+dz*dz<r2 then
F.loose[id]=nil
F.looseCount=F.looseCount-1
F.looseQueue[#F.looseQueue+1]=id
got=got+p.v
end
end
end
end
return got
end
function G.loose_id(ay,a4,index)return((ay%16)*64+(a4%64))*256+(index%256)end
function G.add_loose(F,id,x,z,value,bI,ca,cc)if F==nil then return false end
if F.loose[id]==nil then
if F.looseCount>=K.LOOSE_MAX then
while#F.looseOrder>0 do
local old=table.remove(F.looseOrder,1)if F.loose[old]~=nil then
F.loose[old]=nil
F.looseCount=F.looseCount-1
break
end
end
end
F.looseCount=F.looseCount+1
F.looseOrder[#F.looseOrder+1]=id
end
F.loose[id]={x=x,z=z,v=value or 1,hue=bI or 1,born=F.frame,fx=ca or x,fz=cc or z}return true
end
function G.age_loose(F)
local a5=K.LOOSE_SECONDS*30
for id,p in pairs(F.loose)do
if F.frame-p.born>a5 then
F.loose[id]=nil
F.looseCount=F.looseCount-1
end
end
if#F.looseOrder>K.LOOSE_MAX*2 then
local keep={}for _,id in ipairs(F.looseOrder)do if F.loose[id]~=nil then keep[#keep+1]=id end end
F.looseOrder=keep
end
end
function G.drop(F,list)if F==nil or list==nil or#list==0 then return nil end
F.batch=(F.batch+1)%32
local g=G.my_global()
local aE={}for i,p in ipairs(list)do
if i>K.DROP_MOST then break end
local x,z=math.floor(p.x+0.5),math.floor(p.z+0.5)
local fx,fz=math.floor((p.fx or p.x)+0.5),math.floor((p.fz or p.z)+0.5)G.add_loose(F,G.loose_id(g,F.batch,i),x,z,p.v,p.hue,fx,fz)aE[#aE+1]=string.format("%.0f,%.0f,%.0f,%.0f,%.0f,%.0f",x,z,math.floor(p.v or 1),p.hue or 1,fx,fz)end
OF.util.send_all(OF.packet_stamp({ofp=K.PACKET_DROP,g=g,s=F.batch,p=table.concat(aE,";")}))return F.batch
end
function G.hear_drop(data)
local F=G.field
if F==nil or data.g==G.my_global()then return false end
local i=0
for word in string.gmatch(data.p,"[^;]+")do
i=i+1
if i>K.DROP_MOST then break end
local x,z,v,bJ,cd,ce=string.match(word,"^(-?%d+),(-?%d+),(%d+),(%d+),(-?%d+),(-?%d+)$")x,z,v=tonumber(x),tonumber(z),tonumber(v)if x~=nil and z~=nil and v~=nil and math.abs(x)<20000 and math.abs(z)<20000 then
G.add_loose(F,G.loose_id(data.g,data.s,i),x,z,math.min(v,200),math.max(1,math.min(#K.HUES,tonumber(bJ)or 1)),tonumber(cd),tonumber(ce))end
end
F.heard=F.heard+1
return true
end
function G.flush(F)if F==nil or(#F.queue==0 and#F.looseQueue==0)then return false end
local aR,aS={},{}
local n=math.min(#F.queue,K.SEND_MOST)for i=1,n do aR[i]=string.format("%03x",F.queue[i])end
local m=math.min(#F.looseQueue,16)for i=1,m do aS[i]=string.format("%05x",F.looseQueue[i])end
local aF,aG={},{}for i=n+1,#F.queue do aF[#aF+1]=F.queue[i]end
for i=m+1,#F.looseQueue do aG[#aG+1]=F.looseQueue[i]end
F.queue,F.looseQueue=aF,aG
local data={ofp=K.PACKET_ATE,g=G.my_global()}if n>0 then data.e=table.concat(aR)end
if m>0 then data.l=table.concat(aS)end
OF.util.send_all(OF.packet_stamp(data))F.sent=F.sent+1
return true
end
function G.hear_ate(data)
local F=G.field
if F==nil or data.g==G.my_global()then return false end
if type(data.e)=="string"then
for word in string.gmatch(data.e,"%x%x%x")do
local s=tonumber(word,16)if s~=nil and s>=1 and s<=F.n then F.gone[s]=true end
end
end
if type(data.l)=="string"then
for word in string.gmatch(data.l,"%x%x%x%x%x")do
local id=tonumber(word,16)if id~=nil and F.loose[id]~=nil then
F.loose[id]=nil
F.looseCount=F.looseCount-1
end
end
end
F.heard=F.heard+1
return true
end
if OF.packet_kind~=nil then
OF.packet_kind(K.PACKET_ATE,{round=true,fields={g="gi",e="str?",l="str?"}},G.hear_ate)
OF.packet_kind(K.PACKET_DROP,{round=true,fields={g="gi",s="int",p="str"}},G.hear_drop)end
function G.draw_pellets(F,r,ai)if F==nil then return 0 end
local bK,s=G.cam,G.screen
local cf,z0=G.to_world(0,0)
local ch,ci=G.to_world(s.w,s.h)
local rr=math.max(r or 14,2.2/bK.k)
local n=0
local a6=1+0.08*math.sin(F.frame*0.2)for cj=math.floor(cf/K.CELL),math.floor(ch/K.CELL)do
for ck=math.floor(z0/K.CELL),math.floor(ci/K.CELL)do
local aZ=F.cells[cj*4096+ck]if aZ~=nil then
for aH in pairs(aZ)do
if not F.gone[aH]then
local c=K.HUES[F.hue[aH]]if G.sprite("of_flat_disc",F.px[aH],F.pz[aH],rr*a6,c[1],c[2],c[3],255)then
n=n+1
end
end
end
end
end
end
for _,p in pairs(F.loose)do
local ba=F.frame-p.born
local x,z=p.x,p.z
if ba<K.FLIGHT then
local t=ba/K.FLIGHT
t=1-(1-t)*(1-t)x,z=p.fx+(p.x-p.fx)*t,p.fz+(p.z-p.fz)*t
end
local c=K.HUES[p.hue]or K.HUES[1]
local size=ai~=nil and ai(p.v)or rr*1.6
G.sprite("of_flat_glow",x,z,size*2.1,c[1],c[2],c[3],90)if G.sprite("of_flat_disc",x,z,size,c[1],c[2],c[3],255)then n=n+1 end
end
return n
end
function G.seats(roles)
local list={}for _,entry in ipairs(OF.util.connected_players())do
local role=OF.gamemodes.role(entry.localIndex)if role~=nil and roles[role]then list[#list+1]=entry.np.globalIndex end
end
table.sort(list)if OF.gamemodes.turned~=nil then list=OF.gamemodes.turned(list,293)end
if OF.teams.in_play()then
local order,at={},{}for i,bl in ipairs(OF.teams.LIST)do order[bl.key]=i end
for i,gi in ipairs(list)do
local li=OF.util.local_from_global(gi)at[gi]=(order[li~=nil and OF.teams.of(li)or""]or 9)*100+i
end
table.sort(list,function(a,b)return at[a]<at[b]end)end
return list
end
function G.same_side(a,b)return OF.teams.in_play()and OF.teams.same(a,b)end
function G.colour_of(list,aj)if OF.teams.in_play()then
local bL=OF.util.local_from_global(aj)if bL~=nil then return OF.teams.color_of(bL)end
end
return G.seat_colour(aj+1)end
function G.finish_sides()return OF.gamemodes.room_finish(OF.teams.result_text(),OF.gamemodes.team_winner(OF.teams.leader()))end
function G.top_side_score()
local top=0
for _,bn in ipairs(OF.teams.LIST)do top=math.max(top,OF.teams.score(bn.key)or 0)end
return top
end
function G.seat_of(list,az)for i,cl in ipairs(list)do if cl==az then return i end end
return nil
end
function G.fair_spot(F,who,count,a_,tries)
local best,aI=nil,-1
for k=1,tries or 8 do
local u,v=G.unit(F.seed,who*131+count,k*2+501),G.unit(F.seed,who*131+count,k*2+502)
local x,z
if F.radius~=nil then
local r=(F.radius*0.8)*math.sqrt(u)x,z=F.x+math.cos(v*2*math.pi)*r,F.z+math.sin(v*2*math.pi)*r
else
local aT=(F.half or 4000)*0.9
x,z=F.x+(u*2-1)*aT,F.z+(v*2-1)*aT
end
local near=math.huge
for _,o in ipairs(a_ or{})do
local d=math.sqrt((o.x-x)^2+(o.z-z)^2)-(o.r or 0)if d<near then near=d end
end
if near>aI then best,aI={x=x,z=z},near end
end
return best,aI
end
G.arenas=G.arenas or{}
function G.arena(key)
local ag=gGlobalSyncTable[key]if type(ag)~="string"or ag==""then return nil end
local kept=G.arenas[key]if kept==nil or kept.text~=ag then
local f={}for word in string.gmatch(ag,"%S+")do f[#f+1]=tonumber(word)end
kept={text=ag}if#f>=9 then
kept.round=f[1]kept.a={x=f[2],y=f[3],z=f[4],reach=f[5],n=f[6],level=f[7],area=f[8],seed=f[9]}end
G.arenas[key]=kept
end
if kept.a==nil then return nil end
local round=OF.packet_round~=nil and OF.packet_round()or kept.round
if kept.round~=round then return nil end
return kept.a
end
function G.arena_text(key,a7,players,bo,ab)if not(OF.util.is_host()or OF.util.publishHeld~=nil)then return nil end
if OF.util.is_host()and OF.gamemodes~=nil and type(OF.gamemodes.room_by_lead)=="function"and OF.gamemodes.room_by_lead()then
return nil
end
if G.arena(key)~=nil then return nil end
local modes=OF.gamemodes
local here=modes.here_place(0)if here==nil or here.level==nil then return nil end
local al=modes.round_place()if al==nil and not bo then return nil end
local anchor=modes.round_anchor~=nil and modes.round_anchor()or 0
local bb=gNetworkPlayers[anchor or 0]if bb==nil or bb.currAreaSyncValid==false then return nil end
if al~=nil and(al.level~=here.level or(al.area or 1)~=(here.area or 1))then return nil end
local x,y,z=ab~=nil and ab.x or 0,ab~=nil and ab.y or 0,ab~=nil and ab.z or 0
local round=OF.packet_round~=nil and OF.packet_round()or 0
local seed=(modes.round_seed~=nil and modes.round_seed()or round or 1)%1000000
return string.format("%.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f",round,x,y,z,a7,math.max(2,players or 2),here.level,here.area or 1,seed)end
G.POINTER={holder="flatfield",dead=22,fresh=3,ring=9}G.pointer=G.pointer or{on=false,dx=0,dz=0,far=0,at=-1000}
local ak=false
local T=0
function G.kbm()return OF.input~=nil and type(OF.input.kbm)=="table"and OF.input.kbm.on==true
end
local function U(on)if on==ak then return end
ak=on
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse(G.POINTER.holder,on)end
end
function G.read_pointer(hx,hz)T=T+1
local a0=G.pointer
if not G.kbm()or hx==nil or OF.util.menu_has_screen()then
a0.on=false
U(false)return nil
end
U(true)
local mx=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))
local my=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))if mx==nil or my==nil then a0.on=false return nil end
local cm,cn=G.to_screen(hx,hz)
local px,py=mx-cm,my-cn
local bd=math.sqrt(px*px+py*py)
local wx,wz=G.to_world(mx,my)
local dx,dz=wx-hx,wz-hz
local l=math.sqrt(dx*dx+dz*dz)a0.far,a0.at=bd,T
a0.on=bd>G.POINTER.dead and l>0.001
if a0.on then a0.dx,a0.dz=dx/l,dz/l end
if djui_hud_render_rect~=nil then
local r=G.POINTER.ring
djui_hud_set_color(255,255,0,230)djui_hud_render_rect(mx-r,my-1,r*2,2)djui_hud_render_rect(mx-1,my-r,2,r*2)end
return a0.on and a0 or nil
end
function G.pointer_dir()
local bM=G.pointer
if not bM.on or T-bM.at>G.POINTER.fresh or not G.kbm()then return nil end
return bM.dx,bM.dz,bM.far
end
function G.mouse(which,bp)if not G.kbm()or not OF.util.asks(OF.input,"mouse_pressed")then return false end
local b=which=="right"and(R_MOUSE_BUTTON or 4)or(L_MOUSE_BUTTON or 1)if bp then return OF.input.mouse_held(b)end
return OF.input.mouse_pressed(b)end
function G.release_pointer()G.pointer.on=false
U(false)return true
end
function G.stands_here(a,ad)
local np=gNetworkPlayers[ad or 0]if a==nil or np==nil then return false end
if np.currLevelNum~=a.level or np.currAreaIndex~=a.area then return false end
if(ad or 0)==0 then return true end
local co=OF.groups
return co==nil or type(co.beside)~="function"or co.beside(ad)==true
end
