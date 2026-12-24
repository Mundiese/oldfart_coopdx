OF=OF or{}
OF.korules=OF.korules or{}
local rules=OF.korules
rules.GIANT_DAMAGE=1.5
rules.TINY_THROW=1.5
rules.METAL_THROW=0.7
rules.TEAM_DAMAGE=0.5
rules.BUNNY_JUMP=1.3
rules.KO_JUMP=1.6
rules.KO_AIR_JUMP_VEL=62
rules.SHORT_HOP=0.55
rules.SHORT_HOP_FRAMES=4
rules.JUMP_CUT_FLAG=MARIO_UNKNOWN_08 or 0x00000100
rules.HOP_BUTTONS=(A_BUTTON or 0x8000)|(X_BUTTON or 0x0040)|(Y_BUTTON or 0x0080)rules.FLOWER_EVERY=30
rules.SPILL_PER_DAMAGE=4
rules.SPILL_ROOM_BASE=40
rules.SPILL_ROOM_EACH=5
local part={}
OF.gm_ko_parts=OF.gm_ko_parts or{}table.insert(OF.gm_ko_parts,part)
local function api()return OF.gm_ko_api
end
local function fighting()
local a=api()return a~=nil and a.fighting()end
local function N(key)return OF.gamemodes.option_now(key)end
local X={}
local function ao(m,ah)if m==nil or ah==nil then return false end
if not OF.util.has_flag(m.flags or 0,ah)then
m.flags=OF.util.add_flag(m.flags or 0,ah)end
local av=MARIO_CAP_ON_HEAD or 0x00000010
if not OF.util.has_flag(m.flags or 0,av)then
m.flags=OF.util.add_flag(m.flags or 0,av)end
X[ah]=true
return true
end
local function ak(m,aa)if m==nil or aa==nil or not X[aa]then return false end
X[aa]=nil
if OF.util.has_flag(m.flags or 0,aa)then m.flags=m.flags-aa end
return true
end
rules.wear=ao
rules.unwear=ak
function rules.metal_row()return N("b")=="m"end
function rules.wing_row()return N("s")=="w"end
local function J()
local m=gMarioStates[0]for aD in pairs(X)do ak(m,aD)end
X={}end
local G=0
function part.damage_scale(ab,al)
local scale=1
if N("z")=="g"then scale=scale*rules.GIANT_DAMAGE end
if ab~=nil and al~=nil and OF.teams.in_play()and OF.teams.same(ab.playerIndex,al.playerIndex)then
scale=scale*rules.TEAM_DAMAGE
end
if scale==1 then return nil end
return scale
end
function part.weight_scale()
local scale=1
if N("z")=="t"then scale=scale*rules.TINY_THROW end
local m=gMarioStates[0]if m~=nil and OF.util.has_flag(m.flags or 0,MARIO_METAL_CAP or 0x00000004)then
scale=scale*rules.METAL_THROW
end
if scale==1 then return nil end
return scale
end
function part.update(m)if m==nil or not fighting()then return nil end
rules.short_hop(m)if rules.metal_row()then ao(m,MARIO_METAL_CAP)end
if rules.wing_row()then ao(m,MARIO_WING_CAP)end
if N("s")=="f"then
local a=api()G=G+1
if G>=rules.FLOWER_EVERY then
G=0
if a.grace()<=0 then a.set_percent(a.percent()+1)end
end
end
return nil
end
function part.stock_lost()J()G=0
return nil
end
function part.on_start()G=0
rules.shareSeen={}rules.shareAsked=nil
return nil
end
function part.cleanup()J()rules.hop=nil
G=0
rules.coinsDown=rules.coinsDown or{}
OF.util.coin_sweep(rules.coinsDown)rules.coinsDown={}rules.shareSeen={}rules.shareAsked=nil
return nil
end
local ap={}for _,aC in ipairs({ACT_JUMP,ACT_DOUBLE_JUMP,ACT_TRIPLE_JUMP,ACT_BACKFLIP,ACT_SIDE_FLIP,ACT_LONG_JUMP,ACT_WALL_KICK_AIR})do
if aC~=nil then ap[aC]=true end
end
function rules.bunny_jump(m)if m==nil or m.playerIndex~=0 or m.vel==nil then return false end
if not ap[m.action]then return false end
if OF.gamemodes.current()==nil or OF.gamemodes.current().key~="knockout"then
return false
end
if not fighting()then return false end
if(m.vel.y or 0)<=0 then return false end
if type(m.flags)=="number"then m.flags=m.flags&~rules.JUMP_CUT_FLAG end
local c=m.controller
rules.hop=nil
if m.action==ACT_JUMP and c~=nil
and((tonumber(c.buttonDown)or 0)&rules.HOP_BUTTONS)~=0 then
rules.hop=rules.SHORT_HOP_FRAMES
end
local scale=1
if m.action==ACT_JUMP then
scale=rules.KO_JUMP
elseif m.action==ACT_DOUBLE_JUMP then
m.vel.y=rules.KO_AIR_JUMP_VEL
end
if N("s")=="b"then scale=scale*rules.BUNNY_JUMP end
if scale==1 then return m.action==ACT_DOUBLE_JUMP end
m.vel.y=m.vel.y*scale
return true
end
hook_event(HOOK_ON_SET_MARIO_ACTION,function(m)rules.bunny_jump(m)end)
function rules.short_hop(m)if rules.hop==nil or m==nil or m.vel==nil then return false end
if m.action~=ACT_JUMP then
rules.hop=nil
return false
end
local c=m.controller
if c~=nil and((tonumber(c.buttonDown)or 0)&rules.HOP_BUTTONS)==0 then
rules.hop=nil
if(m.vel.y or 0)>0 then
m.vel.y=m.vel.y*rules.SHORT_HOP
return true
end
return false
end
rules.hop=rules.hop-1
if rules.hop<=0 then rules.hop=nil end
return false
end
rules.NO_TRIPLE={}
local function ai(from,to)if from~=nil and to~=nil then rules.NO_TRIPLE[from]=to end
end
ai(ACT_TRIPLE_JUMP,ACT_JUMP)ai(ACT_FLYING_TRIPLE_JUMP,ACT_JUMP)ai(ACT_SPECIAL_TRIPLE_JUMP,ACT_JUMP)ai(ACT_FLYING,ACT_FREEFALL)
function rules.no_triple(m,aw)if m==nil or m.playerIndex~=0 then return nil end
local to=rules.NO_TRIPLE[aw]if to==nil then return nil end
if OF.gamemodes.current()==nil or OF.gamemodes.current().key~="knockout"then
return nil
end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
if OF.groups~=nil and type(OF.groups.round_here)=="function"and not OF.groups.round_here()then return nil end
return to
end
hook_event(HOOK_BEFORE_SET_MARIO_ACTION,function(m,ax)return rules.no_triple(m,ax)end)rules.coinsDown={}
function rules.spill_room()
local n=math.max(1,#OF.util.connected_players())
local total=rules.SPILL_ROOM_BASE+rules.SPILL_ROOM_EACH*n
return math.max(8,math.ceil(total/n))end
function rules.spill_of(d,aE)
local want=math.floor((tonumber(d)or 0)/rules.SPILL_PER_DAMAGE)+1
return math.max(0,math.min(want,math.floor(tonumber(aE)or 0)))end
function part.hit_taken(ay)
local a=api()if a==nil or not a.on_coins()then return nil end
local az=math.max(0,a.score_of(0))
local aj=rules.spill_of(ay,az)if aj<=0 then return nil end
a.set_score(az-aj)
local m=gMarioStates[0]if m==nil or m.pos==nil then return nil end
local room=rules.spill_room()-OF.util.coin_live(rules.coinsDown)for _=1,math.min(aj,room)do
OF.util.coin_put(rules.coinsDown,m.pos.x+OF.util.random_int(-60,60),m.pos.y+120,a.flat_on()and a.LINE_Z or(m.pos.z+OF.util.random_int(-60,60)))end
return nil
end
function rules.on_coin(m,aF,ad)if m==nil or m.playerIndex~=0 then return false end
if ad~=INTERACT_COIN then return false end
local a=api()if a==nil or not a.on_coins()or not fighting()then return false end
a.set_score(math.max(0,a.score_of(0))+OF.util.coin_worth(aF))
OF.gamemodes.cue("good",nil,"smashcoin")return true
end
hook_event(HOOK_ON_INTERACT,function(m,aG,ae)rules.on_coin(m,aG,ae)end)rules.SHARE_KEY="ofKoShare"rules.shareSeen={}rules.shareAsked=nil
local O=0
local function T()
local aA=N("t")return(aA=="s"or aA=="b")and OF.teams.in_play()end
function rules.share_donor()
local a=api()if a==nil then return nil end
local best,P=nil,1
for _,entry in ipairs(OF.gamemodes.with_role(a.ROLE_FIGHT))do
local who=entry.localIndex
if who~=0 and OF.teams.same(0,who)and OF.util.can_play(who)then
local left=a.score_of(who)if left>P and entry.np~=nil then
best,P=entry,left
end
end
end
return best
end
local function am()
local np=gNetworkPlayers[0]return np~=nil and np.globalIndex or nil
end
function rules.ask_for_a_stock()
local a=api()if a==nil or not T()or not a.on_stocks()then return false end
if OF.gamemodes.role(0)~=a.ROLE_OUT or rules.shareAsked~=nil then return false end
local aq=rules.share_donor()if aq==nil then return false end
O=O+1
rules.shareAsked=O
OF.util.publish_row(0,rules.SHARE_KEY,"ask:"..tostring(aq.np.globalIndex)..":"..tostring(O))return true
end
function rules.read_the_shares()
local a=api()
local me=am()if a==nil or me==nil then return false end
for _,entry in ipairs(OF.util.connected_players())do
local who=entry.localIndex
local row=who~=0 and gPlayerSyncTable[who]or nil
local U=row~=nil and row[rules.SHARE_KEY]or""if U==nil then U=""end
if type(U)=="string"then
local first=rules.shareSeen[who]==nil
if U~=rules.shareSeen[who]then
rules.shareSeen[who]=U
local word,target,n=string.match(U,"^(%a+):(%d+):(%d+)$")if not first and tonumber(target)==me then
if word=="ask"and OF.gamemodes.role(0)==a.ROLE_FIGHT
and OF.teams.same(0,who)and OF.gamemodes.role(who)==a.ROLE_OUT
and T()and a.lend_stock()then
OF.util.publish_row(0,rules.SHARE_KEY,"give:"..tostring(entry.np~=nil and entry.np.globalIndex or-1)..":"..tostring(n))
OF.notify.show("A teammate took one of your stocks","info",4)elseif word=="give"and rules.shareAsked~=nil
and tonumber(n)==rules.shareAsked then
rules.shareAsked=nil
if a.borrow_stock()then
OF.notify.show("Back in on a teammate's stock","good",4)
OF.gamemodes.cue("good")end
end
end
end
end
end
return true
end
local R=0
function part.scenery()
local a=api()if a==nil or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
return nil
end
rules.read_the_shares()if rules.shareAsked~=nil then
R=R+1
if R>90 then rules.shareAsked=nil end
else
R=0
end
local m=gMarioStates[0]
local c=m~=nil and m.controller or nil
if c~=nil and OF.gamemodes.role(0)==a.ROLE_OUT then
local aB=tonumber(c.buttonDown)or 0
local ag=tonumber(c.buttonPressed)or 0
if OF.util.has_flag(aB,A_BUTTON)and OF.util.has_flag(aB,B_BUTTON)and(OF.util.has_flag(ag,A_BUTTON)or OF.util.has_flag(ag,B_BUTTON))then
rules.ask_for_a_stock()end
end
return nil
end
function part.out_offer()
local a=api()if a==nil or not T()or not a.on_stocks()then return nil end
if rules.share_donor()==nil then return nil end
return"A and B together borrow a teammate's stock"end
function rules.ready()return part.damage_scale~=nil and rules.on_coin~=nil
and rules.read_the_shares~=nil
end
