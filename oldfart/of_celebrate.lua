OF=OF or{}
OF.celebrate=OF.celebrate or{}
local G=OF.celebrate
local bs={
{key="off",blurb="the chat line and nothing else",
help="a round ends with no sound, no shimmer and your camera left alone"},
{key="minimal",blurb="the camera stop, the sound and your placing",
help="marks the end and shows where you came, without the ending sequence"},
{key="full",blurb="the whole ending, the star and all",
help="plays a round's ending the way the game plays a star's"},
}
local bL={}
for _,level in ipairs(bs)do bL[level.key]=level.blurb end
local aU="full"
function G.presentation()
return aU
end
local function O()
return aU~="off"
end
local function U()
return aU=="full"
end
function G.showing()
return O()
end
function G.spectacle()
return U()
end
function G.levels()
local list={}
for index,level in ipairs(bs)do
list[index]={key=level.key,blurb=level.blurb,
help=level.help}
end
return list
end
function G.set_presentation(name)
name=string.lower(tostring(name or""))
if bL[name]==nil then
return false,"Presentation is off, minimal or full."
end
aU=name
if not O()then G.stand_down()end
return true
end
G.particles=G.particles or{}
local aq=1009
local aD=0
local aQ=0
local bi=623
local bt=385
local function scaled(seed,bM)
return math.floor(seed*(bM*2+1)/aq)-bM
end
local function a3(b2)
aD=(aD+bi)%aq
return scaled(aD,b2)
end
local function bj(b3)
aQ=(aQ+bt)%aq
return scaled(aQ,b3)
end
G.WEATHER={
rain={drops=70,fall=15,lean=-1.6,long=11,storm=false},
storm={drops=130,fall=19,lean=-2.6,long=14,storm=true},
}
G.RAIN_MAX=140
G.RAIN_COLOUR={r=178,g=202,b=232}
G.RAIN_ALPHA=120
function G.drop_paint(kind)
local c=G.RAIN_COLOUR
return kind.r or c.r,kind.g or c.g,kind.b or c.b,kind.a or G.RAIN_ALPHA,kind.wide or 1
end
G.STRIKES={
{wait=210,delay=62,peak=150},
{wait=130,delay=38,peak=190},
{wait=260,delay=88,peak=110},
{wait=95,delay=14,peak=235},
{wait=175,delay=50,peak=165},
{wait=320,delay=74,peak=125},
{wait=110,delay=22,peak=215},
}
G.FLASH={1.0,0.45,0.95,0.60,0.35,0.18,0.07}
function G.storm_new(kind)
local cc={kind=kind,drops={},at=0,wait=0,strikes=0,flash=0,peak=0,
bang=nil,far=false}
if kind~=nil and G.WEATHER[kind].storm then
cc.wait=G.STRIKES[1].wait
end
return cc
end
function G.storm_flash(bU)
local bN=G.FLASH
if bU==nil or bU.flash<=0 or bU.flash>#bN then return 0 end
return math.floor(bU.peak*bN[bU.flash])
end
function G.storm_tick(st,bR,bu)
local aI=nil
if st.bang~=nil then
st.bang=st.bang-1
if st.bang<=0 then
st.bang=nil
aI=st.far and SOUND_GENERAL_VOLCANO_EXPLOSION or SOUND_GENERAL_BOWSER_BOMB_EXPLOSION
end
end
if st.flash>0 then st.flash=st.flash+1 end
if st.flash>#G.FLASH then st.flash=0 end
if st.kind==nil or not G.WEATHER[st.kind].storm then return aI end
if not bR then return aI end
st.wait=st.wait-1
if st.wait>0 then return aI end
local aJ=G.STRIKES
st.at=(st.at%#aJ)+1
local a8=aJ[st.at]
st.wait=aJ[(st.at%#aJ)+1].wait
st.strikes=st.strikes+1
if bu then
st.flash=1
st.peak=a8.peak
end
st.bang=a8.delay
st.far=a8.delay>=40
return aI
end
function G.rain_frame(b8,width,height,across,bV,bW,hidden)
local kind=G.WEATHER[b8.kind]
local dr,dg,db,da,b4=G.drop_paint(kind)
local b9=kind.lean
local aK=b8.drops
local wanted=math.min(kind.drops,G.RAIN_MAX)
while#aK<wanted do
table.insert(aK,{
x=width*0.5+across(math.floor(width*0.62)),
y=bV(math.floor(height)),
})
end
while#aK>wanted do table.remove(aK)end
for index=1,#aK do
local one=aK[index]
one.y=one.y+kind.fall
one.x=one.x+b9
if one.y>height or one.x<-kind.long or one.x>width+kind.long then
one.y=-kind.long-math.abs(bV(math.floor(height*0.5)))
one.x=width*0.5+across(math.floor(width*0.62))
elseif not hidden then
bW(one.x,one.y,b4,kind.long,dr,dg,db,da)
end
end
local bO=G.storm_flash(b8)
if bO>0 and not hidden then
bW(0,0,width,height,255,255,255,bO)
end
end
function G.muffled()
return false
end
local N=G.storm_new(nil)
function G.weather_kinds()
local out={}
for name in pairs(G.WEATHER)do table.insert(out,name)end
table.sort(out)
return out
end
function G.weather()
return N.kind
end
function G.rain_live()
return#N.drops
end
function G.storm_strikes()
return N.strikes
end
function G.bang_left()
return N.bang
end
function G.flash_alpha()
return G.storm_flash(N)
end
local function a9()
local b5=N.drops
N=G.storm_new(N.kind)
N.wait,N.drops=0,b5
end
function G.set_weather(kind)
if kind~=nil and G.WEATHER[kind]==nil then return false end
G.rowKind=kind
if G.stormLend~=nil then return true end
if kind==N.kind then return true end
N=G.storm_new(kind)
return true
end
G.stormLend=nil
function G.lend_storm(who,on)
if on then
if G.stormLend~=nil then return false end
G.stormLend=who or true
if N.kind~="storm"then N=G.storm_new("storm")end
return true
end
if G.stormLend==nil or(who~=nil and G.stormLend~=who)then return false end
G.stormLend=nil
if N.kind~=G.rowKind then N=G.storm_new(G.rowKind)end
return true
end
local function ba()
local bF=G.storm_tick(N,O(),U())
if bF==nil then return end
if type(G.muffled)=="function"and G.muffled()==true then
bF=SOUND_GENERAL_VOLCANO_EXPLOSION
end
G.shake(SHAKE_ENV_EXPLOSION)
if OF.util.asks(OF.sounds,"play")then OF.sounds.play(bF)end
end
local function a4()
if N.kind==nil then return end
if not U()then return end
local who=gMarioStates[0]
if who==nil or who.marioObj==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_font(FONT_NORMAL)
local hidden=OF.util.menu_has_screen()or(OF.diagOpen==true)
if not hidden and type(G.roofed)=="function"then hidden=G.roofed()==true end
local bX=OF.util.rect
local width,height=djui_hud_get_screen_width(),djui_hud_get_screen_height()
if OF.util.asks(OF.skydome,"weather_standing")and OF.skydome.weather_standing()then
bX=function(x,y,w,h,r,g,b,a)
if w>=width and h>=height then OF.util.rect(x,y,w,h,r,g,b,a)end
end
end
G.rain_frame(N,width,height,a3,bj,bX,hidden)
end
local aV=3
local a5=3*30
local function bl(m)
if m==nil or m.pos==nil then return 40 end
local water=tonumber(m.waterLevel)
if water==nil then return 40 end
if tonumber(m.pos.y or 0)<water-130 then return 62 end
return 40
end
local function a2()
local bP={
[42]=function()
play_character_sound(gMarioStates[0],CHAR_SOUND_HERE_WE_GO)
end,
}
local hand=bl(gMarioStates[0])
if U()then
bP[hand]=function()
if OF.util.asks(OF.emotes,"wears_win_pose")and OF.emotes.wears_win_pose()then
return
end
G.peace_sign(a5-hand)
end
end
G.play_beats(bP)
end
G.TRAIL_STARS="stars"
G.TRAIL_SPARKLE="sparkle"
local aj=nil
local P=0
local function bw(kind)
if kind==G.TRAIL_SPARKLE then return PARTICLE_SPARKLES end
return PARTICLE_VERTICAL_STAR
end
function G.trail(kind,frames)
if not U()then return false end
local bit=bw(kind)
if type(bit)~="number"then return false end
frames=math.floor(tonumber(frames)or 60)
if frames<=0 then return false end
aj=bit
if frames>P then P=frames end
return true
end
function G.trail_left()return P end
function G.stop_trail()
aj=nil
P=0
end
function G.tick_trail(m)
if P<=0 then return end
if m==nil or(m.playerIndex or 0)~=0 then return end
P=P-1
if P<=0 then
aj=nil
return
end
if aj~=nil then
m.particleFlags=(m.particleFlags or 0)|aj
end
end
function G.win()
if OF.output_muted~=nil and OF.output_muted("start")then return false end
if not O()then return false end
local ca=OF.util.asks(OF.music,"fanfare")and OF.music.fanfare("win")
if not ca then OF.sounds.play(SOUND_MENU_STAR_SOUND)end
G.hit(SHAKE_LARGE_DAMAGE)
G.trail(G.TRAIL_SPARKLE,60)
a2()
return true
end
function G.team_win(colour)
if OF.output_muted~=nil and OF.output_muted("start")then return false end
if not O()then return false end
local cb=OF.util.asks(OF.music,"fanfare")and OF.music.fanfare("win")
if not cb then OF.sounds.play(SOUND_MENU_STAR_SOUND)end
G.hit(SHAKE_LARGE_DAMAGE)
G.trail(G.TRAIL_SPARKLE,60)
a2()
return true
end
function G.comeback(b7)
if not O()then return false end
OF.sounds.play(SOUND_GENERAL_STAR_APPEARS)
local sub=OF.lang.fill("From @ behind",tostring(math.floor(b7 or 0)))
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("COMEBACK"),sub,
{side="us",tone="good",quiet=true})
elseif OF.util.asks(OF.notify,"show")then
OF.notify.show("From @ behind - and you took it","good",
aV,tostring(math.floor(b7 or 0)))
end
return true
end
function G.shake(kind)
if OF.output_muted~=nil and OF.output_muted("start")then return false end
if not O()then return end
set_environmental_camera_shake(kind or SHAKE_ENV_EXPLOSION)
end
function G.hit(kind)
if not O()then return end
set_camera_shake_from_hit(kind or SHAKE_LARGE_DAMAGE)
end
function G.star_over(aW)
if not U()then return false end
if OF.util.asks(OF.spectate,"is_spectating")
and OF.spectate.is_spectating(aW)then
return false
end
local m=gMarioStates[aW]
if m==nil or m.marioObj==nil then return false end
if m.pos==nil then return false end
local star=spawn_non_sync_object(id_bhvCelebrationStar,E_MODEL_STAR,
m.pos.x,m.pos.y,m.pos.z,OF.util.spawn_setup(function(o)
o.parentObj=m.marioObj
local keep=ACTIVE_FLAG_INITIATED_TIME_STOP
if type(keep)=="number"then
o.activeFlags=(o.activeFlags or 0)|keep
end
end))
return star~=nil
end
local aL=nil
local X=0
function G.play_beats(b6)
aL=b6
X=0
return true
end
function G.beat_frame()
return aL~=nil and X or nil
end
function G.forget_beats()
aL=nil
X=0
end
local function bn()
if aL==nil then return end
X=X+1
local beat=aL[X]
if beat~=nil then OF.util.report(pcall(beat))end
for at in pairs(aL)do
if at>X then return end
end
G.forget_beats()
end
local ah=0
function G.peace_sign(frames)
ah=math.max(0,math.floor(tonumber(frames)or 0))
return ah
end
function G.peace_left()
return ah
end
hook_event(HOOK_MARIO_UPDATE,function(m)
G.tick_trail(m)
if ah<=0 then return end
if m==nil or m.playerIndex~=0 then return end
ah=ah-1
if m.marioBodyState~=nil then
m.marioBodyState.handState=MARIO_HAND_PEACE_SIGN
end
end)
local aN=50
local ak=nil
local aa=0
local function aR()
local function bit(name)
local value=_G[name]
if type(value)~="number"then return 0 end
return 1<<value
end
return bit("SOUND_BANK_MOVING")|bit("SOUND_BANK_GENERAL")
|bit("SOUND_BANK_ENV")|bit("SOUND_BANK_OBJ")
|bit("SOUND_BANK_AIR")|bit("SOUND_BANK_GENERAL2")
|bit("SOUND_BANK_OBJ2")
end
local function aC()
if OF.modifiers==nil then return 0 end
local bY=OF.modifiers.quietHeld
if type(bY)~="number"then return 0 end
return bY
end
function G.hush(frames)
frames=math.floor(tonumber(frames)or 0)
if frames<=0 then return false end
if OF.util.binding("sound_banks_disable")==nil then return false end
if ak==nil then
local bG=aR()&~aC()
if bG==0 then return false end
ak=bG
OF.util.optional("sound_banks_disable",nil,0,bG)
end
if frames>aa then aa=frames end
return true
end
function G.unhush()
aa=0
if ak==nil then return false end
OF.util.optional("sound_banks_enable",nil,0,ak&~aC())
ak=nil
return true
end
function G.hush_left()
return aa
end
function G.hush_held()
return ak
end
local function bx()
if aa<=0 then return end
aa=aa-1
if aa<=0 then G.unhush()end
end
local bk=50
local bS=5
local bH=50
local aE=false
local ab=0
local function bb(name,...)
local fn=_G[name]
if type(fn)~="function"then return false end
return(pcall(fn,...))
end
function G.duck(frames)
if not O()then return false end
frames=math.floor(tonumber(frames)or bk)
if frames<=0 then return false end
if not aE then
if not bb("seq_player_lower_volume",0,bS,40)then
return false
end
aE=true
end
if frames>ab then ab=frames end
return true
end
function G.unduck()
ab=0
if not aE then return false end
bb("seq_player_unlower_volume",0,bH)
aE=false
return true
end
function G.duck_left()
return ab
end
local function bz()
if ab<=0 then return end
ab=ab-1
if ab<=0 then G.unduck()end
end
local aO=42
local aF=false
local ad=0
local aS={}
local function bd()
local value=TIME_STOP_ENABLED
if type(value)~="number"then return nil end
return value
end
local function ag()
local value=ACTIVE_FLAG_INITIATED_TIME_STOP
if type(value)~="number"then return nil end
return value
end
local function ax()
local bit=ag()
if bit==nil then return 0 end
local count=0
for _,entry in ipairs(OF.util.connected_players())do
local m=gMarioStates[entry.localIndex]
local bZ=m~=nil and m.marioObj or nil
if bZ~=nil then
bZ.activeFlags=(bZ.activeFlags or 0)|bit
aS[entry.localIndex]=true
count=count+1
end
end
return count
end
function G.world_stop(frames)
if OF.output_muted~=nil and OF.output_muted("start")then return false end
if not U()then return false end
frames=math.floor(tonumber(frames)or aO)
if frames<=0 then return false end
local bit=bd()
if bit==nil then return false end
if OF.util.binding("set_time_stop_flags")==nil then return false end
if ag()==nil then return false end
if not aF then
local b_=OF.util.optional("get_time_stop_flags",0)
if type(b_)=="number"and(b_&bit)~=0 then return false end
if ax()==0 then return false end
OF.util.optional("set_time_stop_flags",nil,bit)
aF=true
end
if frames>ad then ad=frames end
return true
end
function G.world_go()
ad=0
if not aF then return false end
local bit=bd()
if bit~=nil then OF.util.optional("clear_time_stop_flags",nil,bit)end
local keep=ag()
if keep~=nil then
for bo in pairs(aS)do
local m=gMarioStates[bo]
local b0=m~=nil and m.marioObj or nil
if b0~=nil then
b0.activeFlags=(b0.activeFlags or 0)&~keep
end
end
end
aS={}
aF=false
return true
end
function G.stop_left()
return ad
end
local function bA()
if ad<=0 then return end
ax()
if type(SHAKE_ATTACK)=="number"then G.hit(SHAKE_ATTACK)end
ad=ad-1
if ad<=0 then G.world_go()end
end
function G.stand_down()
if G.release_winner_shot~=nil then G.release_winner_shot()end
G.unhush()
G.unduck()
G.world_go()
G.forget_beats()
G.peace_sign(0)
G.stop_trail()
a9()
G.clear()
return true
end
local bI=15
function G.my_placing()
if not OF.util.asks(OF.gamemodes,"podium")then return nil end
local mode=OF.gamemodes.current()
local board
if mode~=nil and mode.resultsBy=="survival"then
board=OF.gamemodes.survival_board()
else
board=OF.gamemodes.podium()
end
if board==nil or#board<2 then return nil end
local places=OF.util.asks(OF.gamemodes,"board_places")and OF.gamemodes.board_places(board)or{}
for place,row in ipairs(board)do
if row.localIndex==0 then return places[place]or place,#board end
end
return nil
end
local al=0
function G.behind_by()
return al
end
local bf=3
local a_=3
local function bJ()
local row=gPlayerSyncTable[0]
return OF.util.row_score(row)
end
function G.comeback_won()
if not OF.util.asks(OF.gamemodes,"i_won")then return false end
if not OF.gamemodes.i_won()then return false end
if al<bf then return false end
if al*a_<bJ()then return false end
return true
end
function G.beat_two()
if G.comeback_won()then
G.comeback(G.behind_by())
end
return true
end
local am=nil
local T=0
local function bg()
if not OF.util.asks(OF.gamemodes,"state")then return end
local state=OF.gamemodes.state()
if state~=am then
local was=am
am=state
if state==OF.gamemodes.COUNTDOWN or state==OF.gamemodes.ACTIVE then
al=0
end
if state==OF.gamemodes.MOMENT and was~=nil
and(not OF.util.asks(OF.gamemodes,"hears_round")
or OF.gamemodes.hears_round())then
G.hush(aN)
G.duck(aN)
G.world_stop(aO)
T=bI
else
T=0
G.world_go()
end
end
if T>0 then
T=T-1
if T<=0 then OF.util.report(pcall(G.beat_two))end
end
end
local ay=420
local bp=0x0600
local bB=110
local bC=0x60
local ai=0.25
local J={seat=nil,yaw=0,held=false,waited=0,
px=0,py=0,pz=0,fx=0,fy=0,fz=0}
local bh={pos={},focus={},curPos={},curFocus={},
goalPos={},goalFocus={}}
local az=nil
G.SHOT_DIST=ay
function G.winner_shot()
if not J.held then return nil end
return J.seat
end
local function a0(s)
for key,into in pairs(bh)do
local from=s[key]
if from~=nil then into.x,into.y,into.z=from.x,from.y,from.z
else into.x=nil end
end
az=s.yaw
end
local function av()
if not J.held then
J.seat=nil
return false
end
J.held=false
J.seat=nil
local s=gLakituState
if s==nil then return true end
for key,from in pairs(bh)do
local into=s[key]
if into~=nil and from.x~=nil then
into.x,into.y,into.z=from.x,from.y,from.z
end
end
if az~=nil then s.yaw=az end
OF.util.optional("skip_camera_interpolation",nil)
return true
end
G.release_winner_shot=av
local function aT()
if OF.util.asks(OF.replay,"playing")and OF.replay.playing()~=nil then
return true
end
if OF.util.asks(OF.replay,"holds_camera")and OF.replay.holds_camera()then
return true
end
if OF.util.asks(OF.spectate,"driving")and OF.spectate.driving()then
return true
end
if OF.util.asks(OF.camera,"driving")and OF.camera.driving()then
return true
end
if OF.util.asks(OF.director,"playing")and OF.director.playing()then
return true
end
return false
end
local function bD()
local aA=nil
local modes=OF.gamemodes
local mode=modes~=nil and OF.util.asks(modes,"current")and modes.current()or nil
if mode~=nil and type(mode.replayDecider)=="function"then
local ok,bE=pcall(mode.replayDecider)
if ok and type(bE)=="number"then aA=bE end
end
if aA==nil and modes~=nil and OF.util.asks(modes,"winners")then
aA=modes.winners()[1]
end
if aA==nil and OF.util.asks(OF.replay,"last_scorer")then
aA=OF.replay.last_scorer()
end
if type(aA)~="number"then return nil end
local np,me=gNetworkPlayers[aA],gNetworkPlayers[0]
local m=gMarioStates[aA]
if np==nil or me==nil or m==nil or m.pos==nil then return nil end
if not np.connected then return nil end
if np.currLevelNum~=me.currLevelNum or np.currAreaIndex~=me.currAreaIndex then
return nil
end
if OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(aA)then
return nil
end
return aA
end
function G.shot_sees_round()
return OF.groups.sees_round(0)
end
local function aX()
local modes=OF.gamemodes
if modes==nil or not OF.util.asks(modes,"state")then return end
if modes.state()~=modes.MOMENT or not O()then
J.waited=0
av()
return
end
J.waited=J.waited+1
if J.waited<2 then return end
if aT()then
J.held=false
J.seat=nil
return
end
if not J.held and J.waited>2 then return end
if not J.held and not G.shot_sees_round()then return end
local s=gLakituState
if s==nil then return end
local bK=J.seat or bD()
if bK==nil then return end
local m=gMarioStates[bK]
if m==nil or m.pos==nil then av()return end
local cut=false
if not J.held then
a0(s)
J.held=true
J.seat=bK
J.yaw=((m.faceAngle~=nil and m.faceAngle.y or 0)+0x8000)%0x10000
cut=true
else
J.yaw=(J.yaw+bC)%0x10000
end
local fx,fy,fz=m.pos.x,m.pos.y+bB,m.pos.z
local p=bp*math.pi/32768
local w=J.yaw*math.pi/32768
local px=fx+ay*math.cos(p)*math.sin(w)
local py=fy+ay*math.sin(p)
local pz=fz+ay*math.cos(p)*math.cos(w)
if OF.util.asks(OF.replay,"clear_view")then
px,py,pz=OF.replay.clear_view(fx,fy,fz,px,py,pz)
end
if cut then
J.px,J.py,J.pz,J.fx,J.fy,J.fz=px,py,pz,fx,fy,fz
else
J.px=J.px+(px-J.px)*ai
J.py=J.py+(py-J.py)*ai
J.pz=J.pz+(pz-J.pz)*ai
J.fx=J.fx+(fx-J.fx)*ai
J.fy=J.fy+(fy-J.fy)*ai
J.fz=J.fz+(fz-J.fz)*ai
end
for _,key in ipairs({"pos","curPos","goalPos"})do
local v=s[key]
if v~=nil then v.x,v.y,v.z=J.px,J.py,J.pz end
end
for _,key in ipairs({"focus","curFocus","goalFocus"})do
local v=s[key]
if v~=nil then v.x,v.y,v.z=J.fx,J.fy,J.fz end
end
s.posHSpeed,s.posVSpeed=0,0
s.focHSpeed,s.focVSpeed=0,0
s.yaw=math.floor(math.atan(J.px-J.fx,J.pz-J.fz)
*32768/math.pi)%0x10000
if cut then OF.util.optional("skip_camera_interpolation",nil)end
end
G.shot_frame=aX
function G.clear()
G.particles={}
N.drops={}
end
local aY=999
local a6=120
local aB,aP=36,220
local ae,R={},{}
local function aZ()return OF.util.optional("get_global_timer",0)or 0 end
function G.number_free_at(x,z,now)
local free=now
for k=#ae,1,-1 do
local n=ae[k]
if now-n.at>aB or now<n.at-600 then
table.remove(ae,k)
else
local dx,dz=n.x-x,n.z-z
if dx*dx+dz*dz<aP*aP and n.at+aB>free then
free=n.at+aB
end
end
end
return free
end
function G.number_tick()
if#R==0 then return end
local now=aZ()
for k=1,#R do
local d=R[k]
if d~=nil and now>=d.at then
table.remove(R,k)
G.number(d.amount,d.x,d.y,d.z,true)
return
end
end
end
function G.number(aw,x,y,z,bQ)
if not O()then return false end
aw=math.floor(tonumber(aw)or 0)
if aw<1 then return false end
if aw>aY then aw=aY end
if spawn_non_sync_object==nil then return false end
local now=aZ()
local free=bQ and now or G.number_free_at(x,z,now)
if free>now then
if#R<8 then R[#R+1]={amount=aw,x=x,y=y,z=z,at=free}end
ae[#ae+1]={x=x,z=z,at=free}
return true
end
if not bQ then ae[#ae+1]={x=x,z=z,at=now}end
local made=spawn_non_sync_object(id_bhvOrangeNumber,E_MODEL_NUMBER,
x,y,z,OF.util.spawn_setup(function(cd)
cd.oBehParams2ndByte=aw
end))
return made~=nil
end
function G.puff(x,y,z)
if not O()then return false end
if spawn_non_sync_object==nil then return false end
local made=spawn_non_sync_object(id_bhvStarKeyCollectionPuffSpawner,
E_MODEL_NONE,x,y,z,nil)
if made~=nil and OF.util.asks(OF.replay,"note_effect")then
OF.replay.note_effect(id_bhvStarKeyCollectionPuffSpawner,E_MODEL_NONE,x,y,z)
end
return made~=nil
end
function G.puff_over(bq)
local m=gMarioStates[bq]
if m==nil or m.pos==nil then return false end
return G.puff(m.pos.x,m.pos.y+60,m.pos.z)
end
function G.number_over(br,b1)
local m=gMarioStates[br]
if m==nil or m.pos==nil then return false end
return G.number(b1,m.pos.x,m.pos.y+a6,m.pos.z)
end
local ap={}
local ao=0
local aG={}
OF.util=OF.util or{}
OF.util.seatForgetters=OF.util.seatForgetters or{}
OF.util.seatForgetters["celebrate scores"]=function(li)
ap[li],aG[li]=nil,nil
end
function G.last_score(cf)return ap[cf]end
function G.forget_scores()
ap={}
aG={}
ao=0
end
function G.presentation_rows(panel)
local rows={}
if panel==nil or panel.row==nil or panel.with_help==nil then
return rows
end
local levels=G.levels()
local at=1
for index,level in ipairs(levels)do
if level.key==aU then at=index end
end
local now=levels[at]
local bT=levels[at%#levels+1].key
local built=panel.row(OF.lang.t("How a win looks"),255,255,255,
function()OF.util.report(G.set_presentation(bT))end)
if panel.with_right~=nil then built=panel.with_right(built,now.key)end
table.insert(rows,panel.with_help(built,now.blurb.." - "..now.help))
return rows
end
local function a1()
local mode=OF.gamemodes.current()
return mode==nil or not(mode.scoreIsTime or mode.scorePops==false)
end
local function aH(index)
if index==0 then return true end
local ce=OF.groups
return ce==nil or type(ce.same)~="function"or not ce.has_list(ce.MODE)or ce.same(index,0)
end
function G.watch_scores()
if not(OF.util.asks(OF.gamemodes,"is_running")and OF.gamemodes.is_running())
or(OF.util.asks(OF.groups,"round_here")and not OF.groups.round_here())then
G.forget_scores()
return
end
local wanted=a1()
local mine,a7=0,0
for _,entry in ipairs(OF.util.connected_players())do
local row=gPlayerSyncTable[entry.localIndex]
local score=OF.util.row_score(row)
if entry.localIndex==0 then mine=score end
if score>a7 then a7=score end
end
if a7-mine>al then al=a7-mine end
for _,entry in ipairs(OF.util.connected_players())do
local index=entry.localIndex
local row=gPlayerSyncTable[index]
local score=OF.util.row_score_or_nil(row)
if score~=nil then
local before=ap[index]
if wanted and before~=nil and score>before and aH(index)then
G.number_over(index,score-before)
if index==0 then
if OF.util.asks(OF.sounds,"ladder")then
OF.sounds.ladder(ao+1)
end
ao=ao+1
end
end
ap[index]=score
end
local role=row~=nil and row.ofRole or nil
if role~=nil and role~=""then
local was=aG[index]
local mode=OF.gamemodes.current~=nil and OF.gamemodes.current()or nil
if was~=nil and was~=""and was~=role and not(mode~=nil and mode.outStaysSolid==true)
and aH(index)then
G.puff_over(index)
end
aG[index]=role
end
end
end
local function aM()
a4()
end
hook_event(HOOK_ON_HUD_RENDER,aM,{group="any"})
hook_event(HOOK_UPDATE,function()
G.number_tick()
G.watch_scores()
bn()
bg()
aX()
bx()
bz()
ba()
bA()
end)
hook_event(HOOK_ON_LEVEL_INIT,function()
G.forget_scores()
G.unhush()
G.unduck()
G.world_go()
end)
