OF=OF or{}
OF.tgboard=OF.tgboard or{}
local J=OF.tgboard
local function TT()return OF.ttcore end
local floor,X,ai,ak,al,pi=math.floor,math.abs,math.sqrt,math.cos,math.sin,math.pi
function J.split(am)
local f={}for part in string.gmatch((am or"").."|","([^|]*)|")do f[#f+1]=part end
return f
end
function J.digits(s,count,from)from=from or 1
if type(s)~="string"or#s<from+count-1 then return nil end
local out={}for k=1,count do out[k]=tonumber(string.sub(s,from+k-1,from+k-1))or 0 end
return out
end
function J.list(s)
local out={}for x in string.gmatch(s or"","%-?%d+")do out[#out+1]=tonumber(x)end
return out
end
function J.axis(n,yaw,i)
local c,s=TT().spot(n),i~=nil and TT().seat_spot(n,i)or nil
if c==nil or s==nil then return 0,1 end
local a=(yaw or 0)*pi/0x8000
local ca,sa=ak(a),al(a)
local dx,dz=s.x-c.x,s.z-c.z
local lx,lz=dx*ca-dz*sa,dx*sa+dz*ca
if X(lx)>X(lz)then return lx>0 and 1 or-1,0 end
return 0,lz>=0 and 1 or-1
end
function J.step(ao,ap,dx,dy)return dx*ap-dy*ao,-dx*ao-dy*ap
end
function J.camera(n,yaw,ax,az,aa,up,beat)
local D=OF.ttdraw
local px,py,pz=D.at(n,ax*aa,up,az*aa,yaw)
local fx,fy,fz=D.at(n,-ax*6,0,-az*6,yaw)return beat..ax..az,px,py,pz,fx,fy,fz
end
function J.toward(ag,at,P,R)
local p0=ag[at]if p0==nil or(P==0 and R==0)then return nil end
local ah=ai(P*P+R*R)P,R=P/ah,R/ah
local best,N=nil,math.huge
for k,p in ipairs(ag)do
if k~=at then
local vx,vz=p.x-p0.x,p.z-p0.z
local U=vx*P+vz*R
if U>0.5 then
local ab=U+3*X(vx*R-vz*P)if ab<N then best,N=k,ab end
end
end
end
return best
end
function J.project(n,aq,ly,av,yaw)if type(djui_hud_world_pos_to_screen_pos)~="function"then return nil end
local x,y,z=OF.ttdraw.at(n,aq,ly,av,yaw)
local out={x=0,y=0,z=0}
local ok,on=pcall(djui_hud_world_pos_to_screen_pos,{x=x,y=y,z=z},out)if not ok or not on then return nil end
return out.x,out.y
end
function J.plate(O,D,sw,ad,T,G)
local w=O.ink_width(ad,"body")+70
local x,y=floor((sw-w)/2),floor(O.MARGIN+60)O.plate(x,y,w,38,{})if T~=nil then D.disc(O,x+24,y+19,11,T,255)end
O.text_mid(ad,x+(T~=nil and 46 or 20),y+19,"body","ink",255,"left")if G~=nil and G~=""then
local w2=O.ink_width(G,"body")+40
O.plate(floor((sw-w2)/2),y+44,w2,34,{})O.text_mid(G,sw/2,y+61,"body","ink2",255,"center")end
end
function J.tag(H2,ae,x,y,aj)
local w=H2.ink_width(ae,"body")+18
H2.plate(floor(x-w/2),floor(y-15),w,30,{})H2.text_mid(ae,x,y,"body",aj or"ink",255,"center")end
function J.ready()return true
end
