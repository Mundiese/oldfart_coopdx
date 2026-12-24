local ad=OF.bind("is_game_paused",false)
OF=OF or{}
OF.pause=OF.pause or{}
local G=OF.pause
G.MOD_NAME="Oldfart's Mod Menu"
G.ALPHA_STEP=25
G.ALPHA_TOP=250
G.COURSES=15
G.STICK=60
G.COIN_STAR_BIT=7
G.SECRET_STARS={
{course=19,name="The Princess's Secret Slide",stars=2},
{course=16,name="Bowser in the Dark World",stars=1},
{course=20,name="Cavern of the Metal Cap",stars=1},
{course=21,name="Tower of the Wing Cap",stars=1},
{course=22,name="Vanish Cap under the Moat",stars=1},
{course=17,name="Bowser in the Fire Sea",stars=1},
{course=24,name="The Secret Aquarium",stars=1},
{course=23,name="Wing Mario over the Rainbow",stars=1},
{course=18,name="Bowser in the Sky",stars=1},
{course=0,name="Toad and MIPS",stars=5},
}
local function venues()return OF.venues end
local function aq()
return OF.groups.plays(0)==true
end
function G.venue_here()
local v=venues()
if v==nil or type(v.built)~="string"then return nil end
return v.built
end
function G.worlds()
local v=venues()
local out={}
if v==nil or type(v.LAYOUTS)~="table"or not OF.util.asks(v,"select_number")then
return out
end
for key,layout in pairs(v.LAYOUTS)do
if type(layout.stars)=="table"and#layout.stars>0 then
local n=v.select_number(key)
if n>0 then out[#out+1]={key=key,number=n}end
end
end
if OF.util.asks(OF.bonusstars,"venue_courses")then
for _,row in ipairs(OF.bonusstars.venue_courses())do out[#out+1]=row end
end
table.sort(out,function(a,b)
if a.number~=b.number then return a.number<b.number end
return a.key<b.key
end)
return out
end
local function T()
local cp=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
return cp~=nil and(cp.currCourseNum or 0)or 0
end
function G.screen_for(course,bk,round)
if round then return"mode"end
if bk~=nil then return"course"end
if type(course)=="number"and course>=1 and course<=24 then return"course"end
return"hub"
end
local function aI()
return(OF.util.optional("get_current_save_file_num",1)or 1)-1
end
local function aN(course)
local rs=OF.runsave
if rs~=nil and type(rs.active)=="function"and rs.active()then
return rs.star_bits(course-1)
end
return OF.util.optional("save_file_get_star_flags",0,aI(),course-1)or 0
end
local function bit(flags,n)
return math.floor((tonumber(flags)or 0)/(2^(n-1)))%2==1
end
function G.course_entry(course)
local flags=aN(course)
local stars={}
for i=1,6 do stars[i]=bit(flags,i)end
local bG=OF.bonusstars
local b7=OF.runsave
local bl=b7~=nil and type(b7.active)=="function"and b7.active()
if not bl and bG~=nil and type(bG.level_of_course)=="function"then
local lk=bG.vanilla_key(bG.level_of_course(course)or 0)
for n=1,bG.count(lk)do stars[6+n]=bG.taken(lk,n)end
end
return{
kind="course",number=course,name=OF.util.course_name(course),
stars=stars,coinStar=bit(flags,G.COIN_STAR_BIT),
coins=OF.util.optional("save_file_get_course_coin_score",0,aI(),course-1)or 0,
}
end
function G.secret_entry(aO)
local flags=aN(aO.course)
local stars={}
for i=1,aO.stars do stars[i]=bit(flags,i)end
return{kind="secret",name=aO.name,stars=stars}
end
function G.world_entry(world)
local v=venues()
local layout=v.LAYOUTS[world.key]
local stars={}
local own=type(layout.stars)=="table"and#layout.stars or 0
for i=1,own do stars[i]=v.bonus_taken(world.key,i)==true end
local bs=OF.bonusstars
if bs~=nil and type(bs.count)=="function"then
for n=1,math.min(bs.count(world.key),(bs.MOST or 12)-own)do stars[own+n]=bs.taken(world.key,n)end
end
local av=nil
if OF.util.asks(v,"coin_star")and v.coin_star(world.key)then
av=v.bonus_taken(world.key,v.COIN_STAR_ID)==true
elseif bs~=nil and type(bs.hundred)=="function"and bs.hundred(world.key)~=nil then
av=bs.taken(world.key,bs.HUNDRED)==true
end
local place=OF.util.asks(v,"place_of")and v.place_of(world.key)or nil
return{
kind="world",key=world.key,number=world.number,
name=place~=nil and place.name or world.key,
stars=stars,coinStar=av,
coins=OF.util.asks(v,"coin_best")and v.coin_best(world.key)or 0,
}
end
local function aP(entry)
local n=0
for _,on in ipairs(entry.stars)do if on then n=n+1 end end
if entry.coinStar==true then n=n+1 end
return n,#entry.stars+(entry.coinStar~=nil and 1 or 0)
end
G.taken_in=aP
function G.overview()
local rows={}
local function part(title,a0)
local got,most=0,0
for _,e in ipairs(a0)do
local g,m=aP(e)
got,most=got+g,most+m
end
rows[#rows+1]={kind="head",name=title,got=got,most=most}
for _,e in ipairs(a0)do rows[#rows+1]=e end
end
local courses={}
for course=1,G.COURSES do courses[#courses+1]=G.course_entry(course)end
for _,world in ipairs(G.worlds())do courses[#courses+1]=G.world_entry(world)end
part("Courses",courses)
local aC={}
for _,bK in ipairs(G.SECRET_STARS)do aC[#aC+1]=G.secret_entry(bK)end
part("Castle secret stars",aC)
return rows
end
function G.tracker()
local v=venues()
local key=G.venue_here()
if key~=nil and v~=nil and type(v.LAYOUTS)=="table"and v.LAYOUTS[key]~=nil then
local layout=v.LAYOUTS[key]
local place=OF.util.asks(v,"place_of")and v.place_of(key)or nil
local entry={kind="world",key=key,number=OF.util.asks(v,"select_number")
and v.select_number(key)or 0,stars={},coins=0,
name=place~=nil and place.name or key}
local bW=OF.bonusstars
local ba=(bW~=nil and type(bW.count)=="function")and bW.count(key)or 0
if(type(layout.stars)=="table"and#layout.stars>0)or ba>0 then
entry=G.world_entry({key=key,number=entry.number})
end
entry.act=G.picked[key]
entry.names={}
local own=type(layout.stars)=="table"and#layout.stars or 0
for i=1,#entry.stars do
if i>own and ba>0 then
entry.names[i]=bW.name(key,i-own)
else
entry.names[i]=OF.util.asks(v,"star_name")and v.star_name(key,i)or("Star "..i)
end
end
entry.coinsNow=gMarioStates~=nil and gMarioStates[0]~=nil and gMarioStates[0].numCoins or 0
return entry
end
local course=T()
if course<1 then return nil end
local entry
if course<=G.COURSES then
entry=G.course_entry(course)
entry.names={}
for i=1,6 do
local brief=OF.roundbrief
local name=brief~=nil and brief.star_name~=nil and brief.star_name(course,i)
or OF.util.optional("get_star_name",nil,course,i)
entry.names[i]=name or("Star "..i)
end
local b8=OF.bonusstars
for i=7,#entry.stars do
entry.names[i]=b8.name(b8.vanilla_key(b8.level_of_course(course)or 0),i-6)
end
local cq=gNetworkPlayers[0]
entry.act=cq~=nil and cq.currActNum or nil
local chosen=OF.util.asks(OF.roundbrief,"chosen_star")and OF.roundbrief.chosen_star()or nil
if chosen~=nil then entry.act=chosen end
else
for _,bb in ipairs(G.SECRET_STARS)do
if bb.course==course then entry=G.secret_entry(bb)end
end
if entry==nil then return nil end
entry.number=course
entry.names={}
end
entry.coinsNow=gMarioStates~=nil and gMarioStates[0]~=nil and gMarioStates[0].numCoins or 0
return entry
end
local function ai(m)
if gLevelValues~=nil and OF.util.flag(gLevelValues.pauseExitAnywhere)==1 then
return true
end
local b9=ACT_FLAG_PAUSE_EXIT or(1<<27)
return m~=nil and OF.util.has_flag(m.action or 0,b9)
end
G.exit_offered=ai
function G.exit_refused()
if OF.util.asks(OF.gamemodes,"may_leave_level")and not OF.gamemodes.may_leave_level()then
return true
end
if OF.util.asks(OF.gamemodes,"whole_exit_lock")and OF.gamemodes.whole_exit_lock()~=nil then
return true
end
if type(OF.gm_hideseek_exit_locked)=="function"and OF.gm_hideseek_exit_locked()then
return true
end
return false
end
G.REASON={
round="Locked during the round",
waiting="Locked while you wait",
seeker="A seeker is in your level",
run="Locked during the run",
start="Wait for the start",
still="Stand still first",
opponent="An opponent is in your level",
hunter="Hunters cannot leave",
runner="Wait 60 s after entering the level",
}
function G.exit_rule(aa)
local bL=G.REASON
local course={act="exit",label="Exit course"}
local castle={act="castle",label="Exit to castle"}
local phase=aa.phase or"free"
if phase=="free"then
if not aa.inCourse then course.hidden,castle.hidden=true,true end
elseif phase=="waiting"then
if not aa.whole and aa.held then
course.act="spawn"
castle.reason=bL.waiting
end
elseif phase=="live"then
if aa.whole then
if aa.seeker then course.reason,castle.reason=bL.seeker,bL.seeker
elseif aa.lock~=nil and bL[aa.lock]~=nil then course.reason,castle.reason=bL[aa.lock],bL[aa.lock]end
elseif aa.held then
course.reason,castle.reason=bL.round,bL.round
end
elseif phase=="run"then
if not aa.whole and aa.runner then
course.act,course.label="start","Back to the start"
if aa.countdown then course.reason=bL.start end
castle.reason=bL.run
end
end
for _,row in ipairs({course,castle})do
if row.reason==nil and not row.hidden and(row.act=="exit"or row.act=="castle")and not aa.standing then
row.reason=bL.still
end
end
return course,castle
end
function G.context(m)
local O={standing=ai(m)}
local modes=OF.gamemodes
if G.screen~=nil and G.screen~="mode"then
O.phase="free"
O.inCourse=G.venue_here()~=nil or T()>=1
return O
end
local mode=(OF.util.asks(modes,"is_open")and modes.is_open()==true
and OF.util.asks(modes,"current"))and modes.current()or nil
if mode~=nil then
O.phase=modes.is_waiting()and"waiting"or"live"
O.whole=mode.wholeGame==true
O.held=OF.util.asks(modes,"may_leave_level")and modes.may_leave_level()==false
O.seeker=type(OF.gm_hideseek_exit_locked)=="function"and OF.gm_hideseek_exit_locked()==true
O.lock=OF.util.asks(modes,"whole_exit_lock")and modes.whole_exit_lock()or nil
return O
end
local run=OF.speedrun
if OF.util.asks(run,"is_running")and run.is_running()==true then
O.phase="run"
O.whole=run.from_the_beginning()==true
O.countdown=run.state()==run.COUNTDOWN
O.runner=OF.util.can_play(0)and not run.finished
and(O.countdown or run.retries_on_death()==true)
return O
end
O.phase="free"
O.inCourse=G.venue_here()~=nil or T()>=1
return O
end
function G.sub_options(sub)
local rows={}
local list=nil
if sub=="sound"and OF.util.asks(OF.soundset,"pause_rows")then
list=OF.soundset.pause_rows()
elseif sub=="controls"and OF.util.asks(OF.input,"pause_rows")then
list=OF.input.pause_rows()
elseif sub~=nil and string.sub(sub,1,6)=="camera"and OF.util.asks(OF.camset,"pause_rows")then
list=OF.camset.pause_rows(string.match(sub,"^camera:(%a+)$"))
end
for _,row in ipairs(list or{})do
if row.act=="sub"then
rows[#rows+1]={name=row.name,act="sub",sub=row.sub}
elseif type(row.step)=="function"then
rows[#rows+1]={name=row.name,act="setting",kind="choice",
options=row.options,index=row.index,step=row.step,reason=row.reason}
end
end
rows[#rows+1]={name="Back",act="back"}
return rows
end
function G.sub_note(sub)
sub=sub or G.sub
if sub=="camera"or sub=="camera:third"then
if OF.util.asks(OF.camset,"free_note")then return OF.camset.free_note()end
end
return nil
end
function G.sub_up(sub)
if sub~=nil and string.match(sub,"^camera:")then return"camera"end
return nil
end
G.sub=nil
function G.options(m)
if G.sub~=nil then return G.sub_options(G.sub)end
local course,castle=G.exit_rule(G.context(m))
local rows={{name="Continue",act="continue"}}
for _,row in ipairs({course,castle})do
if not row.hidden then
rows[#rows+1]={name=row.label,act=row.act,reason=row.reason}
end
end
rows[#rows+1]={name="Camera angle",act="camera",kind="choice",
options={"Lakitu - Mario","Lakitu - Stop"}}
if OF.util.asks(OF.camset,"pause_rows")then
rows[#rows+1]={name="Camera settings...",act="sub",sub="camera"}
end
if OF.util.asks(OF.soundset,"pause_rows")then
rows[#rows+1]={name="Sound settings...",act="sub",sub="sound"}
end
if OF.util.asks(OF.input,"pause_rows")then
rows[#rows+1]={name="Controls...",act="sub",sub="controls"}
end
local modes=OF.gamemodes
local bM=OF.util.asks(modes,"current")and modes.current()or nil
if bM~=nil and type(bM.pauseRows)=="function"then
local ca,bz=pcall(bM.pauseRows)
if ca and type(bz)=="table"then
for _,row in ipairs(bz)do
if type(row)=="table"and type(row.name)=="string"and row.kind=="choice"
and type(row.step)=="function"and type(row.options)=="table"then
rows[#rows+1]={name=row.name,act="setting",kind="choice",
options=row.options,index=row.index,step=row.step}
elseif type(row)=="table"and type(row.name)=="string"
and type(row.run)=="function"then
rows[#rows+1]={name=row.name,act="mode",run=row.run,
reason=row.reason}
end
end
end
end
local cn=OF.groups
if cn~=nil and type(cn.mine)=="function"and cn.mine()~=cn.FREE then
rows[#rows+1]={name=cn.mine()==cn.RUN and"Leave the run"or"Leave the round",act="leave"}
end
rows[#rows+1]={name="What is different",act="diff"}
return rows
end
G.viewWanted=nil
function G.apply_view()
if G.viewWanted==nil or aq()then return false end
if OF.util.binding("set_first_person_enabled")==nil then return false end
if OF.util.asks(OF.venues,"selecting")then return false end
if OF.util.asks(OF.modifiers,"level")and OF.modifiers.level("view")>0 then return false end
local fp=gFirstPersonCamera
if fp~=nil and(fp.enabled==true)~=G.viewWanted then
OF.util.optional("set_first_person_enabled",nil,G.viewWanted)
return true
end
return false
end
function G.diff_rows()
local rows={}
local list=OF.util.asks(OF.fresh,"differences")and OF.fresh.differences(true)or{}
local group=nil
for _,d in ipairs(list)do
if d.group~=group then
group=d.group
rows[#rows+1]={kind="head",name=group}
end
rows[#rows+1]={kind="diff",name=d.name,now=d.now,rest=d.rest}
end
if#rows==0 then
rows[1]={kind="note",name="Nothing in this lobby is different from a fresh one."}
end
return rows
end
G.screen=nil
G.alpha=0
G.line=1
G.camera=1
G.age=0
G.picked={}
G.scrollY=0
G.scrollShown=0
G.rows_now=nil
G.rightStick=nil
G.tracking=false
G.diffing=false
G.diff_now=nil
local function bd()
local v=venues()
local s=v~=nil and v.selecting or nil
if s~=nil and type(s.key)=="string"and type(s.cursor)=="number"then
G.picked[s.key]=s.cursor
end
end
local function sound(id)
if id~=nil then OF.util.optional("play_sound",nil,id,gGlobalSoundSource)end
end
local function ae(on)
OF.util.optional("set_pause_menu_hidden",nil,on)
end
local function ag(bf)
return bf=="hub"or bf=="course"
end
function G.holds_hud()
return ag(G.screen)
end
local function az()
if OF.util.asks(OF.modifiers,"settle_hud")then OF.modifiers.settle_hud()end
end
local function aK()
local cb=ag(G.screen)
if G.screen~=nil then ae(false)end
G.screen,G.rows_now,G.rightStick=nil,nil,nil
G.sub=nil
G.tracking=false
G.diffing,G.diff_now=false,nil
G.engineMenuHeld=false
if cb then az()end
end
local am,P=0,0
function G.mode_scroll(bA,index,low,high,bX)
local dir=0
if bA>G.STICK then dir=-1 elseif bA<-G.STICK then dir=1 end
if dir==0 then
am,P=0,0
return index
end
local input=OF.input or{}
if dir~=am then
am,P=dir,input.REPEAT_DELAY or 17
else
P=P-1
if P>0 then return index end
P=input.REPEAT_INTERVAL or 5
end
local moved=math.max(low,math.min(high,index+dir))
if moved~=index and not bX then sound(SOUND_MENU_CHANGE_SELECT)end
return moved
end
local function R()
sound(SOUND_MENU_PAUSE_2)
aK()
OF.util.optional("game_unpause",nil)
G.closedAt=OF.util.optional("get_global_timer",0)or 0
end
function G.round_gone()
aK()
if OF.util.optional("is_game_paused",false)==true then
OF.util.optional("game_unpause",nil)
end
end
function G.to_spawn()
local m=gMarioStates~=nil and gMarioStates[0]or nil
local v=venues()
local key=G.venue_here()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if key~=nil and OF.util.asks(v,"arrival_spot")and OF.util.asks(OF.doorways,"put_at")then
local aD=v.arrival_spot(key,np~=nil and np.globalIndex or 0)
if aD~=nil and m~=nil and OF.doorways.put_at(m,aD.x,aD.y,aD.z)==true then
if m.faceAngle~=nil and type(aD.yaw)=="number"then m.faceAngle.y=aD.yaw end
if OF.util.asks(OF.util,"camera_behind_soon")then OF.util.camera_behind_soon()end
return"spot"
end
end
local place=OF.util.asks(OF.gamemodes,"round_place")and OF.gamemodes.round_place()or nil
if place==nil and np~=nil then
place={level=np.currLevelNum,area=np.currAreaIndex,act=np.currActNum}
end
if place~=nil and OF.util.asks(OF.net,"warp_local")then
OF.net.warp_local(place.level,place.area or 1,place.act or 1,nil,
"Could not take you back to the start.")
return"warp"
end
return nil
end
local function aX(m)
local back=G.entry
local free=G.context(m).phase=="free"
if free and G.venue_here()~=nil and back~=nil and OF.util.asks(OF.net,"teleport_to_position")then
if WARP_TRANSITION_FADE_INTO_CIRCLE~=nil then
OF.util.optional("play_transition",nil,WARP_TRANSITION_FADE_INTO_CIRCLE,0x14,0,0,0)
end
OF.net.teleport_to_position({level=back.level,area=back.area,act=back.act,
x=back.x,y=back.y,z=back.z,angle=back.angle})
elseif WARP_OP_EXIT~=nil then
OF.groups.trigger_warp(m,WARP_OP_EXIT)
end
end
local function aY()
local lv=gLevelValues
if lv~=nil and WARP_ARG_EXIT_COURSE~=nil then
OF.groups.exit_to_castle(lv.exitCastleLevel,lv.exitCastleArea,
lv.exitCastleWarpNode,WARP_ARG_EXIT_COURSE)
OF.util.optional("fade_into_special_warp",nil,0,0)
end
end
function G.choose(m)
local row=G.options(m)[G.line]
if row==nil then return end
if row.reason~=nil then
sound(SOUND_MENU_CAMERA_BUZZ)
return"refused"
end
local N=row.act
if N=="sub"then
G.sub,G.line=row.sub,1
sound(SOUND_MENU_CHANGE_SELECT)
return N
end
if N=="back"then
local was=G.sub
G.sub=G.sub_up(was)
G.line=1
sound(SOUND_MENU_CHANGE_SELECT)
return N
end
if N=="diff"then
G.diffing,G.diff_now=true,G.diff_rows()
G.scrollY,G.scrollShown=0,0
sound(SOUND_MENU_CHANGE_SELECT)
return N
end
if N=="mode"then
R()
pcall(row.run)
return N
end
if N=="leave"then
R()
if OF.util.asks(OF.groups,"leave_me")then OF.groups.leave_me("leave")end
return N
end
if N=="setting"then
if type(row.step)=="function"then pcall(row.step,1)end
sound(SOUND_MENU_CHANGE_SELECT)
return N
end
if N=="camera"then
G.camera=G.camera==1 and 2 or 1
OF.util.optional("cam_select_alt_mode",nil,G.camera)
sound(SOUND_MENU_CHANGE_SELECT)
return N
end
if(N=="exit"or N=="castle")and G.exit_refused()then
sound(SOUND_MENU_CAMERA_BUZZ)
return"refused"
end
R()
if N=="exit"then
aX(m)
elseif N=="castle"then
aY()
elseif N=="spawn"then
G.to_spawn()
elseif N=="start"and OF.util.asks(OF.speedrun,"back_to_start")then
OF.speedrun.back_to_start()
end
return N
end
G.entry=nil
function G.note_entry()
if G.venue_here()~=nil or aq()then return end
local m=gMarioStates~=nil and gMarioStates[0]or nil
local bN=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if m==nil or bN==nil or m.pos==nil or m.floor==nil then return end
if bN.currAreaSyncValid==false then return end
if m.pos.y>(m.floorHeight or-1e9)+1 then return end
local at=G.entry
if at==nil then at={};G.entry=at end
at.level,at.area,at.act=bN.currLevelNum,bN.currAreaIndex,bN.currActNum
at.x,at.y,at.z=m.pos.x,m.pos.y,m.pos.z
at.angle=m.faceAngle~=nil and m.faceAngle.y or 0
end
G.BOX={row=34,head=44,note=34,pad=12,stick=24,speed=16,wheelRows=3}
function G.overview_layout(rows)
local B,y,out=G.BOX,0,{}
for i,row in ipairs(rows)do
local h=row.kind=="head"and B.head or(row.kind=="note"and B.note or B.row)
out[i]={top=y,h=h}
y=y+h
end
return out,y
end
local function aZ()
local bB=G.layout
if bB==nil or bB.box==nil then return 0 end
return math.max(0,(bB.box.content or 0)-(bB.box.view or 0))
end
function G.scroll_box(ry,aL)
local B=G.BOX
local y=G.scrollY
ry=tonumber(ry)or 0
if math.abs(ry)>B.stick then
local cc=(math.abs(ry)-B.stick)/(128-B.stick)
y=y-(ry>0 and 1 or-1)*math.max(2,B.speed*math.min(1,cc)*1.4)
end
aL=tonumber(aL)or 0
if aL~=0 then y=y-aL*B.row*B.wheelRows end
G.scrollY=math.max(0,math.min(aZ(),y))
return G.scrollY
end
function G.hold_camera(m)
if m==nil or m.playerIndex~=0 or m.controller==nil then return end
if G.screen~="hub"and G.screen~="mode"and not G.tracking
and not G.diffing then return end
G.rightStick=m.controller.extStickY or 0
if OF.util.asks(OF.input,"claim_camera")then
OF.input.claim_camera(m)
else
m.controller.extStickX,m.controller.extStickY=0,0
end
end
local function J(c,button)
return button~=nil and OF.util.has_flag(c.buttonPressed or 0,button)
end
G.ENGINE_MENU_KEYS=(A_BUTTON or 0x8000)|(B_BUTTON or 0x4000)|(START_BUTTON or 0x1000)
|(R_TRIG or 0x0010)
function G.engine_menu_settling(c)
if not G.engineMenuHeld then return false end
local cd=(c.buttonDown or 0)&G.ENGINE_MENU_KEYS
local bY=math.floor(tonumber(OF.util.optional("djui_hud_get_mouse_buttons_down",0))or 0)
if cd~=0 or(L_MOUSE_BUTTON~=nil and OF.util.has_flag(bY,L_MOUSE_BUTTON))then
c.buttonPressed=0
return true
end
G.engineMenuHeld=false
c.buttonPressed=0
return true
end
function G.course_done(m)
return m~=nil and ACT_EXIT_LAND_SAVE_DIALOG~=nil and m.action==ACT_EXIT_LAND_SAVE_DIALOG
end
G.TRACKER_KEY=Y_BUTTON
local function ap(c,bZ)
local step=0
if J(c,U_JPAD)then step=-1 end
if J(c,D_JPAD)then step=1 end
if step==0 then step=G.mode_scroll(c.rawStickY or 0,2,1,3,bZ)-2 end
local ce=G.rightStick
if ce==nil then ce=c.extStickY or 0 end
G.rightStick=nil
local b_=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
G.scroll_box(ce,b_-step/G.BOX.wheelRows)
end
function G.tracker_input(c)
if G.diffing then
if J(c,A_BUTTON)and OF.util.asks(OF.panel,"show")then
local panel=OF.panel
panel.show()
if panel.open then
G.diffing,G.diff_now=false,nil
R()
pcall(panel.go,"active")
sound(SOUND_MENU_CHANGE_SELECT)
end
elseif J(c,B_BUTTON)then
G.diffing=false
sound(SOUND_MENU_CHANGE_SELECT)
elseif J(c,START_BUTTON)then
R()
else
ap(c,true)
end
return true
end
local cr=OF.edgepause
if G.TRACKER_KEY==nil or cr==nil or not cr.offers(G.screen)then
G.tracking=false
return false
end
if not G.tracking then
if J(c,G.TRACKER_KEY)then
G.tracking=true
G.scrollY,G.scrollShown=0,0
G.rows_now=G.rows_now or G.overview()
sound(SOUND_MENU_CHANGE_SELECT)
return true
end
return false
end
if J(c,B_BUTTON)or J(c,G.TRACKER_KEY)then
G.tracking=false
sound(SOUND_MENU_CHANGE_SELECT)
return true
end
if J(c,START_BUTTON)then
R()
return true
end
ap(c)
return true
end
function G.update()
bd()
local bg=ad()==true
if bg and G.course_done(gMarioStates~=nil and gMarioStates[0]or nil)then
aK()
return
end
if not bg then
aK()
G.note_entry()
return
end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if G.screen=="mode"and not G.mode_here()then
G.round_gone()
return
end
if G.screen~=nil then ae(true)end
if G.screen==nil then
local b0=OF.util.asks(OF.speedrun,"is_running")and OF.speedrun.is_running()==true
and OF.util.asks(OF.speedrun,"in_this_run")and OF.speedrun.in_this_run()==true
local cv=OF.groups
local bO=cv~=nil and type(cv.mine)=="function"and cv.mine()==cv.MODE
local round=((aq()and not b0)or bO)and G.mode_here()
G.screen=G.screen_for(T(),G.venue_here(),round)
ae(true)
if ag(G.screen)then az()end
G.alpha,G.age,G.line=0,0,1
G.tracking=false
G.diffing,G.diff_now=false,nil
if OF.edgepause~=nil then OF.edgepause.swap_reset(0)end
G.scrollY,G.scrollShown,G.rightStick=0,0,nil
am,P=0,0
if G.screen=="hub"then G.rows_now=G.overview()end
local mode=OF.util.optional("cam_select_alt_mode",1,0)
G.camera=(mode==(CAM_SELECTION_MARIO or 1))and 1 or 2
return
end
G.age=G.age+1
if G.alpha<G.ALPHA_TOP then G.alpha=G.alpha+G.ALPHA_STEP end
if OF.util.optional("djui_hud_is_pause_menu_created",false)==true then
G.engineMenuHeld=true
return
end
local c=m~=nil and m.controller or nil
if c==nil then return end
if G.engine_menu_settling(c)then return end
if G.tracker_input(c)then return end
local ao=G.options(m)
local bn=#ao
G.line=math.max(1,math.min(bn,G.line))
local was=G.line
G.line=G.mode_scroll(c.rawStickY or 0,G.line,1,bn)
if J(c,U_JPAD)then G.line=math.max(1,G.line-1)end
if J(c,D_JPAD)then G.line=math.min(bn,G.line+1)end
if G.line~=was and(J(c,U_JPAD)or J(c,D_JPAD))then
sound(SOUND_MENU_CHANGE_SELECT)
end
if ao[G.line].act=="setting"then
local aw=0
if(c.rawStickX or 0)>G.STICK and G.sideHeld~=1 then aw=1 end
if(c.rawStickX or 0)<-G.STICK and G.sideHeld~=-1 then aw=-1 end
G.sideHeld=(c.rawStickX or 0)>G.STICK and 1
or((c.rawStickX or 0)<-G.STICK and-1 or 0)
if J(c,R_JPAD)then aw=1 end
if J(c,L_JPAD)then aw=-1 end
local row=ao[G.line]
if aw~=0 and row.reason~=nil then
sound(SOUND_MENU_CAMERA_BUZZ)
elseif aw~=0 and type(row.step)=="function"then
pcall(row.step,aw)
sound(SOUND_MENU_CHANGE_SELECT)
end
elseif ao[G.line].act=="camera"then
local aE=0
if(c.rawStickX or 0)>G.STICK and G.sideHeld~=1 then aE=1 end
if(c.rawStickX or 0)<-G.STICK and G.sideHeld~=-1 then aE=-1 end
G.sideHeld=(c.rawStickX or 0)>G.STICK and 1
or((c.rawStickX or 0)<-G.STICK and-1 or 0)
if J(c,R_JPAD)then aE=1 end
if J(c,L_JPAD)then aE=-1 end
local want=aE>0 and 2 or(aE<0 and 1 or G.camera)
if want~=G.camera then
G.camera=want
OF.util.optional("cam_select_alt_mode",nil,G.camera)
sound(SOUND_MENU_CHANGE_SELECT)
end
end
if G.screen=="hub"or G.screen=="mode"then
local cf=G.rightStick
if cf==nil then cf=c.extStickY or 0 end
G.rightStick=nil
local b1=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
G.scroll_box(cf,b1)
end
G.mouse(m)
if G.screen==nil then return end
if G.sub~=nil and J(c,B_BUTTON)then
G.sub=G.sub_up(G.sub)
G.line=1
sound(SOUND_MENU_CHANGE_SELECT)
return
end
if J(c,B_BUTTON)or J(c,START_BUTTON)then
R()
return
end
if J(c,A_BUTTON)then
G.choose(m)
end
end
function G.mode_card()
local modes=OF.gamemodes
if OF.util.asks(modes,"current")and OF.util.asks(modes,"is_open")and modes.is_open()==true then
local mode=modes.current()
if mode~=nil then return G.with_contract(modes.intro_card(mode,nil),mode),mode end
end
local run=OF.speedrun
if OF.util.asks(run,"is_running")and run.is_running()==true then
local title=gGlobalSyncTable~=nil and gGlobalSyncTable.ofRunTitle or nil
return{name=OF.lang.t("Speedrun"),rules={},
objective=type(title)=="string"and OF.lang.t(title)or""},nil
end
return nil,nil
end
local U=setmetatable({},{__mode="k"})
function G.with_contract(card,mode)
if card==nil or mode==nil or type(mode.contract)~="table"then return card end
local rules=mode.contract.rules
if type(rules)~="string"or rules==""then return card end
local cA=OF.gamemodes
local role=OF.util.asks(cA,"my_role")and cA.my_role()or""
local bP=type(mode.aims)=="table"and role~=""and type(mode.aims[role])=="string"
and type(card.what)=="string"and card.what~=""
local kept=U[card]
if bP then
if kept==nil or kept.contract~=rules then
kept={}
for k,v in pairs(card)do kept[k]=v end
local notes={rules}
for _,note in ipairs(card.notes or{})do
if note~=rules then notes[#notes+1]=note end
end
kept.notes,kept.contract=notes,rules
U[card]=kept
end
return kept
end
if kept==nil or kept.what~=rules then
kept={}
for k,v in pairs(card)do kept[k]=v end
kept.what=rules
U[card]=kept
end
return kept
end
function G.mode_here()
return G.mode_card()~=nil
end
G.MODE={width=640,wide=760,side=1040,rowsW=380,gap=12,row=32,chip=22}
G.BAND=64
G.PAD_KEY={A="Jump",B="Punch",Z="Crouch",L="L",R="R",Y="Y",X="X",
C="Camera",STICK="Move",START="Start"}
G.DPAD_ACTION={up="dpadup",down="dpaddown",left="watch",right="leave"}
G.DPAD_ANY={pad="DPAD",padText="*",key="D-pad"}
function G.controls_of(line)
local out={}
local b2=OF.util.plain(tostring(line)).."   "
for bC in string.gmatch(b2,"(.-)%s%s%s+")do
bC=string.gsub(bC,"^%s+","")
if bC~=""then out[#out+1]=G.control_of(bC)end
end
return out
end
function G.control_of(line)
local a1=OF.util.plain(tostring(line))
local X,rest=string.match(a1,"^(.-) %- (.+)$")
if X==nil then return{nil,a1}end
X=string.gsub(X,"^Hold ","")
X=string.gsub(X,"^Press ","")
local dir=string.match(X,"^D%-pad (%a+)$")
if dir~=nil and G.DPAD_ACTION[dir]~=nil then
return{G.DPAD_ACTION[dir],rest}
end
local d1,d2=string.match(X,"^D%-pad (%a+) or (%a+)$")
if d1~=nil and G.DPAD_ACTION[d1]~=nil then
return{G.DPAD_ACTION[d1],rest.." ("..OF.lang.t("or").." "..d2 ..")"}
end
if X=="D-pad"then return{G.DPAD_ANY,rest}end
local aQ,used={},0
local aR=1
while true do
local token,bQ=string.match(X,"^(%u+)()",aR)
if token==nil or G.PAD_KEY[token]==nil then
local word=string.match(X,"^(Stick)()",aR)
if word~=nil then token,bQ="STICK",aR+5 else break end
end
aQ[#aQ+1]=token
aR=bQ
local bD=string.match(X,"^ %+ ()",aR)
if bD==nil then break end
aR=bD
end
if#aQ==0 then return{nil,a1}end
local bo=string.gsub(string.sub(X,aR),"^%s+","")
local keys={}
for index,pad in ipairs(aQ)do keys[index]=G.PAD_KEY[pad]end
local b4=string.match(bo,"^or (.+)$")
local label=rest
if b4~=nil then
label=rest.." ("..OF.lang.t("or").." "..b4..")"
elseif bo~=""then
label=bo.." - "..rest
end
return{{pad=table.concat(aQ,"+"),key=table.concat(keys,"+")},label}
end
G.WALK={
{"move","Move"},{"jump","Jump"},{"attack","Punch"},
{"crouch","Crouch"},{"camera","Camera"},{"list","Players"},
}
function G.punches(mode)
if mode==nil and OF.util.asks(OF.gamemodes,"current")then mode=OF.gamemodes.current()end
if mode==nil or type(mode.room)~="table"or type(mode.room.rules)~="table"then return true end
if type(mode.catchers)=="table"and next(mode.catchers)~=nil then return true end
local none=PLAYER_INTERACTIONS_NONE or 0
return mode.room.rules.interactions~=none
end
function G.walking(a2,b3,mode)
local list={}
local bH=G.punches(mode)
for _,row in ipairs(G.WALK)do
local word=row[2]
local own=type(a2)=="table"and a2[row[1]]~=nil
if own then word=a2[row[1]]end
if row[1]=="attack"and not own and not bH then word=false end
if word~=false then list[#list+1]={row[1],word}end
end
for _,row in ipairs(b3 or{})do list[#list+1]={row[1],row[2]}end
return list
end
function G.has_out_seat(mode)
local aS=OF.outseat
if mode==nil or aS==nil then return false end
if type(aS.OWN_SEAT)=="table"and aS.OWN_SEAT[mode.key]==true then return true end
return OF.util.asks(aS,"offers")and aS.offers(mode.key)==true
end
local a3="Watch somebody when you are out"
local function bh(mode,list,b5)
if mode~=nil and G.has_out_seat(mode)then
for _,bp in ipairs(list)do
if bp[1]=="watch"or(type(bp[1])=="table"and bp[1].pad=="DPAD")then
return list,b5
end
end
list[#list+1]={"watch",a3}
end
return list,b5
end
G.CARD_MOST=10
local bq={dpadup="Up",leave="Right",dpadright="Right",dpaddown="Down"}
local function a4(mode,list,bi)
local line=OF.util.asks(OF.quickchat,"card_line")and OF.quickchat.card_line(mode)or nil
if line==nil then return list,bi end
for _,br in ipairs(list)do
if type(br[2])=="string"and(string.find(br[2],line[2],1,true)~=nil
or string.find(br[2],"tap to ping",1,true)~=nil)then
return list,bi
end
end
for i,bt in ipairs(list)do
if bt[1]=="watch"and type(bt[2])=="string"then
list[i]={"watch",line[2].."; "..OF.lang.t(bt[2])}
return list,bi
end
end
if#list>=G.CARD_MOST then
local aF,kept={},{}
for _,aT in ipairs(list)do
local dir=type(aT[1])=="string"and bq[aT[1]]or nil
if dir~=nil and type(aT[2])=="string"then
aF[#aF+1]=dir..": "..OF.lang.t(aT[2])
else
kept[#kept+1]=aT
end
end
if#aF>0 then
for i=#list,1,-1 do list[i]=nil end
for i,cg in ipairs(kept)do list[i]=cg end
aF[#aF+1]=OF.lang.t("left: tap to ping, hold for quick chat")
list[#list+1]={{pad="DPAD",padText="<^>",key="D<+D^+D>"},table.concat(aF," - ")}
return list,bi
end
end
list[#list+1]=line
return list,bi
end
function G.mode_controls(mode)
local list,cs=bh(mode,G.mode_controls_bare(mode))
return a4(mode,list,cs)
end
function G.mode_controls_bare(mode)
local function aj(lines)
local list={}
for _,line in ipairs(lines)do
for _,one in ipairs(G.controls_of(line))do list[#list+1]=one end
end
return list
end
if mode~=nil and type(mode.pauseControls)=="function"and type(mode.contract)=="table"then
local ok,list=pcall(mode.pauseControls)
if ok and type(list)=="table"and#list>0 then return list,"own"end
end
if mode~=nil and type(mode.controls_lines)=="function"and type(mode.contract)=="table"then
local ok,lines=pcall(mode.controls_lines)
if ok and type(lines)=="table"and#lines>0 then return aj(lines),"lines"end
end
if mode~=nil and type(mode.contract)=="table"and type(mode.contract.controls)=="table"
and#mode.contract.controls>0 then
local lines={}
for index,row in ipairs(mode.contract.controls)do
lines[index]=tostring(row.button).." - "..OF.lang.t(tostring(row.text))
end
return aj(lines),"contract"
end
if mode~=nil and type(mode.pauseControls)=="function"then
local ok,list=pcall(mode.pauseControls)
if ok and type(list)=="table"and#list>0 then return list,"own"end
end
if mode~=nil and type(mode.controls_lines)=="function"then
local ok,lines=pcall(mode.controls_lines)
if ok and type(lines)=="table"and#lines>0 then return aj(lines),"lines"end
end
if mode~=nil and type(mode.controls)=="table"and#mode.controls>0 then
local lines={}
for index,line in ipairs(mode.controls)do lines[index]=OF.lang.t(line)end
return aj(lines),"declared"
end
local a5=OF.util.legendLines
if mode~=nil and a5~=nil and a5.key==mode.key and#a5.lines>0 then
return aj(a5.lines),"legend"
end
return G.walking(nil,nil,mode),"generic"
end
G.layout=nil
local aJ=setmetatable({},{__mode="k"})
function G.controls_grid(list,ch,ah)
local H,cB=OF.hud,G.MODE
ah=ah or 2
local a6=(ch or cB.width)-H.S.s4*2
local bR=a6/ah
local bE=H.glyph_set()
local ab=type(list)=="table"and aJ[list]or nil
if ab==nil and type(list)=="table"then
ab={}
aJ[list]=ab
end
local bj=ab~=nil and ab[ah]or nil
if bj~=nil and bj.cw==ch and bj.set==bE and bj.count==#list then return bj end
local grid={cells={},rows=0,colw=bR,cols=ah,cw=ch,set=bE,count=#(list or{})}
if ab~=nil then ab[ah]=grid end
local col,row,ax=0,0,1
for i,aU in ipairs(list or{})do
local bu=16
if aU[1]~=nil then bu=H.glyph_width(aU[1],cB.chip,bE)+6 end
local word=H.say_buttons(OF.lang.t(aU[2]))
local says=aU[1]~=nil and H.chip_says~=nil and H.chip_says(aU[1],word,bE)
local ww=says and 0 or H.measure(word,"caption")
local need=4+bu+ww+H.S.s3
local bw=math.min(ah,math.max(1,math.ceil(need/bR-0.001)))
local lines={says and""or word}
if need>a6 and not says then
lines=H.wrap(word,"caption",a6-4-bu-H.S.s3)
if#lines==0 then lines={word}end
end
if col>0 and col+bw>ah then
row,col,ax=row+ax,0,1
end
grid.cells[i]={col=col,row=row,span=bw,lines=lines}
ax=math.max(ax,#lines)
col=col+bw
if col>=ah then row,col,ax=row+ax,0,1 end
end
grid.rows=row+(col>0 and ax or 0)
return grid
end
function G.controls_height(count,bS,list,cy)
local H,cC=OF.hud,G.MODE
local rows=math.ceil((count or 0)/(bS or 2))
if type(list)=="table"then rows=G.controls_grid(list,cy,bS).rows end
return H.S.s4*2+18+rows*(cC.chip+H.S.s2)-H.S.s2
end
G.controlsDrawn=nil
function G.draw_controls(x,y,cw,list,k,a7,ci)
local H,co=OF.hud,G.MODE
k=k or 1
a7=a7 or 2
local grid=G.controls_grid(list,cw,a7)
local cj=math.max(G.controls_height(#list,a7,list,cw),ci or 0)
H.plate(x,y,cw,cj,{alpha=k})
H.text_mid(OF.lang.t("Controls"),x+H.S.s4+4,y+H.S.s4+5,"caption","mute",255*k,"left")
local ct=H.glyph_set()
local bT=grid.colw
local drawn={}
for i,bU in ipairs(list)do
local aG=grid.cells[i]
local gx=x+H.S.s4+aG.col*bT+4
local gy=y+H.S.s4+18+aG.row*(co.chip+H.S.s2)
local lx=gx
if bU[1]~=nil then
lx=gx+H.glyph(bU[1],gx,gy,co.chip,255*k,ct)+6
else
H.diamond(gx+4,gy+co.chip/2,6,"gold",255*k)
lx=gx+16
end
local aM=lx
for n,line in ipairs(aG.lines)do
if line~=""then
local ly=gy+co.chip/2+(n-1)*(co.chip+H.S.s2)
aM=math.max(aM,lx+H.menu_text_mid(line,lx,ly,"caption","ink2",255*k))
end
end
drawn[i]={x=gx,y=gy,w=aM-gx,right=aM,h=#aG.lines*(co.chip+H.S.s2)-H.S.s2,
cellRight=gx-4+aG.span*bT,lines=#aG.lines}
end
G.controlsDrawn={x=x,y=y,w=cw,h=cj,items=drawn}
return cj
end
function G.owns_hud()
return G.screen~=nil
end
G.GLYPH={full="of_pause_star_full",open="of_pause_star_open",coin="of_pause_coin"}
local ak={}
function G.glyph(key)
local a8=ak[key]
if a8==nil then
a8=OF.util.optional("get_texture_info",nil,G.GLYPH[key])or false
ak[key]=a8
end
return a8 or nil
end
function G.forget_glyphs()ak={}end
G.GLYPH_INK={
full={0,10,3,13},
open={0,10,3,13},
coin={0,7,4,12},
}
local function cz(key,x,y,size,c,a,solid)
local H=OF.hud
local a9=G.glyph(key)
if a9~=nil and type(djui_hud_render_texture)=="function"then
local r,g,b=H.colour(c)
local ck,cl=a9.width or 16,a9.height or 16
local kx,ky=size/ck,size/cl
local bF=G.GLYPH_INK[key]or{0,ck,0,cl}
local dx=(ck/2-(bF[1]+bF[2])/2)*kx
local dy=(cl/2-(bF[3]+bF[4])/2)*ky
djui_hud_set_color(r,g,b,math.floor(a))
djui_hud_render_texture(a9,x+dx,y+dy,kx,ky)
return
end
if solid==false then
H.diamond(x+size/2,y+size/2,size*0.62,c,a)
H.diamond(x+size/2,y+size/2,size*0.34,"plate",a)
else
H.diamond(x+size/2,y+size/2,size*0.62,c,a)
end
end
G.BRAND_PART="Old"
G.BRAND_COLOUR={255,255,0}
local function a_(row)
local ay={name=OF.lang.t(row.name),kind=row.kind}
if row.kind=="choice"then
ay.index=row.index or G.camera
ay.options={}
for n,word in ipairs(row.options)do ay.options[n]=OF.lang.t(word)end
end
if row.reason~=nil then
ay.disabled=OF.lang.t(row.reason)
ay.lockWord=ay.disabled
end
return ay
end
function G.mouse(m)
local bV=G.layout
if bV==nil or bV.rows==nil then return end
local mx=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))
local my=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))
if mx==nil or my==nil then return end
local moved=G.pointer==nil or G.pointer[1]~=mx or G.pointer[2]~=my
G.pointer={mx,my}
local under=nil
for index,r in ipairs(bV.rows)do
if mx>=r.x and mx<=r.x+r.w and my>=r.y and my<=r.y+r.h then under=index end
end
if under==nil then return end
if moved and G.line~=under then
G.line=under
sound(SOUND_MENU_CHANGE_SELECT)
end
local bI=math.floor(tonumber(OF.util.optional("djui_hud_get_mouse_buttons_pressed",0))or 0)
if L_MOUSE_BUTTON~=nil and OF.util.has_flag(bI,L_MOUSE_BUTTON)then
G.line=under
G.choose(m)
end
end
G.mouse_mode=G.mouse
G.CUSTOM=ACT_FLAG_CUSTOM_ACTION or 0x40000000
G.INTANGIBLE=ACT_FLAG_INTANGIBLE or 0x00001000
G.lent=nil
function G.locked_by_action(aA)
aA=aA or 0
return OF.util.has_flag(aA,G.CUSTOM)and OF.util.has_flag(aA,G.INTANGIBLE)
end
G.FIRST_PERSON=ACT_FIRST_PERSON or 0x0C000227
function G.locked_here(al)
al=al or 0
if G.locked_by_action(al)then return true end
if not(OF.util.asks(OF.gamemodes,"is_running")and OF.gamemodes.is_running())then return false end
local cx=OF.groups
if OF.util.asks(cx,"round_here")and(not cx.round_here()or cx.mine()==cx.RUN)then return false end
return OF.util.has_flag(al,G.INTANGIBLE)or al==G.FIRST_PERSON
end
function G.lend_for_start(m)
if m==nil or m.playerIndex~=0 or m.controller==nil or gServerSettings==nil then return false end
if G.lent~=nil then return false end
if G.closedAt~=nil and math.abs((OF.util.optional("get_global_timer",0)or 0)-G.closedAt)<6 then
return false
end
if not OF.util.has_flag(m.controller.buttonPressed or 0,START_BUTTON or 0x1000)then return false end
if not G.locked_here(m.action)then return false end
local was=gServerSettings.pauseAnywhere
if was==1 or was==true then return false end
if not OF.util.asks(OF.rules,"local_pause_anywhere")then return false end
G.lent={was=was,at=OF.util.optional("get_global_timer",0)}
OF.rules.local_pause_anywhere(1)
return true
end
function G.give_back_start()
local bx=G.lent
if bx==nil then return false end
if(OF.util.optional("get_global_timer",0)or 0)==bx.at then return false end
G.lent=nil
if OF.util.asks(OF.rules,"local_pause_anywhere")then OF.rules.local_pause_anywhere(bx.was)end
return true
end
G.padKept=nil
local aB={"buttonPressed","buttonDown","buttonReleased","stickX","stickY","stickMag",
"rawStickX","rawStickY","extStickX","extStickY"}
function G.pad_keep(m)
if m==nil or m.playerIndex~=0 or m.controller==nil then return false end
if ad()~=true then
G.padKept=nil
return false
end
local c=m.controller
local kept=G.padKept or{}
for _,f in ipairs(aB)do
kept[f]=c[f]
c[f]=0
end
kept.on=true
G.padKept=kept
return true
end
function G.pad_give(m)
if m==nil or m.playerIndex~=0 or m.controller==nil then return false end
local kept=G.padKept
if kept==nil or not kept.on then return false end
kept.on=false
local c=m.controller
for _,f in ipairs(aB)do c[f]=kept[f]end
if G.screen=="hub"or G.tracking or G.diffing then
G.rightStick=kept.extStickY or 0
c.extStickX,c.extStickY=0,0
local b6=(U_CBUTTONS or 0x0008)|(D_CBUTTONS or 0x0004)|(L_CBUTTONS or 0x0002)
|(R_CBUTTONS or 0x0001)
c.buttonPressed=(c.buttonPressed or 0)&~b6
c.buttonDown=(c.buttonDown or 0)&~b6
end
return true
end
function G.pad_give_late()
local m=gMarioStates~=nil and gMarioStates[0]or nil
return G.pad_give(m)
end
local aV,aW=nil,nil
function G.order_pad_links()
if OF.hook_chain==nil then return false end
local function move(chain,link,bJ)
if chain==nil or link==nil then return false end
for i=1,#chain do
if chain[i]==link then
table.remove(chain,i)
if bJ then table.insert(chain,1,link)else table.insert(chain,link)end
return true
end
end
return false
end
local a=move(OF.hook_chain(HOOK_BEFORE_MARIO_UPDATE),aV,true)
local b=move(OF.hook_chain(HOOK_MARIO_UPDATE),aW,false)
return a and b
end
function G.render()
if G.screen==nil then return end
if OF.util.optional("djui_hud_is_pause_menu_created",false)==true then return end
local cm=G.screen
G.screen=nil
local aH
if OF.util.asks(OF.mapvote,"aside")then
aH=OF.mapvote.aside(OF.util.menu_has_screen)
else
aH=OF.util.menu_has_screen()
end
G.screen=cm
if aH then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local a=math.min(255,G.alpha)
local m=gMarioStates~=nil and gMarioStates[0]or nil
local cu=OF.edgepause
cu.item_of=a_
G.layout=cu.render(G.screen,a,m)
djui_hud_set_color(255,255,255,255)
return
end
if type(hook_event)=="function"then
hook_event(HOOK_BEFORE_MARIO_UPDATE,G.pad_keep,{seat=OF.LOCAL_MARIO,pad=true})
do
local chain=OF.hook_chain~=nil and OF.hook_chain(HOOK_BEFORE_MARIO_UPDATE)or nil
if chain~=nil then aV=chain[#chain]end
end
hook_event(HOOK_MARIO_UPDATE,G.pad_give,OF.LOCAL_MARIO)
do
local chain=OF.hook_chain~=nil and OF.hook_chain(HOOK_MARIO_UPDATE)or nil
if chain~=nil then aW=chain[#chain]end
end
hook_event(HOOK_ON_MODS_LOADED,function()G.order_pad_links()end)
hook_event(HOOK_UPDATE,G.pad_give_late)
hook_event(HOOK_UPDATE,G.update)
hook_event(HOOK_UPDATE,G.give_back_start)
hook_event(HOOK_UPDATE,function()
if G.viewWanted~=nil and(get_global_timer()or 0)%10==0 then G.apply_view()end
end)
hook_event(HOOK_ON_HUD_RENDER,G.render,{group="any"})
hook_event(HOOK_BEFORE_MARIO_UPDATE,G.hold_camera,{seat=OF.LOCAL_MARIO,pad=true})
hook_event(HOOK_MARIO_UPDATE,G.lend_for_start,OF.LOCAL_MARIO)
end
