OF=OF or{}
OF.moves=OF.moves or{}
local moves=OF.moves
moves.KEY="ofMove"moves.PACKET="move"
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then
moves.missing=moves.missing or{}moves.missing[name]=true
return nil
end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
local bK=0.5
local bp=3
local c2={{name="B still punches"},{name="a quick tuck",frames=24,coast=10,speed=30,drag=0.90,bite=true},{name="a proper roll",frames=45,coast=16,speed=40,drag=0.45,bite=true},{name="a long roll",frames=80,coast=24,speed=48,drag=0.22,bite=true},{name="and Z just before landing rolls it",frames=80,coast=24,speed=48,drag=0.22,bite=true,touchdown=true},}
local aQ=0.75
moves.ROLL_CRUISE=aQ
local c3={{name="B is still a kick"},{name="a flick, still falling",frames=12,fall=-8},{name="a spin that slows you",frames=22,fall=-4},{name="a spin that nearly hangs",frames=32,fall=-1},{name="a spin that lifts you",frames=32,fall=6},}
local cL={{name="A does nothing"},{name="a hop",lift=30},{name="a jump",lift=52},{name="a high jump",lift=74},{name="clear over the roof",lift=100},}
local c4={{name="B does nothing"},{name="a short dive",speed=24},{name="a proper dive",speed=36},{name="a long dive",speed=48},{name="a dive across the room",speed=64},}
local c5={{name="the engine's own kick"},{name="a little more",lift=8,push=4},{name="a good shove",lift=16,push=10},{name="a launch",lift=26,push=18},{name="off the wall and gone",lift=40,push=28},}
local cf={{name="a plain backflip"},{name="on",full=90,lift=76,show=true},}
local bL={{name="A is the game's own jump"},{name="a corkscrew",lift=40,rise=4.0,fall=4.0,most=75,turn=0x1400,frames=90},{name="a jump that hangs",lift=52,rise=2.6,fall=3.0,most=62,turn=0x1C00,frames=110},{name="a jump that floats",lift=62,rise=2.0,fall=1.8,most=40,turn=0x2400,frames=140},{name="clear over the roof",lift=78,rise=1.6,fall=1.4,most=30,turn=0x2C00,frames=170},}
local c6={{name="X does nothing"},{name="a short burst",speed=48,frames=8,charges=1,refill=true},{name="a long burst",speed=64,frames=12,charges=1,refill=true},{name="twice before you land",speed=64,frames=12,charges=2,refill=true},{name="and Z angles it down - jump as you land",speed=64,frames=12,charges=2,refill=true,skid=true},}
local cg={{name="X does nothing on the ground"},{name="hold X running - a sprint",on=true},}moves.SPRINT={full=90,refill=0.5,again=30,scale=1.45,top=48}moves.SPRINT_FREE={stamina=false}moves.sprintState=moves.sprintState or{stamina=90,spent=false}
function moves.sprint_reset()moves.sprintState.stamina=moves.SPRINT.full
moves.sprintState.spent=false
end
function moves.sprint_stamina()return moves.sprintState.stamina
end
function moves.sprint_step(m,eN,c7)if m==nil then return false end
local s,ch=moves.SPRINT,moves.sprintState
local fK=c7~=nil and c7.cod or nil
if fK~=nil then return moves.sprint_cod(m,eN,fK)end
local eo=c7==nil or c7.stamina~=false
if eo and ch.spent and ch.stamina>=s.again then ch.spent=false end
local run=tonumber(m.forwardVel)or 0
if eN and m.action==ACT_WALKING and run>4
and(not eo or(not ch.spent and ch.stamina>0))then
if eo then
ch.stamina=math.max(ch.stamina-1,0)if ch.stamina<=0 then ch.spent=true end
end
OF.util.speed_up(m,math.min(s.top,run*s.scale),true)return true
end
if eo then ch.stamina=math.min(ch.stamina+s.refill,s.full)end
return false
end
moves.COD={wait=30,fill=120,again=0.3}moves.codState=moves.codState or{share=1,spent=false,was=false,endedAt=-999,out=0,frame=-1}
local function cW()return OF.util.optional("get_global_timer",0)or 0
end
function moves.sprint_cod(m,fY,fL,now)
local st=moves.codState
now=now or cW()
local C=moves.COD
local run=tonumber(m.forwardVel)or 0
local b9=st.frame~=now
st.frame=now
if b9 and st.spent and st.share>=C.again then st.spent=false end
local c8=fY and m.action==ACT_WALKING and run>4 and not st.spent and st.share>0
if c8 then
if b9 then
st.share=math.max(0,st.share-1/((fL.secs or 4)*30))if st.share<=0 then st.spent=true end
end
OF.util.speed_up(m,math.min(moves.SPRINT.top,run*moves.SPRINT.scale),true)elseif b9 then
if st.was then st.endedAt,st.out=now,fL.out or 9 end
if now-st.endedAt>=C.wait then st.share=math.min(1,st.share+1/C.fill)end
end
if b9 then st.was=c8 end
return c8
end
function moves.sprint_out_left(now)
local eO=moves.codState
now=now or cW()if eO.was then return eO.out>0 and eO.out or 1 end
return math.max(0,eO.out-(now-eO.endedAt))end
function moves.sprint_cod_reset()
local eC=moves.codState
eC.share,eC.spent,eC.was,eC.endedAt,eC.out,eC.frame=1,false,false,-999,0,-1
end
function moves.sprint_row(m)if m==nil or m.playerIndex~=0 then return false end
local eP=moves.stop("sprint")if eP==nil or not eP.on then return false end
local pad=m.controller
local fZ=pad~=nil and OF.util.has_flag(pad.buttonDown or 0,X_BUTTON or 0x0040)
local ep=moves.sprint_step(m,fZ,moves.SPRINT_FREE)if ep then moves.soloSprintAt=OF.util.optional("get_global_timer",0)or 0 end
return ep
end
function moves.solo_sprinting(now)
local at=moves.soloSprintAt
if at==nil then return false end
now=now or OF.util.optional("get_global_timer",0)or 0
return now-at<=1 and now>=at
end
local b4={{name="Y does nothing"},{name="Y throws you down",on=true},}
local b5={{name="a wall is only for kicking"},{name="a long wall run",frames=60,speed=44,chain=4,hop=52,need=16},{name="a wall run that runs and runs",frames=120,speed=50,chain=8,hop=56,need=14},}
local cM={{name="off"},{name="on",climb=60,up=20,slide=6},}
local dC={{name="B punches and kicks"},{name="a cap that hovers",range=520,hover=30,bounce=54},{name="a cap that flies far",range=800,hover=40,bounce=60},{name="a cap that hangs there",range=800,hover=75,bounce=66},{name="and a circle throws it round you",range=800,hover=75,bounce=66,spin=true},}
local bq={{name="no button for it"},{name="A again in the air flies you to it",button=A_BUTTON or 0x8000,air=true},{name="Y flies you to your cap",button=Y_BUTTON or 0x0080},{name="X flies you to your cap",button=X_BUTTON or 0x0040},}
local ci={{name="holding B does nothing more"},{name="a homing leap",range=2000,speed=110,chain=5},}
local cN={{name="B still punches"},{name="a quick whirlwind",frames=16,turn=0x2000,drift=10},{name="a long whirlwind",frames=30,turn=0x2400,drift=16},{name="a whirlwind you can steer about",frames=48,turn=0x2400,drift=24},}moves.ROWS={{key="roll",id="rl",name="Ground roll",help="Z and B with the stick: rolls while Z is held, A jumps out",steps=c2,plain=1},{key="spin",id="sp",name="Air spin",help="B in midair at no speed - a whirling strike, not the kick",steps=c3,plain=1},{key="pound",id="pb",name="Bounce out of a ground pound",help="A as the pound lands - a press the game ignores",steps=cL,plain=1},{key="wall",id="wk",name="Kick off a wall harder",help="added to the engine's own kick, however you got into it",steps=c5,plain=1},{key="windup",id="wu",name="Wind-up jump",help="stay crouched, then A - the backflip is worth the wait",steps=cf,plain=1},{key="dive",id="pd",name="Dive out of a ground pound",help="B while pounding, before it lands - the pound's follow-up",steps=c4,plain=1},{key="spinjump",id="sj",name="Spin jump",help="spin the stick, then jump - no button, and still your jump",steps=bL,plain=1},{key="dash",id="da",name="Air dash",help="X in the air - one burst the way the stick points",steps=c6,plain=1},{key="ragdoll",id="rg",name="Ragdoll",help="Y: go limp - hits throw you, B lifts a limp player",steps=b4,plain=1},{key="sprint",id="sr",name="Sprint",help="X held while running - a sprint that never runs dry",steps=cg,plain=1},{key="wallrun",id="wr",name="Wall run",help="jump along a wall to run on it - A jumps off",steps=b5,plain=1,oldSteps=5},{key="cap",id="ct",name="Cap throw",help="B throws your cap, it hovers - land on it for a cap jump",steps=dC,plain=1},{key="homing",id="hl",name="Homing leap",help="hold B to lift and aim, let go to leap - B for the next",steps=ci,plain=1,oldSteps=4},{key="whirl",id="ww",name="Whirlwind",help="circle the stick, then B - a ground spin that hits all round",steps=cN,plain=1},{key="wallclimb",id="wc",name="Wall climb",help="jump at a wall with the stick into it - climb it, A jumps off",steps=cM,plain=1},{key="capbounce",id="cb",name="Cap bounce",help="your button flings you to your hanging cap - off it in a triple jump",steps=bq,plain=1},}moves.BY_KEY={}for _,row in ipairs(moves.ROWS)do moves.BY_KEY[row.key]=row end
local br,a1=nil,{}
local function parse()
local text=gGlobalSyncTable[moves.KEY]if type(text)~="string"then text=nil end
if text==br and a1~=nil then return a1 end
local eQ={}if text~=nil then
for id,step in string.gmatch(text,"(%a%a):(%d+)")do
eQ[id]=tonumber(step)end
end
br,a1=text,eQ
return eQ
end
moves.parse_wire=parse
local function pack(gx)
local parts={}for _,row in ipairs(moves.ROWS)do
local step=gx[row.key]if step~=nil and step~=row.plain then
table.insert(parts,row.id..":"..tostring(step))end
end
return table.concat(parts,",")end
function moves.wire_width()
local fM={}for _,row in ipairs(moves.ROWS)do fM[row.key]=#row.steps end
return#pack(fM)end
function moves.wanted_step(key)
local row=moves.BY_KEY[key]if row==nil then return 1 end
local step=parse()[row.id]if type(step)~="number"then return row.plain end
step=math.floor(step)if step<1 then return 1 end
if step>#row.steps then return#row.steps end
return step
end
local a2="modifier_self"moves.mine=moves.mine or{}moves.mineStep=moves.mineStep or{}
local function cj(row)
local step=row.plain+1
if step>#row.steps then step=#row.steps end
return step
end
function moves.mine_step(key)
local row=moves.BY_KEY[key]if row==nil then return 1 end
local step=moves.mineStep[key]if type(step)~="number"then return cj(row)end
return OF.util.clamp(math.floor(step),1,#row.steps)end
function moves.mine_state(key)
local row=moves.BY_KEY[key]if row==nil then return nil end
local eR=moves.mine[key]if eR==nil then return nil end
local ck=moves.wanted_step(key)if eR==false then
if ck==row.plain then return nil end
return false
end
if moves.mine_step(key)==ck and#row.steps<=2 then return nil end
return true
end
function moves.mine_any()for key in pairs(moves.mine)do
if moves.mine_state(key)~=nil then return true end
end
return false
end
function moves.settle_mine(key)if moves.mine_state(key)==nil then
moves.mine[key]=nil
moves.mineStep[key]=nil
end
end
function moves.set_mine(key,c9)
local row=moves.BY_KEY[key]if row==nil then return false,OF.lang.t("No such row.")end
if c9==nil then
moves.mine[key]=nil
moves.mineStep[key]=nil
return true
end
moves.mine[key]=c9==true
if c9==true and moves.mineStep[key]==nil then
moves.mineStep[key]=cj(row)end
moves.settle_mine(key)return true
end
function moves.set_mine_step(key,step)
local row=moves.BY_KEY[key]if row==nil then return false,OF.lang.t("No such row.")end
if type(step)~="number"then
return false,OF.lang.t("That is not a setting.")end
step=math.floor(step)if step<=row.plain then return moves.set_mine(key,false)end
if step>#row.steps and step<=(row.oldSteps or 0)then step=#row.steps end
if step>#row.steps then
return false,OF.lang.t("That row does not go that far.")end
moves.mine[key]=true
moves.mineStep[key]=step
moves.settle_mine(key)return true
end
function moves.clear_mine()moves.mine={}moves.mineStep={}return true
end
function moves.clear_mine_press()if not moves.mine_any()then
return false,OF.lang.t("You have chosen no moves of your own.")end
return moves.clear_mine()end
function moves.round_holds()return not OF.groups.free_here()end
function moves.round_grant(key)
local M=OF.gamemodes
if not OF.util.asks(M,"current")then return nil end
local mode=M.current()
local bb=mode~=nil and mode.movesGiven or nil
if type(bb)=="function"then bb=bb()end
if type(bb)~="table"or type(bb[key])~="number"then return nil end
if not(M.is_running()or(OF.util.asks(M,"is_waiting")and M.is_waiting()))then return nil end
if not OF.groups.in_mode()then return nil end
local row=moves.BY_KEY[key]if row==nil then return nil end
local step=math.floor(bb[key])if step<1 then step=1 end
if step>#row.steps then step=#row.steps end
return step
end
function moves.b_refused()return OF.util.asks(OF.powerups,"b_refused")and OF.powerups.b_refused()==true
end
function moves.in_force(key,cO)
local row=moves.BY_KEY[key]if row==nil then return 1,false end
if not cO and moves.round_holds()then
return moves.round_grant(key)or row.plain,false
end
local eq=moves.mine_state(key)if eq==true then return moves.mine_step(key),true end
if eq==false then return row.plain,true end
return moves.wanted_step(key),false
end
function moves.step(key)return(moves.in_force(key))end
function moves.step_is_yours(key)
local _,mine=moves.in_force(key)return mine
end
function moves.suspended(key)if not moves.round_holds()then return false end
local row=moves.BY_KEY[key]if row==nil then return false end
return(moves.in_force(key,true))~=row.plain
end
function moves.lobby_step(key)
local row=moves.BY_KEY[key]if row==nil then return 1 end
if moves.round_holds()then return moves.round_grant(key)or row.plain end
return moves.wanted_step(key)end
function moves.step_for(m,key)if m~=nil and m.playerIndex~=0 then return moves.lobby_step(key)end
return moves.step(key)end
function moves.stop_for(m,key)
local row=moves.BY_KEY[key]if row==nil then return nil end
return row.steps[moves.step_for(m,key)]end
function moves.stop(key)
local row=moves.BY_KEY[key]if row==nil then return nil end
return row.steps[moves.step(key)]end
function moves.stop_name(key)
local eS=moves.stop(key)return eS~=nil and eS.name or"?"end
function moves.setting(key,field)
local eT=moves.stop(key)if eT==nil then return nil end
return eT[field]end
function moves.anything_on()for _,row in ipairs(moves.ROWS)do
if moves.lobby_step(row.key)~=row.plain then return true end
end
return false
end
function moves.quiet()if moves.mine_any()then return false end
local M=OF.gamemodes
local mode=OF.util.asks(M,"current")and M.current()or nil
if mode~=nil and mode.movesGiven~=nil and M.is_running()then return false end
local eU=gGlobalSyncTable[moves.KEY]return type(eU)~="string"or eU==""end
function moves.label()
local d2={}for _,row in ipairs(moves.ROWS)do
local step=moves.lobby_step(row.key)if step~=row.plain then
table.insert(d2,row.name..": "..row.steps[step].name)end
end
if#d2==0 then return OF.lang.t("the moves the game shipped with")end
return table.concat(d2,", ")end
moves.ACTION="moves"
function moves.set_step(key,step,fu,da)if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(moves.ACTION,tonumber(step),nil,tostring(key))end
return false,OF.lang.t("No host to ask yet - try again in a second.")end
local row=moves.BY_KEY[key]if row==nil then return false,OF.lang.t("No such row.")end
step=math.floor(tonumber(step)or row.plain)if step<1 then step=1 end
if step>#row.steps then step=#row.steps end
local eD=row.steps[moves.wanted_step(key)]~=nil
and row.steps[moves.wanted_step(key)].name or nil
local eV={}for _,other in ipairs(moves.ROWS)do
eV[other.key]=moves.wanted_step(other.key)end
eV[key]=step
if not OF.util.publish(moves.KEY,pack(eV))then
return false,OF.lang.t("That is too much to send to the lobby at once.")end
if not fu then
local f_=row.name..": "..row.steps[step].name
local who=OF.util.presser(da)if who~=nil then
OF.actionlog.by_hand(who,OF.lang.fill("set the moves: @",f_),eD,row.steps[step].name)end
end
return true
end
function moves.next_step(key)
local row=moves.BY_KEY[key]if row==nil then return false,OF.lang.t("No such row.")end
local step=moves.wanted_step(key)+1
if step>#row.steps then step=1 end
return moves.set_step(key,step,false,0)end
function moves.clear(db)if not OF.util.is_host()then
if OF.util.asks(OF.net,"host_does")then
return OF.net.host_does(moves.ACTION,0,nil,"clear")end
return false,OF.lang.t("No host to ask yet - try again in a second.")end
if not moves.anything_on()then
return false,OF.lang.t("Nobody has any extra moves.")end
local d3=moves.label()if not OF.util.publish(moves.KEY,"")then
return false,OF.lang.t("That is too much to send to the lobby at once.")end
local who=OF.util.presser(db)if who~=nil then
OF.actionlog.by_hand(who,
OF.lang.t("put the moves back to the game's own"),d3,nil)end
return true
end
function moves.text()
local eW=gGlobalSyncTable[moves.KEY]if type(eW)~="string"then return""end
return eW
end
function moves.put_text(text)if not OF.util.is_host()then return false end
text=tostring(text or"")if moves.text()==text then return false end
return OF.util.publish(moves.KEY,text)==true
end
local cP=12
local cQ={0x0000,0x0076,0x007F,0x008C,0x00B8,0x00CE,0x00C8,0x00B1,0x0097,0x0086,0x0070,0x0067,0x006A,0xFFE5,0xFFCD,0xFFC2,0xFFC8,0xFFDD,0xFFFB,0x001B,0x0033,0x003E,0x0038,0x0023,0x0005,0x0000,0x1555,0x2AAB,0x4000,0x5555,0x6AAB,0x8000,0x9555,0xAAAB,0xC000,0xD555,0xEAAB,0x0000,0x0000,0x4000,0x0000,0x4000,0x0000,0x0000,0x238E,0x0000,0x0000,0x24FA,0x0000,0x0000,0x8000,0x02D8,0xFA50,0xCE39,0x0000,0xFD28,0x4E39,0x0000,0x0000,0x1C72,0x0000,0x0000,0x8000,0xFD28,0x05B0,0xCE39,0x0000,0x02D8,0x4E39,0x0000,0x0000,0x1C72,0x0000,0x0000,0x8000,0x0000,0x0444,0x9555,0x0000,0x0000,0x6EEF,0x0000,0x0000,0xF777,0x0000,0x0000,0x8000,0x0000,0xFBBC,0x9555,0x0000,0x0000,0x6EEF,0x0000,0x0000,0xF777,}
local dc={0x0001,0x0000,0x000C,0x0001,0x000C,0x000D,0x000C,0x0019,0x0001,0x0025,0x0001,0x0026,0x0001,0x0027,0x0001,0x0028,0x0001,0x0029,0x0001,0x002A,0x0001,0x002B,0x0001,0x002C,0x0001,0x002D,0x0001,0x002E,0x0001,0x002F,0x0001,0x0030,0x0001,0x0031,0x0001,0x0032,0x0001,0x0033,0x0001,0x0034,0x0001,0x0035,0x0001,0x0036,0x0001,0x0037,0x0001,0x0038,0x0001,0x0039,0x0001,0x003A,0x0001,0x003B,0x0001,0x003C,0x0001,0x003D,0x0001,0x003E,0x0001,0x003F,0x0001,0x0040,0x0001,0x0041,0x0001,0x0042,0x0001,0x0043,0x0001,0x0044,0x0001,0x0045,0x0001,0x0046,0x0001,0x0047,0x0001,0x0048,0x0001,0x0049,0x0001,0x004A,0x0001,0x004B,0x0001,0x004C,0x0001,0x004D,0x0001,0x004E,0x0001,0x004F,0x0001,0x0050,0x0001,0x0051,0x0001,0x0052,0x0001,0x0053,0x0001,0x0054,0x0001,0x0055,0x0001,0x0056,0x0001,0x0057,0x0001,0x0058,0x0001,0x0059,0x0001,0x005A,0x0001,0x005B,0x0001,0x005C,0x0001,0x005D,0x0001,0x005E,0x0001,0x005F,}moves.BALL="of_lobby_ball_tuck"
local bM=type(_G["smlua_anim_util_register_animation"])=="function"and type(_G["smlua_anim_util_set_animation"])=="function"if bM then
at_load("smlua_anim_util_register_animation",moves.BALL,0,0,0,0,cP,cQ,dc)end
function moves.has_ball()return bM==true
end
local function aB(m)set_character_animation(m,CHAR_ANIM_FORWARD_SPINNING)if not bM or m.marioObj==nil then return false end
OF.util.optional("smlua_anim_util_set_animation",nil,m.marioObj,moves.BALL)return true
end
local X=at_load("allocate_mario_action",ACT_GROUP_MOVING|ACT_FLAG_MOVING|ACT_FLAG_SHORT_HITBOX|ACT_FLAG_ATTACKING)
local aD=at_load("allocate_mario_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR|ACT_FLAG_ATTACKING)
local dD=ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION or(1<<24)
local N=at_load("allocate_mario_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR|dD)
local ap=at_load("allocate_shared_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR)moves.DASH=ap
moves.ROLL,moves.SPIN=X,aD
moves.SPINJUMP=N
local bd=ACT_FLAG_CUSTOM_ACTION or(1<<30)
function moves.is_custom(dE)if type(dE)~="number"then return false end
return OF.util.has_flag(dE,bd)end
function moves.in_custom_action(m)if m==nil then return false end
return moves.is_custom(OF.act.of(m))end
local G={}if X~=nil then G[X]="the roll"end
if aD~=nil then G[aD]="the air spin"end
if N~=nil then G[N]="the spin jump"end
if ap~=nil then G[ap]="the air dash"end
function moves.custom_word(dF)if type(dF)~="number"then return nil end
return G[dF]end
function moves.custom_word_count()
local count=0
for _,_ in pairs(G)do count=count+1 end
return count
end
local dG=0x600
local dd=64
local R=INPUT_NONZERO_ANALOG or 0x0001
local bi=ACT_FLAG_AIR or(1<<11)
local function aU(m)if m==nil or m.faceAngle==nil then return false end
if not OF.util.has_flag(m.input or 0,R)then return false end
local pad=m.controller
local gW=pad~=nil and pad.stickX or 0
local cl=gW/dd
if cl>1 then cl=1 elseif cl<-1 then cl=-1 end
local turn=math.floor(-cl*dG+0.5)if turn==0 then return false end
local face=m.faceAngle.y or 0
m.faceAngle.y=(face+turn+0x8000)%0x10000-0x8000
mario_set_forward_vel(m,m.forwardVel or 0)return true
end
moves.steer_the_roll=aU
local function a3(m)if m==nil or m.faceAngle==nil then return false end
if not OF.util.has_flag(m.input or 0,R)then return false end
local want=m.intendedYaw
if want==nil then return false end
m.faceAngle.y=(want+0x8000)%0x10000-0x8000
mario_set_forward_vel(m,m.forwardVel or 0)return true
end
moves.aim_the_roll=a3
local bs={}do
local named={{SURFACE_CLASS_VERY_SLIPPERY,0.25},{SURFACE_CLASS_SLIPPERY,0.55},{SURFACE_CLASS_DEFAULT,1.00},{SURFACE_CLASS_NOT_SLIPPERY,1.80},}for i=1,4 do
local one=named[i]if one~=nil and one[1]~=nil then bs[one[1]]=one[2]end
end
end
function moves.floor_drag(m)if m==nil then return 1.0 end
local class=OF.util.optional("mario_get_floor_class",nil,m)if class==nil then return 1.0 end
return bs[class]or 1.0
end
local function d4(m)if m==nil then return false end
local ah=moves.stop_for(m,"roll")if ah==nil or ah.frames==nil then
if m.playerIndex==0 then
set_mario_action(m,ACT_CROUCH_SLIDE,0)end
return false
end
if m.actionTimer==0 and m.forwardVel<ah.speed
and m.actionArg~=moves.REV_ARG then
mario_set_forward_vel(m,ah.speed)a3(m)end
m.actionTimer=m.actionTimer+1
if ah.bite and MARIO_KICKING~=nil then
m.flags=m.flags|MARIO_KICKING
end
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then
OF.util.optional("set_jumping_action",nil,m,ACT_LONG_JUMP,0)if OF.act.of(m)==X then set_mario_action(m,ACT_LONG_JUMP,0)end
return false
end
local de=OF.util.has_flag(m.input or 0,INPUT_Z_DOWN)
local d5=de and ah.drag*bK or ah.drag
if ah.ground then d5=d5*moves.floor_drag(m)end
if de then
m.actionState=0
else
m.actionState=(m.actionState or 0)+1
end
local fv=ah.coast or ah.frames
aU(m)aB(m)
local step=perform_ground_step(m)if step==GROUND_STEP_LEFT_GROUND then
set_mario_action(m,ACT_FREEFALL,0)return false
end
if step==GROUND_STEP_HIT_WALL then
if ah.kick and ACT_WALL_KICK_AIR~=nil then
m.faceAngle.y=(m.faceAngle.y+0x8000+0x8000)%0x10000-0x8000
set_mario_action(m,ACT_WALL_KICK_AIR,0)return false
end
mario_set_forward_vel(m,0.0)set_mario_action(m,ACT_CROUCH_SLIDE,0)return false
end
local cm=m.forwardVel-d5
if de and cm<(ah.speed or 0)*aQ then
cm=(ah.speed or 0)*aQ
end
mario_set_forward_vel(m,cm)if ah.slope then
if moves.sonic_slope(m)>0 then m.actionTimer=m.actionTimer-1 end
elseif ah.ground then
OF.util.optional("apply_slope_accel",nil,m)end
local ending=m.playerIndex==0
and((not de and m.actionState>=fv)or m.forwardVel<8.0)if not ending then
moves.rollGrace=0
elseif ah.kick then
moves.rollGrace=(moves.rollGrace or 0)+1
if moves.rollGrace<=bp then
if m.forwardVel<8.0 then mario_set_forward_vel(m,8.0)end
return false
end
end
if ending then
set_mario_action(m,ACT_CROUCH_SLIDE,0)end
return false
end
local dH=0x2000
local function ay(m,add)
local er=m~=nil and m.marioObj~=nil and m.marioObj.header~=nil
and m.marioObj.header.gfx or nil
if er==nil or er.angle==nil then return false end
local yaw=(er.angle.y+add)%0x10000
if yaw>=0x8000 then yaw=yaw-0x10000 end
er.angle.y=yaw
return true
end
moves.add_gfx_yaw=ay
local function b6(m)return ay(m,m.actionTimer*dH)end
local function d6(m)if m==nil then return false end
local df=moves.stop_for(m,"spin")if df==nil or df.frames==nil then
if m.playerIndex==0 then
set_mario_action(m,ACT_FREEFALL,0)end
return false
end
m.actionTimer=m.actionTimer+1
if m.actionTimer>df.frames then
set_mario_action(m,ACT_FREEFALL,0)return false
end
if MARIO_KICKING~=nil and m.actionTimer<=8 then
m.flags=m.flags|MARIO_KICKING
end
m.vel.y=df.fall
set_character_animation(m,CHAR_ANIM_TWIRL)update_air_without_turn(m)
local step=perform_air_step(m,0)if step==AIR_STEP_LANDED then
local caught=OF.util.optional("check_fall_damage_or_get_stuck",0,m,ACT_HARD_BACKWARD_GROUND_KB)if caught==nil or caught==0 or caught==false then
set_mario_action(m,ACT_FREEFALL_LAND,0)end
return false
end
if step==AIR_STEP_HIT_WALL then
mario_set_forward_vel(m,0.0)end
moves.wear(m,moves.CLIP.strike,m.actionTimer)b6(m)return false
end
local function cR(x,y)return math.atan(y,x)*(0x8000/math.pi)end
local aR=10
local bt=0xA000
local dg=8
local dI=8.0
moves.spinRing=moves.spinRing or{}moves.spinArmed=moves.spinArmed or 0
local function U()for i=1,aR do moves.spinRing[i]=0 end
moves.spinLast=nil
moves.spinAt=0
end
U()
function moves.spin_armed()return(moves.spinArmed or 0)>0
end
function moves.read_the_spin(m)if(moves.spinArmed or 0)>0 then
moves.spinArmed=moves.spinArmed-1
end
if m==nil or m.controller==nil then U()return false end
if OF.panel~=nil and OF.panel.open==true then
U()return false
end
if(m.intendedMag or 0)<dI then U()return false end
local es=cR(m.controller.stickX or 0,m.controller.stickY or 0)
local eX=moves.spinLast
moves.spinLast=es
if eX==nil then return false end
local gy=(es-eX+0x8000)%0x10000-0x8000
local at=(moves.spinAt or 0)%aR+1
moves.spinAt=at
moves.spinRing[at]=gy
local ca=0
for i=1,aR do ca=ca+(moves.spinRing[i]or 0)end
if ca>=bt or ca<=-bt then
moves.spinArmed=dg
return true
end
return false
end
local function cS(m)
local fN=m~=nil and m.marioObj or nil
local eY=fN~=nil and fN.header or nil
local fO=eY~=nil and eY.gfx or nil
local eZ=fO~=nil and fO.animInfo or nil
local fP=eZ~=nil and eZ.curAnim or nil
local d7=fP~=nil and fP.loopEnd or nil
if type(d7)~="number"or d7<1 then return nil end
return d7
end
local function bN(m,e_)if not aB(m)then return false end
local d8=cS(m)if d8==nil then return false end
local play=OF.util.binding("set_anim_to_frame")if play==nil then return false end
local round=(e_ or 0)%0x10000
play(m,math.floor(d8*round/0x10000)%d8)return true
end
moves.drive_the_pose=bN
local function bf(m)if m==nil or m.vel==nil then return 0 end
local cn=moves.stop_for(m,"spinjump")if cn==nil or cn.rise==nil then
return-1
end
if m.vel.y>0 then
m.vel.y=m.vel.y-cn.rise
else
m.vel.y=m.vel.y-cn.fall
end
local most=cn.most or 75
if m.vel.y<-most then m.vel.y=-most end
return 0
end
local function b7(m)if m==nil then return false end
local dh=moves.stop_for(m,"spinjump")if dh==nil or dh.lift==nil then
if m.playerIndex==0 then
set_mario_action(m,ACT_FREEFALL,0)end
return false
end
m.actionTimer=m.actionTimer+1
if OF.util.has_flag(m.input or 0,INPUT_B_PRESSED)and not moves.b_refused()then
OF.util.optional("check_kick_or_dive_in_air",nil,m)if OF.act.of(m)==N then set_mario_action(m,ACT_DIVE,0)end
return false
end
if OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED)then
set_mario_action(m,ACT_GROUND_POUND,0)return false
end
if m.actionTimer>dh.frames then
set_mario_action(m,ACT_FREEFALL,0)return false
end
local e0=m.actionTimer*dh.turn
set_character_animation(m,CHAR_ANIM_TWIRL)update_air_without_turn(m)
local step=perform_air_step(m,0)if step==AIR_STEP_LANDED then
local caught=OF.util.optional("check_fall_damage_or_get_stuck",0,m,ACT_HARD_BACKWARD_GROUND_KB)if caught==nil or caught==0 or caught==false then
set_mario_action(m,ACT_DOUBLE_JUMP_LAND,0)end
return false
end
if step==AIR_STEP_HIT_WALL then
mario_set_forward_vel(m,0.0)end
ay(m,e0)return false
end
local dJ=CHAR_ANIM_DIVE or 136
moves.dashLeft=moves.dashLeft or 0
function moves.dash_yaw(m)if m==nil then return 0 end
if(m.intendedMag or 0)>0 and m.intendedYaw~=nil then
local co=0x2000
local eE=math.floor((m.intendedYaw+co/2)/co)*co
return((eE+0x8000)%0x10000)-0x8000
end
return m.faceAngle.y
end
local function cp(m)if m==nil then return false end
local aX=moves.stop_for(m,"dash")if aX==nil or aX.frames==nil then
if m.playerIndex==0 then set_mario_action(m,ACT_FREEFALL,0)end
return false
end
m.actionTimer=m.actionTimer+1
if m.actionTimer>aX.frames then
mario_set_forward_vel(m,aX.speed/2)set_mario_action(m,ACT_FREEFALL,0)return false
end
if m.playerIndex==0 and aX.skid and m.actionArg~=1
and OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED)then
local t=m.actionTimer
set_mario_action(m,ap,1)m.actionTimer=t
end
m.vel.y=(m.actionArg==1)and-aX.speed*moves.SKID_DOWN or 0
m.peakHeight=m.pos.y
mario_set_forward_vel(m,aX.speed)set_character_animation(m,dJ)
local step=perform_air_step(m,0)moves.wear(m,moves.CLIP.burst,m.actionTimer-1)if step==AIR_STEP_LANDED and m.actionArg==1 and m.playerIndex==0 then
moves.skidAt,moves.skidSpeed=moves.clock,aX.speed
set_mario_action(m,ACT_WALKING,0)mario_set_forward_vel(m,math.min(aX.speed,48))if PARTICLE_DUST~=nil then m.particleFlags=(m.particleFlags or 0)|PARTICLE_DUST end
elseif step==AIR_STEP_LANDED then
set_mario_action(m,ACT_FREEFALL_LAND,0)elseif step==AIR_STEP_HIT_WALL then
mario_set_forward_vel(m,0)set_mario_action(m,ACT_AIR_HIT_WALL,0)end
return false
end
function moves.try_dash(m)if ap==nil or m==nil or m.playerIndex~=0 then return false end
local di=moves.stop("dash")if di==nil or di.frames==nil then return false end
local bu=OF.act.of(m)or 0
local d9=OF.util.action_group(bu)==OF.util.action_group(ACT_GROUP_AIRBORNE)if not d9 then
moves.dashLeft=di.charges or 1
return false
end
if di.refill and bu==ACT_WALL_KICK_AIR
and moves.dashWas~=ACT_WALL_KICK_AIR then
moves.dashLeft=math.max(moves.dashLeft or 0,1)end
moves.dashWas=bu
if bu==ap then return false end
local pad=m.controller
local eF=pad~=nil and pad.buttonPressed or 0
if not OF.util.has_flag(eF,X_BUTTON or 0x0040)then return false end
if(moves.dashLeft or 0)<1 then return false end
m.faceAngle.y=moves.dash_yaw(m)set_mario_action(m,ap,0)if OF.act.of(m)~=ap then return false end
moves.dashLeft=moves.dashLeft-1
return true
end
if X~=nil then at_load("hook_mario_action",X,{every_frame=d4})end
if aD~=nil then at_load("hook_mario_action",aD,{every_frame=d6})end
if N~=nil then
at_load("hook_mario_action",N,{every_frame=b7,gravity=bf})end
if ap~=nil then at_load("hook_mario_action",ap,{every_frame=cp})end
moves.act_dash=cp
moves.REV_STEP=2
moves.REV_MOST=8
moves.REV_KEEP=(31/32)*(31/32)moves.REV_LOW=43
moves.REV_HIGH=64
moves.REV_ARG=1
moves.ROLL_DOWNHILL=3.34
moves.ROLL_UPHILL=0.83
moves.ROLL_TOP=72
local e1=at_load("allocate_mario_action",ACT_GROUP_STATIONARY|ACT_FLAG_STATIONARY|ACT_FLAG_SHORT_HITBOX)moves.REV=e1
local bU={charge=0}moves.revState=bU
function moves.rev_speed(e2)
local c=OF.util.clamp(e2 or 0,0,moves.REV_MOST)return moves.REV_LOW+c*(moves.REV_HIGH-moves.REV_LOW)/moves.REV_MOST
end
local function bV(m)if SOUND_ACTION_SPIN==nil or m.marioObj==nil then return end
OF.util.optional("play_sound_with_freq_scale",nil,SOUND_ACTION_SPIN,m.marioObj.header.gfx.cameraToObject,1.0+0.6*bU.charge/moves.REV_MOST)end
local function cX(m)if m==nil then return false end
aB(m)if m.playerIndex~=0 then return false end
if moves.setting("roll","rev")~=true then
set_mario_action(m,ACT_CROUCHING,0)return false
end
if(m.intendedMag or 0)>0 then m.faceAngle.y=m.intendedYaw end
if m.actionTimer==0 then
bU.charge=moves.REV_STEP
bV(m)else
if not OF.util.has_flag(m.input or 0,INPUT_Z_DOWN)then
mario_set_forward_vel(m,moves.rev_speed(bU.charge))set_mario_action(m,X,moves.REV_ARG)return false
end
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then
set_mario_action(m,ACT_JUMP,0)return false
end
bU.charge=bU.charge*moves.REV_KEEP
if OF.util.has_flag(m.input or 0,INPUT_B_PRESSED)and not moves.b_refused()then
bU.charge=math.min(bU.charge+moves.REV_STEP,moves.REV_MOST)bV(m)m.particleFlags=OF.util.add_flag(m.particleFlags,PARTICLE_DUST)end
end
m.actionTimer=m.actionTimer+1
mario_set_forward_vel(m,0)if perform_ground_step(m)==GROUND_STEP_LEFT_GROUND then
set_mario_action(m,ACT_FREEFALL,0)end
return false
end
moves.act_rev=cX
if e1~=nil then at_load("hook_mario_action",e1,{every_frame=cX})end
function moves.sonic_slope(m)
local floor=m~=nil and m.floor or nil
if floor==nil or floor.normal==nil then return 0 end
local f0,f1=floor.normal.x or 0,floor.normal.z or 0
local dj=math.sqrt(f0*f0+f1*f1)if dj<0.01 then return 0 end
local downhill=atan2s(f1,f0)
local dl=coss(((m.faceAngle.y-downhill+0x8000)%0x10000)-0x8000)
local add
if dl>0 then
add=moves.ROLL_DOWNHILL*dj*dl
else
add=moves.ROLL_UPHILL*dj*dl
end
local speed=math.min((m.forwardVel or 0)+add,moves.ROLL_TOP)mario_set_forward_vel(m,speed)return add
end
function moves.substitute_move(m,P,aN)if m==nil or m.playerIndex~=0 or moves.quiet()then return end
if(P==ACT_PUNCHING or P==ACT_MOVE_PUNCHING
or P==ACT_JUMP_KICK)and moves.b_refused()then
return
end
if moves.REV~=nil and moves.setting("roll","rev")==true
and aN==9 and P==ACT_PUNCHING
and m.action==ACT_CROUCHING then
return moves.REV
end
if X~=nil and moves.setting("roll","frames")~=nil
and aN==9
and(P==ACT_PUNCHING or P==ACT_MOVE_PUNCHING)then
return X
end
if X~=nil and moves.setting("roll","frames")~=nil
and aN==0 and P==ACT_MOVE_PUNCHING
and m.action==ACT_CRAWLING
and OF.util.has_flag(m.input or 0,INPUT_Z_DOWN)then
return X
end
if N~=nil and moves.setting("spinjump","lift")~=nil
and moves.spin_armed()and(P==ACT_JUMP or P==ACT_DOUBLE_JUMP)and not OF.util.has_flag(m.action or 0,bi)then
return N
end
if moves.WHIRL~=nil and moves.setting("whirl","frames")~=nil
and moves.spin_armed()and aN~=9
and(P==ACT_PUNCHING or P==ACT_MOVE_PUNCHING)then
return moves.WHIRL
end
if X~=nil and moves.setting("roll","touchdown")then
if P==ACT_GROUND_POUND and OF.util.has_flag(m.action or 0,bi)and m.action~=ACT_GROUND_POUND then
local frames=moves.frames_to_floor(m)if frames~=nil and frames<=moves.TOUCHDOWN_FRAMES then
moves.touchdownAt=moves.clock
return 1
end
end
if moves.touchdown_armed()and moves.LANDINGS[P]then
moves.touchdownAt=-1000
m.hurtCounter=0
return X
end
end
if aD~=nil and moves.setting("spin","frames")~=nil
and P==ACT_JUMP_KICK then
return aD
end
return
end
function moves.after_set_action(m)if m==nil or m.playerIndex~=0 or moves.quiet()then return end
if moves.cap_door~=nil then moves.cap_door(m)end
if m.action==ACT_WALL_KICK_AIR then
local e3=moves.setting("wall","lift")if e3~=nil then
m.vel.y=m.vel.y+e3
mario_set_forward_vel(m,(m.forwardVel or 0)+(moves.setting("wall","push")or 0))end
end
if N~=nil and OF.act.of(m)==N then
local e4=moves.setting("spinjump","lift")if e4~=nil then m.vel.y=e4 end
end
if(m.action==ACT_JUMP or m.action==ACT_DOUBLE_JUMP or m.action==ACT_TRIPLE_JUMP)and moves.clock-(moves.skidAt or-1000)<=moves.SKID_WINDOW then
mario_set_forward_vel(m,math.max(m.forwardVel or 0,moves.skidSpeed or 0))moves.skidAt=-1000
end
if m.action==ACT_BACKFLIP then
local full=moves.setting("windup","full")
local e5=moves.setting("windup","lift")
local e6=moves.crouched or 0
if full~=nil and e5~=nil and e6>0 then
local share=e6/full
if share>1 then share=1 end
m.vel.y=m.vel.y+e5*share
end
moves.crouched=0
end
return
end
local bw=PARTICLE_SPARKLES or(1<<3)
local function bx(m)if not moves.setting("windup","show")then return false end
m.particleFlags=(m.particleFlags or 0)|bw
return true
end
local bj=3
local ai=100.0
local function bk(m)if m==nil or m.pos==nil or m.faceAngle==nil then return nil end
local ea=OF.util.optional("sins",nil,m.faceAngle.y)
local eb=OF.util.optional("coss",nil,m.faceAngle.y)if ea==nil or eb==nil then return nil end
local aq,f2,ny,f3
if OF.util.asks(OF.gravplayer,"frame_ray")then
aq,f2,ny,f3=OF.gravplayer.frame_ray(m,0,ea*ai,0,eb*ai)else
local e7=OF.util.optional("collision_find_surface_on_ray",nil,m.pos.x,m.pos.y,m.pos.z,ea*ai,0,eb*ai)aq=e7~=nil and e7.surface or nil
if aq~=nil and aq.normal~=nil then
f2,ny,f3=aq.normal.x,aq.normal.y,aq.normal.z
end
end
if aq==nil or ny==nil then return nil end
if aq.type==SURFACE_BURNING or aq.type==SURFACE_CAMERA_BOUNDARY
or aq.type==SURFACE_RAYCAST then
return nil
end
if aq.type==SURFACE_VANISH_CAP_WALLS
and OF.util.has_flag(m.flags or 0,MARIO_VANISH_CAP or 0)then
return nil
end
ny=tonumber(ny)or 1.0
if ny>-0.01 and ny<0.01 then return aq,f2,f3 end
return nil
end
local function aV(m)if ACT_WALL_KICK_AIR==nil then return false end
if(moves.wallCoyote or 0)<=0 then return false end
if not OF.util.has_flag(m.action or 0,ACT_FLAG_AIR)then return false end
if m.action==ACT_WALL_KICK_AIR then return false end
if not OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then return false end
local e8,gz,gA=bk(m)if e8==nil then return false end
m.wall=e8
if m.wallNormal~=nil then
m.wallNormal.x=gz
m.wallNormal.z=gA
end
local away=OF.util.optional("atan2s",nil,gA,gz)if away~=nil and m.faceAngle~=nil then m.faceAngle.y=away end
set_mario_action(m,ACT_WALL_KICK_AIR,0)moves.wallCoyote=0
return true
end
function moves.watch(m)if m==nil then return end
if next(moves.caps)~=nil then
moves.cap_off_head(m)if m.playerIndex==0 then moves.caps_update()end
end
if m.playerIndex==0 then moves.clock=moves.clock+1 end
moves.paint(m)if m.playerIndex~=0 then return end
if moves.quiet()then
moves.spinArmed=0
moves.wallCoyote=0
return
end
if moves.kit_update(m)then return end
if m.prevAction==ACT_AIR_HIT_WALL then
moves.wallCoyote=bj
elseif(moves.wallCoyote or 0)>0 then
moves.wallCoyote=moves.wallCoyote-1
end
moves.read_the_spin(m)
local dK=moves.wasAction
moves.wasAction=OF.act.of(m)if moves.try_dash(m)then return end
moves.sprint_row(m)if m.action==ACT_CROUCHING or m.action==ACT_START_CROUCHING then
moves.crouched=(moves.crouched or 0)+1
bx(m)elseif m.action~=ACT_BACKFLIP then
moves.crouched=0
end
if X~=nil and m.action==ACT_START_CRAWLING
and moves.setting("roll","frames")~=nil
and OF.util.has_flag(m.input or 0,INPUT_B_PRESSED)and OF.util.has_flag(m.input or 0,INPUT_Z_DOWN)and not moves.b_refused()then
set_mario_action(m,X,0)return
end
if dK==OF.act.of(m)and moves.setting("wall","lift")~=nil
and aV(m)then
return
end
local e9=moves.setting("pound","lift")if e9~=nil and m.action==ACT_GROUND_POUND_LAND
and OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then
set_mario_action(m,ACT_JUMP,moves.ARG.launch)m.vel.y=e9
return
end
local speed=moves.setting("dive","speed")if speed~=nil and m.action==ACT_GROUND_POUND and m.actionState==1
and OF.util.has_flag(m.input or 0,INPUT_B_PRESSED)and not moves.b_refused()then
set_mario_action(m,ACT_DIVE,0)if m.action~=ACT_DIVE then return end
mario_set_forward_vel(m,speed)m.vel.y=0
end
return
end
local ae=at_load("allocate_shared_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR)
local O=at_load("allocate_mario_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR|ACT_FLAG_ATTACKING)
local aE=at_load("allocate_mario_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR|ACT_FLAG_ATTACKING)moves.WALLRUN,moves.HOMING,moves.LEAP=ae,O,aE
if ae~=nil then G[ae]="the wall run"end
if O~=nil then G[O]="the homing leap's lift"end
if aE~=nil then G[aE]="the homing leap"end
local function T(m,key)
local row=moves.BY_KEY[key]if row==nil then return nil end
local cq=moves.stop_for(m,key)if cq==row.steps[row.plain]then cq=nil end
if cq==nil and m~=nil and m.playerIndex~=0 then
cq=row.steps[#row.steps]end
return cq
end
moves.stop_or_top=T
local function aa(x,z)return OF.util.optional("atan2s",0,z,x)or 0
end
local function aJ(m)return OF.util.has_flag(m.action or 0,bi)end
moves.WALLRUN_RAY=90
moves.WALLRUN_CLEAR=80
moves.WALLRUN_AGAIN=20
moves.WALLRUN_GLANCE=0.8
moves.WALLRUN_LEAN=0x1800
moves.WALLRUN_HUG=3
moves.WALLRUN_BEND=0.8
moves.WALLRUN_HOLD=12
moves.wallrun=moves.wallrun or{chain=0,lastNx=0,lastNz=0,lastD=0,leftAt=-1000,clock=0}
local aK={}for _,name in ipairs({"ACT_JUMP","ACT_DOUBLE_JUMP","ACT_TRIPLE_JUMP","ACT_LONG_JUMP","ACT_FREEFALL","ACT_WALL_KICK_AIR","ACT_SIDE_FLIP","ACT_BACKFLIP","ACT_TOP_OF_POLE_JUMP"})do
local dL=_G[name]if type(dL)=="number"then aK[dL]=true end
end
if ap~=nil then aK[ap]=true end
local function az(m,dx,dz)
local aF,nx,eG,nz,hx,gX,hz
if OF.util.asks(OF.gravplayer,"frame_ray")then
aF,nx,eG,nz,hx,gX,hz=OF.gravplayer.frame_ray(m,60,dx,0,dz)else
local ec=OF.util.optional("collision_find_surface_on_ray",nil,m.pos.x,m.pos.y+60,m.pos.z,dx,0,dz)aF=ec~=nil and ec.surface or nil
if aF~=nil and aF.normal~=nil then
nx,eG,nz=aF.normal.x,aF.normal.y,aF.normal.z
local et=ec.hitPos
hx,hz=et~=nil and et.x or m.pos.x,et~=nil and et.z or m.pos.z
end
end
if aF==nil or nx==nil then return nil end
if aF.type==SURFACE_BURNING or aF.type==SURFACE_CAMERA_BOUNDARY
or aF.type==SURFACE_RAYCAST then
return nil
end
if aF.type==SURFACE_VANISH_CAP_WALLS
and OF.util.has_flag(m.flags or 0,MARIO_VANISH_CAP or 0)then
return nil
end
eG=tonumber(eG)or 1
if eG<-0.2 or eG>0.2 then return nil end
nx,nz=tonumber(nx)or 0,tonumber(nz)or 0
local ed=math.sqrt(nx*nx+nz*nz)if ed<0.5 then return nil end
return{nx=nx/ed,nz=nz/ed,x=hx or m.pos.x,z=hz or m.pos.z}end
function moves.wall_beside(m)if m==nil or m.pos==nil then return nil end
local yaw=m.faceAngle.y
local eu=moves.WALLRUN_RAY
for _,turn in ipairs({0x4000,-0x4000,0x2000,-0x2000})do
local a=yaw+turn
local wall=az(m,sins(a)*eu,coss(a)*eu)if wall~=nil then return wall end
end
return nil
end
local function bO(wall)return wall.nx*wall.x+wall.nz*wall.z
end
function moves.same_wall(wall,gY,gZ,d)if wall==nil then return false end
return wall.nx*gY+wall.nz*gZ>0.95 and math.abs(bO(wall)-d)<60
end
function moves.wallrun_takes(m,wall,dm)if wall==nil or dm==nil or dm.frames==nil then return false end
local speed=tonumber(m.forwardVel)or 0
if speed<(dm.need or 16)then return false end
local dx,dz=sins(m.faceAngle.y),coss(m.faceAngle.y)
local into=dx*wall.nx+dz*wall.nz
if into>0.1 or-into>moves.WALLRUN_GLANCE then return false end
if not OF.util.has_flag(m.input or 0,R)then return false end
local iy=m.intendedYaw or m.faceAngle.y
if sins(iy)*wall.nx+coss(iy)*wall.nz>0.3 then return false end
local eH=moves.wallrun
if eH.chain>=(dm.chain or 1)then return false end
if eH.clock-eH.leftAt<moves.WALLRUN_AGAIN
and moves.same_wall(wall,eH.lastNx,eH.lastNz,eH.lastD)then
return false
end
return true
end
local function cY(m,wall)
local g_,g0=sins(m.faceAngle.y+0x4000),coss(m.faceAngle.y+0x4000)return(g_*-wall.nx+g0*-wall.nz)>0 and 1 or 2
end
moves.wall_side=cY
function moves.try_wallrun(m)if ae==nil or m==nil or m.playerIndex~=0 then return false end
local cT=moves.wallrun
cT.clock=cT.clock+1
if not aJ(m)then cT.chain=0 return false end
local dn=moves.stop("wallrun")if dn==nil or dn.frames==nil then return false end
if not aK[OF.act.of(m)]then return false end
local here=m.pos.y
if OF.util.asks(OF.gravplayer,"local_pos")then
local _,y=OF.gravplayer.local_pos(m)here=y
end
if here-(m.floorHeight or-11000)<moves.WALLRUN_CLEAR then return false end
local wall=moves.wall_beside(m)if not moves.wallrun_takes(m,wall,dn)then return false end
local tx,tz=-wall.nz,wall.nx
local dx,dz=sins(m.faceAngle.y),coss(m.faceAngle.y)if tx*dx+tz*dz<0 then tx,tz=-tx,-tz end
local speed=math.max(tonumber(m.forwardVel)or 0,dn.speed)if speed>64 then speed=64 end
m.faceAngle.y=aa(tx,tz)
local f4=cY(m,wall)set_mario_action(m,ae,f4)if OF.act.of(m)~=ae then return false end
cT.chain=cT.chain+1
cT.nx,cT.nz,cT.d=wall.nx,wall.nz,bO(wall)cT.speed=speed
cT.height=here
m.vel.y=0
mario_set_forward_vel(m,speed)return true
end
local function al(m)
local dM=moves.wallrun
dM.leftAt=dM.clock
dM.lastNx,dM.lastNz,dM.lastD=dM.nx or 0,dM.nz or 0,dM.d or 0
end
function moves.wallrun_lean(f5)return(f5==1)and moves.WALLRUN_LEAN or-moves.WALLRUN_LEAN
end
moves.WALLRUN_CLOSER=24
local function a4(m)
local cZ=m.marioObj~=nil and m.marioObj.header~=nil and m.marioObj.header.gfx or nil
if cZ==nil or cZ.angle==nil then return end
cZ.angle.z=moves.wallrun_lean(m.actionArg)if cZ.pos~=nil and m.faceAngle~=nil then
local eI=(m.actionArg==1)and 0x4000 or-0x4000
local yaw=m.faceAngle.y+eI
cZ.pos.x=m.pos.x+sins(yaw)*moves.WALLRUN_CLOSER
cZ.pos.z=m.pos.z+coss(yaw)*moves.WALLRUN_CLOSER
end
if moves.wear~=nil then
local frame=math.floor((m.actionTimer or 0)*math.max(36,m.forwardVel or 36)/40)moves.wear(m,(m.actionArg==1)and moves.CLIP.runL or moves.CLIP.runR,frame)end
end
local function bg(m)if m==nil then return false end
local bP=T(m,"wallrun")if bP==nil or bP.frames==nil then
if m.playerIndex==0 then set_mario_action(m,ACT_FREEFALL,0)end
return false
end
set_character_animation(m,CHAR_ANIM_RUNNING)m.actionTimer=m.actionTimer+1
if m.playerIndex~=0 then
perform_air_step(m,0)a4(m)return false
end
local a5=moves.wallrun
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then
al(m)
local g1=(a5.nx or 0)*0.6+sins(m.faceAngle.y)*0.8
local g2=(a5.nz or 0)*0.6+coss(m.faceAngle.y)*0.8
m.faceAngle.y=aa(g1,g2)set_mario_action(m,ACT_WALL_KICK_AIR,0)m.vel.y=bP.hop
mario_set_forward_vel(m,math.max(a5.speed or bP.speed,30))return false
end
if OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED)or m.actionTimer>bP.frames then
al(m)set_mario_action(m,ACT_FREEFALL,0)return false
end
local ev=moves.WALLRUN_RAY+20
local wall=az(m,-(a5.nx or 0)*ev,-(a5.nz or 0)*ev)if wall==nil or wall.nx*(a5.nx or 0)+wall.nz*(a5.nz or 0)<moves.WALLRUN_BEND then
al(m)set_mario_action(m,ACT_FREEFALL,0)return false
end
if not moves.same_wall(wall,a5.nx or 0,a5.nz or 0,a5.d or 0)then
local fw,fx=-wall.nz,wall.nx
if fw*sins(m.faceAngle.y)+fx*coss(m.faceAngle.y)<0 then fw,fx=-fw,-fx end
m.faceAngle.y=aa(fw,fx)a5.nx,a5.nz,a5.d=wall.nx,wall.nz,bO(wall)end
local speed=a5.speed or bP.speed
local f6=(a5.height or m.pos.y)-m.pos.y
m.vel.y=math.max(-moves.WALLRUN_HOLD,math.min(moves.WALLRUN_HOLD,f6))m.forwardVel=speed
m.vel.x=sins(m.faceAngle.y)*speed-(a5.nx or 0)*moves.WALLRUN_HUG
m.vel.z=coss(m.faceAngle.y)*speed-(a5.nz or 0)*moves.WALLRUN_HUG
m.peakHeight=m.pos.y
if m.actionTimer%4==0 and PARTICLE_DUST~=nil then
m.particleFlags=(m.particleFlags or 0)|PARTICLE_DUST
end
if m.actionTimer%6==1 and SOUND_ACTION_TERRAIN_STEP~=nil then
OF.util.optional("play_sound",nil,SOUND_ACTION_TERRAIN_STEP,m.marioObj~=nil and m.marioObj.header.gfx.cameraToObject or nil)end
local step=perform_air_step(m,0)if step==AIR_STEP_LANDED then
al(m)set_mario_action(m,ACT_FREEFALL_LAND,0)return false
end
if step==AIR_STEP_HIT_WALL then
al(m)mario_set_forward_vel(m,0)set_mario_action(m,ACT_AIR_HIT_WALL,0)return false
end
a4(m)return false
end
moves.act_wallrun=bg
moves.CAP_PACKET="mvcap"moves.CAP_OUT=10
moves.CAP_BACK=60
moves.CAP_HOME=90
moves.CAP_LIFE=300
moves.CAP_FEET=70
moves.CAP_HIT=70
moves.CAP_SWEEP=40
moves.CAP_TRIPLE=69
moves.CAP_DIVE_REACH=900
moves.CAP_DIVE_CONE=0x3000
moves.CAP_DIVE_SPEED=52
moves.CAP_FLING_REACH=1600
moves.CAP_FLING_SPEED=64
moves.caps=moves.caps or{}moves.capSeq=moves.capSeq or 0
moves.capJumpReady=true
local dp={"E_MODEL_MARIOS_CAP","E_MODEL_LUIGIS_CAP","E_MODEL_TOADS_CAP","E_MODEL_WALUIGIS_CAP","E_MODEL_WARIOS_CAP"}
local function dN(dq)
local np=gNetworkPlayers~=nil and gNetworkPlayers[dq]or nil
local which=np~=nil and(tonumber(np.overrideModelIndex)or tonumber(np.modelIndex))or 0
local model=_G[dp[(which or 0)+1]or""]if type(model)~="number"then model=E_MODEL_MARIOS_CAP end
return model
end
local function ab()return OF.util.optional("network_global_index_from_local",0,0)or 0
end
local function bl(dO)if dO==ab()then return 0 end
local i=OF.util.optional("network_local_index_from_global",nil,dO)if type(i)~="number"or i<=0 or i>=(MAX_PLAYERS or 16)then return nil end
return i
end
moves.CAP_ORBIT=150
moves.CAP_ORBIT_TURN=0x1000
function moves.cap_vec(f,x,y,z)if f==nil or f==0 or OF.gravaxes==nil or not OF.gravaxes.valid(f)then return x,y,z end
return OF.gravaxes.to_world(f,x,y,z)end
local aI=moves.cap_vec
function moves.cap_step(J,a6)J.t=J.t+1
if J.t>moves.CAP_LIFE then return false end
if J.phase=="orbit"then
if a6==nil then return false end
J.orbit=(J.orbit or 0)+1
local a=J.yaw+J.orbit*moves.CAP_ORBIT_TURN
local r=moves.CAP_ORBIT*math.min(1,J.orbit/5)
local g3,g4,oz=aI(J.f,sins(a)*r,60,coss(a)*r)J.x,J.y,J.z=a6.x+g3,a6.y+g4,a6.z+oz
if J.orbit*moves.CAP_ORBIT_TURN>=0x20000 then J.phase="back"end
return true
end
if J.phase=="out"then
local share=J.t/moves.CAP_OUT
if share>=1 then share=1 end
local ew=1-(1-share)*(1-share)
local dx,dy,dz=aI(J.f,sins(J.yaw)*J.range*ew,0,coss(J.yaw)*J.range*ew)J.x,J.y,J.z=J.x0+dx,J.y0+dy,J.z0+dz
if share>=1 then J.phase,J.held="hover",0 end
return true
end
if J.phase=="hover"then
J.held=J.held+1
if J.held>=J.hover then J.phase="back"end
return true
end
if a6==nil then return false end
local g5,g6,g7=aI(J.f,0,60,0)
local dx,dy,dz=a6.x+g5-J.x,a6.y+g6-J.y,a6.z+g7-J.z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)if d<moves.CAP_HOME then return false end
local s=math.min(moves.CAP_BACK,d)/d
J.x,J.y,J.z=J.x+dx*s,J.y+dy*s,J.z+dz*s
return true
end
moves.CAP_OPAQUE=255
moves.CAP_SCALE=1.25
function moves.cap_dress(o,dP)if o==nil then return end
o.oOpacity=moves.CAP_OPAQUE
if dP~=nil then o.globalPlayerIndex=dP end
end
local function dr(c_,dt,fa)if OF.util.asks(OF.slots,"spawn_non_sync")and type(id_bhvStaticObject)=="number"then
c_.obj=OF.slots.spawn_non_sync(id_bhvStaticObject,dN(dt),c_.x,c_.y,c_.z,function(o)o.oFlags=0
moves.cap_dress(o,fa)
OF.util.optional("obj_scale",nil,o,moves.CAP_SCALE)if o.header~=nil and o.header.gfx~=nil then
o.header.gfx.skipInViewCheck=true
end
end)if c_.obj~=nil and OF.util.asks(OF.warp,"land_leave")then OF.warp.land_leave(c_.obj)end
end
end
local function av(dQ)
local fc=moves.caps[dQ]if fc==nil then return end
if OF.util.owns(fc.obj)then
OF.util.optional("obj_mark_for_deletion",nil,fc.obj)end
moves.caps[dQ]=nil
end
moves.cap_gone=av
function moves.cap_start(bz,x,y,z,yaw,fy,fz,seq,f)av(bz)
local fd={x0=x,y0=y,z0=z,x=x,y=y,z=z,yaw=yaw,range=fy,hover=fz,t=0,phase="out",held=0,seq=seq,hits={},hitMe=false,f=f}moves.caps[bz]=fd
local bA=bl(bz)if bA~=nil then dr(fd,bA,bz)end
return fd
end
function moves.cap_frame(m)
local g8=OF.gravplayer
if m==nil or g8==nil or type(g8.frame_of)~="function"then return 0 end
return g8.frame_of(m.playerIndex or 0)or 0
end
function moves.throw_cap(m)if m==nil or m.playerIndex~=0 or m.pos==nil then return false end
local bQ=moves.stop("cap")if bQ==nil or bQ.range==nil then return false end
local me=ab()if moves.caps[me]~=nil then return false end
if not OF.util.has_flag(m.flags or 0,MARIO_CAP_ON_HEAD or 0x10)then return false end
local yaw=m.faceAngle.y
local f=moves.cap_frame(m)
local px,py,pz=m.pos.x,m.pos.y,m.pos.z
if f~=0 and OF.util.asks(OF.gravcollide,"active_for")and OF.gravcollide.active_for(m)then px,py,pz=aI(f,px,py,pz)end
local g9,ha,hb=aI(f,sins(yaw)*50,70,coss(yaw)*50)
local x,y,z=px+g9,py+ha,pz+hb
local bB=bQ.range
local rx,ry,rz=aI(f,sins(yaw)*bB,0,coss(yaw)*bB)
local bR=OF.util.optional("collision_find_surface_on_ray",nil,x,y,z,rx,ry,rz)if bR~=nil and bR.surface~=nil and bR.hitPos~=nil then
local gB,hy,gC=bR.hitPos.x-x,bR.hitPos.y-y,bR.hitPos.z-z
if f==0 then hy=0 end
bB=math.max(math.sqrt(gB*gB+hy*hy+gC*gC)-40,0)end
moves.capSeq=(moves.capSeq+1)%1000
local spin=bQ.spin==true and moves.spin_armed()
local fQ=moves.cap_start(me,x,y,z,yaw,bB,bQ.hover,moves.capSeq,f)if spin then fQ.phase,fQ.orbit="orbit",0 end
moves.capThrowAt[me]={t=moves.clock,spin=spin}if OF.util.asks(OF.sounds,"play_from")and m.marioObj~=nil then
local dR=_G["SOUND_ACTION_THROW"]or _G["SOUND_MARIO_PUNCH_HOO"]if type(dR)=="number"then OF.sounds.play_from(m.marioObj,dR)end
end
if OF.util.asks(OF.util,"send_all")then
OF.util.send_all({ofp=moves.CAP_PACKET,w=spin and"s"or"t",g=me,s=moves.capSeq,x=math.floor(x),y=math.floor(y),z=math.floor(z),a=yaw%0x10000,r=math.floor(bB),h=bQ.hover,f=f~=0 and f or nil})end
return true
end
function moves.hear_cap(data)if type(data)~="table"or data.ofp~=moves.CAP_PACKET then return false end
local aL=tonumber(data.g)if aL==nil or aL==ab()then return false end
if data.w=="b"then
local fR=moves.caps[aL]if fR~=nil and fR.seq==tonumber(data.s)then av(aL)end
return true
end
local x,y,z=tonumber(data.x),tonumber(data.y),tonumber(data.z)
local yaw,cb,cc=tonumber(data.a),tonumber(data.r),tonumber(data.h)if x==nil or y==nil or z==nil or yaw==nil or cb==nil or cc==nil then
return false
end
cb=OF.util.clamp(cb,0,1000)cc=OF.util.clamp(cc,0,90)
local bC=bl(aL)if bC==nil or not OF.groups.beside(bC)then return false end
local f=math.tointeger(tonumber(data.f)or 0)or 0
if f<0 or f>5 then f=0 end
local fS=moves.cap_start(aL,x,y,z,yaw,cb,cc,tonumber(data.s),f)if data.w=="s"then fS.phase,fS.orbit="orbit",0 end
moves.capThrowAt[aL]={t=moves.clock,spin=data.w=="s"}return true
end
local function cr(m,a7,a8,fe)
local dx,dz=m.pos.x-a8.x,m.pos.z-a8.z
local f7=dx*dx+dz*dz
local ff=m.pos.y-a8.y
local dS=a7==ab()and m.action==ACT_DIVE and a8.dived==true
if aJ(m)and((m.vel.y or 0)<0 or dS)and moves.capJumpReady
and a8.t>=4 and f7<moves.CAP_FEET*moves.CAP_FEET
and ff>(dS and-110 or-30)and ff<60 then
moves.capJumpReady=false
set_mario_action(m,ACT_TRIPLE_JUMP,0)m.vel.y=math.max((fe~=nil and fe.bounce)or 56,moves.CAP_TRIPLE)if OF.util.asks(OF.sounds,"play_from")and m.marioObj~=nil then
local ex=_G["SOUND_GENERAL_BOING1"]if type(ex)=="number"then OF.sounds.play_from(m.marioObj,ex)end
end
if a7==ab()then
av(a7)if OF.util.asks(OF.util,"send_all")then
OF.util.send_all({ofp=moves.CAP_PACKET,w="b",g=a7,s=a8.seq})end
end
return true
end
if a7==ab()or a8.hitMe then return false end
local f8=OF.powerups
if f8==nil or type(f8.body_apart)~="function"or type(f8.ball_may_touch)~="function"or type(f8.knock_over)~="function"then
return false
end
if f8.body_apart(m,a8.x,a8.y,a8.z)<moves.CAP_HIT*moves.CAP_HIT
and f8.ball_may_touch(m)then
a8.hitMe=true
f8.knock_over(m)return true
end
return false
end
local function cU(bW)
local fB=OF.powerups
if fB==nil or type(fB.each_enemy)~="function"or type(fB.strike)~="function"then
return 0
end
if type(fB.flowers_stand_down)=="function"and fB.flowers_stand_down()then return 0 end
local dT=ATTACK_KICK_OR_TRIP
if type(dT)~="number"then return 0 end
local bD=0
fB.each_enemy(function(object)if bW.hits[object]then return end
if fB.touches(object,bW.x,bW.y,bW.z,moves.CAP_SWEEP)and fB.may_hit_enemy(object)then
bW.hits[object]=true
fB.strike(object,dT)bD=bD+1
end
end)if bD>0 and bW.phase~="back"and bW.phase~="orbit"then bW.phase="back"end
return bD
end
function moves.caps_update()if next(moves.caps)==nil then return end
local me=ab()
local m=gMarioStates[0]
local f9=moves.stop("cap")for aC,aG in pairs(moves.caps)do
local aH=bl(aC)
local c0=aH~=nil and gMarioStates[aH]or nil
if c0==nil or(aH~=0 and not OF.groups.beside(aH))then
av(aC)elseif not moves.cap_step(aG,c0.pos)then
av(aC)else
local o=aG.obj
if o~=nil and o.activeFlags~=0 then
aG.spin=((aG.spin or 0)+0x1800)%0x10000
moves.cap_dress(o,aC)o.oPosX,o.oPosY,o.oPosZ=aG.x,aG.y,aG.z
o.oFaceAngleYaw=aG.spin
local cs=o.header~=nil and o.header.gfx or nil
if cs~=nil then
cs.pos.x,cs.pos.y,cs.pos.z=aG.x,aG.y,aG.z
cs.angle.x,cs.angle.y,cs.angle.z=0,aG.spin,0
end
end
if aC==me then cU(aG)end
if aC==me and m~=nil and m.pos~=nil then
moves.cap_fling(m,aG)moves.cap_dive(m,aG)end
if m~=nil and m.pos~=nil and moves.caps[aC]~=nil then
cr(m,aC,aG,f9)end
end
end
end
function moves.cap_fling(m,bE)if m==nil or bE==nil or m.playerIndex~=0 or bE.flung then return false end
local ct=moves.stop("capbounce")if ct==nil or ct.button==nil then return false end
if not moves.capJumpReady or bE.phase=="back"or bE.phase=="orbit"or(bE.t or 0)<4 then
return false
end
local pad=m.controller
if pad==nil or not OF.util.has_flag(pad.buttonPressed or 0,ct.button)then return false end
local fT=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)if ct.air and not fT then return false end
local a=OF.act.of(m)or 0
if OF.util.has_flag(a,ACT_FLAG_SWIMMING_OR_FLYING or 0)or OF.util.has_flag(a,ACT_FLAG_INVULNERABLE or 0)or OF.util.has_flag(a,ACT_FLAG_INTANGIBLE or 0)or m.heldObj~=nil then
return false
end
local dx,dz=bE.x-m.pos.x,bE.z-m.pos.z
local ga=math.sqrt(dx*dx+dz*dz)if ga>moves.CAP_FLING_REACH then return false end
if OF.util.asks(OF.input,"take")then OF.input.take(m,ct.button)end
bE.dived,bE.flung=true,true
m.faceAngle.y=aa(dx,dz)set_mario_action(m,ACT_DIVE,0)if not fT then m.pos.y=m.pos.y+4 end
if OF.util.asks(OF.sounds,"play_from")and m.marioObj~=nil then
local dU=_G["SOUND_ACTION_SPIN"]or _G["SOUND_MARIO_HOOHOO"]if type(dU)=="number"then OF.sounds.play_from(m.marioObj,dU)end
end
return true
end
function moves.cap_dive(m,aW)if m==nil or aW==nil or m.playerIndex~=0 or m.action~=ACT_DIVE then
if aW~=nil then aW.dived,aW.flung=nil,nil end
return false
end
if not moves.capJumpReady or aW.phase=="back"or aW.phase=="orbit"then return false end
local dx,dy,dz=aW.x-m.pos.x,(aW.y+20)-m.pos.y,aW.z-m.pos.z
local du=math.sqrt(dx*dx+dz*dz)
local fC=aW.flung and moves.CAP_FLING_REACH or moves.CAP_DIVE_REACH
if du>fC or du<1 then return false end
local yaw=aa(dx,dz)if not aW.dived then
local off=((yaw-(m.faceAngle.y or 0)+0x8000)%0x10000)-0x8000
if math.abs(off)>moves.CAP_DIVE_CONE then return false end
aW.dived=true
end
local most=aW.flung and moves.CAP_FLING_SPEED or moves.CAP_DIVE_SPEED
local speed=math.min(most,du)m.faceAngle.y=yaw
mario_set_forward_vel(m,speed)
local frames=math.max(1,du/most)m.vel.y=OF.util.clamp(dy/frames,-40,40)return true
end
function moves.cap_off_head(m)if m==nil or next(moves.caps)==nil then return false end
local gD=gNetworkPlayers~=nil and gNetworkPlayers[m.playerIndex]or nil
if gD==nil or moves.caps[gD.globalIndex]==nil then return false end
if m.marioBodyState~=nil and MARIO_HAS_DEFAULT_CAP_OFF~=nil then
m.marioBodyState.capState=MARIO_HAS_DEFAULT_CAP_OFF
end
return true
end
local aY=nil
function moves.cap_door(m)if m==nil or m.playerIndex~=0 then return false end
if aY==nil then
aY={}for _,fg in ipairs({ACT_PUNCHING,ACT_MOVE_PUNCHING,ACT_JUMP_KICK,aD})do
aY[fg]=true
end
end
if not aY[OF.act.of(m)]or m.actionArg==9 then return false end
if moves.b_refused()then return false end
return moves.throw_cap(m)end
moves.HOMING_HOLD=8
moves.HOMING_LIFT=14
moves.HOMING_LIFTING=8
moves.HOMING_MOST=90
moves.HOMING_WAIT=60
moves.HOMING_BOUNCE=62
moves.HOMING_FALL=2.5
moves.HOMING_BODY=70
moves.HOMING_FOLLOW=30
moves.HOMING_SLACK=12
moves.HOMING_TOUCH=120
moves.HOMING_TOUCH_PLAYER=50
moves.HOMING_LOOK=3
moves.HOMING_FREE=10
moves.HOMING_RAYS=8
moves.HOMING_KEEP=8
moves.HOMING_AIM=3
moves.HOMING_STICKY=0.8
moves.HOMING_STICK_DEAD=8
moves.homing=moves.homing or{held=0,seen={},target=nil,hit={},chain=0}
local aS={}for _,name in ipairs({"ACT_PUNCHING","ACT_MOVE_PUNCHING","ACT_JUMP_KICK","ACT_IDLE","ACT_WALKING","ACT_JUMP","ACT_DOUBLE_JUMP","ACT_FREEFALL","ACT_DECELERATING","ACT_BRAKING","ACT_DIVE","ACT_LONG_JUMP","ACT_TRIPLE_JUMP","ACT_WALL_KICK_AIR","ACT_SIDE_FLIP","ACT_BACKFLIP"})do
local dV=_G[name]if type(dV)=="number"then aS[dV]=true end
end
if aD~=nil then aS[aD]=true end
function moves.homing_dash(cu)if cu==nil or cu.range==nil or(cu.speed or 0)<=0 then return moves.HOMING_SLACK end
return math.ceil(cu.range/cu.speed)+moves.HOMING_SLACK
end
local function dv(m,x,y,z)
local sx,sy,sz=m.pos.x,m.pos.y+80,m.pos.z
local fh=OF.util.optional("collision_find_surface_on_ray",nil,sx,sy,sz,x-sx,y-sy,z-sz)return fh==nil or fh.surface==nil
end
function moves.homing_aim(m)if m==nil then return nil end
if(tonumber(m.intendedMag)or 0)>=moves.HOMING_STICK_DEAD and m.intendedYaw~=nil then
return m.intendedYaw
end
local cv=gLakituState
if cv~=nil and cv.pos~=nil and cv.focus~=nil then
local gb,gc=cv.focus.x-cv.pos.x,cv.focus.z-cv.pos.z
if gb*gb+gc*gc>1 then return aa(gb,gc)end
end
return m.faceAngle~=nil and m.faceAngle.y or nil
end
local function ag(t)if t==nil then return nil end
return t.obj or("p"..tostring(t.index))end
function moves.homing_targets(m,ey)
local found={}if m==nil or m.pos==nil then return found end
local fD=ey*ey
local gv=OF.powerups
local yaw=moves.homing_aim(m)
local gd,gE
if yaw~=nil then
local r=yaw*math.pi/0x8000
gd,gE=math.sin(r),math.cos(r)end
local bX=ag(moves.homing.target)
local near={}
local function cw(entry)
local dx,dy,dz=entry.x-m.pos.x,entry.y-(m.pos.y+80),entry.z-m.pos.z
entry.d=dx*dx+dy*dy+dz*dz
if entry.d>=fD then return end
local score=math.sqrt(entry.d)if gd~=nil then
local fi=math.sqrt(dx*dx+dz*dz)
local gF=fi>1 and(dx*gd+dz*gE)/fi or 1
score=score*(1+moves.HOMING_AIM*(1-gF)/2)end
if bX~=nil and ag(entry)==bX then
score=score*moves.HOMING_STICKY
end
entry.score=score
near[#near+1]=entry
end
if gv~=nil and type(gv.each_enemy)=="function"then
gv.each_enemy(function(object)
local h=math.max(tonumber(object.hitboxHeight)or 0,tonumber(object.hurtboxHeight)or 0)cw({obj=object,x=object.oPosX or 0,y=(object.oPosY or 0)-(tonumber(object.hitboxDownOffset)or 0)+h/2,z=object.oPosZ or 0})end)end
local fj=gv~=nil and type(gv.room_is_fighting)=="function"and gv.room_is_fighting()if fj then
for i=1,(MAX_PLAYERS or 16)-1 do
local them=gMarioStates[i]if them~=nil and them.pos~=nil and OF.groups.beside(i)and(tonumber(them.invincTimer)or 0)==0 then
cw({index=i,x=them.pos.x,y=them.pos.y+80,z=them.pos.z})end
end
end
if#near>1 then table.sort(near,function(a,b)return a.score<b.score end)end
local ee=0
for _,entry in ipairs(near)do
if#found>=moves.HOMING_KEEP or ee>=moves.HOMING_RAYS then break end
ee=ee+1
if dv(m,entry.x,entry.y,entry.z)then found[#found+1]=entry end
end
return found
end
local function aM(t)if t==nil then return false end
if t.obj~=nil then return t.obj.activeFlags~=0 end
local them=gMarioStates[t.index or-1]return them~=nil and OF.groups.beside(t.index)end
local function a0(t)if t.obj~=nil then
local o=t.obj
local h=math.max(tonumber(o.hitboxHeight)or 0,tonumber(o.hurtboxHeight)or 0)return o.oPosX or 0,(o.oPosY or 0)-(tonumber(o.hitboxDownOffset)or 0)+h/2,o.oPosZ or 0
end
local them=gMarioStates[t.index]return them.pos.x,them.pos.y+80,them.pos.z
end
function moves.homing_pick()
local gG=moves.homing
for _,t in ipairs(gG.seen)do
if not gG.hit[ag(t)]and aM(t)then return t end
end
return nil
end
local function ge(m,gf)
local gH=moves.homing
if m.actionTimer%moves.HOMING_LOOK==1 or m.actionTimer<=1 then
gH.seen=moves.homing_targets(m,gf.range)end
gH.target=moves.homing_pick()end
local function fk(m,hc)
local gI=moves.homing
gI.target=moves.homing_pick()set_mario_action(m,aE,gI.target~=nil and 1 or 0)end
function moves.try_homing(m)if O==nil or m==nil or m.playerIndex~=0 then return false end
local dW=moves.homing
local ef=moves.stop("homing")
local pad=m.controller
local gg=pad~=nil and OF.util.has_flag(pad.buttonDown or 0,B_BUTTON or 0x4000)if ef==nil or ef.range==nil or not gg then
dW.held=0
return false
end
dW.held=dW.held+1
if OF.act.of(m)==O or OF.act.of(m)==aE then return false end
if dW.held~=moves.HOMING_HOLD then return false end
if not aS[OF.act.of(m)]or m.heldObj~=nil or moves.b_refused()then return false end
dW.hit,dW.seen,dW.target={},{},nil
dW.chain=ef.chain
set_mario_action(m,O,0)return OF.act.of(m)==O
end
local function bF(m)if m==nil then return false end
local cx=T(m,"homing")if cx==nil or cx.range==nil then
if m.playerIndex==0 then set_mario_action(m,ACT_FREEFALL,0)end
return false
end
m.actionTimer=m.actionTimer+1
aB(m)if m.flags~=nil and MARIO_KICKING~=nil then m.flags=m.flags|MARIO_KICKING end
if m.playerIndex~=0 then
perform_air_step(m,0)return false
end
local gJ=moves.homing
mario_set_forward_vel(m,(m.forwardVel or 0)*0.8)if m.actionArg==0 then
if m.actionTimer<=moves.HOMING_LIFTING then
m.vel.y=moves.HOMING_LIFT
else
m.vel.y=0
end
else
m.vel.y=math.max((m.vel.y or 0)-moves.HOMING_FALL,-50)end
m.peakHeight=m.pos.y
if moves.homing_contact(m)then return false end
ge(m,cx)
local pad=m.controller
local gh=pad~=nil and OF.util.has_flag(pad.buttonDown or 0,B_BUTTON or 0x4000)if m.actionArg==0 then
if not gh or m.actionTimer>=moves.HOMING_MOST then
fk(m,cx)return false
end
else
if OF.util.has_flag(m.input or 0,INPUT_B_PRESSED)and gJ.chain>0
and gJ.target~=nil and not moves.b_refused()then
fk(m,cx)return false
end
if m.actionTimer>=moves.HOMING_WAIT then
set_mario_action(m,ACT_FREEFALL,0)return false
end
end
local step=perform_air_step(m,0)if step==AIR_STEP_LANDED then
set_mario_action(m,ACT_FREEFALL_LAND,0)elseif step==AIR_STEP_HIT_WALL then
mario_set_forward_vel(m,0)end
return false
end
moves.act_homing=bF
local function aZ(m,t)
local fE=moves.homing
fE.hit[ag(t)]=true
fE.chain=fE.chain-1
if t.obj~=nil then
local gi=OF.powerups
if gi~=nil and type(gi.homing_strike)=="function"and type(gi.may_hit_enemy)=="function"and gi.may_hit_enemy(t.obj)and not(type(gi.flowers_stand_down)=="function"and gi.flowers_stand_down())then
gi.homing_strike(t.obj)end
end
if OF.util.asks(OF.sounds,"play_from")and m.marioObj~=nil then
local fU=_G["SOUND_ACTION_HIT"]or _G["SOUND_ACTION_HIT_2"]if type(fU)=="number"then OF.sounds.play_from(m.marioObj,fU)end
end
set_mario_action(m,O,1)m.vel.y=moves.HOMING_BOUNCE
mario_set_forward_vel(m,moves.HOMING_FOLLOW)fE.seen={}end
moves.homing_hit=aZ
function moves.homing_contact(m)if m==nil or m.playerIndex~=0 or m.pos==nil then return false end
local ft=OF.powerups
if ft==nil or type(ft.each_enemy)~="function"or type(ft.touches)~="function"or type(ft.homing_strike)~="function"then
return false
end
if type(ft.flowers_stand_down)=="function"and ft.flowers_stand_down()then return false end
local hd=moves.homing
local found=nil
local he,hf,hg=m.pos.x,m.pos.y+80,m.pos.z
ft.each_enemy(function(object)if found==nil and not hd.hit[object]and ft.touches(object,he,hf,hg,moves.HOMING_BODY)and(type(ft.may_hit_enemy)~="function"or ft.may_hit_enemy(object))then
found=object
end
end)if found==nil then return false end
aZ(m,{obj=found})return true
end
local function cy(m)if m==nil then return false end
local bS=T(m,"homing")if bS==nil or bS.range==nil then
if m.playerIndex==0 then set_mario_action(m,ACT_FREEFALL,0)end
return false
end
m.actionTimer=m.actionTimer+1
aB(m)if m.flags~=nil and MARIO_KICKING~=nil then m.flags=m.flags|MARIO_KICKING end
if m.playerIndex~=0 then
perform_air_step(m,0)return false
end
local hh=moves.homing
if moves.homing_contact(m)then return false end
local t=hh.target
if m.actionArg==1 and aM(t)then
local x,y,z=a0(t)
local dx,dy,dz=x-m.pos.x,y-(m.pos.y+80),z-m.pos.z
local d=math.sqrt(dx*dx+dy*dy+dz*dz)if d<(t.obj~=nil and moves.HOMING_TOUCH or moves.HOMING_TOUCH_PLAYER)then
aZ(m,t)return false
end
if m.actionTimer>moves.homing_dash(bS)then
set_mario_action(m,ACT_FREEFALL,0)return false
end
local s=math.min(bS.speed,d)/d
m.faceAngle.y=aa(dx,dz)m.vel.x,m.vel.y,m.vel.z=dx*s,dy*s,dz*s
m.forwardVel=math.sqrt(m.vel.x*m.vel.x+m.vel.z*m.vel.z)else
if m.actionTimer>moves.HOMING_FREE then
mario_set_forward_vel(m,bS.speed/3)set_mario_action(m,ACT_FREEFALL,0)return false
end
m.vel.y=0
mario_set_forward_vel(m,bS.speed*0.7)end
m.peakHeight=m.pos.y
local step=perform_air_step(m,0)if step==AIR_STEP_LANDED then
set_mario_action(m,ACT_FREEFALL_LAND,0)elseif step==AIR_STEP_HIT_WALL then
mario_set_forward_vel(m,0)set_mario_action(m,ACT_FREEFALL,0)end
return false
end
moves.act_leap=cy
moves.RETICLE={size=30,far=20,arm=0.5,lock=7,open=2.4,spin=0.03,pulse=0.07,other=11,edge=56,most=6,}moves.reticle=moves.reticle or{key=nil,at=0,clock=0}
local bn={x=0,y=0,z=0}
local aw={x=0,y=0,z=0}
local eJ={{1,1},{-1,1},{-1,-1},{1,-1}}
local function b8(fV,gj,gk,r,fW,turn,width,ez)
local c,sn=math.cos(turn),math.sin(turn)for pass=1,2 do
local red,green,gl=fV.colour(pass==1 and"outline"or"red")
local a=math.max(0,math.min(255,math.floor((pass==1 and ez*0.6 or ez)+0.5)))djui_hud_set_color(red,green,gl,a)
local w=pass==1 and width+2 or width
for _,k in ipairs(eJ)do
local x0,y0=k[1]*r,k[2]*r
local gK,py=gj+x0*c-y0*sn,gk+x0*sn+y0*c
local x1,y1=x0-k[1]*fW,y0
local x2,y2=x0,y0-k[2]*fW
djui_hud_render_line(gK,py,gj+x1*c-y1*sn,gk+x1*sn+y1*c,w)djui_hud_render_line(gK,py,gj+x2*c-y2*sn,gk+x2*sn+y2*c,w)end
end
fV.unrotate()end
local function eg(fl,gm,gn,d,eA,cd)fl.diamond(gm,gn,d*1.4+3,"outline",cd*0.6)fl.diamond(gm,gn,d*1.4,"red",cd)fl.diamond(gm,gn,d*0.6,eA and"ink"or"outline",eA and cd or cd*0.8)end
function moves.homing_ready(m)if m==nil then return false end
if OF.act.of(m)==aE then return true end
if OF.act.of(m)~=O then return false end
if m.actionArg==0 then return(m.actionTimer or 0)>moves.HOMING_LIFTING end
return(moves.homing.chain or 0)>0
end
function moves.render_crosshairs()
local fF=moves.reticle
if O==nil then return false end
local m=gMarioStates[0]
local fG=moves.homing
local bY=OF.hud
if m==nil or(OF.act.of(m)~=O and OF.act.of(m)~=aE)or#fG.seen==0
or OF.util.world_screen==nil or bY==nil or OF.util.menu_has_screen()then
fF.key=nil
return false
end
local fm=T(m,"homing")
local fH=fm~=nil and fm.range or 1
local sw,sh=bY.screen()
local ce=moves.RETICLE
fF.clock=fF.clock+1
local a9=ag(fG.target)if a9~=fF.key then fF.key,fF.at=a9,fF.clock end
local bG=moves.homing_ready(m)
local drawn,cz=0,0
for _,t in ipairs(fG.seen)do
local key=ag(t)
local dX=key==a9
if not fG.hit[key]and aM(t)and(dX or cz<ce.most)then
aw.x,aw.y,aw.z=a0(t)if OF.util.world_screen(aw,bn)then
local dx,dy,dz=aw.x-m.pos.x,aw.y-m.pos.y-80,aw.z-m.pos.z
local k=math.min(1,math.sqrt(dx*dx+dy*dy+dz*dz)/fH)
local eh=1-0.4*k
local x,y=bn.x,bn.y
local inside=x>=ce.edge and x<=sw-ce.edge and y>=ce.edge and y<=sh-ce.edge
if dX then
local eB=fF.clock-fF.at
local e=bY.ease.out_cubic(eB/ce.lock)
local r=ce.size+(ce.far-ce.size)*k
local turn=(1-e)*math.pi/2
if eB>ce.lock then
turn=(eB-ce.lock)*ce.spin
r=r*(1+ce.pulse*math.sin(eB*(bG and 0.3 or 0.15)))end
r=r*(1+(ce.open-1)*(1-e))
local dw=(bG and 255 or 190)*eh*(0.35+0.65*e)if not inside then
local gL,gM=math.max(ce.edge,math.min(sw-ce.edge,x)),math.max(ce.edge,math.min(sh-ce.edge,y))
local dir,ox,oy="down",0,36
if x<ce.edge then dir,ox,oy="left",-36,0
elseif x>sw-ce.edge then dir,ox,oy="right",36,0
elseif y<ce.edge then dir,ox,oy="up",0,-36 end
bY.arrow_glyph(dir,gL+ox,gM+oy,16,"red",math.max(dw,200),"chevron")x,y,r=gL,gM,r*0.7
end
b8(bY,x,y,r,r*ce.arm,turn,bG and 4 or 3,dw)eg(bY,x,y,bG and 8 or 7,bG,dw)drawn=drawn+1
elseif inside then
bY.diamond(x,y,ce.other+3,"outline",90*eh)bY.diamond(x,y,ce.other,"red",140*eh)cz=cz+1
drawn=drawn+1
end
end
end
end
return drawn>0
end
if ae~=nil then at_load("hook_mario_action",ae,{every_frame=bg})end
if O~=nil then at_load("hook_mario_action",O,{every_frame=bF})end
if aE~=nil then at_load("hook_mario_action",aE,{every_frame=cy})end
moves.HOMING_CONTACT_TYPES={"INTERACT_BOUNCE_TOP","INTERACT_BOUNCE_TOP2","INTERACT_DAMAGE","INTERACT_KOOPA","INTERACT_BULLY","INTERACT_MR_BLIZZARD","INTERACT_HIT_FROM_BELOW","INTERACT_GRABBABLE","INTERACT_SHOCK","INTERACT_SNUFIT_BULLET","INTERACT_SPINY_WALKING",}
local aj=nil
function moves.homing_allow(m,o,cA)if m==nil or o==nil or m.playerIndex~=0 then return true end
if(O==nil or OF.act.of(m)~=O)and(aE==nil or OF.act.of(m)~=aE)then return true end
if aj==nil then
aj={}for _,name in ipairs(moves.HOMING_CONTACT_TYPES)do
local v=_G[name]if type(v)=="number"then aj[v]=true end
end
end
if not aj[cA]then return true end
local gw=OF.powerups
if gw==nil or type(gw.homing_strike)~="function"then return true end
if type(gw.flowers_stand_down)=="function"and gw.flowers_stand_down()then return true end
if type(gw.may_hit_enemy)=="function"and not gw.may_hit_enemy(o)then return true end
if moves.homing.hit[o]then return false end
moves.homing_hit(m,{obj=o})return false
end
if type(hook_event)=="function"and HOOK_ALLOW_INTERACT~=nil then
hook_event(HOOK_ALLOW_INTERACT,function(m,o,cB)if moves.homing_allow(m,o,cB)==false then return false end
end,{group="FREE"})end
moves.ARG={launch=0x4D31,slide=0x4D32,kip=0x4D33,tech=0x4D34}moves.CLIP={launch="of_mv_pound_launch",runL="of_mv_wallrun_l",runR="of_mv_wallrun_r",climb="of_mv_wall_climb",burst="of_mv_dash_burst",strike="of_mv_spin_strike",whirl="of_mv_whirl",kip="of_mv_kipup",star="of_mv_trick_star",slide="of_mv_wall_slide",capGround="of_mv_cap_throw",capAir="of_mv_cap_throw_air",}
local function bo(m,name,frame)if OF.anim==nil or type(OF.anim.wear)~="function"then return false end
return OF.anim.wear(m,name,frame)==true
end
moves.wear=bo
moves.clock=moves.clock or 0
moves.capThrowAt=moves.capThrowAt or{}
local bH=at_load("allocate_mario_action",ACT_GROUP_MOVING|ACT_FLAG_MOVING|ACT_FLAG_ATTACKING)
local aO=at_load("allocate_shared_action",ACT_GROUP_AIRBORNE|ACT_FLAG_AIR)moves.WHIRL,moves.CLIMB=bH,aO
if bH~=nil then G[bH]="the whirlwind"end
if aO~=nil then G[aO]="the wall scramble"end
local function bZ(m)if m==nil then return false end
local cC=T(m,"whirl")if cC==nil or cC.frames==nil then
if m.playerIndex==0 then set_mario_action(m,ACT_IDLE,0)end
return false
end
local t=m.actionTimer
m.actionTimer=t+1
if t==0 and m.marioObj~=nil and SOUND_ACTION_SPIN~=nil then
OF.util.optional("play_sound",nil,SOUND_ACTION_SPIN,m.marioObj.header.gfx.cameraToObject)end
if MARIO_KICKING~=nil then m.flags=m.flags|MARIO_KICKING end
set_character_animation(m,CHAR_ANIM_TWIRL)if m.playerIndex==0 then
if t>=cC.frames then
mario_set_forward_vel(m,0)set_mario_action(m,ACT_IDLE,0)return false
end
m.faceAngle.y=(m.faceAngle.y+cC.turn+0x8000)%0x10000-0x8000
local ei=math.min(m.intendedMag or 0,32)/32*cC.drift
local gN=m.intendedYaw or m.faceAngle.y
m.vel.x,m.vel.z=sins(gN)*ei,coss(gN)*ei
m.forwardVel=ei
end
if t%3==0 and PARTICLE_DUST~=nil then
m.particleFlags=(m.particleFlags or 0)|PARTICLE_DUST
end
local step=OF.util.optional("perform_ground_step",nil,m)if m.playerIndex==0 and GROUND_STEP_LEFT_GROUND~=nil and step==GROUND_STEP_LEFT_GROUND then
set_mario_action(m,ACT_FREEFALL,0)return false
end
bo(m,moves.CLIP.whirl,t)return false
end
moves.act_whirl=bZ
moves.CLIMB_RAY=80
moves.CLIMB_HUG=4
moves.CLIMB_REFILL=45
moves.climbUsed=moves.climbUsed or false
local function ej()
local C=OF.cheats
if C==nil then return 1 end
return C.hoverTank or 1
end
local function cD(v)if OF.cheats~=nil then OF.cheats.hoverTank=v end
end
function moves.climb_wants_tank()return moves.setting("wallclimb","climb")~=nil
end
local bI={}for _,name in ipairs({"ACT_JUMP","ACT_DOUBLE_JUMP","ACT_TRIPLE_JUMP","ACT_LONG_JUMP","ACT_FREEFALL","ACT_WALL_KICK_AIR","ACT_SIDE_FLIP","ACT_AIR_HIT_WALL","ACT_SOFT_BONK"})do
local dY=_G[name]if type(dY)=="number"then bI[dY]=true end
end
function moves.wall_ahead(m)if m==nil or m.pos==nil then return nil end
local yaw=m.faceAngle.y
local wall=az(m,sins(yaw)*moves.CLIMB_RAY,coss(yaw)*moves.CLIMB_RAY)if wall==nil then return nil end
if sins(yaw)*wall.nx+coss(yaw)*wall.nz>-moves.WALLRUN_GLANCE then return nil end
return wall
end
function moves.try_climb(m)if aO==nil or m==nil or m.playerIndex~=0 then return false end
if moves.climbUsed then return false end
local dA=moves.stop("wallclimb")if dA==nil or dA.climb==nil then return false end
if not bI[OF.act.of(m)]then return false end
if ej()*dA.climb<4 then return false end
if not OF.util.has_flag(m.input or 0,R)then return false end
local wall=moves.wall_ahead(m)if wall==nil then return false end
local gO=m.intendedYaw or m.faceAngle.y
if sins(gO)*wall.nx+coss(gO)*wall.nz>-0.5 then return false end
m.faceAngle.y=aa(-wall.nx,-wall.nz)set_mario_action(m,aO,0)if OF.act.of(m)~=aO then return false end
moves.climbUsed=true
local gP=moves.wallrun
gP.nx,gP.nz=wall.nx,wall.nz
m.vel.y=dA.up or 20
mario_set_forward_vel(m,0)return true
end
local function b_(m)if m==nil then return false end
local bT=T(m,"wallclimb")if bT==nil or bT.climb==nil then
if m.playerIndex==0 then set_mario_action(m,ACT_FREEFALL,0)end
return false
end
local t=m.actionTimer
m.actionTimer=t+1
set_character_animation(m,CHAR_ANIM_RUNNING)if m.playerIndex~=0 then
perform_air_step(m,0)bo(m,moves.CLIP.climb,t)return false
end
local gQ=moves.wallrun
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then
set_mario_action(m,ACT_BACKFLIP,0)moves.climbLeap=m.action==ACT_BACKFLIP
return false
end
if OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED)then
set_mario_action(m,ACT_FREEFALL,0)return false
end
local left=ej()-1/bT.climb
local holding=left*bT.climb<1
if holding then left=0 end
cD(left)
local yaw=m.faceAngle.y
if az(m,sins(yaw)*moves.CLIMB_RAY,coss(yaw)*moves.CLIMB_RAY)==nil then
set_mario_action(m,ACT_FREEFALL,0)m.vel.y=28
mario_set_forward_vel(m,14)return false
end
if holding then
m.vel.y=-(bT.slide or 6)else
m.vel.y=(bT.up or 20)*(0.55+0.45*math.min(1,left*1.6))end
m.forwardVel=0
m.vel.x=-(gQ.nx or 0)*moves.CLIMB_HUG
m.vel.z=-(gQ.nz or 0)*moves.CLIMB_HUG
m.peakHeight=m.pos.y
if t%4==0 and PARTICLE_DUST~=nil then
m.particleFlags=(m.particleFlags or 0)|PARTICLE_DUST
end
if t%6==2 and SOUND_ACTION_TERRAIN_STEP~=nil and m.marioObj~=nil then
OF.util.optional("play_sound",nil,SOUND_ACTION_TERRAIN_STEP,m.marioObj.header.gfx.cameraToObject)end
local step=perform_air_step(m,0)if step==AIR_STEP_LANDED then
set_mario_action(m,ACT_FREEFALL_LAND,0)return false
end
bo(m,moves.CLIP.climb,t)return false
end
moves.act_climb=b_
moves.CLIMB_DIVE_SPEED=32
moves.climbLeap=moves.climbLeap or false
function moves.try_climb_dive(m)if not moves.climbLeap or m==nil or m.playerIndex~=0 then return false end
if m.action~=ACT_BACKFLIP then
moves.climbLeap=false
return false
end
if not OF.util.has_flag(m.input or 0,INPUT_B_PRESSED)then return false end
if moves.b_refused()then return false end
if OF.util.asks(OF.rules,"denied_move")and OF.rules.denied_move(m,ACT_DIVE)~=nil then return false end
local gR=moves.wallrun
local yaw=aa(gR.nx or 0,gR.nz or 0)if OF.util.has_flag(m.input or 0,R)and m.intendedYaw~=nil then yaw=m.intendedYaw end
moves.climbLeap=false
m.faceAngle.y=yaw
set_mario_action(m,ACT_DIVE,0)if m.action~=ACT_DIVE then return false end
mario_set_forward_vel(m,moves.CLIMB_DIVE_SPEED)return true
end
if bH~=nil then at_load("hook_mario_action",bH,{every_frame=bZ})end
if aO~=nil then at_load("hook_mario_action",aO,{every_frame=b_})end
moves.LADDER_REACH=70
moves.LADDER_SIDE=140
moves.LADDER_HOLD=40
moves.LADDER_UP=12
moves.LADDER_DOWN=18
moves.LADDER_AGAIN=20
moves.LADDER_PULL=150
moves.ladderAt=moves.ladderAt or-1000
moves.ladderRow=moves.ladderRow or nil
moves.venueClock=moves.venueClock or 0
local am=at_load("allocate_mario_action",(ACT_GROUP_AUTOMATIC or 0)|(ACT_FLAG_ON_POLE or 0x00100000)|(ACT_FLAG_STATIONARY or 0))moves.LADDER=am
if am~=nil then G[am]="the ladder"end
local bh={}for _,name in ipairs({"ACT_WALKING","ACT_IDLE","ACT_PANTING","ACT_START_CROUCHING","ACT_JUMP","ACT_DOUBLE_JUMP","ACT_TRIPLE_JUMP","ACT_LONG_JUMP","ACT_FREEFALL","ACT_WALL_KICK_AIR","ACT_SIDE_FLIP","ACT_BACKFLIP","ACT_AIR_HIT_WALL","ACT_SOFT_BONK","ACT_JUMP_LAND","ACT_FREEFALL_LAND","ACT_DOUBLE_JUMP_LAND","ACT_HOLD_JUMP","ACT_HOLD_FREEFALL"})do
local dZ=_G[name]if type(dZ)=="number"then bh[dZ]=true end
end
function moves.ladders()
local V=OF.venues
if V==nil or V.built==nil or type(V.LAYOUTS)~="table"then return nil end
local layout=V.LAYOUTS[V.built]
local rows=layout~=nil and layout.ladders or nil
if type(rows)~="table"or rows[1]==nil then return nil end
return rows
end
local function ao(row,x,z)
local gS,gT=row[5]or 0,row[6]or 0
local dx,dz=x-row[1],z-row[3]return dx*gS+dz*gT,dx*-gT+dz*gS
end
moves.ladder_frame=ao
function moves.ladder_near(m)
local rows=moves.ladders()if rows==nil or m==nil or m.pos==nil then return nil end
for _,row in ipairs(rows)do
local off,gp=ao(row,m.pos.x,m.pos.z)if off>-10 and off<=moves.LADDER_REACH+40 and math.abs(gp)<=moves.LADDER_SIDE
and m.pos.y>=row[2]-40 and m.pos.y<=row[4]-moves.LADDER_PULL-20 then
return row
end
end
return nil
end
local function aA(m,row,y)
local gq,gr=row[5]or 0,row[6]or 0
local _,dB=ao(row,m.pos.x,m.pos.z)dB=math.max(-40,math.min(40,dB))m.pos.x=row[1]+gq*moves.LADDER_HOLD-gr*dB
m.pos.z=row[3]+gr*moves.LADDER_HOLD+gq*dB
m.pos.y=y
m.faceAngle.y=aa(-gq,-gr)m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.peakHeight=y
if m.marioObj~=nil then
vec3f_copy(m.marioObj.header.gfx.pos,m.pos)vec3s_set(m.marioObj.header.gfx.angle,0,m.faceAngle.y,0)end
end
function moves.try_ladder(m)if m==nil or m.playerIndex~=0 then return false end
moves.venueClock=moves.venueClock+1
if am==nil or m.action==am then return false end
if not bh[m.action]or moves.venueClock-moves.ladderAt<moves.LADDER_AGAIN then return false end
if(m.heldObj~=nil)or(m.riddenObj~=nil)then return false end
local row=moves.ladder_near(m)if row==nil then return false end
if not OF.util.has_flag(m.input or 0,R)then return false end
local gU=m.intendedYaw or m.faceAngle.y
if sins(gU)*(row[5]or 0)+coss(gU)*(row[6]or 0)>-0.5 then return false end
moves.ladderRow=row
set_mario_action(m,am,0)if m.action~=am then return false end
aA(m,row,math.max(m.pos.y,row[2]))return true
end
local aP={x=0,y=0,z=0}
local function eK(x,y,z)if resolve_and_return_wall_collisions==nil then return false end
for _,up in ipairs({30,100})do
aP.x,aP.y,aP.z=x,y+up,z
if resolve_and_return_wall_collisions(aP,0,30)~=nil then return true end
end
return false
end
local function ad(m,fo,vy,fX)moves.ladderAt=moves.venueClock
moves.ladderRow=nil
set_mario_action(m,fo,0)if vy~=nil then m.vel.y=vy end
if fX~=nil then mario_set_forward_vel(m,fX)end
end
local function bJ(m)if m==nil then return false end
local t=m.actionTimer
set_character_animation(m,CHAR_ANIM_IDLE_HEAD_CENTER)if m.playerIndex~=0 then
bo(m,moves.CLIP.climb,m.actionState or 0)return false
end
local row=moves.ladderRow
if row==nil then
ad(m,ACT_FREEFALL)return false
end
if OF.util.has_flag(m.input or 0,INPUT_A_PRESSED)then
ad(m,ACT_BACKFLIP)return false
end
if OF.util.has_flag(m.input or 0,INPUT_Z_PRESSED)then
ad(m,ACT_FREEFALL)return false
end
m.actionTimer=t+1
local cE=0
if OF.util.has_flag(m.input or 0,R)then
local gV=m.intendedYaw or m.faceAngle.y
cE=-(sins(gV)*(row[5]or 0)+coss(gV)*(row[6]or 0))*math.min(1,(m.intendedMag or 0)/32)end
local y=m.pos.y
local moved=0
if cE>0.25 then
moved=moves.LADDER_UP*math.min(1,cE/0.8)elseif cE<-0.25 then
moved=-moves.LADDER_DOWN*math.min(1,-cE/0.8)end
y=y+moved
if y>=row[4]-moves.LADDER_PULL then
local gs,gt=row[5]or 0,row[6]or 0
local _,cF=ao(row,m.pos.x,m.pos.z)cF=math.max(-40,math.min(40,cF))moves.ladderAt=moves.venueClock
moves.ladderRow=nil
local ba=nil
local wide=moves.LADDER_SIDE+120
for _,c in ipairs({{12,cF},{12,0},{12,-100},{12,100},{-(moves.LADDER_HOLD+70),cF},{-(moves.LADDER_HOLD+130),cF},{-(moves.LADDER_HOLD+20),-wide},{-(moves.LADDER_HOLD+20),wide}})do
local lx,lz=row[1]-gs*c[1]-gt*c[2],row[3]-gt*c[1]+gs*c[2]
local top=OF.util.optional("find_floor_height",nil,lx,row[4]+60,lz)or-11000
local over=OF.util.optional("find_floor_height",nil,lx,row[4]+260,lz)or-11000
if math.abs(top-row[4])<=60 and math.abs(over-top)<=1 and not eK(lx,top,lz)then
ba={lx,top,lz}break
end
end
if ACT_LEDGE_CLIMB_FAST~=nil and ba~=nil then
local fI,fJ=ba[1]-m.pos.x,ba[3]-m.pos.z
if fI*fI+fJ*fJ<1 then fI,fJ=-gs,-gt end
m.pos.x,m.pos.y,m.pos.z=ba[1],ba[2],ba[3]m.floorHeight=ba[2]m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.y=aa(fI,fJ)m.input=m.input&~(INPUT_OFF_FLOOR or 0x0004)set_mario_action(m,ACT_LEDGE_CLIMB_FAST,0)if m.marioObj~=nil then vec3f_copy(m.marioObj.header.gfx.pos,m.pos)end
return true
end
aA(m,row,row[4]-moves.LADDER_PULL)ad(m,ACT_FREEFALL,34,18)return false
end
local floor=OF.util.optional("find_floor_height",nil,m.pos.x,y+80,m.pos.z)or-11000
if moved<0 and y<=floor+2 then
aA(m,row,floor)ad(m,ACT_IDLE)return false
end
aA(m,row,math.max(y,floor))
local frame=(m.actionState or 0)if moved>0 then frame=frame+1 elseif moved<0 then frame=frame-1 end
m.actionState=frame%0x4000
if moved~=0 and t%10==0 and SOUND_ACTION_TERRAIN_STEP~=nil and m.marioObj~=nil then
OF.util.optional("play_sound",nil,SOUND_ACTION_TERRAIN_STEP,m.marioObj.header.gfx.cameraToObject)end
bo(m,moves.CLIP.climb,m.actionState)return false
end
moves.act_ladder=bJ
moves.PAD_REACH=300
moves.PAD_UP=92
moves.PAD_AHEAD=46
moves.PAD_AGAIN=45
moves.padAt=moves.padAt or-1000
local cG={}for _,name in ipairs({"ACT_WALKING","ACT_IDLE","ACT_PANTING","ACT_BRAKING","ACT_TURNING_AROUND","ACT_FINISH_TURNING_AROUND","ACT_DECELERATING","ACT_JUMP_LAND","ACT_FREEFALL_LAND","ACT_DOUBLE_JUMP_LAND","ACT_TRIPLE_JUMP_LAND","ACT_SIDE_FLIP_LAND","ACT_LONG_JUMP_LAND","ACT_BACKFLIP_LAND","ACT_CROUCHING","ACT_CROUCH_SLIDE","ACT_DIVE_SLIDE","ACT_STOMACH_SLIDE","ACT_BUTT_SLIDE","ACT_HOLD_WALKING","ACT_HOLD_IDLE"})do
local d_=_G[name]if type(d_)=="number"then cG[d_]=true end
end
function moves.pads()
local V=OF.venues
if V==nil or V.built==nil or type(V.LAYOUTS)~="table"then return nil end
local layout=V.LAYOUTS[V.built]
local survey=layout~=nil and layout.survey or nil
local rows=type(survey)=="table"and survey.sbLaunch or nil
if type(rows)~="table"or rows[1]==nil then return nil end
return rows
end
function moves.try_launch_pad(m)if m==nil or m.playerIndex~=0 or not cG[m.action]then return false end
if moves.venueClock-moves.padAt<moves.PAD_AGAIN then return false end
local rows=moves.pads()if rows==nil then return false end
for _,p in ipairs(rows)do
local dx,dz=m.pos.x-(p[1]or 0),m.pos.z-(p[3]or 0)if math.abs(dx)<=moves.PAD_REACH and math.abs(dz)<=moves.PAD_REACH
and math.abs(m.pos.y-(p[2]or 0))<=40 then
moves.padAt=moves.venueClock
local yaw=math.floor((p[4]or 0)*0x10000/360)%0x10000
if yaw>0x7FFF then yaw=yaw-0x10000 end
m.faceAngle.y=yaw
set_mario_action(m,ACT_TRIPLE_JUMP,0)if m.action~=ACT_TRIPLE_JUMP then return false end
m.vel.y=moves.PAD_UP
mario_set_forward_vel(m,moves.PAD_AHEAD)if SOUND_GENERAL_BOING2~=nil and m.marioObj~=nil then
OF.util.optional("play_sound",nil,SOUND_GENERAL_BOING2,m.marioObj.header.gfx.cameraToObject)end
return true
end
end
return false
end
if am~=nil then at_load("hook_mario_action",am,{every_frame=bJ})end
moves.TOUCHDOWN_FRAMES=6
moves.TOUCHDOWN_KEEP=12
moves.touchdownAt=moves.touchdownAt or-1000
local cH={}for _,name in ipairs({"ACT_FREEFALL_LAND","ACT_JUMP_LAND","ACT_DOUBLE_JUMP_LAND","ACT_TRIPLE_JUMP_LAND","ACT_SIDE_FLIP_LAND","ACT_BACKFLIP_LAND","ACT_LONG_JUMP_LAND","ACT_TWIRL_LAND","ACT_HARD_BACKWARD_GROUND_KB","ACT_HARD_FORWARD_GROUND_KB"})do
local d0=_G[name]if type(d0)=="number"then cH[d0]=true end
end
moves.LANDINGS=cH
function moves.frames_to_floor(m)
local fp=-(m.vel.y or 0)if fp<=0 then return nil end
return(m.pos.y-(m.floorHeight or-11000))/fp
end
function moves.touchdown_armed()return moves.clock-(moves.touchdownAt or-1000)<=moves.TOUCHDOWN_KEEP
end
moves.SKID_DOWN=0.6
moves.SKID_WINDOW=6
moves.skidAt,moves.skidSpeed=-1000,0
moves.paintClock=moves.paintClock or{}moves.ARG_LOW,moves.ARG_HIGH=0x4D31,0x4D34
function moves.paint(m)if m==nil or OF.anim==nil then return false end
local i=m.playerIndex or 0
local fq=m.actionArg~=nil and m.actionArg>=moves.ARG_LOW and m.actionArg<=moves.ARG_HIGH
if not fq and next(moves.capThrowAt)==nil then
if OF.anim.wornBy[i]~=nil and not moves.is_custom(OF.act.of(m))and not(OF.util.asks(OF.anim,"mode_holds")and OF.anim.mode_holds(i))then
OF.anim.let_go(m)end
moves.paintClock[i]=nil
return false
end
local cV=moves.paintClock[i]if cV==nil or cV.action~=OF.act.of(m)or cV.arg~=m.actionArg then
cV={action=OF.act.of(m),arg=m.actionArg,t=0}moves.paintClock[i]=cV
else
cV.t=cV.t+1
end
local A,arg=moves.ARG,m.actionArg
local name=nil
local frame=cV.t
local gu=gNetworkPlayers~=nil and gNetworkPlayers[i]or nil
local at=gu~=nil and moves.capThrowAt[gu.globalIndex]or nil
if at~=nil and moves.clock-at.t>=16 then
moves.capThrowAt[gu.globalIndex]=nil
at=nil
end
if at~=nil and cV.t+3>=moves.clock-at.t then
frame=moves.clock-at.t
if at.spin then
name=aJ(m)and moves.CLIP.strike or moves.CLIP.whirl
ay(m,frame*0x2000)else
name=aJ(m)and moves.CLIP.capAir or moves.CLIP.capGround
end
elseif m.action==ACT_JUMP and arg==A.launch then
name=moves.CLIP.launch
elseif m.action==ACT_FREEFALL and arg==A.slide then
name=moves.CLIP.slide
elseif m.action==ACT_BACKWARD_ROLLOUT and arg==A.kip then
name=moves.CLIP.kip
elseif m.action==ACT_FORWARD_ROLLOUT and arg==A.tech then
return moves.drive_the_pose(m,math.floor(cV.t*0x10000/10))==true
end
if name~=nil and bo(m,name,frame)then return true end
if not moves.is_custom(OF.act.of(m))and OF.anim.wornBy~=nil and OF.anim.wornBy[i]~=nil
and not(OF.util.asks(OF.anim,"mode_holds")and OF.anim.mode_holds(i))then
OF.anim.let_go(m)end
return false
end
function moves.kit_update(m)if m==nil or m.playerIndex~=0 or moves.quiet()then return false end
if not aJ(m)then
moves.capJumpReady=true
moves.climbUsed=false
if moves.climb_wants_tank()and OF.cheats~=nil
and not(OF.cheats.is_on("hover")or OF.cheats.hover_on_a())then
cD(math.min(1,ej()+1/moves.CLIMB_REFILL))end
elseif moves.touchdown_armed()then
m.peakHeight=m.pos.y
end
if moves.try_climb_dive(m)then return true end
if moves.try_homing(m)then return true end
if moves.try_climb(m)then return true end
return moves.try_wallrun(m)end
function moves.build_page(panel)
local rows={}table.insert(rows,panel.label_row(OF.lang.fill("Now: @",moves.label())))table.insert(rows,panel.label_row(
OF.lang.t("How the lobby moves. A ticks the lobby's box, Z yours.")))
local b0=OF.util.asks(OF.panel,"body_reset")and panel.body_reset()or nil
table.insert(rows,panel.with_help(panel.pop_row(OF.lang.t("Reset..."),{panel.with_help(panel.gated_row("speedrun",
OF.lang.t("Everything on this page"),255,140,90,
function()
OF.util.report(moves.clear(0))if b0~=nil then OF.util.report(b0())end
panel.mark_dirty()end),
OF.lang.t("every move in the lobby's boxes and how everybody moves, back to the game's own")),panel.with_help(panel.gated_row(a2,
OF.lang.t("Your own boxes only"),255,140,90,
function()OF.util.report(moves.clear_mine_press())end),
OF.lang.t("every box of your own emptied, so the lobby's apply again")),},255,140,90),OF.lang.t("the lobby's moves back to the game's own, or only your own boxes")))if moves.round_holds()then
table.insert(rows,panel.label_row(
OF.lang.t("A round has the lobby - its own come back after it.")))end
if OF.util.asks(OF.panel,"body_rows")and OF.util.asks(OF.panel,"fold_rows")then
panel.fold_rows(rows,"How everybody moves","how fast, the speed you carry, poles and trees, and walls you pass through",panel.body_rows())end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Custom Moves")),
OF.lang.t("moves the game does not have, and what a button does - A the lobby's box, Z yours")))
local custom={}for _,row in ipairs(moves.ROWS)do
local key=row.key
local ax=moves.wanted_step(key)
local cI=ax~=row.plain
local mine=moves.mine_state(key)
local b1="speedrun"
local help=OF.util.say_buttons(OF.lang.t(row.help),true)if moves.suspended(key)then
help=OF.lang.t("put away until the round ends - your setting is kept")end
local built=panel.with_help(panel.two_box({lobbyOn=cI,mineBox=panel.mine_shown(mine,cI),name=OF.lang.t(row.name),lobbyNeed=b1,mineNeed=a2,r=255,g=255,b=255,onLobby=function()OF.util.report(moves.next_step(key))end,onMine=function()
local want=panel.next_mine_level(mine,moves.mine_step(key)-row.plain,#row.steps-row.plain,ax-row.plain)if want==nil then
OF.util.report(moves.set_mine(key,nil))return
end
OF.util.report(moves.set_mine_step(key,want+row.plain))end,}),help)
local ek=cI and OF.util.say_buttons(OF.lang.t(row.steps[ax].name),true)or nil
local ak=nil
if mine==false then ak=row.plain
elseif mine==true then ak=moves.mine_step(key)end
local el=(ak~=nil and row.steps[ak]~=nil)and OF.util.say_buttons(OF.lang.t(row.steps[ak].name),true)or nil
local d1,eM=panel.two_box_column(ek,el,mine~=nil)built=panel.level_right(built,d1~=nil,d1)built.rightMine=eM
local function c1(cJ)if cJ==nil then return OF.lang.t("follow lobby")end
local fs=row.steps[cJ]return fs~=nil and OF.util.say_buttons(OF.lang.t(fs.name),true)or tostring(cJ)end
local cK=panel.next_mine_level(mine,moves.mine_step(key)-row.plain,#row.steps-row.plain,ax-row.plain)
local a_=ax+1
if a_>#row.steps then a_=1 end
built=panel.two_slider(built,{steps=#row.steps-1,room=ax-1,mine=ak~=nil and(ak-1)or nil,mayRoom=panel.may(b1),mayMine=panel.may(a2),setRoom=function(wanted)
OF.util.report(moves.set_step(key,wanted+1,false,0))end,setMine=function(wanted)
OF.util.report(moves.set_mine_step(key,wanted+1))end,clearMine=function()OF.util.report(moves.set_mine(key,nil))end,roomNext=c1(a_),mineNext=c1(cK~=nil and(cK+row.plain)or nil),})table.insert(custom,built)end
local aT={}if X==nil or aD==nil or N==nil then
table.insert(aT,panel.label_row(
OF.lang.t("This build has no custom actions - four of these rows are off.")))elseif not moves.has_ball()then
table.insert(aT,panel.label_row(
OF.lang.t("This build cannot hold a custom pose - the roll tumbles instead.")))end
if OF.util.asks(OF.cheats,"page_rows")then
for _,r in ipairs(OF.cheats.page_rows(panel,"moves"))do
if r.heading~=true then table.insert(custom,r)end
end
end
if OF.util.asks(OF.modifiers,"two_box_row")and OF.modifiers.BY_KEY~=nil
and OF.modifiers.BY_KEY.tech~=nil then
table.insert(custom,OF.modifiers.two_box_row(panel,OF.modifiers.BY_KEY.tech))end
if OF.util.asks(OF.together,"stand_row")then
table.insert(custom,OF.together.stand_row(panel))end
local function b2(r)return string.lower(OF.util.row_key(r.confirming or r.text or""))end
table.sort(custom,function(x,y)return b2(x)<b2(y)end)for _,r in ipairs(custom)do table.insert(rows,r)end
for _,r in ipairs(aT)do table.insert(rows,r)end
if OF.util.asks(OF.cheats,"home_rows")then
for _,r in ipairs(OF.cheats.home_rows(panel,"moves"))do table.insert(rows,r)end
end
for _,r in ipairs(OF.util.asks(OF.modifiers,"build_rows")and OF.modifiers.build_rows(panel,"controls")or{})do
table.insert(rows,r)end
table.insert(rows,panel.back_row())return rows
end
hook_on_sync_table_change(gGlobalSyncTable,moves.KEY,"moves",function()if OF.util.asks(OF.guard,"repair")then OF.guard.repair(moves.KEY)end
end)hook_event(HOOK_BEFORE_SET_MARIO_ACTION,moves.substitute_move,{group="FREE",lend="of_moves.lua"})hook_event(HOOK_ON_SET_MARIO_ACTION,moves.after_set_action,{group="FREE",lend="of_moves.lua"})hook_event(HOOK_MARIO_UPDATE,moves.watch,{group="FREE",lend="of_moves.lua"})hook_event(HOOK_ON_HUD_RENDER,moves.render_crosshairs,{group="FREE",lend="of_moves.lua"})hook_event(HOOK_ON_PACKET_RECEIVE,function(data)if data==nil then return end
if data.ofp==moves.CAP_PACKET then moves.hear_cap(data)return end
if data.ofp~=moves.PACKET then return end
if not OF.util.from_host(data)then return end
if data.what=="clearmine"then
local had=moves.mine_any()moves.clear_mine()if had then
OF.notify.show("The host cleared your own move settings","info",4)end
end
end,{group="FREE"})hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.asks(OF.net,"register_action")then
OF.net.register_action(moves.ACTION,"speedrun",function(b3,x,_,z)if not OF.util.is_host()then return false,"Only the host."end
if tostring(z)=="clear"then return moves.clear(b3)end
return moves.set_step(tostring(z),tonumber(x),false,b3)end)end
local panel=OF.panel
if panel==nil or type(panel.PAGES)~="table"then return end
if panel.PAGES.moves==nil then
panel.PAGES.moves={title="Moves",tab="room",up="room",build=function()return moves.build_page(panel)end,}end
end,{group="FREE"})
OF.areaForgets=OF.areaForgets or{}
OF.areaForgets["moves caps"]=function()moves.caps={}end
hook_event(HOOK_ON_LEVEL_INIT,function()moves.crouched=0
U()moves.spinArmed=0
moves.caps={}moves.capJumpReady=true
moves.wallrun.chain=0
moves.climbUsed=false
moves.touchdownAt=-1000
moves.skidAt=-1000
moves.capThrowAt={}moves.paintClock={}moves.homing.held,moves.homing.seen,moves.homing.target=0,{},nil
end,{group="FREE",lend="of_moves.lua"})
function moves.count()
local n=0
if X~=nil then n=n+1 end
if aD~=nil then n=n+1 end
if N~=nil then n=n+1 end
if ap~=nil then n=n+1 end
if ae~=nil then n=n+1 end
if O~=nil then n=n+1 end
if aE~=nil then n=n+1 end
if moves.WHIRL~=nil then n=n+1 end
if moves.CLIMB~=nil then n=n+1 end
return n
end
