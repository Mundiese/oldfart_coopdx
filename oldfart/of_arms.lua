local aJ=OF.bind("get_global_timer",0)
local cq=OF.bind("le_is_enabled",false)
OF=OF or{}
OF.arms=OF.arms or{}
local G=OF.arms
local fR={plain=true}
G.HOLE_STEPS=4
G.holeStats={calls=0,through=0,piecesTried=0}
local aG,aH,X,aj=20,160,20,10
local dh={{50,75},{120,145}}
local function bC(corner)
local s={{-aG,aG,0,aH,-aG,aG}}
for _,r in ipairs(dh)do
if corner then
s[#s+1]={-100,0,r[1],r[2],-aj,aj}
s[#s+1]={-aj,aj,r[1],r[2],-100,0}
else
s[#s+1]={-100,100,r[1],r[2],-aj,aj}
end
end
return s
end
G.HOLE_SHAPES={
[12]={col={{-100,100,0,aH,-X,X}},solid=bC(false)},
[13]={col={{-100,X,0,aH,-X,X},
{-X,X,0,aH,-100,-X}},
solid=bC(true)},
}
local function scaled(iE,lE,lF,lG)
local out={}
for i,b in ipairs(iE)do
out[i]={b[1]*lE,b[2]*lE,b[3]*lF,b[4]*lF,b[5]*lG,b[6]*lG}
end
return out
end
local function eA(params)
local gt=OF.stretch
if gt==nil or gt.JOIN_SIZES==nil or type(gt.join_decode)~="function"then return nil end
local ob=gt.JOIN_SIZES
local _,_,_,_,codes=gt.join_decode(params)
local aK,high,half=ob.fence/2,ob.fence_high,ob.rail
local col={{-aK,aK,0,high,-aK,aK}}
local solid={{-aK,aK,0,high,-aK,aK}}
for k=1,4 do
local code=codes[k]or 0
if code>0 then
local to=gt.join_reach(code)
local function jP(from,t,y0,y1)
if k==1 then return{from,to,y0,y1,-t,t}end
if k==3 then return{-to,-from,y0,y1,-t,t}end
if k==2 then return{-t,t,y0,y1,from,to}end
return{-t,t,y0,y1,-to,-from}
end
col[#col+1]=jP(aK,aK,0,high)
for _,r in ipairs(ob.rails)do solid[#solid+1]=jP(aK,half,r[1],r[2])end
end
end
return{col=col,solid=solid}
end
local cC={}
local function cg(gV)
local gW=cC[gV]
if gW~=nil then return gW or nil end
local j5=OF.stretch
local r=j5~=nil and j5.RECIPES~=nil and j5.RECIPES[gV]or nil
local spec=false
if r~=nil and type(r.parts)=="table"and(r.boxes~=nil or r.solid~=nil)then
local col={}
if r.boxes~=nil then
for _,b in ipairs(r.boxes)do col[#col+1]={b[1],b[2],b[3],b[4],b[5],b[6]}end
else
col[1]={-r.solid[1]/2,r.solid[1]/2,0,r.solid[2],-r.solid[3]/2,r.solid[3]/2}
end
local solid={}
for _,p in ipairs(r.parts)do solid[#solid+1]={p[2],p[3],p[4],p[5],p[6],p[7]}end
local open=false
for _,c in ipairs(col)do
for i=1,7 do
for j=1,7 do
for k=1,3 do
local x=c[1]+(c[2]-c[1])*i/8
local y=c[3]+(c[4]-c[3])*j/8
local z=c[5]+(c[6]-c[5])*k/4
local inside=false
for _,s in ipairs(solid)do
if x>=s[1]and x<=s[2]and y>=s[3]and y<=s[4]and z>=s[5]and z<=s[6]then
inside=true
break
end
end
if not inside then open=true end
end
end
end
end
if open then spec={col=col,solid=solid}end
end
cC[gV]=spec
return spec or nil
end
G.prop_hole_spec=cg
function G.rail_spec(w,h,d)
local function od(v)return math.floor(v/w*200+0.5)end
local function lH(v)return math.floor(v/h*200+0.5)end
local n=math.max(1,math.floor(w/200+0.5))
local dK=math.max(1,od(20))
local e3={{-100,100,0,lH(40),-60,60},{-100,100,200-lH(30),200,-70,70}}
for i=0,n do
local iF=-100+math.floor(i*200/n+0.5)
iF=math.max(-100+dK,math.min(100-dK,iF))
e3[#e3+1]={iF-dK,iF+dK,0,200,-100,100}
end
local lI,lJ,lK=w/200,h/200,d/200
return{col=scaled({{-100,100,0,200,-100,100}},lI,lJ,lK),solid=scaled(e3,lI,lJ,lK)}
end
local ch=setmetatable({},{__mode="k"})
local function di(o)
local S=OF.spawner
if S==nil or S.BLOCK==nil or type(obj_has_behavior_id)~="function"then return nil end
local params=math.floor(tonumber(o.oBehParams)or 0)
local bH=ch[o]
if bH~=nil and bH.params==params and bH.x==o.oPosX and bH.y==o.oPosY
and bH.z==o.oPosZ and bH.yaw==o.oFaceAngleYaw then
return bH.piece or nil
end
local piece=false
if obj_has_behavior_id(o,S.BLOCK)~=0 then
local ST=OF.stretch
local byte=(params&0xFFFFFFFF)>>16&0xFF
local spec,iG,iH,iI=nil,1,1,1
if ST~=nil and ST.JOIN_BYTES~=nil and ST.JOIN_BYTES[byte]~=nil then
if byte==ST.JOIN_FENCE then spec=eA(params)end
elseif ST~=nil and type(ST.is_prop)=="function"and ST.is_prop(byte)then
local jQ=ST.prop_decode(params)
spec=jQ~=nil and cg(jQ)or nil
elseif G.HOLE_SHAPES[byte]~=nil then
spec=G.HOLE_SHAPES[byte]
if ST~=nil and type(ST.sized)=="function"and ST.sized(params)then
local _,_,w,h,d=ST.shape_decode(params)
iG,iH,iI=w,h,d
end
end
if spec~=nil then
if iG~=1 or iH~=1 or iI~=1 then
spec={col=scaled(spec.col,iG,iH,iI),solid=scaled(spec.solid,iG,iH,iI)}
end
piece={x=o.oPosX,y=o.oPosY,z=o.oPosZ,yaw=o.oFaceAngleYaw or 0,spec=spec}
end
end
ch[o]={params=params,x=o.oPosX,y=o.oPosY,z=o.oPosZ,yaw=o.oFaceAngleYaw,
piece=piece}
return piece or nil
end
local ag,b4,ci,cj=nil,nil,nil,nil
local av=512
local function dj()
local V=OF.venues
local key=V~=nil and V.built or nil
local now=aJ()
if ci==now and cj==key then return ag end
ci,cj=now,key
local rows=key~=nil and G.VENUE_RAILS~=nil and G.VENUE_RAILS[key]or nil
if rows==nil then
ag,b4=nil,nil
return nil
end
local function e4(x,y,z)
if V~=nil and type(V.carry_point)=="function"then return V.carry_point(x,y,z)end
return x,y,z
end
local lL,lM,lN=e4(0,0,0)
local lO,by,lP=e4(1000,1000,1000)
local jR=key..":"..math.floor(lO-lL)..":"..math.floor(by-lM)..":"..math.floor(lP-lN)
if b4==jR then return ag end
local lQ,oe,lR=(lO-lL)/1000,(by-lM)/1000,(lP-lN)/1000
ag,b4={},jR
for _,r in ipairs(rows)do
local x,y,z=e4(r[1],r[2],r[3])
local yaw=math.floor((r[7]or 0)*0x10000/360+0.5)
local dv=(math.floor((r[7]or 0)/90+0.5))%2==1
local lS=r[4]*(dv and lR or lQ)
local lT=r[6]*(dv and lQ or lR)
local piece={x=x,y=y,z=z,yaw=yaw,spec=G.rail_spec(lS,r[5]*oe,lT)}
local cs=math.max(lS,lT)/2+4
for og=math.floor((x-cs)/av),math.floor((x+cs)/av)do
for oh=math.floor((z-cs)/av),math.floor((z+cs)/av)do
local k=og*65536+oh
local list=ag[k]
if list==nil then list={};ag[k]=list end
list[#list+1]=piece
end
end
end
return ag
end
local function e5(piece,x,y,z,dx,dy,dz)
local c,s=piece.c,piece.s
if c==nil then
local a=(piece.yaw%0x10000)*math.pi/0x8000
c,s=math.cos(a),math.sin(a)
piece.c,piece.s=c,s
end
local lU,py,lV=x-piece.x,y-piece.y,z-piece.z
return lU*c-lV*s,py,lU*s+lV*c,dx*c-dz*s,dy,dx*s+dz*c
end
local gX=math.huge
local function e6(lW,lX,o,d,t0,t1)
if d>-1e-9 and d<1e-9 then
if o<lW or o>lX then return nil end
return t0,t1
end
local a,c=(lW-o)/d,(lX-o)/d
if a>c then a,c=c,a end
if a>t0 then t0=a end
if c<t1 then t1=c end
if t0>t1 then return nil end
return t0,t1
end
local function a0(oi,oj,ol,dx,dy,dz,b)
local gY,j6=e6(b[1],b[2],oi,dx,-gX,gX)
if gY==nil then return nil end
gY,j6=e6(b[3],b[4],oj,dy,gY,j6)
if gY==nil then return nil end
return e6(b[5],b[6],ol,dz,gY,j6)
end
G.box_span=a0
function G.hole_pass(piece,om,oo,oq,dx,dy,dz,t)
local lx,ly,lz,gZ,g_,g0=e5(piece,om,oo,oq,dx,dy,dz)
local col,solid=piece.spec.col,piece.spec.solid
local dw=false
for _,b in ipairs(col)do
local a=a0(lx,ly,lz,gZ,g_,g0,b)
if a~=nil and math.abs(a-t)<=2 then dw=true;break end
end
if not dw then return nil end
local out=t
for _=1,8 do
local moved=false
for _,b in ipairs(col)do
local a,c=a0(lx,ly,lz,gZ,g_,g0,b)
if a~=nil and a<=out+0.5 and c>out+0.01 then out,moved=c,true end
end
if not moved then break end
end
local best=nil
for _,b in ipairs(solid)do
local a,c=a0(lx,ly,lz,gZ,g_,g0,b)
if a~=nil and c>=t-0.5 and a<=out then
local at=math.max(a,t)
if best==nil or at<best then best=at end
end
end
if best~=nil then return"hit",best end
return"out",out
end
function G.hole_piece(gu,ot,p9,ou)
local o=gu.object
if o~=nil then return di(o)end
if G.VENUE_RAILS==nil then return nil end
local cells=dj()
if cells==nil then return nil end
local list=cells[math.floor(ot/av)*65536+math.floor(ou/av)]
return list
end
local function jS(...)
local fn=(OF.shadowed~=nil and OF.shadowed.collision_find_surface_on_ray)or _G.collision_find_surface_on_ray
if type(fn)~="function"then return nil end
return fn(...)
end
function G.ray_wall(x,y,z,vx,vy,vz)
local r=jS(x,y,z,vx,vy,vz)
if r==nil or r.surface==nil or r.hitPos==nil then return r end
local az=r.surface
local hx,hy,hz=r.hitPos.x,r.hitPos.y,r.hitPos.z
local found=G.hole_piece(az,hx,hy,hz)
if found==nil then return r end
local eB=math.sqrt(vx*vx+vy*vy+vz*vz)
if eB<0.001 then return r end
local dx,dy,dz=vx/eB,vy/eB,vz/eB
local aN=G.holeStats
aN.calls=aN.calls+1
local ox,oy,oz,e7=x,y,z,0
for _=1,G.HOLE_STEPS do
local t=(hx-ox)*dx+(hy-oy)*dy+(hz-oz)*dz
local aY,at=nil,nil
if found.spec~=nil then
aN.piecesTried=aN.piecesTried+1
aY,at=G.hole_pass(found,ox,oy,oz,dx,dy,dz,t)
else
for _,piece in ipairs(found)do
aN.piecesTried=aN.piecesTried+1
aY,at=G.hole_pass(piece,ox,oy,oz,dx,dy,dz,t)
if aY~=nil then break end
end
end
if aY==nil then
return{surface=az,hitPos={x=hx,y=hy,z=hz}}
end
if aY=="hit"then
return{surface=az,hitPos={x=ox+dx*at,y=oy+dy*at,z=oz+dz*at}}
end
aN.through=aN.through+1
e7=e7+at+1
ox,oy,oz=ox+dx*(at+1),oy+dy*(at+1),oz+dz*(at+1)
local left=eB-e7
if left<=0 then
return{surface=nil,hitPos={x=x+vx,y=y+vy,z=z+vz}}
end
r=jS(ox,oy,oz,dx*left,dy*left,dz*left)
if r==nil or r.surface==nil or r.hitPos==nil then
return{surface=nil,hitPos={x=x+vx,y=y+vy,z=z+vz}}
end
az=r.surface
hx,hy,hz=r.hitPos.x,r.hitPos.y,r.hitPos.z
found=G.hole_piece(az,hx,hy,hz)
if found==nil then return{surface=az,hitPos={x=hx,y=hy,z=hz}}end
end
return{surface=az,hitPos={x=hx,y=hy,z=hz}}
end
G.VENUE_RAILS={
brinemark={
{-485,650,-2750,500,160,30,90},
{485,650,-2750,500,160,30,90},
{-4100,600,-1785,1200,160,30,0},
{-4685,600,-1585,370,160,30,90},
{-3515,600,-1585,370,160,30,90},
{-3450,600,-385,1100,160,30,0},
{-2885,600,-785,830,160,30,90},
{4100,600,-1785,1200,160,30,0},
{3515,600,-1585,370,160,30,90},
{4685,600,-1585,370,160,30,90},
{3450,600,-385,1100,160,30,0},
{2885,600,-785,830,160,30,90},
{0,600,-715,3400,160,30,0},
{-1500,600,915,400,160,30,0},
{0,600,915,1600,160,30,0},
{1500,600,915,400,160,30,0},
{-1715,600,350,1100,160,30,90},
{1715,600,350,1100,160,30,90},
{-3300,600,3315,600,160,30,0},
{-3300,600,3685,600,160,30,0},
{3300,600,3315,600,160,30,0},
{3300,600,3685,600,160,30,0},
},
copperfall={
{-300,0,2315,600,120,30,0},
{-300,0,2685,600,120,30,0},
{315,600,2525,550,140,30,90},
{585,600,2525,550,140,30,90},
{-315,900,500,400,160,30,90},
{-515,900,315,370,160,30,0},
{-515,900,685,370,160,30,0},
{-950,900,-185,300,160,30,0},
{-1085,900,-35,270,160,30,90},
{-815,900,-35,270,160,30,90},
{-550,900,-2315,700,140,30,0},
{-885,900,-2515,370,140,30,90},
},
courtside={
{-1650,0,4315,700,110,30,0},
{0,0,4315,1400,110,30,0},
{1650,0,4315,700,110,30,0},
},
gloamfield={
{-3285,600,625,1750,160,30,90},
{-3710,0,-235,820,160,30,0},
{-885,1200,-2900,700,500,30,90},
{-585,1200,-2565,570,500,30,0},
{-315,1200,-2790,420,500,30,90},
},
gullwick={
{-1800,300,-620,400,160,40,0},
{1600,300,-620,600,160,40,0},
{400,300,280,1800,160,40,0},
{2050,300,-620,300,160,40,0},
{2750,300,-620,300,160,40,0},
{-2080,500,2125,1650,160,40,90},
{-1720,500,2175,1550,160,40,90},
{600,600,1015,400,160,30,0},
{415,600,1165,270,160,30,90},
{785,600,1165,270,160,30,90},
{1985,600,1725,450,160,30,90},
{1785,600,1515,370,160,30,0},
{1785,600,1935,370,160,30,0},
{900,600,1965,1000,160,30,0},
{1250,600,2035,300,160,30,0},
{1085,600,2160,280,160,30,90},
{-800,900,-2785,1100,160,30,0},
{2400,600,-685,400,160,30,0},
{2215,600,-485,370,160,30,90},
{2585,600,-485,370,160,30,90},
{2615,600,350,900,160,30,90},
{5250,200,-1980,1300,160,40,0},
{4900,200,380,600,160,40,0},
},
hollin={
{-15,2400,-300,1000,160,30,90},
{415,2400,-285,1030,160,30,90},
{200,2400,215,400,160,30,0},
{3585,2400,-300,1000,160,30,90},
{4015,2400,-285,1030,160,30,90},
{3800,2400,215,400,160,30,0},
{-3585,2400,-300,1000,160,30,90},
{-4015,2400,-285,1030,160,30,90},
{-3800,2400,215,400,160,30,0},
},
millbrookgreen={
{2700,50,3100,1000,160,60,90},
{-2700,50,-3100,1000,160,60,270},
},
palmglass={
{-250,600,-1115,1700,160,30,0},
{1115,600,-250,1700,160,30,90},
{250,600,1115,1700,160,30,0},
{-1115,600,250,1700,160,30,90},
},
rimeholt={
{-1750,600,-2295,1100,160,30,0},
{-1750,600,-1305,1100,160,30,0},
{-2315,600,-1800,1020,160,30,90},
{-1185,600,-1800,1020,160,30,90},
{8550,3000,585,2900,160,30,0},
},
slagpit={
{-435,900,-3380,1060,160,30,90},
{435,900,-3380,1060,160,30,90},
},
tramyard={
{2200,180,-3100,960,90,60,0},
{6450,480,-2816,1700,140,60,0},
{2830,320,2300,1200,120,60,90},
{5190,320,2300,1200,120,60,90},
{0,0,2020,2000,100,40,0},
{-3000,0,3900,3000,100,40,0},
{200,0,5020,2400,70,40,0},
{3520,0,4180,820,400,40,90},
},
vantage={
{-965,900,1055,90,160,30,90},
{-635,900,1055,90,160,30,90},
{-800,900,985,360,160,30,0},
{635,900,1055,90,160,30,90},
{965,900,1055,90,160,30,90},
{800,900,985,360,160,30,0},
{-2485,1200,-900,600,160,30,90},
{-4700,600,1585,400,160,30,0},
{-5085,600,1385,370,160,30,90},
{-4515,600,1385,370,160,30,90},
{-4750,600,-615,500,160,30,0},
{-4485,600,-115,1030,160,30,90},
{-3050,600,1785,1500,160,30,0},
{-1915,600,1235,1070,160,30,90},
{2485,1200,-900,600,160,30,90},
{4700,600,1585,400,160,30,0},
{4515,600,1385,370,160,30,90},
{5085,600,1385,370,160,30,90},
{4750,600,-615,500,160,30,0},
{4485,600,-115,1030,160,30,90},
{3050,600,1785,1500,160,30,0},
{1915,600,1235,1070,160,30,90},
{-1285,600,-2500,1800,160,30,90},
{-715,600,-2500,1800,160,30,90},
{715,600,-2500,1800,160,30,90},
{1285,600,-2500,1800,160,30,90},
{-4115,0,2100,200,160,30,90},
{-3485,0,2100,200,160,30,90},
{-315,0,2100,200,160,30,90},
{315,0,2100,200,160,30,90},
{3485,0,2100,200,160,30,90},
{4115,0,2100,200,160,30,90},
{4485,0,2600,400,160,30,90},
{4915,0,2600,400,160,30,90},
{4700,0,2815,460,160,30,0},
{-4915,0,2600,400,160,30,90},
{-4485,0,2600,400,160,30,90},
{-4700,0,2815,460,160,30,0},
},
vespergrand={
{-750,600,855,400,160,30,0},
{-535,600,305,1130,160,30,90},
{150,600,135,800,160,30,0},
{150,600,1065,800,160,30,0},
{-265,600,600,960,160,30,90},
{565,600,600,960,160,30,90},
{-1625,1200,-45,350,160,30,0},
{-1815,1200,-640,1220,160,30,90},
{-1435,1200,-640,1220,160,30,90},
{150,1200,135,800,160,30,0},
{150,1200,1065,800,160,30,0},
{-265,1200,600,960,160,30,90},
{565,1200,600,960,160,30,90},
},
wrenmere={
{-1085,900,-2900,1340,160,30,90},
{-715,900,-2900,600,160,30,90},
{1085,900,-2900,1340,160,30,90},
{715,900,-2900,600,160,30,90},
{0,900,-3585,2140,160,30,0},
{0,900,-2215,2140,160,30,0},
{0,900,-3215,1400,160,30,0},
{0,900,-2585,1400,160,30,0},
{-450,600,-1315,500,160,30,0},
{450,600,-1315,500,160,30,0},
{-450,600,315,500,160,30,0},
{-985,600,515,370,160,30,90},
{-215,600,515,370,160,30,90},
{450,600,315,500,160,30,0},
{215,600,515,370,160,30,90},
{985,600,515,370,160,30,90},
{0,600,1365,1000,160,30,0},
{-515,600,1140,480,160,30,90},
},
}
local W={
pistol={name="Pistol",near=30,far=22,full=900,min=2000,reach=6000,
rpm=360,auto=false,mag=12,spare=60,reload=36,
spread=0.35,bloom=0.25,bloomMax=1.0,settle=0.2,climb=0.15,
moving=0.5,assist=24,zones="std",sound="pistol"},
mpistol={name="Machine pistol",near=20,far=12,full=400,min=1000,reach=5000,
rpm=900,auto=true,mag=20,spare=100,reload=40,
spread=0.7,bloom=0.12,bloomMax=1.2,settle=0.25,climb=0.1,
moving=0.5,assist=24,zones="std",sound="machinepistol"},
smg={name="SMG",near=26,far=14,full=600,min=1500,reach=8000,
rpm=800,auto=true,mag=32,spare=160,reload=48,
spread=0.55,bloom=0.1,bloomMax=1.1,settle=0.25,climb=0.08,
moving=0.45,assist=22,zones="std",sound="smg"},
ar={name="Assault rifle",near=30,far=18,full=700,min=2000,reach=12000,
rpm=600,auto=true,mag=30,spare=150,reload=54,
spread=0.3,bloom=0.08,bloomMax=0.8,settle=0.2,climb=0.08,
moving=0.5,assist=20,zones="std",sound="rifle"},
lmg={name="LMG",near=32,far=24,full=1800,min=3600,reach=14000,
rpm=520,auto=true,mag=100,spare=200,reload=120,
spread=0.4,bloom=0.05,bloomMax=1.0,settle=0.15,climb=0.05,
moving=0.9,assist=20,zones="std",sound="lmg",pierce=1,pierceFall=0.6},
hmg={name="HMG",near=45,far=40,full=2200,min=4500,reach=16000,
rpm=320,auto=true,mag=60,spare=120,reload=135,
spread=0.7,bloom=0.1,bloomMax=1.3,settle=0.15,climb=0.12,
moving=0.9,assist=20,zones="std",sound="hmg",kick=true,pierce=1,pierceFall=0.7},
shotgun={name="Shotgun",near=16,far=6,full=450,min=900,reach=1100,
pellets=8,rpm=69,auto=false,mag=6,spare=30,reload=20,
shells=true,spread=4.0,bloom=0,bloomMax=0,settle=1,climb=0.6,
moving=0.3,assist=16,zones="std",sound="shotgun",kick=true},
sniper={name="Sniper rifle",near=70,far=70,full=20000,min=20000,reach=20000,
rpm=45,auto=false,mag=5,spare=25,reload=75,
spread=0.05,bloom=0,bloomMax=0,settle=1,climb=1.6,
moving=3.0,assist=30,zones="sniper",sound="sniper",kick=true},
revolver={name="Thumper",near=55,far=45,full=900,min=2400,reach=7000,
rpm=150,auto=false,mag=6,spare=36,reload=54,
spread=0.3,bloom=0.6,bloomMax=1.6,settle=0.15,climb=0.5,
moving=0.6,assist=24,zones="std",sound="revolver",kick=true,zk=3.0,
reloadLayer="cylinder"},
dbarrel={name="Twinbore",near=18,far=7,full=400,min=850,reach=1000,
pellets=10,rpm=225,auto=false,mag=2,spare=32,reload=42,
spread=4.6,bloom=0,bloomMax=0,settle=1,climb=0.9,
moving=0.3,assist=16,zones="std",sound="twinbore",kick=true,zk=2.0,
reloadLayer="breakopen"},
autoshot={name="Hailstorm",near=12,far=5,full=380,min=800,reach=950,
pellets=8,rpm=300,auto=true,mag=12,spare=48,reload=66,
spread=4.2,bloom=0.15,bloomMax=1.0,settle=0.4,climb=0.5,
moving=0.4,assist=16,zones="std",sound="hailstorm",kick=true,zk=2.0},
burst={name="Rattler",near=30,far=22,full=1300,min=2800,reach=12000,
rpm=900,auto=false,burst=3,burstRest=5,mag=30,spare=150,reload=54,
spread=0.25,bloom=0.06,bloomMax=0.7,settle=0.22,climb=0.07,
moving=0.5,assist=20,zones="std",sound="rattler",zk=1.9},
dmr={name="Longreach",near=40,far=34,full=2400,min=6000,reach=16000,
rpm=300,auto=false,mag=15,spare=75,reload=60,
spread=0.12,bloom=0.35,bloomMax=1.2,settle=0.2,climb=0.6,
moving=1.6,assist=26,zones="sniper",sound="longreach",kick=true,zk=2.6},
drumsmg={name="Drummer",near=28,far=15,full=700,min=1600,reach=8000,
rpm=680,auto=true,mag=50,spare=200,reload=72,
spread=0.6,bloom=0.1,bloomMax=1.2,settle=0.22,climb=0.09,
moving=0.5,assist=22,zones="std",sound="drummer",zk=1.6},
starshot={name="Starshot",near=120,far=120,full=6000,min=6000,reach=6000,
rpm=180,auto=false,mag=20,spare=160,reload=60,
spread=0.2,bloom=0.4,bloomMax=1.2,settle=0.2,climb=0.6,
moving=0.5,assist=30,zones="std",sound="starshot",zk=8.0,
wonder="star"},
gale={name="Gale Cannon",near=60,far=60,full=900,min=900,reach=900,
rpm=40,auto=false,mag=2,spare=12,reload=90,
spread=0.5,bloom=0,bloomMax=0,settle=1,climb=1.4,
moving=0.9,assist=60,zones="std",sound="gale",kick=true,zk=10.0,
wonder="gale"},
arc={name="Arc Lantern",near=150,far=150,full=4000,min=4000,reach=4000,
rpm=60,auto=false,mag=3,spare=15,reload=75,
spread=0.15,bloom=0,bloomMax=0,settle=1,climb=0.9,
moving=0.6,assist=40,zones="std",sound="arclantern",kick=true,zk=30.0,
wonder="arc"},
pike={name="Pike",near=67,far=50,full=1800,min=4500,reach=14000,
rpm=75,auto=false,mag=7,spare=42,reload=18,shells=true,
spread=0.15,bloom=0.3,bloomMax=1.0,settle=0.2,climb=0.9,
moving=1.2,assist=26,zones="sniper",sound="pike",kick=true,zk=2.8,
cycle="lever",pierce=2,pierceFall=0.75},
quarrel={name="Quarrel",near=120,far=120,full=6000,min=6000,reach=6000,
rpm=40,auto=false,mag=1,spare=20,reload=45,reloadLayer="draw",
spread=0.1,bloom=0,bloomMax=0,settle=1,climb=0.5,
moving=0.8,assist=22,zones="std",sound="quarrel",zk=5.0,
projectile={speed=120,drop=0.9,life=75,model="bolt"},silent=true},
mortar={name="Mortarette",near=100,far=100,full=4000,min=4000,reach=4000,
rpm=60,auto=false,mag=1,spare=8,reload=50,reloadLayer="breakopen",
spread=0.2,bloom=0,bloomMax=0,settle=1,climb=1.4,
moving=0.9,assist=18,zones="std",sound="mortar",kick=true,zk=9.0,
projectile={speed=62,drop=1.5,life=90,model="shell"},
splash=450,splashZk=900},
jacks={name="Pair of Jacks",near=18,far=11,full=400,min=1000,reach=5000,
rpm=700,auto=true,mag=20,spare=160,reload=60,
spread=0.9,bloom=0.1,bloomMax=1.6,settle=0.25,climb=0.07,
moving=0.4,assist=24,zones="std",sound="jacks",zk=1.6,akimbo=true},
rime={name="Rimefang",near=0,far=0,full=700,min=700,reach=700,
rpm=600,auto=true,mag=60,spare=240,reload=100,
spread=1.2,bloom=0,bloomMax=0,settle=1,climb=0.05,
moving=0.9,assist=50,zones="std",sound="rimefang",zk=4.0,
wonder="rime"},
}
G.WEAPONS=W
W.warp={name="Warp gun",near=0,far=0,full=1,min=1,reach=0x8000,
rpm=120,auto=false,mag=99,spare=0,reload=1,
spread=0,bloom=0,bloomMax=0,settle=1,climb=0.25,
moving=0,assist=0,zones="std",sound="warp",warp=true}
W.paint={name="Paintball gun",near=10,far=7,full=900,min=2400,reach=4500,
rpm=300,auto=false,mag=40,spare=200,reload=50,
spread=0.6,bloom=0.2,bloomMax=1.4,settle=0.25,climb=0.08,
moving=0.4,assist=18,zones="std",sound="paintball",paint=true}
for key,k in pairs({pistol=1.5,mpistol=1.6,smg=1.6,ar=1.8,lmg=1.8,hmg=2.0,
shotgun=2.0,sniper=3.5})do
W[key].zk=W[key].zk or k
end
for key,k in pairs({drumsmg=0.98,ar=0.97,burst=0.97,lmg=0.9,hmg=0.85,autoshot=0.95,
dmr=0.95,sniper=0.95,pike=0.95,quarrel=0.97,mortar=0.9})do
W[key].move=k
end
G.ORDER={"pistol","mpistol","smg","ar","lmg","hmg","shotgun","sniper",
"revolver","dbarrel","autoshot","burst","dmr","drumsmg","starshot","gale","arc"}
function G.is_wonder(key)
local w=W[key or""]
return w~=nil and w.wonder~=nil
end
G.UP_NAMES={pistol="Pistol Royale",mpistol="Hornet Twin",smg="Wasp Nest",ar="Iron Chorus",
lmg="Grand Reserve",hmg="Mountainbreaker",shotgun="Thunder Box",sniper="Long Goodbye",
revolver="Big Thumper",dbarrel="Twin Thunders",autoshot="Hail Mary",burst="Rattlesnake",
dmr="Longest Reach",drumsmg="Kettle Drummer",starshot="Supernova",gale="Tempest Cannon",
arc="Storm Lantern"}
G.UP_NAMES.pike,G.UP_NAMES.quarrel,G.UP_NAMES.mortar="Lancer's Pike","Grand Quarrel",
"Mortar Royale"
G.UP_NAMES.jacks,G.UP_NAMES.rime="Full House","Hoarfrost Fang"
G.UP_ORDER={}
local function dA(key)
local w,up=W[key],{}
for k,v in pairs(w)do up[k]=v end
up.base,up.upgraded,up.name=key,true,G.UP_NAMES[key]
up.mag=math.floor(w.mag*1.5+0.5)
up.spare=math.floor(w.spare*1.5+0.5)
up.zk=(w.zk or 1)*2.2
up.reload=math.floor(w.reload*0.85+0.5)
W["up_"..key]=up
G.ORDER[#G.ORDER+1]="up_"..key
G.UP_ORDER[#G.UP_ORDER+1]=key
end
for _,key in ipairs({"pistol","mpistol","smg","ar","lmg","hmg","shotgun","sniper","revolver",
"dbarrel","autoshot","burst","dmr","drumsmg","starshot","gale","arc"})do
dA(key)
end
for _,key in ipairs({"pike","quarrel","mortar","jacks","rime"})do
G.ORDER[#G.ORDER+1]=key
end
for _,key in ipairs({"pike","quarrel","mortar","jacks","rime"})do
dA(key)
end
G.ORDER[#G.ORDER+1]="paint"
function G.base_of(key)
local w=W[key or""]
return w~=nil and w.base or key
end
function G.kit_scale(name,key)
local kit=G.kit_mode and G.kit_mode()or nil
if kit==nil and OF.gamemodes~=nil and type(OF.gamemodes.current)=="function"then
local g1=OF.gamemodes.current()
if g1~=nil and G.MODES[g1.key]then kit=g1 end
end
local f=kit~=nil and kit["arms_"..name]or nil
if type(f)~="function"then return 1 end
local ok,k=pcall(f,key)
if ok and type(k)=="number"and k>0 then return k end
return 1
end
G.INDEX={}
for at,key in ipairs(G.ORDER)do G.INDEX[key]=at end
G.ZONE_NAMES={"head","chest","stomach","arms","legs","feet"}
G.ZONE={head=1,chest=2,stomach=3,arms=4,legs=5,feet=6}
local bS={
std={head=1.4,chest=1.0,stomach=1.0,arms=0.9,legs=0.9,feet=0.75},
sniper={head=1.5,chest=1.15,stomach=1.0,arms=0.9,legs=0.85,feet=0.7},
}
G.ZONES=bS
local gv=26
G.CLASSES={
{key="breacher",name="Breacher",primary="ar",secondary="pistol",move=0.97,
lethal="sticky",blurb="assault rifle and pistol - good at every range"},
{key="skirmisher",name="Skirmisher",primary="smg",secondary="mpistol",move=1.0,
lethal="sticky",tactical="smoke",blurb="SMG and machine pistol - fast, and deadly up close"},
{key="anchor",name="Anchor",primary="lmg",secondary="pistol",move=0.9,
lethal="fan",blurb="LMG and pistol - a hundred rounds to hold a lane"},
{key="marksman",name="Marksman",primary="sniper",secondary="pistol",move=0.95,
lethal="charge",tactical="smoke",blurb="sniper rifle and pistol - a headshot is a kill"},
{key="warden",name="Warden",primary="hmg",secondary="shotgun",move=0.85,
tactical="whirl",blurb="HMG and shotgun - holds the door at any range"},
}
G.CLASS_BY={}
for _,c in ipairs(G.CLASSES)do G.CLASS_BY[c.key]=c end
G.KITS={
breacher={{"ar","pistol"},{"burst","revolver"},{"autoshot","pistol"}},
skirmisher={{"smg","mpistol"},{"drumsmg","mpistol"},{"smg","dbarrel"},{"smg","jacks"}},
anchor={{"lmg","pistol"},{"lmg","revolver"}},
marksman={{"sniper","pistol"},{"dmr","pistol"},{"dmr","revolver"},{"pike","revolver"}},
warden={{"hmg","shotgun"},{"autoshot","dbarrel"},{"hmg","dbarrel"}},
}
G.HEALTH=100
G.WHEEL_UNITS=32
function G.wheel_units(d)
d=tonumber(d)or 0
if d<=0 then return 0 end
return math.max(1,math.ceil(d*G.WHEEL_UNITS/G.HEALTH-1e-9))
end
G.REGEN_AFTER=5*30
G.REGEN_PER_FRAME=25/30
local cD=4
local bD=8
local aA=12
local bi=12*30
G.LOADOUT_ROW={
key="loadout",name="Weapons",
help="five classes with their own guns, or the old one-shot rifle",
choices={
{key="classes",name="five classes",
help="100 health, hit zones and regen; pick a class at spawn"},
{key="marksman",name="snipers only",
help="everybody a Marksman - headshots kill, chests do not"},
{key="rifle",name="one-shot rifle",
help="the old bolt rifle for everybody - one shot, one kill"},
},
}
G.MODES={shooter=true,bounty=true,snd=true,domination=true,ctf=true,oneflag=true}
local function N()
local modes=OF.gamemodes
if modes==nil or type(modes.current)~="function"then return nil end
local g2=modes.current()
if g2~=nil and g2.armsKit==true then return g2 end
return nil
end
G.kit_mode=N
G.PACKET_HIT="armhit"
local S={
cls=nil,nextCls=nil,hp=100,hurtAt=-9999,slots=nil,slot=1,
nextAt=0,reloadAt=nil,bloom=0,climb=0,burst=0,heldB=false,
pending={},mark=nil,dirs={},tracer={at=-9999,n=0},
heard={},lastZone={},pick={open=false,cursor=1},
round=nil,respawnPending=false,lastPicked="breacher",shownHp=100,
}
G.state=S
local function J()
return aJ()or 0
end
local function aa()
local modes=OF.gamemodes
if modes==nil or modes.since_start==nil then return 0 end
return math.floor((modes.since_start()or 0)*30)
end
G.round_frame=aa
local function O(v,lY,lZ)
if v<lY then return lY end
if v>lZ then return lZ end
return v
end
function G.loadout()
local modes=OF.gamemodes
if modes==nil or type(modes.current)~="function"then return nil end
local g3=modes.current()
if g3==nil or not(G.MODES[g3.key]or g3.armsKit==true)then return nil end
local pick=modes.option_now("loadout")
if pick==nil then pick=G.LOADOUT_ROW.choices[1].key end
return pick
end
local function R()
local ov=OF.groups
if ov~=nil and type(ov.round_here)=="function"then return ov.round_here()end
local modes=OF.gamemodes
return modes~=nil and type(modes.is_running)=="function"and modes.is_running()
end
G.round_holds_arms=R
function G.free_gun()
local modes=OF.gamemodes
if modes==nil or type(modes.is_running)~="function"or R()then return nil end
if not OF.util.asks(OF.cheats,"setting")then return nil end
if OF.util.asks(OF.cheats,"is_on")and OF.cheats.is_on("warpgun")then return"warp"end
local key=OF.cheats.setting("sniper","gun",nil)
if key==nil or W[key]==nil then return nil end
return key
end
local ck={}
function G.free_class(key)
local c=ck[key]
if c==nil then
c={key="free",name=W[key].name,primary=key,move=1}
ck[key]=c
end
return c
end
function G.on()
if G.free_gun()~=nil then return true end
local pick=G.loadout()
if pick==nil or pick=="rifle"then return false end
local ow=OF.groups
if ow~=nil and type(ow.round_here)=="function"and not ow.round_here(true)then return false end
local modes=OF.gamemodes
local st=modes.state()
return st==modes.ACTIVE or st==modes.COUNTDOWN
end
function G.live()
if G.free_gun()~=nil then return OF.util.can_play(0)end
if not G.on()then return false end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
if not OF.util.can_play(0)then return false end
if OF.gamemodes.is_out(0)then return false end
if OF.groups.plays(0)==false then
return false
end
return true
end
function G.held_short()
local w,g4=G.weapon()
return w~=nil and g4~=nil and type(w.spare)=="number"and(g4.spare or 0)<w.spare
end
function G.refill_held()
local w,e8=G.weapon()
if w==nil or e8==nil or type(w.spare)~="number"or(e8.spare or 0)>=w.spare then return false end
e8.spare=w.spare
return true
end
function G.health_plate_shown()
return G.free_gun()==nil and G.live()
end
function G.owns_trigger()
return G.live()
end
local function bj()
local free=G.free_gun()
if free~=nil then return G.free_class(free)end
local kit=N()
if kit~=nil and type(kit.arms_class)=="function"then
local ok,bT=pcall(kit.arms_class)
if ok and type(bT)=="table"and W[bT.primary or""]~=nil
and(bT.secondary==nil or W[bT.secondary]~=nil)then
return bT
end
end
if G.loadout()=="marksman"then return G.CLASS_BY.marksman end
local c=G.CLASS_BY[S.cls or""]or G.CLASS_BY[S.lastPicked]or G.CLASSES[1]
return G.with_kit(c,(S.kit or{})[c.key])
end
G.class_now=bj
local bI={}
function G.with_kit(c,n)
local dL=c~=nil and G.KITS[c.key]or nil
if dL==nil or n==nil or n<=1 or dL[n]==nil then return c end
local id=c.key..n
if bI[id]==nil then
local v={}
for k,x in pairs(c)do v[k]=x end
v.primary,v.secondary,v.kit=dL[n][1],dL[n][2],n
bI[id]=v
end
return bI[id]
end
function G.kit_step(a1,dir)
local e9=G.KITS[a1 or""]
if e9==nil or#e9<2 then return 1 end
S.pick.kits=S.pick.kits or{}
local at=S.pick.kits[a1]or(S.kit or{})[a1]or 1
at=((at-1+(dir or 1))%#e9)+1
S.pick.kits[a1]=at
return at
end
local function bk(key)
local w=W[key]
return{key=key,mag=w.mag,spare=w.spare,magL=w.akimbo and w.mag or nil}
end
function G.arm()
local c=bj()
S.cls=c.key
S.slots={bk(c.primary)}
if c.secondary~=nil then S.slots[2]=bk(c.secondary)end
if type(c.primarySpare)=="number"then S.slots[1].spare=c.primarySpare end
S.slot=1
S.hp,S.shownHp,S.hurtAt=G.HEALTH,G.HEALTH,-9999
S.reloadAt,S.bloom,S.climb,S.burst=nil,0,0,0
S.nextAt=J()+aA
G.hand_reset(S.nextAt)
return c.key
end
S.seenGun={}
function G.shape_of(fa)
if not G.on()then return nil end
if fa==0 then
local g5=S.slots~=nil and S.slots[S.slot]or nil
return g5~=nil and G.base_of(g5.key)or"ar"
end
local fc=OF.util.asks(OF.wpnanim,"synced_shape")and OF.wpnanim.synced_shape(fa)or nil
if fc~=nil and W[fc]~=nil then return fc end
local l_=gNetworkPlayers[fa]
local key=l_~=nil and S.seenGun[l_.globalIndex]or nil
return G.base_of(key)or"ar"
end
function G.weapon()
local fd=S.slots~=nil and S.slots[S.slot]or nil
if fd==nil then return nil,nil end
return W[fd.key],fd
end
function G.upgraded_of(dM)
if dM==nil or dM==0 then
local w=G.weapon()
return w~=nil and w.upgraded==true
end
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[dM]~=nil and gPlayerSyncTable[dM][G.HUD_KEY]or nil
if type(row)~="string"then return false end
local w=tonumber(string.match(row,"^%S+ %S+ %S+ (%d+)$"))
local key=w~=nil and G.ORDER[w]or nil
return key~=nil and W[key]~=nil and W[key].upgraded==true
end
function G.pair_of(shape)
local w=W[shape or""]
return w~=nil and w.akimbo==true
end
function G.choose(key,now)
local c=G.CLASS_BY[key]
if c==nil then return false end
S.lastPicked=key
if now or S.cls==nil then
S.cls,S.nextCls=key,nil
G.arm()
return"now"
end
S.nextCls=key
return"next"
end
function G.damage_at(w,cE)
if w==nil or type(cE)~="number"then return 0 end
if cE>w.reach then return 0 end
if cE<=w.full then return w.near end
if cE>=w.min then return w.far end
local k=(cE-w.full)/(w.min-w.full)
return w.near+(w.far-w.near)*k
end
function G.zone_of(j7,cF,off)
cF=(type(cF)=="number"and cF>20)and cF or 160
local share=j7/cF
if share>=125/160 then return"head"end
if share<15/160 then return"feet"end
if share<55/160 then return"legs"end
if(off or 0)>gv then return"arms"end
if share>=85/160 then return"chest"end
return"stomach"
end
function G.hit_value(w,j8,j9)
local g6=bS[w.zones]or bS.std
return G.damage_at(w,j8)*(g6[j9]or 1)
end
function G.target_ok(o,ka)
if o==nil then return false end
if not OF.util.in_fight(ka)then return false end
if(o.invincTimer or 0)>0 then return false end
if type(o.action)=="number"
and OF.util.action_group(o.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then
return false
end
return true
end
function G.body_up(kb)
local GP=OF.gravplanet
if OF.util.on_planet()and type(GP.body_up)=="function"then return GP.body_up(kb)end
return 0,1,0
end
function G.up_at(x,y,z)
local l0=OF.gravplanet
if OF.util.on_planet()and type(l0.planet_of)=="function"then
local _,oA,oB,oC=l0.planet_of(x,y,z)
return oA,oB,oC
end
return 0,1,0
end
function G.trace(g7,gw,g8,dx,dy,dz,fS,eC,skip)
local own=gMarioStates[0]
local bJ=nil
if own~=nil and own.pos~=nil then
bJ=(own.pos.x-g7)*dx+(own.pos.y-gw)*dy+(own.pos.z-g8)*dz
end
local g9=37+(eC or 20)
local best,ah,b5,b6=nil,nil,nil,nil
local kit=N()
local players=OF.util.connected_players()
if kit~=nil and kit.armsNoPlayers==true then players={}end
for _,entry in ipairs(players)do
local cG=entry.localIndex
if cG~=0 and(skip==nil or not skip["p"..cG])then
local o=gMarioStates[cG]
if o~=nil and o.pos~=nil and G.target_ok(o,cG)
and OF.util.optional("is_player_active",0,o)~=0 then
local l1,py,l2=o.pos.x-g7,o.pos.y-gw,o.pos.z-g8
local aO=l1*dx+py*dy+l2*dz
if aO>0 and aO<=fS and(bJ==nil or aO>=bJ)then
local l3,l4,l5=G.body_up(cG)
local l6,l7,wz=dx*aO-l1,dy*aO-py,dz*aO-l2
local dB=l6*l3+l7*l4+wz*l5
local l8,l9,ma=l6-l3*dB,l7-l4*dB,wz-l5*dB
local off=math.sqrt(l8*l8+l9*l9+ma*ma)
local dN=160
if o.marioObj~=nil and type(o.marioObj.hitboxHeight)=="number"
and o.marioObj.hitboxHeight>20 then
dN=o.marioObj.hitboxHeight
end
if off<=g9 and dB>=-10 and dB<=dN+10
and(ah==nil or aO<ah)then
best,ah,b5,b6=entry,aO,O(dB,0,dN),off
best.tall=dN
end
end
end
end
end
if kit~=nil and type(kit.arms_targets)=="function"then
local ok,list=pcall(kit.arms_targets)
if ok and type(list)=="table"then
for _,t in ipairs(list)do
local mb,py,mc=t.x-g7,t.y-gw,t.z-g8
local a2=mb*dx+py*dy+mc*dz
if a2>0 and a2<=fS and(skip==nil or not skip["a"..tostring(t.id)])then
local md,mf=mb-dx*a2,mc-dz*a2
local off=math.sqrt(md*md+mf*mf)
local fe=t.tall or 160
local ha=gw+a2*dy-t.y
if off<=(t.radius or 37)+(eC or 20)*0.5 and ha>=-10 and ha<=fe+10
and(ah==nil or a2<ah)then
best,ah,b5,b6={actor=t.id,tall=fe},a2,O(ha,0,fe),off
end
end
end
end
end
if best==nil then return nil end
local wall=G.ray_wall(
g7,gw,g8,dx*ah,dy*ah,dz*ah)
if wall~=nil and wall.surface~=nil and wall.hitPos~=nil then
local mg,mh,mi=wall.hitPos.x-g7,wall.hitPos.y-gw,wall.hitPos.z-g8
if math.sqrt(mg*mg+mh*mh+mi*mi)<ah-1 then return nil end
end
return best,ah,b5,b6
end
function G.scatter(dx,dy,dz,mj,kc,oD,oE)
local rx,rz=dz,-dx
local rl=math.sqrt(rx*rx+rz*rz)
if rl<0.0001 then rx,rz,rl=1,0,1 end
rx,rz=rx/rl,rz/rl
local oF=-dy*rz
local oG=rz*dx-rx*dz
local oH=dy*rx
local a=math.rad(mj or 0)*math.sqrt(oD or 0)
local t=2*math.pi*(oE or 0)
local hb=math.tan(a)*math.cos(t)
local up=math.tan(a)*math.sin(t)+math.tan(math.rad(kc or 0))
local x=dx+rx*hb+oF*up
local y=dy+oG*up
local z=dz+rz*hb+oH*up
local l=math.sqrt(x*x+y*y+z*z)
if l<0.0001 then return dx,dy,dz end
return x/l,y/l,z/l
end
G.AIR_SPREAD=0.6
G.FPS_TIGHT=0.7
G.CLIMB_MOST=1.0
G.HIP_SPREAD={pistol=1.4,mpistol=1.8,smg=1.6,ar=2.4,lmg=3.2,hmg=3.6,
shotgun=1.5,sniper=7.0,revolver=1.8,dbarrel=1.2,autoshot=1.6,burst=2.4,dmr=5.0,
drumsmg=2.0,starshot=1.2,gale=1.0,arc=1.6,
jacks=1.2}
function G.hip_extra(key)
return G.HIP_SPREAD[key or""]or 2.5
end
function G.ads_frames(key)
local w=W[key or""]
if w~=nil and type(w.ads)=="number"then return w.ads end
if OF.util.asks(OF.wpnanim,"ads_spec")then
local spec=OF.wpnanim.ads_spec(G.base_of(key))
if spec~=nil and type(spec.t)=="number"then return spec.t end
end
return 8
end
function G.aim_share()
if S.hip then return 0 end
if S.aimAt==nil then return 1 end
local hc=S.slots~=nil and S.slots[S.slot]or nil
local u=O((J()-S.aimAt+1)/math.max(1,G.ads_frames(hc~=nil and hc.key or nil)),0,1)
return 1-(1-u)*(1-u)
end
function G.spread_now(w,m)
local bf=w.spread+S.bloom
local dO=w.akimbo and 0 or G.aim_share()
if dO<1 then
local hd=S.slots~=nil and S.slots[S.slot]or nil
bf=bf+G.hip_extra(hd~=nil and G.base_of(hd.key)or nil)*(1-dO)
end
if m~=nil then
local speed=math.abs(tonumber(m.forwardVel)or 0)
bf=bf+(w.moving or 1)*O(speed/32,0,1)
if OF.util.optional("mario_is_in_air_action",0,m)~=0 then bf=bf+G.AIR_SPREAD end
end
if w.akimbo then return bf end
if OF.util.asks(OF.shooter,"fps_on")and OF.shooter.fps_on()then
bf=bf*G.FPS_TIGHT
else
bf=bf*(1-(1-G.FPS_TIGHT)*dO)
end
return bf
end
G.PATTERN_A,G.PATTERN_B=0.7548776662466927,0.5698402909980532
function G.pattern(k,p)
local n=math.max(0,math.floor(k or 0))+(math.max(1,math.floor(p or 1))-1)*7
if n==0 then return 0,0 end
local oI=(n*G.PATTERN_A)%1
local oJ=(n*G.PATTERN_B)%1
return oI,oJ
end
G.TAP_FRAMES=4
function G.ttk_frames(key,cH,opt)
local w=W[key or""]
if w==nil or(w.near or 0)<=0 or type(cH)~="number"then return nil end
opt=opt or{}
local he,ff,hf=opt.health or G.HEALTH,160,opt.rel or 95
local hg=37+(w.assist or 20)
local base=G.base_of(key)
local eD=math.max(G.MIN_GAP or 1,1800/w.rpm)
local hh=not w.auto
local t,dP,bu,bw,climb,k=0,0,0,0,0,0
local dC,fg,ai=w.mag,0,0
if w.akimbo then eD,dC=eD/2,w.mag*2 end
local hi=opt.hip or w.akimbo==true
local hj=w.projectile~=nil and cH/math.max(1,w.projectile.speed)or 0
for _=1,400 do
local cI=w.spread+bw
if hi then cI=cI+G.hip_extra(base)end
if opt.moving then cI=cI+(w.moving or 1)end
if not hi then cI=cI*G.FPS_TIGHT end
for p=1,(w.pellets or 1)do
local oK,oM=G.pattern(k+(hi and 1 or 0),p)
local a,turn=math.rad(cI)*math.sqrt(oK),2*math.pi*oM
local hk=math.abs(math.tan(a)*math.cos(turn))*cH
local hl=hf+(math.tan(a)*math.sin(turn)+math.tan(math.rad(climb)))*cH
if hk<=hg and hl>=-10 and hl<=ff+10 then
dP=dP+G.hit_value(w,cH,G.zone_of(O(hl,0,ff),ff,hk))
end
end
bu=bu+1
if dP>=he-1e-6 then return math.ceil(t-1e-6)+math.ceil(hj),bu end
bw=math.min(w.bloomMax,bw+w.bloom)
climb=math.min(G.CLIMB_MOST,climb+w.climb)
k,dC=k+1,dC-1
local wait=eD
if w.burst~=nil then
if ai<=0 then ai=w.burst end
ai=ai-1
if ai<=0 then wait=eD+(w.burstRest or 7)end
wait=ai>0 and wait or math.max(wait,G.TAP_FRAMES)
elseif hh then
wait=math.max(eD,G.TAP_FRAMES)
end
if dC<=0 then
fg=fg+1
if fg>=2 then return nil,bu end
dC=w.shells and 1 or(w.akimbo and w.mag*2 or w.mag)
wait=math.max(wait,w.reload)
end
if hh or(w.burst~=nil and ai<=0)or dC==w.mag then
local rest=math.max(0,wait-1)
bw=math.max(0,bw-w.settle*rest)
climb=math.max(0,climb-w.settle*1.5*rest)
if bw<=0 and climb<=0 then k=0 end
else
climb=math.max(0,climb-w.settle*0.35*wait)
end
t=t+wait
if t>30*6 then return nil,bu end
end
return nil,bu
end
function G.ttk_close(key,hm,opt)
local hn={hip=true,moving=opt and opt.moving,health=opt and opt.health}
local ho=G.ttk_frames(key,hm,hn)
local bx=G.ttk_frames(key,hm,opt)
if bx~=nil then bx=bx+G.ads_frames(key)end
if ho==nil then return bx end
if bx==nil then return ho end
return math.min(ho,bx)
end
G.VOLUME_SPAN=6000
local P="SOUND_OBJ_SNUFIT_SHOOT"
G.RECIPE={
pistol={{sound=P,st=3,at=0,volume=1.0},
{sound=P,st=-5,at=0.002,volume=0.6}},
machinepistol={{sound=P,st=7,at=0,volume=1.0}},
smg={{sound=P,st=5,at=0,volume=1.0},
{sound=P,st=-2,at=0.002,volume=0.4}},
rifle={{sound=P,st=0,at=0,volume=1.0},
{sound=P,st=-7,at=0.003,volume=0.8}},
lmg={{sound=P,st=-3,at=0,volume=1.0},
{sound="SOUND_OBJ_CANNON1",st=0,at=0.002,volume=0.6,cut=0.15}},
hmg={{sound=P,st=-7,at=0,volume=1.0},
{sound="SOUND_OBJ_POUNDING1",st=0,at=0.002,volume=0.8,cut=0.18}},
shotgun={{sound="SOUND_GENERAL_LOUD_POUND",st=0,at=0,volume=1.0},
{sound="SOUND_GENERAL_BOWSER_BOMB_EXPLOSION",st=5,at=0.005,volume=0.8},
{sound=P,st=-7,at=0,volume=0.7}},
sniper={{sound="SOUND_GENERAL_LOUD_POUND",st=4,at=0,volume=1.0},
{sound="SOUND_GENERAL_EXPLOSION6",st=6,at=0.004,volume=0.8},
{sound=P,st=1,at=0,volume=0.6}},
}
G.RECIPE.hit={{sound="SOUND_ACTION_BOUNCE_OFF_OBJECT",st=0,at=0,volume=1.0}}
G.RECIPE.revolver={{sound="SOUND_GENERAL_LOUD_POUND",st=3,at=0,volume=1.0},
{sound="SOUND_GENERAL_EXPLOSION6",st=9,at=0.004,volume=0.5},
{sound=P,st=-9,at=0,volume=0.6}}
G.RECIPE.twinbore={{sound="SOUND_GENERAL_BIG_POUND",st=0,at=0,volume=1.0},
{sound="SOUND_GENERAL_BOWSER_BOMB_EXPLOSION",st=2,at=0.005,volume=0.8},
{sound=P,st=-8,at=0,volume=0.7}}
G.RECIPE.hailstorm={{sound="SOUND_GENERAL_LOUD_POUND",st=5,at=0,volume=1.0,cut=0.12},
{sound=P,st=-5,at=0,volume=0.8}}
G.RECIPE.rattler={{sound=P,st=2,at=0,volume=1.0},
{sound=P,st=-6,at=0.033,volume=0.6}}
G.RECIPE.longreach={{sound="SOUND_GENERAL_LOUD_POUND",st=7,at=0,volume=1.0},
{sound=P,st=-3,at=0,volume=0.7}}
G.RECIPE.drummer={{sound=P,st=-1,at=0,volume=1.0},
{sound="SOUND_OBJ_POUNDING1",st=6,at=0.002,volume=0.5,cut=0.06}}
G.RECIPE.warp={{sound="SOUND_GENERAL_VANISH_SFX",st=4,at=0,volume=1.0},
{sound="SOUND_MENU_STAR_SOUND",st=9,at=0.002,volume=0.5,cut=0.2}}
G.RECIPE.starshot={{sound="SOUND_GENERAL_SHORT_STAR",st=0,at=0,volume=1.0},
{sound="SOUND_OBJ_MRI_SHOOT",st=5,at=0,volume=0.8}}
G.RECIPE.gale={{sound="SOUND_AIR_BLOW_WIND",st=0,at=0,volume=1.0,cut=0.5},
{sound="SOUND_GENERAL_BIG_POUND",st=-5,at=0.003,volume=0.9}}
G.RECIPE.arclantern={{sound="SOUND_AIR_AMP_BUZZ",st=0,at=0,volume=1.0,cut=0.4},
{sound="SOUND_GENERAL_EXPLOSION6",st=12,at=0.002,volume=0.8}}
G.RECIPE.pike={{sound="SOUND_GENERAL_LOUD_POUND",st=2,at=0,volume=1.0},
{sound=P,st=-8,at=0,volume=0.6},
{sound="SOUND_GENERAL2_SWITCH_TICK_SLOW",st=-4,at=0.3,volume=0.7},
{sound="SOUND_GENERAL2_SWITCH_TICK_SLOW",st=0,at=0.55,volume=0.7}}
G.RECIPE.quarrel={{sound="SOUND_ACTION_THROW",st=3,at=0,volume=0.8},
{sound="SOUND_ACTION_SPIN",st=6,at=0.002,volume=0.4}}
G.RECIPE.mortar={{sound="SOUND_OBJ_CANNON1",st=4,at=0,volume=1.0},
{sound="SOUND_OBJ_POUNDING_CANNON",st=2,at=0.003,volume=0.6,cut=0.2}}
G.RECIPE.jacks={{sound=P,st=8,at=0,volume=1.0},
{sound=P,st=1,at=0.002,volume=0.4}}
G.RECIPE.rimefang={{sound="SOUND_OBJ_FLAME_BLOWN",st=7,at=0,volume=0.8,cut=0.1},
{sound="SOUND_AIR_BLOW_WIND",st=9,at=0,volume=0.5,cut=0.12}}
G.RECIPE.paintball={{sound="SOUND_ACTION_THROW",st=6,at=0,volume=0.9},
{sound="SOUND_ACTION_BOUNCE_OFF_OBJECT",st=7,at=0.002,volume=0.5}}
G.SILENT_HEARD=0.35
G.SOUNDS={"pistol","machinepistol","smg","rifle","lmg","hmg","shotgun","sniper",
"revolver","twinbore","hailstorm","rattler","longreach","drummer","starshot","gale","arclantern",
"pike","quarrel","mortar","jacks","rimefang","paintball"}
function G.freq_of(oN)
return 2^((oN or 0)/12)
end
S.layers={}
local function bU(src)
if type(src)=="userdata"or type(src)=="table"then
local h=src.header
local g=h~=nil and h.gfx or nil
return g~=nil and g.cameraToObject or nil
end
if type(src)=="number"then
local m=gMarioStates[src]
local o=m~=nil and m.marioObj or nil
if o==nil or o.header==nil or o.header.gfx==nil then return nil end
return o.header.gfx.cameraToObject
end
return rawget(_G,"gGlobalSoundSource")
end
local function eE(src,volume)
local eF=bU(src)
if eF==nil then return nil end
local dQ=(1-O(volume or 1,0,1))*G.VOLUME_SPAN
if dQ<=0 then return eF end
local x,y,z=eF.x or 0,eF.y or 0,eF.z or 0
local hp=math.sqrt(x*x+y*y+z*z)
if hp<1 then return{x=0,y=0,z=-dQ}end
local k=(hp+dQ)/hp
return{x=x*k,y=y*k,z=z*k}
end
local function aW(name,dR,src,volume,full)
local bits=rawget(_G,name)
if type(bits)~="number"then return nil end
local at=full and bU(src)or eE(src,volume)
if at==nil then return nil end
if type(play_sound_with_freq_scale)=="function"and dR~=nil and math.abs(dR-1)>1e-4 then
pcall(play_sound_with_freq_scale,bits,at,dR)
elseif type(play_sound)=="function"then
pcall(play_sound,bits,at)
else
return nil
end
S.lastLayer={sound=name,freq=dR,volume=volume}
return at
end
G.sound_layer=aW
local function bl(seconds)
return math.floor((seconds or 0)*30+0.5)
end
function G.play(name,src,volume)
local eG=G.RECIPE[name]
if eG==nil then return false end
local now=J()
for _,l in ipairs(eG)do
local v=(l.volume or 1)*(volume or 1)
local hq=G.freq_of(l.st)
local fT=bl(l.at)
if fT<=0 then
local at=aW(l.sound,hq,src,v,l.cut~=nil)
if at~=nil and l.cut~=nil and#S.layers<96 then
S.layers[#S.layers+1]={at=now+math.max(1,bl(l.cut)),stop=true,
sound=l.sound,vec=at}
end
elseif#S.layers<96 then
S.layers[#S.layers+1]={at=now+fT,sound=l.sound,freq=hq,src=src,
volume=v,cut=l.cut}
end
end
return true
end
local function dl(now)
local keep,later={},{}
for _,l in ipairs(S.layers)do
if now<l.at then
if l.at-now<90 then keep[#keep+1]=l end
elseif l.stop then
local bits=rawget(_G,l.sound)
if type(bits)=="number"and type(stop_sound)=="function"then pcall(stop_sound,bits,l.vec)end
else
local at=aW(l.sound,l.freq,l.src,l.volume,l.cut~=nil)
if at~=nil and l.cut~=nil then
later[#later+1]={at=now+math.max(1,bl(l.cut)),stop=true,sound=l.sound,vec=at}
end
end
end
for _,l in ipairs(later)do keep[#keep+1]=l end
S.layers=keep
end
function G.heard_shots(aB,w,n)
local key=G.ORDER[tonumber(w)or 0]
local aZ=key~=nil and W[key]or nil
if aZ==nil then return false end
local oO=OF.groups
local from=OF.util.asks(OF.util,"local_from_global")and OF.util.local_from_global(aB)or nil
if oO~=nil and type(oO.same)=="function"and from~=nil then
if not oO.same(from,0)then return false end
elseif OF.util.asks(OF.gamemodes,"hears_round")and OF.gamemodes.is_running()
and not OF.gamemodes.hears_round()then
return false
end
local hand=nil
if aZ.akimbo then n,hand=G.pair_count_read(n)end
n=O(math.floor(tonumber(n)or 1),1,bD)
S.seenGun[aB]=key
local li=OF.util.local_from_global(aB)
if li~=nil and li~=0 and OF.util.asks(OF.wpnanim,"kick")then OF.wpnanim.kick(li,G.base_of(key),hand)end
if li~=nil and li~=0 then
if aZ.akimbo then G.akimbo_set(li,hand=="l")end
G.fx_shot(li,G.base_of(key))
end
local ml=1800/aZ.rpm
local now=J()
for i=0,n-1 do
if#S.heard<64 then
S.heard[#S.heard+1]={at=now+i*ml,gi=aB,sound=aZ.sound,
volume=aZ.silent and G.SILENT_HEARD or 1}
end
end
return true
end
local function dS(now)
local keep={}
for _,h in ipairs(S.heard)do
if now>=h.at then
local iJ=OF.util.local_from_global(h.gi)
local m=iJ~=nil and gMarioStates[iJ]or nil
if m~=nil and iJ~=0 then G.play(h.sound,iJ,h.volume or 1)end
elseif now-h.at<60 then
keep[#keep+1]=h
end
end
S.heard=keep
end
function G.reload_frames(w,key)
return math.max(4,math.floor(w.reload*G.kit_scale("reload_scale",key)+0.5))
end
local function ax(w,dT,hand)
if OF.util.asks(OF.shooter,"throw_busy")and OF.shooter.throw_busy()then return false end
if w~=nil and w.akimbo then return G.pair_reload(w,dT,hand)end
if S.reloadAt~=nil then return false end
if dT.spare<=0 or dT.mag>=w.mag then return false end
S.reloadLen=G.reload_frames(w,dT.key)
S.reloadAt=J()+S.reloadLen
return true
end
G.start_reload=ax
local function dm(now)
local w,al=G.weapon()
if w~=nil and w.akimbo then return G.pair_work_reload(w,al,now)end
if w==nil or S.reloadAt==nil or now<S.reloadAt then return end
if w.shells then
if al.spare>0 and al.mag<w.mag then
al.mag,al.spare=al.mag+1,al.spare-1
end
if al.mag<w.mag and al.spare>0 then
S.reloadLen=G.reload_frames(w,al.key)
S.reloadAt=now+S.reloadLen
return
end
S.reloadAt=nil
return
end
local take=math.min(w.mag-al.mag,al.spare)
al.mag,al.spare=al.mag+take,al.spare-take
S.reloadAt=nil
end
local function a3(entry,fU,mm,off,w,eH,mn,scale)
local a4=G.zone_of(mm,entry.tall,off)
local value=G.hit_value(w,fU,a4)*(scale or 1)
if value<=0 then return nil end
if entry.actor~=nil then
value=value*(w.zk or 1)
local kit=N()
if kit~=nil and type(kit.arms_actor_scale)=="function"then
local fh=S.slots~=nil and S.slots[S.slot]or nil
local ok,k=pcall(kit.arms_actor_scale,fh~=nil and fh.key or nil,fh)
if ok and type(k)=="number"then value=value*k end
end
S.actorHits=S.actorHits or{}
local a=S.actorHits[entry.actor]
if a==nil then
a={d=0,z=a4,w=eH,n=0}
S.actorHits[entry.actor]=a
end
a.d,a.n=a.d+value,a.n+1
if(G.ZONE[a4]or 9)<(G.ZONE[a.z]or 9)then a.z=a4 end
return a4
end
if entry.localIndex==nil then return nil end
local kd=entry.np~=nil and entry.np.globalIndex or nil
if kd==nil then return nil end
local p=S.pending[kd]
if p==nil then
p={d=0,z=a4,w=eH,seat=entry.localIndex,ray=mn,a=fU}
S.pending[kd]=p
end
p.d=p.d+value
if G.ZONE[a4]<G.ZONE[p.z]then p.z=a4 end
return a4
end
G.note_hit=a3
S.akimboLeft={}
function G.akimbo_set(ke,left)
S.akimboLeft[ke or 0]=left==true
return left==true
end
function G.akimbo_left(kf)
return S.akimboLeft[kf or 0]==true
end
G.PAIR_LEFT_N=16
G.HANDS={"r","l"}
S.left={nextAt=0,reloadAt=nil,reloadLen=nil,heldB=false,tracer={at=-9999,n=0}}
function G.hand(h)
if h=="l"then return S.left end
return S
end
function G.hand_mag_key(h)
return h=="l"and"magL"or"mag"
end
function G.pair_mags(w,bK)
if bK~=nil and bK.magL==nil and w~=nil and w.akimbo then bK.magL=w.mag end
return bK~=nil and bK.mag or 0,bK~=nil and bK.magL or 0
end
function G.hand_reset(at)
local L=S.left
L.nextAt,L.reloadAt,L.reloadLen,L.heldB=at or 0,nil,nil,false
L.tracer=L.tracer or{at=-9999,n=0}
L.tracer.at,L.tracer.n=-9999,0
return L
end
function G.stop_reload()
S.reloadAt=nil
S.left.reloadAt=nil
return true
end
function G.pair_up()
local w=G.weapon()
return w~=nil and w.akimbo==true and G.on()
end
function G.hand_held(h)
local oP=G.pad
if oP~=nil and G.pad_fresh()then
if h=="l"then return oP.fireL==true end
return oP.fireR==true
end
local m=gMarioStates[0]
local b=h=="l"and G.AIM_PAD or G.FIRE_BUTTON
return m~=nil and m.controller~=nil and((m.controller.buttonDown or 0)&b)~=0
end
function G.pair_reload(w,cJ,h)
G.pair_mags(w,cJ)
local dD=false
for _,hr in ipairs(G.HANDS)do
if h==nil or h==hr then
local H=G.hand(hr)
local need=w.mag-(cJ[G.hand_mag_key(hr)]or 0)
local other=G.hand(hr=="l"and"r"or"l")
local hs=other.reloadAt~=nil
and(w.mag-(cJ[G.hand_mag_key(hr=="l"and"r"or"l")]or 0))or 0
if H.reloadAt==nil and need>0 and cJ.spare-hs>0 then
H.reloadLen=G.reload_frames(w,cJ.key)
H.reloadAt=J()+H.reloadLen
dD=true
end
end
end
return dD
end
function G.pair_work_reload(w,bL,now)
G.pair_mags(w,bL)
for _,mo in ipairs(G.HANDS)do
local H=G.hand(mo)
if H.reloadAt~=nil and now>=H.reloadAt then
local k=G.hand_mag_key(mo)
local take=math.min(w.mag-bL[k],bL.spare)
bL[k],bL.spare=bL[k]+math.max(0,take),bL.spare-math.max(0,take)
H.reloadAt=nil
end
end
end
function G.pair_reloading()
local r,l=S.reloadAt,S.left.reloadAt
if r~=nil and l~=nil then
local H=(r-(S.reloadLen or 0))<=(l-(S.left.reloadLen or 0))and S or S.left
return"both",H
end
if r~=nil then return"r",S end
if l~=nil then return"l",S.left end
return nil,nil
end
function G.trigger_pair(m,w,ht)
S.hip=true
G.pair_mags(w,ht)
local dU=false
local now=J()
local kg=S.pick.open or(OF.util.asks(OF.shooter,"rifle_stands_down")and OF.shooter.rifle_stands_down())
for _,h in ipairs(G.HANDS)do
local H=G.hand(h)
local fi=G.hand_held(h)
local dE=fi and not H.heldB
H.heldB=fi
if fi and not kg then
local k=G.hand_mag_key(h)
local ok=true
if H.reloadAt~=nil then
if dE and(ht[k]or 0)>0 then
H.reloadAt=nil
S.reloadCancelAt=now
else
ok=false
end
end
if ok and now>=H.nextAt and(w.auto or dE)then
dU=G.fire(m,h)or dU
end
end
end
return dU
end
function G.pair_count(n,h)
return n+(h=="l"and G.PAIR_LEFT_N or 0)
end
function G.pair_count_read(n)
n=math.floor(tonumber(n)or 1)
if n>G.PAIR_LEFT_N then return n-G.PAIR_LEFT_N,"l"end
return n,"r"
end
function G.pierce_on(w,hu,first,mp,mq,ms,dx,dy,dz)
if first==nil or(w.pierce or 0)<=0 then return 0 end
local skip,k,fV,n={},1,first,0
for _=1,w.pierce do
skip[fV.actor~=nil and("a"..tostring(fV.actor))or("p"..tostring(fV.localIndex))]=true
k=k*(w.pierceFall or 0.75)
local hv,iK,mt,off=G.trace(mp,mq,ms,dx,dy,dz,w.reach,w.assist,skip)
if hv==nil then break end
a3(hv,iK,mt,off,w,hu,{mp,mq,ms,dx,dy,dz},k)
fV,n=hv,n+1
end
return n
end
function G.flush_hits()
local now=J()
local any,dV=false,false
local iL=G.lobby_quiet()
for kh,p in pairs(S.pending)do
local d=math.floor(p.d+0.5)
local cK=d>0 and N()or nil
if cK~=nil and type(cK.arms_outgoing)=="function"then
local ok,f=pcall(cK.arms_outgoing,p.seat,d)
if ok and type(f)=="number"and f>=0 then d=math.floor(d*f+0.5)end
end
if iL then
local o=gMarioStates[p.seat]
if o~=nil and o.pos~=nil then G.fx_impact(o.pos.x,o.pos.y+90,o.pos.z)end
elseif d>0 or p.fx then
local ki=OF.teams.in_play()and OF.teams.same(0,p.seat)
if not ki then
any=true
if p.z=="head"then dV=true end
S.lastZone[kh]={zone=p.z,at=now}
local data={ofp=G.PACKET_HIT,
k=network_global_index_from_local(0),v=kh,d=d,
z=G.ZONE[p.z],w=p.w,t=aa()}
if p.ray~=nil then
local r=p.ray
data.ex,data.ey,data.ez=math.floor(r[1]+0.5),math.floor(r[2]+0.5),math.floor(r[3]+0.5)
data.dx,data.dy,data.dz=math.floor(r[4]*1000+0.5),
math.floor(r[5]*1000+0.5),math.floor(r[6]*1000+0.5)
data.a=math.floor((p.a or 0)+0.5)
elseif p.cx~=nil then
data.ex,data.ey,data.ez=math.floor(p.cx+0.5),math.floor(p.cy+0.5),math.floor(p.cz+0.5)
data.a=math.floor((p.reach or 560)+0.5)
end
OF.util.send_to_player(p.seat,OF.packet_stamp(data),false,fR)
if OF.util.asks(OF.looks,"flash_player")then OF.looks.flash_player(p.seat)end
end
end
S.pending[kh]=nil
end
if S.actorHits~=nil and next(S.actorHits)~=nil then
local kit=N()
for id,a in pairs(S.actorHits)do
local d=math.floor(a.d+0.5)
if d>0 and kit~=nil and type(kit.arms_hit_actor)=="function"then
local ok,kj=pcall(kit.arms_hit_actor,id,d,a.z,a.w,a.n)
if ok and kj~=false then
any=true
if a.z=="head"then dV=true end
end
end
end
S.actorHits={}
end
if any then
S.mark={at=now,kind=dV and"head"or"body"}
G.play("hit",nil,1)
if dV then G.headshot_sound()end
end
return any
end
G.THIRD_GROUND_NEAR=1400
G.THIRD_FEET=260
function G.chest(m)
local oQ,oR,oS=G.body_up(m.playerIndex)
return m.pos.x+oQ*80,m.pos.y+oR*80,m.pos.z+oS*80
end
function G.aim_point(m)
local fj,gx,gy,dx,dy,dz=OF.util.view_axis()
if fj==nil or m==nil or m.pos==nil then return nil end
local oT,oU,oV=G.chest(m)
local iM=(oT-fj)*dx+(oU-gx)*dy+(oV-gy)*dz-60
if iM>0 then fj,gx,gy=fj+dx*iM,gx+dy*iM,gy+dz*iM end
local a5=20000
if OF.util.asks(OF.cheats,"shot_reaches")then
local got=OF.cheats.shot_reaches(fj,gx,gy,dx,dy,dz,nil)
if type(got)=="number"then a5=got end
end
local _,ct=G.trace(fj,gx,gy,dx,dy,dz,a5,20)
if type(ct)=="number"and ct>0 and ct<a5 then a5=ct end
return fj+dx*a5,gx+dy*a5,gy+dz*a5,dx,dy,dz
end
function G.aim_axis(m)
local hw,iN,iO,dx,dy,dz=OF.util.view_axis()
if hw==nil or m==nil or m.pos==nil then return hw,iN,iO,dx,dy,dz end
local oW=OF.util.optional("get_first_person_enabled",false)==true
or(OF.util.asks(OF.shooter,"fps_on")and OF.shooter.fps_on()==true)
if oW then return hw,iN,iO,dx,dy,dz end
local kk,kn,ko=G.chest(m)
local px,py,mu=G.aim_point(m)
if px==nil then return hw,iN,iO,dx,dy,dz end
local ux,uy,uz=G.body_up(m.playerIndex)
local kp=dx*ux+dy*uy+dz*uz
local iP,iQ,iR=dx-ux*kp,dy-uy*kp,dz-uz*kp
local l=math.sqrt(iP*iP+iQ*iQ+iR*iR)
local mv,mA,mB=px-m.pos.x,py-m.pos.y,mu-m.pos.z
local iS=l>0.01 and(mv*iP+mA*iQ+mB*iR)/l or 0
local low=mv*ux+mA*uy+mB*uz
local kq=iS<G.THIRD_FEET or low<-40
if kq and l>0.01 then
return kk,kn,ko,iP/l,iQ/l,iR/l
end
local ks,kt,mz=kk,kn,ko
if OF.util.asks(OF.cheats,"muzzle_of")then
local mC,mD,mE=OF.cheats.muzzle_of(m,kk,kn,ko)
if type(mC)=="number"and type(mD)=="number"and type(mE)=="number"then ks,kt,mz=mC,mD,mE end
end
local ku,by,kv=px-ks,py-kt,mu-mz
local iT=math.sqrt(ku*ku+by*by+kv*kv)
if iT<1 then return hw,iN,iO,dx,dy,dz end
return ks,kt,mz,ku/iT,by/iT,kv/iT
end
G.MIN_GAP=1
function G.fire(m,hand)
local w,aq=G.weapon()
if w==nil then return false end
local now=J()
local H,mk=S,"mag"
if w.akimbo then
G.pair_mags(w,aq)
if hand~="l"and hand~="r"then hand=G.akimbo_left(0)and"r"or"l"end
H,mk=G.hand(hand),G.hand_mag_key(hand)
else
hand=nil
end
if aq[mk]<=0 then
ax(w,aq,hand)
H.nextAt=now+8
return false
end
if not OF.util.asks(OF.util,"view_axis")then return false end
local ex,ey,ez,dx,dy,dz=G.aim_axis(m)
if ex==nil then return false end
if w.warp then return G.warp_fire(m,w,aq,ex,ey,ez,dx,dy,dz,now)end
aq[mk]=aq[mk]-1
local from=(H.nextAt>now-1)and H.nextAt or now
H.nextAt=from+math.max(G.MIN_GAP,1800/w.rpm*G.kit_scale("rate_scale",aq.key))
if w.burst~=nil then
if(S.burstLeft or 0)<=0 then S.burstLeft=w.burst end
S.burstLeft=S.burstLeft-1
if S.burstLeft<=0 or aq.mag<=0 then
S.burstLeft=0
S.nextAt=S.nextAt+(w.burstRest or 7)
end
end
local bV=G.INDEX[aq.key]
local mF=G.spread_now(w,m)
local gz=w.pellets or 1
local cL,fk,fl,bW=nil,nil,nil,nil
local bn=0
for _=1,gz do
bn=bn+1
local oX,oY=G.pattern(S.burst+(S.hip and 1 or 0),bn)
local sx,sy,sz=G.scatter(dx,dy,dz,mF,S.climb,oX,oY)
local cl,aC,jT,off=nil,nil,nil,nil
if w.projectile~=nil then
local mG,oZ,o_=G.launch(m,aq.key,ex,ey,ez,sx,sy,sz)
if mG~=nil and cL==nil then cL,fk,fl=mG,oZ,o_ end
else
cl,aC,jT,off=G.trace(ex,ey,ez,sx,sy,sz,w.reach,w.assist)
end
local cM=false
if w.projectile==nil and G.free_gun()~=nil and OF.hits~=nil and type(OF.hits.ray)=="function"then
local dF=OF.hits.ray(ex,ey,ez,sx,sy,sz,aC or w.reach,{pad=20,noPlayers=true})
if dF~=nil then
OF.hits.land(dF,1,0)
G.fx_impact(dF.x,dF.y,dF.z)
cl,aC,cM=nil,dF.t,true
S.mark={at=J(),kind="body"}
end
end
if cl~=nil then
a3(cl,aC,jT,off,w,bV,{ex,ey,ez,sx,sy,sz})
G.pierce_on(w,bV,cl,ex,ey,ez,sx,sy,sz)
elseif w.projectile==nil and w.wonder==nil and bn==1 and not cM then
G.hitscan_impact(ex,ey,ez,sx,sy,sz,w.reach,G.terrain_power(w))
end
if w.wonder~=nil and bn==1 then
local kit=N()
if kit~=nil and type(kit.arms_wonder)=="function"then
local fW=aC or w.reach
if aC==nil and OF.util.asks(OF.cheats,"shot_reaches")then
fW=OF.cheats.shot_reaches(ex,ey,ez,sx,sy,sz,nil)or w.reach
end
pcall(kit.arms_wonder,w.wonder,cl~=nil and cl.actor or nil,
ex,ey,ez,sx,sy,sz,math.min(fW,w.reach),aq)
elseif G.free_gun()~=nil then
local fX=aC or w.reach
if aC==nil and OF.util.asks(OF.cheats,"shot_reaches")then
fX=OF.cheats.shot_reaches(ex,ey,ez,sx,sy,sz,nil)or w.reach
end
G.lobby_wonder(w,bV,cl,ex,ey,ez,sx,sy,sz,math.min(fX,w.reach))
end
end
if cL==nil then
local a6=aC
if a6==nil and OF.util.asks(OF.cheats,"shot_reaches")then
a6=OF.cheats.shot_reaches(ex,ey,ez,sx,sy,sz,nil)
end
a6=math.min(a6 or w.reach,w.reach)
cL,fk,fl,bW=ex+sx*a6,ey+sy*a6,ez+sz*a6,aC
end
end
S.bloom=math.min(w.bloomMax,S.bloom+w.bloom)
S.climb=math.min(G.CLIMB_MOST,S.climb+w.climb)
S.burst=(S.burst or 0)+1
G.play(w.sound,nil,1)
if w.akimbo then G.akimbo_set(0,hand=="l")end
G.fx_shot(0,G.base_of(aq.key))
if OF.util.asks(OF.camfeel,"recoil")then OF.camfeel.recoil(w.climb*2.2+(w.kick and 0.6 or 0))end
local shape=G.base_of(aq.key)
if OF.util.asks(OF.wpnanim,"kick")then OF.wpnanim.kick(0,shape,hand)end
local fY=w.cycle or(shape=="sniper"and"bolt")or(shape=="shotgun"and"pump")or nil
if fY~=nil and OF.util.asks(OF.wpnanim,"note_shot")then
OF.wpnanim.note_shot(fY,math.floor(1800/w.rpm))
end
local lD=H.tracer or S.tracer
lD.n=lD.n+1
local hA=next(S.pending)~=nil
if(not w.auto)or hA or now-lD.at>=cD then
if OF.util.asks(OF.cheats,"show_a_shot")and OF.util.asks(OF.cheats,"muzzle_of")then
local o0,o1,mH=OF.cheats.muzzle_of(m,ex,ey,ez)
local n=O(lD.n,1,bD)
if hand~=nil then n=G.pair_count(n,hand)end
OF.cheats.show_a_shot(o0,o1,mH,cL,fk,fl,{w=bV,n=n})
end
lD.at,lD.n=now,0
end
if bW==nil and OF.util.asks(OF.logic,"shot")then
OF.logic.shot(ex,ey,ez,dx,dy,dz,w.reach)
end
G.flush_hits()
m.invincTimer=0
if w.kick then
OF.util.optional("set_camera_shake_from_point",nil,
SHAKE_POS_SMALL or 1,m.pos.x,m.pos.y,m.pos.z)
end
if aq[mk]<=0 then ax(w,aq,hand)end
return true
end
S.warpNext="a"
function G.warp_next()return S.warpNext or"a"end
function G.warp_flip()
S.warpNext=(S.warpNext=="b")and"a"or"b"
return S.warpNext
end
function G.warp_fire(m,w,o2,o3,o4,o5,dx,dy,dz,now)
S.nextAt=math.max(S.nextAt,now)+math.max(G.MIN_GAP,math.floor(1800/w.rpm))
local D=OF.doorways
if D==nil or type(D.warp_shot)~="function"then return false end
local which=G.warp_next()
local ok,why=D.warp_shot(which,o3,o4,o5,dx,dy,dz)
G.play(w.sound,nil,1)
G.fx_shot(0,"blaster")
if OF.util.asks(OF.camfeel,"recoil")then OF.camfeel.recoil(w.climb*2.2)end
if OF.util.asks(OF.wpnanim,"kick")then OF.wpnanim.kick(0,"warp")end
if ok then
G.warp_flip()
elseif why~=nil and OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.t(why),"info",3)
end
return ok==true
end
function G.trigger(m,hB,cN)
if m==nil or m.playerIndex~=0 then return false end
local dG=cN and not S.heldB
S.heldB=cN
if S.slots==nil then G.arm()end
local kw,iU=G.weapon()
if kw~=nil and kw.akimbo then
S.heldB=cN
return G.trigger_pair(m,kw,iU)
end
S.hip=not hB
if(S.burstLeft or 0)>0 and not cN then
local w=G.weapon()
if w~=nil and w.burst~=nil and S.reloadAt==nil and J()>=S.nextAt
and not S.pick.open then
return G.fire(m)
end
if w==nil or w.burst==nil then S.burstLeft=0 end
return false
end
if not cN then return false end
if S.pick.open then return false end
if OF.util.asks(OF.shooter,"rifle_stands_down")and OF.shooter.rifle_stands_down()then
return false
end
local w,kx=G.weapon()
if w==nil then return false end
local now=J()
if S.reloadAt~=nil then
if dG and kx.mag>0 then
S.reloadAt=nil
S.reloadCancelAt=now
else
return false
end
end
if now<S.nextAt then return false end
if not w.auto and not dG and(S.burstLeft or 0)<=0 then return false end
return G.fire(m)
end
local b7,a7,aw=U_JPAD or 0x0800,R_JPAD or 0x0100,D_JPAD or 0x0400
G.BIND_WISH={swap={b7,aw},reload={a7,aw}}
G.BIND_CHIP={[b7]="dpadup",[a7]="dpadright",[aw]="dpaddown"}
local function dW()
if OF.input~=nil and type(OF.input.opener)=="function"then
local ok,button=pcall(OF.input.opener)
if ok and type(button)=="number"then return button end
end
return aw
end
function G.binds()
local hC=dW()
local function pick(wish)
for _,button in ipairs(wish)do
if button~=hC then return button end
end
return nil
end
return pick(G.BIND_WISH.swap),pick(G.BIND_WISH.reload)
end
function G.bind_action(which)
local ky,reload=G.binds()
local button=which=="reload"and reload or ky
return G.BIND_CHIP[button]or"dpadup"
end
G.RELOAD_MOUSE=type(MOUSE_BUTTON_5)=="number"and MOUSE_BUTTON_5 or 16
function G.mouse_reload_edge()
local o6=G.pad
if o6==nil or not G.pad_fresh()then return false end
local b=G.RELOAD_MOUSE
return((o6.mouse or 0)&b)~=0 and((o6.mouseWas or 0)&b)==0
end
G.PAIR_LINES={"L - fire the left gun (left mouse button)","R - fire the right gun (right mouse button)"}
function G.trigger_lines(gA,fm)
if G.pair_up()then return OF.lang.t(G.PAIR_LINES[1]),OF.lang.t(G.PAIR_LINES[2])end
return gA,fm
end
G.LEGEND_SWAP={[b7 or 0x0800]="D-pad up - switch gun",[aw or 0x0400]="D-pad down - switch gun"}
G.LEGEND_RELOAD={[a7 or 0x0100]="D-pad right or mouse thumb button - reload",
[aw or 0x0400]="D-pad down or mouse thumb button - reload"}
function G.legend_lines()
local out={}
if not G.live()then return out end
local fo,reload=G.binds()
if reload~=nil and G.LEGEND_RELOAD[reload]~=nil then
table.insert(out,OF.lang.t(G.LEGEND_RELOAD[reload]))
end
local other=S.slots~=nil and S.slots[S.slot==1 and 2 or 1]or nil
if other~=nil and fo~=nil and G.LEGEND_SWAP[fo]~=nil then
table.insert(out,OF.lang.t(G.LEGEND_SWAP[fo]))
end
return out
end
local function dH(button)
return OF.util.asks(OF.quickslots,"claims")and OF.quickslots.claims(button)==true
end
function G.work_buttons(m)
local pad=m.controller
if pad==nil then return end
if OF.util.menu_has_screen()or(OF.util.asks(OF.input,"blocked")and OF.input.blocked())then
return
end
local kz=OF.util.asks(OF.shooter,"actions_held")and OF.shooter.actions_held(m)
local cO,reload=G.binds()
if G.free_gun()=="warp"then return end
if kz then
elseif cO~=nil and G.pad_edge(cO)and not dH(cO)then
G.swap()
elseif(reload~=nil and G.pad_edge(reload)and not dH(reload))or G.mouse_reload_edge()then
local w,kA=G.weapon()
if w~=nil then ax(w,kA)end
end
if OF.util.asks(OF.input,"take")then
if cO~=nil and G.free_gun()==nil then OF.input.take(m,cO)end
if reload~=nil then OF.input.take(m,reload)end
end
end
function G.swap()
if S.slots==nil then return false end
if S.slots[S.slot==1 and 2 or 1]==nil then return false end
local now=J()
S.slots[S.slot].readyAt=S.nextAt
S.slots[S.slot].readyAtL=S.left.nextAt
S.slot=S.slot==1 and 2 or 1
G.stop_reload()
S.bloom,S.burst,S.burstLeft=0,0,0
S.nextAt=math.max(now+aA,S.slots[S.slot].readyAt or 0)
S.left.nextAt=math.max(now+aA,S.slots[S.slot].readyAtL or 0)
return true
end
G.NADE_MOST,G.NADE_LEAST,G.NADE_CORE=130,15,150
function G.grenade_damage(dX,cu)
cu=cu or 560
if type(dX)~="number"or dX>cu then return 0 end
if dX<=G.NADE_CORE then return G.NADE_MOST end
local k=(dX-G.NADE_CORE)/math.max(1,cu-G.NADE_CORE)
return G.NADE_MOST+(G.NADE_LEAST-G.NADE_MOST)*k
end
function G.hurt_self(d,hD)
if G.free_gun()~=nil then
local me=gMarioStates[0]
if me==nil or d<=0 or(me.invincTimer or 0)>0 or(me.health or 0)<0x100 then return false end
me.hurtCounter=math.min(255,(me.hurtCounter or 0)
+G.wheel_units(d))
return true
end
if S.hp<=0 or d<=0 then return false end
local m=gMarioStates[0]
if m==nil or(m.invincTimer or 0)>0 then return false end
S.hp=math.max(0,S.hp-d)
S.hurtAt=J()
if OF.util.asks(OF.looks,"flash_player")then OF.looks.flash_player(0)end
if S.hp<=0 and G.go_down(hD)then
return true
end
if S.hp<=0 and OF.util.asks(OF.powerups,"apply")then
OF.powerups.apply("standing",{q=1})
if OF.util.asks(OF.notify,"show")then OF.notify.show(hD or"You blew yourself up","bad")end
end
return true
end
function G.go_down(kB)
local kit=N()
if kit==nil or type(kit.arms_down)~="function"then return false end
local ok,kC=pcall(kit.arms_down,kB)
return ok and kC==true
end
function G.heal(n)
if S.hp<=0 or type(n)~="number"or n<=0 then return false end
S.hp=math.min(G.HEALTH,S.hp+n)
return S.hp
end
function G.set_health(n)
if type(n)~="number"then return false end
S.hp=math.max(0,math.min(G.HEALTH,n))
S.shownHp=S.hp
S.hurtAt=J()
return S.hp
end
function G.name_of(key)
local w=W[key or""]
return w~=nil and w.name or nil
end
function G.take_up(key,dY)
if W[key or""]==nil then return false end
if S.slots==nil then G.arm()end
S.slots[1]=bk(key)
if type(dY)=="number"and dY>=0 then S.slots[1].spare=math.floor(dY)end
S.slot=1
S.reloadAt=nil
S.nextAt=J()+aA
G.hand_reset(S.nextAt)
return key
end
function G.ammo_now()
local w,dZ=G.weapon()
if w==nil or dZ==nil then return 0,0 end
local kD=w.akimbo and select(2,G.pair_mags(w,dZ))or 0
return(dZ.mag or 0)+(kD or 0),dZ.spare or 0
end
function G.take_dropped(key,rounds)
local w=W[key or""]
if w==nil then return false end
rounds=math.max(0,math.floor(tonumber(rounds)or 0))
if S.slots~=nil then
for _,fp in ipairs(S.slots)do
if fp.key==key then
local cap=type(w.spare)=="number"and w.spare or math.huge
fp.spare=math.min(cap,(fp.spare or 0)+rounds)
return true
end
end
end
local cap=type(w.spare)=="number"and w.spare or rounds
return G.take_up(key,math.min(cap,rounds))~=false
end
function G.blast(x,y,z,gB,d_)
if OF.util.asks(OF.panes,"impact")then pcall(OF.panes.impact,x,y,z,"splash",d_)end
local fq=0
local any=false
for _,entry in ipairs(gB or{})do
local o=gMarioStates[entry.localIndex]
if o~=nil and o.pos~=nil then
local dx,dy,dz=o.pos.x-x,o.pos.y+80-y,o.pos.z-z
local d=math.floor(G.grenade_damage(math.sqrt(dx*dx+dy*dy+dz*dz),d_)+0.5)
if d>0 then
if entry.localIndex==0 then
G.hurt_self(d)
elseif not(OF.teams.in_play()and OF.teams.same(0,entry.localIndex))
and entry.np~=nil and G.lobby_harm_ok()then
OF.util.send_to_player(entry.localIndex,OF.packet_stamp({ofp=G.PACKET_HIT,
k=network_global_index_from_local(0),v=entry.np.globalIndex,d=d,
z=G.ZONE.chest,w=0,t=aa(),
ex=math.floor(x+0.5),ey=math.floor(y+0.5),ez=math.floor(z+0.5),
a=math.floor((d_ or 560)+0.5)}),false,fR)
S.lastZone[entry.np.globalIndex]={zone="chest",at=J()}
fq,any=fq+1,true
end
end
end
end
if any then
S.mark={at=J(),kind="body"}
G.play("hit",nil,1)
end
return fq
end
G.FAVOR_MS=300
G.MAX_REWIND_MS=500
G.REWIND_JITTER=2
G.SLOP=60
G.refused={}
S.trail={}
S.fromShooter={}
S.spawnAt=0
local function ay(why)
G.refused[why]=(G.refused[why]or 0)+1
return false,why
end
local function bX(m)
local at=J()
local hE=160
if m.marioObj~=nil and type(m.marioObj.hitboxHeight)=="number"
and m.marioObj.hitboxHeight>20 then
hE=m.marioObj.hitboxHeight
end
local bo=S.trail[at%32]
if bo==nil then
bo={}
S.trail[at%32]=bo
end
bo.at,bo.x,bo.y,bo.z,bo.tall=at,m.pos.x,m.pos.y,m.pos.z,hE
end
G.keep_trail=bX
function G.rewind_frames(dn,hF)
local a=math.max(0,tonumber(dn)or 0)
local b=math.max(0,tonumber(hF)or 0)
local o7=math.min(math.min(a,G.FAVOR_MS)+b,G.MAX_REWIND_MS)
return math.min(31,math.ceil(o7/1000*30)+G.REWIND_JITTER)
end
function G.trail_at(frames)
local at=J()-math.max(0,math.floor(frames))
local t=S.trail[at%32]
if t==nil or t.at~=at then return nil end
return t
end
function G.packet_cap(w)
if w==0 then return G.NADE_MOST end
local key=G.ORDER[w]
local bp=key~=nil and W[key]or nil
if bp==nil then return nil end
local best=1
for _,k in pairs(bS[bp.zones]or bS.std)do best=math.max(best,k)end
return math.ceil(bp.near*best*(bp.pellets or 1)*2*(bp.akimbo and 2 or 1))
end
function G.rate_cap(w)
if w==0 then return 4 end
local key=G.ORDER[w]
local cP=key~=nil and W[key]or nil
if cP==nil then return 0 end
return math.floor(cP.rpm*(cP.akimbo and 2 or 1)/60)+2
end
local function bE(data,p,cQ)
local kE,py,pz=p.x,p.y,p.z
local d0=p.tall or 160
local kF,kG,kH=G.up_at(kE,py,pz)
local mI,mJ,mK=kE+kF*d0/2,py+kG*d0/2,pz+kH*d0/2
local kI,kJ,kK=data.ex,data.ey,data.ez
if data.dx==nil then
local dx,dy,dz=mI-kI,mJ-kJ,mK-kK
return math.sqrt(dx*dx+dy*dy+dz*dz)<=(data.a or 560)+cQ
end
local dx,dy,dz=data.dx/1000,data.dy/1000,data.dz/1000
local fZ=math.sqrt(dx*dx+dy*dy+dz*dz)
if fZ<0.5 then return false end
dx,dy,dz=dx/fZ,dy/fZ,dz/fZ
local cv=(mI-kI)*dx+(mJ-kJ)*dy+(mK-kK)*dz
if cv<-cQ then return false end
local mL,mM,mN=kI+dx*cv-kE,kJ+dy*cv-py,kK+dz*cv-pz
local eI=mL*kF+mM*kG+mN*kH
local mO,mP,mQ=mL-kF*eI,mM-kG*eI,mN-kH*eI
if math.sqrt(mO*mO+mP*mP+mQ*mQ)>37+30+cQ then return false end
return eI>=-10-cQ and eI<=d0+10+cQ
end
G.ray_reaches=bE
local function d1(data,p)
local o8,o9,pa=G.up_at(p.x,p.y,p.z)
local kL,kM,kN=p.x+o8*100-data.ex,p.y+o9*100-data.ey,p.z+pa*100-data.ez
local hG=math.sqrt(kL*kL+kM*kM+kN*kN)
if hG<1 then return true end
local wall=G.ray_wall(
data.ex,data.ey,data.ez,kL,kM,kN)
if wall==nil or wall.surface==nil or wall.hitPos==nil then return true end
local mR,mS,mT=wall.hitPos.x-data.ex,wall.hitPos.y-data.ey,wall.hitPos.z-data.ez
return math.sqrt(mR*mR+mS*mS+mT*mT)>=hG-40
end
function G.holds_plausibly(fs,w)
local key=G.ORDER[w]
if key==nil then return false end
local base=G.base_of(key)
local f_=false
local function same(src)
if src==nil then return false end
f_=true
return src==key or G.base_of(src)==base
end
if OF.util.asks(OF.wpnanim,"synced_shape")and same(OF.wpnanim.synced_shape(fs))then return true end
local _,_,_,gun=G.hud_of(fs)
if same(gun)then return true end
local mU=gNetworkPlayers[fs]
if mU~=nil and same(S.seenGun[mU.globalIndex])then return true end
return not f_
end
function G.my_ping()
if OF.util.is_host()then return 0 end
if network_local_index_from_global==nil or gNetworkPlayers==nil then return 0 end
local bq=network_local_index_from_global(0)
if type(bq)~="number"or bq<=0 then return 0 end
local mV=gNetworkPlayers[bq]
local d2=mV~=nil and tonumber(mV.ping)or 0
if d2==nil or d2<0 then d2=0 end
return d2
end
function G.claim_ok(data,cR,m)
local w=math.floor(tonumber(data.w)or-1)
local cap=G.packet_cap(w)
if cap==nil then return ay("weapon")end
if(tonumber(data.d)or 0)>cap then return ay("damage")end
if w~=0 and not G.holds_plausibly(cR,w)then return ay("not held")end
local now=J()
local list=S.fromShooter[data.k]or{}
local keep={}
for _,at in ipairs(list)do
if now-at<30 then keep[#keep+1]=at end
end
S.fromShooter[data.k]=keep
if#keep>=G.rate_cap(w)then return ay("rate")end
local np=gNetworkPlayers[cR]
local bM=np~=nil and tonumber(np.ping)or 0
if bM==nil or bM<0 then bM=0 end
local eJ=G.my_ping()
local back=G.rewind_frames(bM,eJ)
if type(data.t)=="number"then
local f0=math.ceil(bM/1000*30)+2
if data.t<(S.spawnAt or 0)-f0 then return ay("last life")end
local mW=aa()-data.t
if mW>back+f0+math.ceil(eJ/1000*30)then return ay("too late")end
end
if type(data.ex)=="number"and type(data.ey)=="number"and type(data.ez)=="number"then
local speed=0
if m.vel~=nil then
speed=math.sqrt((m.vel.x or 0)^2+(m.vel.y or 0)^2+(m.vel.z or 0)^2)
end
local kO=G.SLOP+speed*3
local hH={x=m.pos.x,y=m.pos.y,z=m.pos.z,tall=160}
local cS={hH}
if bM<=G.FAVOR_MS then
local was=OF.util.asks(OF.gamemodes,"local_state_seen_by")
and OF.gamemodes.local_state_seen_by(np)or nil
if was~=nil and was.pos~=nil then
cS[#cS+1]={x=was.pos.x,y=was.pos.y,z=was.pos.z,tall=160}
end
end
for f=1,back do
local f1=G.trail_at(f)
if f1~=nil then cS[#cS+1]=f1 end
end
local dI=false
for _,p in ipairs(cS)do
if bE(data,p,kO)and d1(data,p)then
dI=true
break
end
end
if not dI then return ay("geometry")end
else
if w==0 then return ay("geometry")end
local key=G.ORDER[w]
local iV=(key~=nil and W[key]~=nil and W[key].reach)or 6000
local km=gMarioStates[cR]
if km~=nil and km.pos~=nil and m~=nil and m.pos~=nil then
local dx,dy,dz=km.pos.x-m.pos.x,km.pos.y-m.pos.y,km.pos.z-m.pos.z
local iW=G.SLOP+600+(bM/1000)*30*80
if dx*dx+dy*dy+dz*dz>(iV+iW)^2 then return ay("reach")end
end
end
keep[#keep+1]=now
return true
end
function G.hear_hit(data)
local me=gNetworkPlayers[0]
if me==nil or data.v~=me.globalIndex then return false end
if not(OF.util.asks(OF.groups,"round_here")and OF.groups.round_here())then
return G.hear_lobby_hit(data)
end
if not G.live()then return false end
if not OF.util.asks(OF.shooter,"round_kills")or not OF.shooter.round_kills()then return false end
local m=gMarioStates[0]
if m==nil then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then return false end
if OF.util.asks(OF.gamemodes,"is_down")and OF.gamemodes.is_down(0)then return false end
if(m.invincTimer or 0)>0 then return false end
local br=OF.util.local_from_global(data.k)
if br==nil or br==0 then return false end
if OF.teams.in_play()and OF.teams.same(0,br)then return false end
if S.hp<=0 then return false end
if not G.claim_ok(data,br,m)then return false end
local d=O(math.floor(tonumber(data.d)or 0),0,400)
local kit=N()
if kit~=nil and type(kit.arms_scale)=="function"then
local ok,k=pcall(kit.arms_scale,data)
if ok and type(k)=="number"and k>=0 then d=math.floor(d*k+0.5)end
end
if d<=0 then return false end
S.hp=math.max(0,S.hp-d)
if kit~=nil and type(kit.arms_heard)=="function"then
pcall(kit.arms_heard,data,S.hp)
end
S.hurtAt=J()
local iX=gMarioStates[br]
if iX~=nil and iX.pos~=nil then
table.insert(S.dirs,{x=iX.pos.x,z=iX.pos.z,at=J()})
while#S.dirs>4 do table.remove(S.dirs,1)end
end
if OF.util.asks(OF.looks,"flash_player")then OF.looks.flash_player(0)end
if S.hp<=0 and G.go_down(nil)then return S.hp end
if S.hp<=0 then
local key=G.ORDER[tonumber(data.w)or 0]
local word=key~=nil and W[key].name or(tonumber(data.w)==0 and"grenade"or"rifle")
if data.z==G.ZONE.head then word=word.." headshot"end
OF.shooter.hear_kill({k=data.k,v=data.v,m=0,c=word})
end
return S.hp
end
function G.hear_lobby_hit(data)
local aL=OF.util.local_from_global(data.k)
if aL==nil or aL==0 then return false end
if not G.lobby_harm_ok()then return false end
if not(OF.util.asks(OF.shooter,"cheat_weapon")and OF.shooter.cheat_weapon(aL)~=nil)then
return false
end
local m=gMarioStates[0]
if m==nil or not OF.util.can_play(0)then return false end
if OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)then return false end
if(m.invincTimer or 0)>0 or(m.health or 0)<0x100 then return false end
local t=data.t
data.t=nil
local ok=G.claim_ok(data,aL,m)
data.t=t
if not ok then return false end
local d=O(math.floor(tonumber(data.d)or 0),0,400)
local key=G.ORDER[math.floor(tonumber(data.w)or 0)]
local cT=key~=nil and W[key]~=nil and W[key].wonder or nil
if d<=0 and cT==nil then return false end
local cw=0
if d>0 and OF.hits~=nil and type(OF.hits.ride_kind_of)=="function"and OF.hits.ride_kind_of(0)~=nil then
local hI=gMarioStates[aL]
local mX,mY,mZ=nil,nil,nil
if hI~=nil and hI.pos~=nil then mX,mY,mZ=hI.pos.x,hI.pos.y,hI.pos.z end
return OF.hits.take(m,G.wheel_units(d),mX,mY,mZ,false)~=false and G.wheel_units(d)or false
end
if d>0 then
cw=G.wheel_units(d)
m.hurtCounter=math.min(255,(m.hurtCounter or 0)+cw)
end
if cT~=nil then G.wonder_felt(m,cT,aL,W[key].upgraded==true)end
local iY=gMarioStates[aL]
if iY~=nil and iY.pos~=nil then
table.insert(S.dirs,{x=iY.pos.x,z=iY.pos.z,at=J()})
while#S.dirs>4 do table.remove(S.dirs,1)end
end
if OF.util.asks(OF.looks,"flash_player")then OF.looks.flash_player(0)end
if cw>0 and type(CHAR_SOUND_ATTACKED)=="number"then
OF.util.optional("play_character_sound",nil,m,CHAR_SOUND_ATTACKED)
end
return cw
end
function G.lobby_harm_ok()
local modes=OF.gamemodes
if modes~=nil and type(modes.is_running)=="function"and R()then
return true
end
return gServerSettings~=nil and type(PLAYER_INTERACTIONS_PVP)=="number"
and gServerSettings.playerInteractions==PLAYER_INTERACTIONS_PVP
end
function G.lobby_quiet()
return G.free_gun()~=nil and not G.lobby_harm_ok()
end
G.WONDER={
star={radius=220,splash=70,self=10},
gale={len=900,cos=math.cos(math.rad(20)),push=46,lift=28},
arc={jumps=4,reach=420,first=70,fall=0.8},
rime={len=700,cos=math.cos(math.rad(16)),freezeAt=45,slow=0.55,
freezeScale=0.5,thawGrace=60,gap=10,first=3,melt=1.5},
upScale=1.3,
}
local function a8(hJ,d,hK,pb,pc,pd,iZ)
local kP=gNetworkPlayers[hJ]
if kP==nil or not kP.connected then return false end
local m_=kP.globalIndex
local p=S.pending[m_]
if p==nil then
p={d=0,z="chest",w=hK,seat=hJ}
S.pending[m_]=p
end
p.fx=true
if p.ray==nil and p.cx==nil then p.cx,p.cy,p.cz,p.reach=pb,pc,pd,iZ end
p.d=p.d+(d or 0)
return true
end
local function a9(o)return o.pos.x,o.pos.y+80,o.pos.z end
local function cr()
local out={}
for _,entry in ipairs(OF.util.connected_players())do
local d3=entry.localIndex
local o=gMarioStates[d3]
if d3~=0 and o~=nil and o.pos~=nil and G.target_ok(o,d3)then
local x,y,z=a9(o)
out[#out+1]={seat=d3,x=x,y=y,z=z}
end
end
return out
end
function G.lobby_wonder(w,cU,bs,ft,fu,fv,dx,dy,dz,cx)
local kind=w.wonder
local spec=G.WONDER[kind]
if spec==nil then return 0 end
local k=w.upgraded and G.WONDER.upScale or 1
local kQ=G.lobby_harm_ok()
local cV=kQ and cr()or{}
local n=0
local m0,m1,m2=ft+dx*cx,fu+dy*cx,fv+dz*cx
if kind=="star"then
local gC,gD,gE=m0,m1,m2
if bs~=nil and bs.localIndex~=nil and gMarioStates[bs.localIndex]~=nil then
gC,gD,gE=a9(gMarioStates[bs.localIndex])
end
local r=spec.radius*k
for _,b in ipairs(cV)do
local d=math.sqrt((b.x-gC)^2+(b.y-gD)^2+(b.z-gE)^2)
if d<=r and not(bs~=nil and bs.localIndex==b.seat)then
if a8(b.seat,spec.splash*k*(1-0.5*d/r),cU,gC,gD,gE,r)then
n=n+1
end
end
end
local m=gMarioStates[0]
if m~=nil and m.pos~=nil then
local pe,py,pf=a9(m)
if math.sqrt((pe-gC)^2+(py-gD)^2+(pf-gE)^2)<r then
G.hurt_self(spec.self,OF.lang.t("Your own star"))
end
end
G.wonder_picture(kind,ft,fu,fv,gC,gD,gE,k)
if bs==nil and cx<(w.reach or math.huge)-2 then G.terrain_impact(gC,gD,gE,"splash",r)end
elseif kind=="gale"or kind=="rime"then
local eK=spec.len*k
for _,b in ipairs(cV)do
local kR,py,kS=b.x-ft,b.y-fu,b.z-fv
local f2=kR*dx+py*dy+kS*dz
local d=math.sqrt(kR*kR+py*py+kS*kS)
if f2>0 and d<=eK and f2/math.max(1,d)>=spec.cos then
if a8(b.seat,0,cU,ft,fu,fv,eK)then n=n+1 end
end
end
G.wonder_picture(kind,ft,fu,fv,ft+dx*eK,fu+dy*eK,fv+dz*eK,k)
elseif kind=="arc"then
local first=bs~=nil and bs.localIndex~=nil and gMarioStates[bs.localIndex]or nil
if first~=nil and first.pos~=nil then
local eM={[bs.localIndex]=true}
local i_,i0,i1=a9(first)
local hL=spec.first*k
for _=1,spec.jumps+(w.upgraded and 2 or 0)do
local best,d4=nil,nil
for _,b in ipairs(cV)do
if not eM[b.seat]then
local d=math.sqrt((b.x-i_)^2+(b.y-i0)^2+(b.z-i1)^2)
if d<=spec.reach and(d4==nil or d<d4)then best,d4=b,d end
end
end
if best==nil then break end
eM[best.seat]=true
hL=hL*spec.fall
if a8(best.seat,hL,cU,i_,i0,i1,spec.reach)then n=n+1 end
G.wonder_picture(kind,i_,i0,i1,best.x,best.y,best.z,k)
i_,i0,i1=best.x,best.y,best.z
end
else
G.wonder_picture(kind,ft,fu,fv,m0,m1,m2,k)
end
end
return n
end
local ab={n=0,at=0,thawAt=-999}
G.chill=ab
function G.wonder_felt(m,kind,hM,up)
local spec=G.WONDER[kind]
if spec==nil or m==nil or m.pos==nil then return false end
local i2=gMarioStates[hM]
if kind=="gale"and i2~=nil and i2.pos~=nil then
local dx,dz=m.pos.x-i2.pos.x,m.pos.z-i2.pos.z
if dx*dx+dz*dz<1 then dx,dz=0,1 end
local away=math.floor(math.atan(dx,dz)*0x8000/math.pi)
m.faceAngle.y=(away+0x8000)&0xFFFF
set_mario_action(m,ACT_HARD_BACKWARD_AIR_KB,0)
local k=up and G.WONDER.upScale or 1
m.forwardVel=-spec.push*k
m.vel.y=spec.lift*k
return true
elseif kind=="arc"then
if(m.health or 0)>=0x200 and(m.action&ACT_FLAG_AIR)==0 then
set_mario_action(m,ACT_SHOCKED,0)
end
OF.util.optional("play_sound",nil,SOUND_MOVING_SHOCKED,m.marioObj~=nil
and m.marioObj.header.gfx.cameraToObject or nil)
return true
elseif kind=="rime"then
local now=J()
if now-ab.thawAt<spec.thawGrace or(m.freeze or 0)>0 then return false end
local hN=now-ab.at
local add=(ab.n>0 and hN>=0 and hN<=spec.gap)and math.max(1,hN)or spec.first
ab.n,ab.at=ab.n+add*(up and G.WONDER.upScale or 1),now
if ab.n>=spec.freezeAt then
ab.n=0
ab.thawAt=now
if OF.util.asks(OF.powerups,"freeze")then OF.powerups.freeze(m,spec.freezeScale)end
if OF.util.asks(OF.powerups,"ice_me")then OF.powerups.ice_me()end
end
return true
end
return false
end
function G.chill_frame(m)
if m==nil or m.playerIndex~=0 or ab.n<=0 then return end
local spec=G.WONDER.rime
local now=J()
if now-ab.at>spec.gap then ab.n=math.max(0,ab.n-spec.melt)end
local k=1-(1-spec.slow)*math.min(1,ab.n/spec.freezeAt)
if(m.action&ACT_FLAG_AIR)==0 and m.forwardVel>32*k then
m.forwardVel=32*k
end
if ab.n>0 and now%6==0 then G.fx_impact(m.pos.x,m.pos.y+60+math.random()*60,m.pos.z)end
end
G.KNIFE_W=63
function G.take_knife(data,hO,d)
if S.hp<=0 or type(d)~="number"or d<=0 then return false end
local hP={k=data.k,v=data.v,d=math.floor(d),z=G.ZONE.chest,w=G.KNIFE_W,
ex=data.x,ey=data.y,ez=data.z}
local kit=N()
if kit~=nil and type(kit.arms_scale)=="function"then
local ok,k=pcall(kit.arms_scale,hP)
if ok and type(k)=="number"and k>=0 then d=math.floor(d*k+0.5)end
end
if d<=0 then return false end
S.hp=math.max(0,S.hp-d)
hP.d=d
if kit~=nil and type(kit.arms_heard)=="function"then pcall(kit.arms_heard,hP,S.hp)end
S.hurtAt=J()
local i3=gMarioStates[hO]
if i3~=nil and i3.pos~=nil then
table.insert(S.dirs,{x=i3.pos.x,z=i3.pos.z,at=J()})
while#S.dirs>4 do table.remove(S.dirs,1)end
end
if OF.util.asks(OF.looks,"flash_player")then OF.looks.flash_player(0)end
if S.hp<=0 then
OF.shooter.hear_kill({k=data.k,v=data.v,m=1,c="knife"})
end
return S.hp
end
OF.packet_kind(G.PACKET_HIT,{round=true,
fields={k="gi",v="gi",d="int",z="int",w="int",t="int?",
ex="int?",ey="int?",ez="int?",dx="int?",dy="int?",dz="int?",
a="int?"}},G.hear_hit)
function G.confirmed(data)
if not G.on()then return false end
local kit=N()
if kit~=nil and type(kit.arms_killed)=="function"then pcall(kit.arms_killed,data)end
local now=J()
S.mark={at=now,kind="kill"}
local fw=data~=nil and S.lastZone[data.v]or nil
if fw~=nil and fw.zone=="head"and now-fw.at<=30
and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("medal",OF.lang.t("HEADSHOT"),nil,{tone="good"})
end
return true
end
local function dp()
local seed=OF.packet_round()
if S.round==seed then return end
S.round=seed
S.cls,S.nextCls,S.slots=nil,nil,nil
S.pending,S.dirs,S.heard,S.lastZone={},{},{},{}
S.seenGun={}
S.mark,S.respawnPending=nil,false
S.hp,S.shownHp=G.HEALTH,G.HEALTH
S.trail,S.fromShooter,S.spawnAt={},{},aa()
if N()~=nil then
S.pick.open=false
G.arm()
elseif G.loadout()=="marksman"then
G.choose("marksman",true)
S.pick.open=false
else
S.pickAtGo=true
end
end
function G.picking()
return S.pick~=nil and S.pick.open==true and G.on()
end
function G.picker_frame()
if not G.picking()or S.pick.layout==nil then return nil end
return S.pick.layout.frame
end
function G.open_picker(gF)
S.pick.open=true
S.pick.forNext=gF==true
S.pick.at=J()
S.pick.aWas,S.pick.bWas,S.pick.stickWas,S.pick.stickXWas=true,true,0,0
S.pick.kits={}
for at,c in ipairs(G.CLASSES)do
if c.key==(S.cls or S.lastPicked)then S.pick.cursor=at end
end
return true
end
function G.close_picker(take)
if not S.pick.open then return false end
S.pick.open=false
if take then
local c=G.CLASSES[S.pick.cursor]or G.CLASSES[1]
S.kit=S.kit or{}
local chosen=(S.pick.kits or{})[c.key]
if chosen~=nil then S.kit[c.key]=chosen end
return G.choose(c.key,not S.pick.forNext)
end
if S.cls==nil then G.choose(S.lastPicked,true)end
return false
end
function G.pick_covered()
if OF.util.menu_has_screen()then return true end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then return true end
if OF.util.optional("djui_hud_is_pause_menu_created",false)==true then return true end
return false
end
do
local cW=nil
function G.pick_hold_view(on)
local pg=gFirstPersonCamera
if on then
if cW~=nil or pg==nil then return false end
cW=true
OF.util.look_hold("armsPick",true,true)
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("armsPick",true)end
return true
end
if cW==nil then return false end
OF.util.look_free("armsPick")
cW=nil
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse("armsPick",false)end
return true
end
function G.pick_view_held()
return cW~=nil
end
end
G.PICK_MOUSE={gain=0.75,shown=150}
function G.pick_pointer(p,now)
local m3,m4=OF.hud.screen()
local hQ=OF.util.optional("djui_hud_is_mouse_locked",false)==true
or OF.util.optional("camera_config_is_mouse_look_enabled",false)==true
or OF.util.optional("get_first_person_enabled",false)==true
local moved=false
if hQ then
local dx=tonumber(OF.util.optional("djui_hud_get_raw_mouse_x",0))or 0
local dy=tonumber(OF.util.optional("djui_hud_get_raw_mouse_y",0))or 0
if p.mx==nil or not p.virtual then p.mx,p.my=m3/2,m4/2 end
if dx~=0 or dy~=0 then
local k=G.PICK_MOUSE.gain
p.mx=O(p.mx+dx*k,0,m3)
p.my=O(p.my+dy*k,0,m4)
moved=true
end
p.virtual=true
else
local x=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))
local y=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))
if x~=nil and y~=nil then
moved=p.mx~=nil and(math.abs(p.mx-x)>0.5 or math.abs(p.my-y)>0.5)
p.mx,p.my=x,y
end
p.virtual=false
end
if moved then p.mouseAt=now end
return moved
end
local function ao(b,x,y)
return b~=nil and x~=nil and y~=nil and x>=b.x and x<=b.x+b.w and y>=b.y and y<=b.y+b.h
end
G.pick_in_box=ao
local function ak(which)
if OF.util.asks(OF.sounds,"ui")then OF.sounds.ui(which)end
end
local function aP(p,to)
local n=#G.CLASSES
to=((to-1)%n)+1
if to==p.cursor then return false end
p.cursor,p.movedAt=to,J()
ak("move")
return true
end
local function bN(p,dir)
local c=G.CLASSES[p.cursor]
if c==nil or#(G.KITS[c.key]or{})<=1 then return false end
G.kit_step(c.key,dir)
p.kitAt=J()
ak("move")
return true
end
local function dq(m)
local p=S.pick
if not p.open then return end
local pad=m.controller
if pad==nil then return end
local now=J()
local f3=tonumber(pad.rawStickY)or tonumber(pad.stickY)or 0
local dir=0
if f3>40 then dir=-1 elseif f3<-40 then dir=1 end
if dir~=0 and p.stickWas~=dir then aP(p,p.cursor+dir)end
p.stickWas=dir
local m5=tonumber(pad.rawStickX)or tonumber(pad.stickX)or 0
local b8=0
if m5>40 then b8=1 elseif m5<-40 then b8=-1 end
if b8~=0 and p.stickXWas~=b8 then bN(p,b8)end
p.stickXWas=b8
local p7=G.pad or{}
local d5=p7.mouse or 0
local bO=p7.mouseWas or 0
local L=p.layout
local moved=G.pick_pointer(p,now)
local jU=type(L_MOUSE_BUTTON)=="number"and L_MOUSE_BUTTON or 1
local jV=type(R_MOUSE_BUTTON)=="number"and R_MOUSE_BUTTON or 4
local f4=(d5&jU)~=0 and(bO&jU)==0
local eN=(d5&jV)~=0 and(bO&jV)==0
if f4 or eN then p.mouseAt=now end
if L~=nil and p.mx~=nil then
if moved then
for at,row in ipairs(L.rows or{})do
if ao(row,p.mx,p.my)then aP(p,at)end
end
end
if f4 then
local taken=false
for at,row in ipairs(L.rows or{})do
if ao(row,p.mx,p.my)then
if at==p.cursor then taken=true else aP(p,at)end
end
end
if ao(L.kitLeft,p.mx,p.my)then bN(p,-1)end
if ao(L.kitRight,p.mx,p.my)then bN(p,1)end
if ao(L.take,p.mx,p.my)then taken=true end
if taken then
G.close_picker(true)
ak("select")
p.aWas,p.bWas=true,true
return
end
end
end
if eN and S.cls~=nil then
G.close_picker(false)
ak("back")
p.aWas,p.bWas=true,true
return
end
local f5=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
if f5~=0 then
p.mouseAt=now
aP(p,p.cursor+(f5>0 and-1 or 1))
end
local hR=pad.buttonDown or 0
local a=OF.util.has_flag(hR,A_BUTTON)
local b=OF.util.has_flag(hR,B_BUTTON)
local fy=d5~=0 or bO~=0
if fy then
elseif a and not p.aWas then
G.close_picker(true)
ak("select")
elseif b and not p.bWas and S.cls~=nil then
G.close_picker(false)
ak("back")
end
p.aWas,p.bWas=a or fy,b or fy
end
local function bY(m)
if m==nil or m.playerIndex~=0 or not S.pick.open then return end
if not G.on()then return end
local pad=m.controller
if pad==nil then return end
if G.pick_covered()then
S.pick.aWas,S.pick.bWas,S.pick.stickWas,S.pick.stickXWas=true,true,0,0
S.pick.covered=true
return
end
if S.pick.covered then
S.pick.covered=false
local m6=tonumber(pad.rawStickY)or 0
local m7=tonumber(pad.rawStickX)or 0
S.pick.stickWas=m6>40 and-1 or(m6<-40 and 1 or 0)
S.pick.stickXWas=m7>40 and 1 or(m7<-40 and-1 or 0)
end
G.pick_hold_view(true)
dq(m)
if not S.pick.open then
OF.input.eat_presses(pad)
return
end
local hS=(U_JPAD or 0)|(D_JPAD or 0)|(L_JPAD or 0)|(R_JPAD or 0)
pad.buttonPressed=(pad.buttonPressed or 0)&hS
pad.buttonDown=(pad.buttonDown or 0)&hS
pad.stickX,pad.stickY,pad.stickMag=0,0,0
if OF.util.asks(OF.input,"claim_camera")then OF.input.claim_camera(m)end
end
do
local fx={}
G.FX={flash=0.11,flashFrames=2,shell=0.11,shellFrames=22,shellGravity=2.2,
spark=0.45,most=28}
local function track(o,model)
if o~=nil and OF.util.asks(OF.replay,"track")then OF.replay.track(o,model,true,nil,G.fxSeat)end
return o
end
G.fx_track=track
local function spawn(gG,eO,x,y,z,scale)
local bhv,model=_G[gG],_G[eO]
if type(bhv)~="number"or type(model)~="number"or#fx>=G.FX.most then return nil end
if OF.slots==nil or type(OF.slots.spawn_non_sync)~="function"then return nil end
local o=OF.slots.spawn_non_sync(bhv,model,x,y,z,function(b)
OF.util.optional("obj_scale",nil,b,scale)
end)
if bhv==id_bhvStaticObject then track(o,model)end
return o
end
local function keep(o,frames,pi,pj,pk,gH)
if o==nil then return end
fx[#fx+1]={o=o,left=frames,vx=pi or 0,vy=pj or 0,vz=pk or 0,g=gH}
end
G.CASE={model="of_wpn_casing_geo",shell="of_wpn_shotshell_geo",fly=22,lie=60,
spin=0x1400,sizes={pistol=0.8,revolver=0.9,mpistol=0.8,smg=0.85,drumsmg=0.85,
burst=1.0,ar=1.05,dmr=1.15,lmg=1.15,hmg=1.4,sniper=1.35,rifle=1.35}}
G.CASE.drawn=1.5
local b9={}
function G.case_model(shape)
local name=(shape=="shotgun"or shape=="dbarrel"or shape=="autoshot")and G.CASE.shell
or G.CASE.model
if b9[name]==nil then
local id=OF.util.optional("smlua_model_util_get_id",nil,name)
b9[name]=(type(id)=="number"and(E_MODEL_ERROR_MODEL==nil or id~=E_MODEL_ERROR_MODEL))and id
or false
end
return b9[name]or nil
end
local function ba(shape,x,y,z,m8,pl,m9,i4)
local id=G.case_model(shape)
local scale=(G.CASE.sizes[shape]or 1)*G.CASE.drawn*(i4 or 1)/4
if#fx>=G.FX.most then
for at,e in ipairs(fx)do
if e.case and e.landed then
if OF.util.alive(e.o)then OF.util.optional("obj_mark_for_deletion",nil,e.o)end
table.remove(fx,at)
break
end
end
end
local o=nil
if id~=nil and type(id_bhvStaticObject)=="number"and#fx<G.FX.most
and OF.slots~=nil and type(OF.slots.spawn_non_sync)=="function"then
o=OF.slots.spawn_non_sync(id_bhvStaticObject,id,x,y,z,function(hT)
OF.util.optional("obj_scale",nil,hT,scale)
hT.oFlags=OF.util.add_flag(tonumber(hT.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)
end)
end
if o==nil then return nil end
track(o,id)
local yaw=math.floor(math.atan(m8,m9)*0x8000/math.pi)
fx[#fx+1]={o=o,left=G.CASE.fly+G.CASE.lie,vx=m8,vy=pl,vz=m9,case=true,
yaw=yaw,pitch=0x4000,spin=G.CASE.spin*(0.8+math.random()*0.4),landed=false}
return o
end
G.throw_case=ba
G.FX.fpFlash,G.FX.fpShell,G.FX.fpBack=0.035,0.035,9
G.lastShotAt=G.lastShotAt or{}
G.lastShotPos=G.lastShotPos or{}
function G.fx_shot_at(aX,shape,cX)
if not cX then
G.lastShotAt[aX or 0]=OF.util.optional("clock_elapsed_f64",0)or 0
if OF.util.asks(OF.replay,"note_shot")then OF.replay.note_shot(aX or 0)end
end
G.fxSeat=aX or 0
local m=gMarioStates[aX or 0]
if m~=nil and m.pos~=nil and not cX then
local at=G.lastShotPos[aX or 0]
if at==nil then at={};G.lastShotPos[aX or 0]=at end
at.x,at.y,at.z=m.pos.x,m.pos.y,m.pos.z
end
if m==nil or not OF.util.asks(OF.shooter,"muzzle_tip")then return false end
local mine=(aX or 0)==0 and OF.util.optional("get_first_person_enabled",false)==true
if not mine and(aX or 0)~=0 and OF.util.asks(OF.shooter,"fps_pov")and OF.shooter.fps_pov()==aX then
mine=true
end
local tx,ty,tz=nil,nil,nil
local d6=false
if mine and OF.util.asks(OF.shooter,"fps_tip_world")then
tx,ty,tz=OF.shooter.fps_tip_world()
d6=type(tx)=="number"
end
if not d6 then tx,ty,tz=OF.shooter.muzzle_tip(m)end
if type(tx)~="number"then return false end
G.muzzle_light(tx,ty,tz)
if d6 then
local pm,qa,qb,kT,na,kU=OF.util.view_axis()
if pm==nil then return false end
keep(spawn("id_bhvStaticObject","E_MODEL_EXPLOSION",tx+kT*1.5,ty+na*1.5,tz+kU*1.5,
G.FX.fpFlash),G.FX.flashFrames)
if shape=="launcher"or shape=="blaster"then return true end
local gI,gJ=-kU,kT
local rn=math.sqrt(gI*gI+gJ*gJ)
if rn<0.001 then return true end
gI,gJ=gI/rn,gJ/rn
local back=G.FX.fpBack
ba(shape,tx-kT*back+gI*1.5,ty-na*back+1,tz-kU*back+gJ*1.5,
gI*1.6,2.4,gJ*1.6,G.FX.fpShell/G.FX.shell)
return true
end
if not mine then keep(spawn("id_bhvStaticObject","E_MODEL_EXPLOSION",tx,ty,tz,G.FX.flash),G.FX.flashFrames)end
if shape=="launcher"or shape=="blaster"then return true end
local yaw=m.faceAngle.y or 0
if OF.util.asks(OF.wpnanim,"gun_axes")then
local Fx,_,Fz=OF.wpnanim.gun_axes(aX or 0)
if type(Fx)=="number"then yaw=math.floor(math.atan(Fx,Fz)*0x8000/math.pi)end
end
local nb,nc=-coss(yaw),sins(yaw)
local nd,ne=sins(yaw),coss(yaw)
local pn,po,pp=tx-nd*40+nb*6,ty+4,tz-ne*40+nc*6
local hU=7+math.random()*3
ba(shape,pn,po,pp,nb*hU-nd*2,9+math.random()*4,nc*hU-ne*2)
return true
end
function G.fx_shot(kV,shape,fz)
local done=G.fx_shot_at(kV,shape,fz)
G.fxSeat=nil
return done
end
function G.fx_impact(x,y,z)
if type(x)~="number"then return false end
return spawn("id_bhvSparkle","E_MODEL_SPARKLES",x,y,z,G.FX.spark)~=nil
end
function G.wonder_picture(kind,hV,i5,i6,i7,by,kW,k)
if type(hV)~="number"or type(i7)~="number"then return false end
k=k or 1
local dx,dy,dz=i7-hV,by-i5,kW-i6
if kind=="star"then
keep(spawn("id_bhvStaticObject","E_MODEL_EXPLOSION",i7,by,kW,0.9*k),8)
for i=0,5 do
local a=i*math.pi/3
keep(spawn("id_bhvStaticObject","E_MODEL_SPARKLES",i7,by,kW,0.7*k),14,
math.cos(a)*9*k,4,math.sin(a)*9*k,0.4)
end
OF.util.optional("play_sound",nil,SOUND_GENERAL_STAR_APPEARS,gGlobalSoundSource)
elseif kind=="gale"then
for i=1,4 do
local t=i/5
keep(spawn("id_bhvStaticObject","E_MODEL_SMOKE",hV+dx*t,i5+dy*t,i6+dz*t,1.4*k),
10+i*2,dx/60,0.6,dz/60,0)
end
elseif kind=="arc"then
for i=1,3 do
local t=i/4
keep(spawn("id_bhvStaticObject","E_MODEL_SPARKLES",hV+dx*t+(math.random()-0.5)*30,
i5+dy*t+(math.random()-0.5)*30,i6+dz*t+(math.random()-0.5)*30,0.6*k),6)
end
elseif kind=="rime"then
local t=0.3+0.4*math.random()
keep(spawn("id_bhvStaticObject","E_MODEL_SPARKLES",hV+dx*t,i5+dy*t-20,i6+dz*t,0.5*k),
9,dx/140,-0.4,dz/140,0)
else
return false
end
return true
end
function G.wonder_heard(w,pq,pr,ps,pt,by,pu)
local key=G.ORDER[tonumber(w)or 0]
local bZ=key~=nil and W[key]or nil
if bZ==nil or bZ.wonder==nil then return false end
if(OF.util.asks(OF.groups,"round_here")and OF.groups.round_here())then return false end
return G.wonder_picture(bZ.wonder,pq,pr,ps,pt,by,pu,
bZ.upgraded and G.WONDER.upScale or 1)
end
G.MUZZLE_LIGHT={frames=3,r=255,g=196,b=110,radius=520,intensity=2.2,most=6}
function G.muzzle_light(x,y,z)
if type(x)~="number"then return false end
if OF.util.optional("le_is_enabled",false)~=true then return false end
local L=G.MUZZLE_LIGHT
return OF.util.le_flash(x,y,z,L.r,L.g,L.b,L.radius,L.intensity,L.frames)
end
function G.muzzle_lights()return OF.util.le_flashing()end
G.ROUND_LIGHT={ambient=200,every=15,without={horde=true}}
S.roundLit=false
function G.round_light_wanted()
local jW=OF.gamemodes
if jW==nil or type(jW.current)~="function"or type(jW.state)~="function"then return false end
local mode=jW.current()
local jX=jW.FIRSTPERSON_MODES
if mode==nil or jX==nil or not jX[mode.key]or G.ROUND_LIGHT.without[mode.key]then return false end
if mode.roundLight==false then return false end
local nf=jW.state()
if nf~=jW.ACTIVE and nf~=jW.COUNTDOWN then return false end
return OF.groups.plays(0)
end
function G.round_light_frame(now)
local M=OF.modifiers
if M==nil or type(M.set_lighting)~="function"then return false end
local want=G.round_light_wanted()
local a=G.ROUND_LIGHT.ambient
if want then
local f6=M.lightingNow
local i8=type(f6)~="table"or f6[1]~=a or f6[2]~=a or f6[3]~=a
or cq()~=true
if not S.roundLit or S.roundLightStale or(i8 and(now or 0)%G.ROUND_LIGHT.every==0)then
S.roundLit=M.set_lighting(a,a,a)==true
S.roundLightStale=false
end
elseif S.roundLit then
S.roundLit=false
if type(M.clear_dark)=="function"then M.clear_dark()end
end
return S.roundLit
end
function G.case_turn(e,o)
if not e.landed then e.pitch=(e.pitch+e.spin)%0x10000 end
local p=e.landed and 0 or math.floor(e.pitch)
if p>=0x8000 then p=p-0x10000 end
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=p,e.yaw,0
local eP=o.header~=nil and o.header.gfx or nil
if eP~=nil and eP.angle~=nil then
eP.angle.x,eP.angle.y,eP.angle.z=o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll
end
end
function G.fx_frame()
G.round_light_frame(J())
for at=#fx,1,-1 do
local e=fx[at]
e.left=e.left-1
local o=e.o
local f7=o~=nil and OF.util.alive(o)
and OF.util.optional("obj_has_behavior_id",0,o,id_bhvStaticObject)~=0
if e.left<=0 or not f7 then
if f7 then OF.util.optional("obj_mark_for_deletion",nil,o)end
table.remove(fx,at)
elseif e.vx~=0 or e.vy~=0 or e.vz~=0 then
o.oPosX,o.oPosY,o.oPosZ=o.oPosX+e.vx,o.oPosY+e.vy,o.oPosZ+e.vz
e.vy=e.vy-(e.g or G.FX.shellGravity)
e.vx,e.vz=e.vx*0.9,e.vz*0.9
local floor=OF.util.optional("find_floor_height",nil,o.oPosX,o.oPosY+30,o.oPosZ)
local hW=e.case and 0.6 or 2
if type(floor)=="number"and o.oPosY<floor+hW then
o.oPosY=floor+hW
e.vy=e.vy<-4 and-e.vy*0.3 or 0
e.vx,e.vz=e.vx*0.5,e.vz*0.5
if e.case and e.vy<2.5 then
e.vx,e.vy,e.vz,e.landed=0,0,0,true
end
end
if e.case then G.case_turn(e,o)end
elseif e.case and not e.landed then
G.case_turn(e,o)
end
end
end
function G.fx_forget()
for at=#fx,1,-1 do fx[at]=nil end
S.roundLightStale=true
if OF.util~=nil and type(OF.util.le_new_room)=="function"then OF.util.le_new_room()end
end
G.SAME_AREA_WARP=WARP_TYPE_SAME_AREA or 3
function G.fx_warp(fB)
if fB==G.SAME_AREA_WARP then return false end
G.fx_forget()
return true
end
hook_event(HOOK_UPDATE,function()G.fx_frame()end)
hook_event(HOOK_ON_LEVEL_INIT,function()G.fx_forget()end)
hook_event(HOOK_ON_WARP,function(fC)G.fx_warp(fC)end)
end
do
local T={own={},pics={},stuck={},models={}}
G.FLY=T
G.FLY_MODELS={bolt="of_wpn_bolt_geo",shell="of_wpn_gshell_geo"}
G.FLY_SCALE={bolt=0.155,shell=0.15}
G.FLY_MOST=24
G.FLY_CONVERGE=8
G.FLY_STUCK=45
G.SELF_SPLASH=0.3
local function eQ(kind)
local id=T.models[kind]
if id==nil then
id=false
local geo=G.FLY_MODELS[kind or""]
local got=geo~=nil and OF.util.optional("smlua_model_util_get_id",nil,geo)or nil
if type(got)=="number"and got~=E_MODEL_ERROR_MODEL then id=got end
T.models[kind]=id
end
return id or nil
end
local function count()
return#T.own+#T.pics+#T.stuck
end
local function cm(kind,x,y,z)
local id=eQ(kind)
if id==nil or count()>=G.FLY_MOST then return nil end
if OF.slots==nil or type(OF.slots.spawn_non_sync)~="function"then return nil end
local k=G.FLY_SCALE[kind]or 0.15
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,id,x,y,z,function(b)
OF.util.optional("obj_scale",nil,b,k)
end)
return G.fx_track~=nil and G.fx_track(o,id)or o
end
local function b_(o)
return o~=nil and OF.util.alive(o)and OF.util.optional("obj_has_behavior_id",0,o,id_bhvStaticObject)~=0
end
local function aM(o)
if b_(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
local function put(o,x,y,z,kX,pv,kY)
if not b_(o)then return end
local h=math.sqrt(kX*kX+kY*kY)
local yaw=math.floor(math.atan(kX,kY)*0x8000/math.pi)
local f8=math.floor(-math.atan(pv,math.max(h,0.001))*0x8000/math.pi)
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw,o.oFaceAnglePitch,o.oFaceAngleRoll=yaw,f8,0
local g=o.header~=nil and o.header.gfx or nil
if g~=nil and g.pos~=nil then
g.pos.x,g.pos.y,g.pos.z=x,y,z
if g.angle~=nil then g.angle.x,g.angle.y,g.angle.z=f8,yaw,0 end
end
end
local function cY(x,y,z,dx,dy,dz)
local r=G.ray_wall(x,y,z,dx,dy,dz)
if r~=nil and r.surface~=nil and r.hitPos~=nil then return r.hitPos.x,r.hitPos.y,r.hitPos.z end
return nil
end
function G.flies(w)
local key=G.ORDER[tonumber(w)or 0]
local eR=key~=nil and W[key]or nil
return eR~=nil and eR.projectile~=nil
end
function G.fly_path(key,x,y,z,ng,i9,nh)
local p=W[key].projectile
for i=1,p.life do
local ni,pA,pB=cY(x,y,z,ng,i9,nh)
if ni~=nil then return ni,pA,pB,i end
x,y,z=x+ng,y+i9,z+nh
i9=i9-p.drop
end
return x,y,z,p.life
end
function G.launch(m,key,ja,jb,jc,dx,dy,dz)
local w=W[key or""]
local p=w~=nil and w.projectile or nil
if p==nil then return nil end
local kZ,k_,k0=dx*p.speed,dy*p.speed,dz*p.speed
local pC,pD,pE=G.fly_path(key,ja,jb,jc,kZ,k_,k0)
local cZ,c_,c0=ja+dx*30,jb-14,jc+dz*30
local nj=OF.util.asks(OF.shooter,"fps_on")and OF.shooter.fps_on()
local eS=false
if nj and OF.util.asks(OF.shooter,"fps_tip_world")then
local nl,pF,pG=OF.shooter.fps_tip_world()
if type(nl)=="number"then cZ,c_,c0,eS=nl,pF,pG,true end
end
if not nj and not eS and m~=nil and OF.util.asks(OF.shooter,"muzzle_tip")then
local nm,pH,pI=OF.shooter.muzzle_tip(m)
if type(nm)=="number"then cZ,c_,c0=nm,pH,pI end
end
local o=cm(p.model,cZ,c_,c0)
T.own[#T.own+1]={key=key,x=ja,y=jb,z=jc,vx=kZ,vy=k_,vz=k0,age=0,
went=0,o=o,ox=cZ-ja,oy=c_-jb,oz=c0-jc}
put(o,cZ,c_,c0,kZ,k_,k0)
return pC,pD,pE
end
function G.boom_picture(x,y,z)
local c1=nil
if OF.slots~=nil and type(OF.slots.spawn_non_sync)=="function"and type(E_MODEL_EXPLOSION)=="number"then
for i=0,1 do
local o=OF.slots.spawn_non_sync(id_bhvStaticObject,E_MODEL_EXPLOSION,x,y+30+i*40,z,
function(b)OF.util.optional("obj_scale",nil,b,1.6-i*0.5)end)
if o~=nil then T.stuck[#T.stuck+1]={o=o,left=9+i*3}end
if G.fx_track~=nil then G.fx_track(o,E_MODEL_EXPLOSION)end
c1=c1 or o
end
end
local jY=c1~=nil and c1.header~=nil and c1.header.gfx or nil
local at=jY~=nil and jY.cameraToObject or gGlobalSoundSource
OF.util.optional("play_sound",nil,SOUND_GENERAL2_BOBOMB_EXPLOSION,at)
OF.util.optional("set_camera_shake_from_point",nil,SHAKE_POS_MEDIUM or 2,x,y,z)
return true
end
function G.burst(key,x,y,z)
local w=W[key or""]
if w==nil or w.splash==nil then return 0 end
local r,n=w.splash,0
local hX=G.INDEX[key]
local kit=N()
if kit~=nil and type(kit.arms_targets)=="function"then
local ok,list=pcall(kit.arms_targets)
if ok and type(list)=="table"then
local k=1
if type(kit.arms_actor_scale)=="function"then
local good,got=pcall(kit.arms_actor_scale,key,nil)
if good and type(got)=="number"then k=got end
end
S.actorHits=S.actorHits or{}
for _,t in ipairs(list)do
local dx,dy,dz=t.x-x,t.y+(t.tall or 160)*0.5-y,t.z-z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d<=r then
local a=S.actorHits[t.id]
if a==nil then
a={d=0,z="blast",w=hX,n=0}
S.actorHits[t.id]=a
end
a.d,a.n=a.d+(w.splashZk or 0)*(1-0.6*d/r)*k,a.n+1
n=n+1
end
end
end
end
local ca={}
for _,entry in ipairs(OF.util.connected_players())do
local fD=entry.localIndex
local o=gMarioStates[fD]
if o~=nil and o.pos~=nil then
local dx,dy,dz=o.pos.x-x,o.pos.y+80-y,o.pos.z-z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)
if d<=r then
if fD==0 then
local hY=G.grenade_damage(d,r)*(kit~=nil and G.SELF_SPLASH or 1)
if hY>=1 then G.hurt_self(math.floor(hY+0.5),OF.lang.t("Your own shell"))end
elseif not(kit~=nil and kit.armsNoPlayers==true)and G.target_ok(o,fD)then
ca[#ca+1]=entry
end
end
end
end
n=n+G.blast(x,y,z,ca,r)
return n
end
function G.terrain_impact(x,y,z,kind,eT,dx,dy,dz,power)
if kind==nil or type(x)~="number"then return false end
if OF.util.asks(OF.panes,"impact")then pcall(OF.panes.impact,x,y,z,kind,eT)end
if not OF.util.asks(OF.terrain,"on_impact")then return false end
local ok,done=pcall(OF.terrain.on_impact,x,y,z,{kind=kind,r=eT,dx=dx,dy=dy,dz=dz,
power=power})
return ok and done==true
end
function G.terrain_power(w)
if type(w)~="table"then return 1 end
local near=tonumber(w.near)or 30
return math.max(0.25,math.min(8,near/30*(tonumber(w.pellets)or 1)))
end
function G.hitscan_impact(jd,je,jf,hZ,h_,h0,d7,power)
if OF.util.asks(OF.panes,"shot")then
local nn=OF.util.asks(OF.cheats,"shot_reaches")and OF.cheats.shot_reaches(jd,je,jf,hZ,h_,h0,nil)
or d7
pcall(OF.panes.shot,jd,je,jf,hZ,h_,h0,math.min(tonumber(nn)or 0,d7 or math.huge)+10)
end
if not OF.util.asks(OF.terrain,"on_impact")or not OF.util.asks(OF.cheats,"shot_reaches")then return false end
if OF.util.asks(OF.terrain,"destructible")and not OF.terrain.destructible()then return false end
local got=OF.cheats.shot_reaches(jd,je,jf,hZ,h_,h0,nil)
if type(got)~="number"or got>=(d7 or math.huge)-2 then return false end
return G.terrain_impact(jd+hZ*got,je+h_*got,jf+h0*got,"bullet",nil,hZ,h_,h0,power)
end
local function h1(f,x,y,z,f9,jg,nq,off)
local w=W[f.key]
if f9~=nil then
a3(f9,f.went+(jg or 0),nq,off,w,G.INDEX[f.key],nil)
end
G.terrain_impact(x,y,z,w.splash~=nil and"splash"or(f9==nil and"bullet"or nil),w.splash,
f.vx,f.vy,f.vz,w.splash==nil and G.terrain_power(w)or nil)
if w.splash~=nil then
G.burst(f.key,x,y,z)
G.boom_picture(x,y,z)
aM(f.o)
elseif f9==nil and b_(f.o)then
put(f.o,x,y,z,f.vx,f.vy,f.vz)
T.stuck[#T.stuck+1]={o=f.o,left=G.FLY_STUCK}
G.fx_impact(x,y,z)
else
aM(f.o)
end
G.flush_hits()
end
local function fE()
for i=#T.own,1,-1 do
local f=T.own[i]
local w=W[f.key]
local p=w.projectile
f.age=f.age+1
local eU=math.sqrt(f.vx*f.vx+f.vy*f.vy+f.vz*f.vz)
local nr,ns,nt=f.vx/eU,f.vy/eU,f.vz/eU
local jZ,cy,nu,off=G.trace(f.x,f.y,f.z,nr,ns,nt,eU,(w.assist or 20)*0.5)
local nv,pJ,pK=cY(f.x,f.y,f.z,f.vx,f.vy,f.vz)
if jZ~=nil then
table.remove(T.own,i)
h1(f,f.x+nr*cy,f.y+ns*cy,f.z+nt*cy,jZ,cy,nu,off)
elseif nv~=nil or f.age>=p.life then
table.remove(T.own,i)
h1(f,nv or f.x,pJ or f.y,pK or f.z,nil)
else
f.x,f.y,f.z=f.x+f.vx,f.y+f.vy,f.z+f.vz
f.vy=f.vy-p.drop
f.went=f.went+eU
local k=math.max(0,1-f.age/G.FLY_CONVERGE)
put(f.o,f.x+f.ox*k,f.y+f.oy*k,f.z+f.oz*k,f.vx,f.vy,f.vz)
end
end
end
function G.fly_picture(dr,w,jh,ji,jj,pL,by,pM)
local key=G.ORDER[tonumber(w)or 0]
local c2=key~=nil and W[key]or nil
if c2==nil or c2.projectile==nil then return false end
local p=c2.projectile
local dx,dy,dz=pL-jh,by-ji,pM-jj
local h2=math.sqrt(dx*dx+dy*dy+dz*dz)
if not(h2>1 and h2<=20000)then return false end
local frames=math.max(2,math.floor(h2/p.speed+0.5))
local nx=dy/frames+0.5*p.drop*frames
local o=cm(p.model,jh,ji,jj)
T.pics[#T.pics+1]={key=key,x=jh,y=ji,z=jj,vx=dx/frames,vy=nx,vz=dz/frames,
left=frames,o=o,gi=dr}
put(o,jh,ji,jj,dx,nx,dz)
return true
end
local function dt(x,y,z,jk,pN,jl)
local kit=N()
if kit==nil or type(kit.arms_targets)~="function"then return false end
local ok,list=pcall(kit.arms_targets)
if not ok or type(list)~="table"then return false end
for _,t in ipairs(list)do
local ny,nz=t.x-x,t.z-z
local h3=jk*jk+jl*jl
local s=h3>0 and math.max(0,math.min(1,(ny*jk+nz*jl)/h3))or 0
local nA,nB=ny-jk*s,nz-jl*s
local yy=y+pN*s-t.y
if nA*nA+nB*nB<=(t.radius or 37)^2 and yy>=-10 and yy<=(t.tall or 160)+10 then
return true
end
end
return false
end
local function eV()
for i=#T.pics,1,-1 do
local f=T.pics[i]
local p=W[f.key].projectile
local c3=dt(f.x,f.y,f.z,f.vx,f.vy,f.vz)
f.left=f.left-1
if c3 or f.left<=0 then
table.remove(T.pics,i)
local x,y,z=f.x,f.y,f.z
if not c3 then x,y,z=x+f.vx,y+f.vy,z+f.vz end
if W[f.key].splash~=nil then
G.boom_picture(x,y,z)
aM(f.o)
elseif not c3 and b_(f.o)then
put(f.o,x,y,z,f.vx,f.vy,f.vz)
T.stuck[#T.stuck+1]={o=f.o,left=G.FLY_STUCK}
else
aM(f.o)
end
else
f.x,f.y,f.z=f.x+f.vx,f.y+f.vy,f.z+f.vz
f.vy=f.vy-p.drop
put(f.o,f.x,f.y,f.z,f.vx,f.vy,f.vz)
end
end
end
function G.fly_frame()
if#T.own>0 then fE()end
if#T.pics>0 then eV()end
for i=#T.stuck,1,-1 do
local s=T.stuck[i]
s.left=s.left-1
if s.left<=0 or not b_(s.o)then
aM(s.o)
table.remove(T.stuck,i)
end
end
end
function G.fly_forget()
T.own,T.pics,T.stuck={},{},{}
end
function G.fly_warp(fF)
if fF==G.SAME_AREA_WARP then return false end
G.fly_forget()
return true
end
hook_event(HOOK_UPDATE,function()G.fly_frame()end)
hook_event(HOOK_ON_LEVEL_INIT,function()G.fly_forget()end)
hook_event(HOOK_ON_WARP,function(fG)G.fly_warp(fG)end)
end
function G.headshot_sound()
OF.util.optional("play_sound",nil,SOUND_GENERAL_COLLECT_1UP,gGlobalSoundSource)
return true
end
do
local ad={raw=0,was=0,edge=0,stamp=-1,fire=false,crouch=false,
prone=false,zAt=nil,zLong=false,mouse=0,mouseWas=0}
G.pad=ad
G.FIRE_BUTTON=R_TRIG or 0x0010
G.AIM_PAD=L_TRIG or 0x0020
G.FLASH_BUTTON=B_BUTTON or 0x4000
G.CROUCH_BUTTON=Z_TRIG or 0x2000
G.PRONE_HOLD=10
local nC=type(L_MOUSE_BUTTON)=="number"and L_MOUSE_BUTTON or 1
local j_=type(R_MOUSE_BUTTON)=="number"and R_MOUSE_BUTTON or 4
local function has(v,b)return(v or 0)&b~=0 end
function G.stowed()
return OF.util.asks(OF.spawner,"gun_ride")and OF.spawner.gun_ride(0)==true
end
function G.gun_up(m)
m=m or gMarioStates[0]
if m==nil or m.controller==nil then return false end
if OF.util.menu_has_screen()then return false end
if OF.util.asks(OF.input,"blocked")and OF.input.blocked()then return false end
if not OF.util.asks(OF.shooter,"weapon_of")then return false end
local ok,shape=pcall(OF.shooter.weapon_of,0)
return ok and shape~=nil
end
function G.gun_moves()
local modes=OF.gamemodes
local j0=modes~=nil and modes.is_running()and R()and modes.current()or nil
return j0==nil or j0.gunMoves~=false
end
function G.gun_round(m)
local modes=OF.gamemodes
if modes==nil or modes.state()~=modes.ACTIVE then return false end
if OF.groups.plays(0)==false then return false end
return G.gun_up(m)
end
local function cz()
local now=J()
return ad.stamp==now or ad.stamp==now-1
end
function G.pad_fresh()
return cz()
end
function G.pad_held(button)
local m=gMarioStates[0]
local now=m~=nil and m.controller~=nil and has(m.controller.buttonDown,button)
return now or(cz()and has(ad.raw,button))
end
function G.pad_edge(button)
if not cz()then
local m=gMarioStates[0]
return m~=nil and m.controller~=nil and has(m.controller.buttonPressed,button)
end
return has(ad.edge,button)
end
function G.fire_held()
if cz()and ad.fire==true then return true end
local m=gMarioStates[0]
if m==nil or m.controller==nil then return false end
if has(m.controller.buttonDown,G.FIRE_BUTTON)then return true end
return G.pair_up()and has(m.controller.buttonDown,G.AIM_PAD)
end
local ae=nil
if type(allocate_mario_action)=="function"then
local ok,id=pcall(allocate_mario_action,(ACT_GROUP_MOVING or 0x040)
|(ACT_FLAG_MOVING or 0x400)|(ACT_FLAG_SHORT_HITBOX or 0x8000)
|(ACT_FLAG_ALLOW_FIRST_PERSON or 0x4000000))
if ok then ae=id end
end
G.ACT_PRONE=ae
G.PRONE_SPEED,G.PRONE_TURN,G.PRONE_TALL=7,0x500,48
local function bP()
if not OF.util.asks(OF.util,"view_axis")then return nil end
local pO,_,_,dx,_,dz=OF.util.view_axis()
if pO==nil or(dx==0 and dz==0)then return nil end
return math.floor(math.atan(dx,dz)*0x8000/math.pi)
end
G.view_yaw=bP
local function c4(v)return((math.floor(v)+0x8000)&0xFFFF)-0x8000 end
local function eW(m)
if m.playerIndex==0 and not ad.prone then
return set_mario_action(m,ACT_CROUCHING or 0x0C008220,0)
end
if m.input~=nil and has(m.input,INPUT_OFF_FLOOR or 0x0040)then
return set_mario_action(m,ACT_FREEFALL or 0x0100088C,0)
end
set_mario_animation(m,MARIO_ANIM_DIVE or 0x5E)
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx.animInfo~=nil then
local c5=o.header.gfx.animInfo
local h4=0
if c5.curAnim~=nil and type(c5.curAnim.loopEnd)=="number"then h4=c5.curAnim.loopEnd-1 end
c5.animFrame=math.max(0,h4)
c5.animAccel=0
end
local yaw=m.playerIndex==0 and bP()or nil
if yaw~=nil then
local d=c4(yaw-m.faceAngle.y)
if d>G.PRONE_TURN then d=G.PRONE_TURN elseif d<-G.PRONE_TURN then d=-G.PRONE_TURN end
m.faceAngle.y=c4(m.faceAngle.y+d)
end
local nD=math.min(1,(m.intendedMag or 0)/32)
local speed=G.PRONE_SPEED*nD
local dir=m.intendedYaw or m.faceAngle.y
m.forwardVel=speed
m.vel.x,m.vel.z=speed*sins(dir),speed*coss(dir)
if m.playerIndex==0 and(ad.slide or 0)>1 then
local h5=ad.slideYaw or m.faceAngle.y
m.vel.x,m.vel.z=m.vel.x+ad.slide*sins(h5),m.vel.z+ad.slide*coss(h5)
ad.slide=ad.slide*G.PRONE_SLIDE_KEEP
end
m.slideVelX,m.slideVelZ=m.vel.x,m.vel.z
local step=perform_ground_step(m)
if step==(GROUND_STEP_LEFT_GROUND or 0)then
return set_mario_action(m,ACT_FREEFALL or 0x0100088C,0)
end
if o~=nil then o.header.gfx.angle.y=m.faceAngle.y end
return 0
end
if ae~=nil and type(hook_mario_action)=="function"then
pcall(hook_mario_action,ae,{every_frame=eW})
end
G.PRONE_SLIDE_KEEP=0.82
function G.lie_down(m,jm,only)
if ae==nil or m==nil or m.playerIndex~=0 then return false end
ad.prone,ad.crouch,ad.zAt,ad.zLong=true,false,nil,false
ad.slide,ad.slideYaw=math.min(40,math.max(0,jm or 0)),m.faceAngle.y
if not only and m.action~=ae then set_mario_action(m,ae,0)end
return true
end
function G.prone_frame(m)
if ae==nil or m==nil or m.action~=ae or m.marioObj==nil then return false end
m.marioObj.hitboxHeight=G.PRONE_TALL
return true
end
local function bt(m)
local g=OF.util.action_group(m.action)
return g==OF.util.action_group(ACT_GROUP_STATIONARY)or g==OF.util.action_group(ACT_GROUP_MOVING)
end
local function bF(m,pad,live)
local Z=G.CROUCH_BUTTON
if not live then
ad.crouch,ad.zAt,ad.zLong=false,nil,false
if ad.prone then
ad.prone=false
if ae~=nil and m.action==ae then set_mario_action(m,ACT_CROUCHING,0)end
end
return
end
if ad.prone and m.action~=ae then ad.prone=false end
local now=J()
local fH,ground=has(ad.raw,Z),bt(m)or m.action==ae
if has(ad.edge,Z)and ground and ad.prone~=true and OF.util.asks(OF.shootmove,"try_dive")
and OF.shootmove.try_dive(m)then
if OF.util.asks(OF.input,"take")then OF.input.take(m,Z)end
return
end
if has(ad.edge,Z)and ground then ad.zAt,ad.zLong=now,false end
if ad.zAt~=nil and fH and not ad.zLong and now-ad.zAt>=G.PRONE_HOLD then
ad.zLong=true
if ad.prone then
ad.prone,ad.crouch=false,false
elseif ae~=nil and ground then
ad.prone,ad.crouch=true,false
set_mario_action(m,ae,0)
end
end
if ad.zAt~=nil and not fH then
if not ad.zLong then
if ad.prone then ad.prone,ad.crouch=false,true else ad.crouch=not ad.crouch end
end
ad.zAt,ad.zLong=nil,false
end
if(ad.crouch or ad.prone)and has(ad.edge,A_BUTTON or 0x8000)and ground then
ad.crouch,ad.prone=false,false
if OF.util.asks(OF.input,"take")then OF.input.take(m,A_BUTTON or 0x8000)end
end
if ad.crouch and not fH and bt(m)then
pad.buttonDown=(pad.buttonDown or 0)|Z
end
if ad.prone and OF.util.asks(OF.input,"take")then OF.input.take(m,Z)end
end
G.work_stance=bF
function G.read_pad(m)
local pad=m.controller
if pad==nil then return end
local raw=pad.buttonDown or 0
local bz=OF.util.optional("djui_hud_get_mouse_buttons_down",0)or 0
if type(bz)~="number"then bz=0 end
ad.was,ad.raw=ad.raw,raw
ad.edge=raw&~ad.was
ad.mouseWas,ad.mouse=ad.mouse,bz
ad.stamp=J()
local up=G.gun_up(m)
local aQ,fI=up and has(bz,nC),up and has(bz,j_)
ad.fire=up and(has(raw,G.FIRE_BUTTON)or aQ)
ad.pair=up and G.pair_up()
ad.fireR=ad.pair and(has(raw,G.FIRE_BUTTON)or has(bz,j_))or false
ad.fireL=ad.pair and(has(raw,G.AIM_PAD)or aQ)or false
if ad.pair then ad.fire=ad.fireR or ad.fireL end
if aQ then ad.raw,ad.edge=ad.raw&~G.FLASH_BUTTON,ad.edge&~G.FLASH_BUTTON end
if up then
local take=OF.util.asks(OF.input,"take")
if take then OF.input.take(m,G.FIRE_BUTTON)end
if aQ and take then OF.input.take(m,B_BUTTON or 0x4000)end
if fI then
if take then OF.input.take(m,A_BUTTON or 0x8000)end
if not ad.pair then
pad.buttonDown=(pad.buttonDown or 0)|G.AIM_PAD
ad.raw=ad.raw|G.AIM_PAD
end
end
if ad.pair and take then OF.input.take(m,G.AIM_PAD)end
end
local live=up and G.gun_round(m)
local moves=live and G.gun_moves()
bF(m,pad,moves)
if live then G.face_the_view(m)end
if moves and OF.util.asks(OF.input,"take")then
local eX=OF.gamemodes.current()
if eX==nil or eX.padKeepsX~=true then OF.input.take(m,X_BUTTON or 0x0040)end
local gK=eX~=nil and type(eX.b_claimed)=="function"and eX.b_claimed()==true
if not gK and OF.util.asks(OF.shooter,"flash_live")and OF.shooter.flash_live()then
OF.input.take(m,B_BUTTON or 0x4000)
end
end
if moves and bt(m)and(m.forwardVel or 0)>G.TOP_SPEED then
m.forwardVel=G.TOP_SPEED
end
end
G.TOP_SPEED=48
G.FACE_TURN=0x1C00
G.SIDE_FROM,G.SIDE_SPEED=0x2AAA,27
G.BACK_FROM,G.BACK_SPEED=0x4E38,22
local ga={}
for _,name in ipairs({"ACT_IDLE","ACT_PANTING","ACT_CROUCHING","ACT_START_CROUCHING",
"ACT_STOP_CROUCHING","ACT_STANDING_AGAINST_WALL","ACT_JUMP_LAND_STOP",
"ACT_FREEFALL_LAND_STOP","ACT_BRAKING_STOP","ACT_COUGHING"})do
if type(_G[name])=="number"then ga[_G[name]]=true end
end
function G.face_the_view(m)
local yaw=bP()
if yaw==nil then return false end
if ga[m.action]and(m.intendedMag or 0)<2 then
local d=c4(yaw-m.faceAngle.y)
if d>G.FACE_TURN then d=G.FACE_TURN elseif d<-G.FACE_TURN then d=-G.FACE_TURN end
m.faceAngle.y=c4(m.faceAngle.y+d)
return true
end
if(m.action==ACT_WALKING or m.action==ACT_CRAWLING)and(m.intendedMag or 0)>2 then
local k1=math.abs(c4(m.intendedYaw-m.faceAngle.y))
if k1>0x4000 and m.action==ACT_WALKING then m.forwardVel=(m.forwardVel or 0)*0.5 end
m.faceAngle.y=c4(m.intendedYaw)
local away=math.abs(c4(m.intendedYaw-yaw))
local top=away>G.BACK_FROM and G.BACK_SPEED or(away>G.SIDE_FROM and G.SIDE_SPEED or nil)
if top~=nil and m.action==ACT_WALKING and(m.forwardVel or 0)>top then m.forwardVel=top end
return true
end
return false
end
end
local b0={}
function G.own_dpad(name,fn)
if type(name)~="string"then return false end
b0[name]=type(fn)=="function"and fn or nil
return true
end
function G.dpad_owned()
for _,fn in pairs(b0)do
local ok,yes=pcall(fn)
if ok and yes==true then return true end
end
return false
end
function G.dpad_raw()
local p8=G.pad
if p8==nil or not G.pad_fresh()then return 0 end
return(p8.raw or 0)&((U_JPAD or 0x0800)|(D_JPAD or 0x0400))
end
local function c6(m)
if m==nil or m.playerIndex~=0 then return end
G.read_pad(m)
bY(m)
local owned=G.dpad_owned()
local ud=(U_JPAD or 0x0800)|(D_JPAD or 0x0400)
local cb=S.dpadCarry==true and G.dpad_raw()~=0
S.dpadCarry=owned or cb
if G.live()and not S.pick.open and not owned and not cb and not G.stowed()then
G.work_buttons(m)
end
if(owned or cb)and m.controller~=nil then
m.controller.buttonDown=(m.controller.buttonDown or 0)&~ud
end
end
function G.move_of(key)
local w=W[key or""]
return w~=nil and w.move or 1
end
function G.run_share()
local c=bj()
local _,h6=G.weapon()
return math.min(c~=nil and c.move or 1,G.move_of(h6~=nil and h6.key or nil))
*G.kit_scale("run_scale")
end
local function du(m)
local share=G.run_share()
if share>=1 then return end
if m.action~=ACT_WALKING then return end
local top=32
if OF.util.asks(OF.shooter,"sprinting")and OF.shooter.sprinting()then top=48 end
top=top*share
if(m.forwardVel or 0)>top then m.forwardVel=top end
end
G.STAND_UP_FRAMES=20
function G.stand_up_watch(m)
if S.hp>0 or S.respawnPending or m==nil then S.upFor=0 return false end
local kit=N()
if kit~=nil and type(kit.arms_down)=="function"then S.upFor=0 return false end
if OF.util.asks(OF.gamemodes,"is_out")and OF.gamemodes.is_out(0)then S.upFor=0 return false end
local jn=OF.util.asks(OF.shooter,"dying")and OF.shooter.dying(m)
local cut=OF.util.action_group(m.action)==OF.util.action_group(ACT_GROUP_CUTSCENE)
if jn or cut or not OF.util.can_play(0)then S.upFor=0 return false end
S.upFor=(S.upFor or 0)+1
if S.upFor<G.STAND_UP_FRAMES then return false end
S.upFor=0
if S.nextCls~=nil then S.cls,S.nextCls=S.nextCls,nil end
G.arm()
S.spawnAt=aa()
return true
end
function G.update()
local m=gMarioStates[0]
if m==nil then return end
local now=J()
if m.pos~=nil then bX(m)end
if#S.heard>0 then dS(now)end
if#S.layers>0 then dl(now)end
if not G.on()then
if S.pick.open then S.pick.open=false end
if G.pick_view_held()then G.pick_hold_view(false)end
S.round=nil
if S.hudSaid~=nil and S.hudSaid~=""then G.publish_hud(now)end
return
end
local free=G.free_gun()
if free~=nil then
S.round,S.pickAtGo=nil,false
S.pick.open=false
else
dp()
end
if S.pickAtGo and OF.gamemodes.state()==OF.gamemodes.ACTIVE and G.live()then
S.pickAtGo=false
G.open_picker(false)
end
if S.pick.open and not S.pick.forNext and now-(S.pick.at or 0)>=bi then
G.close_picker(true)
end
if not S.pick.open and G.pick_view_held()then G.pick_hold_view(false)end
if not G.live()then return end
if S.slots==nil then G.arm()end
if free~=nil then
if S.slots[1]==nil or S.slots[1].key~=free or S.slots[2]~=nil then G.arm()end
S.slot=1
S.slots[1].spare=W[free].spare
end
if S.respawnPending then
local group=OF.util.action_group(m.action)
if group~=OF.util.action_group(ACT_GROUP_CUTSCENE)then
S.respawnPending=false
if S.nextCls~=nil then S.cls,S.nextCls=S.nextCls,nil end
G.arm()
S.spawnAt=aa()
end
end
G.stand_up_watch(m)
local gL=N()~=nil and N().armsNoRegen==true
if not gL and S.hp<G.HEALTH and S.hp>0 and now-S.hurtAt>=G.REGEN_AFTER then
S.hp=math.min(G.HEALTH,S.hp+G.REGEN_PER_FRAME)
end
S.shownHp=S.shownHp+(S.hp-S.shownHp)*0.25
local d8=S.slots~=nil and S.slots[S.slot]or nil
if S.hip==false then
if S.aimAt==nil or S.aimKey~=(d8 and d8.key)then S.aimAt=now end
else
S.aimAt=nil
end
S.aimKey=d8 and d8.key or nil
local w=G.weapon()
if w~=nil and not S.heldB then
S.bloom=math.max(0,S.bloom-w.settle)
S.climb=math.max(0,S.climb-w.settle*1.5)
if S.bloom<=0 and S.climb<=0 then S.burst=0 end
elseif w~=nil then
S.climb=math.max(0,S.climb-w.settle*0.35)
end
dm(now)
du(m)
G.publish_hud(now)
end
G.HUD_EVERY=4
G.HUD_KEY="ofArmsHud"
function G.publish_hud(now)
local w,d9=G.weapon()
local text=""
if w~=nil and G.live()and G.free_gun()==nil then
local k2=w.akimbo and select(2,G.pair_mags(w,d9))or 0
text=string.format("%.0f %.0f %.0f %.0f",math.floor(S.hp+0.5),d9.mag+k2,d9.spare,
G.INDEX[d9.key]or 0)
end
if text==S.hudSaid then return false end
if text~=""and S.hudAt~=nil and now-S.hudAt<G.HUD_EVERY then return false end
S.hudSaid,S.hudAt=text,now
OF.util.publish_row(0,"ofArmsHud",text)
return true
end
function G.hud_of(k3)
local row=gPlayerSyncTable~=nil and gPlayerSyncTable[k3]or nil
local text=row~=nil and row[G.HUD_KEY]or nil
if type(text)~="string"or text==""then return nil end
local nE,nF,jo,gun=string.match(text,"^(%d+) (%d+) (%d+) (%d+)$")
if nE==nil then return nil end
return tonumber(nE),tonumber(nF),tonumber(jo),G.ORDER[tonumber(gun)]
end
function G.watched_seat()
local sp=OF.spectate
if sp==nil or type(sp.is_active)~="function"or not sp.is_active()then return nil end
if sp.target==nil then return nil end
local k4=OF.util.local_from_global(sp.target)
if k4==nil or k4==0 then return nil end
return k4
end
local bb={}
for _,name in ipairs({"HUD_DISPLAY_FLAG_CAMERA_AND_POWER","HUD_DISPLAY_FLAG_POWER"})do
if type(_G[name])=="number"then bb[#bb+1]=_G[name]end
end
local cn=false
function G.hold_power_meter(want)
if want==cn then return false end
cn=want
if OF.util.asks(OF.util,"hud_hide")then
for _,bit in ipairs(bb)do OF.util.hud_hide(bit,"armsWatch",want)end
end
return true
end
function G.draw_watched(pP,nG)
local k5=G.watched_seat()
local h7,j1,gb,gun=nil,nil,nil,nil
if k5~=nil and G.on()then h7,j1,gb,gun=G.hud_of(k5)end
G.hold_power_meter(h7~=nil)
if h7==nil then return false end
local hud=OF.hud
if hud==nil then return false end
local w=W[gun or""]
local nH=gNetworkPlayers[k5]
local name=nH~=nil and OF.util.name_safe(tostring(nH.name or""))or""
local C=G.CLUSTER
local pw=300
local _,_,ea=hud.cap("body",1,"Ag")
local _,_,h8=hud.cap("heading",1,"0")
local ph=C.pad+ea+C.gap+h8+C.pad
local bottom=nG-hud.MARGIN
if OF.util.asks(OF.util,"camera_icon_top")then bottom=math.min(bottom,OF.util.camera_icon_top(nG))end
local x,y=pP-hud.MARGIN-pw,bottom-ph
hud.plate(x,y,pw,ph,{alpha=1,strip="accent",right=true})
local nI=y+C.pad+ea/2
local jp=y+C.pad+ea+C.gap+h8/2
local h9=0
if w~=nil then
local gun=hud.fit(OF.lang.t(w.name),"body",120)
h9=hud.ink_width(gun,"body")+10
hud.text_mid(gun,x+pw-C.pad-4,nI,"body","accent",230,"right")
end
hud.text_mid(hud.fit(OF.lang.fill("Watching @",name),"body",pw-C.pad*2-h9),x+C.pad,nI,"body",
"ink2",230,"left")
local share=O(h7/G.HEALTH,0,1)
local k6=share>0.5 and"good"or(share>0.25 and"warn"or"bad")
local ia=tostring(h7)
hud.rect(x+C.pad,jp-5,130,10,"shade",210)
hud.rect(x+C.pad,jp-5,130*share,10,k6,240)
hud.digits_mid(ia,x+C.pad+140,jp,"heading","ink",255,"left")
if w~=nil then
hud.text_mid(string.format("%.0f / %.0f",j1,gb),x+pw-C.pad-4,jp,"heading","ink",255,"right")
end
return true
end
local function bQ()
if type(djui_hud_set_resolution)=="function"then djui_hud_set_resolution(RESOLUTION_DJUI)end
local pQ=djui_hud_get_screen_width and djui_hud_get_screen_width()or 1280
local pR=djui_hud_get_screen_height and djui_hud_get_screen_height()or 720
G.draw_watched(pQ,pR)
end
hook_event(HOOK_UPDATE,function()G.update()end)
hook_event(HOOK_BEFORE_MARIO_UPDATE,c6,OF.LOCAL_MARIO)
hook_event(HOOK_MARIO_UPDATE,function(m)
G.prone_frame(m)
G.chill_frame(m)
G.tired_frame(m)
end)
hook_event(HOOK_ON_DEATH,function(m)
if m==nil or m.playerIndex~=0 then return end
if not G.on()then return end
S.respawnPending=true
S.hp=0
end)
function G.pause_rows()
if not G.live()or G.loadout()~="classes"then return{}end
return{{name="Change class",act="mode",run=function()
G.open_picker(true)
return true
end}}
end
local function H()return OF.hud end
function G.body_down()
local m=gMarioStates[0]
if m==nil then return true end
local kit=N()
if kit~=nil and type(kit.arms_down)=="function"then return true end
if OF.util.asks(OF.shooter,"dying")then return OF.shooter.dying(m)==true end
return(m.health or 0x880)<0x100
end
local aI={150,0,0}
local eb={120,0,0}
function G.draw_blood(jq,ib,now)
local hud=H()
if S.hp<=0 and not G.body_down()then return false end
local ic=1-O(S.shownHp/G.HEALTH,0,1)
if ic<=0.01 then return false end
local k=(ic^1.5)*0.8
if S.shownHp<25 then k=k*(0.85+0.15*hud.pulse(now,24))end
local ec=9
local jr=ib*0.22
for i=1,ec do
local share=1-(i-1)/ec
local a=200*k*share*share
local t=jr/ec
local ap=(i-1)*t
hud.rect(ap,ap,jq-ap*2,t,aI,a)
hud.rect(ap,ib-ap-t,jq-ap*2,t,aI,a)
hud.rect(ap,ap+t,t,ib-(ap+t)*2,aI,a)
hud.rect(jq-ap-t,ap+t,t,ib-(ap+t)*2,aI,a)
end
hud.rect(0,0,jq,ib,eb,40*k)
return true
end
G.TIRED={at=30,every=110,close=14,hold=8,open=18,deepest=0.30}
function G.tired_hp(ie)
if ie==0 then
if not G.live()or G.free_gun()~=nil then return nil end
return S.hp
end
local modes=OF.gamemodes
local nJ=modes.state()
if nJ~=modes.ACTIVE and nJ~=modes.COUNTDOWN then return nil end
if G.free_gun()~=nil or not G.on()then return nil end
local pS=G.hud_of(ie)
return pS
end
function G.tired(k7)
local k8=G.tired_hp(k7)
return type(k8)=="number"and k8>0 and k8<=G.TIRED.at
end
function G.tired_frame(m)
if m==nil or m.marioBodyState==nil then return false end
if not G.tired(m.playerIndex or 0)then return false end
if OF.util.asks(OF.shooter,"dying")and OF.shooter.dying(m)then return false end
m.marioBodyState.eyeState=MARIO_EYES_HALF_CLOSED or 2
return true
end
function G.tired_lids(now)
local iD=G.TIRED
local ig=O(1-S.hp/iD.at,0,1)
local every=math.floor(iD.every-40*ig)
local t=now%every
local fJ=iD.deepest*(0.7+0.3*ig)
if t<iD.close then return fJ*H().ease.out_cubic(t/iD.close)end
t=t-iD.close
if t<iD.hold then return fJ end
t=t-iD.hold
if t<iD.open then return fJ*(1-H().ease.out_cubic(t/iD.open))end
return 0
end
local aR={6,4,4}
function G.draw_tired(js,jt,now,m)
if OF.util.optional("get_first_person_enabled",false)~=true then return false end
if not G.tired(0)or(OF.util.asks(OF.shooter,"dying")and OF.shooter.dying(m))then return false end
local share=G.tired_lids(now)
if share<=0.005 then return false end
local hud=H()
local eY=jt*0.5*share
hud.rect(0,0,js,eY,aR,245)
hud.rect(0,jt-eY,js,eY,aR,245)
local band=math.max(2,jt*0.012)
for i=1,4 do
local a=245*(1-i/5)
hud.rect(0,eY+(i-1)*band,js,band,aR,a)
hud.rect(0,jt-eY-i*band,js,band,aR,a)
end
return true
end
function G.draw_crosshair(pT,nK,m)
local hud=H()
local w,ih=G.weapon()
if w==nil then return false end
if OF.util.asks(OF.wpnanim,"ads_hides_cross")and OF.wpnanim.ads_hides_cross()then return false end
local ed,ee=pT/2,nK/2
local ju=nK*1.2
local bG=5+math.tan(math.rad(G.spread_now(w,m)))*ju
bG=O(bG,5,90)
local ef=S.reloadAt~=nil or ih.mag<=0 or J()<S.nextAt-0.01 and not w.auto
if w.akimbo then
local _,k9=G.pair_mags(w,ih)
ef=ef and(S.left.reloadAt~=nil or k9<=0)
end
local c=ef and"bad"or"ink"
local aS,U=9,2
if OF.util.asks(OF.camset,"mod_cross_style")then
local col,k=OF.camset.mod_cross_style()
if col~=nil and not ef then c=col end
aS,U=math.floor(aS*k+0.5),math.max(2,math.floor(U*k+0.5))
end
hud.rect(ed-bG-aS-1,ee-U/2-1,aS+2,U+2,"outline",140)
hud.rect(ed+bG-1,ee-U/2-1,aS+2,U+2,"outline",140)
hud.rect(ed-U/2-1,ee-bG-aS-1,U+2,aS+2,"outline",140)
hud.rect(ed-U/2-1,ee+bG-1,U+2,aS+2,"outline",140)
hud.rect(ed-bG-aS,ee-U/2,aS,U,c,230)
hud.rect(ed+bG,ee-U/2,aS,U,c,230)
hud.rect(ed-U/2,ee-bG-aS,U,aS,c,230)
hud.rect(ed-U/2,ee+bG,U,aS,c,230)
hud.rect(ed-1,ee-1,2,2,c,200)
return true
end
G.MARK_FRAMES={body=9,head=12,kill=18}
local eZ={{1,1},{1,-1},{-1,1},{-1,-1}}
function G.draw_hitmark(pU,pV,now)
local mark=S.mark
if mark==nil then return false end
local hud=H()
local ii=G.MARK_FRAMES[mark.kind]or 10
local gc=now-mark.at
if gc<0 or gc>=ii then return false end
local eg=1-gc/ii
local j2=1+0.35*(1-hud.ease.out_cubic(gc/5))
local c=mark.kind=="kill"and"bad"or(mark.kind=="head"and"target"or"ink")
local size=(mark.kind=="kill"and 12 or 9)*j2
local bA=7*j2
local jv,jw=pU/2,pV/2
for _,t in ipairs(eZ)do
local x1,nL=jv+t[1]*bA,jw+t[2]*bA
local x2,y2=jv+t[1]*(bA+size),jw+t[2]*(bA+size)
hud.line(x1+1,nL+1,x2+1,y2+1,3,"outline",160*eg)
hud.line(x1,nL,x2,y2,mark.kind=="kill"and 3 or 2,c,255*eg)
end
if mark.kind=="head"then
hud.diamond(jv,jw-bA-size-8,7,"outline",200*eg)
hud.diamond(jv,jw-bA-size-8,5,"target",255*eg)
end
return true
end
local b1=24
function G.direction_angle(pW,pX,pY,pZ)
local c7=gLakituState
if c7==nil or c7.pos==nil or c7.focus==nil then return nil end
local gM,gN=c7.focus.x-c7.pos.x,c7.focus.z-c7.pos.z
local la=math.sqrt(gM*gM+gN*gN)
if la<0.001 then return nil end
gM,gN=gM/la,gN/la
local p_,p0=-gN,gM
local nM,nN=pY-pW,pZ-pX
return math.atan(nM*p_+nN*p0,nM*gM+nN*gN)
end
function G.draw_directions(nO,nP,now,m)
local hud=H()
local drawn=0
for _,d in ipairs(S.dirs)do
local ij=now-d.at
if ij>=0 and ij<b1 then
local eh=G.direction_angle(m.pos.x,m.pos.z,d.x,d.z)
if eh~=nil then
local ik=1-ij/b1
local r=math.min(nO,nP)*0.13
local nQ,nR=nO/2,nP/2
local step=math.rad(6)
for i=-3,2 do
local nS,nT=eh+i*step,eh+(i+1)*step
local nU,nV=nQ+r*math.sin(nS),nR-r*math.cos(nS)
local nW,nX=nQ+r*math.sin(nT),nR-r*math.cos(nT)
hud.line(nU,nV,nW,nX,6,"outline",120*ik)
hud.line(nU,nV,nW,nX,4,"bad",230*ik)
end
drawn=drawn+1
end
end
end
return drawn
end
G.CLUSTER={pad=10,gap=6,bar=5,width=240}
local aE={strip="accent",right=true}
function G.draw_health(p1,p2,bottom,width)
local hud=H()
local C=G.CLUSTER
width=width or C.width
bottom=bottom or(p2-hud.MARGIN)
local _,_,jx=hud.cap("body",1,"Ag")
local _,_,lb=hud.cap("heading",1,"0")
local ei=math.max(jx,lb)
local h=C.pad+ei+C.gap+9+C.pad
local x=p1-hud.MARGIN-width
local y=bottom-h
hud.plate(x,y,width,h,aE)
if OF.util.asks(OF.util,"note_board")then OF.util.note_board(x,y,width,h)end
local share=O(S.shownHp/G.HEALTH,0,1)
local fK=share>0.6 and"good"or(share>0.3 and"warn"or"bad")
local j3=y+C.pad+ei/2
local e_=string.format("%.0f",math.ceil(S.shownHp-0.05))
local lc=hud.digits_width(e_,"heading")
hud.digits_mid(e_,x+width-C.pad-4,j3,"heading",fK,255,"right")
G.healthWord=OF.lang.t("Health")
hud.text_mid(hud.fit(G.healthWord,"body",width-C.pad*2-lc-12),x+C.pad,j3,"body","ink2",
235,"left")
local jy,by,jz,ld=x+C.pad,y+C.pad+ei+C.gap,width-C.pad*2-4,9
hud.rect(jy,by,jz,ld,"shade",220)
hud.rect(jy,by,jz*share,ld,fK,255)
hud.rect(jy,by,jz*share,1,hud.lighten(fK,0.5),220)
if S.hp<G.HEALTH and J()-S.hurtAt>=G.REGEN_AFTER then
hud.rect(jy+jz*share-2,by,2,ld,"ink",120+120*hud.pulse(J(),12))
end
return y
end
function G.draw_ammo(nY,nZ,now)
local hud=H()
local C=G.CLUSTER
local w,am=G.weapon()
if w==nil then return nil end
local width=C.width
local other=S.slots[S.slot==1 and 2 or 1]
if other~=nil and am~=nil and other.key==am.key then other=nil end
local il=0
if other~=nil and W[other.key]~=nil then
if type(hud.glyph_width)=="function"then
il=hud.glyph_width(G.bind_action("swap"),16)or 0
end
local need=hud.ink_width(OF.lang.t(w.name),"body")+hud.ink_width(OF.lang.t(W[other.key].name),"body")
+il+C.pad*2+6+hud.S.s4
if need>width then width=need end
end
if am.spare>0 and S.reloadAt==nil and am.mag<=math.max(1,math.floor(w.mag*0.25))then
local need=G.reload_hint_width()+C.pad*2+24+hud.ink_width(string.format("/ %.0f",am.spare),"body")
+hud.digits_width(string.format("%.0f",am.mag),"title")
if need>width then width=need end
end
if w.akimbo then
local need=hud.ink_width(OF.lang.t("Reloading right"),"body")+C.pad*2+40
+hud.digits_width(string.format("%.0f",w.mag),"title")*2+14*2
+hud.ink_width(string.format("/ %.0f",am.spare),"body")
if am.spare>0 then need=math.max(need,G.reload_hint_width()+C.pad*2+40
+hud.digits_width(string.format("%.0f",w.mag),"title")*2+28
+hud.ink_width(string.format("/ %.0f",am.spare),"body"))end
if need>width then width=need end
end
local bottom=nZ-hud.MARGIN
if type(hud.corner_hint_y)=="function"then
bottom=math.min(bottom,hud.corner_hint_y()-hud.S.s2)
end
if OF.util.asks(OF.util,"camera_icon_top")then
bottom=math.min(bottom,OF.util.camera_icon_top(nZ))
end
local _,_,aT=hud.cap("body",1,"Ag")
local _,_,ej=hud.cap("title",1,"0")
if w.warp then
local which=G.warp_next()
local word=which=="b"and OF.lang.t("next: the second warp")or OF.lang.t("next: the first warp")
local le=which=="b"and{255,170,60}or{90,220,255}
local need=math.max(hud.ink_width(OF.lang.t(w.name),"body"),hud.ink_width(word,"body"))+C.pad*2+8
local ww=math.max(width,need)
local jA=C.pad*2+aT*2+C.gap
local wx,wy=nY-hud.MARGIN-ww,bottom-jA
hud.plate(wx,wy,ww,jA,aE)
if OF.util.asks(OF.util,"note_board")then OF.util.note_board(wx,wy,ww,jA)end
local wr=wx+ww-C.pad-4
hud.text_mid(OF.lang.t(w.name),wr,wy+C.pad+aT/2,"body","ink",240,"right")
hud.text_mid(word,wr,wy+C.pad+aT*1.5+C.gap,"body",le,240,"right")
return{x=wx,y=wy,w=ww,h=jA}
end
local h=C.pad+aT+C.gap+ej+C.gap+2+C.bar+C.pad
local x=nY-hud.MARGIN-width
local y=bottom-h
hud.plate(x,y,width,h,aE)
if OF.util.asks(OF.util,"note_board")then OF.util.note_board(x,y,width,h)end
local cA=x+width-C.pad-4
local r1=y+C.pad+aT/2
hud.text_mid(OF.lang.t(w.name),cA,r1,"body",w.upgraded and"accent"or"ink",240,"right")
if other~=nil and W[other.key]~=nil then
local used=0
if type(hud.glyph)=="function"then
used=hud.glyph(G.bind_action("swap"),x+C.pad,r1-8,16,200)or 0
end
hud.text_mid(OF.lang.t(W[other.key].name),x+C.pad+used+6,r1,"body","mute",200,"left")
end
local im=y+C.pad+aT+C.gap+ej/2
if w.akimbo then return G.draw_pair_ammo(w,am,x,y,width,h,cA,im,aT,ej,now)end
local low=am.mag<=math.max(1,math.floor(w.mag*0.25))
local cc=am.mag<=0 and"bad"or(low and"warn"or"ink")
local gd=string.format("/ %.0f",am.spare)
local e0=hud.ink_width(gd,"body")
hud.text_mid(gd,cA,im+(ej-aT)/2,"body","mute",230,"right")
local dJ=string.format("%.0f",am.mag)
local lf=hud.digits_width(dJ,"title")
hud.digits_mid(dJ,cA-e0-8,im,"title",cc,255,"right")
local room=width-C.pad*2-e0-lf-20
local co=S.reloadAt~=nil
if co then
S.lowSince=nil
hud.text_mid(hud.fit(OF.lang.t("Reloading"),"body",room),x+C.pad,im,"body","accent",230,"left")
elseif low and am.spare>0 then
G.draw_reload_hint(x+C.pad,im,room,now)
else
S.lowSince=nil
end
local by=y+h-C.pad-C.bar
local jB,jC=x+C.pad,width-C.pad*2-4
hud.rect(jB,by,jC,C.bar,"shade",220)
if co then
local total=S.reloadLen or w.reload
local share=1-O((S.reloadAt-now)/total,0,1)
hud.rect(jB,by,jC*share,C.bar,"accent",255)
hud.rect(jB,by,jC*share,1,hud.lighten("accent",0.5),220)
else
local share=O(am.mag/math.max(1,w.mag),0,1)
hud.rect(jB,by,jC*share,C.bar,cc=="ink"and"ink2"or cc,170)
end
return y,width
end
function G.draw_pair_ammo(w,fL,x,y,width,h,ge,r2,jD,lg,now)
local hud=H()
local C=G.CLUSTER
local c8,c9=G.pair_mags(w,fL)
local ek=math.max(1,math.floor(w.mag*0.25))
local function fM(n)return n<=0 and"bad"or(n<=ek and"warn"or"ink")end
local gf=string.format("/ %.0f",fL.spare)
local io=hud.ink_width(gf,"body")
hud.text_mid(gf,ge,r2+(lg-jD)/2,"body","mute",230,"right")
local gg,gh=string.format("%.0f",c8),string.format("%.0f",c9)
local rW,n_=hud.digits_width(gg,"title"),hud.digits_width(gh,"title")
local ip=14
local n0=ge-io-8
hud.digits_mid(gg,n0,r2,"title",fM(c8),255,"right")
local gi=n0-rW-6
hud.text_mid("R",gi,r2,"body","mute",220,"right")
local lh=gi-ip-10
hud.digits_mid(gh,lh,r2,"title",fM(c9),255,"right")
hud.text_mid("L",lh-n_-6,r2,"body","mute",220,"right")
S.pairDrawn={l=c9,r=c8}
local room=(lh-n_-6-ip)-(x+C.pad)-6
local which=G.pair_reloading()
if which~=nil then
S.lowSince=nil
local word=which=="l"and"Reloading left"or(which=="r"and"Reloading right"or"Reloading")
if room>20 then
hud.text_mid(hud.fit(OF.lang.t(word),"body",room),x+C.pad,r2,"body","accent",230,"left")
end
elseif(c9<=ek or c8<=ek)and fL.spare>0 and room>20 then
G.draw_reload_hint(x+C.pad,r2,room,now)
else
S.lowSince=nil
end
local by=y+h-C.pad-C.bar
local p3,p4=x+C.pad,width-C.pad*2-4
local half=(p4-6)/2
for i,hand in ipairs({"l","r"})do
local H2=G.hand(hand)
local n=hand=="l"and c9 or c8
local x0=p3+(i-1)*(half+6)
hud.rect(x0,by,half,C.bar,"shade",220)
if H2.reloadAt~=nil then
local total=H2.reloadLen or w.reload
local share=1-O((H2.reloadAt-now)/total,0,1)
hud.rect(x0,by,half*share,C.bar,"accent",255)
hud.rect(x0,by,half*share,1,hud.lighten("accent",0.5),220)
else
local t=fM(n)
hud.rect(x0,by,half*O(n/math.max(1,w.mag),0,1),C.bar,t=="ink"and"ink2"or t,170)
end
end
return y,width
end
G.REHINT={fadeIn=12,period=48,low=0.45,size=18,gap=4}
function G.reload_hint_alpha(now)
local n1=G.REHINT
if S.lowSince==nil or now<S.lowSince then S.lowSince=now end
local j4=now-S.lowSince
local lj=O(j4/n1.fadeIn,0,1)
local gO=0.5+0.5*math.cos(math.max(0,j4-n1.fadeIn)*2*math.pi/n1.period)
return lj*(n1.low+(1-n1.low)*gO)
end
function G.reload_hint_width()
local hud=H()
local oc=G.REHINT
local w=type(hud.glyph_width)=="function"and(hud.glyph_width(G.bind_action("reload"),oc.size)or 0)or 0
local n2=type(hud.glyph_set)=="function"and hud.glyph_set()or"pad"
if n2~="pad"then
local mw
if type(hud.mouse_width)=="function"then mw=hud.mouse_width(oc.size,"front")
else
mw=math.max(9,math.floor(oc.size*0.72+0.5))
if mw%2==0 then mw=mw+1 end
end
w=w+oc.gap+mw
end
return w+6+hud.ink_width(OF.lang.t("Reload"),"body")
end
function G.draw_reload_hint(x,iq,room,now)
local hud=H()
local n3=G.REHINT
local k=G.reload_hint_alpha(now)
local a=math.floor(235*k)
local used=0
if type(hud.glyph)=="function"then
used=hud.glyph(G.bind_action("reload"),x,iq-n3.size/2,n3.size,a)or 0
end
local n4=type(hud.glyph_set)=="function"and hud.glyph_set()or"pad"
if n4~="pad"and type(hud.mouse_glyph)=="function"then
used=used+n3.gap
used=used+(hud.mouse_glyph(x+used,iq-n3.size/2,n3.size,"front",a)or 0)
end
local word=hud.fit(OF.lang.t("Reload"),"body",room-used-6)
hud.text_mid(word,x+used+6,iq,"body","warn",math.floor(255*k),"left")
return used+6+hud.ink_width(word,"body")
end
G.PICK_STATS={
{"Damage",function(w)return(w.near*(w.pellets or 1))/130 end},
{"Range",function(w)return w.min/4000 end},
{"Fire rate",function(w)return w.rpm/1000 end},
{"Magazine",function(w)return w.mag/100 end},
}
G.PICK_UI={w=1060,h=600,pad=16,gap=12,head=56,foot=48,row=72,rowGap=6,
listShare=0.31,kit=30,compactBelow=330}
local cd={}
local function da(key)
if cd[key]==nil then
local t=OF.util.optional("get_texture_info",nil,"of_wpn_side_"..key)
cd[key]=t or false
end
return cd[key]or nil
end
function G.pick_layout(n5,p5,top,left,el)
local bh,hud=G.PICK_UI,H()
top,left=top or hud.MARGIN,left or hud.MARGIN
el=math.min(el or n5,n5-hud.MARGIN)
local gj,gk=el-left,p5-top-hud.MARGIN
local W,Hh=math.floor(math.min(gj,bh.w)),math.floor(math.min(gk,bh.h))
local n=#G.CLASSES
local eo=math.floor(math.min(bh.row,(Hh-bh.head-bh.foot-bh.gap-(n-1)*bh.rowGap)/n))
local gl=n*eo+(n-1)*bh.rowGap
Hh=bh.head+bh.gap/2+gl+bh.gap/2+bh.foot
local n6=math.floor(left+(gj-W)/2)
local jE=math.floor(top+math.max(0,(gk-Hh)/2))
local L={frame={x=n6,y=jE,w=W,h=Hh}}
local jF,jG=n6+bh.pad,W-bh.pad*2
L.head={x=jF,y=jE+bh.pad,w=jG,h=bh.head-bh.pad}
L.foot={x=jF,y=jE+Hh-bh.foot,w=jG,h=bh.foot-bh.pad/2}
local by=jE+bh.head+bh.gap/2
local ep=math.floor(jG*bh.listShare)
L.rowH=eo
L.rows={}
for i=1,n do
L.rows[i]={x=jF,y=by+(i-1)*(eo+bh.rowGap),w=ep,h=eo}
end
local card={x=jF+ep+bh.gap,y=by,w=jG-ep-bh.gap,h=gl}
L.card=card
local gP,gQ=card.x+bh.pad,card.w-bh.pad*2
L.cardHead={x=gP,y=card.y+8,w=gQ,h=34}
L.kitRight={x=gP+gQ-bh.kit,y=L.cardHead.y+(34-bh.kit)/2,w=bh.kit,h=bh.kit}
L.kitLeft={x=L.kitRight.x-92-bh.kit,y=L.kitRight.y,w=bh.kit,h=bh.kit}
L.compact=card.h<bh.compactBelow
L.blurb={x=gP,y=L.cardHead.y+34,w=gQ,h=L.compact and 0 or 26}
local ir=L.compact and 0 or 26
L.mobility={x=gP,y=card.y+card.h-ir-8,w=gQ,h=ir}
local lk=L.blurb.y+L.blurb.h+8
local ll=(L.mobility.y-(L.compact and 0 or 8)-lk-8)/2
L.guns={
{x=gP,y=lk,w=gQ,h=ll},
{x=gP,y=lk+ll+8,w=gQ,h=ll},
}
local cB=176
if type(hud.glyph_width)=="function"then
cB=math.max(cB,hud.glyph_width("jump",22)+8+hud.ink_width(OF.lang.t("Take class"),"body")+32)
end
L.take={x=L.foot.x+L.foot.w-cB,y=L.foot.y+4,w=cB,h=L.foot.h-8}
return L
end
local function db(hud,w,key,box,dc,a,bR)
hud.rect(box.x,box.y,box.w,box.h,"shade",70*a/255)
hud.rect(box.x,box.y,3,box.h,bR,a)
local line=26
hud.text_mid(dc,box.x+12,box.y+line/2+2,"body",bR,a,"left")
local gm=hud.ink_width(dc,"body")
hud.text_mid(hud.fit(OF.lang.t(w.name),"body",math.max(40,box.w-gm-34)),box.x+12+gm+10,
box.y+line/2+2,"body","ink",a,"left")
local b2=box.h-line-8
local _,_,bB=hud.cap("body",1,"Ag")
local tier="rows"
if b2/#G.PICK_STATS<bB+4 then tier=b2/2>=bB+4 and"grid"or"line"end
if tier=="line"then
local n=#G.PICK_STATS
local eq=(box.w-24-(n-1)*10)/n
local dd=box.y+line+bB/2+2
for i,iu in ipairs(G.PICK_STATS)do
local share=O(iu[2](w),0.04,1)
local lm=box.x+12+(i-1)*(eq+10)
hud.text_mid(hud.fit(OF.lang.t(iu[1]),"body",eq),lm,dd,"body","ink2",a*0.9,"left")
local by=math.min(box.y+box.h-6,dd+bB/2+4)
hud.rect(lm,by,eq,4,"shade",a*0.85)
hud.rect(lm,by,eq*share,4,bR,a)
end
return
end
local fN=math.floor(math.min(box.w*0.5-24,b2*4))
local fO=fN/4
local p6=box.x+12+(box.w*0.5-24-fN)/2
local py=box.y+line+(b2-fO)/2
local iv,fP=box.x+12,box.w*0.5-24
local ln,lo=box.y+line,b2
local b3=16
for i=0,b3-1 do
local t=math.abs((i+0.5)/b3*2-1)
hud.rect(iv+i*fP/b3,ln,fP/b3+0.5,lo,"ink2",(10+34*(1-t*t))*a/255)
end
hud.rect(iv+8,py+fO+2,fP-16,1,bR,a*0.35)
local tex=da(key)
if tex~=nil and type(djui_hud_render_texture)=="function"then
djui_hud_set_color(255,255,255,math.floor(a))
djui_hud_render_texture(tex,p6,py,fN/256,fO/64)
end
local jH=box.x+box.w*0.5+8
local lp=box.x+box.w-12-jH
local a_=0
for _,lq in ipairs(G.PICK_STATS)do
a_=math.max(a_,hud.ink_width(OF.lang.t(lq[1]),"body"))
end
local rows=#G.PICK_STATS
local top=box.y+line+2
local lr=(box.h-line-8)/rows
if tier=="rows"then
a_=math.min(a_+10,lp*0.45)
for i,iw in ipairs(G.PICK_STATS)do
local share=O(iw[2](w),0.04,1)
local gn=top+(i-0.5)*lr
hud.text_mid(OF.lang.t(iw[1]),jH,gn,"body","ink2",a*0.9,"left")
local lt,lu=jH+a_,lp-a_
hud.rect(lt,gn-3,lu,6,"shade",a*0.85)
hud.rect(lt,gn-3,lu*share,6,bR,a)
hud.rect(lt,gn-3,lu*share,1,hud.lighten(bR,0.5),a*0.8)
end
return
end
local er=(lp-12)/2
local es=(box.h-line-8)/2
for i,ix in ipairs(G.PICK_STATS)do
local share=O(ix[2](w),0.04,1)
local lv=jH+((i-1)%2)*(er+12)
local n7=top+math.floor((i-1)/2)*es
local de=n7+math.max(bB/2,es/2-5)
hud.text_mid(hud.fit(OF.lang.t(ix[1]),"body",er),lv,de,"body","ink2",a*0.9,"left")
local by=math.min(n7+es-6,de+bB/2+4)
hud.rect(lv,by,er,5,"shade",a*0.85)
hud.rect(lv,by,er*share,5,bR,a)
end
end
local function iy(hud,box,label,hot,a)
hud.plate(box.x,box.y,box.w,box.h,{alpha=a/255,lit=hot})
hud.text_in(label,box.x,box.y,box.w,box.h,"body",hot and"accent"or"ink",a)
end
function G.draw_picker(jI,lw,now)
if not S.pick.open then return false end
local hud=H()
local p=S.pick
local k=hud.ease.out_cubic(O((now-(p.at or now))/8,0,1))
local a=255*k
hud.rect(0,0,jI,lw,"shade",165*k)
local top=hud.MARGIN
if type(hud.round_zones)=="function"and type(hud.in_round)=="function"and hud.in_round()then
local fQ=hud.round_zones()[1]
if fQ~=nil then top=math.max(top,fQ.y+fQ.h+8)end
end
local left=hud.MARGIN
if OF.util.asks(OF.gamemodes,"side_board_right")then
local board=OF.gamemodes.side_board_right()
if type(board)=="number"and jI-board-hud.S.s2-hud.MARGIN>=640 then left=board+hud.S.s2 end
end
local gp=nil
if OF.util.roundMeterCorner and OF.util.asks(OF.util,"round_meter_box")then
gp=OF.util.round_meter_box(jI,lw)-hud.S.s2
end
local L=G.pick_layout(jI,lw,top,left,gp)
p.layout=L
local F=L.frame
local ce=(1-k)*12
hud.plate(F.x,F.y+ce,F.w,F.h,{alpha=k})
hud.rect(F.x+2,F.y+ce,F.w-4,3,"accent",a)
local aF=L.head
local iz=aF.y+ce+aF.h/2
local title=p.forNext and OF.lang.t("Change class - next respawn")or OF.lang.t("Choose your class")
local e1=0
if not p.forNext then e1=hud.ink_width(OF.lang.t("Auto pick"),"body")+2*math.min(16,aF.h/2-1)+24 end
hud.text_mid(hud.fit(title,"heading",math.max(60,aF.w-e1-12)),aF.x,iz,"heading","ink",a,"left")
if not p.forNext then
local et=math.max(0,bi-(now-(p.at or now)))
local r=math.min(16,aF.h/2-1)
local jJ=aF.x+aF.w-r-2
local share=et/bi
local lA=et<=90 and"warn"or"accent"
hud.arc(jJ,iz,r,1,3,"shade",a*0.8,32)
hud.arc(jJ,iz,r,share,3,lA,a,32)
hud.text_centred(tostring(math.ceil(et/30)),jJ,iz,"body","ink",a)
hud.text_mid(OF.lang.t("Auto pick"),jJ-r-10,iz,"body","ink2",a*0.85,"right")
end
hud.rect(aF.x,aF.y+ce+aF.h+2,aF.w,1,"ink2",a*0.18)
local mx,my=p.mx,p.my
local aD=p.mouseAt~=nil and now-p.mouseAt<=G.PICK_MOUSE.shown
for at,c in ipairs(G.CLASSES)do
local row=L.rows[at]
local iA=row.y+ce
local cp=at==p.cursor
local hot=aD and not cp and ao(row,mx,my)
local jK=cp and 6*hud.ease.out_cubic(O((now-(p.movedAt or-99))/6,0,1))or 0
hud.plate(row.x,iA,row.w,row.h,{alpha=k,lit=cp or hot,strip=cp and"accent"or nil})
if cp then hud.rect(row.x+3,iA,row.w-3,row.h,"accent",38*k)end
local lB=row.x+16+jK
local eu=row.w-32
if row.h>=54 then
hud.text_mid(hud.fit(OF.lang.t(c.name),"heading",eu),lB,iA+row.h*0.36,"heading",
cp and"ink"or"ink2",a,"left")
hud.text_mid(hud.fit(OF.lang.t(W[c.primary].name),"body",eu),lB,iA+row.h*0.74,"body",
cp and"ink2"or"mute",a*0.9,"left")
else
hud.text_mid(hud.fit(OF.lang.t(c.name),"heading",eu),lB,iA+row.h/2,"heading",
cp and"ink"or"ink2",a,"left")
end
end
local base=G.CLASSES[p.cursor]or G.CLASSES[1]
local gq=(p.kits or{})[base.key]or(S.kit or{})[base.key]or 1
local c=G.with_kit(base,gq)
local bd=#(G.KITS[base.key]or{})
local card=L.card
local ry=ce
hud.plate(card.x,card.y+ry,card.w,card.h,{alpha=k,lit=true,strip="accent"})
local gR=L.cardHead
local gS=bd>1 and(gR.x+gR.w-L.kitLeft.x+10)or 0
hud.text_mid(hud.fit(OF.lang.t(c.name),"title",math.max(40,gR.w-gS)),gR.x,gR.y+ry+gR.h/2,
"title","ink",a,"left")
if bd>1 then
local kl,kr=L.kitLeft,L.kitRight
iy(hud,{x=kl.x,y=kl.y+ry,w=kl.w,h=kl.h},"<",aD and ao(kl,mx,my),a)
iy(hud,{x=kr.x,y=kr.y+ry,w=kr.w,h=kr.h},">",aD and ao(kr,mx,my),a)
local gT=OF.lang.fill("Kit @/@",tostring(gq),tostring(bd))
hud.text_centred(gT,(kl.x+kl.w+kr.x)/2,kl.y+ry+kl.h/2,"body","accent",a)
end
local iB=L.blurb
if iB.h>0 then
hud.text_mid(hud.fit(hud.sentence(OF.lang.t(c.blurb)),"body",iB.w),iB.x,iB.y+ry+iB.h/2,"body",
"ink2",a,"left")
end
local jL,jM=L.guns[1],L.guns[2]
db(hud,W[c.primary],c.primary,{x=jL.x,y=jL.y+ry,w=jL.w,h=jL.h},
OF.lang.t("Primary"),a,"accent")
db(hud,W[c.secondary],c.secondary,{x=jM.x,y=jM.y+ry,w=jM.w,h=jM.h},
OF.lang.t("Secondary"),a,"info")
local bg=L.mobility
if bg.h<=0 then bg=nil end
local gr=bg~=nil and(bg.y+ry+bg.h/2)or 0
local share=O(((c.move or 1)-0.8)/0.2,0.05,1)
if bg~=nil then
local df=OF.lang.t("Mobility")
local dg=hud.ink_width(df,"body")+14
hud.text_mid(df,bg.x+12,gr,"body","ink2",a,"left")
local ev,gs=nil,nil
if OF.util.asks(OF.warheads,"class_words")then ev,gs=OF.warheads.class_words(c)end
local cf=bg.w-24-dg
if ev~=nil then
cf=cf*0.4
local lC=OF.lang.fill("Y @   B @",ev,gs)
local room=bg.w-24-dg-cf-16
hud.text_mid(hud.fit(lC,"body",room),bg.x+12+dg+cf+16,gr,"body","ink",a,"left")
end
hud.rect(bg.x+12+dg,gr-3,cf,6,"shade",a*0.85)
hud.rect(bg.x+12+dg,gr-3,cf*share,6,"good",a)
end
local ew=L.foot
local aU={{"move",bd>1 and OF.lang.t("Class - left and right: kit")or OF.lang.t("Class")}}
if S.cls~=nil then table.insert(aU,{"attack",OF.lang.t("Back")})end
local room=L.take.x-ew.x-hud.S.s4
if type(hud.hint_row_width)=="function"then
if hud.hint_row_width(aU)>room then aU[1][2]=OF.lang.t("Class")end
while#aU>0 and hud.hint_row_width(aU)>room do table.remove(aU)end
end
if type(hud.hint_row)=="function"and#aU>0 then
local n8=ew.y+ry+(ew.h-(hud.HINT_SIZE or 22))/2
hud.hint_row(aU,ew.x,n8,a)
end
local tk=L.take
local gU=aD and ao(tk,mx,my)
local jN=0.5+0.5*hud.pulse(now,30)
hud.plate(tk.x,tk.y+ry,tk.w,tk.h,{alpha=k,lit=true})
hud.rect(tk.x+2,tk.y+ry,tk.w-4,tk.h,"accent",(gU and 120 or 60+30*jN)*k)
local size=math.min(22,tk.h-10)
local n9=type(hud.glyph_width)=="function"and hud.glyph_width("jump",size)or 0
local word=OF.lang.t("Take class")
local tw=hud.ink_width(word,"body")
local oa=tk.x+(tk.w-n9-8-tw)/2
if type(hud.glyph)=="function"then hud.glyph("jump",oa,tk.y+ry+(tk.h-size)/2,size,a)end
hud.text_mid(word,oa+n9+8,tk.y+ry+tk.h/2,"body","ink",a,"left")
if aD and mx~=nil then
hud.rect(mx-1,my-1,3,15,"outline",a)
hud.rect(mx-1,my-1,11,3,"outline",a)
hud.rect(mx,my,1,13,"ink",a)
hud.rect(mx,my,9,1,"ink",a)
hud.line(mx,my,mx+10,my+10,2,"ink",a)
end
return true
end
function G.hud()
if not G.on()then return false end
local hud=H()
if hud==nil or hud.blocked()then return false end
if OF.util.asks(OF.replay,"playing")and OF.replay.playing()~=nil then return false end
local sw,sh=hud.screen()
local now=J()
local e2=G.stowed()
if G.live()then
local m=gMarioStates[0]
local free=G.free_gun()~=nil
if not free then G.draw_blood(sw,sh,now)end
if not free and m~=nil then G.draw_tired(sw,sh,now,m)end
if m~=nil and not e2 then G.draw_crosshair(sw,sh,m)end
G.draw_hitmark(sw,sh,now)
if m~=nil and m.pos~=nil then G.draw_directions(sw,sh,now,m)end
if not S.pick.open then
local top,width=nil,nil
if not e2 and not G.ammo_hidden()then top,width=G.draw_ammo(sw,sh,now)end
if not free then G.draw_health(sw,sh,top~=nil and(top-G.CLUSTER.gap)or nil,width)end
end
end
G.draw_picker(sw,sh,now)
return true
end
function G.ammo_hidden()
local kit=N()
if kit==nil or type(kit.arms_ammo_hidden)~="function"then return false end
local ok,hidden=pcall(kit.arms_ammo_hidden)
return ok and hidden==true
end
hook_event(HOOK_ON_HUD_RENDER,function()
bQ()
if OF.util.asks(OF,"hud_reset_params")then OF.hud_reset_params()end
G.hud()
end,{group="any"})
G.DROP_BUTTON=L_JPAD or 0x0200
G.HAND_KEYS={"sniper","warpgun"}
G.DROP_LAYS=false
G.DROP_AHEAD=170
local function aV()
local modes=OF.gamemodes
if modes~=nil and type(modes.is_running)=="function"and R()then return false end
if not OF.groups.free_here()then return false end
return true
end
G.off_round=aV
function G.in_hand_key()
local C=OF.cheats
if C==nil or type(C.is_on)~="function"then return nil end
for _,key in ipairs(G.HAND_KEYS)do
if C.find(key)~=nil and C.is_on(key)then return key end
end
return nil
end
function G.drop_lobby_gun(m,why)
m=m or gMarioStates[0]
if m==nil or m.playerIndex~=0 or not aV()then return nil end
local key=G.in_hand_key()
if key==nil then return nil end
local C=OF.cheats
local level=key=="sniper"and C.in_force("sniper")or 0
local ok=C.set_level(key,0)
if ok==false then return nil end
local iC=false
if G.DROP_LAYS==true and key=="sniper"and level>0 and OF.util.asks(OF.spawner,"weapon_drop")then
local yaw=m.faceAngle.y or 0
local x=m.pos.x+G.DROP_AHEAD*math.sin(yaw*math.pi/0x8000)
local z=m.pos.z+G.DROP_AHEAD*math.cos(yaw*math.pi/0x8000)
local jO=OF.util.optional("find_floor_height",nil,x,m.pos.y+100,z)
local y=(type(jO)=="number"and jO>-10000 and math.abs(jO-m.pos.y)<400)and jO or m.pos.y
iC=OF.spawner.weapon_drop(level,x,y,z,yaw)~=nil
end
if why~="quiet"and OF.util.asks(OF.notify,"show")then
OF.notify.show(iC and"Dropped it - it lies there for anybody to pick up"or"Put it away","info",2)
end
return key
end
function G.drop_ready(m)
m=m or gMarioStates[0]
if m==nil or m.playerIndex~=0 or not aV()or G.stowed()then return nil end
if OF.util.asks(OF.quickslots,"claims")and OF.quickslots.claims(G.DROP_BUTTON)then return nil end
if OF.util.menu_has_screen()then return nil end
local key=G.in_hand_key()
if key~=nil then return key,"hand"end
return nil
end
function G.drop_frame(m)
if m==nil or m.playerIndex~=0 or not aV()then return false end
if not OF.util.asks(OF.input,"pressed")or not OF.input.pressed(G.DROP_BUTTON)then return false end
local key,kind=G.drop_ready(m)
if key==nil then return false end
if OF.util.asks(OF.input,"take")then OF.input.take(m,G.DROP_BUTTON)end
return G.drop_lobby_gun(m)~=nil
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)G.drop_frame(m)end,OF.LOCAL_MARIO)
function G.forget()
G.pick_hold_view(false)
S.cls,S.nextCls,S.slots,S.slot=nil,nil,nil,1
S.hp,S.shownHp,S.hurtAt=G.HEALTH,G.HEALTH,-9999
S.nextAt,S.reloadAt,S.bloom,S.climb,S.heldB=0,nil,0,0,false
S.burst,S.burstLeft,S.kit,S.hip,S.lowSince=0,0,nil,nil,nil
S.pending,S.mark,S.dirs,S.heard,S.lastZone={},nil,{},{},{}
S.seenGun={}
S.tracer={at=-9999,n=0}
G.hand_reset(0)
S.akimboLeft={}
S.pick={open=false,cursor=1}
S.round,S.respawnPending,S.lastPicked=nil,false,"breacher"
S.trail,S.fromShooter,S.spawnAt={},{},0
return true
end
