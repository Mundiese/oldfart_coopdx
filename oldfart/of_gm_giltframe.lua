OF=OF or{}
OF.giltframe=OF.giltframe or{}
local G=OF.giltframe
local O=OF.canvas
local K={}
G.K=K
K.KEY="giltframe"
K.ROLE="player"
K.STATE="ofM_GtS"
K.AT="ofM_GtAt"
K.BOOK="ofM_GtBook"
K.HAS_IT="gthasit"
K.VOTE="ofGtVote"
K.PACKET_OP,K.PACKET_ASK,K.PACKET_WORD,K.PACKET_WHEEL,K.PACKET_CLOSE=
"gtop","gtask","gtword","gtwheel","gtclose"
K.W,K.H=O.W,O.H
K.PALETTE=O.PALETTE
K.COLOURS=O.COLOURS
K.SIZES=O.SIZES
K.SEND_EVERY=O.SEND_EVERY
K.CODE=O.CODE
K.EASEL_SCALE=O.EASEL_SCALE
K.CANVAS_W,K.CANVAS_H=O.BASE_W*O.EASEL_SCALE,O.BASE_H*O.EASEL_SCALE
K.CANVAS_Y,K.CANVAS_Z=O.BASE_Y*O.EASEL_SCALE,O.BASE_Z*O.EASEL_SCALE
K.MODEL_K=O.MODEL_K
K.PAINTER_SIDE,K.PAINTER_OUT=330,70
K.CAM_OUT,K.CAM_LIFT,K.CAM_SIDE=680,140,60
K.CAM_LOOK_SIDE,K.CAM_LOOK_DOWN=75,55
K.CROWD_R,K.CROWD_ROW=235,120
K.RELAY_GAP=700
K.OWN_LEAST,K.OWN_MOST,K.OWN_WORDS=3,20,3
K.MAPS={"the_plate","bowser1","bowser2","bowser3","desert_cage"}
K.CHOOSE=10
K.REVEAL=5
K.VOTE_TIME=20
K.DRAW_TIMES={short=60,normal=80,long=110}
K.HINT_AT={0.5,0.75}
K.WHEEL_FROM=0.5
K.GUESS_MOST,K.GUESS_LEAST=500,50
K.FIRST_BONUS,K.SECOND_BONUS=50,25
K.PAINTER_MOST=150
K.VOTE_BONUS=100
K.RELAY_FROM=8
K.WORDS={
world="star:e boo:e cannon:m castle:e bob-omb:m penguin:m mushroom:e coin:e pipe:e cloud:e "
.."chain chomp:h thwomp:m whomp:m lakitu:h piranha plant:h shell:e cap:e key:e door:e painting:m "
.."bowser:m yoshi:m flower:e fireball:m ghost:e pyramid:m volcano:m island:m snowman:e",
home="chair:e table:e lamp:e clock:e window:e bed:e bathtub:m ladder:m umbrella:m kettle:m "
.."toothbrush:h scissors:m candle:e mirror:m pillow:e sofa:m bookshelf:h stairs:m oven:m fridge:m",
animals="cat:e dog:e fish:e snail:m owl:m frog:e spider:m whale:m giraffe:h octopus:m "
.."crab:e butterfly:m snake:e turtle:e bat:e penguin:m elephant:m rabbit:e duck:e bee:e",
food="pizza:e banana:e apple:e cake:e sandwich:m carrot:e cheese:e ice cream:m popcorn:m "
.."spaghetti:h pancake:m watermelon:m egg:e bread:e cookie:e lemon:e grapes:m burger:e soup:m pie:e",
jobs="chef:m doctor:m pirate:e knight:m wizard:m farmer:m firefighter:h astronaut:h plumber:e "
.."painter:m dentist:h clown:e diver:m pilot:m baker:m",
hard="rainbow:m earthquake:h shadow:h echo:h dream:h time:h music:m wind:m gravity:h luck:h "
.."birthday:m treasure:m sunrise:m traffic jam:h haunted house:h",
}
K.CATEGORY_ORDER={"world","home","animals","food","jobs","hard"}
local aA=nil
function G.words()
if aA~=nil then return aA end
aA={list={},byCat={}}
for _,cat in ipairs(K.CATEGORY_ORDER)do
aA.byCat[cat]={}
for cq in string.gmatch(K.WORDS[cat],"[^ ][^:]*:%a")do
local word,d=string.match(cq,"^%s*(.-):(%a)$")
if word~=nil then
local row={word=word,d=d,cat=cat,n=#aA.list+1}
aA.list[#aA.list+1]=row
table.insert(aA.byCat[cat],row)
end
end
end
return aA
end
function G.norm(text)
if type(text)~="string"then return""end
local t=string.lower(text)
t=string.gsub(t,"\xc3\xa4","ae")
t=string.gsub(t,"\xc3\xb6","oe")
t=string.gsub(t,"\xc3\xbc","ue")
t=string.gsub(t,"\xc3\x9f","ss")
t=string.gsub(t,"[^%w]","")
return t
end
function G.own_word(text)
if type(text)~="string"then return nil,"not a word"end
local t=string.lower(text)
t=string.gsub(t,"^%s+","")
t=string.gsub(t,"%s+$","")
t=string.gsub(t,"%s+"," ")
if string.find(t,"[^a-z %-]")~=nil then return nil,"letters only"end
local letters=#string.gsub(t,"[^a-z]","")
if letters<K.OWN_LEAST then return nil,"too short"end
if letters>K.OWN_MOST then return nil,"too long"end
local a5=0
for _ in string.gmatch(t,"[^ ]+")do a5=a5+1 end
if a5>K.OWN_WORDS then return nil,"too many words"end
if string.find(t,"%-%-")~=nil or string.find(t,"^%-")~=nil or string.find(t,"%-$")~=nil then
return nil,"not a word"
end
return t,nil
end
function G.check(text,cr)
local h=2166136261
local s=tostring(cr or 0)..":"..G.norm(text)
for i=1,#s do
h=(h~string.byte(s,i))*16777619%4294967296
end
return h
end
function G.distance(a,b)
if math.abs(#a-#b)>3 then return 99 end
local aP={}
for j=0,#b do aP[j]=j end
for i=1,#a do
local bX={[0]=i}
local dp=string.byte(a,i)
for j=1,#b do
local cs=dp==string.byte(b,j)and 0 or 1
bX[j]=math.min(aP[j]+1,bX[j-1]+1,aP[j-1]+cs)
end
aP=bX
end
return aP[#b]
end
function G.hint_of(word,open)
local out={}
for i=1,#word do
local ch=string.sub(word,i,i)
if ch==" "or ch=="-"then out[#out+1]=ch
elseif open[i]then out[#out+1]=ch
else out[#out+1]="_"end
end
return table.concat(out)
end
function G.pack(s)
local guessed={}
for g in pairs(s.guessed or{})do guessed[#guessed+1]=tostring(g)end
table.sort(guessed)
local teams={}
for g,t in pairs(s.teams or{})do teams[#teams+1]=string.format("%.0f.%.0f",g,t)end
table.sort(teams)
local aQ={}
for i,g in ipairs(s.painters or{})do aQ[i]=tostring(g)end
return table.concat({
s.phase or"-",tostring(s.turn or 0),string.format("%.0f",s.deadline or 0),table.concat(aQ,","),
table.concat(teams,","),s.hint or"",tostring(s.check or 0),table.concat(guessed,","),
s.word or"",tostring(s.turns or 0),string.format("%.0f",s.started or 0),
},";")
end
function G.unpack(text)
if type(text)~="string"or text==""then return nil end
local f={}
for part in string.gmatch(text..";","([^;]*);")do f[#f+1]=part end
if#f<11 then return nil end
local s={phase=f[1],turn=tonumber(f[2])or 0,deadline=tonumber(f[3])or 0,
painters={},teams={},hint=f[6],check=tonumber(f[7])or 0,guessed={},
word=f[9],turns=tonumber(f[10])or 0,started=tonumber(f[11])or 0}
for x in string.gmatch(f[4],"[^,]+")do s.painters[#s.painters+1]=tonumber(x)end
for g,t in string.gmatch(f[5],"(%d+)%.(%d+)")do s.teams[tonumber(g)]=tonumber(t)end
for x in string.gmatch(f[8],"[^,]+")do s.guessed[tonumber(x)]=true end
return s
end
local cache={text=nil,s=nil}
function G.state()
local text=gGlobalSyncTable[K.STATE]
if cache.text~=text then cache={text=text,s=G.unpack(text)}end
return cache.s
end
function G.book_get(text,g)
if type(text)~="string"then return 0 end
local v=string.match(","..text,","..tostring(g)..":(%-?%d+)")
return tonumber(v)or 0
end
local function U()
return OF.gamemodes.since_start()or 0
end
local function P()
return OF.util.optional("get_global_timer",0)or 0
end
local function N()
local cQ=gNetworkPlayers[0]
return cQ~=nil and cQ.globalIndex or nil
end
local function ab(g)
local cR=OF.util.local_from_global(g)
local cS=cR~=nil and gNetworkPlayers[cR]or nil
return cS~=nil and cS.name or"?"
end
G.name_of=ab
function G.team_of(s,g)
if s==nil or next(s.teams)==nil then return 1 end
return s.teams[g]or 1
end
function G.painter_team(s,g)
for t,p in ipairs(s.painters)do if p==g then return t end end
return nil
end
local C={cells={},ops={},dirty={},gallery={},boards={}}
G.C=C
local function a6(a7)
local b=C.boards[a7]
if b==nil then
b=O.board()
C.boards[a7]=b
end
C.cells[a7],C.ops[a7]=b.cells,b.ops
return b
end
function G.canvas(ct)
return a6(ct).cells
end
G.encode,G.decode=O.encode,O.decode
function G.take_op(bx,op)
local b=a6(bx)
O.take_op(b,op)
C.cells[bx],C.dirty[bx]=b.cells,true
end
function G.reset_canvas()
C.cells,C.ops,C.dirty,C.boards={},{},{},{}
end
local H={seed=1,order={},s=nil,words={},wheelUsed={},closeAt={},firsts=0}
G.H=H
local function aq(n)
H.seed=(H.seed*48271)%2147483647
return H.seed%math.max(1,n)
end
local function X()
if H.s~=nil then OF.util.publish(K.STATE,G.pack(H.s))end
end
local function ah(g,points)
local text=gGlobalSyncTable[K.BOOK]or""
local have=G.book_get(text,g)+math.floor(points)
local out,found={},false
for pair in string.gmatch(text,"[^,]+")do
local pg=tonumber(string.match(pair,"^(%d+):"))
if pg==g then out[#out+1]=string.format("%.0f:%.0f",g,have);found=true
else out[#out+1]=pair end
end
if not found then out[#out+1]=string.format("%.0f:%.0f",g,have)end
OF.util.publish(K.BOOK,table.concat(out,","))
end
G.book_add=ah
local function aK()
local o=OF.gamemodes.option_showing(K.KEY,"time")
return K.DRAW_TIMES[o]or K.DRAW_TIMES.normal
end
local function a8()
local o=OF.gamemodes.option_showing(K.KEY,"hints")
if o=="none"then return 0 elseif o=="one"then return 1 end
return 2
end
local function aR()
return OF.gamemodes.option_showing(K.KEY,"wheel")~="off"
end
G.NOBODY=-1
local function present(g)
return g~=nil and not(H.gone~=nil and H.gone[g])and OF.util.local_from_global(g)~=nil
end
local function ao()
local W=G.words()
local out,used={},{}
for _,want in ipairs({"e","m","h"})do
local pick=nil
for _=1,40 do
local row=W.list[aq(#W.list)+1]
if row.d==want and not used[row.n]and not H.spent[row.n]then pick=row break end
end
pick=pick or W.list[aq(#W.list)+1]
used[pick.n]=true
out[#out+1]=pick
end
return out
end
function G.send_round(data,bp)
for _,li in ipairs(OF.groups.audience(OF.groups.MODE))do
local cT=gNetworkPlayers[li]
if li>0 and cT~=nil and(bp==nil or cT.globalIndex~=bp)then
local copy={}
for k,v in pairs(data)do copy[k]=v end
OF.groups.send_to(li,copy,"MODE")
end
end
end
local function ae(g,kind,text)
local cu=OF.util.local_from_global(g)
if cu==nil then return end
if cu==0 then
G.hear_word({k=kind,w=text,n=H.s~=nil and H.s.turn or nil})
return
end
local turn=H.s~=nil and H.s.turn or nil
OF.util.send_to_player(cu,OF.packet_stamp({ofp=K.PACKET_WORD,k=kind,w=text,n=turn}))
end
function G.host_next_turn()
local s=H.s
s.turn=s.turn+1
if s.turn>s.turns then
G.host_vote()
return
end
s.guessed={}
s.word=""
s.hint=""
s.check=0
H.wheelUsed,H.closeAt={},{}
H.firsts=0
H.word=nil
H.open={}
H.hinted=0
s.painters={}
if H.relay then
for t=1,4 do
local aS=H.teamList[t]
if aS~=nil and#aS>0 then
local tries=0
local g
repeat
H.teamAt[t]=(H.teamAt[t]%#aS)+1
g=aS[H.teamAt[t]]
tries=tries+1
until present(g)or tries>#aS
s.painters[t]=present(g)and g or G.NOBODY
end
end
local w=ao()[2]
G.host_begin(w)
return
end
local g=nil
while#H.order>0 and g==nil do
local bY=table.remove(H.order,1)
if present(bY)then g=bY end
end
if g==nil then
G.host_vote()
return
end
s.painters={g}
H.choices=ao()
s.phase="C"
s.deadline=U()+K.CHOOSE
local list={}
for i,row in ipairs(H.choices)do list[i]=row.word..":"..row.d end
ae(g,"c",table.concat(list,"|"))
X()
OF.groups.send("MODE",OF.packet_stamp({ofp=K.PACKET_OP,t=0,k="x",n=0}))
G.reset_canvas()
end
function G.host_begin(row)
local s=H.s
H.word=row
if row.n~=nil and row.n>0 then H.spent[row.n]=true end
H.open={}
s.phase="D"
s.started=U()
s.deadline=s.started+aK()
s.hint=G.hint_of(row.word,H.open)
s.check=G.check(row.word,s.turn*7919+H.salt)
for _,g in ipairs(s.painters)do ae(g,"w",row.word)end
G.reset_canvas()
OF.groups.send("MODE",OF.packet_stamp({ofp=K.PACKET_OP,t=0,k="x",n=0}))
X()
end
local function av(s)
local out={}
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do
local g=entry.np.globalIndex
if G.painter_team(s,g)==nil then out[#out+1]=g end
end
return out
end
G.guessers=av
function G.host_right(g,bz)
local s=H.s
if s==nil or s.phase~="D"or s.guessed[g]or G.painter_team(s,g)~=nil then return end
s.guessed[g]=true
local total=math.max(1,s.deadline-s.started)
local left=math.max(0,s.deadline-U())
local aT=math.max(K.GUESS_LEAST,math.floor(K.GUESS_MOST*left/total+0.5))
H.firsts=H.firsts+1
if H.firsts==1 then aT=aT+K.FIRST_BONUS elseif H.firsts==2 then aT=aT+K.SECOND_BONUS end
if bz then aT=math.floor(aT/2)end
ah(g,aT)
X()
end
local function R()
return OF.gamemodes.option_showing(K.KEY,"words")~="three"
end
G.own_words_on=R
function G.host_hears(aj,al)
local s=H.s
if s~=nil and s.phase=="C"and s.painters[1]==aj and H.choices~=nil and R()then
local word,why=G.own_word(al)
if word~=nil then
G.host_begin({word=word,d="m",n=0,own=true})
else
ae(aj,"r",why or"not a word")
end
return
end
if s==nil or s.phase~="D"or H.word==nil then return end
if s.guessed[aj]or G.painter_team(s,aj)~=nil then return end
local bA,word=G.norm(al),G.norm(H.word.word)
if bA==word then
G.host_right(aj,false)
return
end
local near=#word>=7 and 2 or 1
if#bA>=3 and G.distance(bA,word)<=near then
local cv=OF.util.local_from_global(aj)
if cv==0 then G.hear_word({k="n",w=al})
elseif cv~=nil then
OF.util.send_to_player(cv,OF.packet_stamp({ofp=K.PACKET_CLOSE,w=string.sub(al,1,60)}))
end
end
end
local function bq(g)
local W=G.words()
local row=H.word
local bZ=W.byCat[row.cat or K.CATEGORY_ORDER[(H.s.turn%#K.CATEGORY_ORDER)+1]]
local picks,b_={row},{[row.n]=true}
for _=1,60 do
if#picks>=6 then break end
local bB=bZ[aq(#bZ)+1]
if not b_[bB.n]then b_[bB.n]=true;picks[#picks+1]=bB end
end
for i=#picks,2,-1 do
local j=aq(i)+1
picks[i],picks[j]=picks[j],picks[i]
end
local out={}
for i,p in ipairs(picks)do out[i]=p.word end
return out
end
function G.host_ask(g,a9,a,b)
local s=H.s
if s==nil then return end
if a9=="pick"and s.phase=="C"and s.painters[1]==g and H.choices~=nil then
local row=H.choices[math.max(1,math.min(3,tonumber(a)or 2))]
G.host_begin(row)
OF.gamemodes.turn_kept(OF.util.local_from_global(g))
elseif a9=="wheel"and s.phase=="D"and aR()and not s.guessed[g]
and G.painter_team(s,g)==nil and not H.wheelUsed[g]then
local share=(U()-s.started)/math.max(1,s.deadline-s.started)
if share<K.WHEEL_FROM then return end
H.wheelUsed[g]={list=bq(g)}
ae(g,"o",table.concat(H.wheelUsed[g].list,"|"))
elseif a9=="wheelpick"and s.phase=="D"and type(H.wheelUsed[g])=="table"
and not H.wheelUsed[g].spent then
H.wheelUsed[g].spent=true
local w=H.wheelUsed[g].list[tonumber(a)or 0]
if w~=nil and H.word~=nil and w==H.word.word then
G.host_right(g,true)
else
ae(g,"m",w or"")
end
elseif a9=="report"then
return
end
end
function G.host_op(g,op)
local s=H.s
if s==nil or s.phase~="D"then return end
local ba=G.painter_team(s,g)
if ba==nil then return end
op.t=ba
G.take_op(ba,op)
local data={ofp=K.PACKET_OP,t=ba,k=op.k,n=op.n or 0,c=op.c,z=op.z,
p=op.p,x=op.x,y=op.y}
G.send_round(OF.packet_stamp(data),g)
end
function G.host_end_turn()
local s=H.s
local list=av(s)
for t,p in ipairs(s.painters)do
local mine,got=0,0
for _,g in ipairs(list)do
if G.team_of(s,g)==t or not H.relay then
mine=mine+1
if s.guessed[g]then got=got+1 end
end
end
if mine>0 and got>0 then
local b0=math.floor(K.PAINTER_MOST*got/mine+0.5)
if got==mine and U()-s.started<15 then b0=math.floor(b0/2)end
ah(p,b0)
end
end
s.phase="R"
s.word=H.word~=nil and H.word.word or""
s.deadline=U()+K.REVEAL
X()
end
function G.host_vote()
local s=H.s
s.phase="V"
s.deadline=U()+K.VOTE_TIME
s.painters={}
X()
end
function G.host_tally()
local count={}
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do
local v=tonumber(gPlayerSyncTable[entry.localIndex][K.VOTE])
if v~=nil and v>0 then count[v]=(count[v]or 0)+1 end
end
local best,bb=nil,0
for v,n in pairs(count)do
if n>bb or(n==bb and best~=nil and v<best)then best,bb=v,n end
end
if best~=nil and H.hung[best]~=nil then
ah(H.hung[best],K.VOTE_BONUS)
H.voteWinner=H.hung[best]
end
end
local function br(b1,a,b)
local g=N()
if g==nil then return end
if OF.util.is_host()then
G.host_ask(g,b1,a,b)
return
end
OF.util.send_to_host(OF.packet_stamp({ofp=K.PACKET_ASK,g=g,v=b1,a=a}))
end
G.ask=br
OF.packet_kind(K.PACKET_ASK,{round=true,fields={g="gi",v="str",a="int?"}},function(data)
if not OF.util.is_host()or OF.gamemodes.current()~=G.mode then return end
local _,aU=OF.util.asked_by(data)
if aU==nil or aU~=data.g then return end
G.host_ask(aU,data.v,data.a)
end)
OF.packet_kind(K.PACKET_OP,{round=true,fields={t="int",k="str",n="int",
c="int?",z="int?",p="str?",x="int?",y="int?"}},function(data)
if OF.gamemodes.current()~=G.mode then return end
local op={k=data.k,n=data.n,c=data.c,z=data.z,p=data.p,x=data.x,y=data.y}
if OF.util.is_host()then
local _,bs=OF.util.asked_by(data)
if bs~=nil then G.host_op(bs,op)end
return
end
if not OF.util.from_host(data)then return end
if data.t==0 and data.k=="x"then G.reset_canvas()return end
if data.t>=1 and data.t<=4 then G.take_op(data.t,op)end
end)
local S={
choices=nil,word=nil,wheel=nil,wheelSel=1,wheelMiss=nil,close=nil,
colour=1,size=2,cursor=nil,stroke=nil,strokeN=0,pending={},lastSend=0,
mouseWas=0,pickSel=2,clearArmed=0,voteSel=1,mouseOn=false,cam=false,
world={},props={},saidRight={},rightOrder={},lastTurn=-1,bannerAt=nil,banner=nil,hungTurn=-1,
}
G.S=S
function G.hear_word(data)
if data.n~=nil then S.heardTurn=tonumber(data.n)end
if data.k=="c"then
S.choices={}
for b2 in string.gmatch(data.w or"","[^|]+")do
local w,d=string.match(b2,"^(.-):(%a)$")
S.choices[#S.choices+1]={word=w or b2,d=d or"m"}
end
S.pickSel=2
OF.gamemodes.cue("chime",nil,"gtchoose")
elseif data.k=="w"then
S.word=data.w
S.choices=nil
OF.gamemodes.cue("chime",nil,"gtword")
elseif data.k=="o"then
S.wheel={}
for w in string.gmatch(data.w or"","[^|]+")do S.wheel[#S.wheel+1]=w end
if#S.wheel==0 then S.wheel=nil end
S.wheelSel=1
elseif data.k=="m"then
S.wheel=nil
S.wheelMiss=data.w
S.wheelSpent=true
OF.gamemodes.round_sound_throttled("gtmiss",10,SOUND_MENU_CAMERA_BUZZ,nil)
elseif data.k=="n"then
S.close={text=data.w,at=P()}
elseif data.k=="r"then
S.ownRefused={text=data.w,at=P()}
OF.gamemodes.round_sound_throttled("gtmiss",10,SOUND_MENU_CAMERA_BUZZ,nil)
end
end
OF.packet_kind(K.PACKET_WORD,{round=true,fields={k="str",w="any",n="int?"}},function(data)
if OF.gamemodes.current()~=G.mode or not OF.util.from_host(data)then return end
G.hear_word(data)
end)
OF.packet_kind(K.PACKET_CLOSE,{round=true,fields={w="str"}},function(data)
if OF.gamemodes.current()~=G.mode or not OF.util.from_host(data)then return end
G.hear_word({k="n",w=data.w})
end)
function G.reads(dq,bS)
if OF.gamemodes.current()~=G.mode then return nil end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
if OF.util.asks(OF.groups,"has_list")and OF.groups.has_list(OF.groups.MODE)
and OF.groups.mine()~=OF.groups.MODE then return nil end
local s=G.state()
if s==nil then return nil end
local cU=gNetworkPlayers[dq]
if cU==nil then return nil end
local aV=cU.globalIndex
if s.phase=="C"and s.painters[1]==aV and R()then return false end
if s.phase~="D"then return nil end
local me=N()
local ci=me~=nil and(s.guessed[me]or G.painter_team(s,me)~=nil)
local bC=s.guessed[aV]or G.painter_team(s,aV)~=nil
if G.check(bS,s.turn*7919+(tonumber(gGlobalSyncTable.ofM_GtSalt)or 0))==s.check then
return false
end
if bC and not ci then return false end
return nil
end
OF.chatlog=OF.chatlog or{}
OF.chatlog.FILTERS=OF.chatlog.FILTERS or{}
OF.chatlog.FILTERS.giltframe=function(dr,bT)return G.reads(dr,bT)end
local function aB(m,aH)
if m==nil or OF.gamemodes.current()~=G.mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local s=G.state()
if s==nil then return end
local cV=gNetworkPlayers[m.playerIndex]
if cV==nil then return end
if OF.util.asks(OF.groups,"has_list")and OF.groups.has_list(OF.groups.MODE)
and OF.groups.of(m.playerIndex)~=OF.groups.MODE then return end
local aW=cV.globalIndex
if s.phase=="C"and s.painters[1]==aW and R()then
if OF.util.is_host()then G.host_hears(aW,aH)end
return false
end
if s.phase~="D"then return end
if OF.util.is_host()then G.host_hears(aW,aH)end
return G.reads(m.playerIndex,aH)
end
G.on_chat_message=aB
local mode={
key="giltframe",
name="Gilt Frame",
blurb="one paints the secret word in a gilt frame, the rest guess it in the chat",
how="The painter picks a word - or types their own - and paints it, no letters.\n"
.."Everybody else guesses in the chat; a right guess is hidden from the rest.\n"
.."Sooner is worth more. Letters open as the clock runs down.\n"
.."No keyboard? From half time Z opens a wheel of six words - one try.\n"
.."Stick or mouse moves; A or left click paints, B or right click rubs out.\n"
.."Z fills; the D-pad picks the colour and the size; L undoes, R redoes; X takes a colour.\n"
.."Eight or more: four teams, four easels, one word.\n"
.."At the end, vote for the best picture.",
aims={[K.ROLE]="Guess the picture early - and paint yours so it is guessed."},
minPlayers=2,
maps=K.MAPS,
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
resultsBy="score",
fixedCamera=true,
idleExempt=true,
hearsAll=true,
defaultLimit=420,
music=SEQ_LEVEL_INSIDE_CASTLE,
teams=false,
options={
{key="time",name="Painting time",
help="how long a painter has for one word",
choices={
{key="normal",name="80 seconds",help="the usual"},
{key="short",name="60 seconds",help="quick sketches"},
{key="long",name="110 seconds",help="time for detail"},
}},
{key="words",name="Words",
help="what the painter paints",
choices={
{key="own",name="three or your own",help="pick one of three, or type your own word in the chat"},
{key="three",name="three to choose from",help="pick one of three suggestions"},
}},
{key="turns",name="Painters",
help="how many players paint this round (classic play)",
choices={
{key="four",name="four",help="about seven minutes"},
{key="eight",name="eight",help="the longest classic round"},
{key="all",name="everyone",help="everybody paints once"},
}},
{key="hints",name="Hints",
help="how many letters open while the clock runs",
choices={
{key="two",name="two",help="at half and three quarters of the time"},
{key="one",name="one",help="at three quarters"},
{key="none",name="none",help="only the length"},
}},
{key="wheel",name="Word wheel",
help="whether players without a keyboard may guess from six words",
choices={
{key="on",name="on",help="from half time, one try, half the points"},
{key="off",name="off",help="chat guesses only"},
}},
{key="style",name="Play",
help="one painter at a time, or four teams painting at once",
choices={
{key="auto",name="automatic",help="four teams from eight players, else one painter"},
{key="classic",name="classic",help="always one painter"},
}},
},
}
G.mode=mode
function G.host_leaves(aC)
local cW=aC~=nil and gNetworkPlayers[aC]or nil
if cW~=nil and H.gone~=nil then H.gone[cW.globalIndex]=true end
end
mode.contract={
syncKeys={"ofM_GtAt","ofM_GtBook","ofM_GtS","ofM_GtSalt"},
late="play",
leaves=function(bd)G.host_leaves(bd)end,
death="none",
world="venue",
afk=false,
endStats={"Gallery points"},
controls={
{button="Stick",text="move the brush (or the mouse)"},
{button="A",text="paint (or left click)"},
{button="B",text="rub out (or right click)"},
{button="Z",text="fill; guessing: the word wheel from half time"},
{button="D-pad",text="left or right: the colour; up or down: the brush"},
{button="X",text="take the colour under the brush"},
{button="L",text="undo"},
{button="R",text="redo; with nothing to redo, twice: clear the canvas"},
},
rules="One player paints a secret word - no letters, no numbers - and everybody else guesses "
.."it by typing in the chat. A right guess is hidden from the rest; the sooner you have it, "
.."the more points, and the painter scores for every right guess. Letters open as the clock "
.."runs down; without a keyboard, Z opens a wheel of six words from half time (one try). "
.."With eight or more players there are four teams, each with its own painter and easel, "
.."guessing the same word. At the end everybody votes for the best picture.",
}
function mode.end_stat(key,bf)
local cX=gNetworkPlayers[bf]
if cX==nil or key~="Gallery points"then return nil end
return G.book_get(gGlobalSyncTable[K.BOOK],cX.globalIndex)
end
function mode.setup(players,a3)
H.seed=(math.random(1,2147483640)%2147483646)+1
H.salt=aq(100000)
OF.util.publish("ofM_GtSalt",H.salt)
H.spent,H.hung,H.voteWinner,H.gone={},{},nil,{}
local J={}
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE)
J[#J+1]=entry.np.globalIndex
end
for i=#J,2,-1 do
local j=aq(i)+1
J[i],J[j]=J[j],J[i]
end
do
local o=OF.gamemodes.option_showing(K.KEY,"turns")
local cj=OF.gamemodes.option_showing(K.KEY,"style")~="classic"and#J>=K.RELAY_FROM
local want=cj and#J or math.min(#J,o=="four"and 4 or(o=="all"and#J or 8))
local aX,fair,taken={},{},{}
for _,entry in ipairs(players)do aX[#aX+1]=entry end
for _=1,want do
local cx=nil
for b3 in pairs(OF.gamemodes.deal_fair(aX,1,"giltframe.painter"))do cx=b3 end
if cx==nil then break end
for at,entry in ipairs(aX)do
if entry.localIndex==cx then
fair[#fair+1]=entry.np.globalIndex
taken[entry.np.globalIndex]=true
table.remove(aX,at)
break
end
end
end
for _,g in ipairs(J)do if not taken[g]then fair[#fair+1]=g end end
J=fair
end
local style=OF.gamemodes.option_showing(K.KEY,"style")
H.relay=style~="classic"and#J>=K.RELAY_FROM
local s={phase="-",turn=0,painters={},teams={},guessed={},turns=0}
if H.relay then
H.teamList,H.teamAt={{},{},{},{}},{0,0,0,0}
for i,g in ipairs(J)do
local t=((i-1)%4)+1
table.insert(H.teamList[t],g)
s.teams[g]=t
end
local most=0
for t=1,4 do most=math.max(most,#H.teamList[t])end
s.turns=math.max(2,most)
else
H.order={}
for _,g in ipairs(J)do H.order[#H.order+1]=g end
local o=OF.gamemodes.option_showing(K.KEY,"turns")
local most=o=="four"and 4 or(o=="all"and#J or 8)
while#H.order>most do table.remove(H.order)end
if#J==1 then H.order={J[1],J[1],J[1]}end
s.turns=#H.order
end
H.s=s
OF.util.publish(K.BOOK,"")
X()
H.ownClock=a3==nil or tonumber(a3.limit)==nil
if H.ownClock then
OF.gamemodes.set_round_clock(G.round_seconds(s.turns))
end
end
function G.round_seconds(ck)
return math.floor((ck or 4)*(K.CHOOSE+aK()+K.REVEAL+2)+K.VOTE_TIME+15)
end
function G.measure()
local kit=OF.mgkit
if kit==nil or not OF.util.asks(kit,"arena_measure")or kit.place_here(K.MAPS)==nil then return false end
local at=kit.arena_measure()
if at==nil or at.reach<=0 then return false end
local cY=gNetworkPlayers[0]
OF.util.publish(K.AT,string.format("%.0f %.0f %.0f %.0f %.0f %.0f",at.x,at.y,at.z,at.reach,
cY.currLevelNum,cY.currAreaIndex))
return true
end
mode.leadPin={
keys=function()return{K.AT}end,
run=function()G.measure()end,
take=function()
if H.s==nil then return end
if H.ownClock then OF.gamemodes.set_round_clock(G.round_seconds(H.s.turns))end
H.nextAt=U()+2
end,
}
function mode.pin()
if OF.util.is_host()and H.s~=nil then
if H.ownClock then OF.gamemodes.set_round_clock(G.round_seconds(H.s.turns))end
H.nextAt=U()+2
OF.util.publish(K.AT,nil)
G.measure()
end
end
local function aY()
S.choices,S.word,S.wheel,S.wheelMiss,S.close,S.wheelSpent=nil,nil,nil,nil,nil,nil
S.stroke,S.pending,S.cursor=nil,{},nil
S.clearArmed,S.voteSel,S.lastTurn,S.hungTurn,S.heardTurn=0,1,-1,-1,nil
S.bucket,S.ownRefused,S.quad,S.tray=false,nil,nil,nil
G.forget_steps()
S.saidRight,S.rightOrder={},{}
S.banner,S.bannerBeat=nil,nil
C.gallery={}
G.reset_canvas()
cache={text=nil,s=nil}
end
mode.forget=aY
mode.seat={
score="none",
take=function(bg)
local g=OF.gamemodes.global_of(bg)
if g~=nil then H.wheelUsed[g]=nil end
return nil
end,
}
function mode.on_start()
aY()
OF.util.publish_row(0,"ofScore",0)
OF.util.publish_row(0,K.VOTE,0)
end
function mode.rejoin_zero(bh)
if not OF.util.is_host()then return end
local g=OF.gamemodes.global_of(bh)
if g==nil then return end
local have=G.book_get(gGlobalSyncTable[K.BOOK],g)
if have~=0 then ah(g,-have)end
end
function mode.late_join(ag)
OF.gamemodes.set_role(ag,K.ROLE)
local g=OF.gamemodes.global_of(ag)
if OF.util.is_host()and H.relay and H.s~=nil and g~=nil and H.s.teams[g]==nil then
local count={0,0,0,0}
for _,t in pairs(H.s.teams)do if count[t]~=nil then count[t]=count[t]+1 end end
local best=1
for t=2,4 do if count[t]<count[best]then best=t end end
H.s.teams[g]=best
X()
end
if OF.util.is_host()and H.s~=nil and H.s.phase=="D"and ag~=0 then
for cz,b in pairs(C.boards)do
for _,op in ipairs(O.late_ops(b))do
OF.util.send_to_player(ag,OF.packet_stamp({ofp=K.PACKET_OP,t=cz,k=op.k,
n=op.n or 0,c=op.c,z=op.z,p=op.p,x=op.x,y=op.y}))
end
end
end
return K.ROLE
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or H.s==nil then return end
local s,now=H.s,U()
if gGlobalSyncTable[K.AT]==nil and(OF.gamemodes.room_by_lead()or not G.measure())then
H.noFloor=(H.noFloor or 0)+1
if H.noFloor>90 then OF.gamemodes.abandon("Gilt Frame is played in a round arena - the floor was not found.")end
return
end
if H.nextAt~=nil then
if now>=H.nextAt then
H.nextAt=nil
G.host_next_turn()
end
return
end
if s.phase=="C"and H.choices~=nil and not present(s.painters[1])then
G.host_next_turn()
elseif s.phase=="C"and now>=s.deadline and H.choices~=nil then
local a4=s.painters[1]
G.host_begin(H.choices[2])
if type(a4)=="number"then OF.gamemodes.turn_missed(OF.util.local_from_global(a4))end
elseif s.phase=="D"then
local here=0
local b4={}
for t,g in ipairs(s.painters)do
if present(g)then here=here+1 elseif g~=G.NOBODY then b4[t]=true end
end
local a1=here==0
local list=av(s)
local all=#list>0
for _,g in ipairs(list)do
if not s.guessed[g]and not(H.relay and b4[G.team_of(s,g)])then all=false end
end
local share=(now-s.started)/math.max(1,s.deadline-s.started)
local want=0
for i,at in ipairs(K.HINT_AT)do
if share>=at and i>2-a8()then want=want+1 end
end
if want>(H.hinted or 0)and H.word~=nil then
H.hinted=want
local closed={}
for i=1,#H.word.word do
local cZ=string.sub(H.word.word,i,i)
if cZ~=" "and cZ~="-"and not H.open[i]then closed[#closed+1]=i end
end
if#closed>1 then
H.open[closed[aq(#closed)+1]]=true
s.hint=G.hint_of(H.word.word,H.open)
X()
end
end
if all or a1 or now>=s.deadline then G.host_end_turn()end
elseif s.phase=="R"and now>=s.deadline then
for t,p in ipairs(s.painters)do if p~=G.NOBODY then H.hung[s.turn*10+t]=p end end
G.host_next_turn()
elseif s.phase=="V"and now>=s.deadline then
G.host_tally()
local best,names=OF.gamemodes.best_of(OF.gamemodes.with_role(K.ROLE),function(entry)
return G.book_get(gGlobalSyncTable[K.BOOK],entry.np.globalIndex)
end)
local c_=H.voteWinner~=nil and OF.lang.fill(" - picture of the evening: @",ab(H.voteWinner))or""
if best==nil then
OF.gamemodes.finish("Nobody painted tonight.")
elseif#names>1 then
OF.gamemodes.finish((best==1 and"The gallery closes - a draw at 1 point."or"The gallery closes - a draw at @ points."),nil,best)
else
OF.gamemodes.finish("@ wins the gallery with @ points."..c_,names[1],names[1],best)
end
s.phase="-"
X()
end
end
function mode.on_timeout()
local best,names=OF.gamemodes.best_of(OF.gamemodes.with_role(K.ROLE),function(entry)
return G.book_get(gGlobalSyncTable[K.BOOK],entry.np.globalIndex)
end)
if best==nil then OF.gamemodes.finish("Time - the gallery closes.")
elseif#names>1 then OF.gamemodes.finish((best==1 and"Time - a draw at 1 point."or"Time - a draw at @ points."),nil,best)
else OF.gamemodes.finish("@ wins the gallery with @ points.",names[1],names[1],best)end
end
function mode.still_winnable()return true end
function mode.terms()
return"Paint the word, guess the others' - sooner is worth more"
end
function mode.standing(bi)
local c0=gNetworkPlayers[bi]
if c0==nil then return""end
return tostring(G.book_get(gGlobalSyncTable[K.BOOK],c0.globalIndex))
end
local aL,layout=nil,nil
function G.layout()
local text=gGlobalSyncTable[K.AT]
if type(text)~="string"then return nil end
if aL==text then return layout end
local x,y,z,am,level,area=string.match(text,
"^(%-?%d+) (%-?%d+) (%-?%d+) (%d+) (%-?%d+) (%-?%d+)$")
if x==nil then return nil end
x,y,z,am=tonumber(x),tonumber(y),tonumber(z),tonumber(am)
local L={x=x,y=y,z=z,reach=am,level=tonumber(level),area=tonumber(area),easels={}}
L.crowd=math.min(K.CROWD_R,math.max(150,am-2*K.CROWD_ROW-200))
local back=math.min(300,math.max(0,am-L.crowd-2*K.CROWD_ROW-200))
L.easels[1]={x=x,y=y,z=z-back,yaw=0}
local c1=math.max(420,math.min(K.RELAY_GAP,(am-300)/1.5))
for t=1,4 do
L.easels[1+t]={x=x+(t-2.5)*c1,y=y,z=L.easels[1].z,yaw=0}
end
aL,layout=text,L
return L
end
function G.easel_spot(s,t)
local L=G.layout()
if L==nil then return nil end
if s==nil or next(s.teams)==nil then return L.easels[1]end
return L.easels[1+(t or 1)]or L.easels[1]
end
local aa=O.easel_frame
G.easel_frame=aa
local function bt(dt,z0,x1,z1)
return math.floor(math.atan(x1-dt,z1-z0)*0x8000/math.pi)%0x10000
end
function G.my_place(s)
local g=N()
if g==nil or s==nil then return nil end
local L=G.layout()
if L==nil then return nil end
local t=G.painter_team(s,g)
if t~=nil and(s.phase=="C"or s.phase=="D")then
local e=G.easel_spot(s,t)
local fx,fz,du,dv,c2,_,c3=aa(e)
local c4,pz=c2+du*K.PAINTER_SIDE+fx*K.PAINTER_OUT,c3+dv*K.PAINTER_SIDE+fz*K.PAINTER_OUT
return c4,e.y,pz,bt(c4,pz,c2,c3)
end
local aZ=next(s.teams)~=nil and G.team_of(s,g)or nil
local e=G.easel_spot(s,aZ)
local aD,mine={},0
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do
local gg=entry.np.globalIndex
if(aZ==nil or G.team_of(s,gg)==aZ)and G.painter_team(s,gg)==nil then aD[#aD+1]=gg end
end
table.sort(aD)
for i,dw in ipairs(aD)do if dw==g then mine=i end end
local n=math.max(1,#aD)
local aE=aZ~=nil and 4 or 8
local row=math.floor(math.max(0,mine-1)/aE)
local bK=math.min(aE,n-row*aE)
local k=(math.max(1,mine)-1)%aE
local b5=aZ~=nil and 0.7 or 1.5
local co=bK>1 and((k/(bK-1))-0.5)*b5 or 0
local r=L.crowd+row*K.CROWD_ROW
local dA,dB,_,_,c5,_,c6=aa(e)
local c7=math.atan(dA,dB)
local c8,c9=c5+math.sin(c7+co)*r,c6+math.cos(c7+co)*r
return c8,e.y,c9,bt(c8,c9,c5,c6)
end
function G.step_button(cA,button,frame)
return O.step_button(S,cA,button,frame)
end
function G.forget_steps()S.stepHeld={}end
local function bD(dC,dD)
return O.tray_hit(S,dC,dD)
end
G.tray_hit=bD
local function ai()
return O.mouse_state(S)
end
local function ad(on)
O.hold_mouse(S,K.KEY,on)
end
local function bU(op)
local s=G.state()
local g=N()
local bE=s~=nil and g~=nil and G.painter_team(s,g)or nil
if bE==nil then return end
G.take_op(bE,op)
local data={ofp=K.PACKET_OP,t=bE,k=op.k,n=op.n or 0,c=op.c,z=op.z,p=op.p,
x=op.x,y=op.y}
if OF.util.is_host()then G.send_round(OF.packet_stamp(data),g)
else OF.util.send_to_host(OF.packet_stamp(data))end
end
function G.paint_input(m,c)
local s=G.state()
local g=N()
local b6=s~=nil and g~=nil and G.painter_team(s,g)or nil
return O.paint_input(m,c,S,bU,K.KEY,b6~=nil and a6(b6)or nil)
end
function mode.before_mario_update(m)
if m.playerIndex~=0 or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local c=m.controller
local s=G.state()
if c==nil or s==nil then return end
local g=N()
local bF=g~=nil and G.painter_team(s,g)or nil
local x,y,z,yaw=G.my_place(s)
if x~=nil then
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.y=yaw
if m.action~=ACT_IDLE and m.action~=ACT_PANTING then set_mario_action(m,ACT_IDLE,0)end
end
local bV=c.buttonPressed or 0
local function aF(b)return OF.util.has_flag(bV,b)end
local dir=0
if math.abs(c.stickX)>40 then
if not S.stickHeld then dir=c.stickX>0 and 1 or-1 end
S.stickHeld=true
elseif math.abs(c.stickY)>40 then
if not S.stickHeld then dir=c.stickY<0 and 1 or-1 end
S.stickHeld=true
else
S.stickHeld=false
end
if bF~=nil and(s.phase=="C"or s.phase=="D")and OF.util.asks(OF.input,"hold_dpad")then
OF.input.hold_dpad(K.KEY,true)
end
if bF~=nil and s.phase=="C"and S.choices~=nil then
local fr=P()
if G.step_button(c.buttonDown or 0,R_JPAD,fr)then dir=1 end
if G.step_button(c.buttonDown or 0,L_JPAD,fr)then dir=-1 end
if dir~=0 then S.pickSel=math.max(1,math.min(#S.choices,S.pickSel+dir))end
ad(true)
local md,dE=ai()
if aF(A_BUTTON)and not OF.util.has_flag(md,R_MOUSE_BUTTON or 4)then
S.waitRelease=true
br("pick",S.pickSel)
end
if OF.util.has_flag(dE,L_MOUSE_BUTTON or 1)and S.choiceHit~=nil then
S.waitRelease=true
br("pick",S.choiceHit)
end
elseif bF~=nil and s.phase=="D"then
G.paint_input(m,c)
elseif s.phase=="D"and S.wheel~=nil then
ad(true)
if dir~=0 then S.wheelSel=(S.wheelSel-1+dir)%#S.wheel+1 end
local dF,mp=ai()
if aF(A_BUTTON)or(OF.util.has_flag(mp,L_MOUSE_BUTTON or 1)and S.wheelHit~=nil)then
local pick=OF.util.has_flag(mp,L_MOUSE_BUTTON or 1)and S.wheelHit or S.wheelSel
br("wheelpick",pick)
S.wheel=nil
S.wheelSpent=true
end
if aF(B_BUTTON)and not OF.util.has_flag(dF,L_MOUSE_BUTTON or 1)then S.wheel=nil end
elseif s.phase=="D"and aF(Z_TRIG)and not S.wheelSpent and not s.guessed[g or-1]then
br("wheel")
elseif s.phase=="V"then
ad(true)
local n=#C.gallery
if n>0 then
if dir~=0 then S.voteSel=(S.voteSel-1+dir)%n+1 end
local dW,dG=ai()
local pick=nil
if aF(A_BUTTON)then pick=S.voteSel end
if OF.util.has_flag(dG,L_MOUSE_BUTTON or 1)and S.voteHit~=nil then pick=S.voteHit end
if pick~=nil then
local bL=C.gallery[pick]
if bL~=nil and bL.painter~=g then
S.voteSel=pick
OF.util.publish_row(0,K.VOTE,bL.turn*10+bL.team)
OF.gamemodes.cue("chime",nil,"gtvote")
end
end
end
else
ad(false)
end
OF.input.freeze(m)
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local s=G.state()
if s==nil then return end
local g=N()
if g~=nil then
local cp=G.book_get(gGlobalSyncTable[K.BOOK],g)
local row=gPlayerSyncTable[0]
if row~=nil and tonumber(row.ofScore)~=cp then OF.util.publish_row(0,"ofScore",cp)end
end
if s.turn~=S.lastTurn then
S.lastTurn=s.turn
local b7=S.heardTurn~=nil and S.heardTurn==s.turn
if s.phase~="C"and not b7 then S.choices=nil end
if not b7 then S.word=nil end
S.wheel,S.wheelMiss,S.close,S.wheelSpent=nil,nil,nil,nil
S.saidRight,S.rightOrder={},{}
S.stroke,S.pending=nil,{}
end
local beat=tostring(s.turn)..s.phase
if S.bannerBeat~=beat then
S.bannerBeat=beat
S.banner=nil
if OF.util.asks(OF.hud,"banner_drop")then OF.hud.banner_drop(K.HAS_IT)end
end
if s.phase=="D"then
local bM=false
for cB in pairs(s.guessed)do
if not S.saidRight[cB]then
S.saidRight[cB]=true
S.rightOrder[#S.rightOrder+1]=cB
bM=true
end
end
if bM then
local list,n=S.rightOrder,#S.rightOrder
local text
if n==1 then text=OF.lang.fill("@ has it!",ab(list[1]))
elseif n==2 then text=OF.lang.fill("@ and @ have it!",ab(list[1]),ab(list[2]))
else text=OF.lang.fill("@ and @ more have it!",ab(list[n]),tostring(n-1))end
S.banner={text=text,at=P()}
OF.gamemodes.cue("chime",nil,"gtright")
end
end
if s.phase=="R"and S.hungTurn~=s.turn then
S.hungTurn=s.turn
for t,p in ipairs(s.painters)do if p~=G.NOBODY then
local copy={}
local cells=G.canvas(t)
for i=1,#cells do copy[i]=cells[i]end
C.gallery[#C.gallery+1]={turn=s.turn,team=t,painter=p,word=s.word,cells=copy}
end end
OF.gamemodes.round_sound_throttled("gtreveal",20,SOUND_MENU_STAR_SOUND,nil)
end
end
G.draw_small=O.draw_small
function G.draw_on_easel(e,cells,keep)
return O.draw_on_easel(e,cells,keep and S or nil)
end
function G.quad_point(u,v)
return O.quad_point(S.quad,u,v)
end
local function bj(o)return o~=nil and OF.util.owns(o)end
local b8={}
local function own(geo)
if b8[geo]==nil then b8[geo]=OF.util.optional("smlua_model_util_get_id",nil,geo)or false end
return b8[geo]or nil
end
local function b9(name,model,x,y,z,yaw)
local o=S.props[name]
if o~=nil and not bj(o)then o=nil end
if o==nil and model~=nil then
o=OF.util.optional("spawn_non_sync_object",nil,id_bhvStaticObject,model,x,y,z,nil)
if o~=nil then OF.util.own(o,id_bhvStaticObject)end
S.props[name]=o
end
if o==nil then return nil end
o.oPosX,o.oPosY,o.oPosZ=x,y,z
o.oFaceAngleYaw=yaw or 0
OF.util.optional("obj_scale",nil,o,K.MODEL_K*K.EASEL_SCALE)
OF.util.optional("obj_set_gfx_pos_from_pos",nil,o)
S.props[name.."#seen"]=true
return o
end
local function sweep()
for name,o in pairs(S.props)do
if type(o)~="boolean"and string.sub(name,-5)~="#seen"and not S.props[name.."#seen"]then
if bj(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
S.props[name]=nil
end
end
for name in pairs(S.props)do if string.sub(name,-5)=="#seen"then S.props[name]=nil end end
end
local function bk()
for name,o in pairs(S.props)do
if type(o)~="boolean"and bj(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
S.props={}
end
function mode.scenery()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local s=G.state()
local L=G.layout()
if s==nil or L==nil then return end
local first,ca=1,1
if next(s.teams)~=nil then first,ca=2,5 end
for i=first,ca do
local e=L.easels[i]
if e~=nil then
local dH,dI,dJ,dK=aa(e)
b9("easel"..i,own("of_gf_easel_geo"),e.x,e.y,e.z,e.yaw)
b9("pot"..i,own("of_gf_pot_geo"),e.x+dJ*(K.PAINTER_SIDE+90)+dH*10,e.y,
e.z+dK*(K.PAINTER_SIDE+90)+dI*10,e.yaw)
end
end
sweep()
G.hold_camera()
end
K.CLIP_PAINT,K.CLIP_PONDER,K.CLIP_CHEER="of_gt_paint","of_gt_ponder","of_gt_cheer"
local aw={}
function G.mario_update(m)
local i0=m.playerIndex or 0
if gGlobalSyncTable.ofGmKey~=K.KEY and not aw[i0]then return end
local A=OF.anim
local function off()
if aw[i0]then
aw[i0]=nil
if A~=nil and OF.util.asks(A,"let_go")then A.let_go(m)end
end
end
local s=G.state()
local np=gNetworkPlayers[i0]
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or s==nil or A==nil or np==nil or not np.connected
or not OF.util.asks(A,"wear")then
return off()
end
local g=np.globalIndex
local cC=OF.groups
if cC~=nil and cC.has_list(cC.MODE)and(cC.of(i0)~=cC.MODE or cC.mine()~=cC.MODE)then return off()end
local name
local frame=P()+i0*13
if G.painter_team(s,g)~=nil and s.phase=="D"then
name=K.CLIP_PAINT
elseif s.guessed[g]then
name=K.CLIP_CHEER
elseif s.phase=="D"then
name=K.CLIP_PONDER
else
return off()
end
if A.wear(m,name,frame)then aw[i0]=true else off()end
end
G.worn=aw
function G.hold_camera()
local st=gLakituState
local bG=OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()
local gs=G.state()
local g=N()
local cD=gs~=nil and g~=nil and(G.painter_team(gs,g)or(next(gs.teams)~=nil and G.team_of(gs,g)))
or nil
local e=gs~=nil and G.easel_spot(gs,cD)or nil
if st==nil or e==nil or bG
or(OF.util.asks(OF.util,"round_screen")and not OF.util.round_screen())then
if S.cam then
S.cam=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(K.KEY)end
end
return
end
if not S.cam and OF.util.asks(OF.util,"lend_free_cam")then
OF.util.lend_free_cam(K.KEY)
S.cam=true
end
local dL,dM,rx,rz,da,db,dc=aa(e)
local dN,py,dO=da+dL*K.CAM_OUT+rx*K.CAM_SIDE,db+K.CAM_LIFT,dc+dM*K.CAM_OUT+rz*K.CAM_SIDE
local lx,ly,lz=da+rx*K.CAM_LOOK_SIDE,db-K.CAM_LOOK_DOWN,dc+rz*K.CAM_LOOK_SIDE
for _,v in ipairs({st.pos,st.curPos,st.goalPos})do v.x,v.y,v.z=dN,py,dO end
for _,v in ipairs({st.focus,st.curFocus,st.goalFocus})do v.x,v.y,v.z=lx,ly,lz end
st.posHSpeed,st.posVSpeed,st.focHSpeed,st.focVSpeed=0,0,0,0
end
local function H_()return OF.hud end
local ap,ak=O.clear_board,O.clear_corner
local function cb(cE)
return(string.gsub(cE or"",".",function(dd)return dd==" "and"   "or dd.." "end))
end
local function tw(text,token)return H_().ink_width(text,token or"body")end
local T=O.chip_row
local ax={
paint=O.KEYS.paint,rub=O.KEYS.rub,fill=O.KEYS.fill,colour=O.KEYS.colour,
size=O.KEYS.size,undo=O.KEYS.undo,clear=O.KEYS.clear,
pick={pad="A",mouse="left",key="Jump"},
choose={pad="DPAD",padText="<>",key="D<+D>"},
wheel={pad="Z",key="Crouch"},
back={pad="B",key="Punch"},
}
G.KEYS=ax
function G.hud_tray(s,dP,dQ,left)
return O.hud_tray(S,dP,dQ)
end
function G.hud_guess(s,de,df,g)
local H=H_()
local u=math.min(de/1920,df/1080)
local pad=math.max(8,math.floor(14*u))
local bH=math.max(16,math.floor(30*u))
local share=(U()-s.started)/math.max(1,s.deadline-s.started)
local line=s.guessed[g or-1]and OF.lang.t("You have it - watch the others guess")
or OF.lang.t("Type your guess in the chat")
local aG=nil
if not s.guessed[g or-1]and aR()and not S.wheelSpent and share>=K.WHEEL_FROM then
aG={{ax.wheel,OF.lang.t("Word wheel - one try")}}
end
local ay=nil
if S.close~=nil and P()-S.close.at<90 then
ay=OF.lang.fill("\"@\" is close!",S.close.text)
elseif S.wheelMiss~=nil then
ay=OF.lang.fill("Not @ - the wheel is spent",S.wheelMiss)
end
local aM=math.max(bH,math.floor(34*u))
local w=tw(line,"body")
if aG~=nil then w=w+H.S.s6+T(aG,0,0,bH,false)end
if ay~=nil then w=math.max(w,tw(ay,"body"))end
w=math.floor(w+2*pad)
local h=aM+2*pad+(ay~=nil and aM or 0)
local x=math.floor(de-H.MARGIN-w)
local y=ak(x,math.floor(df*0.62),w,h)
H.plate(x,y,w,h,{alpha=0.92,strip=s.guessed[g or-1]and"good"or"accent"})
local cF=y+pad+aM/2
local lw=H.text_mid(line,x+pad,cF,"body",s.guessed[g or-1]and"good"or"ink",255)
if aG~=nil then T(aG,x+pad+lw+H.S.s6,cF,bH)end
if ay~=nil then H.text_mid(ay,x+pad,cF+aM,"body","warn",255)end
end
function G.hud_choose(s,cl,dg,left)
local H=H_()
local u=math.min(cl/1920,dg/1080)
local pad=math.max(8,math.floor(16*u))
local n=#S.choices
local bw=math.floor(math.min(360*u,(cl-2*H.MARGIN-(n-1)*pad)/n))
local bl=math.floor(118*u)
local y=math.floor(dg*0.42)
local x0=ap(math.floor((cl-(n*bw+(n-1)*pad))/2),y,n*bw+(n-1)*pad,bl*2+4*pad)
S.choiceHit=nil
local box=S.choiceBox or{}
box[1],box[2],box[3],box[4],box[5]=x0,y,bw,bl,pad
S.choiceBox=box
local mx=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))
local my=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))
for i,cG in ipairs(S.choices)do
local x=x0+(i-1)*(bw+pad)
local hot=i==S.pickSel
if mx~=nil and my~=nil and mx>=x and mx<x+bw and my>=y and my<y+bl then
hot=true
S.choiceHit=i
end
if hot then H.rect(x-4,y-4,bw+8,bl+8,"accent",255)end
H.plate(x,y,bw,bl,{alpha=0.96,lit=hot})
local word=string.upper(cG.word)
local cH=math.min(1,(bw-2*pad)/math.max(1,tw(word,"heading")))
H.text_centred(word,x+bw/2,y+bl*0.4,"heading",hot and"accent"or"ink",255,cH)
local diff=cG.d=="e"and OF.lang.t("easy")or(cG.d=="h"and OF.lang.t("hard")or OF.lang.t("medium"))
H.text_centred(diff,x+bw/2,y+bl*0.76,"body","mute",255)
end
local bI=math.max(16,math.floor(30*u))
local bN={{ax.choose,OF.lang.t("Pick")},{ax.pick,OF.lang.t("Paint this one")}}
local own=R()and OF.lang.fill("Or type your own word in the chat (@ to @ letters)",
tostring(K.OWN_LEAST),tostring(K.OWN_MOST))or nil
local refused=nil
if S.ownRefused~=nil and P()-S.ownRefused.at<120 then
refused=OF.lang.fill("Not taken: @",OF.lang.t(S.ownRefused.text or"not a word"))
end
local aN=math.max(bI,math.floor(34*u))
local w=T(bN,0,0,bI,false)
if own~=nil then w=math.max(w,tw(own,"body"))end
if refused~=nil then w=math.max(w,tw(refused,"body"))end
w=math.floor(w+2*pad)
local lines=1+(own~=nil and 1 or 0)+(refused~=nil and 1 or 0)
local h=lines*aN+2*pad
local px,py=ap(math.floor((cl-w)/2),y+bl+2*pad,w,h),y+bl+2*pad
H.plate(px,py,w,h,{alpha=0.92,strip="accent"})
local cy=py+pad+aN/2
T(bN,px+pad,cy,bI)
if own~=nil then
cy=cy+aN
H.text_mid(own,px+pad,cy,"body","ink",235)
end
if refused~=nil then H.text_mid(refused,px+pad,cy+aN,"body","warn",255)end
end
local function a2(s,g,painting)
local left=math.max(0,math.ceil(s.deadline-U()))
if s.phase=="C"then
if painting then return OF.lang.t("Choose what to paint"),left,"accent"end
return OF.lang.fill("@ is choosing a word",ab(s.painters[1]or-1)),left,"accent"
elseif s.phase=="R"then
return OF.lang.fill("The word was @",string.upper(s.word or"")),nil,"target"
elseif s.phase=="V"then
return OF.lang.t("The gallery - vote for the picture of the evening"),left,"accent"
elseif s.phase=="D"then
if painting and S.word~=nil then return OF.lang.fill("Paint: @",string.upper(S.word)),left,"accent"end
if s.guessed[g or-1]then return OF.lang.t("You have it!"),left,"good"end
return cb(string.upper(s.hint or"")),left,"accent"
end
return nil
end
function G.hud_easel()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if OF.util.asks(OF.replay,"playing")and OF.replay.playing()~=nil then return end
local s=G.state()
if s==nil or not(s.phase=="D"or s.phase=="R"or s.phase=="C")then return end
local g=N()
local painting=g~=nil and G.painter_team(s,g)or nil
local cc=painting or(next(s.teams)~=nil and(g~=nil and G.team_of(s,g)or 1)or nil)
local e=G.easel_spot(s,cc)
if e==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
G.draw_on_easel(e,G.canvas(cc or 1),true)
end
function mode.hud()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local s=G.state()
local H=H_()
if s==nil or H==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local sw,sh=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local g=N()
local dh=g~=nil and G.team_of(s,g)or 1
local painting=g~=nil and G.painter_team(s,g)or nil
local left=math.max(0,math.ceil(s.deadline-U()))
S.tray=nil
local text,cd,cI=a2(s,g,painting)
if text~=nil and text~=""then
H.state_line("gtword",text,{prio=70,tone=cI,figure=cd,
urgent=s.phase=="D"and left<=10})
end
if S.banner~=nil and S.bannerShown~=S.banner then
S.bannerShown=S.banner
if not(OF.util.asks(H,"banner_retext")and H.banner_retext(K.HAS_IT,S.banner.text))then
H.banner("roundstate",S.banner.text,nil,{quiet=true,tag=K.HAS_IT})
end
end
local aO=OF.gamemodes.score_board(K.ROLE,function(dR)
local di=gNetworkPlayers[dR]
if di==nil then return 0 end
return G.book_get(gGlobalSyncTable[K.BOOK],di.globalIndex)
end,function(score,entry)
local dj=gNetworkPlayers[entry.localIndex]
local mark=(dj~=nil and s.guessed[dj.globalIndex])and" *"or""
return tostring(score)..mark
end)
if OF.util.asks(OF.gamemodes,"board_cap")then
aO=OF.gamemodes.board_cap(aO,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
if#aO>0 then
OF.util.board(sw*0.03,sh*0.24,OF.lang.t("Gallery points"),aO,{width=200,column=150})
end
if s.phase=="C"then
if painting and S.choices~=nil then G.hud_choose(s,sw,sh,left)end
elseif s.phase=="V"then
G.hud_vote(s,sw,sh,left)
return
elseif s.phase=="D"then
if painting then
G.hud_tray(s,sw,sh,left)
O.hud_cursor(S)
elseif S.wheel~=nil then
G.hud_wheel(sw,sh)
else
G.hud_guess(s,sw,sh,g)
end
end
end
function G.hud_wheel(dl,dm)
local H=H_()
local u=math.min(dl/1920,dm/1080)
local n=#S.wheel
local pad=math.max(8,math.floor(16*u))
local az=math.floor(52*u)
local bn=0
for _,word in ipairs(S.wheel)do bn=math.max(bn,tw(string.upper(word),"heading"))end
local bo=math.max(16,math.floor(30*u))
local bO={{ax.pick,OF.lang.t("Answer")},{ax.back,OF.lang.t("Close")}}
local hw=T(bO,0,0,bo,false)
local ce=OF.lang.t("Which word is it? One try.")
local w=math.floor(math.max(2*(bn+2*pad)+pad,hw,tw(ce,"body"))+2*pad)
local rows=math.ceil(n/2)
local h=math.floor(pad*4+az*(rows+1)+bo)
local x,y=math.floor((dl-w)/2),math.floor(dm*0.5-h/2)
H.plate(x,y,w,h,{alpha=0.96,strip="accent"})
H.text_mid(ce,x+pad,y+pad+az/2,"body","accent",255)
S.wheelHit=nil
local cJ=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))
local cK=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))
local aI=math.floor((w-3*pad)/2)
for i,word in ipairs(S.wheel)do
local col,row=(i-1)%2,math.floor((i-1)/2)
local cf,by=x+pad+col*(aI+pad),y+2*pad+az*(row+1)
local hot=i==S.wheelSel
if cJ~=nil and cK~=nil and cJ>=cf and cJ<cf+aI and cK>=by and cK<by+az-4 then
hot=true
S.wheelHit=i
end
H.rect(cf,by,aI,az-6,hot and"plateHi"or"shade",hot and 255 or 150)
if hot then H.rect(cf,by+az-9,aI,3,"accent",255)end
local label=string.upper(word)
local cL=math.min(1,(aI-2*pad)/math.max(1,tw(label,"heading")))
H.text_in(label,cf,by,aI,az-6,"heading",hot and"accent"or"ink",255,cL)
end
T(bO,x+math.floor((w-hw)/2),y+h-pad-bo/2,bo)
end
function G.hud_vote(s,cm,cn,left)
local H=H_()
local u=math.min(cm/1920,cn/1080)
local n=#C.gallery
if n==0 then return end
local aJ=math.min(4,n)
local rows=math.ceil(n/aJ)
local pad=math.max(8,math.floor(14*u))
local a_=math.floor(40*u)
local a0=math.floor(math.min((cm*0.8/aJ-2*pad)/(K.W/2),
(cn*0.66/rows-a_-2*pad)/(K.H/2)))
a0=math.max(2,a0)
local pw,ph=a0*K.W/2,a0*K.H/2
local cw,bP=pw+2*pad,ph+a_+2*pad
local dS=math.floor((cm-(aJ*cw+(aJ-1)*pad))/2)
local y0=math.floor(cn*0.16)
S.voteHit=nil
local cM=tonumber(OF.util.optional("djui_hud_get_mouse_x",nil))
local cN=tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))
local cg=gPlayerSyncTable[0]
local mine=cg~=nil and tonumber(cg[K.VOTE])or 0
for i,bu in ipairs(C.gallery)do
local dT=(i-1)%aJ
local dU=math.floor((i-1)/aJ)
local x,y=dS+dT*(cw+pad),y0+dU*(bP+pad)
local hot=i==S.voteSel
if cM~=nil and cN~=nil and cM>=x and cM<x+cw and cN>=y and cN<y+bP then
hot=true
S.voteHit=i
end
local bQ=mine==bu.turn*10+bu.team
if hot then H.rect(x-4,y-4,cw+8,bP+8,"accent",255)end
H.plate(x,y,cw,bP,{alpha=0.96,lit=hot,strip=bQ and"good"or nil})
G.draw_small(bu.cells,x+pad,y+pad,a0)
local label=OF.lang.fill("@ - @",string.upper(bu.word or""),ab(bu.painter))
local cO=math.min(1,(cw-2*pad)/math.max(1,tw(label,"body")))
H.text_centred(label,x+cw/2,y+pad+ph+a_/2,"body",bQ and"good"or"ink",255,cO)
end
local bJ=math.max(16,math.floor(30*u))
local bR={{ax.pick,OF.lang.t("Vote - not your own")}}
local dV=T(bR,0,0,bJ,false)
local w,h=math.floor(dV+2*pad),bJ+2*pad
local cP=math.floor((cm-w)/2)
local py=ak(cP,math.floor(cn-H.MARGIN-h),w,h)
H.plate(cP,py,w,h,{alpha=0.92,strip="accent"})
T(bR,cP+pad,py+h/2,bJ)
end
function mode.cleanup()
bk()
ad(false)
for dn in pairs(aw)do
local m=gMarioStates[dn]
aw[dn]=nil
if m~=nil and OF.util.asks(OF.anim,"let_go")then OF.anim.let_go(m)end
end
if S.cam then
S.cam=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(K.KEY)end
end
if OF.util.is_host()then
OF.util.publish(K.STATE,nil)
OF.util.publish(K.BOOK,nil)
OF.util.publish(K.AT,nil)
OF.util.publish("ofM_GtSalt",nil)
H.s=nil
end
local row=gPlayerSyncTable[0]
if row~=nil and row[K.VOTE]~=nil then OF.util.publish_row(0,K.VOTE,nil)end
aY()
return true
end
OF.gamemodes.hook(mode,HOOK_ON_CHAT_MESSAGE,function(m,bW)return G.on_chat_message(m,bW)end)
OF.gamemodes.hook(mode,HOOK_MARIO_UPDATE,function(m)G.mario_update(m)end)
if HOOK_ON_HUD_RENDER_BEHIND~=nil then
OF.gamemodes.hook(mode,HOOK_ON_HUD_RENDER_BEHIND,function()G.hud_easel()end)
end
OF.gamemodes.register(mode)
