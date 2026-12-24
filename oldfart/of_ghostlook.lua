OF=OF or{}
OF.ghostlook=OF.ghostlook or{}
local G=OF.ghostlook
G.MARK=0x47484C4B
G.LIGHT={64,44,112}G.SHADE={10,4,26}G.ALPHA=153
G.objs=G.objs or{}G.models=G.models or{}
local O=GRAPH_RENDER_INVISIBLE or 16
local P=GRAPH_RENDER_HAS_ANIMATION or 32
local ab={}
local function aV()
local c=OF.clones
if c~=nil and type(c.LIGHT)=="table"and type(c.SHADE)=="table"then
return c.LIGHT,c.SHADE,tonumber(c.OTHERS_ALPHA)or G.ALPHA
end
return G.LIGHT,G.SHADE,G.ALPHA
end
local function aH(o)return o~=nil and o.activeFlags~=0 and o.oBehParams==G.MARK and OF.util.owns(o)end
local function aB(x,y,z)
local bhv=id_bhvBlackSmokeUpward or id_bhvStarKeyCollectionPuffSpawner
if bhv==nil or OF.slots==nil then return false end
OF.slots.spawn_non_sync(bhv,E_MODEL_NONE or 0,x,y+40,z,nil)if SOUND_GENERAL_VANISH_SFX~=nil then
OF.util.optional("play_sound",nil,SOUND_GENERAL_VANISH_SFX,{x=x,y=y,z=z})end
return true
end
function G.object(key)
local o=G.objs[key]if aH(o)then return o end
return nil
end
function G.remove(key)
local o=G.objs[key]if aH(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
G.objs[key],G.models[key]=nil,nil
end
function G.hide(key)
local o=G.object(key)if o==nil then return false end
local aC=o.header.gfx.node
if not OF.util.has_flag(aC.flags,O)then
aC.flags=OF.util.add_flag(aC.flags,O)aB(o.oPosX,o.oPosY,o.oPosZ)end
return true
end
function G.show(key,X,model,x,y,z,ai,yaw,aq,aD,frame)if model==nil or id_bhvStaticObject==nil then return nil end
local o=G.object(key)if o~=nil and G.models[key]~=model then
G.remove(key)o=nil
end
local ad=false
if o==nil then
o=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(n)n.globalPlayerIndex=X
n.hookRender=1
n.oBehParams=G.MARK
n.oIntangibleTimer=-1
n.oInteractType=0
n.oCollisionDistance=0
end)if o==nil then return nil end
G.objs[key],G.models[key]=o,model
ad=true
end
o.globalPlayerIndex=X
local aa=o.header.gfx
local flags=tonumber(aa.node.flags)or 0
if OF.util.has_flag(flags,O)then
flags=flags-O
ad=true
end
if OF.util.has_flag(flags,P)then flags=flags-P end
aa.node.flags=flags
ai,yaw,aq=ai or 0,yaw or 0,aq or 0
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=ai,yaw,aq
o.oMoveAngleYaw=yaw
aa.pos.x,aa.pos.y,aa.pos.z=x,y,z
aa.angle.x,aa.angle.y,aa.angle.z=ai,yaw,aq
local am=aD~=nil and OF.util.asks(OF.replay,"anim_pointer")and OF.replay.anim_pointer(aD)or nil
if am~=nil and aa.animInfo~=nil then
local ak=aa.animInfo
ak.curAnim=am
ak.animID=aD
ak.animAccel=0
ak.animFrame=frame or 0
ak.animYTrans=(OF.replay and OF.replay.ROOT_SCALE)or 0xBD
end
if ad then aB(x,y,z)end
return o
end
local function ao(s)
local m=s~=nil and gMarioStates[s]or nil
return m~=nil and m.marioBodyState or nil
end
local function aL(s,J,own)
local light,av,aQ=aV()if ab[s]==nil then
ab[s]={J.lightR,J.lightG,J.lightB,J.shadeR,J.shadeG,J.shadeB,J.modelState}end
J.lightR,J.lightG,J.lightB=light[1],light[2],light[3]J.shadeR,J.shadeG,J.shadeB=av[1],av[2],av[3]
local aI=tonumber(own and J.modelState or ab[s][7])or 0
J.modelState=aI-aI%0x200+0x100+aQ
end
local function R(s)
local T=ao(s)
local was=ab[s]if was==nil or T==nil then return false end
ab[s]=nil
T.lightR,T.lightG,T.lightB=was[1],was[2],was[3]T.shadeR,T.shadeG,T.shadeB=was[4],was[5],was[6]T.modelState=was[7]return true
end
G.worn=G.worn or{}
function G.wear_body(s,on)if s==nil then return false end
if on then
G.worn[s]=true
return true
end
if G.worn[s]then
G.worn[s]=nil
R(s)end
return false
end
function G.light_back()
local n=0
for s in pairs(ab)do
if not G.worn[s]and R(s)then n=n+1 end
end
return n
end
function G.vanish_at(x,y,z)return aB(x,y,z)end
function G.on_render(o)if o==nil or o.globalPlayerIndex==nil then return false end
local s=OF.util.local_from_global(o.globalPlayerIndex)if s==nil then return false end
local aE=ao(s)if aE==nil then return false end
if o.oBehParams==G.MARK then
aL(s,aE)return true
end
local m=gMarioStates[s]if m~=nil and o==m.marioObj then
if G.worn[s]then
aL(s,aE,true)return true
end
if ab[s]~=nil then R(s)end
end
return false
end
if HOOK_ON_OBJECT_RENDER~=nil then
hook_event(HOOK_ON_OBJECT_RENDER,G.on_render,{group="any"})end
do
local race=G.race or{}G.race=race
race.OPTION_KEY="ghosts"race.OPTION={key="ghosts",name="Ghosts",default="both",help="who runs beside you, half see-through - your best and the lobby's record on this map",choices={{key="off",name="off",help="no ghosts - a run is still timed and your best kept"},{key="mine",name="mine",help="your own best run on this map races beside you"},{key="record",name="record",help="the lobby's fastest run on this map races beside you"},{key="both",name="both",help="your best and the lobby's record, the gap to the nearer at the top"},},}race.MODES={vaultline={},skytumble={scale=0.55,extra={"laps"},racing=function(mode)if type(mode.clock_face)~="function"then return true end
local ok,face=pcall(mode.clock_face)return ok and face~=nil
end},plunge={},onoffclimb={solo=true},glassbridge={solo=true},shellrace={solo=true,extra={"laps","class","format","items"}},flood={solo=true,extra={"top"}},tethertower={solo=true},line={solo=true},skyrally={solo=true,extra={"rsize"},racing=function()
local SR=OF.gm_skyrally
return SR~=nil and SR.S~=nil and SR.S.state=="fly"end},}race.GAP_EVERY=3
race.GAP_SPAN=90
race.GAP_FAR=1500
race.GAP_HOLD=4*30
race.GAP_DROP=30
race.MASTER=1.05
function race.choice(ap)
local M=OF.gamemodes
if M==nil then return"off"end
local v=ap~=nil and M.option_pick(ap,race.OPTION_KEY)or M.option_now(race.OPTION_KEY)if v=="mine"or v=="record"or v=="both"then return v end
return"off"end
function race.shows(choice,kind)if kind=="pb"then return choice=="mine"or choice=="both"end
return choice=="record"or choice=="both"end
function race.adopt(mode)
local a3=type(mode)=="table"and race.MODES[mode.key]or nil
if a3==nil then return false end
mode.options=mode.options or{}for _,o in ipairs(mode.options)do
if o.key==race.OPTION_KEY then return false end
end
table.insert(mode.options,race.OPTION)if a3.solo and(tonumber(mode.minPlayers)or 2)>1 then
local own=mode.alone_ok
mode.alone_ok=function()if type(own)=="function"and own()==true then return true end
return race.choice(mode.key)~="off"end
end
return true
end
function race.course_key(mode)
local a4=mode~=nil and race.MODES[mode.key]or nil
local bb=OF.records
if a4==nil or bb==nil then return nil,""end
local aF,az=bb.place_key()
local aw=""for _,aM in ipairs(a4.extra or{})do
local v=OF.gamemodes.option_now(aM)if v~=nil then aw=aw.."."..tostring(v)end
end
return bb.squash("m."..mode.key..".ghost."..aF..aw),az
end
function race.here_loc()
local aW=gNetworkPlayers[0]if aW==nil then return 0 end
return(aW.currLevelNum or 0)*16+(aW.currAreaIndex or 0)end
function race.grav_dir()
local g=OF.gravity
if g==nil or g.auto==nil or not g.auto.on then return 0 end
return math.floor(tonumber(g.auto.dir)or 0)%8
end
local function ah(l)
local bg=OF.records~=nil and OF.records.ghost or nil
return(tonumber(l)or 0)%((bg~=nil and bg.LOC_ROOM)or 0x100000)end
race.room_of=ah
local function short(v)v=math.floor(tonumber(v)or 0)return(v+32768)%65536-32768
end
function race.record(U,k,m)
local S=OF.speedrun
if S==nil or U==nil or m==nil or m.marioObj==nil then return false end
if k<U.n or k>=S.GHOST_MOST then return false end
local aS=m.marioObj.header.gfx
local x,y,z,ax,yaw,aG
if OF.util.asks(OF.replay,"drawn_pose")then
x,y,z,ax,yaw,aG=OF.replay.drawn_pose(m,aS)else
x,y,z,ax,yaw,aG=m.pos.x,m.pos.y,m.pos.z,0,m.faceAngle.y,0
end
local ay=aS.animInfo
local bh=OF.records~=nil and OF.records.ghost or nil
local a5=race.here_loc()+race.grav_dir()*((bh~=nil and bh.LOC_ROOM)or 0x100000)
local ok,sample=pcall(string.pack,S.GHOST_FORMAT,tonumber(x)or 0,tonumber(y)or 0,tonumber(z)or 0,short(ax),short(yaw),short(aG),short(ay~=nil and ay.animID or 0),short(ay~=nil and ay.animFrame or 0),a5%0x100000000)if not ok then return false end
for _=U.n,k do
U.open[#U.open+1]=sample
if#U.open>=S.GHOST_CHUNK then
U.chunks[#U.chunks+1]=table.concat(U.open)U.open={}end
end
U.n=k+1
return true
end
function race.loc_at(aT,i)
local S=OF.speedrun
if S==nil or aT==nil then return nil end
local l=select(9,S.ghost_point(aT,i))return l
end
function race.nearest(aJ,x,y,z,room,aX)
local S=OF.speedrun
if S==nil or aJ==nil or(aJ.n or 0)<=0 then return nil end
local from=math.max(0,math.floor(aX or 0)-race.GAP_SPAN//3)
local to=math.min(aJ.n-1,from+race.GAP_SPAN)
local best,aj=nil,nil
for i=from,to do
local gx,gy,gz,_,_,_,_,_,l=S.ghost_point(aJ,i)if gx~=nil and ah(l)==room then
local dx,dy,dz=gx-x,gy-y,gz-z
local d=dx*dx+dy*dy+dz*dz
if aj==nil or d<aj then best,aj=i,d end
end
end
if best==nil then return nil end
return best,math.sqrt(aj)end
function race.gap_of(frames,index,pace)
local S=OF.speedrun
local every=S~=nil and S.GHOST_EVERY or 2
return(frames-index*every/(pace or 1))/30
end
function race.gap_text(aN)if aN==nil then return nil end
if math.abs(aN)<0.05 then return"0.0"end
return string.format("%+.1f",aN)end
function race.draw_gap(aK,label)
local H=OF.hud
if H==nil or aK==nil or(OF.util.asks(H,"blocked")and H.blocked())then return false end
local text=race.gap_text(aK)
local w=H.screen()
local tw=math.max(H.measure(text,"heading"),H.measure(label or"","caption"))+24
local th=34
local y=OF.util.asks(OF.util,"hud_claim")and OF.util.hud_claim(th+race.GAP_DROP,4,tw)or 60
y=y+race.GAP_DROP
local x=(w-tw)/2
H.plate(x,y,tw,th,{alpha=0.85})H.text_centred(text,w/2,y+12,"heading",aK>0.04 and"bad"or(aK<-0.04 and"good"or"ink"))if label~=nil then H.text_centred(label,w/2,y+27,"caption","mute")end
return true
end
local function aA(aO)
local S=OF.speedrun
if aO~=nil and S~=nil and S.GHOST_CHAR_MODELS~=nil then
local name=S.GHOST_CHAR_MODELS[aO]
local model=name~=nil and rawget(_G,name)or nil
if model~=nil then return model end
end
local m=gMarioStates[0]if m==nil or m.marioObj==nil then return nil end
return OF.slots.model_of(m.marioObj)end
function race.place(key,g,t,aY,scale,pace)
local S=OF.speedrun
if g==nil or g.rec==nil or S==nil then
G.remove(key)return nil
end
local at=t*(pace or 1)
local x,y,z,yaw,aZ,frame,aR,a_=S.ghost_sample(g,at,nil)
local i=math.floor(at/S.GHOST_EVERY)if x==nil or ah(race.loc_at(g.rec,math.min(i,g.rec.n-1)))~=race.here_loc()then
G.hide(key)return nil
end
local me=gNetworkPlayers[0]
local o=G.show(key,me~=nil and me.globalIndex or 0,aA(aY),x,y,z,aR,yaw,a_,aZ,frame)if o~=nil then
local sc=scale or 1
o.header.gfx.scale.x,o.header.gfx.scale.y,o.header.gfx.scale.z=sc,sc,sc
local mine=gMarioStates[0].marioObj
if mine~=nil then mine.hookRender=1 end
end
return o
end
race.KEYS={pb="gr.pb",rec="gr.rec"}
function race.clear()for _,key in pairs(race.KEYS)do G.remove(key)end
end
race.run=nil
race.lastRun=nil
race.book=nil
function race.last_run(cat)
local r=race.lastRun
if r==nil or r.cat~=cat then return nil end
return r
end
local function al()
local Gr=OF.groups
return Gr~=nil and Gr.of(0)==Gr.MODE
end
local function ag(mode,a6)if type(a6.racing)=="function"then
local ok,yes=pcall(a6.racing,mode)return ok and yes==true
end
return true
end
function race.record_of(cat)
local bd=OF.records~=nil and OF.records.ghost or nil
if bd==nil or bd.want==nil or cat==nil then return nil end
return bd.want(cat,1)end
function race.finish(run)
local S=OF.speedrun
run.done,run.time=true,run.frames
if run.rec==nil or run.rec.n<=0 or S==nil then return false end
race.lastRun={cat=run.cat,rec=run.rec,time=run.time,slot=run.cat}
local had=S.ghost_of(run.cat)if had~=nil and(tonumber(had.time)or 0)>0 and run.time>=had.time then return false end
S.ghost_set(run.cat,run.rec,run.time)S.pb_put(run.cat,run.rec,run.time)run.newBest=true
if OF.util.asks(OF.notify,"show")then
OF.notify.show(OF.lang.fill("New best on @: @",run.name~=""and run.name or OF.lang.t("this map"),S.format_time(run.time)),"star",4)end
return true
end
function race.local_frame(mode,a0)
local M,S=OF.gamemodes,OF.speedrun
local st=M.state()
local live=al()and(st==M.COUNTDOWN or st==M.ACTIVE)if not live or S==nil then
race.run=nil
race.clear()return
end
local run=race.run
if run==nil or run.mode~=mode.key then
local cat,name=race.course_key(mode)if cat==nil then return end
run={mode=mode.key,cat=cat,name=name or"",frames=0,rec=nil,done=false,near=0}race.run=run
local a9=OF.records~=nil and OF.records.ghost or nil
if a9~=nil and a9.held~=nil then a9.held[cat.."#1"],a9.asked[cat.."#1"]=nil,nil end
end
if st==M.ACTIVE and not run.fixed then
run.fixed=true
local cat,name=race.course_key(mode)if cat~=nil and cat~=run.cat then
run.cat,run.name=cat,name or""
local ba=OF.records~=nil and OF.records.ghost or nil
if ba~=nil and ba.held~=nil then ba.held[cat.."#1"],ba.asked[cat.."#1"]=nil,nil end
end
end
local choice=race.choice()
local pb=race.shows(choice,"pb")and S.ghost_of(run.cat)or nil
local rg=race.shows(choice,"rec")and race.record_of(run.cat)or nil
if rg~=nil and rg.yours and pb~=nil and pb.time==rg.v then rg=nil end
if st~=M.ACTIVE or not OF.util.can_play(0)then
race.clear()return
end
local m=gMarioStates[0]if not run.done and run.frames>0 and M.player_done(0)and not M.is_out(0)then race.finish(run)end
if not run.done and ag(mode,a0)then
run.rec=run.rec or{n=0,chunks={},open={},from=0}race.record(run.rec,run.frames//S.GHOST_EVERY,m)run.frames=run.frames+1
end
local t=run.done and run.time or run.frames
race.place(race.KEYS.pb,pb,t,nil,a0.scale)race.place(race.KEYS.rec,rg,t,rg~=nil and not rg.yours and(rg.char or"M")or nil,a0.scale)
local target=pb or rg
if run.done then
run.after=(run.after or 0)+1
return
end
if target==nil or run.frames<30 then
run.gap=nil
return
end
run.label=target==pb and OF.lang.t("vs your best")or OF.lang.t("vs the record")if run.frames%race.GAP_EVERY==0 then
local i,d=race.nearest(target.rec,m.pos.x,m.pos.y,m.pos.z,race.here_loc(),run.near)if i~=nil and d<=race.GAP_FAR then
run.near=i
run.gap=race.gap_of(run.frames,i)else
run.gap=nil
end
end
end
function race.host_frame(mode,bf)
local M,bi=OF.gamemodes,OF.records
if not OF.util.is_host()or bi==nil or M.state()~=M.ACTIVE then
if M.state()~=M.ACTIVE then race.book=nil end
return
end
local N=race.book
if N==nil or N.mode~=mode.key then
local cat,name=race.course_key(mode)if cat==nil then return end
N={mode=mode.key,cat=cat,name=name or"",frames=0,done={},seen={}}race.book=N
end
if N.frames>0 then
local played=M.played()for _,entry in ipairs(played)do
local li=entry.localIndex
local np=gNetworkPlayers[li]if np~=nil and not N.done[np.globalIndex]and M.player_done(li)and not M.is_out(li)then
N.done[np.globalIndex]=true
race.offer(N,li,np,#played)end
end
end
if ag(mode,bf)then
local a7=bi.ghost
local every=a7~=nil and a7.WATCH_EVERY or 30
if a7~=nil and a7.watch_into~=nil and N.frames%every==0 then
a7.watch_into(N.seen,N.frames//every)end
N.frames=N.frames+1
end
end
function race.offer(ae,a1,a8,count)
local aU=OF.records
if not aU.ready(true)then return nil end
local time=ae.frames
if a1==0 and race.lastRun~=nil and race.lastRun.cat==ae.cat then time=race.lastRun.time end
local label=ae.name~=""and OF.lang.fill("@ (@)","Fastest run",ae.name)or"Fastest run"
local who,aP=OF.util.player_id(a1),aU.char_of(a1)
local place=aU.offer(ae.cat,"l",label,time,who,a8.name,aP,aU.today(),count)if place~=nil and aU.ghost~=nil and aU.ghost.ask_one~=nil then
aU.ghost.ask_one(ae.cat,who,time,a8.globalIndex,aP,ae.seen)end
aU.flush()return place
end
function race.update()
local M=OF.gamemodes
if M==nil then return end
local mode=M.current()
local a2=mode~=nil and race.MODES[mode.key]or nil
if a2==nil or not M.is_running()then
if race.run~=nil then race.clear()end
race.run,race.book=nil,nil
return
end
race.local_frame(mode,a2)race.host_frame(mode,a2)end
function race.hud()
local run=race.run
if run==nil or run.gap==nil or not al()then return false end
if run.done and(run.after or 0)>race.GAP_HOLD then return false end
return race.draw_gap(run.gap,run.label)end
hook_event(HOOK_UPDATE,function()race.update()end,{group="any"})hook_event(HOOK_ON_LEVEL_INIT,function()if race.run~=nil then race.run.near=0 end
end,{group="any"})end
function G.ready()return true
end
