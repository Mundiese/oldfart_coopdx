OF=OF or{}
OF.inkrelay=OF.inkrelay or{}
local G=OF.inkrelay
local J=OF.canvas
local K={}
G.K=K
K.KEY="inkrelay"
K.ROLE="player"
K.GUEST="guest"
K.STATE="ofM_IrS"
K.AT="ofM_IrAt"
K.FAV="ofM_IrFav"
K.STAR="ofIrStar"
K.PACKET_TASK,K.PACKET_PIC,K.PACKET_SAY,K.PACKET_ASK,K.PACKET_PAGE,K.PACKET_NOTE=
"irtask","irpic","irsay","irask","irpage","irnote"
K.MAPS={"the_plate","bowser1","bowser2","bowser3","desert_cage"}
K.CHAIN_MOST=8
K.CHAIN_LEAST=3
K.TIMES={
normal={first=45,draw=90,write=40},
fast={first=25,draw=45,write=20},
memory={first=45,draw=90,write=40,step=10,least=50,peek=6},
}
K.HURRY_HALF=15
K.HURRY_ALL=2
K.COLLECT=5
K.BELL_LEAD=2
K.HANDOVER=2
K.CHECK_EVERY=8
K.SHOW_INTRO,K.SHOW_TITLE,K.SHOW_TEXT,K.SHOW_PIC,K.SHOW_LOST,K.SHOW_END,K.SHOW_HELD=4,4,6,8,3,8,25
K.PAGE_LEAST=1
K.FINALE=15
K.TEXT_LEAST,K.TEXT_MOST=3,60
K.SLICE,K.SLICES=240,8
K.SEND_PER_FRAME=6
K.RING_PER,K.RING_LEAST,K.RING_EDGE=105,520,420
K.SHOW_SCALE=3.0
K.STAND_SIDE,K.STAND_OUT=70,60
K.CAM_OUT,K.CAM_LIFT,K.CAM_LOOK_DOWN=560,10,30
K.SHOW_CAM_OUT,K.SHOW_CAM_LIFT,K.SHOW_LOOK_DOWN=840,70,80
K.CROWD_R,K.CROWD_ROW=300,120
K.CLIP_PAINT,K.CLIP_PONDER,K.CLIP_CHEER="of_gt_paint","of_gt_ponder","of_gt_cheer"
G.BUILDER={
{"a sleepy","a tiny","a giant","an angry","a happy","a nervous","a fancy","a soggy",
"a spooky","a shiny","a grumpy","a sneaky","a dancing","a frozen","a flying","a royal",
"a hungry","a brave","a lazy","a confused","a golden","a wobbly","a secret","a famous"},
{"Goomba","Boo","Toad","Yoshi","Bob-omb","penguin","Lakitu","Thwomp","Koopa",
"Chain Chomp","Piranha Plant","plumber","wizard","pirate","chef","knight","cat","dog",
"snowman","robot","ghost","astronaut","dragon","snail"},
{"juggles coins","rides a shell","bakes a cake","climbs a tower","reads a map",
"sings to the moon","hides in a pipe","chases a star","paints a castle","eats spaghetti",
"surfs on lava","sleeps on a cloud","plays the drums","fights a cactus","walks a dog",
"flies a kite","digs for treasure","skates on ice","fixes a pipe","steals a crown",
"waters a flower","builds a snowman","races a turtle","dances in the rain"},
}
G.BUILDER_ROWS={"How","Who","Does what"}
function G.built(cJ)
local B=G.BUILDER
return B[1][cJ[1]].." "..B[2][cJ[2]].." "..B[3][cJ[3]]
end
local function T()
return OF.gamemodes.since_start()or 0
end
local function N()
return OF.util.optional("get_global_timer",0)or 0
end
local function O()
local d6=gNetworkPlayers[0]
return d6~=nil and d6.globalIndex or nil
end
local function al(g)
local d7=OF.util.local_from_global(g)
local d8=d7~=nil and gNetworkPlayers[d7]or nil
return d8~=nil and OF.util.display_name(d8.name)or OF.lang.t("somebody who left")
end
G.name_of=al
local b3=J.CODE
local function aO(n)return string.sub(b3,n+1,n+1)end
local function ax(eM)
local at=string.find(b3,eM,1,true)
return at~=nil and at-1 or nil
end
function G.clean(text)
if type(text)~="string"then return nil,"not a sentence"end
if OF.util.asks(OF.util,"plain")then text=OF.util.plain(text)end
text=string.gsub(text,"[%c\\]"," ")
text=string.gsub(text,"%s+"," ")
text=string.match(text,"^%s*(.-)%s*$")or""
if#text<K.TEXT_LEAST then return nil,"too short"end
if#text>K.TEXT_MOST then return nil,"too long"end
if string.find(text,"[^%w%s%.,!%?'%-:;&%(%)\128-\255]")then return nil,"letters and plain marks only"end
if not string.find(text,"%a")then return nil,"not a sentence"end
if OF.util.asks(OF.filter,"blocks")and OF.filter.blocks(text)~=nil then
return nil,"a word the lobby filters"
end
return text
end
function G.kind_of(style,t)
if t==0 then return"w"end
if style=="m"then return"d"end
return(t%2==1)and"d"or"w"
end
function G.offsets(n,steps)
local d={0}
if steps>n then
for t=1,steps-1 do d[#d+1]=t%math.max(1,n)end
return d
end
local lo,hi=1,n-1
for t=1,steps-1 do
if t%2==1 then d[#d+1]=lo;lo=lo+1
else d[#d+1]=hi;hi=hi-1 end
end
return d
end
function G.pack(s)
local done,cK={},{}
for g in pairs(s.done)do done[#done+1]=g end
table.sort(done)
for i,g in ipairs(done)do done[i]=aO(g)end
for i,g in ipairs(s.ring)do cK[i]=aO(g)end
return table.concat({s.phase,tostring(s.step),string.format("%.0f",s.deadline),tostring(s.steps),
string.format("%.0f",s.started),table.concat(done),tostring(s.album),tostring(s.page),
tostring(s.albums),s.style,s.kind,table.concat(cK),tostring(s.owner)},";")
end
function G.unpack(text)
if type(text)~="string"then return nil end
local f={}
for part in string.gmatch(text..";","([^;]*);")do f[#f+1]=part end
if#f<13 then return nil end
local s={phase=f[1],step=tonumber(f[2])or 0,deadline=tonumber(f[3])or 0,
steps=tonumber(f[4])or 0,started=tonumber(f[5])or 0,done={},album=tonumber(f[7])or 0,
page=tonumber(f[8])or 0,albums=tonumber(f[9])or 0,style=f[10],kind=f[11],ring={},
owner=tonumber(f[13])or-1}
for eN in string.gmatch(f[6],".")do
local g=ax(eN)
if g~=nil then s.done[g]=true end
end
for eO in string.gmatch(f[12],".")do
local g=ax(eO)
if g~=nil then s.ring[#s.ring+1]=g end
end
return s
end
local cache={text=nil,s=nil}
function G.state()
local text=gGlobalSyncTable[K.STATE]
if cache.text~=text then cache={text=text,s=G.unpack(text)}end
return cache.s
end
function G.favourites()
local out={}
local text=gGlobalSyncTable[K.FAV]
if type(text)~="string"then return out end
for i=1,#text-1,2 do
local p,c=ax(string.sub(text,i,i)),ax(string.sub(text,i+1,i+1))
out[#out+1]={page=p or 0,stars=c or 0}
end
return out
end
local function ay(s,g)
for i,eP in ipairs(s.ring)do if eP==g then return i,#s.ring end end
return nil,#s.ring
end
G.ring_slot=ay
local S={
tasks={},task=nil,board=nil,draft=nil,draftSaid=nil,done=false,
builder={1,1,1},row=1,stickHeld=false,lastStep=-1,lastPhase=nil,
show={},inbox={},subSeq=0,subSent=nil,subAt=0,finalSent=-1,
props={},cam=false,note=nil,starAlbum=0,lastPage=nil,lastAlbum=nil,
colour=1,size=2,mouseWas=0,stepHeld={},said={},
}
G.S=S
local function am()
if S.board==nil then S.board=J.board()end
return S.board
end
G.my_board=am
local function a5(op)
J.take_op(am(),op)
end
local function az(a,e)
local aP=S.show[a]
if aP==nil then aP={owner=-1,pages={}}S.show[a]=aP end
local page=aP.pages[e]
if page==nil then page={}aP.pages[e]=page end
return page,aP
end
G.show_page=az
function G.pic_packets(cy,id,text,cl)
local out={}
local per=K.SLICE*K.SLICES
local n=math.max(1,math.ceil(#text/per))
for i=1,n do
local dj=string.sub(text,(i-1)*per+1,i*per)
local data={ofp=K.PACKET_PIC,p=cy,id=id,i=i,n=n}
for j=1,K.SLICES do
local sl=string.sub(dj,(j-1)*K.SLICE+1,j*K.SLICE)
if sl~=""then data["s"..j]=sl end
end
if cl~=nil then for k,v in pairs(cl)do data[k]=v end end
out[#out+1]=data
end
return out
end
function G.take_part(from,data)
local key=tostring(data.p)..":"..tostring(from)..":"..tostring(data.id)
local box=S.inbox[key]
if box==nil or box.n~=data.n then
box={n=data.n,got=0,parts={},at=N()}
S.inbox[key]=box
end
if data.i<1 or data.i>box.n then return nil end
if box.parts[data.i]==nil then box.got=box.got+1 end
local bl={}
for j=1,K.SLICES do
local sl=data["s"..j]
if type(sl)=="string"then bl[#bl+1]=sl end
end
box.parts[data.i]=table.concat(bl)
if box.got<box.n then return nil end
S.inbox[key]=nil
return table.concat(box.parts,"",1,box.n)
end
local function bx()
local now=N()
for key,box in pairs(S.inbox)do
if now-box.at>900 then S.inbox[key]=nil end
end
end
local H={s=nil,order={},d={},albums={},work={},subs={},final={},queue={},head=1,
gone={},sentShow={},ownerActive=false,pageAt=0,fav={}}
G.H=H
local function a6(n)
if n<=1 then return 0 end
return math.random(0,n-1)
end
local function aa()
if H.s~=nil then OF.util.publish(K.STATE,G.pack(H.s))end
end
local function present(g)
return g~=nil and not H.gone[g]and OF.util.local_from_global(g)~=nil
end
G.present=present
local function bn(style)
return style=="f"and K.TIMES.fast or(style=="m"and K.TIMES.memory or K.TIMES.normal)
end
function G.step_seconds(style,t,kind)
local dF=bn(style)
if t==0 then return dF.first end
if kind=="w"then return dF.write end
if style=="m"then
return math.max(dF.least,dF.draw-(t-1)*dF.step)+dF.peek
end
return dF.draw
end
function G.chain_for(n,bW)
local want=bW=="six"and 6 or(bW=="four"and 4 or K.CHAIN_MOST)
local steps=math.min(want,K.CHAIN_MOST,math.max(n,1))
return math.max(K.CHAIN_LEAST,steps)
end
function G.round_seconds(style,steps,cL)
local total=K.HANDOVER
for t=0,steps-1 do
local kind=G.kind_of(style,t)
total=total+G.step_seconds(style,t,kind)+K.HANDOVER+(kind=="d"and K.COLLECT or 0)
end
local aT=K.SHOW_TITLE+K.SHOW_END
for t=0,steps-1 do aT=aT+(G.kind_of(style,t)=="d"and K.SHOW_PIC or K.SHOW_TEXT)end
total=total+K.SHOW_INTRO+cL*aT+K.FINALE+30
return math.floor(total)
end
local function bX(a,before)
local dl=H.albums[a]
for e=before-1,1,-1 do
local entry=dl.entries[e]
if entry~=nil and not entry.lost then return entry,e end
end
return nil
end
local function cz(a,t,kind,style)
if t==0 then return{mode="first"}end
local src=bX(a,t+1)
if src==nil then
return{mode=kind=="w"and"first"or"draw"}
end
if kind=="w"then
return{mode=src.kind=="p"and"describe"or"retell",text=src.text,rle=src.rle,src=src.kind}
end
if src.kind=="t"then return{mode="draw",text=src.text,src="t"}end
return{mode=style=="m"and"memory"or"copy",rle=src.rle,src="p"}
end
local function av(g,data)
if not OF.util.is_host()then return end
H.queue[#H.queue+1]={g=g,data=data}
end
function G.host_pump()
if not OF.util.is_host()then return end
local b4=0
while H.head<=#H.queue and b4<K.SEND_PER_FRAME do
local b5=H.queue[H.head]
H.queue[H.head]=nil
H.head=H.head+1
local li=present(b5.g)and OF.util.local_from_global(b5.g)or nil
if li~=nil and li~=0 then
OF.util.send_to_player(li,OF.packet_stamp(b5.data))
b4=b4+1
end
end
if H.head>#H.queue then H.queue,H.head={},1 end
end
local function bY(g,t,kind,aw)
if not OF.util.is_host()then return end
local mine={t=t,k=kind,mode=aw.mode,text=aw.text,src=aw.src,
cells=aw.rle~=nil and J.decode_rle(aw.rle)or nil,at=nil}
if g==O()then
S.tasks[t]=mine
return
end
av(g,{ofp=K.PACKET_TASK,t=t,k=kind,m=aw.mode,w=aw.text,
src=aw.src,pic=aw.rle~=nil and 1 or 0})
if aw.rle~=nil then
for _,data in ipairs(G.pic_packets("task",t,aw.rle))do av(g,data)end
end
end
function G.host_begin_step(t)
local s=H.s
s.step,s.kind=t,G.kind_of(s.style,t)
s.done={}
s.started=T()
s.deadline=s.started+G.step_seconds(s.style,t,s.kind)
s.phase=s.kind=="w"and"W"or"D"
H.work,H.subs,H.final,H.hurried={},{},{},false
local n=#H.order
for a=1,n do
local g=H.order[((a-1+(H.d[t+1]or 0))%n)+1]
if present(g)then
H.work[g]=a
bY(g,t,s.kind,cz(a,t,s.kind,s.style))
else
H.albums[a].entries[t+1]={kind=s.kind=="w"and"t"or"p",by=g,lost=true}
end
end
aa()
end
function G.host_take_text(g,t,text)
local s=H.s
if s==nil or t~=s.step or s.kind~="w"or s.phase~="W"then return false end
if H.work[g]==nil then return false end
local clean,why=G.clean(text)
if clean==nil then
G.host_note(g,"r",why)
return false
end
H.subs[g]={text=clean}
if not s.done[g]then
s.done[g]=true
aa()
end
return true
end
function G.host_take_pic(g,t,seq,dB,dm)
local s=H.s
if s==nil or t~=s.step or s.kind~="d"or H.work[g]==nil then return false end
if J.decode_rle(dB)==nil then return false end
local have=H.subs[g]
if have~=nil and(have.seq or 0)>seq then return false end
H.subs[g]={rle=dB,seq=seq}
if dm then H.final[g]=true end
return true
end
function G.host_done(g,on)
local s=H.s
if s==nil or H.work[g]==nil or(s.phase~="W"and s.phase~="D")then return end
if on and s.kind=="w"and H.subs[g]==nil then return end
if(s.done[g]==true)~=(on==true)then
s.done[g]=on==true or nil
aa()
end
end
function G.host_note(g,k,w)
if not OF.util.is_host()then return end
if g==O()then
S.note={k=k,w=w,at=N()}
return
end
av(g,{ofp=K.PACKET_NOTE,k=k,w=tostring(w or"")})
end
local function cM()
local B=G.BUILDER
return G.built({a6(#B[1])+1,a6(#B[2])+1,a6(#B[3])+1})
end
function G.host_end_step()
local s=H.s
local t=s.step
for g,a in pairs(H.work)do
local sub=H.subs[g]
local entry
if s.kind=="w"then
if sub~=nil and sub.text~=nil then
entry={kind="t",by=g,text=sub.text}
elseif t==0 then
entry={kind="t",by=g,text=cM(),filled=true}
else
entry={kind="t",by=g,lost=true}
end
else
local cells=sub~=nil and sub.rle~=nil and J.decode_rle(sub.rle)or nil
if cells~=nil and not J.empty(cells)then
entry={kind="p",by=g,rle=sub.rle}
else
entry={kind="p",by=g,lost=true}
end
end
H.albums[a].entries[t+1]=entry
end
H.work={}
if t+1<s.steps then
s.phase="H"
s.done={}
s.deadline=T()+K.HANDOVER
H.next=t+1
aa()
OF.gamemodes.round_sound_throttled("irpass",20,SOUND_MENU_CHANGE_SELECT,nil)
else
G.host_begin_show()
end
end
local function b6()
local out={}
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do out[#out+1]=entry.np.globalIndex end
for _,entry in ipairs(OF.gamemodes.with_role(K.GUEST))do out[#out+1]=entry.np.globalIndex end
return out
end
local function aE(g,a)
local bg=H.albums[a]
if bg==nil then return end
H.sentShow[g]=H.sentShow[g]or{}
if H.sentShow[g][a]then return end
H.sentShow[g][a]=true
for e=1,H.s.steps do
local entry=bg.entries[e]or{kind="t",lost=true,by=-1}
if g==O()then
local page,dG=az(a,e)
dG.owner=bg.owner
page.kind,page.by,page.text,page.lost,page.filled=entry.kind,entry.by,entry.text,
entry.lost==true,entry.filled==true
page.cells=entry.rle~=nil and J.decode_rle(entry.rle)or nil
else
local flags=(entry.lost and"l"or"")..(entry.filled and"f"or"")
av(g,{ofp=K.PACKET_PAGE,a=a,e=e,k=entry.kind,by=entry.by or-1,
w=entry.text,x=flags~=""and flags or nil,o=bg.owner})
if entry.rle~=nil then
for _,data in ipairs(G.pic_packets("show",a*16+e,entry.rle))do av(g,data)end
end
end
end
end
local function ah(a)
local me=O()
if me~=nil then aE(me,a)end
for _,g in ipairs(b6())do aE(g,a)end
end
local function aI(s)
local base
if s.page==0 then base=K.SHOW_TITLE
elseif s.page>s.steps then base=K.SHOW_END
else
local entry=H.albums[s.album].entries[s.page]
if entry==nil or entry.lost then base=K.SHOW_LOST
else base=entry.kind=="p"and K.SHOW_PIC or K.SHOW_TEXT end
end
if H.ownerActive and present(s.owner)then return math.max(base,K.SHOW_HELD),base end
return base,base
end
function G.host_begin_show()
local s=H.s
s.phase,s.album,s.page="S",0,0
s.done={}
s.deadline=T()+K.SHOW_INTRO
ah(1)
ah(2)
aa()
end
function G.host_stars(a)
local counts={}
local cm=H.albums[a]
if cm==nil then return counts end
for _,i in ipairs(OF.groups.audience(OF.groups.MODE))do
local np=gNetworkPlayers[i]
local row=gPlayerSyncTable[i]
if np~=nil and np.connected and row~=nil then
local v=tonumber(row[K.STAR])or 0
local va,ve=math.floor(v/10),v%10
local entry=cm.entries[ve]
if va==a and entry~=nil and not entry.lost and entry.by~=np.globalIndex then
counts[ve]=(counts[ve]or 0)+1
end
end
end
return counts
end
local function aU(a)
local counts=G.host_stars(a)
local best,most=0,0
for e=1,H.s.steps do
if(counts[e]or 0)>most then best,most=e,counts[e]end
end
H.fav[a]=aO(best)..aO(math.min(#b3-1,most))
local parts={}
for i=1,#H.order do parts[i]=H.fav[i]or"00"end
OF.util.publish(K.FAV,table.concat(parts,"",1,math.max(1,a)))
end
function G.host_turn(dir)
local s=H.s
if dir<0 then
if s.page<=0 then return end
s.page=s.page-1
else
s.page=s.page+1
if s.page>s.steps+1 then
aU(s.album)
s.album=s.album+1
if s.album>s.albums then
s.phase,s.page,s.owner="F",0,-1
s.deadline=T()+K.FINALE
aa()
OF.gamemodes.round_sound_throttled("irfinale",30,SOUND_GENERAL2_RIGHT_ANSWER or SOUND_MENU_STAR_SOUND,nil)
return
end
s.page=0
s.owner=H.albums[s.album].owner
H.ownerActive=false
ah(s.album)
ah(s.album+1)
end
end
H.pageAt=T()
local b7,base=aI(s)
s.deadline=T()+b7
if H.ownClock and b7>base then
local cn=gGlobalSyncTable.ofGmLimit or 0
if cn>0 then OF.gamemodes.set_round_clock(cn+(b7-base))end
end
aa()
end
function G.host_ask(g,cN,a)
local s=H.s
if s==nil then return end
if cN=="done"then
G.host_done(g,a==1)
elseif cN=="page"and s.phase=="S"and s.album>=1 and g==s.owner then
if T()-(H.pageAt or 0)<K.PAGE_LEAST then return end
H.ownerActive=true
G.host_turn(a==-1 and-1 or 1)
end
end
local function co(cO,a)
local g=O()
if g==nil then return end
if OF.util.is_host()then
G.host_ask(g,cO,a)
return
end
OF.util.send_to_host(OF.packet_stamp({ofp=K.PACKET_ASK,g=g,v=cO,a=a}))
end
G.ask=co
OF.packet_kind(K.PACKET_ASK,{round=true,fields={g="gi",v="str",a="int?"}},function(data)
if not OF.util.is_host()or OF.gamemodes.current()~=G.mode then return end
local _,bo=OF.util.asked_by(data)
if bo==nil or bo~=data.g then return end
G.host_ask(bo,data.v,data.a)
end)
local function say(text)
local g=O()
local s=G.state()
if g==nil or s==nil then return end
if OF.util.is_host()then
G.host_take_text(g,s.step,text)
return
end
OF.util.send_to_host(OF.packet_stamp({ofp=K.PACKET_SAY,g=g,t=s.step,w=text}))
end
G.say=say
OF.packet_kind(K.PACKET_SAY,{round=true,fields={g="gi",t="int",w="str"}},function(data)
if not OF.util.is_host()or OF.gamemodes.current()~=G.mode then return end
local _,bp=OF.util.asked_by(data)
if bp==nil or bp~=data.g then return end
G.host_take_text(bp,data.t,data.w)
end)
OF.packet_kind(K.PACKET_TASK,{round=true,fields={t="int",k="str",m="str",w="str?",
src="str?",pic="int?"}},function(data)
if OF.gamemodes.current()~=G.mode or not OF.util.from_host(data)then return end
local cP=S.tasks[data.t]
S.tasks[data.t]={t=data.t,k=data.k,mode=data.m,text=data.w,src=data.src,
cells=cP~=nil and cP.cells or nil,wantPic=data.pic==1}
end)
OF.packet_kind(K.PACKET_NOTE,{round=true,fields={k="str",w="str?"}},function(data)
if OF.gamemodes.current()~=G.mode or not OF.util.from_host(data)then return end
S.note={k=data.k,w=data.w,at=N()}
OF.gamemodes.round_sound_throttled("irmiss",10,SOUND_MENU_CAMERA_BUZZ,nil)
end)
OF.packet_kind(K.PACKET_PAGE,{round=true,fields={a="int",e="int",k="str",by="int",
w="str?",x="str?",o="int"}},function(data)
if OF.gamemodes.current()~=G.mode or not OF.util.from_host(data)then return end
if data.a<1 or data.a>16 or data.e<1 or data.e>K.CHAIN_MOST then return end
local page,dn=az(data.a,data.e)
dn.owner=data.o
page.kind,page.by,page.text=data.k,data.by,data.w
page.lost=data.x~=nil and string.find(data.x,"l",1,true)~=nil
page.filled=data.x~=nil and string.find(data.x,"f",1,true)~=nil
end)
local aJ={p="str",id="int",i="int",n="int",t="int?",f="int?"}
for j=1,K.SLICES do aJ["s"..j]="str?"end
OF.packet_kind(K.PACKET_PIC,{round=true,fields=aJ},function(data)
if OF.gamemodes.current()~=G.mode then return end
if data.n<1 or data.n>4 then return end
if data.p=="sub"then
if not OF.util.is_host()then return end
local _,bq=OF.util.asked_by(data)
if bq==nil then return end
local text=G.take_part(bq,data)
if text~=nil then G.host_take_pic(bq,data.t or-1,data.id,text,data.f==1)end
return
end
if not OF.util.from_host(data)then return end
local text=G.take_part("host",data)
if text==nil then return end
local cells=J.decode_rle(text)
if cells==nil then return end
if data.p=="task"then
local cQ=S.tasks[data.id]or{t=data.id}
cQ.cells=cells
S.tasks[data.id]=cQ
elseif data.p=="show"then
local a,e=math.floor(data.id/16),data.id%16
if a>=1 and a<=16 and e>=1 and e<=K.CHAIN_MOST then
local page=az(a,e)
page.cells=cells
end
end
end)
local function ae(cp)
local s=G.state()
local g=O()
if s==nil or g==nil then return end
local cR=J.encode_rle(am().cells)
S.subSeq=S.subSeq+1
S.subSent,S.subAt=cR,T()
if OF.util.is_host()then
G.host_take_pic(g,s.step,S.subSeq,cR,cp)
return
end
for _,data in ipairs(G.pic_packets("sub",S.subSeq,cR,{t=s.step,f=cp and 1 or 0}))do
OF.util.send_to_host(OF.packet_stamp(data))
end
end
G.send_picture=ae
local function aK(g)
local d9=g~=nil and OF.util.local_from_global(g)or nil
return d9~=nil and OF.gamemodes.role(d9)==K.GUEST
end
function G.writing(s,g)
if s==nil or g==nil then return false end
if s.kind~="w"or s.phase~="W"then return false end
if aK(g)then return false end
local dH=ay(s,g)
return dH~=nil
end
function G.reads(eQ,d5)
if OF.gamemodes.current()~=G.mode then return nil end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
local s=G.state()
local ea=gNetworkPlayers[eQ]
if s==nil or ea==nil then return nil end
if G.writing(s,ea.globalIndex)then return false end
return nil
end
OF.chatlog=OF.chatlog or{}
OF.chatlog.FILTERS=OF.chatlog.FILTERS or{}
OF.chatlog.FILTERS.inkrelay=function(eR,cA)return G.reads(eR,cA)end
local function aW(m,bB)
if m==nil or OF.gamemodes.current()~=G.mode then return end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local s=G.state()
local dI=gNetworkPlayers[m.playerIndex]
if s==nil or dI==nil or not G.writing(s,dI.globalIndex)then return end
if OF.util.is_host()then G.host_take_text(dI.globalIndex,s.step,bB)end
if m.playerIndex==0 then
local clean,why=G.clean(bB)
if clean~=nil then
S.draft,S.done=clean,true
OF.gamemodes.round_sound_throttled("irsaid",5,SOUND_MENU_CLICK_FILE_SELECT,nil)
else
S.note={k="r",w=why,at=N()}
end
end
return false
end
G.on_chat_message=aW
local mode={
key="inkrelay",
caps={tiebreak=false},
coop=true,
name="Ink Relay",
blurb="write a sentence, paint the next one's, guess the picture - then see where every album went",
how="Everybody writes a sentence - the first page of their own album.\n"
.."The albums go round: paint the sentence you get, describe the picture.\n"
.."You only ever see the page before yours - nobody sees their own album.\n"
.."Type in the chat, or build the sentence on the controller (A uses it).\n"
.."Stick or mouse moves; A or left click paints, B or right click rubs out.\n"
.."Y is done. At the end every album is shown, its owner turning the pages.\n"
.."One star an album for the page you like best - no points, no winner.",
aims={[K.ROLE]="Keep every album going - and laugh at where it went.",
[K.GUEST]="Watch the ring, then star your favourites in the show."},
minPlayers=2,
maps=K.MAPS,
room={sweep={"cannons"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
fixedCamera=true,
idleExempt=true,
hearsAll=true,
defaultLimit=1500,
music=SEQ_EVENT_MERRY_GO_ROUND,
teams=false,
options={
{key="play",name="Play",
help="how the albums are played",
choices={
{key="normal",name="normal",help="write, paint, describe - 90 seconds a picture"},
{key="fast",name="fast",help="the same at twice the pace"},
{key="memory",name="memory",help="one sentence, then pictures only - the one before shown six seconds"},
}},
{key="pages",name="Pages",
help="how long each album grows (never past the players in the ring)",
choices={
{key="eight",name="up to eight",help="every player once, eight at most"},
{key="six",name="up to six",help="a shorter evening"},
{key="four",name="up to four",help="a quick round"},
}},
},
}
G.mode=mode
function G.host_leaves(aX)
local eb=aX~=nil and gNetworkPlayers[aX]or nil
if eb~=nil and H.s~=nil then H.gone[eb.globalIndex]=true end
end
mode.contract={
syncKeys={"ofM_IrAt","ofM_IrFav","ofM_IrS"},
late="play",
leaves=function(bF)G.host_leaves(bF)end,
death="none",
world="venue",
afk=false,
endStats={"Pages","Stars"},
controls={
{button="Stick",text="move the brush, or pick and turn the sentence's words"},
{button="A",text="paint, or use the built sentence"},
{button="B",text="rub out (the show: the page before)"},
{button="Z",text="fill"},
{button="C",text="up or down: the colour; left or right: the brush"},
{button="L",text="undo"},
{button="R",text="redo; with nothing to redo, twice: clear the canvas"},
{button="X",text="shuffle the sentence's words; painting: take the colour under the brush"},
{button="Y",text="done (the show: star the page)"},
},
rules="Everybody writes a sentence: the first page of their own album. Then the albums go "
.."round: paint the sentence you are given, or say in one sentence what the picture you are "
.."given shows - you only ever see the page before yours. Type in the chat, or build a "
.."sentence on the controller. When the time is up, what you have is handed in. At the end "
.."every album is shown, its owner turning the pages, and everybody stars the page they like "
.."best. No points, no winner - just see where every album went.",
}
function mode.end_stat(key,bG)
local ec=gNetworkPlayers[bG]
if ec==nil then return nil end
local g=ec.globalIndex
local bH,stars=0,0
for a,dp in pairs(S.show or{})do
for e,page in pairs(dp.pages or{})do
if page.by==g and page.kind~=nil and not page.lost then bH=bH+1 end
end
end
for a,f in ipairs(G.favourites())do
local bI=S.show~=nil and S.show[a]or nil
local page=bI~=nil and bI.pages~=nil and bI.pages[f.page]or nil
if page~=nil and page.by==g then stars=stars+(f.stars or 0)end
end
if key=="Pages"then return bH end
if key=="Stars"then return stars end
return nil
end
function mode.setup(players,bC)
local P={}
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,K.ROLE)
P[#P+1]=entry.np.globalIndex
end
local b8={}
for i,g in ipairs(P)do b8[i]=g end
table.sort(b8)
for i=#P,2,-1 do
local j=a6(i)+1
P[i],P[j]=P[j],P[i]
end
local style=OF.gamemodes.option_showing(K.KEY,"play")
style=style=="fast"and"f"or(style=="memory"and"m"or"n")
local steps=G.chain_for(#P,OF.gamemodes.option_showing(K.KEY,"pages"))
H.order,H.d=P,G.offsets(#P,steps)
H.albums,H.work,H.subs,H.final,H.queue,H.head={},{},{},{},{},1
H.gone,H.sentShow,H.fav,H.ownerActive,H.next={},{},{},false,nil
H.noFloor=0
for a,g in ipairs(P)do H.albums[a]={owner=g,entries={}}end
H.s={phase="-",step=0,deadline=0,steps=steps,started=0,done={},album=0,page=0,
albums=#P,style=style,kind="w",ring=b8,owner=-1}
OF.util.publish(K.FAV,nil)
aa()
H.ownClock=bC==nil or tonumber(bC.limit)==nil
if H.ownClock then OF.gamemodes.set_round_clock(G.round_seconds(style,steps,#P))end
end
function G.measure()
local kit=OF.mgkit
if kit==nil or not OF.util.asks(kit,"arena_measure")or kit.place_here(K.MAPS)==nil then return false end
local at=kit.arena_measure()
if at==nil or at.reach<=0 then return false end
local ed=gNetworkPlayers[0]
OF.util.publish(K.AT,string.format("%.0f %.0f %.0f %.0f %.0f %.0f",at.x,at.y,at.z,at.reach,
ed.currLevelNum,ed.currAreaIndex))
return true
end
mode.leadPin={
keys=function()return{K.AT}end,
run=function()G.measure()end,
take=function()
if H.s==nil then return end
if H.ownClock then OF.gamemodes.set_round_clock(G.round_seconds(H.s.style,H.s.steps,H.s.albums))end
H.startAt=T()+2
end,
}
function mode.pin()
if OF.util.is_host()and H.s~=nil then
if H.ownClock then OF.gamemodes.set_round_clock(G.round_seconds(H.s.style,H.s.steps,H.s.albums))end
H.startAt=T()+2
OF.util.publish(K.AT,nil)
G.measure()
end
end
local function aY()
S.tasks,S.task,S.board,S.draft,S.draftSaid,S.done={},nil,nil,nil,nil,false
S.builder,S.row,S.stickHeld,S.lastStep,S.lastPhase={1,1,1},1,false,-1,nil
S.show,S.inbox,S.subSeq,S.subSent,S.subAt,S.finalSent={},{},0,nil,0,-1
S.note,S.starAlbum,S.lastPage,S.lastAlbum,S.said=nil,0,nil,nil,{}
S.belled,S.builderTouched=nil,nil
J.fresh_brush(S)
cache={text=nil,s=nil}
end
mode.forget=aY
G.forget=aY
mode.seat={
score="none",
take=function(bJ)
local g=OF.gamemodes.global_of(bJ)
if g~=nil and H.s~=nil then H.gone[g]=true end
return nil
end,
give=function(bK,kept,dJ)
local _=kept
local g=OF.gamemodes.global_of(bK)
if dJ=="back"and g~=nil then H.gone[g]=nil end
end,
}
function mode.on_start()
aY()
OF.util.publish_row(0,K.STAR,0)
end
function mode.late_join(aZ)
OF.gamemodes.set_role(aZ,K.GUEST)
if OF.util.is_host()and H.s~=nil and(H.s.phase=="S"or H.s.phase=="F")then
local ee=gNetworkPlayers[aZ]
if ee~=nil then
for a=1,math.min(H.s.albums,math.max(1,H.s.album+1))do aE(ee.globalIndex,a)end
end
end
return K.GUEST
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or H.s==nil then return end
local s,now=H.s,T()
G.host_pump()
if gGlobalSyncTable[K.AT]==nil and(OF.gamemodes.room_by_lead()or not G.measure())then
H.noFloor=(H.noFloor or 0)+1
if H.noFloor>90 then OF.gamemodes.abandon("Ink Relay is played in a round arena - the floor was not found.")end
return
end
if s.phase=="-"then
if H.startAt~=nil and now>=H.startAt then
H.startAt=nil
G.host_begin_step(0)
end
return
end
if s.phase=="W"or s.phase=="D"then
local here,done=0,0
for g in pairs(H.work)do
if present(g)then
here=here+1
if s.done[g]then done=done+1 end
end
end
local cut=nil
if here>0 and done>=here then cut=K.HURRY_ALL
elseif here>=2 and done*2>=here then cut=K.HURRY_HALF end
if cut~=nil and s.deadline>now+cut then
s.deadline=now+cut
aa()
end
if now>=s.deadline then
if s.kind=="d"then
s.phase="C"
s.deadline=now+K.COLLECT
aa()
else
G.host_end_step()
end
end
elseif s.phase=="C"then
local all=true
for g in pairs(H.work)do
if present(g)and not H.final[g]then all=false end
end
if all or now>=s.deadline then G.host_end_step()end
elseif s.phase=="H"then
if now>=s.deadline and H.next~=nil then
local t=H.next
H.next=nil
G.host_begin_step(t)
end
elseif s.phase=="S"then
if s.album==0 then
if now>=s.deadline then
s.album,s.page,s.owner=1,0,H.albums[1].owner
H.ownerActive=false
H.pageAt=now
s.deadline=now+aI(s)
aa()
end
elseif now>=s.deadline then
G.host_turn(1)
end
elseif s.phase=="F"then
if now>=s.deadline then G.host_finish()end
end
end
function G.host_finish()
local s=H.s
if s==nil or s.phase=="-done"then return end
local stars=0
for _,f in ipairs(G.favourites())do stars=stars+f.stars end
OF.gamemodes.finish_coop(OF.lang.fill("The relay is done - @ albums, @ stars given.",tostring(s.albums),
tostring(stars)),true)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then s.phase="-done"end
end
function mode.on_timeout()
OF.gamemodes.finish_coop(OF.lang.t("Time - the relay ends where it stands."),true)
end
function mode.still_winnable()return true end
function mode.terms()
local play=OF.gamemodes.option_showing(K.KEY,"play")
if play=="memory"then return"One line, then pictures from memory - star each album's best page"end
return"Write, paint, describe - star the best page of every album"
end
function mode.standing(dq)
return""
end
local bd,layout=nil,nil
function G.layout()
local text=gGlobalSyncTable[K.AT]
local s=G.state()
if type(text)~="string"or s==nil then return nil end
local key=text.."|"..#s.ring
if bd==key then return layout end
local x,y,z,a_=string.match(text,"^(%-?%d+) (%-?%d+) (%-?%d+) (%d+)")
if x==nil then return nil end
x,y,z,a_=tonumber(x),tonumber(y),tonumber(z),tonumber(a_)
local n=math.max(1,#s.ring)
local r=math.max(K.RING_LEAST,n*K.RING_PER)
r=math.max(300,math.min(r,a_-K.RING_EDGE))
local L={x=x,y=y,z=z,reach=a_,r=r,easels={}}
for i=1,n do
local th=((i-0.5)/n)*2*math.pi
L.easels[i]={x=x+math.sin(th)*r,y=y,z=z+math.cos(th)*r,
yaw=math.floor(th*0x8000/math.pi)%0x10000}
end
L.show={x=x,y=y,z=z-120,yaw=0,scale=K.SHOW_SCALE}
L.crowd=math.min(K.CROWD_R,math.max(180,a_-2*K.CROWD_ROW-300))
bd,layout=key,L
return L
end
local function a0(eS,z0,x1,z1)
return math.floor(math.atan(x1-eS,z1-z0)*0x8000/math.pi)%0x10000
end
function G.my_easel(s)
local L=G.layout()
local g=O()
if L==nil or g==nil or aK(g)then return nil end
local cS=ay(s,g)
return cS~=nil and L.easels[cS]or nil
end
local function aV(s)
return s~=nil and(s.phase=="S"or s.phase=="F")
end
function G.my_place(s)
local g=O()
local L=G.layout()
if g==nil or s==nil or L==nil then return nil end
if not aV(s)then
local e=G.my_easel(s)
if e==nil then
local a=(g%16)/16*2*math.pi
local ef,pz=L.x+math.sin(a)*90,L.z+math.cos(a)*90
return ef,L.y,pz,a0(L.x,L.z,ef,pz)
end
local eT,eU,rx,rz,eg,_,eh=J.easel_frame(e)
local eV=J.canvas_size(e)
local cT=eV/2+K.STAND_SIDE
local ei,ej=eg-rx*cT+eT*K.STAND_OUT,eh-rz*cT+eU*K.STAND_OUT
return ei,e.y,ej,a0(ei,ej,eg,eh)
end
local e=L.show
local fx,fz,eW,eX,dr,_,dt=J.easel_frame(e)
if s.phase=="S"and s.owner==g then
local ek=J.canvas_size(e)
local el,eo=dr-eW*(ek/2+90)+fx*80,dt-eX*(ek/2+90)+fz*80
return el,e.y,eo,a0(el,eo,dr+fx*400,dt+fz*400)
end
local list={}
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do list[#list+1]=entry.np.globalIndex end
for _,entry in ipairs(OF.gamemodes.with_role(K.GUEST))do list[#list+1]=entry.np.globalIndex end
table.sort(list)
local mine,n=0,0
for _,gg in ipairs(list)do
if not(s.phase=="S"and gg==s.owner)then
n=n+1
if gg==g then mine=n end
end
end
n=math.max(1,n)
local a1=8
local row=math.floor(math.max(0,mine-1)/a1)
local cq=math.min(a1,n-row*a1)
local k=(math.max(1,mine)-1)%a1
local dC=cq>1 and((k/(cq-1))-0.5)*1.3 or 0
local r=L.crowd+row*K.CROWD_ROW
local ep=math.atan(fx,fz)
local eq,er=dr+math.sin(ep+dC)*r,dt+math.cos(ep+dC)*r
return eq,e.y,er,a0(eq,er,dr,dt)
end
local function aB(s)
if s==nil then return nil end
local b9=S.tasks[s.step]
if b9==nil or b9.mode==nil then return nil end
return b9
end
G.my_task=aB
local function ao(s,cU)
if s==nil or cU==nil or cU.mode~="memory"or s.phase~="D"then return false end
local fs=bn(s.style)
return T()<s.started+fs.peek
end
G.peeking=ao
local function aj(on)
J.hold_mouse(S,K.KEY,on)
end
local function aq(s)
local want=not S.done
if want and s.kind=="w"and S.draft==nil then
S.note={k="r",w="write a sentence first",at=N()}
return
end
S.done=want
if want and s.kind=="d"then ae(false)end
co("done",want and 1 or 0)
OF.gamemodes.round_sound_throttled("irdone",5,want and SOUND_MENU_CLICK_FILE_SELECT or SOUND_MENU_CHANGE_SELECT,nil)
end
G.toggle_done=aq
local function bf(s,c,du,cV)
local B=G.BUILDER
local cB,eY=c.buttonPressed or 0,c.buttonDown or 0
local function bL(b)return OF.util.has_flag(cB,b)end
local frame=N()
local dx,dy=0,0
if math.abs(c.stickX or 0)>40 then
if not S.stickHeld then dx=c.stickX>0 and 1 or-1 end
S.stickHeld=true
elseif math.abs(c.stickY or 0)>40 then
if not S.stickHeld then dy=c.stickY<0 and 1 or-1 end
S.stickHeld=true
else
S.stickHeld=false
end
if dx~=0 or dy~=0 or bL(X_BUTTON or 0x0040)then S.builderTouched=s.step end
if dy~=0 then S.row=math.max(1,math.min(3,S.row+dy))end
if dx~=0 then
local list=B[S.row]
S.builder[S.row]=(S.builder[S.row]-1+dx)%#list+1
OF.gamemodes.round_sound_throttled("irroll",2,SOUND_MENU_CHANGE_SELECT,nil)
end
if bL(X_BUTTON or 0x0040)then
for i=1,3 do S.builder[i]=a6(#B[i])+1 end
OF.gamemodes.round_sound_throttled("irroll",2,SOUND_MENU_CHANGE_SELECT,nil)
end
local use=bL(A_BUTTON)and not OF.util.has_flag(du,R_MOUSE_BUTTON or 4)
if OF.util.has_flag(cV,L_MOUSE_BUTTON or 1)and S.hits~=nil then
local mx,my=J.mouse_xy()
for i=1,S.hits.n or 0 do
local b=S.hits[i]
if mx~=nil and my~=nil and mx>=b.x and mx<b.x+b.w and my>=b.y and my<b.y+b.h then
if b.kind=="prev"or b.kind=="next"then
S.row=b.val
local list=B[b.val]
S.builder[b.val]=(S.builder[b.val]-1+(b.kind=="next"and 1 or-1))%#list+1
S.builderTouched=s.step
elseif b.kind=="row"then S.row=b.val
elseif b.kind=="shuffle"then for r=1,3 do S.builder[r]=a6(#B[r])+1 end
elseif b.kind=="use"then use=true
elseif b.kind=="done"then aq(s)
end
OF.gamemodes.round_sound_throttled("irroll",2,SOUND_MENU_CHANGE_SELECT,nil)
end
end
end
if use then
local text=G.built(S.builder)
S.draft,S.done=text,true
say(text)
OF.gamemodes.round_sound_throttled("irsaid",5,SOUND_MENU_CLICK_FILE_SELECT,nil)
end
end
local function bM(s,c,cr,cW)
local g=O()
local cC=c.buttonPressed or 0
local function bN(b)return OF.util.has_flag(cC,b)end
local aQ=nil
if OF.util.has_flag(cW,L_MOUSE_BUTTON or 1)and S.hits~=nil then
local dK,dL=J.mouse_xy()
for i=1,S.hits.n or 0 do
local b=S.hits[i]
if dK~=nil and dL~=nil and dK>=b.x and dK<b.x+b.w and dL>=b.y and dL<b.y+b.h then
aQ=b.kind
end
end
end
if s.album>=1 and g==s.owner then
if(bN(A_BUTTON)and not OF.util.has_flag(cr,R_MOUSE_BUTTON or 4))or aQ=="next"then
co("page",1)
elseif(bN(B_BUTTON)and not OF.util.has_flag(cr,L_MOUSE_BUTTON or 1))or aQ=="back"then
co("page",-1)
end
end
if bN(Y_BUTTON or 0x0080)or aQ=="star"then
local page=S.show[s.album]~=nil and S.show[s.album].pages[s.page]or nil
if s.page>=1 and s.page<=s.steps and page~=nil and page.kind~=nil and not page.lost
and page.by~=g then
local row=gPlayerSyncTable[0]
local mine=row~=nil and tonumber(row[K.STAR])or 0
local want=s.album*10+s.page
if mine==want then want=0 end
OF.util.publish_row(0,K.STAR,want)
OF.gamemodes.round_sound_throttled("irstar",4,want~=0 and SOUND_MENU_STAR_SOUND or SOUND_MENU_CHANGE_SELECT,nil)
elseif page~=nil and page.by==g then
S.note={k="s",w="not your own page",at=N()}
end
end
end
function mode.before_mario_update(m)
if m.playerIndex~=0 or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local c=m.controller
local s=G.state()
if c==nil or s==nil then return end
local x,y,z,yaw=G.my_place(s)
if x~=nil then
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.y=yaw
if m.action~=ACT_IDLE and m.action~=ACT_PANTING then set_mario_action(m,ACT_IDLE,0)end
end
local cX=aB(s)
local bD=cX~=nil and(s.phase=="W"or s.phase=="D")
S.noDpad=true
local bE=c.buttonPressed or 0
if bD and s.phase=="W"then
aj(true)
local md,mp=J.mouse_state(S)
bf(s,c,md,mp)
if OF.util.has_flag(bE,Y_BUTTON or 0x0080)then aq(s)end
elseif bD and s.phase=="D"then
if ao(s,cX)then
aj(true)
J.mouse_state(S)
else
local kind=J.paint_input(m,c,S,a5,K.KEY,am())
if kind=="done"or OF.util.has_flag(bE,Y_BUTTON or 0x0080)then aq(s)end
end
elseif s.phase=="S"then
aj(true)
local eZ,e_=J.mouse_state(S)
bM(s,c,eZ,e_)
else
aj(false)
end
if OF.util.asks(OF.input,"freeze")then
OF.input.freeze(m)
else
c.stickX,c.stickY,c.stickMag=0,0,0
end
end
function mode.update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local s=G.state()
if s==nil then return end
if s.step~=S.lastStep and(s.phase=="W"or s.phase=="D")then
S.lastStep=s.step
S.board,S.draft,S.done,S.subSent,S.finalSent=J.board(),nil,false,nil,-1
S.stroke,S.pending,S.clearArmed,S.bucket=nil,{},0,false
S.subAt=T()
if aB(s)~=nil then OF.gamemodes.cue("chime",nil,"irstep")end
end
local br=aB(s)
if br~=nil and s.step==S.lastStep and(s.phase=="W"or s.phase=="D")
and S.belled~=s.step and T()>=s.deadline-K.BELL_LEAD then
S.belled=s.step
if s.kind=="d"and not ao(s,br)then
J.flush(S,a5)
ae(false)
elseif s.kind=="w"and S.draft==nil and S.builderTouched==s.step then
local text=G.built(S.builder)
S.draft=text
say(text)
end
end
if br~=nil and s.kind=="d"and s.step==S.lastStep then
if s.phase=="D"and not ao(s,br)and T()-S.subAt>=K.CHECK_EVERY then
local es=J.encode_rle(am().cells)
if es~=S.subSent then ae(false)else S.subAt=T()end
elseif s.phase=="C"and S.finalSent~=s.step then
S.finalSent=s.step
J.flush(S,a5)
ae(true)
end
end
if s.phase=="S"and s.album~=S.starAlbum then
S.starAlbum=s.album
local row=gPlayerSyncTable[0]
if row~=nil and(tonumber(row[K.STAR])or 0)~=0 then OF.util.publish_row(0,K.STAR,0)end
end
if s.phase=="S"and(s.page~=S.lastPage or s.album~=S.lastAlbum)then
S.lastPage,S.lastAlbum=s.page,s.album
local page=S.show[s.album]~=nil and S.show[s.album].pages[s.page]or nil
if s.page==0 then
OF.gamemodes.cue("chime",nil,"iralbum")
elseif page~=nil and page.kind=="p"and not page.lost then
OF.gamemodes.round_sound_throttled("irpage",4,SOUND_MENU_STAR_SOUND,nil)
else
OF.gamemodes.round_sound_throttled("irpage",4,SOUND_MENU_MESSAGE_APPEAR or SOUND_MENU_CHANGE_SELECT,nil)
end
end
if br~=nil and(s.phase=="W"or s.phase=="D")and not S.done then
OF.gamemodes.cue("tick",nil,nil,math.max(0,math.ceil(s.deadline-T())))
end
if N()%300==0 then bx()end
end
local function bO(o)return o~=nil and OF.util.owns(o)end
local cY={}
local function own(geo)
if cY[geo]==nil then cY[geo]=OF.util.optional("smlua_model_util_get_id",nil,geo)or false end
return cY[geo]or nil
end
local function bP(name,model,e,dx,dz)
local o=S.props[name]
if o~=nil and not bO(o)then o=nil end
local x,z=e.x+(dx or 0),e.z+(dz or 0)
if o==nil and model~=nil then
o=OF.util.optional("spawn_non_sync_object",nil,id_bhvStaticObject,model,x,e.y,z,nil)
if o~=nil then OF.util.own(o,id_bhvStaticObject)end
S.props[name]=o
end
if o==nil then return nil end
o.oPosX,o.oPosY,o.oPosZ=x,e.y,z
o.oFaceAngleYaw=e.yaw or 0
OF.util.optional("obj_scale",nil,o,J.MODEL_K*J.scale_of(e))
OF.util.optional("obj_set_gfx_pos_from_pos",nil,o)
S.said[name]=true
return o
end
local function sweep()
for name,o in pairs(S.props)do
if not S.said[name]then
if bO(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
S.props[name]=nil
end
end
S.said={}
end
local function a2()
for _,o in pairs(S.props)do
if bO(o)then OF.util.optional("obj_mark_for_deletion",nil,o)end
end
S.props,S.said={},{}
end
function mode.scenery()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
if next(S.props)~=nil then a2()end
if S.cam then
S.cam=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(K.KEY)end
end
return
end
local s=G.state()
local L=G.layout()
if s==nil or L==nil then return end
if aV(s)then
bP("show",own("of_gf_easel_geo"),L.show)
local _,_,e0,e1=J.easel_frame(L.show)
local et=J.canvas_size(L.show)
bP("pot",own("of_gf_pot_geo"),L.show,e0*(et/2+60),e1*(et/2+60))
else
for i,e in ipairs(L.easels)do
bP("easel"..i,own("of_gf_easel_geo"),e)
local _,_,e2,e3=J.easel_frame(e)
local eu=J.canvas_size(e)
bP("pot"..i,own("of_gf_pot_geo"),e,e2*(eu/2+50),e3*(eu/2+50))
end
end
sweep()
G.hold_camera()
end
local aL={}
function G.mario_update(m)
local i0=m.playerIndex or 0
if gGlobalSyncTable.ofGmKey~=K.KEY and not aL[i0]then return end
local A=OF.anim
local function off()
if aL[i0]then
aL[i0]=nil
if A~=nil and OF.util.asks(A,"let_go")then A.let_go(m)end
end
end
local s=G.state()
local dM=gNetworkPlayers[i0]
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or s==nil or A==nil or dM==nil or not dM.connected
or not OF.util.asks(A,"wear")then
return off()
end
local g=dM.globalIndex
if ay(s,g)==nil or(s.phase~="W"and s.phase~="D"and s.phase~="C")then return off()end
local name
if s.done[g]then name=K.CLIP_CHEER
elseif s.kind=="d"then name=K.CLIP_PAINT
else name=K.CLIP_PONDER end
if not OF.groups.draws_body(i0)then aL[i0]=true return end
if A.wear(m,name,N()+i0*13)then aL[i0]=true else off()end
end
G.worn=aL
function G.hold_camera()
local st=gLakituState
local ca=OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()
local s=G.state()
local L=G.layout()
local e,out,cb,cc=nil,0,0,0
if s~=nil and L~=nil then
if aV(s)then
e,out,cb,cc=L.show,K.SHOW_CAM_OUT,K.SHOW_CAM_LIFT,K.SHOW_LOOK_DOWN
else
e,out,cb,cc=G.my_easel(s),K.CAM_OUT,K.CAM_LIFT,K.CAM_LOOK_DOWN
end
end
if st==nil or e==nil or ca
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
local e4,e5,_,_,ev,ew,ex=J.easel_frame(e)
local e6,py,e7=ev+e4*out,ew+cb,ex+e5*out
local lx,ly,lz=ev,ew-cc,ex
for _,v in ipairs({st.pos,st.curPos,st.goalPos})do v.x,v.y,v.z=e6,py,e7 end
for _,v in ipairs({st.focus,st.curFocus,st.goalFocus})do v.x,v.y,v.z=lx,ly,lz end
st.posHSpeed,st.posVSpeed,st.focHSpeed,st.focVSpeed=0,0,0,0
end
local function H_()return OF.hud end
local function tw(text,token)return H_().ink_width(text,token or"body")end
local bZ=J.PALETTE[1]
local dv=J.PALETTE[0]
G.KEYS={
pick={pad="STICK",key="Move",padText="^v<>"},
use={pad="A",mouse="left",key="Jump"},
shuffle={pad="X",key="X"},
done={pad="Y",key="Y"},
next={pad="A",key="Jump"},
back={pad="B",key="Punch"},
star={pad="Y",key="Y"},
}
local ag={n=0}
local function aC(x,y,w,h,kind,ey)
local n=ag.n+1
local b=ag[n]
if b==nil then b={}ag[n]=b end
b.x,b.y,b.w,b.h,b.kind,b.val=x,y,w,h,kind,ey
ag.n=n
end
local function aF(x,y,w,h)
local dN,dO=J.mouse_xy()
return dN~=nil and dO~=nil and dN>=x and dN<x+w and dO>=y and dO<y+h
end
local function R(q,text,dP)
local ez=H_()
if q==nil or text==nil then return end
local x0,e8=math.min(q[1],q[5]),math.max(q[3],q[7])
local y0,y1=math.min(q[2],q[4]),math.max(q[6],q[8])
local w,h=e8-x0,y1-y0
if w<40 or h<20 then return end
local room=w*0.84
local lines=ez.wrap(text,"title",room,4)
local bs=1
for _,line in ipairs(lines)do bs=math.max(bs,tw(line,"title"))end
local cZ=math.min(1.6,room/bs)
local cs=math.max(1,h/5.2)*math.min(1,cZ/1.2)
local e9=y0+h/2-(#lines-1)*cs/2
OF.util.flat(function()
for i,line in ipairs(lines)do
ez.text_centred(line,x0+w/2,e9+(i-1)*cs,"title",dP or bZ,255,cZ)
end
end)
end
local aM={1,0.85,0.72,0.6,0.5,0.42,0.35}
local a7,aG={},0
function G.fit_card_text(text,token,room,cd)
local key=text.."|"..token.."|"..math.floor(room).."|"..math.floor(cd)
local kept=a7[key]
if kept~=nil then return kept[1],kept[2],kept[3]end
local c_=H_()
local one=math.max(1,c_.ink_width("M",token,1))
local lines,ce,bh={text},aM[#aM],1
for _,k in ipairs(aM)do
local real=math.max(0.01,c_.ink_width("M",token,k)/one)
local try=c_.wrap(text,token,room/real,4)
local _,dQ=c_.measure("Ag",token,k)
local lh=(dQ or 20)*1.08
local bt=0
for _,line in ipairs(try)do bt=math.max(bt,c_.ink_width(line,token,k))end
lines,ce,bh=try,k,lh
if bt<=room and#try*lh<=cd then break end
end
local fits=math.max(1,math.floor(cd/math.max(1,bh)))
if#lines>fits then
local cut={}
for i=1,fits do cut[i]=lines[i]end
cut[fits]=cut[fits].."..."
lines=cut
end
if aG>=64 then a7,aG={},0 end
a7[key],aG={lines,ce,bh},aG+1
return lines,ce,bh
end
local function aA(page,x,y,bQ)
local c0=H_()
local w,h=32*bQ,20*bQ
if page~=nil and page.kind=="p"and page.cells~=nil and not page.lost then
J.draw_small(page.cells,x,y,bQ)
return
end
c0.rect(x,y,w,h,dv,255)
if page==nil or page.kind==nil then
c0.text_in(OF.lang.t("on its way"),x,y,w,h,"body",{120,112,100},255)
elseif page.lost then
c0.text_in(OF.lang.t("lost on the way"),x,y,w,h,"body",{150,120,100},255)
elseif page.kind=="p"then
c0.text_in(OF.lang.t("on its way"),x,y,w,h,"body",{120,112,100},255)
else
local token=bQ>=6 and"heading"or"body"
local lines,dR,ct=G.fit_card_text(page.text or"",token,w-12,h-8)
local fa=y+h/2-(#lines-1)*ct/2
OF.util.flat(function()
for i,line in ipairs(lines)do
c0.text_centred(line,x+w/2,fa+(i-1)*ct,token,bZ,255,dR)
end
end)
end
end
G.draw_card=aA
local function bz(s,aH)
local left=math.max(0,math.ceil(s.deadline-T()))
if s.phase=="-"then return OF.lang.t("The easels are set up"),nil,"accent"end
if s.phase=="H"then return OF.lang.t("The albums go round"),nil,"accent"end
if s.phase=="C"then return OF.lang.t("Brushes down - the pictures are passed on"),nil,"accent"end
if s.phase=="S"then
if s.album==0 then return OF.lang.t("The show - every album, page by page"),nil,"target"end
local page=s.page==0 and OF.lang.t("cover")
or(s.page>s.steps and OF.lang.t("the whole album")
or OF.lang.fill("page @ of @",tostring(s.page),tostring(s.steps)))
return OF.lang.fill("@ - @",OF.lang.fill("@'s album",al(s.owner)),page),nil,"target"
end
if s.phase=="F"then return OF.lang.t("The favourites of the evening"),left,"target"end
if aH==nil then
if s.phase=="W"or s.phase=="D"then
return s.kind=="d"and OF.lang.t("The ring is painting")or OF.lang.t("The ring is writing"),left,"accent"
end
return nil
end
local done=S.done and" - "..OF.lang.t("done")or""
if aH.mode=="first"then return OF.lang.t("Write the first page of your album")..done,left,"accent"end
if aH.mode=="describe"then return OF.lang.t("What is this? Say it in one sentence")..done,left,"accent"end
if aH.mode=="retell"then return OF.lang.t("The picture got lost - say this in your own words")..done,left,"accent"end
if aH.mode=="draw"then return OF.lang.fill("Paint: @",aH.text or""),left,"accent"end
if aH.mode=="copy"then return OF.lang.t("The sentence got lost - paint this picture again")..done,left,"accent"end
if aH.mode=="memory"then
if ao(s,aH)then return OF.lang.t("Look closely - you paint it from memory"),left,"warn"end
return OF.lang.t("Paint it from memory")..done,left,"accent"
end
return nil
end
function G.hud_dots(s,fc,dS)
local cD=H_()
local u=math.min(fc/1920,dS/1080)
local n=#s.ring
if n==0 then return end
local a3=math.max(10,math.floor(18*u))
local b_=math.max(4,math.floor(8*u))
local pad=math.max(8,math.floor(14*u))
local a4=math.min(8,n)
local rows=math.ceil(n/a4)
local bi=0
for _,g in ipairs(s.ring)do if s.done[g]then bi=bi+1 end end
local c1=OF.lang.fill("@ of @ done",tostring(bi),tostring(n))
local w=math.floor(math.max(a4*(a3+b_)-b_,tw(c1,"body"))+2*pad)
local bR=math.floor(34*u)
local h=math.floor(pad*2+bR+rows*(a3+b_))
local x=cD.MARGIN
local y=J.clear_corner(x,math.floor(dS-cD.MARGIN-h-dS*0.04),w,h)
cD.plate(x,y,w,h,{alpha=0.9,strip="accent"})
cD.text_mid(c1,x+pad,y+pad+bR/2,"body","ink",255)
for i=1,n do
local c,r=(i-1)%a4,math.floor((i-1)/a4)
local eA=x+pad+c*(a3+b_)+a3/2
local eB=y+pad+bR+r*(a3+b_)+a3/2
if i<=bi then
cD.arc(eA,eB,a3/2,1,a3/2,"good",255,16)
else
cD.arc(eA,eB,a3/2-1,1,2,"mute",220,16)
end
end
end
function G.hud_write(s,fd,eC,dw)
local Hh=H_()
local B=G.BUILDER
local u=math.min(eC/1920,dw/1080)
local pad=math.max(8,math.floor(14*u))
local X=math.max(30,math.floor(56*u))
local aD=math.floor(26*u)
local a8=math.max(16,math.floor(26*u))
local ab=math.max(22,math.floor(40*u))
local aS=math.max(4,math.floor(8*u))
ag.n=0
local U=0
for r=1,3 do
for _,word in ipairs(B[r])do U=math.max(U,tw(word,"body"))end
end
U=U+2*ab+2*aS+2*pad
local bS={{G.KEYS.pick,OF.lang.t("Pick")},{G.KEYS.use,OF.lang.t("Use it")},
{G.KEYS.shuffle,OF.lang.t("Shuffle")},{G.KEYS.done,S.done and OF.lang.t("Not done")or OF.lang.t("Done")}}
for _,eD in ipairs(bS)do U=math.max(U,J.chip_row({eD},0,0,a8,false))end
local title=OF.lang.t("No keyboard? Build it")
U=math.max(U,tw(title,"body"))
local cE=2
local w=math.floor(U+2*pad)
local h=math.floor(pad*2+aD+3*(aD+X+aS)+cE*(X+aS)+pad
+#bS*(a8+aS))
local x=math.floor(eC-Hh.MARGIN-w)
local y=J.clear_corner(x,math.floor((dw-h)/2),w,h)
Hh.plate(x,y,w,h,{alpha=0.94,strip="accent"})
local by=y+pad
Hh.text_mid(title,x+pad,by+aD/2,"body","accent",255)
by=by+aD
for r=1,3 do
local on=S.row==r
Hh.text_mid(OF.lang.t(G.BUILDER_ROWS[r]),x+pad,by+aD/2,"body","mute",255)
by=by+aD
Hh.rect(x+pad,by,U,X,on and"plateHi"or"shade",on and 255 or 150)
if on then Hh.rect(x+pad,by+X-3,U,3,"accent",255)end
local word=B[r][S.builder[r]]or""
local c2=U-2*ab-2*aS
local dT=math.min(1,c2/math.max(1,tw(word,"body")))
Hh.text_in(word,x+pad+ab+aS,by,c2,X,"body",on and"accent"or"ink",255,dT)
local c3,cu=x+pad,x+pad+U-ab
local c4,c5=aF(c3,by,ab,X),aF(cu,by,ab,X)
Hh.rect(c3,by,ab,X,c4 and"plateHi"or"shade",200)
Hh.rect(cu,by,ab,X,c5 and"plateHi"or"shade",200)
local cv=math.floor(math.min(ab,X)*0.5)
Hh.arrow_glyph("left",c3+ab/2,by+X/2,cv,c4 and"accent"or"ink",255)
Hh.arrow_glyph("right",cu+ab/2,by+X/2,cv,c5 and"accent"or"ink",255)
aC(c3,by,ab,X,"prev",r)
aC(cu,by,ab,X,"next",r)
aC(c3+ab,by,c2+2*aS,X,"row",r)
by=by+X+aS
end
for _,b in ipairs({{"shuffle",OF.lang.t("Shuffle")},{"use",OF.lang.t("Use this sentence")}})do
local hot=aF(x+pad,by,U,X)
Hh.rect(x+pad,by,U,X,hot and"plateHi"or"shade",hot and 255 or 160)
if b[1]=="use"then Hh.rect(x+pad,by+X-3,U,3,"accent",255)end
Hh.text_in(b[2],x+pad,by,U,X,"body",hot and"accent"or"ink",255)
aC(x+pad,by,U,X,b[1],nil)
by=by+X+aS
end
by=by+pad
for _,eE in ipairs(bS)do
J.chip_row({eE},x+pad,by+a8/2,a8)
by=by+a8+aS
end
S.hits=ag
local cf=S.draft~=nil and OF.lang.fill("Your sentence: @",S.draft)or OF.lang.t("Nothing written yet")
local c6=OF.lang.fill("Type it in the chat - @ to @ letters, hidden from everybody",tostring(K.TEXT_LEAST),
tostring(K.TEXT_MOST))
local note=nil
if S.note~=nil and N()-S.note.at<150 then note=OF.lang.fill("Not taken: @",OF.lang.t(S.note.w or""))end
local bj=math.max(a8,math.floor(36*u))
local room=math.floor(x-2*Hh.MARGIN)
local pw=math.min(room,math.floor(math.max(tw(cf,"body"),tw(c6,"body"),note~=nil and tw(note,"body")or 0)
+2*pad))
local lines=2+(note~=nil and 1 or 0)
local ph=lines*bj+2*pad
local px=math.floor(math.max(Hh.MARGIN,(x-pw)/2))
local py=J.clear_corner(px,math.floor(dw-Hh.MARGIN-ph-dw*0.04),pw,ph)
Hh.plate(px,py,pw,ph,{alpha=0.92,strip=S.done and"good"or"accent"})
local c7=py+pad+bj/2
local cg=math.min(1,(pw-2*pad)/math.max(1,tw(cf,"body")))
Hh.text_mid(cf,px+pad,c7,"body",S.draft~=nil and(S.done and"good"or"accent")or"mute",255,nil,cg)
c7=c7+bj
cg=math.min(1,(pw-2*pad)/math.max(1,tw(c6,"body")))
Hh.text_mid(c6,px+pad,c7,"body","ink",235,nil,cg)
if note~=nil then Hh.text_mid(note,px+pad,c7+bj,"body","warn",255)end
end
function G.hud_draw(s,bT,eF,dU)
local fe=H_()
local u=math.min(eF/1920,dU/1080)
if ao(s,bT)then return end
J.hud_tray(S,eF,dU,{
tools={{"done",S.done and OF.lang.t("Done - paint on")or OF.lang.t("Done"),S.done}},
hints={{G.KEYS.done,S.done and OF.lang.t("Not done")or OF.lang.t("Done")}},
})
J.hud_cursor(S)
if bT.mode=="copy"and bT.cells~=nil then
local ch=math.max(3,math.floor(7*u))
local pad=math.max(8,math.floor(14*u))
local b0=math.floor((J.CARD.band+J.CARD.kick)*u)
local w,h=32*ch+2*pad,20*ch+pad+b0
local x,y=fe.MARGIN,math.floor(dU*0.5)
J.dark_card(x,y,w,h,"Paint this again")
J.draw_small(bT.cells,x+pad,y+b0,ch)
end
end
function G.hud_show(s,sw,sh)
local aN=H_()
local L=G.layout()
local u=math.min(sw/1920,sh/1080)
local pad=math.max(8,math.floor(14*u))
local ap=math.max(16,math.floor(28*u))
local ai=math.max(ap,math.floor(38*u))
local g=O()
ag.n=0
S.hits=ag
if s.album==0 then return end
local cw=S.show[s.album]
local aR=cw~=nil and cw.pages or{}
local counts={}
for _,i in ipairs(OF.groups.audience(OF.groups.MODE))do
local dV,row=gNetworkPlayers[i],gPlayerSyncTable[i]
if dV~=nil and dV.connected and row~=nil then
local v=tonumber(row[K.STAR])or 0
if math.floor(v/10)==s.album then
local e=v%10
local p=aR[e]
if p~=nil and p.by~=dV.globalIndex then counts[e]=(counts[e]or 0)+1 end
end
end
end
local c8=gPlayerSyncTable[0]
local mine=c8~=nil and tonumber(c8[K.STAR])or 0
if s.page==0 or s.page>s.steps then
if L~=nil then J.draw_on_easel(L.show,nil,S)end
if s.page==0 then
R(S.quad,OF.lang.fill("@'s album",al(s.owner)),bZ)
else
local n=s.steps
local a9=math.min(4,n)
local rows=math.ceil(n/a9)
local ba=math.max(3,math.floor(math.min((sw*0.8/a9-2*pad)/32,
(sh*0.62/rows-ai-2*pad)/20)))
local c9,dD=32*ba+2*pad,20*ba+ai+2*pad
local ff=math.floor((sw-(a9*c9+(a9-1)*pad))/2)
local fg=math.floor(sh*0.14)
for e=1,n do
local fh,fi=(e-1)%a9,math.floor((e-1)/a9)
local x,y=ff+fh*(c9+pad),fg+fi*(dD+pad)
local cF=mine==s.album*10+e
aN.plate(x,y,c9,dD,{alpha=0.96,strip=cF and"target"or nil})
aA(aR[e],x+pad,y+pad,ba)
local p=aR[e]
local by=p~=nil and p.by~=nil and p.by>=0 and al(p.by)or""
local label=by
local dW=math.min(1,(c9-2*pad-ap*2)/math.max(1,tw(label,"body")))
aN.text_mid(label,x+pad,y+pad+20*ba+ai/2,"body","ink",235,nil,dW)
if(counts[e]or 0)>0 then
local word=tostring(counts[e])
local sx=x+c9-pad-tw(word,"body")-ap
aN.icon("star",sx+ap/2,y+pad+20*ba+ai/2,ap*0.8,"target",255)
aN.text_mid(word,sx+ap,y+pad+20*ba+ai/2,"body","target",255)
end
end
end
else
local page=aR[s.page]
if L~=nil then
if page~=nil and page.kind=="p"and page.cells~=nil and not page.lost then
J.draw_on_easel(L.show,page.cells,S)
else
J.draw_on_easel(L.show,nil,S)
if page==nil or page.kind==nil or(page.kind=="p"and page.cells==nil and not page.lost)then
R(S.quad,OF.lang.t("..."),{150,140,120})
elseif page.lost then
R(S.quad,OF.lang.t("(lost on the way)"),{150,120,100})
else
R(S.quad,page.text,bZ)
end
end
end
if page~=nil and page.kind~=nil then
local who=page.by~=nil and page.by>=0 and al(page.by)or""
local line
if page.lost then line=OF.lang.fill("Meant for @ - it never arrived",who)
elseif page.kind=="p"then line=OF.lang.fill("Painted by @",who)
elseif page.filled then line=OF.lang.t("Nobody wrote it - the relay picked one")
else line=OF.lang.fill("Written by @",who)end
local bA=mine==s.album*10+s.page
local n=counts[s.page]or 0
local bu=n>0 and tostring(n)or""
local w=math.floor(tw(line,"body")+(n>0 and(ap+tw(bu,"body")+aN.S.s4)or 0)+2*pad)
local h=ai+2*pad
local x=math.floor((sw-w)/2)
local y=math.floor(sh*0.63)
aN.plate(x,y,w,h,{alpha=0.94,strip=bA and"target"or"accent"})
local lw=aN.text_mid(line,x+pad,y+h/2,"body","ink",255)
if n>0 then
local eG=x+pad+(lw or tw(line,"body"))+aN.S.s4
aN.icon("star",eG+ap/2,y+h/2,ap*0.8,"target",255)
aN.text_mid(bu,eG+ap,y+h/2,"body","target",255)
end
end
local ci=math.max(2,math.floor(3*u))
local dX=32*ci
local n=s.page
local da=n*dX+(n-1)*pad
local fj=math.floor((sw-da)/2)
local sy=math.floor(sh*0.76)
for e=1,n do
local x=fj+(e-1)*(dX+pad)
if e==s.page then aN.rect(x-3,sy-3,dX+6,20*ci+6,"accent",255)end
aA(aR[e],x,sy,ci)
end
end
local list={}
if g==s.owner then
list[#list+1]={G.KEYS.next,s.page>s.steps and OF.lang.t("Next album")or OF.lang.t("Turn the page")}
if s.page>0 then list[#list+1]={G.KEYS.back,OF.lang.t("Back")}end
end
local page=aR[s.page]
local cj=s.page>=1 and s.page<=s.steps and page~=nil and page.kind~=nil and not page.lost
and page.by~=g
if cj then
list[#list+1]={G.KEYS.star,mine==s.album*10+s.page and OF.lang.t("Take the star back")
or OF.lang.t("Star this page")}
end
local db=g==s.owner and OF.lang.t("Your album - you turn the pages")
or OF.lang.t("One star an album - for the page you like best")
local w=math.max(tw(db,"body"),J.chip_row(list,0,0,ap,false))
local dY=math.floor(w+2*pad)
local dZ=math.floor(2*ai+2*pad)
local cG=math.floor(sw-aN.MARGIN-dY)
local b1=J.clear_corner(cG,math.floor(sh-aN.MARGIN-dZ-sh*0.12),dY,dZ)
aN.plate(cG,b1,dY,dZ,{alpha=0.92,strip=g==s.owner and"accent"or"target"})
aN.text_mid(db,cG+pad,b1+pad+ai/2,"body",g==s.owner and"accent"or"ink",255)
if#list>0 then J.chip_row(list,cG+pad,b1+pad+ai*1.5,ap)end
local at=cG+pad
for _,ck in ipairs(list)do
local iw=J.chip_row({ck},0,0,ap,false)
local kind=ck[1]==G.KEYS.next and"next"or(ck[1]==G.KEYS.back and"back"or"star")
aC(at,b1+pad+ai,iw,ai,kind,nil)
at=at+iw+aN.S.s4
end
if S.note~=nil and S.note.k=="s"and N()-S.note.at<90 then
aN.text_mid(OF.lang.t("Not your own page"),cG+pad,b1-ai/2,"body","warn",255)
end
end
function G.hud_favourites(dA,dc,d_,cx,b2)
local bU=H_()
local s=G.state()
if s==nil or s.albums<1 then return false end
local u=math.min(dA/1920,dc/1080)
local pad=math.max(6,math.floor(12*u))
local ad=math.max(16,math.floor(30*u))
local d0=G.favourites()
local n=s.albums
local bb=math.min(4,n)
local rows=math.ceil(n/bb)
local left=math.max(bU.MARGIN,d_ or 0)
local room=dA-left-bU.MARGIN
local bV=math.max(2,math.floor(math.min((room/bb-3*pad)/32,
(dc*0.68/rows-2*ad-3*pad)/20,9*u)))
local cH,dd=32*bV+2*pad,20*bV+2*ad+2*pad
local total=bb*cH+(bb-1)*pad
local fk=math.floor(left+(room-total)/2)
local ty=math.floor(dc*0.12)
if b2 then
local title=OF.lang.t("The favourites of the evening")
local dE=tw(title,"heading")
bU.plate(math.floor((dA-dE)/2-2*pad),ty,math.floor(dE+4*pad),ad+2*pad,
{alpha=0.94*(cx or 1),strip="target"})
bU.text_centred(title,dA/2,ty+pad+ad/2,"heading","target",255)
end
local de=rows*dd+(rows-1)*pad
local fl=b2 and(ty+ad+3*pad)or math.floor(math.max(dc*0.12,(dc-de)/2))
for a=1,n do
local fm,fo=(a-1)%bb,math.floor((a-1)/bb)
local x,y=fk+fm*(cH+pad),fl+fo*(dd+pad)
local f=d0[a]or{page=0,stars=0}
local bk=S.show[a]
local e=f.page
if e==0 then e=s.steps end
local page=bk~=nil and bk.pages[e]or nil
bU.plate(x,y,cH,dd,{alpha=0.96*(cx or 1),strip=f.stars>0 and"target"or nil})
local owner=bk~=nil and bk.owner or-1
local df=OF.lang.fill("@'s album",owner>=0 and al(owner)or"?")
local d1=math.min(1,(cH-2*pad)/math.max(1,tw(df,"body")))
bU.text_mid(df,x+pad,y+pad+ad/2,"body","accent",255,nil,d1)
aA(page,x+pad,y+pad+ad,bV)
local by=page~=nil and page.by~=nil and page.by>=0 and al(page.by)or""
local dg=f.stars>0 and by or OF.lang.fill("@ - no stars",by)
local fy=y+pad+ad+20*bV+ad/2
local m2=math.min(1,(cH-2*pad-(f.stars>0 and 2*ad or 0))/math.max(1,tw(dg,"body")))
bU.text_mid(dg,x+pad,fy,"body","ink",235,nil,m2)
if f.stars>0 then
local word=tostring(f.stars)
local eH=x+cH-pad-tw(word,"body")-ad
bU.icon("star",eH+ad/2,fy,ad*0.8,"target",255)
bU.text_mid(word,eH+ad,fy,"body","target",255)
end
end
return true
end
function mode.hud()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
local s=G.state()
local eI=H_()
if s==nil or eI==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local dh,di=djui_hud_get_screen_width(),djui_hud_get_screen_height()
local ak=aB(s)
S.tray,S.hits=nil,nil
if(s.phase=="W"or s.phase=="D"or s.phase=="C")and ak~=nil then
local e=G.my_easel(s)
if e~=nil then
if s.kind=="d"then
if ao(s,ak)then
J.draw_on_easel(e,ak.cells,S)
else
J.draw_on_easel(e,am().cells,S)
end
elseif ak.mode=="describe"then
J.draw_on_easel(e,ak.cells,S)
if ak.cells==nil then R(S.quad,OF.lang.t("..."),{150,140,120})end
else
J.draw_on_easel(e,nil,S)
local text=ak.mode=="retell"and ak.text or S.draft
if text~=nil then
R(S.quad,text,ak.mode=="retell"and bZ or{60,50,90})
else
R(S.quad,OF.lang.t("Your sentence appears here"),{170,160,140})
end
end
end
end
local text,bw,d2=bz(s,ak)
if text~=nil and text~=""then
eI.state_line("irstep",text,{prio=70,tone=d2,figure=bw,
urgent=(s.phase=="W"or s.phase=="D")and bw~=nil and bw<=10 and not S.done})
end
if s.phase=="W"or s.phase=="D"or s.phase=="C"or s.phase=="H"then
G.hud_dots(s,dh,di)
if ak~=nil and s.phase=="W"then G.hud_write(s,ak,dh,di)
elseif ak~=nil and s.phase=="D"then G.hud_draw(s,ak,dh,di)end
elseif s.phase=="S"then
G.hud_show(s,dh,di)
elseif s.phase=="F"then
G.hud_favourites(dh,di,0,1)
end
end
function mode.results_card(d3,eJ)
local d4=H_()
if d4==nil or(OF.util.asks(d4,"blocked")and d4.blocked())then return false end
djui_hud_set_resolution(RESOLUTION_DJUI)
local fp,fq=djui_hud_get_screen_width(),djui_hud_get_screen_height()
return G.hud_favourites(fp,fq,d3,math.min(1,(eJ or 30)/10),true)
end
function mode.cleanup()
a2()
aj(false)
for eK in pairs(aL)do
local m=gMarioStates[eK]
aL[eK]=nil
if m~=nil and OF.util.asks(OF.anim,"let_go")then OF.anim.let_go(m)end
end
if S.cam then
S.cam=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam(K.KEY)end
end
if OF.util.is_host()then
OF.util.publish(K.STATE,nil)
OF.util.publish(K.AT,nil)
OF.util.publish(K.FAV,nil)
H.s,H.queue,H.head,H.albums=nil,{},1,{}
end
local row=gPlayerSyncTable[0]
if row~=nil and row[K.STAR]~=nil then OF.util.publish_row(0,K.STAR,nil)end
aY()
return true
end
OF.gamemodes.hook(mode,HOOK_ON_CHAT_MESSAGE,function(m,cI)return G.on_chat_message(m,cI)end)
OF.gamemodes.hook(mode,HOOK_MARIO_UPDATE,function(m)G.mario_update(m)end)
OF.gamemodes.register(mode)
