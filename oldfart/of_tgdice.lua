OF=OF or{}
OF.tgdice=OF.tgdice or{}
local G=OF.tgdice
local function O()return OF.ttcore end
local floor,ah,min,ap,aQ,pi,aH=math.floor,math.max,math.min,math.sin,math.cos,math.pi,math.abs
G.COUNT=5
G.ROLLS=3
G.ROLL=40
G.TRAY_K=0.075
G.FLOOR=1.5
G.HOLD_Z=64
G.HOLD_GAP=15
G.CUP_K=0.07
G.SLOTS={{-17,-9},{0,-13},{17,-9},{-9,9},{9,9}}
function G.held(av,k)return floor((av or 0)/(2^(k-1)))%2==1
end
function G.with(P,k,on)P=floor(P or 0)
local was=G.held(P,k)if was==on then return P end
local bit=floor(2^(k-1))return on and P+bit or P-bit
end
function G.clean(x)
local m=floor(tonumber(x)or 0)if m<0 or m>31 then return 0 end
return m
end
function G.counts(aw)
local c={0,0,0,0,0,0}for _,v in ipairs(aw)do if c[v]~=nil then c[v]=c[v]+1 end end
return c
end
function G.sum(ax)
local s=0
for _,v in ipairs(ax)do s=s+v end
return s
end
function G.roll(aI,ae,ay)for k=1,G.COUNT do
if not G.held(ay,k)or(ae[k]or 0)<1 then ae[k]=aI:int(1,6)end
end
return ae
end
function G.run(az)
local c=G.counts(az)
local best,now=0,0
for v=1,6 do
if c[v]>0 then now=now+1 else now=0 end
if now>best then best=now end
end
return best
end
function G.str(aA)
local out={}for k=1,G.COUNT do
local v=aA[k]or 0
out[k]=(v>=1 and v<=6)and tostring(v)or"-"end
return table.concat(out)end
function G.parse(s)if type(s)~="string"or#s~=G.COUNT then return nil end
local out={}for k=1,G.COUNT do
local ch=string.sub(s,k,k)if ch=="-"then out[k]=0
else
local v=tonumber(ch)if v==nil or v<1 or v>6 then return nil end
out[k]=v
end
end
return out
end
function G.hash(a,b,c)
local h=(floor(a or 0)*7919+floor(b or 0)*104729+floor(c or 0)*1299709)%2147483647
h=(h*48271)%2147483647
return h
end
function G.sel_for(X,key,aB)if X.diceKey~=key then
X.diceKey=key
X.mask=aB or 0
X.k=X.k or 3
end
return X
end
function G.frame_yaw(n,T)
local D=OF.ttdraw
if T~=nil and T>0 then return D.yaw_between(n,T,nil)end
local c=O().spot(n)return c~=nil and c.yaw or 0
end
G.thrownAt={}
function G.throw_age(n,t,key)
local now=OF.util.optional("get_global_timer",0)or 0
local row=G.thrownAt[n]if row==nil or row.key~=key then
local aJ=(t.ev~=nil and t.ev.kind=="r")and O().event_age(n)or 9999
row={key=key,at=now-min(aJ,9999)}G.thrownAt[n]=row
end
return now-row.at
end
function G.props(n,t,D,vw,now)
local c=O().spot(n)if c==nil then return end
local tx,ty,tz=D.at(n,0,0.3,0)D.put(n,"tray","of_tt_tray_geo",tx,ty,tz,G.TRAY_K,c.yaw)
local aa=vw.roller or 0
local yaw=G.frame_yaw(n,aa)
local me=O().seat_of(t,O().my_global())
local mine=me~=nil and me==aa and t.state=="T"
local U=mine and O().selection(n)or nil
local aj=vw.mask or 0
if U~=nil and U.diceKey==vw.key and U.mask~=nil then aj=U.mask end
local ai=(vw.rolls or 0)>0 and G.throw_age(n,t,vw.key)or 9999
local N=ai<G.ROLL
local aK=N and floor(0x2400*ah(0,1-ai/16))or 0
local aM,aN,cz=D.at(n,44,0.3,G.HOLD_Z-6,yaw)D.put(n,"cup","of_tt_cup_geo",aM,aN,cz,G.CUP_K,yaw,aK,0)if(vw.rolls or 0)==0 then return end
local face=vw.dice or{}
local ag=vw.mask or 0
for k=1,G.COUNT do
local v=face[k]or 0
if v>=1 then
local h=G.hash(vw.key,k,3)
local aC=G.held(aj,k)
local s=G.SLOTS[k]
local lx,lz=s[1]+(h%7)-3,s[2]+(floor(h/7)%7)-3
local ly,ak,ab=G.FLOOR,(yaw+(floor(h/49)%0x3000)-0x1800)%0x10000,nil
if aC then
lx,ly,lz,ak=(k-3)*G.HOLD_GAP,0.3,G.HOLD_Z,yaw
elseif N and not G.held(ag,k)then
local q=min(1,ai/(G.ROLL*0.75))
local e=1-(1-q)*(1-q)
local fx,fz=38,G.HOLD_Z-14
lx,lz=fx+(lx-fx)*e,fz+(lz-fz)*e
ly=G.FLOOR+aH(ap(q*pi*2.2))*16*(1-q)ab=ah(0,ai-(G.ROLL*0.75-D.ROLL))end
local x,y,z=D.at(n,lx,ly,lz,yaw)D.die(n,"die"..k,v,x,y,z,ak,ab,false)if mine and U~=nil and(U.k or 3)==k and(U.row or 0)==0 and not N then
local px,py,pz=D.at(n,lx,ly+2*D.DIE_HALF+3+ap((now or 0)*0.2)*0.6,lz,yaw)D.put(n,"dieCursor","of_tt_cursor_geo",px,py,pz,OF.tablekit.PIECE_MODEL_K*0.7,yaw)end
end
end
end
G.SMALL=0.6
function G.seat_dice(n,D,i,name,aD)
local aR=D.radius(n)
local yaw=OF.ttdraw.yaw_between(n,i,nil)
local k0=D.DIE_K*G.SMALL
for k=1,G.COUNT do
local v=aD[k]or 0
if v>=1 then
local x,y,z=D.toward(n,i,aR-76,(k-3)*10,0.3)
local f=D.DIE_FACE[v]D.put(n,name..k,"of_tt_die_ivory_geo",x,y+D.DIE_HALF*G.SMALL,z,k0,yaw,f[1],f[2])end
end
end
function G.camera(n,t,i,D,key)
local c,s=O().spot(n),O().seat_spot(n,i)if c==nil or s==nil then return nil end
return key or"tray",c.x+(s.x-c.x)*0.5,c.y+D.TABLE_TOP+132,c.z+(s.z-c.z)*0.5,c.x,c.y+D.TABLE_TOP,c.z
end
function G.input(n,t,c,dx,R,aE)R.k=ah(1,min(G.COUNT,(R.k or 3)+dx))
local ad=(aE.rolls or 0)>0
if O().pressed(c,Z_TRIG or 0x2000)and(aE.rolls or 0)<G.ROLLS then
local al=ad and(R.mask or 0)or 0
if al==31 then return false end
O().move(n,t,"r",al)return true
end
if not ad then
if O().pressed(c,A_BUTTON or 0x8000)then
O().move(n,t,"r",0)return true
end
return false
end
if O().pressed(c,A_BUTTON or 0x8000)and(aE.rolls or 0)<G.ROLLS then
R.mask=G.with(R.mask or 0,R.k,not G.held(R.mask or 0,R.k))return true
end
return false
end
G.PIPS={[1]={{0,0}},[2]={{-1,-1},{1,1}},[3]={{-1,-1},{0,0},{1,1}},[4]={{-1,-1},{1,-1},{-1,1},{1,1}},[5]={{-1,-1},{1,-1},{0,0},{-1,1},{1,1}},[6]={{-1,-1},{1,-1},{-1,0},{1,0},{-1,1},{1,1}},}G.IVORY,G.PIP,G.EDGE={238,230,210},{30,26,34},{150,140,120}
function G.hud_die(H2,x,y,size,v,am,aL,J)J=J or 255
if am then y=y-floor(size*0.18)end
if aL then H2.rect(x-3,y-3,size+6,size+6,"accent",J)end
H2.rect(x-1,y-1,size+2,size+2,am and"gold"or G.EDGE,J)H2.rect(x,y,size,size,v>=1 and G.IVORY or{70,66,80},J)
local spots=G.PIPS[v]if spots==nil then return end
local p=ah(3,floor(size*0.17))
local q=floor(size*0.27)for _,s in ipairs(spots)do
local cx,cy=x+floor(size/2)+s[1]*q,y+floor(size/2)+s[2]*q
H2.rect(cx-floor(p/2),cy-floor(p/2)+1,p,p-2,(v==1 and{200,30,40})or G.PIP,J)H2.rect(cx-floor(p/2)+1,cy-floor(p/2),p-2,p,(v==1 and{200,30,40})or G.PIP,J)end
end
function G.hud_row(aO,aP,y,size,aF,aG,cursor,ao)
local aq=floor(size*0.35)
local w=G.COUNT*size+(G.COUNT-1)*aq
local x=floor(aP-w/2)for k=1,G.COUNT do
G.hud_die(aO,x+(k-1)*(size+aq),y,size,aF[k]or 0,G.held(aG or 0,k),cursor==k,ao)end
return x,w
end
function G.ready()return true
end
