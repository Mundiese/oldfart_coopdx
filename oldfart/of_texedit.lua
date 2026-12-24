OF=OF or{}
OF.texedit=OF.texedit or{}
local G=OF.texedit
G.PERM="texedit"G.FILE="of_texedit.sav"G.FILE_MAGIC="OFTE1"G.PRESETS=8
G.ASK_EVERY=4
G.SAVE_AFTER=60
G.BUILD_PER_FRAME=3
G.PART=900
G.SEND_PER_FRAME=2
G.OP_ASK,G.OP_DIGEST,G.OP_WANT,G.OP_REC,G.OP_PUT,G.OP_BUMP,G.OP_KEEP=1,2,3,4,5,7,8
G.OP_DROP=9
G.OP_MANY=10
local function opt(name,fallback,...)return OF.util.optional(name,fallback,...)end
local function now()return opt("get_global_timer",0)or 0 end
local function N()return OF.retint end
function G.items()if G.itemList~=nil then return G.itemList end
local rows=N().rows()
local out,bG={},{}for _,r in ipairs(rows)do
local bq=N().leader(r)if not bG[bq.i]then
bG[bq.i]=true
out[#out+1]=bq
end
end
G.itemList=out
return out
end
function G.item(i)
local rows=N().rows()
local r=rows[i]if r==nil then return nil end
if N().leader(r)~=r then return nil end
return r
end
function G.paintable(r)return r~=nil and not r.sky end
local function cq(aT)
local out,n={},#aT//2
local i=0
while i<n do
local v=string.unpack("<I2",aT,i*2+1)
local run=1
while i+run<n and run<256 and string.unpack("<I2",aT,(i+run)*2+1)==v do run=run+1 end
out[#out+1]=string.pack("<I1I2",run-1,v)i=i+run
end
return table.concat(out)end
local function bz(bytes,count)
local out,n,at={},0,1
while at<=#bytes and n<count do
local run,v
run,v,at=string.unpack("<I1I2",bytes,at)
local piece=string.pack("<I2",v)for _=0,run do
if n>=count then break end
n=n+1
out[n]=piece
end
end
if n~=count then return nil end
return table.concat(out)end
G.rle,G.unrle=cq,bz
function G.encode(P)if P==nil then return""end
local aB
if P.mode==1 then
aB=string.pack("<I1i2i1i1",1,P.h or 0,P.s or 0,P.v or 0)elseif P.mode==2 then
aB=string.pack("<I1I3I1",2,(P.rgb or 0)%0x1000000,P.k or 100)else
aB=string.pack("<I1",0)end
local aC=""if P.src~=nil then
aC=string.pack("<I1s1",2,P.src)if P.copy~=nil then aC=aC..string.pack("<I1s2",3,G.encode(G.flat(P.copy)))end
end
if P.layer~=nil and P.w~=nil and P.h2~=nil then
local bH=cq(P.layer)return aB..string.pack("<I1I1I1s2",1,P.w,P.h2,bH)..aC
end
return aB..string.pack("<I1",0)..aC
end
function G.flat(cr)if cr==nil then return nil end
local c={}for k,v in pairs(cr)do c[k]=v end
c.copy,c.copyKey=nil,nil
return c
end
function G.decode(bytes,ci)if type(bytes)~="string"or#bytes<2 then return nil end
local O,at={},1
local mode
mode,at=string.unpack("<I1",bytes,at)O.mode=mode
if mode==1 then
O.h,O.s,O.v,at=string.unpack("<i2i1i1",bytes,at)O.h=math.max(-180,math.min(180,O.h))O.s=math.max(-100,math.min(100,O.s))O.v=math.max(-100,math.min(100,O.v))elseif mode==2 then
O.rgb,O.k,at=string.unpack("<I3I1",bytes,at)O.k=math.min(100,O.k)elseif mode~=0 then
return nil
end
local has
has,at=string.unpack("<I1",bytes,at)if has==1 then
local w,h2,a6
w,h2,a6,at=string.unpack("<I1I1s2",bytes,at)if w<1 or h2<1 or w>128 or h2>128 then return nil end
local bA=bz(a6,w*h2)if bA==nil then return nil end
O.w,O.h2,O.layer=w,h2,bA
end
if at<=#bytes then
local tag
tag,at=string.unpack("<I1",bytes,at)if tag==2 then
local name
name,at=string.unpack("<s1",bytes,at)
local _,bI=N().rows()if bI[name]~=nil then O.src=name end
if not ci and O.src~=nil and at<=#bytes then
local bJ,aD
bJ,at=string.unpack("<I1",bytes,at)if bJ==3 then
aD,at=string.unpack("<s2",bytes,at)
local ok,c=pcall(G.decode,aD,true)if ok and c~=nil then O.copy,O.copyKey=c,N().hash(aD)end
end
end
end
end
if O.mode==0 and O.layer==nil and O.src==nil then return nil end
return O
end
function G.empty(aa)if aa==nil then return true end
if aa.src~=nil then return false end
local cj=aa.mode==0 or(aa.mode==1 and(aa.h or 0)==0 and(aa.s or 0)==0 and(aa.v or 0)==0)or(aa.mode==2 and(aa.k or 0)==0)if not cj then return false end
if aa.layer==nil then return true end
return not string.find(aa.layer,"[^%z]")end
function G.texel(aE,r,g,b)if aE.mode==1 then
local h,s,v=N().hsv(r/255,g/255,b/255)h=h+(aE.h or 0)/360
s=math.max(0,math.min(1,s*(1+(aE.s or 0)/100)))
local dv=(aE.v or 0)/100
if dv>=0 then v=v+(1-v)*dv*0.85+v*dv*0.15 else v=v*(1+dv)end
return N().rgb(h,s,math.max(0,math.min(1,v)))elseif aE.mode==2 then
local bK=aE.rgb or 0xFFFFFF
local th,ts,tv=N().hsv(((bK>>16)&0xFF)/255,((bK>>8)&0xFF)/255,(bK&0xFF)/255)
local c8,c9,da=N().turn_texel(r,g,b,th,ts,tv,0,1,1,true)
local k=(aE.k or 100)/100
return r+(c8-r)*k,g+(c9-g)*k,b+(da-b)*k
end
return r,g,b
end
function G.layer_at(a7,x,y)if a7.layer==nil or x<0 or y<0 or x>=a7.w or y>=a7.h2 then return 0,0,0,0 end
local v=string.unpack("<I2",a7.layer,(y*a7.w+x)*2+1)if v==0 then return 0,0,0,0 end
local r5,g5,db=(v>>11)&31,(v>>6)&31,(v>>1)&31
return r5*255//31,g5*255//31,db*255//31,255
end
function G.pack5551(r,g,b)return((math.floor(r)*31//255)<<11)|((math.floor(g)*31//255)<<6)|((math.floor(b)*31//255)<<1)|1
end
function G.swap_ok(r,src)if r==nil or src==nil then return false,"No such texture."end
if N().original(src.name)==nil then return false,"That texture cannot be read."end
return true
end
function G.copy_of(src)
local bL=src~=nil and N().leader(src)or nil
if bL==nil then return nil end
local bM=G.edit_of(bL.i)if bM==nil or G.empty(bM)then return nil end
return G.flat(bM)end
function G.layers(ag)if ag==nil then return false,false,false end
local bN=(ag.mode==1 and((ag.h or 0)~=0 or(ag.s or 0)~=0 or(ag.v or 0)~=0))or(ag.mode==2 and(ag.k or 0)>0)
local ck=ag.layer~=nil and string.find(ag.layer,"[^%z]")~=nil
return bN==true,ck==true,ag.src~=nil
end
function G.strip(cs,what)if cs==nil or what=="all"then return nil end
local c={}for k,v in pairs(cs)do c[k]=v end
if what=="colour"then
c.mode,c.h,c.s,c.v,c.rgb,c.k=0,nil,nil,nil,nil,nil
elseif what=="paint"then
c.layer,c.w,c.h2=nil,nil,nil
elseif what=="swap"then
c.src,c.copy,c.copyKey=nil,nil,nil
end
if G.empty(c)then return nil end
return c
end
G.TAKES={"image","colour","paint","all"}
function G.take_copy(src,a8)if a8==nil or a8=="image"then return nil end
local c=G.copy_of(src)if c==nil or a8=="all"then return c end
local bO,cl=G.layers(c)if a8=="colour"then
if not bO then return nil end
c.layer,c.w,c.h2,c.src=nil,nil,nil,nil
elseif a8=="paint"then
if not cl then return nil end
c.mode,c.h,c.s,c.v,c.rgb,c.k,c.src=0,nil,nil,nil,nil,nil,nil
else
return nil
end
return c
end
function G.takes_of(src)
local c=G.copy_of(src)
local bP,cm=G.layers(c)return{image=true,colour=bP,paint=cm,all=c~=nil}end
function G.fit_layer(from,w,h)if from==nil or from.layer==nil or from.w==nil or from.h2==nil then return nil end
if from.w==w and from.h2==h then return from.layer end
local out={}for y=0,h-1 do
local sy=math.min(from.h2-1,(y*from.h2)//h)for x=0,w-1 do
local sx=math.min(from.w-1,(x*from.w)//w)
local at=(sy*from.w+sx)*2+1
out[#out+1]=string.sub(from.layer,at,at+1)end
end
return table.concat(out)end
function G.graft(r,cW,from,what)if r==nil then return nil end
local c={}for k,v in pairs(cW or{mode=0})do c[k]=v end
from=from or{mode=0}
local whole=what=="all"
local bQ,bB,cw=G.layers(from)if whole or what=="colour"then
c.mode,c.h,c.s,c.v,c.rgb,c.k=0,nil,nil,nil,nil,nil
if bQ then c.mode,c.h,c.s,c.v,c.rgb,c.k=from.mode,from.h,from.s,from.v,from.rgb,from.k end
end
if whole or what=="paint"then
local o=N().original(r.name)
local w,h=o~=nil and o.w or r.w,o~=nil and o.h or r.h
if bB and G.paintable(r)then
c.layer,c.w,c.h2=G.fit_layer(from,w,h),w,h
elseif whole or bB then
c.layer,c.w,c.h2=nil,nil,nil
end
end
if whole or what=="swap"then
local _,bR=N().rows()
local s=cw and bR[from.src]or nil
if s~=nil and N().leader(s)~=N().leader(r)then
c.src,c.copy,c.copyKey=from.src,from.copy,from.copyKey
elseif whole then
c.src,c.copy,c.copyKey=nil,nil,nil
end
end
if G.empty(c)then return nil end
return c
end
function G.family(r)
local out={}if r==nil then return out end
local cx=N().leader(r)for _,it in ipairs(G.items())do
if it.folder==r.folder and it~=cx then out[#out+1]=it end
end
return out
end
G.scaledOf=G.scaledOf or{}G.scaledCount=G.scaledCount or 0
function G.scaled(name,o,w,h)if o.w==w and o.h==h then return o.px end
local key=name..":"..w.."x"..h
local had=G.scaledOf[key]if had~=nil then return had end
if G.scaledCount>=64 then G.scaledOf,G.scaledCount={},0 end
local out,cy,px={},string.char,o.px
for y=0,h-1 do
local y0=y*o.h//h
local y1=math.max(y0+1,(y+1)*o.h//h)for x=0,w-1 do
local x0=x*o.w//w
local x1=math.max(x0+1,(x+1)*o.w//w)
local sr,sg,sb,sa,n=0,0,0,0,0
for yy=y0,y1-1 do
for xx=x0,x1-1 do
local i=(yy*o.w+xx)*4+1
local dc,dd,de,df=string.byte(px,i,i+3)sr,sg,sb,sa,n=sr+dc,sg+dd,sb+de,sa+df,n+1
end
end
out[#out+1]=cy(sr//n,sg//n,sb//n,sa//n)end
end
local bytes=table.concat(out)G.scaledOf[key]=bytes
G.scaledCount=G.scaledCount+1
return bytes
end
function G.base_of(r,a9,o)if a9.src==nil then return o.px end
local _,bS=N().rows()
local s=bS[a9.src]if s==nil then return o.px end
local mine=N().members(N().leader(r))
local ba=N().members(N().leader(s))
local k=1
for i,m in ipairs(mine)do if m==r then k=i end end
local frame=ba[(k-1)%#ba+1]or s
local so=N().original(frame.name)if so==nil then return o.px end
if a9.copy~=nil then
local c=G.flat(a9.copy)
local cz=a9.copyKey or N().hash(G.encode(c))
local key=frame.name.."#"..tostring(cz)
local bb=G.scaledOf[key]if bb==nil then
bb=G.picture(frame,c)if bb==nil then return o.px end
if G.scaledCount>=64 then G.scaledOf,G.scaledCount={},0 end
G.scaledOf[key]=bb
G.scaledCount=G.scaledCount+1
end
return G.scaled(key,{w=so.w,h=so.h,px=bb},o.w,o.h)end
return G.scaled(frame.name,so,o.w,o.h)end
function G.picture(r,aO)
local o=N().original(r.name)if o==nil then return nil end
local out,dg,cA,byte={},G.base_of(r,aO,o),string.char,N().byte
local cn=aO.layer~=nil and aO.w==o.w and aO.h2==o.h
local i=0
for y=0,o.h-1 do
for x=0,o.w-1 do
local dh,di,dj,cB=string.byte(dg,i*4+1,i*4+4)
local nr,ng,nb=G.texel(aO,dh,di,dj)if cn then
local lr,lg,lb,la=G.layer_at(aO,x,y)if la>0 then nr,ng,nb,cB=lr,lg,lb,math.max(cB,255)end
end
i=i+1
out[i]=cA(byte(nr),byte(ng),byte(nb),cB)end
end
return table.concat(out),o.w,o.h
end
G.have=G.have or{}G.queue=G.queue or{}G.built=G.built or{}
function G.rebuild(bT)
local r=G.item(bT)if r==nil then return end
for _,m in ipairs(N().members(r))do
G.queue[#G.queue+1]={row=m,item=bT}end
end
function G.in_force()if G.peek==true then return false end
local dl=OF.groups
if dl~=nil and type(dl.free_here)=="function"and not dl.free_here()then return false end
return true
end
function G.build_some()
local n=0
while n<G.BUILD_PER_FRAME and#G.queue>0 do
local bd=table.remove(G.queue,1)
local h=G.have[bd.item]
local name=bd.row.name
if h==nil then
N().claim("editor",name,nil)G.built[name]=nil
else
local file=string.format("of_tx_%.0f_%08x.tex",bd.row.i,N().hash(h.bytes))
local aF=N().made[file]if aF==nil then
local ct,w,hh=G.picture(bd.row,h.rec)aF=ct~=nil and N().make(file,w,hh,ct,name)or nil
n=n+1
end
if aF then
G.built[name]={info=aF,item=bd.item}if G.showing then N().claim("editor",name,aF)end
end
end
end
end
function G.follow_rounds()
local on=G.in_force()if on==G.showing then return end
G.showing=on
if on then
for name,b in pairs(G.built)do N().claim("editor",name,b.info)end
else
N().release_all("editor")end
end
function G.show(aG,bytes,ver)
local r=G.item(aG)if r==nil then return false end
if bytes==nil or bytes==""then
if G.have[aG]==nil then return true end
G.have[aG]=nil
else
local ok,cu=pcall(G.decode,bytes)if not ok or cu==nil then return false end
G.have[aG]={rec=cu,ver=ver or 0,bytes=bytes}end
G.rebuild(aG)G.changed=(G.changed or 0)+1
return true
end
function G.edit_of(cC)
local h=G.have[cC]return h~=nil and h.rec or nil
end
G.setVer=G.setVer or 0
G.nextVer=G.nextVer or 0
G.presets=G.presets or{}G.presetVer=G.presetVer or{}
local function am(cD)
local cE=G.setVer
G.setVer=(G.setVer%65535)+1
G.dirtyAt=now()G.tell_all(cD,cE)end
function G.keep_preset(aU,bytes)
local list=G.presets[aU]or{}
local bU=N().hash(bytes)for i=#list,1,-1 do if list[i].hash==bU then table.remove(list,i)end end
table.insert(list,1,{bytes=bytes,hash=bU})while#list>G.PRESETS do table.remove(list)end
G.presets[aU]=list
G.presetVer[aU]=((G.presetVer[aU]or 0)%65535)+1
end
function G.host_drop(aH,bytes)if not OF.util.is_host()then return false,"Only the host sets these."end
local list=G.presets[aH]
local cF=N().hash(bytes or"")
local bV=false
for i=#(list or{}),1,-1 do
if list[i].hash==cF then table.remove(list,i)bV=true end
end
if not bV then return false,"That preset is gone already."end
if#list==0 then G.presets[aH]=nil end
G.presetVer[aH]=((G.presetVer[aH]or 0)%65535)+1
am(aH)return true
end
function G.host_set(ai,bytes,co)if not OF.util.is_host()then return false,"Only the host sets these."end
if G.item(ai)==nil then return false,"No such texture."end
if bytes~=""then
local ok,bC=pcall(G.decode,bytes)if not ok or bC==nil then return false,"That edit could not be read."end
if G.empty(bC)then bytes=""end
if bC.src~=nil then
local _,bW=N().rows()
local cX,why=G.swap_ok(G.item(ai),bW[bC.src])if not cX then return false,why end
end
end
if bytes==""then
if G.have[ai]==nil then return true,"same"end
G.show(ai,nil)else
local h=G.have[ai]if h~=nil and h.bytes==bytes then return true,"same"end
G.nextVer=(G.nextVer%65535)+1
G.show(ai,bytes,G.nextVer)end
if not co then am(ai)end
return true
end
function G.host_set_many(bE)if not OF.util.is_host()then return false,"Only the host sets these."end
local moved,why,failed=0,nil,{}for _,e in ipairs(bE or{})do
local ok,w=G.host_set(e.item,e.bytes,true)if ok and w~="same"then moved=moved+1
elseif not ok then why,failed[#failed+1]=w,e.item end
end
if moved>0 then am(nil)end
if moved==0 and why~=nil then return false,why,0,failed end
return true,nil,moved,failed
end
function G.host_keep(br,bytes)if not OF.util.is_host()then return false,"Only the host sets these."end
if G.item(br)==nil then return false,"No such texture."end
local ok,cv=pcall(G.decode,bytes)if bytes==""or not ok or cv==nil or G.empty(cv)then return false,"Nothing to keep yet."end
G.keep_preset(br,bytes)am(br)return true
end
function G.may()return OF.util.asks(OF.perms,"can")and OF.perms.can("texedit")end
function G.set(bs,bX)if not G.may()then return false,"Your rank cannot do that.","texedit"end
local bytes=(bX==nil or G.empty(bX))and""or G.encode(bX)if OF.util.is_host()then return G.host_set(bs,bytes)end
G.show(bs,bytes~=""and bytes or nil,-1)return G.send_put(bs,bytes)end
function G.apply_preset(aV,k)
local list=G.presets_of(aV)
local p=list~=nil and list[k]or nil
if p==nil then return false,"No such preset."end
if not G.may()then return false,"Your rank cannot do that."end
if OF.util.is_host()then return G.host_set(aV,p.bytes)end
G.show(aV,p.bytes,-1)return G.send_put(aV,p.bytes)end
function G.reset(cG)return G.set(cG,nil)end
function G.set_many(list)if not G.may()then return false,"Your rank cannot do that.","texedit"end
local R={}for _,e in ipairs(list or{})do
if G.item(e.item)~=nil then
R[#R+1]={item=e.item,bytes=(e.rec==nil or G.empty(e.rec))and""or G.encode(e.rec)}end
end
if#R==0 then return false,"Nothing to change."end
if OF.util.is_host()then return G.host_set_many(R)end
local bt={string.pack("<I2",#R)}for _,e in ipairs(R)do bt[#bt+1]=string.pack("<I2s4",e.item,e.bytes)end
local ok,why=G.send_put(0,table.concat(bt),G.OP_MANY)if not ok then return false,why end
for _,e in ipairs(R)do G.show(e.item,e.bytes~=""and e.bytes or nil,-1)end
return true,"asked"end
function G.read_many(whole)
local n,at=string.unpack("<I2",whole,1)
local out={}for _=1,n do
local bY,bytes
bY,bytes,at=string.unpack("<I2s4",whole,at)out[#out+1]={item=bY,bytes=bytes}end
return out
end
function G.keep(bZ,b_)if not G.may()then return false,"Your rank cannot do that."end
if b_==nil or G.empty(b_)then return false,"Nothing to keep yet."end
local bytes=G.encode(b_)if OF.util.is_host()then return G.host_keep(bZ,bytes)end
return G.send_put(bZ,bytes,G.OP_KEEP)end
function G.drop(bu,k)if not G.may()then return false,"Your rank cannot do that."end
local list=G.presets_of(bu)
local p=list~=nil and list[k]or nil
if p==nil then return false,"No such preset."end
if OF.util.is_host()then return G.host_drop(bu,p.bytes)end
table.remove(list,k)return G.send_put(bu,p.bytes,G.OP_DROP)end
function G.count()
local n=0
for _ in pairs(G.have)do n=n+1 end
return n
end
G.clientPresets=G.clientPresets or{}
function G.presets_of(ao)if OF.util.is_host()then return G.presets[ao]or{}end
local X=G.clientPresets[ao]
local want=G.digestPresets~=nil and G.digestPresets[ao]or nil
if want~=nil and(X==nil or X.ver~=want.ver)and(X==nil or now()-(X.askedAt or 0)>60)then
G.clientPresets[ao]={ver=X~=nil and X.ver or-1,list={},askedAt=now()}
local aW={}for k=1,want.n do aW[#aW+1]=k end
G.send_want({{item=ao,slots=aW}})X=G.clientPresets[ao]end
return X~=nil and X.list or{}end
local function J()return OF.traffic end
local function kind()return J()~=nil and J().KIND_TEXEDIT or nil end
local function aI(b0,b1)
local dm=J()
local tag=dm~=nil and dm.tag~=nil and dm.tag(b1,b0)or nil
if tag==nil then return nil end
return b0..string.pack("<I4",tag)end
local function checked(bytes,bf)if bf==nil then error("no pass")end
local b2=string.sub(bytes,1,#bytes-4)if J().tag(bf,b2)~=string.unpack("<I4",bytes,#bytes-3)then
J().forged=(J().forged or 0)+1
error("bad tag")end
return b2
end
G.lanes=G.lanes or{}G.queued=G.queued or 0
G.laneAt=G.laneAt or 0
function G.pending()return G.queued end
local function ap(cY,bytes,key,part)
local aJ=G.lanes[cY]if aJ==nil then
aJ={}G.lanes[cY]=aJ
end
aJ[#aJ+1]=part or{bytes=bytes,key=key}G.queued=G.queued+1
end
local function ab(cZ,key)
local aX=G.lanes[cZ]if key==nil or aX==nil or aX[1]==nil then return end
local keep={}for _,e in ipairs(aX)do
if e.key~=key then keep[#keep+1]=e end
end
G.queued=G.queued-(#aX-#keep)G.lanes[cZ]=keep
end
G.supersede=ab
local function aA()
local c_=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
return c_~=nil and c_.globalIndex or 0
end
local function T(c0,bg,aP,cH,key)
local parts=math.max(1,(#aP+G.PART-1)//G.PART)if parts>255 then return false end
if bg==nil or J()==nil or J().tag==nil then return false end
ab(c0,key)for p=0,parts-1 do
ap(c0,nil,key,{key=key,secret=bg,head=cH(p,parts),payload=aP,from=p*G.PART+1,to=(p+1)*G.PART})end
return true
end
G.parts_to=T
function G.wire_bytes(e)if e.bytes~=nil then return e.bytes end
return aI(e.head..string.sub(e.payload,e.from,e.to),e.secret)end
local function aQ()for i=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[i]if np~=nil and np.connected and np.globalIndex==0 then return i end
end
return nil
end
function G.send_some()
local bD=MAX_PLAYERS or 16
for _=1,G.SEND_PER_FRAME do
if G.queued<=0 then return end
local b3,aY
for step=1,bD do
local at=(G.laneAt+step)%bD
local l=G.lanes[at]if l~=nil and l[1]~=nil then b3,aY=at,l break end
end
if aY==nil then G.queued=0 return end
G.laneAt=b3
local c1=gNetworkPlayers~=nil and gNetworkPlayers[b3]or nil
if c1~=nil and not c1.connected then
G.queued=G.queued-#aY
G.lanes[b3]=nil
else
local first=table.remove(aY,1)G.queued=G.queued-1
local bytes=G.wire_bytes(first)if J()~=nil and bytes~=nil then J().put_bytes(b3,bytes,true,"texedit")end
end
end
end
local function ah(op,cI,key)if OF.util.is_host()or kind()==nil then return false,"No host to ask yet - try again in a second."end
local bh=J().my_pass~=nil and J().my_pass()or nil
local cJ=aQ()if bh==nil or cJ==nil then return false,"No host to ask yet - try again in a second."end
local bytes=aI(string.pack("<I1I1I1",kind(),op,aA())..cI,bh)if bytes==nil then return false,"No host to ask yet - try again in a second."end
ab(cJ,key)ap(cJ,bytes,key)return true
end
function G.send_ask()G.askedAt=now()return ah(G.OP_ASK,string.pack("<I2",G.setVer),"a")end
function G.send_want(want)
local aq={}for _,w in ipairs(want)do
for _,s in ipairs(w.slots)do aq[#aq+1]=string.pack("<I2I1",w.item,s)end
end
if#aq==0 then return true end
for i=1,#aq,300 do
ah(G.OP_WANT,table.concat(aq,"",i,math.min(#aq,i+299)))end
return true
end
G.putSeq=G.putSeq or 0
function G.send_put(b4,bytes,op)if kind()==nil then return false,"No host to ask yet - try again in a second."end
local bi=J().my_pass~=nil and J().my_pass()or nil
local c2=aQ()if bi==nil or c2==nil then return false,"No host to ask yet - try again in a second."end
G.putSeq=(G.putSeq%65535)+1
local seq,g=G.putSeq,aA()
local key=(op==nil or op==G.OP_PUT)and("p"..b4)or nil
local ok=T(c2,bi,bytes,function(p,n)return string.pack("<I1I1I1I2I2I1I1",kind(),op or G.OP_PUT,g,seq,b4,p,n)end,key)if not ok then return false,"That picture is too big to send."end
return true,"asked"end
function G.tell_all(aK,b5)if not OF.util.is_host()or kind()==nil or J()==nil then return end
local b6=""if aK~=nil and b5~=nil then
local h=G.have[aK]b6=string.pack("<I2I2I2I4I2I1",b5,aK,h~=nil and math.max(0,h.ver)or 0,h~=nil and N().hash(h.bytes)or 0,G.presetVer[aK]or 0,#(G.presets[aK]or{}))end
for cK=1,(MAX_PLAYERS or 16)-1 do
local c3=gNetworkPlayers[cK]
local bj=c3~=nil and c3.connected and J().pass_of_local~=nil and J().pass_of_local(cK)or nil
if bj~=nil then
local bytes=aI(string.pack("<I1I1I2",kind(),G.OP_BUMP,G.setVer)..b6,bj)if bytes~=nil then ap(cK,bytes)end
end
end
end
function G.send_digest(c4)
local bk=J().pass_of_local(c4)if bk==nil then return end
local av={}
local items={}for cL in pairs(G.have)do items[cL]=true end
for cM in pairs(G.presets)do items[cM]=true end
for aZ in pairs(items)do
local h=G.have[aZ]
local list=G.presets[aZ]or{}av[#av+1]=string.pack("<I2I2I2I1",aZ,h~=nil and math.max(0,h.ver)or 0,G.presetVer[aZ]or 0,#list)end
local bF=table.concat(av)T(c4,bk,bF,function(p,n)return string.pack("<I1I1I2I1I1",kind(),G.OP_DIGEST,G.setVer,p,n)end,"d")end
function G.send_rec(c5,aL,a_)
local bl=J().pass_of_local(c5)if bl==nil then return end
local bytes,ver="",0
if a_==0 then
local h=G.have[aL]if h==nil then return end
bytes,ver=h.bytes,math.max(0,h.ver)else
local p=(G.presets[aL]or{})[a_]if p==nil then return end
bytes,ver=p.bytes,G.presetVer[aL]or 0
end
T(c5,bl,bytes,function(p,n)return string.pack("<I1I1I2I1I2I1I1",kind(),G.OP_REC,aL,a_,ver,p,n)end,"r"..aL..":"..a_)end
G.incoming=G.incoming or{}G.INCOMING_MOST=128
G.incomingN=G.incomingN or 0
local function aM(key,part,parts,piece)
local got=G.incoming[key]if got==nil or got.total~=parts then
if got==nil then
if G.incomingN>=G.INCOMING_MOST then
local aN,a0
for k,g in pairs(G.incoming)do
if a0==nil or g.at<a0 then aN,a0=k,g.at end
end
if aN~=nil then G.incoming[aN]=nil G.incomingN=G.incomingN-1 end
end
G.incomingN=G.incomingN+1
end
got={total=parts,n=0,pieces={},at=now()}G.incoming[key]=got
end
if part>=parts then error("parts")end
if got.pieces[part]==nil then
got.pieces[part]=piece
got.n=got.n+1
end
if got.n<parts then return nil end
G.incoming[key]=nil
G.incomingN=G.incomingN-1
local all={}for i=0,parts-1 do all[#all+1]=got.pieces[i]end
return table.concat(all)end
function G.on_bytes(bytes,at)
local op
op,at=string.unpack("<I1",bytes,at)if OF.util.is_host()then
local g
g,at=string.unpack("<I1",bytes,at)
local b7=OF.util.asks(OF.pass,"of")and OF.pass.of(g)or nil
local a1=checked(bytes,b7)
local li=OF.util.local_from_global(g)if li==nil or li==0 then error("who")end
if op==G.OP_ASK then
G.send_digest(li)elseif op==G.OP_WANT then
while at+2<=#a1 do
local b8,b9
b8,b9,at=string.unpack("<I2I1",a1,at)G.send_rec(li,b8,b9)end
elseif op==G.OP_PUT or op==G.OP_KEEP or op==G.OP_DROP or op==G.OP_MANY then
local aw=OF.perms.tier(li)>=OF.perms.required("texedit",li)
local seq,ax,part,parts
seq,ax,part,parts,at=string.unpack("<I2I2I1I1",a1,at)
local whole=aM("p"..g..":"..seq,part,parts,string.sub(a1,at))if whole==nil then return true end
if op==G.OP_MANY then
local ca,aR=pcall(G.read_many,whole)if not ca then error("many")end
if not aw then
G.refuse(g)for _,e in ipairs(aR)do G.send_rec_or_none(li,e.item)end
return true
end
local _,_,_,failed=G.host_set_many(aR)for _,cN in ipairs(failed or{})do G.send_rec_or_none(li,cN)end
return true
end
if op==G.OP_KEEP or op==G.OP_DROP then
if not aw then G.refuse(g)elseif op==G.OP_KEEP then G.host_keep(ax,whole)else G.host_drop(ax,whole)end
return true
end
if not aw then
G.refuse(g)G.send_rec_or_none(li,ax)return true
end
local ok=G.host_set(ax,whole)if not ok then G.send_rec_or_none(li,ax)end
else
error("op")end
return true
end
local cb=J().my_pass~=nil and J().my_pass()or nil
local ay=checked(bytes,cb)if op==G.OP_BUMP then
local ver
ver,at=string.unpack("<I2",ay,at)if ver~=G.setVer and not G.take_bump(ver,ay,at)then G.send_ask()end
elseif op==G.OP_DIGEST then
local ver,part,parts
ver,part,parts,at=string.unpack("<I2I1I1",ay,at)G.lastInAt=now()
local whole=aM("d"..ver,part,parts,string.sub(ay,at))if whole==nil then return true end
G.take_digest(ver,whole)elseif op==G.OP_REC then
local ad,a2,ver,part,parts
ad,a2,ver,part,parts,at=string.unpack("<I2I1I2I1I1",ay,at)G.lastInAt=now()
local whole=aM("r"..ad..":"..a2..":"..ver,part,parts,string.sub(ay,at))if whole==nil then return true end
if a2==0 then
local h=G.have[ad]if h~=nil and G.older(ver,h.ver)then return true end
G.show(ad,whole~=""and whole or nil,ver)
local e=G.expect~=nil and G.expect[ad]or nil
if e~=nil and(ver==0 or not G.older(ver,e))then G.expect[ad]=nil end
else
local bw=G.clientPresets[ad]or{list={}}G.clientPresets[ad]=bw
bw.list[a2]={bytes=whole,hash=N().hash(whole)}bw.ver=ver
end
else
error("op")end
return true
end
function G.send_rec_or_none(cO,a3)if G.have[a3]~=nil then
G.send_rec(cO,a3,0)else
local bn=J().pass_of_local(cO)if bn==nil then return end
T(cO,bn,"",function(p,n)return string.pack("<I1I1I2I1I2I1I1",kind(),G.OP_REC,a3,0,0,p,n)end,"r"..a3..":0")end
end
function G.refuse(g)if OF.util.asks(OF.notify,"send_to")then OF.notify.send_to(g,"Your rank cannot do that.","bad",5)end
end
function G.older(a,b)if a==nil or b==nil or a<=0 or b<=0 or a==b then return false end
return(b-a)%65535<32768
end
local function ak(cP,v)
local e=G.expect~=nil and G.expect[cP]or nil
if e~=v or G.lastInAt==nil then return false end
return now()-G.lastInAt<=G.ASK_EVERY*30
end
function G.take_bump(ver,cc,at)if not G.digested or at+12>#cc then return false end
local cQ,U,iv,cR,dn,pn=string.unpack("<I2I2I2I4I2I1",cc,at)if cQ~=G.setVer or G.item(U)==nil then return false end
G.setVer=ver
local h=G.have[U]G.expect=G.expect or{}if iv==0 then
if h~=nil then G.show(U,nil)end
G.expect[U]=nil
elseif h==nil or h.ver~=iv then
if h~=nil and h.ver==-1 and N().hash(h.bytes)==cR then
h.ver=iv
G.expect[U]=nil
elseif not ak(U,iv)then
if next(G.expect)==nil then G.expectAt=now()end
G.expect[U]=iv
G.send_want({{item=U,slots={0}}})end
end
if pn>0 then
G.digestPresets[U]={ver=dn,n=pn}else
G.digestPresets[U]=nil
G.clientPresets[U]=nil
end
return true
end
G.digestPresets=G.digestPresets or{}
function G.take_digest(ver,whole)
local bo,want={},{}
local at=1
G.digestPresets={}
local bp={}while at+6<=#whole do
local aj,v,pv,n
aj,v,pv,n,at=string.unpack("<I2I2I2I1",whole,at)if v>0 then
bo[aj]=true
local h=G.have[aj]if h==nil or h.ver~=v then
bp[aj]=v
if not ak(aj,v)then want[#want+1]={item=aj,slots={0}}end
end
end
if n>0 then G.digestPresets[aj]={ver=pv,n=n}end
end
for cd in pairs(G.clientPresets)do
if G.digestPresets[cd]==nil then G.clientPresets[cd]=nil end
end
for ce in pairs(G.have)do
if not bo[ce]then G.show(ce,nil)end
end
G.setVer=ver
G.digested=true
G.expect=bp
G.expectAt=now()G.send_want(want)end
local function cf()return(OF.fsb.fs(true))end
function G.serialize()
local out={G.FILE_MAGIC}
local items={}for cS in pairs(G.have)do items[cS]=true end
for cT in pairs(G.presets)do items[cT]=true end
local list={}for cU in pairs(items)do list[#list+1]=cU end
table.sort(list)for _,bx in ipairs(list)do
local r=G.item(bx)if r~=nil then
local h=G.have[bx]
local aS=G.presets[bx]or{}out[#out+1]=string.pack("<s1s2I1",r.name,h~=nil and h.bytes or"",#aS)for _,p in ipairs(aS)do out[#out+1]=string.pack("<s2",p.bytes)end
end
end
return table.concat(out)end
function G.deserialize(data)if type(data)~="string"or string.sub(data,1,#G.FILE_MAGIC)~=G.FILE_MAGIC then return 0 end
local _,cg=N().rows()
local at,n=#G.FILE_MAGIC+1,0
while at<=#data do
local name,az,count
name,az,count,at=string.unpack("<s1s2I1",data,at)
local ae={}for _=1,count do
local b
b,at=string.unpack("<s2",data,at)ae[#ae+1]={bytes=b,hash=N().hash(b)}end
local r=cg[name]
local a4=r~=nil and N().leader(r)or nil
if a4~=nil then
if#ae>0 then
G.presets[a4.i]=ae
G.presetVer[a4.i]=1
end
if az~=""then
G.nextVer=(G.nextVer%65535)+1
if G.show(a4.i,az,G.nextVer)then n=n+1 end
end
end
end
return n
end
function G.load()if G.isLoaded or not OF.util.is_host()then return end
G.isLoaded=true
local c6=OF.fsb.fs(false)if c6==nil then return end
local f=opt("mod_fs_get_file",nil,c6,G.FILE)if f==nil then return end
pcall(function()f:set_text_mode(false)end)pcall(function()f:rewind()end)
local ok,data=pcall(function()return f:read_bytes(f.size)end)if ok then
local good,n=pcall(G.deserialize,data)if good and(n or 0)>0 then am()end
end
end
function G.flush()
local wrote=G.write()if wrote~=true then return false end
return OF.fsb.mark("texedit")end
function G.write()if not OF.util.is_host()or G.dirtyAt==nil or not G.isLoaded then return nil end
G.dirtyAt=nil
local fs=cf()if fs==nil then return false end
local data=G.serialize()
local f=opt("mod_fs_get_file",nil,fs,G.FILE)if data==G.FILE_MAGIC then
if f~=nil then opt("mod_fs_delete_file",nil,fs,G.FILE)end
else
if f==nil then f=opt("mod_fs_create_file",nil,fs,G.FILE,false)end
if f==nil then return false end
pcall(function()f:set_text_mode(false)end)pcall(function()f:set_compression(6)end)pcall(function()f:rewind()end)
local size=tonumber(f.size)or 0
if size>0 then pcall(function()f:erase(size)end)end
pcall(function()f:rewind()end)pcall(function()f:write_bytes(data)end)end
return true
end
OF.fsb.register("texedit",function()return G.write()end)G.frame=0
function G.update()if G.queue[1]~=nil then G.build_some()end
if G.queued>0 then G.send_some()end
G.frame=G.frame+1
if G.frame%10~=0 then return end
G.follow_rounds()
local t=get_global_timer~=nil and get_global_timer()or 0
if OF.util.is_host()then
if not G.isLoaded and OF.util.asks(OF.retint,"rows")then G.load()end
if G.dirtyAt~=nil and t-G.dirtyAt>G.SAVE_AFTER then G.flush()end
else
local ch=G.askedAt==nil
local cp=math.max(G.askedAt or 0,G.lastInAt or 0)if not ch and t-cp>G.ASK_EVERY*30 then
ch=not G.digested
or(G.expect~=nil and next(G.expect)~=nil
and t-math.max(G.expectAt or 0,G.lastInAt or 0)>G.ASK_EVERY*30)end
if ch and J()~=nil and J().my_pass~=nil and J().my_pass()~=nil then G.send_ask()end
end
if G.frame%300==0 then
for key,got in pairs(G.incoming)do
if t-got.at>900 then G.incoming[key]=nil G.incomingN=G.incomingN-1 end
end
end
end
hook_event(HOOK_UPDATE,function()G.update()end,{group="any"})hook_event(HOOK_ON_LEVEL_INIT,function()G.follow_rounds()end,{group="any"})G.PRIME_MOST=4096
G.PRIME_BUDGET=1.5
function G.someone_here()for i=1,(MAX_PLAYERS or 16)-1 do
local c7=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
if c7~=nil and c7.connected then return true end
end
return false
end
function G.prime()if OF.util.is_host()and not G.isLoaded and OF.util.asks(OF.retint,"rows")then G.load()end
G.follow_rounds()
local al=0
local a5=clock_elapsed_f64 or clock_elapsed
local t0=(G.someone_here()and a5~=nil)and a5()or nil
while G.queue[1]~=nil and al<G.PRIME_MOST do
G.build_some()al=al+1
if t0~=nil and a5()-t0>G.PRIME_BUDGET then break end
end
return al
end
hook_event(HOOK_ON_MODS_LOADED,function()if OF.traffic~=nil and OF.traffic.KIND_TEXEDIT~=nil then OF.traffic.on_kind(OF.traffic.KIND_TEXEDIT,G.on_bytes)end
end,{group="any"})hook_event(HOOK_ON_EXIT,function()G.flush()end,{group="any"})
function G.reset_options()if not OF.util.is_host()then return false end
local n=0
for cV in pairs(G.have)do
G.show(cV,nil)n=n+1
end
if n>0 then am()end
return n>0
end
