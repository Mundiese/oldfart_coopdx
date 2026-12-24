OF=OF or{}
OF.forgeprops=OF.forgeprops or{}
local G=OF.forgeprops
local floor=math.floor
G.FIELD=0x8A
G.MARK=0x4F5072
G.WORDS=4
G.MOST=G.WORDS*4
G.PACKET="fprops"G.MERGE=75
G.SCHEMA=G.SCHEMA or{}G.BHVS=G.BHVS or{}
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,a=pcall(fn,...)if not ok then return nil end
return a
end
local function ab()return OF.util.optional("get_global_timer",0)or 0
end
local function av(o,i)if o==nil or type(obj_get_field_s32)~="function"then return 0 end
return floor(tonumber(obj_get_field_s32(o,G.FIELD+i))or 0)end
local function aE(o,i,v)if o==nil or type(obj_set_field_s32)~="function"then return end
v=floor(v)%0x100000000
if v>=0x80000000 then v=v-0x100000000 end
obj_set_field_s32(o,G.FIELD+i,v)end
local N={}
function G.register(key,T)if type(key)~="string"or type(T)~="table"then return false,"no schema"end
if#T>G.MOST then return false,"more than "..G.MOST.." settings"end
local aH={}for i,s in ipairs(T)do
if type(s.id)~="string"or not s.id:match("^[a-z][a-z0-9]?[a-z0-9]?$")then
return false,"setting "..i.." needs a short id"end
if aH[s.id]then return false,"two settings are called "..s.id end
aH[s.id]=true
if type(s.steps)~="table"or#s.steps==0 then return false,s.id.." has no steps"end
s.index=i
s.at={}for k,a2 in ipairs(s.steps)do
local v=floor(tonumber(a2[1])or-1)if v<0 or v>255 then return false,s.id..": a step outside 0-255"end
s.at[v]=k
end
if s.def==nil or s.at[s.def]==nil then s.def=s.steps[1][1]end
end
T.defWords=nil
G.SCHEMA[key]=T
for b,k in pairs(N)do if k==false then N[b]=nil end end
local row=OF.spawner~=nil and OF.util.asks(OF.spawner,"find")and OF.spawner.find(key)or nil
if row~=nil then
row.props=T
if row.bhv~=nil then G.BHVS[row.bhv]=true end
end
return true
end
function G.schema_of_key(key)return key~=nil and G.SCHEMA[key]or nil
end
function G.key_of(o)if o==nil or type(obj_has_behavior_id)~="function"then return nil end
local bhv=o.behavior~=nil and OF.util.optional("get_id_from_behavior",nil,o.behavior)or nil
if bhv~=nil and N[bhv]~=nil then return N[bhv]or nil end
for key in pairs(G.SCHEMA)do
local row=OF.spawner.find(key)if row~=nil and row.bhv~=nil and obj_has_behavior_id(o,row.bhv)~=0 then
if bhv~=nil then N[bhv]=key end
return key
end
end
if bhv~=nil then N[bhv]=false end
return nil
end
function G.schema_of(o)return G.schema_of_key(G.key_of(o))end
local function U(s,v)v=tonumber(v)if v==nil then return s.def end
if s.at[v]~=nil then return v end
local best,bd=s.def,math.huge
for _,st in ipairs(s.steps)do
local d=math.abs(st[1]-v)if d<bd then best,bd=st[1],d end
end
return best
end
G.nearest=U
local function ai(o)return av(o,0)==G.MARK end
function G.stamp(o)if not ai(o)then return 0 end
return av(o,1)end
function G.read_with(o,aw)
local out={}if aw==nil then return out end
local ag=nil
if ai(o)then
ag={}for w=1,G.WORDS do ag[w]=av(o,1+w)%0x100000000 end
end
for i,s in ipairs(aw)do
local v=s.def
if ag~=nil then
local w=ag[floor((i-1)/4)+1]v=floor(w/(256^((i-1)%4)))%256
v=U(s,v)end
out[s.id]=v
end
return out
end
function G.read(o)return G.read_with(o,G.schema_of(o))end
local function aj(aI,aJ)
local ah={}for w=1,G.WORDS do ah[w]=0 end
for i,s in ipairs(aI or{})do
local v=U(s,aJ[s.id])
local w=floor((i-1)/4)+1
ah[w]=ah[w]+v*floor(256^((i-1)%4))end
return ah
end
local O
local function J(o,aW,stamp)if O~=nil and o~=nil then O[o]=nil end
aE(o,0,G.MARK)aE(o,1,stamp)for w=1,G.WORDS do aE(o,1+w,aW[w]or 0)end
end
G.write_fields=J
function G.text_of(aK,aL)
local parts={}for _,s in ipairs(aK or{})do
local v=aL[s.id]if v~=nil and v~=s.def then parts[#parts+1]=s.id..":"..tostring(v)end
end
return table.concat(parts,"/")end
function G.parse(ax,text)
local ad={}for _,s in ipairs(ax or{})do ad[s.id]=s.def end
if type(text)~="string"then return ad end
for id,v in text:gmatch("([a-z][a-z0-9]*):(%d+)")do
for _,s in ipairs(ax or{})do
if s.id==id then ad[id]=U(s,floor(tonumber(v)or s.def))end
end
end
return ad
end
function G.row_text(o)
local ak=G.schema_of(o)if ak==nil then return nil end
local text=G.text_of(ak,G.read_with(o,ak))return text~=""and text or nil
end
O=setmetatable({},{__mode="k"})
function G.keep_field(o,key)
local P=nil
if key~=nil then P=G.schema_of_key(key)else P=G.schema_of(o)end
if P==nil then return nil end
local aY=o.oSyncID
local c=O[o]if c~=nil and c.sid==aY and c.schema==P then return c.text end
local text=nil
if ai(o)then
text=G.text_of(P,G.read_with(o,P))text=text~=""and("!"..text)or nil
end
O[o]={sid=aY,schema=P,text=text}return text
end
G.next=nil
function G.setup(o,entry)
local al=entry~=nil and entry.props or nil
if o==nil or al==nil then return end
J(o,aj(al,G.parse(al,G.next)),0)end
function G.watch(o,aG,aM)
local a0=av(o,1)if aG.propsStamp==a0 and aG.props~=nil then return false end
aG.propsStamp=a0
aG.props=G.read_with(o,aM)return true
end
local function am()
local a3=OF.groups
if a3~=nil and type(a3.free_here)=="function"and not a3.free_here()then return true end
local F=OF.forge
return F~=nil and type(F.room_is_held)=="function"and F.room_is_held()==true
end
local function R(o)
local id=floor(tonumber(o.oSyncID)or 0)for _,e in ipairs((OF.forge or{}).placed or{})do
local t=e.object
if t==o or(t~=nil and t.activeFlags~=0 and id~=0 and floor(tonumber(t.oSyncID)or 0)==id)then
return e
end
end
return nil
end
G.placed_entry=R
function G.tunable(o)if o==nil or o.activeFlags==0 then return nil,"Aim at a placed thing first."end
local key=G.key_of(o)
local ay=G.schema_of_key(key)if ay==nil then return nil,"That one has no settings to tune."end
if floor(tonumber(o.oSyncID)or 0)==0 then return nil,"That one is not on every screen."end
return ay,key
end
function G.may_tune(o)if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that.","spawn_object"end
if am()then return false,"A round holds the lobby - settings wait until it is over."end
local aN,why=G.tunable(o)if aN==nil then return false,why end
if R(o)==nil and not OF.util.is_host()then
return false,"That one belongs to whoever placed it"end
return true
end
G.heard,G.sent=0,0
G.lastStep=nil
local function az()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
return np~=nil and floor(tonumber(np.globalIndex)or 0)%32 or 0
end
function G.apply(o,aO,aP)
local X=G.schema_of(o)if X==nil then return false end
local was=G.text_of(X,G.read_with(o,X))
local ae=aj(X,aO)
local stamp=(floor(G.stamp(o)/32)+1)*32+az()J(o,ae,stamp)
local now=G.text_of(X,G.read_with(o,X))if OF.util.asks(OF.spawner,"wake")then OF.spawner.wake(o)end
local data={ofp=G.PACKET,id=floor(tonumber(o.oSyncID)or 0),s=stamp,w1=ae[1],w2=ae[2],w3=ae[3],w4=ae[4]}if OF.util.asks(OF.spawner,"mover_stamp_room")then data=OF.spawner.mover_stamp_room(data)end
OF.util.send_all(data)G.sent=G.sent+1
if not aP and was~=now and OF.util.asks(OF.forge,"remember_attr")then
local aF=G.lastStep
local id=data.id
local aX=aF~=nil and aF.id==id and ab()-aF.at<G.MERGE
OF.forge.remember_attr(o,"forgeprops",was,now,aX)G.lastStep={id=id,at=ab()}end
return true,was,now
end
function G.set(o,id,value)
local ok,why=G.may_tune(o)if not ok then return false,why end
local aA=G.schema_of(o)
local aB=G.read_with(o,aA)
local s=nil
for _,x in ipairs(aA)do if x.id==id then s=x end end
if s==nil then return false,"No such setting."end
aB[id]=U(s,value)G.apply(o,aB)
OF.sounds.ui("slider_step",OF.sounds.MOVE)return true
end
function G.step(o,id,by,aZ)
local ao=G.schema_of(o)if ao==nil then return false,"That one has no settings to tune."end
local aQ=G.read_with(o,ao)for _,s in ipairs(ao)do
if s.id==id then
local k=s.at[aQ[id]]or 1
local n=#s.steps
local want=k+(by or 1)if aZ then want=(want-1)%n+1 else want=math.max(1,math.min(n,want))end
return G.set(o,id,s.steps[want][1])end
end
return false,"No such setting."end
function G.reset(o)
local ok,why=G.may_tune(o)if not ok then return false,why end
local aR=G.schema_of(o)
local aS=G.parse(aR,nil)
local _,was,now=G.apply(o,aS)if was==now then return false,"It is already as it was made."end
OF.sounds.ui("back",OF.sounds.BACK)return true,"As it was made"end
function G.restore(o,text)if o==nil then return nil end
local aC=G.schema_of(o)if aC==nil then return nil end
G.apply(o,G.parse(aC,text),true)return true
end
function G.find_by_sync(id)id=floor(tonumber(id)or 0)if id<=0 then return nil end
for bhv in pairs(G.BHVS)do
local o=at_load("obj_get_first_with_behavior_id",bhv)
local guard=0
while o~=nil and guard<400 do
guard=guard+1
if o.activeFlags~=0 and floor(tonumber(o.oSyncID)or 0)==id then return o end
o=at_load("obj_get_next_with_same_behavior_id",o)end
end
return nil
end
function G.hear(data)if type(data)~="table"then return false end
if OF.util.asks(OF.spawner,"mover_in_my_room")and not OF.spawner.mover_in_my_room(data)then return false end
local o=G.find_by_sync(data.id)if o==nil then return false end
local stamp=floor(tonumber(data.s)or 0)if stamp<=G.stamp(o)then return true end
J(o,{data.w1,data.w2,data.w3,data.w4},stamp)if OF.util.asks(OF.spawner,"wake")then OF.spawner.wake(o)end
G.heard=G.heard+1
return true
end
if type(OF.packet_kind)=="function"then
OF.packet_kind(G.PACKET,{fields={id="int",s="int",w1="int",w2="int",w3="int",w4="int",l="int?",a="int?"}},G.hear)end
G.target=nil
function G.aimed(m)
local F=OF.forge
if F==nil or type(F.sighted)~="function"then return nil end
return F.sighted(m or gMarioStates[0],true)end
function G.open_page(o)
local a_=OF.panel
if a_==nil or type(a_.show)~="function"then return false,"The mod menu is not loaded."end
local aT,why=G.tunable(o)if aT==nil then return false,why end
G.target=o
if not a_.open then a_.show()end
if not a_.open then return false end
a_.go("forgeprops")return true
end
local function aa(s,v)
local k=s.at[v]return k~=nil and s.steps[k][2]or tostring(v)end
G.label_of=aa
function G.build_page(panel)
local rows={}
local o=G.target
local ap=o~=nil and o.activeFlags~=0 and G.tunable(o)or nil
if ap==nil then
table.insert(rows,panel.info_row(OF.lang.t("Aim at a thing with the Tune tool and press B"),
OF.lang.t("speed, length, timing and the rest of what it does")))table.insert(rows,panel.back_row())return rows
end
local key=G.key_of(o)
local row=OF.spawner.find(key)
local mine=R(o)~=nil
table.insert(rows,panel.with_right(panel.header_row(OF.lang.t(row~=nil and row.name or key or"")),
OF.lang.t(mine and"yours"or"the host's hand")))
local aD=G.read_with(o,ap)for _,s in ipairs(ap)do
local id=s.id
local k=s.at[aD[id]]or 1
local r=panel.gated_row("spawn_object",OF.lang.t(s.name),255,255,255,function()
OF.util.report(G.step(o,id,1,true))end)r=panel.with_right(r,OF.lang.t(aa(s,aD[id])))r=panel.with_slider(r,k-1,#s.steps-1,function(wanted)
local a1=s.steps[wanted+1]if a1~=nil then OF.util.report(G.set(o,id,a1[1]))end
end)table.insert(rows,panel.with_help(r,OF.lang.t(s.help or"")))end
table.insert(rows,panel.with_help(panel.gated_row("spawn_object",OF.lang.t("As it was made"),255,220,150,function()OF.util.report(G.reset(o))end),
OF.lang.t("every setting back to its default")))table.insert(rows,panel.back_row())return rows
end
function G.input(m,input)if OF.util.has_flag(input.down,L_TRIG)then return false end
if input.pressed(B_BUTTON)then
OF.util.report(G.open_page(G.aimed(m)))
OF.input.take(m,B_BUTTON)return true
end
if OF.util.asks(OF.forge,"x_pressed")and OF.forge.x_pressed(m)then
OF.util.report(G.reset(G.aimed(m)))
OF.input.take(m,X_BUTTON or 0x0040)return true
end
return false
end
function G.summary(o)
local aq=G.tunable(o)if aq==nil then return nil end
local aU=G.read_with(o,aq)
local parts={}for i,s in ipairs(aq)do
if i>3 then break end
parts[#parts+1]=OF.lang.t(s.name).." "..OF.lang.t(aa(s,aU[s.id]))end
return table.concat(parts,", ")end
function G.legend()
local o=G.aimed(gMarioStates[0])
local line=G.summary(o)if line~=nil then
return OF.lang.fill("Tune  -  B: its settings (@)   X: as it was made",line),
OF.lang.t("the settings reach every screen and stay with the kept build; undo takes a change back")end
return OF.lang.t("Tune  -  B: the settings of the thing at the cursor"),
OF.lang.t("fire bars, spike balls, blasters, lasers, saws, bumpers, the catapult ...")end
function G.more_rows(panel,rows)table.insert(rows,panel.header_row(OF.lang.t("Settings of things")))table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Tune the thing at the cursor..."),255,255,255,function()
OF.util.report(G.open_page(G.aimed(gMarioStates[0])))end),OF.lang.t("speed, length, timing - what it does, on every screen")))end
hook_event(HOOK_ON_MODS_LOADED,function()
local S=OF.spawner
if S==nil then return end
for _,row in ipairs(S.LIST or{})do
if row.props~=nil and G.SCHEMA[row.key]==nil then G.register(row.key,row.props)end
end
for key,aV in pairs(G.SCHEMA)do
local row=S.find(key)if row~=nil then
row.props=aV
if row.bhv~=nil then G.BHVS[row.bhv]=true end
end
end
end,{group="FREE",lend="of_forgeprops.lua"})hook_event(HOOK_ON_LEVEL_INIT,function()G.target=nil
G.lastStep=nil
end,{group="FREE",lend="of_forgeprops.lua"})if OF.forge~=nil then
OF.forge.props_input=G.input
OF.forge.props_legend=G.legend
end
function G.ready()return type(G.register)=="function"and type(G.hear)=="function"end
