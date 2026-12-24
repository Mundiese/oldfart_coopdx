OF=OF or{}
OF.soundedit=OF.soundedit or{}
local G=OF.soundedit
G.PERM="soundedit"G.FILE="of_soundedit.sav"G.MINE_FILE="of_soundmine.sav"G.FILE_MAGIC="OFSE1"G.MINE_MOST=8
G.POOL_MOST=4
G.PITCH_MOST=12
G.REPLAYS_PER_FRAME=12
G.LOOP_GAP=15
G.ASK_EVERY=4
G.SAVE_AFTER=60
G.PART=900
G.SEND_PER_FRAME=2
G.PREVIEW_HOLD=50
G.OP_ASK,G.OP_SET,G.OP_BUMP,G.OP_PUT,G.OP_RESETALL=1,2,3,4,5
G.FLAGS={{id="far",name="Carries far",help="as loud far away as close by",bit=0x1000000},{id="heard",name="Always heard",help="never left out for a closer sound",bit=0x4000000},{id="wobble",name="Wobble",help="its pitch shivers while it plays",bit=0x2000000},{id="steady",name="Steady pitch",help="distance and speed never bend its pitch",bit=0x8000000},{id="dry",name="No echo",help="the level's reverb left off",bit=0x20},{id="duck",name="Ducks the music",help="the music goes quieter while it plays",bit=0x10},}
local function opt(name,fallback,...)return OF.util.optional(name,fallback,...)end
local ao=OF.bind("get_global_timer",0)
local function now()return ao()or 0 end
local function SL()return OF.soundlist end
local function U(bits)return((bits>>20)&0xF00)|((bits>>16)&0xFF)end
G.key_of=U
function G.index()if G.byKey~=nil then return G.byKey end
local aG,bs={},{}for i,s in ipairs(SL().S)do
local bits=s[4]
local key=U(bits)aG[key]={i=i,bits=bits,tab=s[3],discrete=(bits&0x80)~=0,key=key}end
for _,name in ipairs(SL().TERRAIN)do
for i,s in ipairs(SL().S)do
if s[1]==name then
local base=U(s[4])for t=0,7 do bs[base+t]=base end
aG[base].terrain=true
break
end
end
end
local bits={}for _,f in ipairs(G.FLAGS)do bits[#bits+1]=f.bit end
G.flagBits=bits
G.fam=bs
G.byKey=aG
return aG
end
function G.sound(key)return G.index()[key]end
function G.voice_line(line)return SL().V[line+1]end
function G.voice_count()return#SL().V end
local function aD(byte)
local m=0
for k,b in ipairs(G.flagBits or{})do
if(byte>>(k-1))&1==1 then m=m|b end
end
return m
end
G.mask_of=aD
G.rules=G.rules or{}G.voice=G.voice or{}G.glob=G.glob or{pitch=0,fset=0,fclr=0,quiet=0}G.ver=G.ver or 0
G.changedAt=G.changedAt or 0
local function P(r)return r==nil or(not r.mute and r.swap==nil and(r.pool==nil or#r.pool==0)and(r.pitch or 0)==0
and(r.fset or 0)==0 and(r.fclr or 0)==0)end
local function O(v)return v==nil or(not v.mute and v.swap==nil and(v.pitch or 0)==0)end
local function R(r)if r~=nil and r.swap==nil then r.tpitch,r.tfset,r.tfclr=nil,nil,nil end
if r~=nil and(r.tpitch or 0)==0 then r.tpitch=nil end
if r~=nil and(r.tfset or 0)==0 and(r.tfclr or 0)==0 then r.tfset,r.tfclr=nil,nil end
return r
end
G.no_take=R
local function ad(g)return(g.pitch or 0)==0 and(g.fset or 0)==0 and(g.fclr or 0)==0 and(g.quiet or 0)==0 end
G.empty_rule,G.empty_voice,G.plain_glob=P,O,ad
function G.count()
local n=0
for _ in pairs(G.rules)do n=n+1 end
for _ in pairs(G.voice)do n=n+1 end
return n
end
function G.is_plain()return next(G.rules)==nil and next(G.voice)==nil and ad(G.glob)end
local function bq(r,bA)
local g=G.glob
local s,c=g.fset or 0,g.fclr or 0
if bA and r~=nil then
local ts,tc=r.tfset or 0,r.tfclr or 0
s,c=(s&~tc)|ts,(c&~ts)|tc
end
local rs,rc=r~=nil and r.fset or 0,r~=nil and r.fclr or 0
s,c=(s&~rc)|rs,(c&~rs)|rc
return aD(s),aD(c)end
local aw,ax,aS,ai,aN,ay=1,2,4,8,16,32
local function ap(key,r)if P(r)then return string.pack("<I1I2I1",1,key,0)end
local kind,T=0,{}if r.mute then kind=kind|aw end
if r.swap~=nil then kind=kind|ax T[#T+1]=string.pack("<I2",r.swap)end
if r.pool~=nil and#r.pool>0 then
kind=kind|aS
T[#T+1]=string.pack("<I1",#r.pool)for _,k in ipairs(r.pool)do T[#T+1]=string.pack("<I2",k)end
end
if(r.pitch or 0)~=0 then kind=kind|ai T[#T+1]=string.pack("<i1",r.pitch)end
if(r.fset or 0)~=0 or(r.fclr or 0)~=0 then
kind=kind|aN
T[#T+1]=string.pack("<I1I1",r.fset or 0,r.fclr or 0)end
if r.swap~=nil and((r.tpitch or 0)~=0 or(r.tfset or 0)~=0 or(r.tfclr or 0)~=0)then
kind=kind|ay
T[#T+1]=string.pack("<i1I1I1",r.tpitch or 0,r.tfset or 0,r.tfclr or 0)end
return string.pack("<I1I2I1",1,key,kind)..table.concat(T)end
local function ah(line,v)if O(v)then return string.pack("<I1I1I1",2,line,0)end
local kind,aq=0,""if v.mute then kind=kind|aw end
if v.swap~=nil then kind=kind|ax aq=aq..string.pack("<I1",v.swap)end
if(v.pitch or 0)~=0 then kind=kind|ai aq=aq..string.pack("<i1",v.pitch)end
if v.swap~=nil and(v.tpitch or 0)~=0 then kind=kind|ay aq=aq..string.pack("<i1",v.tpitch)end
return string.pack("<I1I1I1",2,line,kind)..aq
end
local function av(g)return string.pack("<I1i1I1I1I1",3,g.pitch or 0,g.fset or 0,g.fclr or 0,g.quiet or 0)end
G.enc_rule,G.enc_voice,G.enc_glob=ap,ah,av
function G.encode(rules,aH,glob)rules,aH,glob=rules or G.rules,aH or G.voice,glob or G.glob
local out={av(glob)}
local keys={}for key in pairs(rules)do keys[#keys+1]=key end
table.sort(keys)for _,key in ipairs(keys)do out[#out+1]=ap(key,rules[key])end
local lines={}for line in pairs(aH)do lines[#lines+1]=line end
table.sort(lines)for _,line in ipairs(lines)do out[#out+1]=ah(line,aH[line])end
return table.concat(out)end
local function J(p)return math.max(-G.PITCH_MOST,math.min(G.PITCH_MOST,p or 0))end
function G.decode(bytes)
local by=G.index()
local out={rules={},voice={},glob=nil}
local at=1
local aT=G.voice_count()while at<=#bytes do
local t
t,at=string.unpack("<I1",bytes,at)if t==1 then
local key,kind
key,kind,at=string.unpack("<I2I1",bytes,at)
local r={mute=kind&aw~=0}if kind&ax~=0 then r.swap,at=string.unpack("<I2",bytes,at)end
if kind&aS~=0 then
local n
n,at=string.unpack("<I1",bytes,at)if n>G.POOL_MOST then error("pool")end
r.pool={}for _=1,n do
local k
k,at=string.unpack("<I2",bytes,at)if by[k]~=nil then r.pool[#r.pool+1]=k end
end
end
if kind&ai~=0 then r.pitch,at=string.unpack("<i1",bytes,at)r.pitch=J(r.pitch)end
if kind&aN~=0 then r.fset,r.fclr,at=string.unpack("<I1I1",bytes,at)end
if kind&ay~=0 then
r.tpitch,r.tfset,r.tfclr,at=string.unpack("<i1I1I1",bytes,at)r.tpitch=J(r.tpitch)end
if r.swap~=nil and by[r.swap]==nil then r.swap=nil end
R(r)if by[key]~=nil then out.rules[key]=(not P(r))and r or false end
elseif t==2 then
local line,kind
line,kind,at=string.unpack("<I1I1",bytes,at)
local v={mute=kind&aw~=0}if kind&ax~=0 then v.swap,at=string.unpack("<I1",bytes,at)end
if kind&ai~=0 then v.pitch,at=string.unpack("<i1",bytes,at)v.pitch=J(v.pitch)end
if kind&ay~=0 then v.tpitch,at=string.unpack("<i1",bytes,at)v.tpitch=J(v.tpitch)end
if v.swap~=nil and v.swap>=aT then v.swap=nil end
R(v)if line<aT then out.voice[line]=(not O(v))and v or false end
elseif t==3 then
local g={}g.pitch,g.fset,g.fclr,g.quiet,at=string.unpack("<i1I1I1I1",bytes,at)g.pitch=J(g.pitch)out.glob=g
else
error("entry")end
end
return out
end
function G.apply(a5,whole)if whole then
G.rules,G.voice={},{}G.glob={pitch=0,fset=0,fclr=0,quiet=0}end
for key,r in pairs(a5.rules)do G.rules[key]=r or nil end
for line,v in pairs(a5.voice)do G.voice[line]=v or nil end
if a5.glob~=nil then G.glob=a5.glob end
G.changedAt=now()G.serial=(G.serial or 0)+1
end
G.active=G.active or false
G.raw=false
local aj,ak=0,-1
local ae={}
local function aU()
local M=OF.modifiers
return M~=nil and M.inReplay==true
end
function G.on_sound(bits,b_)if not G.active or G.raw or type(bits)~="number"or aU()then return nil end
local by=G.byKey
local key=U(bits)
local bank=key>>8
if bank>=10 and bank<=12 then key=0x200|(key&0xFF)end
key=G.fam[key]or key
local r=G.rules[key]
local g=G.glob
local s=by[key]if r==nil and(g.pitch or 0)==0 and(g.fset or 0)==0 and(g.fclr or 0)==0
and((g.quiet or 0)==0 or s==nil)then
return nil
end
if r~=nil and r.mute then return 0 end
if s~=nil and(g.quiet or 0)~=0 and(g.quiet>>(s.tab-1))&1==1 then return 0 end
local out=bits
local aO,a1=false,false
if r~=nil and(r.swap~=nil or r.pool~=nil)then
local to=r.swap
local aI=r.pool
if aI~=nil and#aI>0 then
local n=#aI+(to~=nil and 1 or 0)
local pick=math.random(n)if pick<=#aI then to=aI[pick]end
end
local t=to~=nil and by[to]or nil
if t~=nil then
out=t.bits|(bits&0xF)if t.terrain and s~=nil and s.terrain then out=out+(((bits>>16)&0x7)<<16)end
aO=true
a1=to==r.swap
end
end
local sm,cm=bq(r,a1)out=(out|sm)&~cm
local az,al=(bits&0x80)~=0,(out&0x80)~=0
if aO and not az and al then
local t=now()
local a2=ae[key]if a2~=nil and t-a2<G.LOOP_GAP and t>=a2 then return 0 end
ae[key]=t
end
local own=r~=nil and((r.pitch or 0)+(a1 and(r.tpitch or 0)or 0))or 0
local p=own~=0 and J(own)or(g.pitch or 0)
local scale=nil
if p~=0 and az and al then
local f=now()if f~=ak then ak,aj=f,0 end
if aj<G.REPLAYS_PER_FRAME then
aj=aj+1
scale=2^(p/12)end
end
if out==bits and scale==nil then return nil end
return out,scale
end
function G.voice_pitch(v)if v==nil then return 0 end
return J((v.pitch or 0)+(v.swap~=nil and(v.tpitch or 0)or 0))end
function G.voice_for(m,line)if not G.active or G.raw or type(line)~="number"then return nil end
local v=G.voice[line]if v==nil then return nil end
if v.mute then return 0 end
local to=v.swap or line
local V=G.voice_line(to)
local ch=m~=nil and m.character or nil
local a6=m~=nil and m.marioObj or nil
if V==nil or ch==nil or a6==nil then return nil end
local ok,bits=pcall(function()return ch[V[3]]end)if not ok or type(bits)~="number"or bits==0 then return nil end
if V[4]>1 then bits=bits+((math.random(V[4])-1)<<16)end
local a3=tonumber(ch.soundFreqScale)or 1
if a3<=0 then a3=1 end
local scale=a3*2^(G.voice_pitch(v)/12)
local bt=a6.header~=nil and a6.header.gfx~=nil and a6.header.gfx.cameraToObject or nil
if bt==nil then return nil end
opt("play_sound_with_freq_scale",nil,bits,bt,scale)return 0
end
function G.follow_rounds()
local bX=OF.groups
local free=not(bX~=nil and type(bX.free_here)=="function"and not bX.free_here())G.index()G.active=free and not G.is_plain()end
function G.preview(key,raw)
local s=G.sound(key)if s==nil then return false end
G.stop_preview()
local src=gGlobalSoundSource
G.raw=raw==true
G.previewing=true
opt("play_sound",nil,s.bits,src)G.previewing=false
G.raw=false
if not s.discrete then G.held={bits=s.bits,left=G.PREVIEW_HOLD,raw=raw==true}end
return true
end
function G.preview_voice(line,raw)
local m=gMarioStates~=nil and gMarioStates[0]or nil
local bB=m~=nil and m.character or nil
if bB==nil then return false end
G.stop_preview()
local v=(raw~=true)and G.voice[line]or nil
if v~=nil and v.mute then return true end
local V=G.voice_line(v~=nil and v.swap or line)if V==nil then return false end
local ok,bits=pcall(function()return bB[V[3]]end)if not ok or type(bits)~="number"or bits==0 then return false end
if V[4]>1 then bits=bits+((math.random(V[4])-1)<<16)end
local aJ=tonumber(bB.soundFreqScale)or 1
if aJ<=0 then aJ=1 end
if v~=nil then aJ=aJ*2^(G.voice_pitch(v)/12)end
G.raw=raw==true
G.previewing=true
opt("play_sound_with_freq_scale",nil,bits,gGlobalSoundSource,aJ)G.previewing=false
G.raw=false
return true
end
function G.stop_preview()
local h=G.held
if h==nil then return end
G.held=nil
opt("stop_sound",nil,h.bits,gGlobalSoundSource)end
function G.hold_preview()
local h=G.held
if h==nil then return end
h.left=h.left-1
if h.left<=0 then G.stop_preview()return end
G.raw=h.raw
opt("play_sound",nil,h.bits,gGlobalSoundSource)G.raw=false
end
function G.may()return OF.util.asks(OF.perms,"can")and OF.perms.can("soundedit")end
function G.no()
local bf=OF.util.asks(OF.perms,"lock_says")and OF.perms.lock_says("f."..G.PERM)or nil
return bf or"Your rank cannot do that."end
G.dirty=G.dirty or{}G.dirtyAt=nil
local function X(id,bytes)if OF.util.is_host()then
G.bump()else
G.dirty[id]=bytes
G.dirtyAt=now()end
G.changedAt=now()G.serial=(G.serial or 0)+1
end
function G.set_rule(key,r)if not G.may()then return false,G.no()end
if G.sound(key)==nil then return false,"No such sound."end
if r~=nil and r.pool~=nil then
while#r.pool>G.POOL_MOST do table.remove(r.pool)end
if#r.pool==0 then r.pool=nil end
end
if r~=nil then
r.pitch=J(r.pitch)R(r)end
G.rules[key]=(not P(r))and r or nil
X("r"..key,ap(key,G.rules[key]))return true
end
function G.set_voice(line,v)if not G.may()then return false,G.no()end
if G.voice_line(line)==nil then return false,"No such line."end
if v~=nil then
v.pitch=J(v.pitch)R(v)end
G.voice[line]=(not O(v))and v or nil
X("v"..line,ah(line,G.voice[line]))return true
end
G.LAYERS={"mute","swap","pitch","flags"}
function G.layers(r)if r==nil then return{mute=false,swap=false,pitch=false,flags=false},0 end
local l={mute=r.mute==true,swap=r.swap~=nil or(r.pool~=nil and#r.pool>0),pitch=(r.pitch or 0)~=0,flags=(r.fset or 0)~=0 or(r.fclr or 0)~=0,}
local n=0
for _,k in ipairs(G.LAYERS)do if l[k]then n=n+1 end end
return l,n
end
function G.strip(r,what)if r==nil or what=="all"then return nil end
local c={}for k,v in pairs(r)do
if type(v)=="table"then
local l={}for i,x in ipairs(v)do l[i]=x end
c[k]=l
else
c[k]=v
end
end
if what=="mute"then c.mute=false
elseif what=="swap"then c.swap,c.pool,c.tpitch,c.tfset,c.tfclr=nil,nil,nil,nil,nil
elseif what=="pitch"then c.pitch=0
elseif what=="flags"then c.fset,c.fclr=0,0 end
R(c)if P(c)and O(c)then return nil end
return c
end
G.TAKES={"sound","own"}
function G.take_of(key,a7)
local r=a7 and G.voice[key]or G.rules[key]if r==nil then return 0,0,0 end
local p=J((r.pitch or 0)+(r.swap~=nil and(r.tpitch or 0)or 0))if a7 then return p,0,0 end
local s,c=0,0
if r.swap~=nil then s,c=r.tfset or 0,r.tfclr or 0 end
local bI,bJ=r.fset or 0,r.fclr or 0
s,c=(s&~bJ)|bI,(c&~bI)|bJ
return p,s,c
end
function G.takes_of(key,br)
local p,s,c=G.take_of(key,br)return p~=0 or s~=0 or c~=0
end
function G.swap_to(r,to,bK,a8)r.swap=to
r.tpitch,r.tfset,r.tfclr=nil,nil,nil
if to~=nil and bK=="own"then
local p,s,c=G.take_of(to,a8)r.tpitch=p~=0 and p or nil
if not a8 and(s~=0 or c~=0)then r.tfset,r.tfclr=s,c end
end
return R(r)end
function G.set_glob(g)if not G.may()then return false,G.no()end
g.pitch=J(g.pitch)G.glob=g
X("g",av(g))return true
end
function G.use_bytes(bytes)if not G.may()then return false,G.no()end
local ok,bu=pcall(G.decode,bytes)if not ok or bu==nil then return false,"That preset could not be read."end
G.apply(bu,true)if OF.util.is_host()then
G.bump()return true
end
G.dirty,G.dirtyAt={},nil
return G.send_put(G.encode(),true)end
function G.reset_all()if not G.may()then return false,G.no()end
if OF.util.is_host()then return G.host_reset_all()end
G.apply({rules={},voice={}},true)G.dirty,G.dirtyAt={},nil
return G.send_reset_all()end
function G.host_reset_all()if not OF.util.is_host()then return false,"Only the host sets these."end
if G.is_plain()then return true,0 end
local n=G.count()+(ad(G.glob)and 0 or 1)G.apply({rules={},voice={}},true)G.bump()return true,n
end
G.PRESETS={{id="game",name="The game's own",help="every sound as the game plays it"},{id="high",name="Everything high",help="every one-shot sound seven semitones up"},{id="low",name="Everything low",help="every one-shot sound seven semitones down"},{id="chip",name="Chipmunk voices",help="every voice line nine semitones up"},{id="deep",name="Deep voices",help="every voice line six semitones down"},{id="chaos",name="Chaos shuffle",help="every one-shot sound plays another one, dealt anew each press"},{id="silent",name="Silent world",help="wind, water and the level's ambience silenced"},{id="retro",name="Retro beeps",help="moves, things and enemies as the menu's beeps, no echo, no voices"},{id="far",name="Far and loud",help="every sound carries far and is always heard"},{id="dry",name="Dry room",help="no sound echoes anywhere"},}
local function aP(tab)return 1<<(tab-1)end
function G.preset_set(id,seed)
local by=G.index()
local rules,a9,glob={},{},{pitch=0,fset=0,fclr=0,quiet=0}
local list=SL().S
if id=="high"then glob.pitch=7
elseif id=="low"then glob.pitch=-7
elseif id=="chip"or id=="deep"then
for line=0,G.voice_count()-1 do a9[line]={pitch=id=="chip"and 9 or-6}end
elseif id=="chaos"then
local aa={}for _,s in ipairs(list)do
local b=by[U(s[4])]if b.discrete and b.tab~=2 then aa[#aa+1]=b.key end
end
local aA=(seed or now())%2147483647
if aA<=0 then aA=12345 end
local function bL(n)aA=(aA*16807)%2147483647
return aA%n+1
end
for i=#aa,2,-1 do
local j=bL(i)aa[i],aa[j]=aa[j],aa[i]end
for i,key in ipairs(aa)do rules[key]={swap=aa[i%#aa+1]}end
elseif id=="silent"then glob.quiet=aP(5)elseif id=="retro"then
local aB={}for _,name in ipairs({"MENU_CHANGE_SELECT","MENU_MESSAGE_NEXT_PAGE","MENU_CLICK_FILE_SELECT","MENU_CAMERA_BUZZ","MENU_CLICK_CHANGE_VIEW","MENU_MESSAGE_APPEAR","MENU_REVERSE_PAUSE","MENU_POWER_METER"})do
for _,s in ipairs(list)do
if s[1]==name then aB[#aB+1]=U(s[4])end
end
end
if#aB>0 then
for _,s in ipairs(list)do
local b=by[U(s[4])]if b.discrete and(b.tab==1 or b.tab==3 or b.tab==4)then
rules[b.key]={swap=aB[(b.key*7)%#aB+1],pitch=((b.key*5)%9)-4}end
end
end
glob.fset=16
glob.quiet=aP(2)elseif id=="far"then glob.fset=1|2
elseif id=="dry"then glob.fset=16
end
return{rules=rules,voice=a9,glob=glob}end
function G.apply_preset(id)
local p=G.preset_set(id,now()+math.random(1,100000))return G.use_bytes(G.encode(p.rules,p.voice,p.glob))end
G.mine=G.mine or nil
local function aV(bg)return(OF.fsb.fs(bg==true))end
local function aE(name)
local bM=aV(false)if bM==nil then return nil end
local f=opt("mod_fs_get_file",nil,bM,name)if f==nil then return nil end
pcall(function()f:set_text_mode(false)end)pcall(function()f:rewind()end)
local ok,data=pcall(function()return f:read_bytes(f.size)end)return ok and data or nil
end
local function ag(name,data)
local fs=aV(true)if fs==nil then return false end
local f=opt("mod_fs_get_file",nil,fs,name)if data==nil then
if f~=nil then opt("mod_fs_delete_file",nil,fs,name)end
else
if f==nil then f=opt("mod_fs_create_file",nil,fs,name,false)end
if f==nil then return false end
pcall(function()f:set_text_mode(false)end)pcall(function()f:rewind()end)
local size=tonumber(f.size)or 0
if size>0 then pcall(function()f:erase(size)end)end
pcall(function()f:rewind()end)pcall(function()f:write_bytes(data)end)end
return OF.fsb.mark("soundedit",true)end
function G.mine_list()if G.mine~=nil then return G.mine end
G.mine={}
local data=aE(G.MINE_FILE)if type(data)=="string"and string.sub(data,1,#G.FILE_MAGIC)==G.FILE_MAGIC then
pcall(function()
local at=#G.FILE_MAGIC+1
for bC=1,G.MINE_MOST do
if at>#data then break end
local b
b,at=string.unpack("<s2",data,at)if b~=""then
local ok,bN=pcall(G.decode,b)if ok then G.mine[bC]={bytes=b,n=G.count_of(bN)}end
end
end
end)end
return G.mine
end
function G.count_of(bw)
local n=0
for _,r in pairs(bw.rules)do if r then n=n+1 end end
for _,v in pairs(bw.voice)do if v then n=n+1 end end
return n
end
local function aC()
local out={G.FILE_MAGIC}for bD=1,G.MINE_MOST do
local p=G.mine[bD]out[#out+1]=string.pack("<s2",p~=nil and p.bytes or"")end
return ag(G.MINE_FILE,table.concat(out))end
function G.save_mine(aK)
local list=G.mine_list()if aK==nil then
for k=1,G.MINE_MOST do if list[k]==nil then aK=k break end end
end
if aK==nil then return false,"Every slot is taken - pick one to keep it over."end
list[aK]={bytes=G.encode(),n=G.count()}aC()return true,aK
end
function G.drop_mine(bh)
local list=G.mine_list()if list[bh]==nil then return false,"That slot is empty."end
list[bh]=nil
aC()return true
end
function G.use_mine(bE)
local p=G.mine_list()[bE]if p==nil then return false,"That slot is empty."end
return G.use_bytes(p.bytes)end
local function N()return OF.traffic end
local function kind()return N()~=nil and N().KIND_SOUNDEDIT or nil end
local function aL(bi,bj)
local bY=N()
local tag=bY~=nil and bY.tag~=nil and bY.tag(bj,bi)or nil
if tag==nil then return nil end
return bi..string.pack("<I4",tag)end
local function checked(bytes,aW)if aW==nil then error("no pass")end
local bk=string.sub(bytes,1,#bytes-4)if N().tag(aW,bk)~=string.unpack("<I4",bytes,#bytes-3)then
N().forged=(N().forged or 0)+1
error("bad tag")end
return bk
end
G.outbox=G.outbox or{}
local function aF()
local bO=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
return bO~=nil and bO.globalIndex or 0
end
local function aQ()for i=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[i]if np~=nil and np.connected and np.globalIndex==0 then return i end
end
return nil
end
local function aM(bZ,bl,aR,bF)
local parts=math.max(1,(#aR+G.PART-1)//G.PART)if parts>255 then return false end
for p=0,parts-1 do
local bytes=aL(bF(p,parts)..string.sub(aR,p*G.PART+1,(p+1)*G.PART),bl)if bytes==nil then return false end
G.outbox[#G.outbox+1]={li=bZ,bytes=bytes}end
return true
end
function G.send_some()for _=1,G.SEND_PER_FRAME do
local first=table.remove(G.outbox,1)if first==nil then return end
if N()~=nil then N().put_bytes(first.li,first.bytes,true,"soundedit")end
end
end
local ab="No host to ask yet - try again in a second."
local function am(op,bG)if OF.util.is_host()or kind()==nil then return false,ab end
local aX=N().my_pass~=nil and N().my_pass()or nil
local bP=aQ()if aX==nil or bP==nil then return false,ab end
local bytes=aL(string.pack("<I1I1I1",kind(),op,aF())..bG,aX)if bytes==nil then return false,ab end
G.outbox[#G.outbox+1]={li=bP,bytes=bytes}return true
end
function G.send_ask()G.askedAt=now()return am(G.OP_ASK,string.pack("<I2",G.ver))end
G.putSeq=G.putSeq or 0
function G.send_put(ba,whole)if kind()==nil then return false,ab end
local aY=N().my_pass~=nil and N().my_pass()or nil
local bQ=aQ()if aY==nil or bQ==nil then return false,ab end
G.putSeq=(G.putSeq%65535)+1
local seq,g=G.putSeq,aF()
local ok=aM(bQ,aY,ba,function(p,n)return string.pack("<I1I1I1I2I1I1I1",kind(),G.OP_PUT,g,seq,whole and 1 or 0,p,n)end)if not ok then return false,"That is too much to send at once."end
return true,"asked"end
function G.send_reset_all()
local ok,why=am(G.OP_RESETALL,"")if not ok then return false,why end
return true,"asked"end
function G.send_dirty()if next(G.dirty)==nil then G.dirtyAt=nil return end
local list={}for _,b in pairs(G.dirty)do list[#list+1]=b end
local ok=G.send_put(table.concat(list),false)if ok then G.dirty,G.dirtyAt={},nil else G.dirtyAt=now()end
end
function G.bump()G.ver=(G.ver%65535)+1
G.saveAt=now()G.bumpDue=true
end
function G.tell_all()if not OF.util.is_host()or kind()==nil or N()==nil then return end
for bH=1,(MAX_PLAYERS or 16)-1 do
local bR=gNetworkPlayers[bH]
local aZ=bR~=nil and bR.connected and N().pass_of_local~=nil and N().pass_of_local(bH)or nil
if aZ~=nil then
local bytes=aL(string.pack("<I1I1I2",kind(),G.OP_BUMP,G.ver),aZ)if bytes~=nil then G.outbox[#G.outbox+1]={li=bH,bytes=bytes}end
end
end
end
function G.send_set(bS)
local a_=N().pass_of_local(bS)if a_==nil then return end
local bb=G.encode()aM(bS,a_,bb,function(p,n)return string.pack("<I1I1I2I1I1",kind(),G.OP_SET,G.ver,p,n)end)end
G.incoming=G.incoming or{}
local function a0(key,part,parts,piece)
local got=G.incoming[key]if got==nil or got.total~=parts then
got={total=parts,n=0,pieces={},at=now()}G.incoming[key]=got
end
if part>=parts then error("parts")end
if got.pieces[part]==nil then
got.pieces[part]=piece
got.n=got.n+1
end
if got.n<parts then return nil end
G.incoming[key]=nil
local all={}for i=0,parts-1 do all[#all+1]=got.pieces[i]end
return table.concat(all)end
function G.refuse(g)if OF.util.asks(OF.notify,"send_to")then OF.notify.send_to(g,G.no(),"bad",5)end
end
function G.allowed(bT)
local bU=OF.perms
if bU==nil or bU.tier==nil or bU.required==nil then return false end
return bU.tier(bT)>=bU.required(G.PERM,bT)end
function G.on_bytes(bytes,at)
local op
op,at=string.unpack("<I1",bytes,at)if OF.util.is_host()then
local g
g,at=string.unpack("<I1",bytes,at)
local bn=OF.util.asks(OF.pass,"of")and OF.pass.of(g)or nil
local bo=checked(bytes,bn)
local li=OF.util.local_from_global(g)if li==nil or li==0 then error("who")end
if op==G.OP_ASK then
G.send_set(li)elseif op==G.OP_RESETALL then
if G.allowed(li)then G.host_reset_all()else G.refuse(g)G.send_set(li)end
elseif op==G.OP_PUT then
local seq,whole,part,parts
seq,whole,part,parts,at=string.unpack("<I2I1I1I1",bo,at)
local all=a0("p"..g..":"..seq,part,parts,string.sub(bo,at))if all==nil then return true end
if not G.allowed(li)then
G.refuse(g)G.send_set(li)return true
end
local ok,bx=pcall(G.decode,all)if not ok or bx==nil then G.send_set(li)return true end
G.apply(bx,whole==1)G.bump()else
error("op")end
return true
end
local bp=N().my_pass~=nil and N().my_pass()or nil
local a4=checked(bytes,bp)if op==G.OP_BUMP then
local ver=string.unpack("<I2",a4,at)if ver~=G.ver then G.send_ask()end
elseif op==G.OP_SET then
local ver,part,parts
ver,part,parts,at=string.unpack("<I2I1I1",a4,at)
local all=a0("s",part,parts,string.sub(a4,at))if all==nil then return true end
local bV=G.decode(all)G.apply(bV,true)for _,b in pairs(G.dirty)do
local ok,mine=pcall(G.decode,b)if ok then G.apply(mine,false)end
end
G.ver=ver
G.answered=true
else
error("op")end
return true
end
function G.load()if G.fileRead or not OF.util.is_host()then return end
G.fileRead=true
local data=aE(G.FILE)if type(data)~="string"or string.sub(data,1,#G.FILE_MAGIC)~=G.FILE_MAGIC then return end
local ok,bz=pcall(G.decode,string.sub(data,#G.FILE_MAGIC+1))if ok and bz~=nil then
G.apply(bz,true)if not G.is_plain()then G.bump()end
end
end
function G.flush()if not OF.util.is_host()or G.saveAt==nil or not G.fileRead then return false end
G.saveAt=nil
if G.is_plain()then return ag(G.FILE,nil)end
return ag(G.FILE,G.FILE_MAGIC..G.encode())end
function G.update()G.follow_rounds()G.hold_preview()G.send_some()
local t=now()if G.bumpDue and#G.outbox==0 then
G.bumpDue=nil
G.tell_all()end
if OF.util.is_host()then
if not G.fileRead and OF.soundlist~=nil then G.load()end
if G.saveAt~=nil and t-G.saveAt>G.SAVE_AFTER then G.flush()end
else
if G.dirtyAt~=nil and t-G.dirtyAt>18 then G.send_dirty()end
local bd=N()~=nil and N().my_pass~=nil and N().my_pass()~=nil
local bW=G.askedAt==nil or(not G.answered and t-G.askedAt>G.ASK_EVERY*30)if bd and bW then G.send_ask()end
end
if t%300==0 then
for key,got in pairs(G.incoming)do
if t-got.at>900 then G.incoming[key]=nil end
end
for key,at in pairs(ae)do
if t-at>300 or at>t then ae[key]=nil end
end
end
end
hook_event(HOOK_UPDATE,function()G.update()end,{group="any"})hook_event(HOOK_ON_MODS_LOADED,function()if OF.traffic~=nil and OF.traffic.KIND_SOUNDEDIT~=nil then
OF.traffic.on_kind(OF.traffic.KIND_SOUNDEDIT,G.on_bytes)end
end,{group="any"})hook_event(HOOK_ON_EXIT,function()G.flush()end,{group="any"})
function G.reset_options()if not OF.util.is_host()then return false end
local ok,n=G.host_reset_all()return ok==true and(n or 0)>0
end
