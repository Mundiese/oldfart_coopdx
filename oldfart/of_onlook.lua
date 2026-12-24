OF=OF or{}
OF.onlook=OF.onlook or{}
local G=OF.onlook
local function asks(t,name)return OF.util.asks(t,name)end
local function modes()return OF.gamemodes end
local function now()return(get_global_timer~=nil and get_global_timer())or 0 end
G.STORE={calm="spectateCalm",eyes="spectateEyes",mouse="spectateMouse",detail="spectateHud"}G.settings=G.settings or{calm=false,eyes=true,mouse=false,detail=1}G.DETAILS={"Full","Slim","Clean"}
function G.load_settings()if not asks(OF.util,"stored_integer")then return false end
local S=G.settings
S.calm=OF.util.stored_integer(G.STORE.calm,0)==1
S.eyes=OF.util.stored_integer(G.STORE.eyes,1)==1
S.mouse=OF.util.stored_integer(G.STORE.mouse,0)==1
local d=OF.util.stored_integer(G.STORE.detail,1)S.detail=(type(d)=="number"and d>=1 and d<=#G.DETAILS)and d or 1
return true
end
hook_event(HOOK_ON_MODS_LOADED,G.load_settings)
local function store(key,value)if asks(OF.util,"store_integer")then OF.util.store_integer(G.STORE[key],value)end
end
function G.calm()return G.settings.calm==true end
function G.set_calm(on)G.settings.calm=on==true
store("calm",on and 1 or 0)return true
end
function G.set_eyes(on)G.settings.eyes=on==true
store("eyes",on and 1 or 0)if not on and OF.spectate~=nil and OF.spectate.view=="eyes"then OF.spectate.view="chase"end
return true
end
function G.set_mouse(on)G.settings.mouse=on==true
store("mouse",on and 1 or 0)if not on then G.release_mouse()end
return true
end
function G.cycle_detail()
local S=G.settings
S.detail=(S.detail%#G.DETAILS)+1
store("detail",S.detail)G.detailSaid=now()if asks(OF.notify,"show")then
OF.notify.show("Spectator screen: @","info",2,OF.lang.t(G.DETAILS[S.detail]))end
return true
end
G.FAMILY={shellrace="racing",downhill="racing",skytumble="racing",bossrush="racing",glassbridge="racing",silverfive="racing",onoffclimb="racing",trapline="racing",tethertower="racing",vaultline="racing",plunge="racing",skyrally="racing",shooter="shooter",oitc="shooter",snd="shooter",rocketarena="shooter",gungame="shooter",infected="shooter",skyaces="shooter",knockout="shooter",shellbattle="shooter",deflect="shooter",swingback="shooter",noodlebrawl="shooter",beaconwar="shooter",koth="shooter",ctf="shooter",domination="shooter",railhaul="shooter",bounty="shooter",fuserush="shooter",oneflag="shooter",laststanding="shooter",assassins="shooter",turncoat="hidden",camohunt="hide",hideseek="hide",prophunt="hide",sardines="hide",horde="horde",turbosoccer="sports",breakthrough="sports",rimrush="sports",shellpuck="sports",football="sports",volleyball="sports",dodgeball="sports",fastbreak="sports",icehockey="sports",golf="sports",tennis="sports",bumperballs="sports",studio="studio",bank="party",blast="party",blastgrid="party",blizzard="party",bombsaway="party",bombsort="party",bombxing="party",booksquirm="party",wallrush="party",chompfever="party",coinrush="party",copsandrobbers="party",frosttag="party",crown="party",flood="party",flyguy="party",greendemon="party",lasttile="party",hexheat="party",hideballoon="party",hotpotato="party",hotrope="party",lakitu="party",lavaleave="party",line="party",drumroll="party",manhunt="party",megarampage="party",rabbitchase="party",spots="party",sumo="party",wanted="party",coilclash="party",neonwake="party",orbfeast="party",patchwork="party",balloonbrawl="party",lastspark="party",crookedhand="party",tabletop="party",molepatch="party",splitsecond="party",giltframe="party",plankpanic="party",inkrelay="party",lostlakitu="party",teeter="racing",swarmblaster="horde",}
local T={overview=true,tv=true,ball=true,eyes=true,fly=true}G.FAMILY_RULES={racing={dead="all",lobby="all",deadChat="all",views=T,predict=true},shooter={dead="team",lobby="all",deadChat="team",views=T,predict=true,killer=true},hidden={dead="all",lobby="board",deadChat="mode",predict=false,colours=false,views={overview=true,tv=true,eyes=true,fly=true},lobbyEyes=false},hide={dead="all",lobby="board",deadChat="dead",predict=false,views={overview=true,tv=true,eyes=true,fly=true}},horde={dead="all",lobby="all",deadChat="all",views=T,predict=true},party={dead="all",lobby="all",deadChat="all",views=T,predict=true},sports={dead="all",lobby="all",deadChat="all",views=T,predict=true},studio={dead="all",lobby="all",deadChat="all",views=T,predict=false},}G.STRICT={dead="living",lobby="board",deadChat="dead",predict=false,colours=false,views={tv=true}}G.OPEN={dead="all",lobby="all",deadChat="all",views=T,predict=false}
local function N()
local M=modes()if M==nil or not asks(M,"current")then return nil end
return M.current()end
local function J()
local M=modes()return M~=nil and asks(M,"is_running")and M.is_running()==true
end
function G.family_of(key)if type(key)~="string"then return nil end
if string.sub(key,1,3)=="sr-"then return"racing"end
return G.FAMILY[key]end
local ak={}
local pass,pb,pa=nil,{},{}
local function al()pb.rules,pb.ctx,pb.lead,pb.leadScore=nil
for k in pairs(pa)do pa[k]=nil end
pass=pb
end
local function ai()pass=nil end
G.open_pass,G.close_pass=al,ai
function G.rules()if pass~=nil and pass.rules~=nil then return pass.rules end
local r=G.rules_now()if pass~=nil then pass.rules=r end
return r
end
function G.rules_now()if not J()then return G.OPEN end
local mode=N()if mode==nil then return G.OPEN end
local base=G.FAMILY_RULES[G.family_of(mode.key)or""]or G.STRICT
local own=mode.spectate_rules
if type(own)~="table"then return base end
for k in pairs(ak)do ak[k]=nil end
for k,v in pairs(base)do ak[k]=v end
for k,v in pairs(own)do ak[k]=v end
return ak
end
local function inside(i)return OF.groups.plays(i)end
local function P(i)
local M=modes()return M~=nil and asks(M,"is_out")and M.is_out(i)==true
end
function G.context()if pass~=nil and pass.ctx~=nil then return pass.ctx end
local c=G.context_now()if pass~=nil then pass.ctx=c end
return c
end
function G.context_now()if not J()then return"free"end
local aU=asks(OF.spectate,"is_active")and OF.spectate.is_active()if aU and OF.groups.of(0)==OF.groups.MODE and not OF.groups.watching(0)then
return"dead"end
if not inside(0)then return"lobby"end
if P(0)then return"dead"end
if aU then return"dead"end
return"alive"end
local function U()return asks(OF.teams,"in_play")and OF.teams.in_play()==true and asks(OF.teams,"of")end
local function ah(key)for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
if inside(i)and not P(i)and OF.teams.of(i)==key
and not(i==0 and asks(OF.spectate,"is_active")and OF.spectate.is_active())then
return true
end
end
return false
end
local function a3(key)if pass==nil then return ah(key)end
local v=pa[key]if v==nil then
v=ah(key)pa[key]=v
end
return v
end
function G.shows(what,li)if li==nil or li==0 then return true end
local bt=G.context()if bt=="free"then return true end
local r=G.rules()if what=="watchers"then return r.deadChat=="all"end
if bt=="alive"and what=="body"and(r.lobby=="board"or U())then
return false
end
if not inside(li)then return true end
if bt=="lobby"then
if r.lobby=="all"then return true end
if r.lobby=="seekers"and what~="map_dot"then
local M=modes()
local role=M~=nil and asks(M,"role")and M.role(li)or nil
return type(role)=="string"and string.find(role,"seeker",1,true)~=nil
end
return false
end
if bt=="dead"then
local mode=N()
local bd=what=="body"and mode~=nil and mode.deadWatchAny==true and not P(li)if not bd and mode~=nil and type(mode.dead_sees)=="function"and mode.dead_sees(li)~=true then
return false
end
end
if r.dead=="living"and P(li)and(what=="body"or what=="map_dot")then
return false
end
if r.dead=="team"and U()then
local mine=OF.teams.of(0)if mine~=nil and mine~=""and a3(mine)then
return OF.teams.of(li)==mine
end
end
return true
end
function G.refuse_watch(cU)if G.context()=="alive"then
return OF.util.report(false,"You are playing this round - your own view only.")end
if G.context()=="lobby"then
G.open_board()return OF.util.report(false,"This round hides its players from the lobby - here is its board.")end
return OF.util.report(false,"This round keeps that player off your screen.")end
local function aL(r)if r.deadViews~=nil and G.context()=="dead"then return r.deadViews,r.deadEyes==true end
return r.views,false
end
function G.may_fly()
local b1=G.context()if b1=="free"then return true end
if b1=="lobby"and G.rules().lobby~="all"then return false end
local bu=aL(G.rules())return bu~=nil and bu.fly==true
end
function G.view_allowed(a4)if a4=="chase"then return true end
local r=G.rules()
local bw,bf=aL(r)if bw==nil or bw[a4]~=true then return false end
if a4=="eyes"then
if not(G.settings.eyes or bf)or G.calm()then return false end
if G.context()=="lobby"and r.lobbyEyes==false then return false end
end
if a4=="ball"then return G.ball_focus()~=nil end
return true
end
G.BOOK=G.BOOK or{}
local function aa(i)if not inside(i)then return false end
if P(i)then return true end
return asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(i)==true
end
function G.hear(m,bC)if m==nil or m.playerIndex==nil then return nil end
local M=modes()if M==nil or not asks(M,"state")or M.state()~=M.ACTIVE then return nil end
local r=G.rules()
local rule=r.deadChat
if rule==nil or rule=="all"or rule=="mode"then return nil end
local ax=m.playerIndex
if not aa(ax)then return nil end
local aF=not inside(0)or aa(0)if rule=="team"then
if not U()then return nil end
if ax~=0 and OF.teams.of(ax)==OF.teams.of(0)then return nil end
if ax==0 then return nil end
end
if asks(OF.secret,"hush")then
return OF.secret.hush(G.BOOK,m,bC,{livingOnly=true,readerDead=aF,word="The living do not read you until the round ends"})end
if aF then return nil end
return false
end
function G.reads(am,ay)if am==nil or ay==nil or am==ay then return true end
local M=modes()if M==nil or not asks(M,"state")or M.state()~=M.ACTIVE then return true end
local rule=G.rules().deadChat
if rule==nil or rule=="all"or rule=="mode"then return true end
if not aa(ay)then return true end
if rule=="team"then
if not U()then return true end
if OF.teams.of(ay)==OF.teams.of(am)then return true end
end
return not inside(am)or aa(am)end
function G.playing(i)return inside(i)and not aa(i)end
hook_event(HOOK_ON_CHAT_MESSAGE,function(m,bD)return G.hear(m,bD)end)
OF.chatlog=OF.chatlog or{}
OF.chatlog.FILTERS=OF.chatlog.FILTERS or{}
OF.chatlog.FILTERS.onlook=function(cu,bE)if G.hear(gMarioStates[cu],bE)==false then return false end
return nil
end
function G.ball_focus()
local mode=N()if mode==nil or not J()then return nil end
if type(mode.spectate_focus)=="function"then
local ok,x,y,z=pcall(mode.spectate_focus)if ok and type(x)=="number"then return x,y,z end
end
if mode.key=="football"and asks(OF.football,"drawn_peek")then
local ok,at=pcall(OF.football.drawn_peek)if ok and type(at)=="table"and at.x~=nil then return at.x,at.y,at.z end
end
if asks(OF.ball,"last_drawn")then
local at=OF.ball.last_drawn(3)if at~=nil then return at.x,at.y,at.z end
end
return nil
end
G.EVERY=15
G.MIN_HOLD,G.MIN_HOLD_CALM=120,180
G.MAX_HOLD,G.MAX_HOLD_CALM=420,540
G.HOT_GAP=60
G.HOT_LIFE=90
G.PAUSE=240
local D={due=0,held=0,last=nil,pause=0,hot={},hp={},score={},out={}}G.director=D
function G.note_manual()D.pause=G.PAUSE
D.held=0
return true
end
local function X(i)
local row=gPlayerSyncTable[i]return OF.util.row_score(row)end
local function bR()
local M=modes()for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local t=gMarioStates[i]if i~=0 and t~=nil then
local hp=t.health or 0
local sc=X(i)
local heat=D.hot[i]or 0
if D.hp[i]~=nil and hp<D.hp[i]-0x80 then heat=3 end
if D.score[i]~=nil and sc>D.score[i]then heat=3 end
if heat>0 then heat=math.max(0,heat-3*G.EVERY/G.HOT_LIFE)end
D.hot[i],D.hp[i],D.score[i]=heat,hp,sc
end
end
end
local function aG()
local best,ao=nil,0
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
if i~=0 and inside(i)and not P(i)and G.shows("body",i)then
local s=X(i)if s>ao then best,ao=i,s end
end
end
return best,ao
end
local function aV()if pass==nil then return aG()end
if pass.lead==nil then
local cv,cw=aG()pass.lead,pass.leadScore=cv or false,cw
end
return pass.lead or nil,pass.leadScore
end
G.leader=aV
local function family()
local mode=N()return J()and mode~=nil and G.family_of(mode.key)or nil
end
function G.interest(i)
local mode=N()if mode~=nil and type(mode.spectate_interest)=="function"and J()then
local ok,s=pcall(mode.spectate_interest,i)if ok and type(s)=="number"then return s+(D.hot[i]or 0)end
end
local bx=family()
local base=OF.spectate.interest(i)or 0
local t=gMarioStates[i]if bx=="hidden"or bx=="hide"then
local near=0
if t~=nil and t.pos~=nil then
for _,entry in ipairs(OF.util.connected_players())do
local j=entry.localIndex
local o=gMarioStates[j]if j~=0 and j~=i and o~=nil and o.pos~=nil and OF.groups.beside(j)then
local dx,dz=o.pos.x-t.pos.x,o.pos.z-t.pos.z
if dx*dx+dz*dz<800*800 then near=near+1 end
end
end
end
return base+math.min(near,2)+(D.hot[i]or 0)end
local aH=0
if bx~=nil then
local b4=aV()if b4==i then aH=aH+1 end
if bx=="sports"and t~=nil and t.pos~=nil then
local cd,by,cx=G.ball_focus()if cd~=nil then
local dx,dz=cd-t.pos.x,cx-t.pos.z
if dx*dx+dz*dz<900*900 then aH=aH+2 end
end
end
end
return base+aH+(D.hot[i]or 0)end
local function aM(i)
local ce=family()if ce=="sports"and G.view_allowed("ball")then return"ball"end
local t=gMarioStates[i]if t==nil or t.pos==nil then return nil end
local near=0
for _,entry in ipairs(OF.util.connected_players())do
local j=entry.localIndex
local o=gMarioStates[j]if j~=0 and j~=i and o~=nil and o.pos~=nil and OF.groups.beside(j)and G.shows("body",j)and not OF.spectate.is_spectating(j)then
local dx,dz=o.pos.x-t.pos.x,o.pos.z-t.pos.z
if dx*dx+dz*dz<1200*1200 then near=near+1 end
end
end
if near>=2 and G.view_allowed("overview")then return"overview"end
local v=t.forwardVel or 0
if math.abs(v)>40 and G.view_allowed("tv")then return"tv"end
return nil
end
G.pick_view=aM
function G.director_step()
local S=OF.spectate
if S.target~=D.last then D.last,D.held=S.target,0 end
D.held=D.held+1
if D.pause>0 then D.pause=D.pause-1 end
D.due=D.due-1
if D.due>0 then return false end
D.due=G.EVERY
bR()if D.pause>0 then return false end
al()
local ok,moved=pcall(G.director_pick)ai()if not ok then error(moved)end
return moved
end
function G.director_pick()
local S=OF.spectate
local bJ=S.target~=nil and OF.util.local_from_global(S.target)or nil
local bg=bJ~=nil and G.interest(bJ)or-1
local best,ag=nil,-1
for _,gi in ipairs(S.candidates())do
local cf=OF.util.local_from_global(gi)if cf~=nil and gi~=S.target then
local s=G.interest(cf)if s>ag then best,ag=gi,s end
end
end
if best==nil then return false end
local calm=G.calm()
local bF=calm and G.MIN_HOLD_CALM or G.MIN_HOLD
local bG=calm and G.MAX_HOLD_CALM or G.MAX_HOLD
local aI=OF.util.local_from_global(best)
local hot=aI~=nil and(D.hot[aI]or 0)>=2 and D.held>=G.HOT_GAP
local bK=D.held>=bF and ag>=math.max(bg,0)*1.3+1
local bS=D.held>=bG and ag>1
if bJ==nil or bK or hot or bS then
S.directorView=aI~=nil and aM(aI)or nil
S.look_at(best)D.last,D.held=best,0
return true
end
return false
end
G.REPLAY_FRAMES=8*30
function G.instant_replay()if OF.output_muted~=nil and OF.output_muted("start")then return false end
local S=OF.spectate
if S.free or S.target==nil then return false,"Watch somebody first."end
local bT=OF.util.local_from_global(S.target)if bT==nil then return false,"Watch somebody first."end
if not G.shows("replay",bT)or not G.shows("body",bT)then
return false,"This round keeps its replays to itself."end
if not asks(OF.replay,"start_watch")then return false,"There is no replay here."end
S.release()return OF.replay.start_watch(bT,G.REPLAY_FRAMES)end
G.KILLER_WINDOW=5*30
local ab={gi=nil,at=-9999,noteAt=nil}G.killer=ab
local function ap()
local note=OF.replay~=nil and OF.replay.killNote or nil
if note~=nil and note.by~=nil and(note.by~=ab.gi or note.at~=ab.noteAt)then
ab.gi,ab.at,ab.noteAt=note.by,now(),note.at
end
end
G.watch_killer=ap
function G.killer_now()if not G.rules().killer then return nil end
if ab.gi==nil or now()-ab.at>G.KILLER_WINDOW then return nil end
return ab.gi
end
local pick={gi=nil,who=nil,mode=nil}G.pick=pick
function G.may_predict()
local M=modes()if M==nil or M.state()~=M.ACTIVE then return false end
if not G.rules().predict then return false end
local b2=G.context()return b2=="dead"or b2=="lobby"end
function G.predict(cg)if not G.may_predict()then return false,"No predictions in this round."end
if pick.gi~=nil then return false,"You already picked who wins this round."end
local bU=OF.util.local_from_global(cg)if bU==nil or not inside(bU)or P(bU)then return false,"Pick somebody still playing."end
local np=gNetworkPlayers[bU]pick.gi,pick.who=cg,OF.util.name_safe(np~=nil and np.name or"?")
local mode=N()pick.mode=mode~=nil and mode.key or nil
if asks(OF.notify,"show")then OF.notify.show("Your pick to win: @","info",3,pick.who)end
return true
end
local function aZ()if pick.gi==nil then return end
local M=modes()
local won=false
if asks(M,"winners")then
for _,cy in ipairs(M.winners())do
local ch=gNetworkPlayers[cy]if ch~=nil and ch.globalIndex==pick.gi then won=true end
end
end
if asks(OF.notify,"show")then
if won then
OF.notify.show("You called it: @ won","good",4,pick.who)else
OF.notify.show("Your pick @ did not win this time","info",4,pick.who)end
end
pick.gi,pick.who,pick.mode=nil,nil,nil
end
G.boardOpen=false
function G.open_board()G.boardOpen=true
G.boardAt=now()return true
end
function G.close_board()G.boardOpen=false
return true
end
function G.watch_round()if not J()then return false,"No round is on."end
if inside(0)then return false,"You are in this round."end
if G.rules().lobby~="all"then
G.open_board()return true
end
local best,aN=nil,-1
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
if i~=0 and inside(i)and not P(i)and G.shows("body",i)and not OF.spectate.is_spectating(i)then
local s=OF.spectate.interest(i)+(X(i)>0 and X(i)*0.01 or 0)if s>aN then best,aN=i,s end
end
end
if best==nil then
G.open_board()return true
end
local ok,why=OF.spectate.start(network_global_index_from_local(best))if not ok then return false,why end
return OF.spectate.set_auto(true)end
G.MOUSE_SENSITIVITY=40
local ad=false
function G.release_mouse()if not ad then return end
ad=false
if asks(OF.util,"return_setting")then OF.util.return_setting("hudMouseLock","spectate")end
end
function G.mouse_look(turn)if not G.settings.mouse or G.list_open()then
G.release_mouse()return
end
if not ad and asks(OF.util,"lend_setting")then
ad=OF.util.lend_setting("hudMouseLock","spectate","djui_hud_is_mouse_locked","djui_hud_set_mouse_locked",true)and true or false
end
if not ad then return end
local ci=tonumber(OF.util.optional("djui_hud_get_raw_mouse_x",0))or 0
local cj=tonumber(OF.util.optional("djui_hud_get_raw_mouse_y",0))or 0
if ci~=0 or cj~=0 then turn(-ci*G.MOUSE_SENSITIVITY,-cj*G.MOUSE_SENSITIVITY)end
end
local L={open=false,openedAt=-999,closedAt=-999,sel=1,filter=1,rows={},armed=true,top=1}G.listState=L
G.LIST_ROWS=10
function G.list_open()return L.open end
local BP={filt={},lines={},linePool={},top={},score={},ordered={},rowPool={}}G.passTables=BP
function BP.by_score(p,q)
local sp,sq=BP.score[p],BP.score[q]if sp~=sq then return sp>sq end
return p<q
end
local function az()
local out,n=BP.filt,0
local function put(key,name)n=n+1
local e=out[n]if e==nil then e={};out[n]=e end
e.key,e.name=key,name
end
put("all","Everybody")if U()and family()~="hidden"then
for _,bL in ipairs(OF.teams.LIST or{})do put(bL.key,OF.teams.side_name(bL.key))end
end
put("leaders","Leaders")for k=#out,n+1,-1 do out[k]=nil end
return out
end
G.filters=az
function G.list_rows()
local rows=L.rows
for k=#rows,1,-1 do rows[k]=nil end
local S=OF.spectate
local ck=az()
local f=ck[L.filter]or ck[1]
local bM,used=BP.rowPool,0
local function row(cz,cA,bh)used=used+1
local r=bM[used]if r==nil then r={};bM[used]=r end
r.gi,r.li,r.shortcut=cz,cA,bh
rows[#rows+1]=r
end
local bi,a7=aV()if bi~=nil and a7>0 and f.key~="leaders"then
local cB=gNetworkPlayers[bi]row(cB.globalIndex,bi,"LEADER")end
local k=G.killer_now()
local bN=k~=nil and OF.util.local_from_global(k)or nil
if bN~=nil and G.shows("body",bN)then
row(k,bN,"YOUR KILLER")end
local list=S.watchable()
local mine=U()and OF.teams.of(0)or nil
local R=BP.ordered
for n=#R,1,-1 do R[n]=nil end
for pass=1,2 do
for _,cC in ipairs(list)do
local b5=OF.util.local_from_global(cC)if b5~=nil then
local same=mine~=nil and mine~=""and OF.teams.of(b5)==mine
if(pass==1)==(same==true)then R[#R+1]=b5 end
end
end
end
if f.key=="leaders"then
for _,cl in ipairs(R)do BP.score[cl]=X(cl)end
if#R>1 then table.sort(R,BP.by_score)end
for n=#R,4,-1 do R[n]=nil end
end
for _,b6 in ipairs(R)do
if f.key=="all"or f.key=="leaders"or(U()and OF.teams.of(b6)==f.key)then
local cD=gNetworkPlayers[b6]row(cD.globalIndex,b6,nil)end
end
return rows
end
function G.open_list()if L.open then return G.close_list()end
L.open,L.openedAt,L.sel,L.top,L.armed=true,now(),1,1,true
local rows=G.list_rows()for k,r in ipairs(rows)do
if r.gi==OF.spectate.target and r.shortcut==nil then L.sel=k end
end
if asks(OF.sounds,"ui")then OF.sounds.ui("open",OF.sounds.MOVE)end
return true
end
function G.close_list()if not L.open then return false end
L.open,L.closedAt=false,now()return true
end
local function aq(d)
local n=#L.rows
if n==0 then return end
L.sel=((L.sel-1+d)%n)+1
if L.sel<L.top then L.top=L.sel end
if L.sel>=L.top+G.LIST_ROWS then L.top=L.sel-G.LIST_ROWS+1 end
if asks(OF.sounds,"play")then OF.sounds.play(OF.sounds.MOVE)end
end
function G.list_pick(k)
local r=L.rows[k or L.sel]if r==nil then return false,"There is nobody to watch."end
OF.spectate.look_at(r.gi)G.note_manual()G.close_list()return true
end
function G.list_predict(k)
local r=L.rows[k or L.sel]if r==nil then return false,"There is nobody to pick."end
return G.predict(r.gi)end
function G.list_input(m,sx,sy)
local I=OF.input
G.list_rows()
local y=sy or 0
if math.abs(y)<20 then L.armed=true end
if L.armed and math.abs(y)>48 then
L.armed=false
aq(y>0 and-1 or 1)end
if I.pressed(U_CBUTTONS)then aq(-1)end
if I.pressed(D_CBUTTONS)then aq(1)end
if I.pressed(L_TRIG)or I.pressed(R_TRIG)then
local n=#az()L.filter=((L.filter-1+(I.pressed(R_TRIG)and 1 or-1))%n)+1
L.sel,L.top=1,1
end
if I.pressed(A_BUTTON)then OF.util.report(G.list_pick())return end
if X_BUTTON~=nil and I.pressed(X_BUTTON)then OF.util.report(G.list_predict())end
if I.pressed(B_BUTTON)or I.pressed(U_JPAD)then G.close_list()end
end
function G.on_stop()G.close_list()G.release_mouse()D.pause,D.held,D.last=0,0,nil
return true
end
local av=nil
G.RECHECK_EVERY=15
function G.recheck_watch(force)
local S=OF.spectate
if not asks(S,"is_active")or not S.is_active()or S.target==nil or S.free then return false end
if not force and now()%G.RECHECK_EVERY~=0 then return false end
local b7=OF.util.local_from_global(S.target)if b7==nil or G.shows("body",b7)then return false end
local best,aO=nil,-1
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
if i~=0 and i~=b7 and inside(i)and not P(i)and G.shows("body",i)then
local s=asks(S,"interest")and S.interest(i)or 0
if s>aO then best,aO=i,s end
end
end
if best~=nil then
S.start(network_global_index_from_local(best))elseif asks(S,"stop")then
S.stop()end
return true
end
local function frame()G.recheck_watch(false)
local M=modes()
local aS=M~=nil and asks(M,"state")and M.state()or nil
if M~=nil and av==M.ACTIVE and aS~=av then
aZ()ab.gi=nil
end
if aS~=nil and M~=nil and not J()and aS~=M.MOMENT then
G.boardOpen=false
end
av=aS
ap()if asks(OF.secret,"cool")then OF.secret.cool(G.BOOK)end
if asks(OF.spectate,"is_active")and not OF.spectate.is_active()then
if L.open then G.close_list()end
G.release_mouse()end
end
hook_event(HOOK_UPDATE,frame)G.IN_FRAMES,G.OUT_FRAMES=8,5
local function aD(t)t=math.max(0,math.min(1,t))return 1-(1-t)*(1-t)*(1-t)end
local function a_(t)t=math.max(0,math.min(1,t))return t*t end
G.ease_out,G.ease_in=aD,a_
function G.presence(bO,bj,bk)
local t=now()if bO then return aD((t-(bj or-999))/G.IN_FRAMES)end
return 1-a_((t-(bk or-999))/G.OUT_FRAMES)end
local aA,a8=nil,-999
local aP=-999
function G.card_alpha()
local S=OF.spectate
local key=tostring(S.free)..":"..tostring(S.target)
local t=now()if key~=aA then
if aA==nil or aA=="false:nil"then aP=t end
aA,a8=key,t
end
local intro=0.35+0.65*aD((t-aP)/G.IN_FRAMES)
local a9=G.presence(L.open,L.openedAt,L.closedAt)if a9>=1 then return 0 end
intro=intro*(1-a9)if G.settings.detail~=3 then return intro end
local b3=t-a8
if b3<60 then return intro end
return math.max(0,1-(b3-60)/12)end
function G.card_notes(notes,cV)if pick.gi~=nil then
notes[#notes+1]={text=OF.lang.fill("your pick to win: @",pick.who),tone="gold"}end
if D.pause>0 and OF.spectate.auto then
notes[#notes+1]={text=OF.lang.fill("director resumes in @",tostring(math.ceil(D.pause/30))),tone="mute"}end
end
local function aW()
local x=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))
local y=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))return x,y
end
local function O(r,x,y)return r~=nil and x~=nil and y~=nil and x>=r.x and x<=r.x+r.w and y>=r.y and y<=r.y+r.h
end
local function aK(button)
local B=_G[button or"L_MOUSE_BUTTON"]return B~=nil and asks(OF.input,"mouse_pressed")and OF.input.mouse_pressed(B)end
G.hits={}
local aQ={}
local aX={}
local function a0(bl)
local r=G.rules()if r.colours==false then return OF.hud.C.neutral end
if U()and OF.teams.of(bl)~=""then
local t=aX[bl]if t==nil then
t={}aX[bl]=t
end
t[1],t[2],t[3]=OF.teams.color_of(bl)return t
end
local cE,cF,cG=OF.util.player_color(bl)
local t=aQ[bl]if t==nil then
t={}aQ[bl]=t
end
t[1],t[2],t[3]=OF.hud.readable(cE or 255,cF or 255,cG or 255)return t
end
local bH={}
local bn={}
local function ba(card,bV)
local H=OF.hud
local S=OF.spectate
local cW=H.screen()
local hits=G.hits
local list=bn
for k=#list,1,-1 do list[k]=nil end
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
if i~=0 and not S.is_spectating(i)and G.shows("body",i)and(not J()or inside(i))then
list[#list+1]=i
end
end
local bo=OF.lang.t(S.VIEW_NAMES[S.view_now()]or"Chase")
local cc=S.auto and OF.lang.t("On")or OF.lang.t("Off")hits.dots=hits.dots or{}for k=#hits.dots,1,-1 do hits.dots[k]=nil end
local bI=S.target~=nil and OF.util.local_from_global(S.target)or nil
local v,d,all=OF.edgeend.spectate_tabs(bo,true,S.free,S.auto,list,bI,hits.dots,bH,bV)hits.view={x=v.x,y=v.y,w=v.w,h=v.h}hits.director={x=d.x,y=d.y,w=d.w,h=d.h}G.bandYielded=false
G.bandRect={x=all.x,y=all.y,w=all.w,h=all.h}return all.y
end
G.MAP={size=150,scale=40}G.COLUMN_MIN_WITH_MAP=520
G.LEGEND_ROWS=3
G.MAP_FOOT=0.60
local plan={at=nil,w=0,h=0,left=0,right=0,map=false,mx=0,my=0,msize=0}G.plan=plan
function G.layout(sw,sh)
local H=OF.hud
local stamp=now()if plan.at==stamp and plan.w==sw and plan.h==sh and plan.detail==G.settings.detail then
return plan
end
plan.at,plan.w,plan.h,plan.detail=stamp,sw,sh,G.settings.detail
local left,aJ=H.MARGIN,sw-H.MARGIN
local aB,n=nil,0
if asks(OF.util,"boards_now")then aB,n=OF.util.boards_now()end
local top=sh*0.40
if aB~=nil then
for i=1,n,4 do
local x0,y0,x1,y1=aB[i],aB[i+1],aB[i+2],aB[i+3]if y1>top then
if(x0+x1)*0.5<sw*0.5 then
left=math.max(left,x1+H.S.s4)else
aJ=math.min(aJ,x0-H.S.s4)end
end
end
end
local size=math.min(G.MAP.size,math.floor(sh*0.24))
local a1=G.settings.detail==1
and not(asks(OF.markers,"radar_shown")and OF.markers.radar_shown())and(aJ-size-H.S.s3)-left>=G.COLUMN_MIN_WITH_MAP
plan.map,plan.msize=a1,size
if a1 then
plan.mx=aJ-size
plan.my=sh-H.MARGIN-(H.HINT_SIZE+H.S.s2)*3-H.S.s3-size
local u=math.min(sw/1920,sh/1080)plan.my=math.min(plan.my,sh-(32+48*G.LEGEND_ROWS+12)*u-H.S.s3-size)plan.my=math.min(plan.my,math.floor(sh*G.MAP_FOOT)-size)end
plan.left,plan.right=left,aJ
return plan
end
function G.column(cH,cI)
local p=G.layout(cH,cI)return p.left,p.right
end
function G.map_box(cJ,cK)
local H=OF.hud
local p=G.layout(cJ,cK)if not p.map then return nil end
local _,_,bP=H.cap("caption",1,"A")
local top=p.my-bP-H.S.s2*2
return{x=p.mx,y=top,w=p.msize,h=p.msize+bP+H.S.s2*2}end
function G.map_dot_shown(bW)if bW~=nil and bW~=0 and J()and not inside(bW)then return false end
return G.shows("map_dot",bW)end
G.WATCH_MAP={li=nil,filterLi=nil,x=0,y=0,z=0,vx=0,vz=1,cx=0,cy=0,R=0,scale=40,dot=6,shows=nil,tone=nil}
local function aE(cL,cM,cX)
local v=G.WATCH_MAP
v.cx,v.cy,v.R=cL,cM,cX
OF.markers.draw_watch_map(v)end
function G.watch_map_view(size)
local S=OF.spectate
local v=G.WATCH_MAP
v.li,v.filterLi=nil,nil
v.shows,v.tone=G.map_dot_shown,a0
v.scale=G.MAP.scale*G.MAP.size/math.max(size,1)
local fx,fz=OF.markers.lens_forward()if S.free then
local bQ=S.eye or(gLakituState~=nil and gLakituState.pos)or nil
if bQ==nil then return nil end
v.x,v.y,v.z=bQ.x,nil,bQ.z
v.filterLi=S.flyFrom~=nil and OF.util.local_from_global(S.flyFrom)or nil
else
local b8=S.target~=nil and OF.util.local_from_global(S.target)or nil
local m=b8~=nil and gMarioStates[b8]or nil
if m==nil or m.pos==nil then return nil end
v.li=b8
v.x,v.y,v.z=m.pos.x,m.pos.y,m.pos.z
if fx==nil and m.faceAngle~=nil then
fx,fz=math.sin(m.faceAngle.y*math.pi/0x8000),math.cos(m.faceAngle.y*math.pi/0x8000)end
end
v.vx,v.vz=fx or 0,fz or 1
return v
end
local function bp(bz)
local H=OF.hud
if not asks(OF.markers,"draw_watch_map")then return end
local cN,cO=H.screen()
local p=G.layout(cN,cO)if not p.map then
G.mapRect=nil
return
end
local size=p.msize
local x=p.mx+(G.calm()and 0 or(1-bz)*16)
local y=p.my
local _,_,bq=H.cap("caption",1,"A")G.mapRect={x=x,y=y-bq-H.S.s2*2,w=size,h=size+bq+H.S.s2*2}
local v=G.watch_map_view(size)
OF.edgeend.onlook_map(x,y,size,bq,v~=nil and aE or nil,bz)return
end
G.LIST={width=440,row=30}
local function bb()
local H=OF.hud
local a=G.presence(L.open,L.openedAt,L.closedAt)if a<=0 then return end
local rows=G.list_rows()
local cm,cP=H.screen()
local W=math.min(G.LIST.width,cm-H.MARGIN*2)
local a5=G.LIST.row
local bX=math.min(#rows,G.LIST_ROWS)
local _,_,b9=H.cap("caption",1,"A")
local _,_,ca=H.cap("heading",1,"A")
local bA=b9+ca+H.S.s2*3
local a2=(H.HINT_SIZE+H.S.s2)*2
local h=bA+math.max(bX,1)*(a5+2)+H.S.s2+a2
local x=math.floor((cm-W)/2)
local y=math.floor(math.max(H.MARGIN,(cP-h)/2)+(G.calm()and 0 or(1-a)*18))
local fl=az()
local f=fl[L.filter]or fl[1]
OF.edgeend.onlook_list_head(x,y,W,h,OF.lang.t(f.name),tostring(L.filter).."/"..tostring(#fl),a)
local bY,bZ=aW()G.hits.rows=G.hits.rows or{}
local hr=G.hits.rows
for k=#hr,1,-1 do hr[k]=nil end
local ry=y+bA
if#rows==0 then
H.text_mid(OF.lang.t("nobody to watch"),x+H.S.s4,ry+a5/2,"body","mute",255*a,"left")end
for k=L.top,math.min(#rows,L.top+G.LIST_ROWS-1)do
local r=rows[k]
local br={x=x+H.S.s2,y=ry,w=W-H.S.s2*2,h=a5,k=k}hr[#hr+1]=br
if O(br,bY,bZ)and G.lastMouse~=(bY*4096+bZ)then
L.sel=k
end
local cn=k==L.sel
local co=gNetworkPlayers[r.li]
local name=OF.util.name_safe(co~=nil and co.name or"?")
local aT=""if P(r.li)and not(asks(modes(),"hides_alive")and modes().hides_alive())then
aT=OF.lang.t("out")elseif X(r.li)~=0 then
aT=tostring(X(r.li))end
if pick.gi==r.gi then aT=OF.lang.t("your pick")end
OF.edgeend.onlook_list_row(br,name,a0(r.li),aT,cn,pick.gi==r.gi,r.shortcut~=nil and OF.lang.t(r.shortcut)or nil,a)ry=ry+a5+2
end
G.lastMouse=bY~=nil and bZ~=nil and(bY*4096+bZ)or nil
local K=OF.spectate.KEYS
local aw={{K.A,OF.lang.t("watch")},{K.L,OF.lang.t("filter")}}if G.may_predict()then aw[#aw+1]={K.X,OF.lang.t("pick to win")}end
aw[#aw+1]={K.B,OF.lang.t("close")}
OF.edgeend.legend_row(aw,x+H.S.s4,y+h-a2,W-H.S.s4*2,a,2,H.HINT_SIZE)G.listRect={x=x,y=y,w=W,h=h}end
local aj=-999
local function a6()
local H=OF.hud
local open=G.boardOpen and J()and not inside(0)if not open and G.boardWasOpen then aj=now()end
G.boardWasOpen=open
local a=G.presence(open,G.boardAt,aj)if a<=0 then return end
local mode=N()
local M=modes()
local cQ,cY=H.screen()
local W=math.min(300,cQ-H.MARGIN*2)
local _,_,cR=H.cap("caption",1,"A")
local _,_,cS=H.cap("heading",1,"A")
local _,_,cT=H.cap("body",1,"A")
local lines,aY=BP.lines,BP.linePool
for k=#lines,1,-1 do lines[k]=nil end
local function line(text,cb)
local n=#lines+1
local e=aY[n]if e==nil then e={};aY[n]=e end
e[1],e[2]=text,cb
lines[n]=e
end
local aC,out=0,0
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
if inside(i)then
if P(i)then out=out+1 else aC=aC+1 end
end
end
local b_=asks(M,"hides_alive")and M.hides_alive()
local hiding=0
if asks(M,"role")then
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local role=M.role(i)if inside(i)and not P(i)and type(role)=="string"and string.find(role,"hider",1,true)then
hiding=hiding+1
end
end
end
if b_ then
line(OF.lang.fill("@ in the round",tostring(aC+out)),"ink2")else
line(OF.lang.fill("@ playing",tostring(aC)),"ink2")if hiding>0 then line(OF.lang.fill("@ still hiding",tostring(hiding)),"ink2")end
if out>0 then line(OF.lang.fill("@ out",tostring(out)),"mute")end
end
local left=asks(M,"time_left")and M.time_left()or nil
if left~=nil and asks(M,"clock")then
line(OF.lang.fill("@ left",M.clock(left)),"gold")end
local top=nil
if family()~="hidden"then
top=BP.top
for k=#top,1,-1 do top[k]=nil end
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
if inside(i)then
local cp=X(i)if cp>0 then top[#top+1]=i;BP.score[i]=cp end
end
end
if#top>1 then table.sort(top,BP.by_score)end
for k=1,math.min(3,#top)do
local cq=gNetworkPlayers[top[k]]line(tostring(k)..".  "..OF.util.name_safe(cq~=nil and cq.name or"?").."   "..tostring(BP.score[top[k]]),"ink")end
end
local ae=G.cutLeaders or{}G.cutLeaders=ae
local n=top~=nil and math.min(3,#top)or 0
for k=1,n do
local e=ae[k]or{}ae[k]=e
local cr=gNetworkPlayers[top[k]]e.li,e.name,e.score=top[k],OF.util.name_safe(cr~=nil and cr.name or"?"),BP.score[top[k]]end
for k=#ae,n+1,-1 do ae[k]=nil end
G.boardRect=OF.edgeend.onlook_board(OF.lang.t(tostring(mode~=nil and mode.name or"")),lines,a,G.calm(),ae)return
end
local function aR(b0)
local mx,my=aW()if mx==nil then return end
local hits=G.hits
local S=OF.spectate
if L.open then
if aK("L_MOUSE_BUTTON")then
for _,r in ipairs(hits.rows or{})do
if O(r,mx,my)then OF.util.report(G.list_pick(r.k))return end
end
elseif aK("R_MOUSE_BUTTON")then
for _,r in ipairs(hits.rows or{})do
if O(r,mx,my)then OF.util.report(G.list_predict(r.k))return end
end
end
return
end
if not aK("L_MOUSE_BUTTON")then return end
if O(hits.view,mx,my)then OF.util.report(S.cycle_view())return end
if O(hits.director,mx,my)then OF.util.report(S.set_auto(not S.auto))return end
for _,d in ipairs(hits.dots or{})do
if O(d,mx,my)then
local cs=gNetworkPlayers[d.li]if cs~=nil then
S.look_at(cs.globalIndex)G.note_manual()end
return
end
end
local bB=(b0 or 0)>0 and S.layout or nil
if bB~=nil and O(bB.prev,mx,my)then S.step(-1)return end
if bB~=nil and O(bB.next,mx,my)then S.step(1)return end
end
function G.render()if OF.hud==nil then return end
if asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()then return end
al()
local ok,ct=pcall(G.render_pass)ai()if not ok then error(ct)end
end
function G.render_pass()
local H=OF.hud
a6()
local S=OF.spectate
if S==nil or not S.is_active()then return end
if asks(OF.replay,"playing")and OF.replay.playing()~=nil then return end
if asks(S,"riding")and S.riding()then return end
local detail=G.settings.detail
local a=G.card_alpha()G.hits.view,G.hits.director=nil,nil
local bs=G.hits.dots
if bs~=nil then for k=#bs,1,-1 do bs[k]=nil end end
if S.layout~=nil and S.layout.card~=nil and detail<=2 and not S.free and a>0 then
ba(S.layout.card,a)end
if detail==1 and a>0 then bp(a)end
bb()aR(a)end
function G.build_rows(panel)
local rows={}
local S=OF.spectate
if S==nil or not S.is_active()then return rows end
local function add(r,help)rows[#rows+1]=panel.with_help(r,OF.lang.t(help))end
add(panel.with_right(panel.row(OF.lang.t("Camera view"),255,255,255,function()if OF.util.report(S.cycle_view())then panel.rebuild()end
end),OF.lang.t(S.VIEW_NAMES[S.view_now()]or"Chase")),"chase, overview, TV camera, ball camera, first person - what this round offers")add(panel.with_right(panel.row(OF.lang.t("Spectator screen"),255,255,255,function()G.cycle_detail()panel.rebuild()end),OF.lang.t(G.DETAILS[G.settings.detail]or"Full")),"full shows the players, map and camera chips; clean shows only a short card")add(panel.row(panel.tick(G.settings.calm,OF.lang.t("Reduce camera motion")),255,255,255,
function()G.set_calm(not G.settings.calm)panel.rebuild()end),"cuts instead of camera moves, no first person, a calmer director")add(panel.row(panel.tick(G.settings.eyes,OF.lang.t("Offer first person")),255,255,255,
function()G.set_eyes(not G.settings.eyes)panel.rebuild()end),"adds the view from their eyes to X - it can cause motion sickness")add(panel.row(panel.tick(G.settings.mouse,OF.lang.t("Look with the mouse")),255,255,255,
function()G.set_mouse(not G.settings.mouse)panel.rebuild()end),"the mouse turns the camera; the pointer is gone until you switch it off")return rows
end
function G.travel_rows(panel)
local rows={}if not J()or inside(0)then return rows end
if asks(OF.spectate,"is_active")and OF.spectate.is_active()then return rows end
local mode=N()
local name=mode~=nil and mode.name or""rows[#rows+1]=panel.with_help(panel.row(OF.lang.fill("Watch this round: @",name),255,255,255,
function()if OF.util.report(G.watch_round())then panel.close()end
end),OF.lang.t("the director's camera inside the round, or its board where the round hides its players"))if G.boardOpen then
rows[#rows+1]=panel.with_help(panel.row(OF.lang.t("Close the round board"),255,255,255,
function()G.close_board()panel.rebuild()end),OF.lang.t("takes the board off your screen; the round goes on"))end
return rows
end
function G.ready()return true
end
