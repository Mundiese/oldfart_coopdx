OF=OF or{}
OF.hordeshow=OF.hordeshow or{}
local G=OF.hordeshow
local O=OF.hordeai
G.SUM_KEY="ofHzSum"G.SUM2_KEY="ofHzSum2"G.SUM_HALF=8
G.CLIP={shamble="of_hz_shamble",run="of_hz_run",swipe="of_hz_swipe",tear="of_hz_tear",climb="of_hz_climb",fwd="of_hz_death_fwd",back="of_hz_death_back",riser="of_hz_riser",vent="of_hz_vent",drop="of_hz_drop"}G.SWELL_FRAMES=90
local function J()return OF.gamemodes.room_now()end
local V={round=0,roundAt=-999,special=nil,said={},line=nil,lineAt=-999,sum=nil}G.state=V
local aJ=type(_G["smlua_anim_util_set_animation"])=="function"
function G.cut_for(bh,name)
local A=OF.anim
if A==nil or A.CLIPS==nil or A.CLIPS[name]==nil then return nil end
local np=gNetworkPlayers[bh or 0]
local ct=np~=nil and tonumber(np.overrideModelIndex)or 0
local aq=A.CHAR_SUFFIX~=nil and A.CHAR_SUFFIX[ct]or nil
if aq~=nil and A.CLIPS[name..aq]~=nil then return name..aq end
return name
end
function G.pick(p,aK)
local st=p.state
if st==O.CHASE or st==O.APPROACH then
local av=(p.pace or 0)>=O.RUN_FROM
local walk,n=G.CLIP.shamble,40
local ae=OF.hordedress
if not av and ae~=nil and type(ae.walk_clip)=="function"then walk,n=ae.walk_clip(p)end
if not av and ae~=nil and n==ae.LURCH_BEAT and p.clockR~=nil then
return walk,ae.lurch_frame(p.id,p.clockR)end
n=av and 20 or n
local rate=av and math.max(0.7,math.min(1.5,(p.pace or 24)/26))or math.max(0.45,math.min(1.3,(p.pace or 8)/10))p.hzCycle=((p.hzCycle or(p.id*7))+rate)%n
return av and G.CLIP.run or walk,math.floor(p.hzCycle)end
if st==O.SWIPE then return G.CLIP.swipe,math.min(23,math.floor(aK*24/O.SWIPE_END))end
if st==O.TEAR then return G.CLIP.tear,math.floor(aK)%30 end
if st==O.VAULT then return G.CLIP.climb,math.min(21,math.floor(aK*22/O.VAULT_FRAMES))end
local e=O.ENTRY~=nil and O.ENTRY[st]or nil
if e~=nil then
local name=st==O.EMERGE and G.CLIP.riser or(st==O.VENT and G.CLIP.vent or G.CLIP.drop)return name,math.min(e.frames-1,math.floor(aK))end
if st==O.DEAD then
local name=(p.id%2==0)and G.CLIP.fwd or G.CLIP.back
return name,math.min(39,math.floor(aK*40/O.DEAD_FRAMES))end
return nil
end
function G.wear(o,p)if not aJ or o==nil or o.header==nil then return false end
local br=(p.t or 0)+(J()-(p.at or J()))
local name,frame=G.pick(p,br)if name==nil then return false end
local cut=G.cut_for(p.seat,name)if cut==nil then return false end
local ok=pcall(smlua_anim_util_set_animation,o,cut)if not ok then return false end
local a1=o.header.gfx.animInfo
a1.animAccel=0
a1.animFrame=frame
if(p.flinch or 0)<=0 then o.header.gfx.angle.x=0 end
return true
end
function G.wear_clip(o,p,name,frame)if not aJ or o==nil or o.header==nil then return false end
local cut=G.cut_for(p.seat,name)if cut==nil then return false end
if not pcall(smlua_anim_util_set_animation,o,cut)then return false end
local a2=o.header.gfx.animInfo
a2.animAccel=0
a2.animFrame=frame
return true
end
for _,key in ipairs({"walker","porter","spitter","shrieker","puffcap","splitter","shieldbearer"})do
local kind=O.KINDS[key]if kind~=nil then
local own=kind.draw
kind.draw=function(o,p)G.wear(o,p)if own~=nil then own(o,p)end
end
end
end
G.ANNOUNCE_FRAMES=110
function G.announce(text,sub,bi)if type(text)~="string"then return false end
V.line={text=text,sub=sub,tone=bi or"accent"}V.lineAt=J()return true
end
G.POWERUP_LINES={sweep={"CLEAN SWEEP","every zombie in the place - gone"},double={"DOUBLE PAY","every point counts twice"},onetouch={"ONE-TOUCH","every hit kills"},bargain={"BARGAIN HOUR","the crate costs next to nothing"},hammer={"HAMMER AND NAILS","every window boarded up"},belts={"FULL BELTS","every gun full again"},tinker={"TINKER'S TOKEN","one gun upgraded for free"},}
function G.announce_powerup(key)
local line=G.POWERUP_LINES[key or""]if line==nil then return false end
OF.util.optional("play_sound",nil,SOUND_GENERAL_COLLECT_1UP,gGlobalSoundSource)return G.announce(OF.lang.t(line[1]),OF.lang.t(line[2]),"target")end
local function sound(id)if type(id)=="number"then OF.util.optional("play_sound",nil,id,gGlobalSoundSource)end
end
local function aA()
local phase,round=OF.horde.state()if phase==OF.horde.ACTIVE and round~=V.round then
V.round,V.roundAt,V.special=round,J(),nil
end
if phase==OF.horde.ACTIVE and V.special==nil and V.specialRound~=round then
local spec=OF.util.asks(OF.hordekinds,"special_now")and OF.hordekinds.special_now()or nil
V.special=spec
if spec~=nil then
V.specialRound=round
G.announce(OF.lang.t(spec.name),OF.lang.t(spec.sub or"a special round - hold together"),"bad")
local bE,bF,bG=G.camera_at()G.voice_at("scream",bE,bF,bG,1,true)sound(SOUND_GENERAL_EXPLOSION7)end
end
end
function G.write_summary(round)if not OF.gamemodes.room_hand()then return nil end
local H=OF.horde.host
local rows={}for _,entry in ipairs(OF.horde.roster())do
local gi=entry.np.globalIndex
local s=H.stats[gi]or{}rows[#rows+1]=string.format("%.0f:%.0f:%.0f:%.0f:%.0f:%.0f",gi,OF.horde.points_of(gi),s.kills or 0,s.heads or 0,s.downs or 0,s.revives or 0)end
local first,aa={},{}for i,row in ipairs(rows)do
if i<=G.SUM_HALF then first[#first+1]=row else aa[#aa+1]=row end
end
local a3=tostring(round or 0)..";"
OF.util.publish(G.SUM2_KEY,#aa>0 and(a3..table.concat(aa,","))or nil)
local text=a3..table.concat(first,",")
OF.util.publish(G.SUM_KEY,text)return#aa>0 and(text..","..table.concat(aa,","))or text
end
function G.read_summary(text)if text==nil then
text=gGlobalSyncTable[G.SUM_KEY]
local more=gGlobalSyncTable[G.SUM2_KEY]if type(text)=="string"and type(more)=="string"then
local r1=string.match(text,"^(%d+);")
local r2,rest=string.match(more,"^(%d+);(.+)$")if r1~=nil and r1==r2 then text=text..","..rest end
end
end
if type(text)~="string"or text==""then return nil end
local r,list=string.match(text,"^(%d+);(.*)$")if r==nil then return nil end
local out={round=tonumber(r),rows={}}for bH,bs,k,h,d,v in string.gmatch(list,"(%d+):(%-?%d+):(%d+):(%d+):(%d+):(%d+)")do
out.rows[#out.rows+1]={gi=tonumber(bH),points=tonumber(bs),kills=tonumber(k),heads=tonumber(h),downs=tonumber(d),revives=tonumber(v)}end
table.sort(out.rows,function(a,b)if a.kills~=b.kills then return a.kills>b.kills end
return a.gi<b.gi
end)return out
end
local function a0(bI)
local li=OF.util.local_from_global(bI)
local bt=li~=nil and gNetworkPlayers[li]or nil
return bt~=nil and OF.util.short_name(bt.name,16)or"?"end
local function aw(X,sw,bu)
local aL=G.read_summary()if aL==nil then return end
local bw=J()-(V.sumAt or J())
local T=math.min(1,bw/12)
local w=math.min(sw-2*X.MARGIN,720)
local rows=math.min(#aL.rows,16)
local step=math.max(14,math.min(26,math.floor((bu-2*X.MARGIN-160)/math.max(rows,1))))
local face=step<22 and"caption"or"body"G.cardRows,G.cardStep=rows,step
local h=150+rows*step
local x,y=(sw-w)/2,math.max(X.MARGIN,(bu-h)/2)
local a4=OF.util.asks(OF.hzworld,"quest_done")and OF.hzworld.quest_done()X.plate(x,y,w,h,{alpha=T,lit=true,strip=a4 and"warn"or"bad"})if a4 then
X.rect(x,y,w,3,"warn",230*T)X.rect(x,y+h-3,w,3,"warn",230*T)X.rect(x,y,3,h,"warn",230*T)X.rect(x+w-3,y,3,h,"warn",230*T)end
X.text_centred(OF.lang.t("THE HORDE TOOK EVERYBODY"),sw/2,y+14,"heading","bad",255*T)X.text_centred(OF.lang.fill("you held out to round @",tostring(aL.round)),sw/2,y+46,"title","ink",255*T)
local aF,aG,al=0,0,0
for _,row in ipairs(aL.rows)do
aF,aG,al=aF+row.kills,aG+row.heads,al+row.revives
end
X.text_centred(OF.lang.fill("@ kills - @",tostring(aF),
OF.lang.fill("@ headshots - @ revives",tostring(aG),tostring(al))),sw/2,y+86,"body","ink2",230*T)
local aT={0.06,0.46,0.62,0.76,0.9}
local ty=y+116
for i,label in ipairs({"Player","Kills","Heads","Downs","Revives"})do
X.text(OF.lang.t(label),x+w*aT[i],ty,"caption","mute",220*T,i==1 and"left"or"center")end
for at=1,rows do
local row=aL.rows[at]
local ry=ty+at*step
local me=gNetworkPlayers[0]~=nil and row.gi==gNetworkPlayers[0].globalIndex
if me then X.rect(x+8,ry-3,w-16,step-2,"accent",50*T)end
X.text(a0(row.gi),x+w*aT[1],ry,face,me and"accent"or"ink",255*T,"left")
local bj={row.kills,row.heads,row.downs,row.revives}for i,v in ipairs(bj)do
X.text(tostring(v),x+w*aT[i+1],ry,face,"ink",240*T,"center")end
end
end
local function aH(bb,bx,bz,now)
local aE=now-V.roundAt
if aE<0 or aE>G.SWELL_FRAMES or V.round<=0 then return end
local t=aE/G.SWELL_FRAMES
local a5=aE<10 and(0.6+0.6*(aE/10))or(1.2-0.2*math.min(1,(aE-10)/12))
local aW=255*(t<0.75 and 1 or(1-(t-0.75)/0.25))
local bk=V.special~=nil and"bad"or"ink"bb.text_centred(OF.lang.t("ROUND"),bx/2,bz*0.30-40*a5,"heading","ink2",aW)bb.text_centred(tostring(V.round),bx/2,bz*0.30,"title",bk,aW,2.2*a5)end
local function aM(bd,bA,bB,now)
local line=V.line
if line==nil then return end
local aX=now-V.lineAt
if aX>G.ANNOUNCE_FRAMES then
V.line=nil
return
end
local aY=255*math.min(1,aX/6)*(aX>G.ANNOUNCE_FRAMES-15 and(G.ANNOUNCE_FRAMES-aX)/15 or 1)bd.text_centred(line.text,bA/2,bB*0.42,"heading",line.tone,aY)if line.sub~=nil then bd.text_centred(line.sub,bA/2,bB*0.42+30,"body","ink2",aY*0.9)end
end
function G.hud(aN,bl,sh,phase)
local now=J()if phase==OF.horde.OVER then
if V.sumAt==nil then
V.sumAt=now
if type(aN.banner_clear)=="function"then aN.banner_clear()end
end
aw(aN,bl,sh)return
end
V.sumAt=nil
aH(aN,bl,sh,now)aM(aN,bl,sh,now)end
G.FX_MOST=28
G.GRATE_OPEN_FRAMES=150
local FX={pieces={},grates={},built=false}G.fx=FX
local function blk(name)
local fn=(OF.shadowed~=nil and OF.shadowed.smlua_model_util_get_id)or _G["smlua_model_util_get_id"]if type(fn)~="function"then return nil end
local ok,id=pcall(fn,name)return ok and id or nil
end
local ao={plank=blk("of_blk_wdoakworn_geo"),dark=blk("of_blk_darkplanks_geo"),plaster=blk("of_blk_plastercream_geo"),stone=blk("of_blk_sbgreyworn_geo"),grate=blk("of_blk_steelgrate_geo")}
local function P(o)if OF.util~=nil and type(OF.util.owns)=="function"then return OF.util.owns(o)end
return o~=nil and o.activeFlags~=nil and o.activeFlags~=0
end
local function ax(model,x,y,z)if model==nil or OF.slots==nil or type(OF.slots.spawn_non_sync)~="function"then return nil end
return OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(o)o.oIntangibleTimer=-1
o.oInteractType=0
o.oCollisionDistance=0
end)end
local function aO(o,x,y,z,a8,yaw,bn,sx,sy,sz)if not P(o)then return end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
local ai=o.header.gfx
ai.pos.x,ai.pos.y,ai.pos.z=x,y,z
ai.angle.x,ai.angle.y,ai.angle.z=a8,yaw,bn
ai.scale.x,ai.scale.y,ai.scale.z=sx,sy,sz
end
local function R(x,y,z,id)if id==nil then return end
local m=gMarioStates[0]if m==nil or m.pos==nil then return end
local dx,dy,dz=x-m.pos.x,y-m.pos.y,z-m.pos.z
if dx*dx+dy*dy+dz*dz>2600*2600 then return end
local o=nil
for _,piece in ipairs(FX.pieces)do if P(piece.o)then o=piece.o break end end
if o~=nil then OF.gamemodes.round_sound_from(o,id)elseif OF.util.asks(OF.horde,"sound")then OF.horde.sound(id)end
end
local function ab(x,y,z,n,aZ,up,out,size,seed,floor)for k=1,n do
if#FX.pieces>=G.FX_MOST then return end
local kind=aZ[(k+seed)%#aZ+1]
local o=ax(ao[kind],x,y,z)if o~=nil then
local a=(seed*37+k*2399)%0x10000
local r=out*(0.5+((seed+k*13)%10)/20)FX.pieces[#FX.pieces+1]={o=o,x=x,y=y,z=z,floor=floor or y,vx=sins(a)*r,vz=coss(a)*r,vy=up*(0.7+((seed+k*7)%10)/30),spin=600+(k*911)%1400,yaw=a,s=size*(0.6+((k*5)%7)/14),long=kind=="plank"or kind=="dark",life=46,base=y}end
end
end
function G.splinters(x,y,z,seed,floor)ab(x,y,z,4,{"plank","dark"},9,6,0.07,seed or 1,floor)return true
end
local function U(x,y,z)if OF.util.asks(OF.celebrate,"puff")then pcall(OF.celebrate.puff,x,y,z)end
end
local function ay()if FX.built then return end
FX.built=true
for i,e in ipairs(OF.util.asks(OF.hordemaps,"entries")and OF.hordemaps.entries()or{})do
if e.kind=="vent"then
local o=ax(ao.grate,e.x,e.y+(e.top or 500)-12,e.z)if o~=nil then FX.grates[i]={o=o,e=e,openAt=nil}end
end
end
end
local function aB(now)for _,g in pairs(FX.grates)do
local e=g.e
local half=85
local a=0
if g.openAt~=nil then
local aj=now-g.openAt
if aj<8 then
a=aj/8
elseif aj<14 then
a=1+math.sin((aj-8)/6*math.pi)*0.08
elseif aj<G.GRATE_OPEN_FRAMES then
a=1-math.sin((aj-14)*0.25)*0.03*math.max(0,1-(aj-14)/40)elseif aj<G.GRATE_OPEN_FRAMES+30 then
local k=(aj-G.GRATE_OPEN_FRAMES)/30
a=1-k*k
else
g.openAt=nil
end
end
local aI=math.floor(a*0x3A00)
local hy,hz=e.y+(e.top or 500)-8,e.z-half
local bJ=hy-sins(aI)*half
local bK=hz+coss(aI)*half
aO(g.o,e.x,bJ-4,bK,aI,0,0,half*2/200,0.03,half*2/200)end
end
local function aC()for i=#FX.pieces,1,-1 do
local q=FX.pieces[i]q.life=q.life-1
q.vy=q.vy-3.2
q.x,q.y,q.z=q.x+q.vx,q.y+q.vy,q.z+q.vz
if q.y<q.floor then
q.y,q.vy,q.vx,q.vz,q.spin=q.floor,-q.vy*0.25,q.vx*0.5,q.vz*0.5,q.spin*0.4
end
q.yaw=(q.yaw+q.spin)%0x10000
local aU=q.life<10 and q.life/10 or 1
local bL=q.long and q.s*2.6 or q.s
aO(q.o,q.x,q.y,q.z,(q.yaw*3)%0x10000,q.yaw,(q.yaw*2)%0x10000,bL*aU,q.s*0.35*aU,q.s*aU)if q.life<=0 or not P(q.o)then
if P(q.o)then OF.util.optional("obj_mark_for_deletion",nil,q.o)end
table.remove(FX.pieces,i)end
end
end
local function aV(p,now)
local e=O.ENTRY~=nil and O.ENTRY[p.state]or nil
if e==nil then return end
local aP=(p.t or 0)+(now-(p.at or now))
local am=p.hzFx or{}p.hzFx=am
if am.state~=p.state then
am.state,am.beats=p.state,{}end
local function ah(beat)if am.beats[beat]then return false end
am.beats[beat]=true
return true
end
local index=p.entry or O.entry_near(p.x,p.z,e.kind)
local aQ=index and OF.hordemaps.entries()[index]or nil
local x,y,z=p.x,p.y,p.z
if p.state==O.EMERGE then
if aP>=0 and ah("rumble")then
U(x,y+10,z)R(x,y,z,SOUND_GENERAL_ELEVATOR_MOVE or SOUND_ACTION_TERRAIN_HEAVY_LANDING)end
if aP>=6 and ah("burst")then
ab(x,y+4,z,7,{"plank","dark","plank","stone"},22,7,0.14,p.id or 1)U(x,y+20,z)R(x,y,z,SOUND_GENERAL_BREAK_BOX)end
if aP>=32 and ah("knee")then U(x,y+6,z)end
elseif p.state==O.VENT then
if ah("open")then
if aQ~=nil and FX.grates[index]~=nil then FX.grates[index].openAt=now end
local top=y+(aQ~=nil and aQ.top or 500)ab(x,top-20,z,3,{"plaster","stone"},-2,2,0.08,p.id or 1,y)R(x,top,z,SOUND_GENERAL_METAL_POUND or SOUND_GENERAL_OPEN_IRON_DOOR)end
if aP>=e.land and ah("land")then
U(x,y+6,z)R(x,y,z,SOUND_ACTION_TERRAIN_HEAVY_LANDING or SOUND_GENERAL_BIG_POUND)end
elseif p.state==O.CEIL then
if ah("fall")then
local top=y+(aQ~=nil and aQ.top or 500)ab(x,top-30,z,6,{"plaster","plank","plaster","stone"},-1,4,0.12,p.id or 1,y)U(x,top-40,z)R(x,top,z,SOUND_GENERAL_WALL_EXPLOSION or SOUND_GENERAL_BREAK_BOX)end
if aP>=e.land and ah("land")then
U(x,y+6,z)R(x,y,z,SOUND_GENERAL_BIG_POUND or SOUND_ACTION_TERRAIN_HEAVY_LANDING)end
end
end
local function ap()
local now=J()ay()for _,p in pairs(O.puppets or{})do
if O.ENTRY~=nil and O.ENTRY[p.state or 0]~=nil then pcall(aV,p,now)end
end
aC()aB(now)end
local function aD()for _,q in ipairs(FX.pieces)do
if P(q.o)then OF.util.optional("obj_mark_for_deletion",nil,q.o)end
end
for _,g in pairs(FX.grates)do
if P(g.o)then OF.util.optional("obj_mark_for_deletion",nil,g.o)end
end
FX.pieces,FX.grates,FX.built={},{},false
end
G.VOICE={groan={"sound/of_zv_groan_1.mp3","sound/of_zv_groan_2.mp3","sound/of_zv_groan_3.mp3"},moan={"sound/of_zv_moan_1.mp3"},sees={"sound/of_zv_sees_1.mp3","sound/of_zv_sees_2.mp3"},scream={"sound/of_zv_scream_1.mp3","sound/of_zv_scream_2.mp3"},attack={"sound/of_zv_attack_1.mp3","sound/of_zv_attack_2.mp3","sound/of_zv_attack_3.mp3"},hurt={"sound/of_zv_hurt_1.mp3","sound/of_zv_hurt_2.mp3"},death={"sound/of_zv_death_1.mp3","sound/of_zv_death_2.mp3"},tear={"sound/of_zv_tear_1.mp3","sound/of_zv_tear_2.mp3"},crawl={"sound/of_zv_crawl_1.mp3","sound/of_zv_crawl_2.mp3"},bed={"sound/of_zv_bed_1.mp3"},brute_groan={"sound/of_zv_brute_groan_1.mp3"},brute_sees={"sound/of_zv_brute_sees_1.mp3"},brute_attack={"sound/of_zv_brute_attack_1.mp3"},brute_hurt={"sound/of_zv_brute_hurt_1.mp3"},brute_death={"sound/of_zv_brute_death_1.mp3"},shriek={"sound/of_zv_shriek_1.mp3","sound/of_zv_shriek_2.mp3"},burst={"sound/of_zv_burst_1.mp3","sound/of_zv_burst_2.mp3"},split={"sound/of_zv_split_1.mp3"},wheeze={"sound/of_zv_wheeze_1.mp3","sound/of_zv_wheeze_2.mp3"},hiss={"sound/of_zv_hiss_1.mp3","sound/of_zv_hiss_2.mp3"},lunge={"sound/of_zv_pounce_1.mp3"},}G.VOICE_CUE={death={54,6,1.0},attack={24,5,0.95},scream={46,4,1.0},sees={46,4,0.9},hurt={17,3,0.8},tear={48,2,0.75},crawl={64,1,0.8},moan={78,1,0.75},groan={64,1,0.7},shriek={52,6,1.0},burst={30,6,1.0},split={34,6,0.95},wheeze={60,1,0.75},hiss={32,6,1.0},lunge={16,6,1.0},}G.BRUTE={groan="brute_groan",moan="brute_groan",sees="brute_sees",scream="brute_sees",attack="brute_attack",hurt="brute_hurt",death="brute_death",tear="brute_groan"}G.VOICE_MOST,G.VOICE_STARTS,G.VOICE_RANGE,G.VOICE_FULL=6,2,3600,350
G.GROAN_EVERY,G.TEAR_EVERY,G.HURT_GAP={150,300},75,18
G.BED_FROM,G.BED_GAIN,G.BED_FRAMES=6,0.3,112
local VO={handles={},last={},playing={},bedAt=-999}G.voices=VO
function G.prefetch()
local mp=OF.mappacks
if mp==nil or type(mp.prefetch_rows)~="function"then return false end
return mp.prefetch_rows(G.VOICE)end
local function ad(path)
local a6=VO.handles[path]if a6~=nil then return a6 or nil end
local bC=OF.mappacks
if bC==nil or type(bC.audio)~="function"then return nil end
local az,a9=OF.mappacks.audio(path,false)if az~=nil then VO.handles[path]=az return az end
if a9~="pending"then VO.handles[path]=false end
return nil
end
function G.voice_take(a7,bo)
local list=G.VOICE[a7]if list==nil or#list==0 then return nil end
local n=#list
local at=(math.floor(bo or math.random(1,1000))%n)+1
if n>1 and at==VO.last[a7]then at=at%n+1 end
VO.last[a7]=at
return list[at]end
function G.voice_gain(d)if d<=G.VOICE_FULL then return 1 end
if d>=G.VOICE_RANGE then return 0 end
local k=1-(d-G.VOICE_FULL)/(G.VOICE_RANGE-G.VOICE_FULL)return k*k
end
local function ak(now)
local n=0
for i=#VO.playing,1,-1 do
if VO.playing[i]<=now then table.remove(VO.playing,i)else n=n+1 end
end
return n
end
function G.voice_at(bf,x,y,z,level,force)
local now=J()
local row=G.VOICE_CUE[bf]or{48,1,1}if not force and ak(now)>=G.VOICE_MOST then return false end
local path=G.voice_take(bf)
local aR=path~=nil and ad(path)or nil
if aR==nil or type(audio_sample_play)~="function"then return false end
local ba=OF.soundset~=nil and type(OF.soundset.gain)=="function"and OF.soundset.gain("voice")or 1
pcall(audio_sample_play,aR,{x=x,y=y,z=z},(level or 1)*row[3]*ba)table.insert(VO.playing,now+row[1])return true
end
function G.camera_at()
local c=gLakituState~=nil and gLakituState.pos or nil
if c~=nil then return c.x,c.y,c.z end
local m=gMarioStates[0]if m~=nil and m.pos~=nil then return m.pos.x,m.pos.y,m.pos.z end
return 0,0,0
end
function G.voice_wants(p,now)
local vo=p.vo
if vo==nil then
vo={state=p.state,hp=p.hp,atk=p.atk,groanAt=now+math.random(G.GROAN_EVERY[1],G.GROAN_EVERY[2]),tearAt=now,hurtAt=-99,said=false}p.vo=vo
return nil
end
local N=nil
local was=vo.state
if p.state~=was then
vo.state=p.state
if p.state==O.DEAD then N="death"elseif p.state==O.CHASE and not vo.said then
vo.said=true
N=(p.pace or 0)>=26 and"scream"or"sees"end
end
if N==nil and p.atk~=vo.atk then
vo.atk=p.atk
if p.state==O.SWIPE then N="attack"end
end
if N==nil and p.hp~=nil and vo.hp~=nil and p.hp<vo.hp and p.state~=O.DEAD
and now-vo.hurtAt>=G.HURT_GAP then
vo.hurtAt=now
N="hurt"end
vo.hp=p.hp
if N==nil and p.state==O.TEAR and now>=vo.tearAt then
vo.tearAt=now+G.TEAR_EVERY
N="tear"end
if N==nil and(p.state==O.CHASE or p.state==O.APPROACH)and now>=vo.groanAt then
vo.groanAt=now+math.random(G.GROAN_EVERY[1],G.GROAN_EVERY[2])N=p.legless and"crawl"or(math.random(1,4)==1 and"moan"or"groan")end
if N==nil then return nil end
if p.legless and(N=="sees"or N=="scream")then N="crawl"end
local kind=O.KIND_BY_ID[p.kind or 1]if kind~=nil and type(kind.voices)=="table"then
N=kind.voices[N]if N==nil then return nil end
local row=G.VOICE_CUE[N]or{48,1,1}return N,row[2]end
if kind~=nil and(kind.key=="porter"or kind.brute)and G.BRUTE[N]~=nil then N=G.BRUTE[N]end
if kind~=nil and kind.key=="puffcap"and(N=="groan"or N=="moan")then N="wheeze"end
if kind~=nil and(kind.key=="puffcap"or kind.key=="splitter")and N=="death"and not p.legless then
return nil
end
local row=G.VOICE_CUE[N]or G.VOICE_CUE[string.gsub(N,"^brute_","")]or{48,1,1}return N,row[2]end
function G.voices_frame()
local now=J()
local cx,cy,cz=G.camera_at()
local wants={}for _,p in pairs(O.puppets or{})do
local bg,bp=G.voice_wants(p,now)if bg~=nil then
local x,y,z=p.dx or p.x,(p.dy or p.y)+120,p.dz or p.z
local d=math.sqrt((x-cx)^2+(y-cy)^2+(z-cz)^2)
local g=G.voice_gain(d)if g>0.03 then wants[#wants+1]={cue=bg,rank=bp,d=d,g=g,x=x,y=y,z=z}end
end
end
table.sort(wants,function(a,b)if a.rank~=b.rank then return a.rank>b.rank end
return a.d<b.d
end)
local ag=0
for _,w in ipairs(wants)do
if ag>=G.VOICE_STARTS then break end
local bq=ak(now)if bq<G.VOICE_MOST-(w.rank<=1 and 2 or 0)then
if G.voice_at(w.cue,w.x,w.y,w.z,w.g)then ag=ag+1 end
end
end
local data=O.latest~=nil and O.latest()or nil
local a_=data~=nil and(data.alive or 0)or 0
local phase=OF.horde.state()if phase==OF.horde.ACTIVE and a_>=G.BED_FROM and now-VO.bedAt>=G.BED_FRAMES then
VO.bedAt=now
local aS=ad(G.VOICE.bed[1])if aS~=nil and type(audio_sample_play)=="function"then
pcall(audio_sample_play,aS,{x=cx,y=cy,z=cz},G.BED_GAIN*math.min(1,a_/24))end
end
return ag
end
function G.voices_off()VO.last,VO.playing,VO.bedAt={},{},-999
end
function G.frame()aA()ap()G.voices_frame()end
function G.stand_down()aD()G.voices_off()V.round,V.roundAt,V.special,V.line,V.sumAt,V.specialRound=0,-999,nil,nil,nil,nil
if OF.util.is_host()and gGlobalSyncTable[G.SUM_KEY]~=nil then OF.util.publish(G.SUM_KEY,nil)end
if OF.util.is_host()and gGlobalSyncTable[G.SUM2_KEY]~=nil then OF.util.publish(G.SUM2_KEY,nil)end
end
OF.horde.on("game_over",function(round)G.write_summary(round)end)
OF.horde.plug("show",{frame=function()G.frame()end,hud=function(bD,bM,bN,phase)G.hud(bD,bM,bN,phase)end,stand_down=function()G.stand_down()end,})
function G.ready()return type(G.pick)=="function"and type(G.wear)=="function"end
