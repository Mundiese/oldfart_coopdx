OF.records=OF.records or{}
local G=OF.records
G.PATH="records.txt"G.PREV="records.prev.txt"G.FORM="ofrec 1"G.TOP=5
G.WINS_KEEP=40
G.NAME_MOST=16
G.LABEL_MOST=32
G.ASK_EVERY=10
G.PACKET_ASK="recask"G.PACKET_VIEW="recview"G.DOUBTS_KEPT=8
G.book=G.book or{}G.state=G.state or{loaded=false,readonly=false,why=nil,dirty=false,loadedText=nil,prevKept=false}G.view=G.view or{}G.asked=G.asked or{}G.doubts=G.doubts or{}
local function aY()if clock_elapsed_f64~=nil then return clock_elapsed_f64()end
if clock_elapsed~=nil then return clock_elapsed()end
return 0
end
function G.clean_name(name)
local text=tostring(name or"")text=string.gsub(text,"\\".."#%x*\\?","")text=string.gsub(text,"[%z\1-\31|]"," ")text=string.gsub(text,"^%s+","")text=string.gsub(text,"%s+$","")if#text>G.NAME_MOST then text=string.sub(text,1,G.NAME_MOST)end
if text==""then text="somebody"end
return text
end
local function U(text)text=string.gsub(tostring(text or""),"[%c|]"," ")if#text>G.LABEL_MOST then text=string.sub(text,1,G.LABEL_MOST)end
return text
end
function G.squash(text)
local out=string.lower(tostring(text or""))out=string.gsub(out,"[^%w%._]","")if#out>48 then out=string.sub(out,1,48)end
return out
end
function G.today()
local t=OF.util.optional("get_time",nil)t=tonumber(t)if t==nil or t<=0 then return 0 end
return math.floor(t/86400)end
function G.day_text(bQ)bQ=math.floor(tonumber(bQ)or 0)if bQ<=0 then return""end
local z=bQ+719468
local cM=(z>=0 and z or z-146096)//146097
local br=z-cM*146097
local bR=(br-br//1460+br//36524-br//146096)//365
local y=bR+cM*400
local cN=br-(365*bR+bR//4-bR//100)
local mp=(5*cN+2)//153
local d=cN-(153*mp+2)//5+1
local m=mp<10 and mp+3 or mp-9
if m<=2 then y=y+1 end
return string.format("%04.0f-%02.0f-%02.0f",y,m,d)end
G.CHARS={M="Mario",L="Luigi",T="Toad",W="Wario",V="Waluigi"}
function G.char_of(bf)
local cX=gNetworkPlayers~=nil and gNetworkPlayers[bf or 0]or nil
local index=cX~=nil and(tonumber(cX.overrideModelIndex)or cX.modelIndex)or nil
if index==nil then return"-"end
if index==(CT_MARIO or 0)then return"M"end
if index==(CT_LUIGI or 1)then return"L"end
if index==(CT_TOAD or 2)then return"T"end
if index==(CT_WALUIGI or 3)then return"V"end
if index==(CT_WARIO or 4)then return"W"end
return"-"end
function G.value_text(cat,value,dD)value=tonumber(value)or 0
local kind=string.match(cat or"","^m%.[%w_]+%.(%a+)")if string.sub(cat or"",1,2)=="r."and OF.speedrun~=nil then
return OF.speedrun.format_time(value)end
if kind=="fast"then
return string.format("%.0f:%02.0f",math.floor(value/60),math.floor(value%60))end
if kind=="wins"then return OF.lang.fill("@ win(s)",math.floor(value))end
if kind=="ghost"and OF.speedrun~=nil then return OF.speedrun.format_time(value)end
return tostring(math.floor(value))end
local function sorted(cat)
local entry=G.book[cat]if entry==nil then return end
local low=entry.better=="l"table.sort(entry.rows,function(a,b)if a.v~=b.v then if low then return a.v<b.v end return a.v>b.v end
if a.day~=b.day then return a.day<b.day end
return a.name<b.name
end)end
local function bY(cat)if string.match(cat,"%.wins$")then return G.WINS_KEEP end
return G.TOP
end
function G.offer(cat,aD,label,value,who,name,cY,dE,players)if not G.ready(true)then return nil end
cat=G.squash(cat)value=tonumber(value)if cat==""or value==nil or value~=value or value<=0 then return nil end
aD=aD=="l"and"l"or"h"who=tostring(who or"")if who==""then who="nm"..string.lower(G.clean_name(name))end
who=string.gsub(who,"[%c\t]","")
local entry=G.book[cat]if entry==nil then
entry={better=aD,label=U(label),rows={}}G.book[cat]=entry
end
if label~=nil and label~=""then entry.label=U(label)end
local top=entry.rows[1]
local was=top~=nil and top.v or nil
local row=nil
for _,r in ipairs(entry.rows)do if r.who==who then row=r end end
local low=aD=="l"if row~=nil then
local bI=(low and value<row.v)or(not low and value>row.v)if not bI then return nil end
else
row={who=who}table.insert(entry.rows,row)end
row.v,row.name=value,G.clean_name(name)row.char,row.day=cY or"-",math.floor(tonumber(dE)or G.today())row.n=tonumber(players)~=nil and math.floor(tonumber(players))or nil
sorted(cat)while#entry.rows>bY(cat)do table.remove(entry.rows)end
local place=nil
for i,r in ipairs(entry.rows)do if r==row then place=i end end
G.state.dirty=true
if place==nil or place>G.TOP then return nil end
return place,was
end
function G.tally(cat,label,who,name,cZ)if not G.ready(true)then return nil end
cat=G.squash(cat)
local entry=G.book[cat]
local b5=0
if entry~=nil then
for _,r in ipairs(entry.rows)do if r.who==who then b5=r.v end end
end
return G.offer(cat,"h",label,b5+1,who,name,cZ,G.today())end
function G.rows(cat)cat=G.squash(cat)if G.local_book()then
local entry=G.book[cat]if entry==nil then return nil end
return entry.rows,entry.label,entry.better
end
local bg=G.view[cat]if bg==nil then return nil end
return bg.rows,bg.label,bg.better
end
function G.best(cat)
local rows=G.rows(cat)return rows~=nil and rows[1]or nil
end
function G.under(bs)
local out={}
local from=G.local_book()and G.book or G.view
for cat in pairs(from)do
if string.sub(cat,1,#bs)==bs then out[#out+1]=cat end
end
table.sort(out)return out
end
function G.local_book()return OF.util.is_host()end
function G.strike(cat,who)if not OF.util.is_host()or not G.ready(true)then return false end
local entry=G.book[cat]if entry==nil then return false end
for i,r in ipairs(entry.rows)do
if r.who==who then
table.remove(entry.rows,i)if#entry.rows==0 then G.book[cat]=nil end
G.state.dirty=true
G.log("Record removed by the host: @ @ (@)",entry.label,G.value_text(cat,r.v),r.name)G.flush()return true
end
end
return false
end
function G.clear(av)if not OF.util.is_host()or not G.ready(true)then return 0 end
local bh=0
for cat in pairs(G.book)do
if av==nil or cat==av or string.sub(cat,1,#av)==av then
G.book[cat]=nil
bh=bh+1
end
end
if bh>0 then
G.state.dirty=true
G.log("Records cleared by the host: @",tostring(av or"all"))G.flush()end
return bh
end
function G.log(template,...)
local text=OF.lang.fill(template,...)if OF.util.asks(OF.chatlog,"add_system")then OF.chatlog.add_system(text)end
return text
end
local function N(c_)
local hide=OF.util.binding("mod_fs_hide_errors")if hide~=nil then pcall(hide,true)end
local ok,result=pcall(c_)if hide~=nil then pcall(hide,false)end
if not ok then return nil end
return result
end
local function X(make)
local get=OF.util.binding("mod_fs_get")if get==nil then return nil,"no ModFS in this build"end
local dF=N(function()return get()end)if dF~=nil then return dF end
local aS=OF.util.binding("mod_fs_get_last_error")
local b6=aS~=nil and N(function()return aS()end)or nil
if type(b6)=="string"and b6~=""then return nil,b6 end
if not make then return nil end
local bt=OF.util.binding("mod_fs_create")if bt==nil then return nil,"no ModFS in this build"end
return N(function()return bt()end)end
local function aT(dW,path)
local file=N(function()return dW:get_file(path)end)if file==nil then return nil end
N(function()return file:set_text_mode(true)end)N(function()return file:rewind()end)
local text=N(function()return file:read_string()end)return type(text)=="string"and text or""end
local function aE(dG,path,text)
local file=N(function()return dG:get_file(path)end)if file==nil then file=N(function()return dG:create_file(path,true)end)end
if file==nil then return false end
N(function()return file:set_text_mode(true)end)N(function()return file:rewind()end)
local size=tonumber(file.size)or 0
if size>0 then N(function()return file:erase(size)end)end
N(function()return file:rewind()end)return N(function()return file:write_string(text)end)==true
end
function G.parse(text)
local bi={}if text==nil or text==""then return bi end
local lines={}for line in string.gmatch(text.."\n","([^\n]*)\n")do lines[#lines+1]=line end
local version=tonumber(string.match(lines[1]or"","^ofrec (%d+)$"))if version==nil then return nil,"not a record book"end
if version>1 then return nil,"written by a newer build"end
for i=2,#lines do
local f={}for piece in string.gmatch(lines[i].."\t","([^\t]*)\t")do f[#f+1]=piece end
local cat,value=G.squash(f[1]),tonumber(f[3])
local label=f[8]if OF.savemig~=nil and type(OF.savemig.record_cat)=="function"then
cat,label=OF.savemig.record_cat(cat),OF.savemig.record_label(label)end
if cat~=""and value~=nil and value==value and value>0 and(f[4]or"")~=""then
local entry=bi[cat]if entry==nil then
entry={better=f[2]=="l"and"l"or"h",label=U(label),rows={}}bi[cat]=entry
end
table.insert(entry.rows,{v=value,who=f[4],name=G.clean_name(f[5]),char=(f[6]~=nil and f[6]~="")and f[6]or"-",day=math.floor(tonumber(f[7])or 0),n=tonumber(f[9])})end
end
return bi
end
function G.serialize(b7)
local bj={}for cat in pairs(b7)do bj[#bj+1]=cat end
table.sort(bj)
local out={G.FORM}for _,cat in ipairs(bj)do
local entry=b7[cat]for _,r in ipairs(entry.rows)do
out[#out+1]=table.concat({cat,entry.better,tostring(math.floor(r.v)==r.v
and math.floor(r.v)or r.v),r.who,r.name,r.char or"-",tostring(r.day or 0),entry.label or"",r.n~=nil and tostring(r.n)or""},"\t")end
end
return table.concat(out,"\n").."\n"end
local function a9(c0,cat)
local c1=G.book
G.book=c0
sorted(cat)G.book=c1
end
function G.ready(write)if not OF.util.is_host()then return false end
local bu=G.state
if not bu.loaded then
bu.loaded=true
local fs,b8=X(false)if fs==nil and b8~=nil then
bu.readonly,bu.why=true,b8
G.log("Records are read-only this session: the save could not be read (@)",b8)elseif fs~=nil then
local text=aT(fs,G.PATH)
local a0,why=G.parse(text)if a0==nil then
bu.readonly,bu.why=true,why
G.log("Records are read-only this session: @",why)a0=G.parse(aT(fs,G.PREV))or{}else
bu.loadedText=text
end
for cat in pairs(a0)do a9(a0,cat)end
G.book=a0
end
end
if write and bu.readonly then return false end
return true
end
function G.write_book(dH)
local st=G.state
if not OF.util.is_host()or not st.loaded or st.readonly or not st.dirty then return nil end
if G.ghost~=nil and G.ghost.prune~=nil then G.ghost.prune()end
if not st.prevKept and st.loadedText~=nil and st.loadedText~=""then
if aE(dH,G.PREV,st.loadedText)then st.prevKept=true end
end
if not aE(dH,G.PATH,G.serialize(G.book))then return false end
st.dirty=false
if G.ghost~=nil and G.ghost.state~=nil then G.ghost.state.dirty=false end
return true
end
function G.flush()
local c2=G.state
if not OF.util.is_host()or not c2.loaded or c2.readonly or not c2.dirty then return false end
local dI=X(true)if dI==nil then return false end
if G.write_book(dI)==false then return false end
OF.fsb.mark("records",true)return true
end
OF.fsb.register("records",function(dX)
local wrote=G.write_book(dX)if G.ghost~=nil and G.ghost.state~=nil and G.ghost.state.dirty then
G.ghost.state.dirty=false
if wrote==nil then wrote=true end
end
return wrote
end)hook_event(HOOK_ON_EXIT,function()G.flush()end)
function G.offer_board(bJ,label,cF,bw)if not G.ready(true)then return{}end
local S=OF.speedrun
local aF={}for _,entry in ipairs(cF or{})do
local ba=entry.doubted
or(not entry.departed and entry.globalIndex~=nil and S.doubt[entry.globalIndex])if not ba and(entry.time or 0)>0 then
local who,b9=bw(entry)
local place=G.offer("r."..bJ,"l",label,math.floor(entry.time),who,entry.name,b9,G.today())if place~=nil then
aF[#aF+1]={entry=entry,place=place,who=who,char=b9}end
elseif ba and(entry.time or 0)>0 then
G.note_doubt(bJ,label,entry,bw(entry))end
end
G.flush()if G.ghost~=nil and G.ghost.ask_placed~=nil then
G.ghost.ask_placed(bJ,aF)end
return aF
end
function G.note_doubt(c3,label,entry,who,c4)
local S=OF.speedrun
local why=entry.why or(not entry.departed and S.doubtWhy~=nil and S.doubtWhy[entry.globalIndex])or"clock"table.insert(G.doubts,{slot=c3,label=label,time=math.floor(entry.time),name=G.clean_name(entry.name),who=who,char=c4 or"-",why=why,day=G.today()})while#G.doubts>G.DOUBTS_KEPT do table.remove(G.doubts,1)end
end
function G.lift(index)if not OF.util.is_host()then return false end
local d=G.doubts[index]if d==nil then return false end
table.remove(G.doubts,index)G.log("The host lifted the doubt on @'s @ (@)",d.name,OF.speedrun.format_time(d.time),d.label)G.offer("r."..d.slot,"l",d.label,d.time,d.who,d.name,d.char,d.day)G.flush()return true
end
function G.forget_doubt(index)if not OF.util.is_host()or G.doubts[index]==nil then return false end
local d=table.remove(G.doubts,index)G.log("The host struck @'s doubted @ (@)",d.name,OF.speedrun.format_time(d.time),d.label)return true
end
G.DOUBT_WORDS={clock="the host's clock disagreed",goal="never seen at the finish",count="fewer stars than the category",route="a Bowser stage was never seen",}G.MODE_BESTS={splitsecond={high="High score"},molepatch={high="High score"},giltframe={high="High score"},lostlakitu={high="High score"},plankpanic={high="High score"},trapline={high="High score"},shellrace={fast="Fastest race"},teeter={fast="Fastest tower"},tethertower={fast="Fastest climb"},swingback={high="High score"},noodlebrawl={high="Most round wins"},beaconwar={high="Most knock-outs"},skytumble={high="Most tour points"},gungame={fast="Fastest win"},infected={high="Most points"},breakthrough={fast="Fastest win"},swarmblaster={high="High score"},coinrush={high="Most coins"},horde={high="High score"},}G.FAST_LEAST=5
function G.place_key()
local place=OF.util.asks(OF.gamemodes,"round_place")and OF.gamemodes.round_place()or nil
if place==nil then return"any",""end
local key=OF.util.asks(OF.speedrun,"level_key")and OF.speedrun.level_key(place.level)or tostring(place.level)
local name=OF.util.level_name(place.level,place.area)return G.squash(key),name
end
function G.harvest(mode,played,aO)if mode==nil or mode.key==nil or not G.ready(true)then return 0 end
local key=G.squash(mode.key)
local name=OF.lang.t(mode.name or mode.key)
local bK=0
local function ca(place,was,label,value,who,cat)if place~=1 then return end
bK=bK+1
if OF.util.asks(OF.notify,"send_all")then
OF.notify.send_all("New lobby record: @","star",4,
OF.lang.fill("@ - @",who,OF.lang.t(label).." "..G.value_text(cat,value)))end
end
for _,li in ipairs(aO or{})do
local dJ=gNetworkPlayers[li]if dJ~=nil then
G.tally("m."..key..".wins",OF.lang.fill("@: most wins",name),
OF.util.player_id(li),dJ.name,G.char_of(li))end
end
local wants=G.MODE_BESTS[mode.key]or{}if wants.fast~=nil and#(aO or{})==1 and OF.util.asks(OF.gamemodes,"elapsed")then
local c5=aO[1]
local seconds=math.floor(tonumber(OF.gamemodes.elapsed())or 0)
local c6=gNetworkPlayers[c5]if c6~=nil and seconds>=G.FAST_LEAST then
local bL,aU=G.place_key()
local cat="m."..key..".fast."..bL
local label=aU~=""and OF.lang.fill("@ (@)",wants.fast,aU)or wants.fast
local place,was=G.offer(cat,"l",label,seconds,OF.util.player_id(c5),c6.name,G.char_of(c5),G.today(),#(played or{}))ca(place,was,label,seconds,G.clean_name(c6.name),cat)end
end
if wants.high~=nil and not mode.scoreIsTime then
local cat="m."..key..".high"
local best,a1=0,nil
for _,entry in ipairs(played or{})do
local score=tonumber(OF.util.row_score(gPlayerSyncTable[entry.localIndex]))or 0
if score==score and score>0 then
local dK=gNetworkPlayers[entry.localIndex]
local place=G.offer(cat,"h",wants.high,math.floor(score),
OF.util.player_id(entry.localIndex),dK~=nil and dK.name or"",G.char_of(entry.localIndex),G.today(),#(played or{}))if place==1 and score>best then best,a1=score,entry.localIndex end
end
end
if a1~=nil then
local dL=gNetworkPlayers[a1]ca(1,nil,wants.high,math.floor(best),G.clean_name(dL~=nil and dL.name or""),cat)end
end
G.flush()return bK
end
function G.want(a2)if G.local_book()then return false end
local at=G.asked[a2]
local now=aY()if at~=nil and now-at<G.ASK_EVERY then return false end
G.asked[a2]=now
return OF.util.send_to_host({ofp=G.PACKET_ASK,p=string.sub(tostring(a2),1,64)})end
function G.pack(cat)
local entry=G.book[cat]if entry==nil then return nil end
local parts={cat.."|"..entry.better.."|"..(entry.label or"")}for i=1,math.min(G.TOP,#entry.rows)do
local r=entry.rows[i]
local kept=G.ghost~=nil and G.ghost.has(cat,r.who,r.v)and 1 or 0
parts[#parts+1]=string.format("%.0f|%s|%s|%.0f|%.0f|%s",math.floor(r.v),r.name,r.char or"-",math.floor(r.day or 0),kept,r.n~=nil and string.format("%.0f",r.n)or"")end
local text=table.concat(parts,"\n")if#text>250 then text=string.sub(text,1,250)end
return text
end
function G.unpack(text,into)if type(text)~="string"then return nil end
local lines={}for line in string.gmatch(text.."\n","([^\n]*)\n")do lines[#lines+1]=line end
local cat,cb,label=string.match(lines[1]or"","^([%w%._]+)|([lh])|(.*)$")if cat==nil then return nil end
local rows={}for i=2,#lines do
local v,name,c7,dM,kept,n=string.match(lines[i],"^(%d+)|([^|]*)|([^|]*)|(%d+)|?([01]?)|?(%d*)$")if v~=nil then
rows[#rows+1]={v=tonumber(v),name=G.clean_name(name),char=c7,day=tonumber(dM)or 0,ghost=kept=="1",n=tonumber(n)}end
end
into[cat]={label=U(label),better=cb,rows=rows}return cat
end
local ab=8
local aG=48
local function bx(data)if type(data)~="table"then return end
local c8=G.ghost
if c8~=nil then
if data.ofp==c8.PACKET_WANT then
if OF.util.from_host(data)then c8.on_want(data)end
return
end
if data.ofp==c8.PACKET_GET then
local bS=OF.util.asked_by(data)if bS~=nil then c8.on_get(data,bS)end
return
end
if data.ofp==c8.PACKET_NONE then
if OF.util.from_host(data)then c8.on_none(data)end
return
end
end
if data.ofp==G.PACKET_ASK then
if not OF.util.is_host()then return end
local bk=OF.util.asked_by(data)if bk==nil or not G.ready(false)then return end
local aw=G.squash(data.p or"")if string.sub(aw,1,2)~="r."and string.sub(aw,1,2)~="m."then return end
local c9=G.under(aw)
local out,n={ofp=G.PACKET_VIEW,p=aw,last=0},0
for i,cat in ipairs(c9)do
if i>aG then break end
n=n+1
out["c"..n]=G.pack(cat)if n>=ab then
OF.util.send_to_player(bk,out)out,n={ofp=G.PACKET_VIEW,p=aw},0
end
end
out.last=1
OF.util.send_to_player(bk,out)return
end
if data.ofp==G.PACKET_VIEW then
if OF.util.is_host()or not OF.util.from_host(data)then return end
local aH=G.squash(data.p or"")if G.viewFresh~=aH then
for cat in pairs(G.view)do
if string.sub(cat,1,#aH)==aH then G.view[cat]=nil end
end
G.viewFresh=aH
end
for i=1,ab do G.unpack(data["c"..i],G.view)end
if data.last==1 then G.viewFresh=nil end
end
end
hook_event(HOOK_ON_PACKET_RECEIVE,bx)
local J=G.ghost or{}G.ghost=J
J.MAGIC="OFG1"J.PACK_MAGIC="OFGP"J.VERSION=1
J.KEY_EVERY=150
J.BUCKETS=16
J.DIR="ghosts/"J.BUDGET=2*1024*1024
J.FS_MOST=8*1024*1024
J.PART=900
J.SEND_EVERY=3
J.WATCH_EVERY=30
J.WATCH_NEAR=400
J.WATCH_AGREE=0.8
J.WATCH_LEAST=3
J.JUMP=600
J.TIME_SLACK=30
J.ASK_EVERY=10
J.WAIT_MOST=90
J.PACKET_WANT="rgwant"J.PACKET_GET="rgget"J.PACKET_NONE="rgnone"J.OP_UP=1
J.OP_DOWN=2
J.LOC_ROOM=0x100000
G.GHOST_PICK_STORE="run_rghost"J.PICK_STORE=G.GHOST_PICK_STORE
J.kept=J.kept or{}J.state=J.state or{read=false,readonly=false,dirty=false,broken={}}J.pending=J.pending or{}J.held=J.held or{}J.asked=J.asked or{}J.incoming=J.incoming or{}J.queue=J.queue or{}J.seen=J.seen or{}J.nextAsk=J.nextAsk or 0
local function ad(v)v=math.floor(v)if v>=0 then return v*2 end
return-v*2-1
end
local function T(c)if c%2==0 then return c//2 end
return-((c+1)//2)end
local function turn(d)return(math.floor(d)+32768)%65536-32768
end
local function bZ()return{parts={},bytes={},n=0}end
local function am(b,v)
local n=b.n+1
b.bytes[n]=v
b.n=n
if n>=4096 then
b.parts[#b.parts+1]=string.char(table.unpack(b.bytes,1,n))b.n=0
end
end
local function O(b,n)while n>=128 do
am(b,n%128+128)n=n//128
end
am(b,n)end
local function bM(b)if b.n>0 then
b.parts[#b.parts+1]=string.char(table.unpack(b.bytes,1,b.n))b.n=0
end
return table.concat(b.parts)end
local function P(s,at)
local n,bT=0,1
for _=1,9 do
local c=string.byte(s,at)if c==nil then error("short")end
at=at+1
if c<128 then return n+c*bT,at end
n=n+(c-128)*bT
bT=bT*128
end
error("varint")end
local cc="<I1I1I4I4c1"
local function aA(da)
local c=string.sub(tostring(da or"-"),1,1)if G.CHARS[c]==nil then c="-"end
return c
end
function J.encode(bU,frames,db)
local S=OF.speedrun
if bU==nil or S==nil or(bU.n or 0)<=0 then return nil end
local n,every=bU.n,S.GHOST_EVERY
local dc=J.MAGIC..string.pack(cc,J.VERSION,every,n,math.max(0,math.floor(tonumber(frames)or 0)),aA(db))
local b=bZ()
local dN,py,pz,dd,de,df=0,0,0,0,0,0
local pp,cO,pr,pa,pf,pl=0,0,0,0,0,0
for i=0,n-1 do
local x,y,z,p,dg,r,a,f,l=S.ghost_point(bU,i)if x==nil then return nil end
x,y,z=math.floor(x+0.5),math.floor(y+0.5),math.floor(z+0.5)l=math.floor(l)if i%J.KEY_EVERY==0 then
am(b,0x80)O(b,ad(x))O(b,ad(y))O(b,ad(z))O(b,ad(p))O(b,ad(dg))O(b,ad(r))O(b,ad(a))O(b,ad(f))O(b,l)dd,de,df=0,0,0
else
local aP=a~=pa
local cG=aP and 0 or pf+every
local a3=f~=cG
local cd=p~=pp or r~=pr
local moved=l~=pl
am(b,(aP and 1 or 0)+(a3 and 2 or 0)+(cd and 4 or 0)+(moved and 8 or 0))
local dx,dy,dz=x-dN,y-py,z-pz
O(b,ad(dx-dd))O(b,ad(dy-de))O(b,ad(dz-df))dd,de,df=dx,dy,dz
O(b,ad(turn(dg-cO)))if cd then O(b,ad(turn(p-pp)))O(b,ad(turn(r-pr)))end
if aP then O(b,ad(a))end
if a3 then O(b,ad(f))end
if moved then O(b,l)end
end
dN,py,pz,pp,cO,pr,pa,pf,pl=x,y,z,p,dg,r,a,f,l
end
return dc..bM(b)end
function J.decode(R)
local S=OF.speedrun
if S==nil then return nil,"no speedrun"end
if type(R)~="string"or string.sub(R,1,4)~=J.MAGIC then return nil,"not a ghost"end
local ok,cP,di=pcall(function()
local version,every,n,frames,dh,at=string.unpack(cc,R,5)if version~=J.VERSION then error("version")end
if every~=S.GHOST_EVERY then error("spacing")end
if n<=0 or n>S.GHOST_MOST then error("length")end
local fmt,b_=S.GHOST_FORMAT,S.GHOST_CHUNK
local out={n=n,chunks={},open={},from=0}
local x,y,z,vx,vy,vz=0,0,0,0,0,0
local p,yw,r,a,f,l=0,0,0,0,0,0
local has=OF.util.has_flag
for i=0,n-1 do
local flags=string.byte(R,at)if flags==nil then error("short")end
at=at+1
local c
if flags==0x80 then
c,at=P(R,at)x=T(c)c,at=P(R,at)y=T(c)c,at=P(R,at)z=T(c)c,at=P(R,at)p=T(c)c,at=P(R,at)yw=T(c)c,at=P(R,at)r=T(c)c,at=P(R,at)a=T(c)c,at=P(R,at)f=T(c)l,at=P(R,at)vx,vy,vz=0,0,0
else
if flags>15 or i%J.KEY_EVERY==0 then error("flags")end
c,at=P(R,at)vx=vx+T(c)c,at=P(R,at)vy=vy+T(c)c,at=P(R,at)vz=vz+T(c)x,y,z=x+vx,y+vy,z+vz
c,at=P(R,at)yw=turn(yw+T(c))if has(flags,4)then
c,at=P(R,at)p=turn(p+T(c))c,at=P(R,at)r=turn(r+T(c))end
local bb=has(flags,1)if bb then c,at=P(R,at)a=T(c)end
if has(flags,2)then
c,at=P(R,at)f=T(c)else
f=bb and 0 or f+every
end
if has(flags,8)then l,at=P(R,at)end
end
out.open[#out.open+1]=string.pack(fmt,x,y,z,p,yw,r,a,f,l)if#out.open>=b_ then
out.chunks[#out.chunks+1]=table.concat(out.open)out.open={}end
end
if at~=#R+1 then error("left over")end
return out,{every=every,n=n,frames=frames,char=dh}end)if not ok then return nil,tostring(cP)end
return cP,di
end
function J.sum(s)
local a,b=1,0
for i=1,#s,4096 do
local t={string.byte(s,i,math.min(#s,i+4095))}for k=1,#t do
a=(a+t[k])%65521
b=(b+a)%65521
end
end
return b*65536+a
end
local bV="<s1s1I4I4c1I4s4"
function J.bucket_of(cat)
local h=5381
for i=1,#cat do h=(h*33+string.byte(cat,i))%65536 end
return h%J.BUCKETS
end
local function aa(ce)return J.DIR..tostring(ce)..".bin"end
J.pack_path=aa
function J.parse_pack(bytes)if bytes==nil or bytes==""then return{}end
if string.sub(bytes,1,4)~=J.PACK_MAGIC then return nil,"not a ghost pack"end
local list={}
local ok,why=pcall(function()
local at=5
while at<=#bytes do
local e={}e.cat,e.who,e.v,e.day,e.char,e.sum,e.blob,at=string.unpack(bV,bytes,at)list[#list+1]=e
end
end)if not ok then return nil,tostring(why)end
return list
end
local function ai(dY,cf)
local file=N(function()return dY:get_file(aa(cf))end)if file==nil then return{}end
N(function()return file:rewind()end)
local size=tonumber(file.size)or 0
if size<=0 then return{}end
local bytes=N(function()return file:read_bytes(size)end)if type(bytes)~="string"or#bytes~=size then return nil,"unreadable"end
return J.parse_pack(bytes)end
local function aI(dj,cg,list)
local path=aa(cg)
local file=N(function()return dj:get_file(path)end)if#list==0 then
if file~=nil then N(function()return dj:delete_file(path)end)end
return true
end
local parts={J.PACK_MAGIC}for _,e in ipairs(list)do
local ok,bytes=pcall(string.pack,bV,e.cat,e.who,e.v,e.day,e.char,e.sum,e.blob)if not ok then return false end
parts[#parts+1]=bytes
end
if file==nil then file=N(function()return dj:create_file(path,false)end)end
if file==nil then return false end
N(function()return file:set_text_mode(false)end)N(function()return file:set_compression(0)end)N(function()return file:rewind()end)
local size=tonumber(file.size)or 0
if size>0 then N(function()return file:erase(size)end)end
N(function()return file:rewind()end)return N(function()return file:write_bytes(table.concat(parts))end)==true
end
local function aV(e,ch)J.kept[e.cat]=J.kept[e.cat]or{}J.kept[e.cat][e.who]={v=e.v,day=e.day,char=e.char,size=#e.blob,bucket=ch}end
local function bl(cat,who)
local per=J.kept[cat]if per==nil then return end
per[who]=nil
if next(per)==nil then J.kept[cat]=nil end
end
function J.ready(write)if not OF.util.is_host()or not G.ready(false)then return false end
local bN=J.state
if not bN.read then
bN.read=true
bN.broken={}J.kept={}
local dl,cQ=X(false)if dl==nil and cQ~=nil then
bN.readonly,bN.why=true,cQ
elseif dl~=nil then
for b=0,J.BUCKETS-1 do
local list,why=ai(dl,b)if list==nil then
bN.broken[b]=true
G.log("A ghost pack could not be read and is left alone this session: @ (@)",aa(b),tostring(why))else
for _,e in ipairs(list)do aV(e,b)end
end
end
end
end
if write and(bN.readonly or G.state.readonly)then return false end
return true
end
function J.place_of(cat,who,v)
local rows=G.rows(cat)if rows==nil then return nil end
for i,r in ipairs(rows)do
if i>G.TOP then return nil end
if r.who==who then
if v==nil or r.v==v then return i end
return nil
end
end
return nil
end
function J.usage()
local bytes,count=0,0
for _,per in pairs(J.kept)do
for _,e in pairs(per)do
bytes=bytes+(e.size or 0)count=count+1
end
end
return bytes,count
end
local function ah(ci)
local dm=X(false)
local ao,bO={},0
for cat,per in pairs(J.kept)do
for who,e in pairs(per)do
if ci(cat,who,e)and not J.state.broken[e.bucket]then
ao[e.bucket]=ao[e.bucket]or{}ao[e.bucket][cat.."\t"..who]=true
end
end
end
if dm==nil then return 0 end
for b,keys in pairs(ao)do
local list=ai(dm,b)if list~=nil then
local keep={}for _,e in ipairs(list)do
if keys[e.cat.."\t"..e.who]then bO=bO+1 else keep[#keep+1]=e end
end
if aI(dm,b,keep)then
for key in pairs(keys)do
local cat,who=string.match(key,"^(.-)\t(.*)$")bl(cat,who)end
J.state.dirty=true
end
end
end
return bO
end
function J.prune()if not J.ready(true)then return 0 end
return ah(function(cat,who,e)return J.place_of(cat,who,e.v)==nil end)end
function J.evict(need,b0,b1,place)
local az={}for cat,per in pairs(J.kept)do
for who,e in pairs(per)do
local at=J.place_of(cat,who,e.v)if at~=nil and at>=2 and at>=(place or 2)and not(cat==b0 and who==b1)then
az[#az+1]={cat=cat,who=who,place=at,day=e.day or 0,size=e.size or 0}end
end
end
table.sort(az,function(a,b)if a.place~=b.place then return a.place>b.place end
if a.day~=b.day then return a.day<b.day end
return a.cat<b.cat
end)
local chosen,aZ={},0
for _,v in ipairs(az)do
if aZ>=need then break end
chosen[v.cat.."\t"..v.who]=true
aZ=aZ+v.size
end
if aZ<need then return 0 end
return ah(function(cat,who)return chosen[cat.."\t"..who]==true end)end
function J.put(cat,who,v,dn,ax)if not J.ready(true)then return false,"read-only"end
if type(ax)~="string"or string.sub(ax,1,4)~=J.MAGIC then return false,"not a ghost"end
v=math.floor(tonumber(v)or 0)
local place=J.place_of(cat,who,v)if place==nil then return false,"not a record"end
local b=J.bucket_of(cat)if J.state.broken[b]then return false,"its pack could not be read"end
local old=J.kept[cat]~=nil and J.kept[cat][who]or nil
local function used()return J.usage()-(old~=nil and old.size or 0)end
if used()+#ax>J.BUDGET then
J.evict(used()+#ax-J.BUDGET,cat,who,place)old=J.kept[cat]~=nil and J.kept[cat][who]or nil
if used()+#ax>J.BUDGET then return false,"over the budget"end
end
local cH=X(true)if cH==nil then return false,"no save"end
if(tonumber(cH.totalSize)or 0)+#ax>J.FS_MOST then return false,"the save is full"end
local list=ai(cH,b)if list==nil then return false,"its pack could not be read"end
local out={}for _,e in ipairs(list)do
if not(e.cat==cat and e.who==who)then out[#out+1]=e end
end
local entry={cat=cat,who=who,v=v,day=G.today(),char=aA(dn),sum=J.sum(ax),blob=ax}out[#out+1]=entry
if not aI(cH,b,out)then return false,"the save refused it"end
aV(entry,b)J.state.dirty=true
for key in pairs(J.held)do
if string.sub(key,1,#cat+1)==cat.."#"then J.held[key]=nil end
end
return true
end
function J.read_blob(cat,place)if not J.ready(false)then return nil end
local rows=G.rows(cat)
local r=rows~=nil and rows[place]or nil
if r==nil then return nil end
local e=J.kept[cat]~=nil and J.kept[cat][r.who]or nil
if e==nil or e.v~=r.v then return nil end
local dO=X(false)if dO==nil then return nil end
local list=ai(dO,e.bucket)for _,kept in ipairs(list or{})do
if kept.cat==cat and kept.who==r.who then
if J.sum(kept.blob)~=kept.sum then return nil end
return kept.blob,r.who,kept.char
end
end
return nil
end
function J.has(cat,who,v)
local e=J.kept[cat]~=nil and J.kept[cat][who]or nil
return e~=nil and e.v==v
end
function J.clear(cat)if not OF.util.is_host()or not J.ready(true)then return 0 end
local cj=ah(function(c)return cat==nil or c==cat end)if cat==nil then
local dP=X(false)for b in pairs(J.state.broken)do
if dP~=nil and N(function()return dP:delete_file(aa(b))end)then
J.state.dirty=true
end
end
J.state.broken={}end
for key in pairs(J.held)do
if cat==nil or string.sub(key,1,#cat+1)==cat.."#"then J.held[key]=nil end
end
if cj>0 or cat==nil then
G.log("Ghosts cleared by the host: @",tostring(cat or"all"))end
J.flush()return cj
end
function J.flush()
local dp=J.state
if not OF.util.is_host()or not dp.read or dp.readonly or not dp.dirty then return false end
if X(false)==nil then return false end
OF.fsb.mark("records")return true
end
local function ae()
local S=OF.speedrun
return S~=nil and S.state~=nil and S.state()==S.ACTIVE
end
hook_event(HOOK_ON_EXIT,function()J.flush()end)hook_event(HOOK_ON_LEVEL_INIT,function()if not ae()then J.flush()end
end)
local a4="<i4i4i4I4I1"
local ag=60
function J.watch()if not OF.util.is_host()or not ae()then return end
local S=OF.speedrun
local k=math.floor((tonumber(S.timer)or 0)/J.WATCH_EVERY)if J.watchRace~=S.raceAt then
J.seen,J.watchRace,J.watchK={},S.raceAt,-1
end
if k<=(J.watchK or-1)then return end
J.watchK=k
J.watch_into(J.seen,k)end
function J.watch_into(ck,k)
local me=gNetworkPlayers[0]
local cI=me~=nil and((me.currLevelNum or 0)*16+(me.currAreaIndex or 0))or-1
for i=0,(MAX_PLAYERS or 16)-1 do
local np=gNetworkPlayers[i]
local m=gMarioStates[i]if np~=nil and np.connected and m~=nil and m.pos~=nil then
local g=np.globalIndex
local note=ck[g]if note==nil then
note={from=k,n=0,chunks={},open={}}ck[g]=note
end
local cR=(np.currLevelNum or 0)*16+(np.currAreaIndex or 0)
local b2=(i==0 or cR==cI)and 1 or 0
local ok,bytes=pcall(string.pack,a4,math.floor(m.pos.x),math.floor(m.pos.y),math.floor(m.pos.z),cR%0x100000000,b2)if ok then
while note.from+note.n<k do
note.open[#note.open+1]=string.pack(a4,0,0,0,0,2)note.n=note.n+1
end
note.open[#note.open+1]=bytes
note.n=note.n+1
if#note.open>=ag then
note.chunks[#note.chunks+1]=table.concat(note.open)note.open={}end
end
end
end
end
function J.note(g,k,dq)
local note=(dq or J.seen)[g]if note==nil then return nil end
local i=k-note.from
if i<0 or i>=note.n then return nil end
local size=string.packsize(a4)
local bW=note.chunks[i//ag+1]if bW~=nil then return string.unpack(a4,bW,(i%ag)*size+1)end
local open=note.open[i%ag+1]if open==nil then return nil end
return string.unpack(a4,open)end
function J.judge(a5,bP,v,g,bn)
local S=OF.speedrun
if a5==nil then return false,"unreadable"end
if math.abs(a5.n*bP.every-v)>J.TIME_SLACK+bP.every then return false,"length"end
local bo,px,py,dQ,dR=0,nil,nil,nil,nil
for i=0,a5.n-1 do
local x,y,z,_,_,_,_,_,l=S.ghost_point(a5,i)if px~=nil and l==dR then
local dx,dy,dz=x-px,y-py,z-dQ
if dx*dx+dy*dy+dz*dz>J.JUMP*J.JUMP then bo=bo+1 end
end
px,py,dQ,dR=x,y,z,l
end
if bo>1+a5.n//J.KEY_EVERY then return false,"leaps"end
if g==nil then return true end
bn=bn or J.seen
local note=bn[g]if note==nil or note.n<=0 then return false,"the host never saw this run"end
local aJ,a6,aQ=0,0,{}for k=note.from,note.from+note.n-1 do
local hx,hy,hz,hl,cS=J.note(g,k,bn)
local at=k*J.WATCH_EVERY//bP.every
if hx~=nil and cS~=2 and at<a5.n then
local x,y,z,_,_,_,_,_,l=S.ghost_point(a5,at)aJ=aJ+1
if l%J.LOC_ROOM==hl%J.LOC_ROOM then
a6=a6+1
if cS==1 then
local dx,dy,dz=x-hx,y-hy,z-hz
aQ[#aQ+1]=math.sqrt(dx*dx+dy*dy+dz*dz)end
end
end
end
if aJ==0 then return false,"the host never saw this run"end
if a6<aJ*J.WATCH_AGREE then return false,"route"end
if#aQ>=J.WATCH_LEAST then
table.sort(aQ)if aQ[(#aQ+1)//2]>J.WATCH_NEAR then return false,"position"end
end
return true
end
local b3="<I1I1I2I2I2I1"
local bz="<I1I1I2I2I2I1I4I1s1"
local b4="<I1I2I2I2I1"
local bA="<I1I2I2I2I1I4I1s1"
local function aK()return OF.traffic~=nil and OF.traffic.KIND_GHOST or nil
end
local function cl(cm,cn)
local tag=OF.util.asks(OF.traffic,"tag")and OF.traffic.tag(cn,cm)or nil
if tag==nil then return nil end
return cm..string.pack("<I4",tag)end
local function aC(co,cp,dr)
local parts=math.max(1,(#co+J.PART-1)//J.PART)if parts>65535 then return nil end
local out={}for part=0,parts-1 do
local bytes=cl(dr(part,parts)..string.sub(co,part*J.PART+1,(part+1)*J.PART),cp)if bytes==nil then return nil end
out[#out+1]=bytes
end
return out
end
J.parts_of=aC
local function aB(bp,list)for _,bytes in ipairs(list)do J.queue[#J.queue+1]={li=bp,bytes=bytes}end
end
function J.send_some()
local first=J.queue[1]if first==nil then return end
J.sendTick=(J.sendTick or 0)+1
if J.sendTick<J.SEND_EVERY then return end
J.sendTick=0
table.remove(J.queue,1)if OF.traffic~=nil then OF.traffic.put_bytes(first.li,first.bytes,true,"ghost")end
end
function J.ask_placed(dt,cq)if not OF.util.is_host()or not J.ready(true)then return 0 end
local asked=0
for _,p in ipairs(cq or{})do
local e=p.entry
local g=(not e.departed)and e.globalIndex or nil
if J.ask_one("r."..dt,p.who,math.floor(e.time or 0),g,p.char)then asked=asked+1 end
end
return asked
end
function J.ask_one(cat,who,v,al,cr,du)if not OF.util.is_host()or not J.ready(true)then return false end
local dv=al~=nil and OF.util.local_from_global(al)or nil
if dv==0 then
J.take_own(cat,who,v,cr)return false
end
if dv==nil or who==nil or J.has(cat,who,v)then return false end
J.nextAsk=J.nextAsk%65535+1
J.pending[J.nextAsk]={cat=cat,who=who,v=v,g=al,char=cr,at=aY(),parts={},got=0,seen=du}
OF.util.send_to_player(dv,{ofp=J.PACKET_WANT,c=cat,t=v,q=J.nextAsk})return true
end
function J.last_run_for(cat)cat=tostring(cat or"")if string.sub(cat,1,2)=="r."then
local run=OF.util.asks(OF.speedrun,"ghost_last_run")and OF.speedrun.ghost_last_run()or nil
if run==nil or"r."..run.slot~=cat then return nil end
return run
end
if string.sub(cat,1,2)=="m."then
local dZ=OF.ghostlook~=nil and OF.ghostlook.race or nil
return dZ~=nil and dZ.last_run~=nil and dZ.last_run(cat)or nil
end
return nil
end
function J.take_own(cat,who,v,cs)
local run=J.last_run_for(cat)if run==nil or math.abs(run.time-v)>J.TIME_SLACK then return false end
local ct=J.encode(run.rec,run.time,cs)
local dS,dw=J.decode(ct)if not J.judge(dS,dw,v,nil)then return false end
local ok=J.put(cat,who,v,cs,ct)if ok and not ae()then J.flush()end
return ok
end
function J.on_want(data)if OF.util.is_host()then return false end
local run=J.last_run_for(data.c)
local t,q=tonumber(data.t),tonumber(data.q)if run==nil or t==nil or q==nil then return false end
if math.abs(run.time-t)>J.TIME_SLACK then return false end
local kind,bB=aK(),OF.util.asks(OF.pass,"settled")and OF.pass.settled()and OF.pass.mine()or nil
local a7=OF.util.local_from_global(0)if kind==nil or bB==nil or a7==nil or a7<=0 then return false end
local cu=J.encode(run.rec,run.time,G.char_of(0))if cu==nil then return false end
local me=network_global_index_from_local(0)
local list=aC(cu,bB,function(part,parts)return string.pack(b3,kind,J.OP_UP,q,part,parts,me)end)if list==nil then return false end
aB(a7,list)return true
end
function J.want(cat,place)
local key=cat.."#"..tostring(place)
local aR=J.held[key]if aR~=nil then
if aR.none then return nil end
return aR
end
local now=aY()if J.asked[key]~=nil and now-J.asked[key]<J.ASK_EVERY then return nil end
J.asked[key]=now
if OF.util.is_host()then
local cv,who,dA=J.read_blob(cat,place)if cv==nil then
J.held[key]={none=true}return nil
end
local cT,dB=J.decode(cv)if cT==nil then return nil end
aR={rec=cT,v=dB.frames,char=dA,yours=who==OF.util.player_id(0)}J.held[key]=aR
return aR
end
OF.util.send_to_host({ofp=J.PACKET_GET,c=cat,r=place})return nil
end
function J.forget_held()J.held,J.asked,J.incoming={},{},{}end
function J.on_get(data,aL)if not OF.util.is_host()then return false end
local cat,place=G.squash(data.c or""),math.floor(tonumber(data.r)or 0)
local cw=string.sub(cat,1,2)=="r."or string.match(cat,"^m%.[%w_]+%.ghost%.")~=nil
if aL==nil or not cw or place<1 or place>G.TOP then return false end
local cx,who,d_=J.read_blob(cat,place)
local kind=aK()
local dT=gNetworkPlayers[aL]
local bC=dT~=nil and OF.util.asks(OF.pass,"of")and OF.pass.of(dT.globalIndex)or nil
if cx==nil or kind==nil or bC==nil then
OF.util.send_to_player(aL,{ofp=J.PACKET_NONE,c=cat,r=place})return false
end
local rows=G.rows(cat)
local v=rows[place].v
local cJ=who==OF.util.player_id(aL)and 1 or 0
J.nextAsk=J.nextAsk%65535+1
local q=J.nextAsk
local list=aC(cx,bC,function(part,parts)return string.pack(bz,kind,J.OP_DOWN,q,part,parts,place,v,cJ,cat)end)if list==nil then return false end
aB(aL,list)return true
end
function J.on_bytes(bytes,at)
local op=string.unpack("<I1",bytes,at)if op==J.OP_UP then
if not OF.util.is_host()then error("not the host")end
local _,q,part,parts,g,from=string.unpack(b4,bytes,at)
local ay=J.pending[q]if ay==nil or ay.g~=g then error("not asked")end
local bD=OF.util.asks(OF.pass,"of")and OF.pass.of(g)or nil
if bD==nil then error("no pass")end
local cy=string.sub(bytes,1,#bytes-4)if OF.traffic.tag(bD,cy)~=string.unpack("<I4",bytes,#bytes-3)then error("bad tag")end
if parts~=(ay.parts.total or parts)or part>=parts then error("parts")end
ay.parts.total=parts
if ay.parts[part]==nil then
ay.parts[part]=string.sub(cy,from)ay.got=ay.got+1
end
if ay.got<parts then return true end
J.pending[q]=nil
local pieces={}for i=0,parts-1 do pieces[#pieces+1]=ay.parts[i]end
return J.accept(ay,table.concat(pieces))elseif op==J.OP_DOWN then
if OF.util.is_host()then error("the host")end
local _,q,part,parts,place,v,cK,cat,from=string.unpack(bA,bytes,at)
local bE=OF.util.asks(OF.pass,"settled")and OF.pass.settled()and OF.pass.mine()or nil
if bE==nil then error("no pass")end
local cz=string.sub(bytes,1,#bytes-4)if OF.traffic.tag(bE,cz)~=string.unpack("<I4",bytes,#bytes-3)then error("bad tag")end
local key=cat.."#"..tostring(place)
local got=J.incoming[q]if got==nil then
got={key=key,total=parts,n=0,pieces={},v=v,yours=cK==1}J.incoming[q]=got
end
if got.key~=key or got.total~=parts or part>=parts then error("parts")end
if got.pieces[part]==nil then
got.pieces[part]=string.sub(cz,from)got.n=got.n+1
end
if got.n<parts then return true end
J.incoming[q]=nil
local pieces={}for i=0,parts-1 do pieces[#pieces+1]=got.pieces[i]end
local cU,dC=J.decode(table.concat(pieces))if cU==nil then error("unreadable")end
J.held[key]={rec=cU,v=got.v,char=dC.char,yours=got.yours}return true
end
error("op")end
function J.accept(aW,cA)
local dU,cB=J.decode(cA)
local ok,why=J.judge(dU,cB,aW.v,aW.g,aW.seen)if not ok then
G.log("A record ghost was refused: @ (@)",aW.cat,tostring(why))return false
end
ok,why=J.put(aW.cat,aW.who,aW.v,aW.char or cB.char,cA)if not ok then return false end
if not ae()then J.flush()end
return true
end
function J.on_none(data)if OF.util.is_host()then return false end
local key=G.squash(data.c or"").."#"..tostring(math.floor(tonumber(data.r)or 0))J.held[key]={none=true}return true
end
function J.update()J.send_some()J.watch()if OF.util.is_host()then
local now=aY()for q,dV in pairs(J.pending)do
if now-dV.at>J.WAIT_MOST then J.pending[q]=nil end
end
end
end
hook_event(HOOK_UPDATE,function()J.update()end)hook_event(HOOK_ON_MODS_LOADED,function()if OF.traffic~=nil and OF.traffic.KIND_GHOST~=nil then
OF.traffic.on_kind(OF.traffic.KIND_GHOST,J.on_bytes)end
end)
function J.pick()if J.picked==nil then
local v=tonumber(OF.util.stored(G.GHOST_PICK_STORE,"1"))or 1
if v<0 or v>G.TOP then v=1 end
J.picked=math.floor(v)end
return J.picked
end
function J.set_pick(place)place=math.floor(tonumber(place)or 0)%(G.TOP+1)J.picked=place
OF.util.store(G.GHOST_PICK_STORE,tostring(place))if place==0 then return true,"No record ghost"end
return true,OF.lang.fill("The #@ record ghost races with you",place)end
local function aX(panel,cat,place,r,cC,label)
local text=string.format("%.0f. %s",place,r.name)if label~=nil then text=OF.lang.fill("@: @",label,r.name)end
if r.char~=nil and G.CHARS[r.char]~=nil then
text=text.." ("..G.CHARS[r.char]..")"end
local ap=G.value_text(cat,r.v,cC)if tonumber(r.n)~=nil and r.n>0 then ap=ap.."   "..OF.lang.fill("@ player(s)",r.n)end
local cV=G.day_text(r.day)if cV~=""then ap=ap.."   "..cV end
if G.row_has_ghost(cat,r)then ap=ap.."   "..OF.lang.t("ghost")end
local built
if OF.util.is_host()and r.who~=nil and not G.state.readonly then
built=panel.with_help(panel.confirm_row("recstrike"..cat..tostring(r.who),text,255,255,255,
function()G.strike(cat,r.who)end),"host: press twice to take this entry out of the record book")if built~=nil and built.confirming==nil then built.tone=false end
else
built=panel.label_row(text)end
return panel.with_right(built,ap)end
G.WHO_HELP="kept on the host's computer; one place per person - CoopNet knows a person by account, a direct connection only by name"G.ONE_LINE_MOST=12
function G.page_rows(panel,rows,aM,heading,most,bq,skip,cL)G.want(aM)
local aq={}for _,cat in ipairs(G.under(aM))do
if skip==nil or string.sub(cat,1,#skip)~=skip then aq[#aq+1]=cat end
end
if cL and#aq==0 then return 0 end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t(heading)),G.WHO_HELP))if not G.local_book()and G.asked[aM]~=nil and#aq==0 then
table.insert(rows,panel.label_row(OF.lang.t("No lobby records yet - or the host has not answered.")))return 0
end
if#aq==0 then
table.insert(rows,panel.label_row(OF.lang.t("No lobby records yet.")))end
local drawn=0
for _,cat in ipairs(aq)do
local list,label,bF=G.rows(cat)if list~=nil and#list>0 then
if most>1 then
table.insert(rows,panel.sub_header_row~=nil and panel.sub_header_row(label or cat)or panel.label_row(label or cat))for place=1,math.min(most,G.TOP,#list)do
table.insert(rows,aX(panel,cat,place,list[place],bF))end
else
drawn=drawn+1
if drawn<=G.ONE_LINE_MOST then
table.insert(rows,aX(panel,cat,1,list[1],bF,label))end
end
end
end
if drawn>G.ONE_LINE_MOST then
table.insert(rows,panel.label_row(OF.lang.fill("And @ more.",drawn-G.ONE_LINE_MOST)))end
if OF.util.is_host()and#aq>0 and not G.state.readonly then
table.insert(rows,panel.with_help(panel.confirm_row("recclear"..aM,
OF.lang.t(bq),255,140,90,function()for _,cat in ipairs(aq)do G.clear(cat)end
end),"host only: empties these records on your computer - there is no undo"))end
if OF.util.is_host()and G.state.readonly then
table.insert(rows,panel.label_row(OF.lang.fill("Records are read-only: @",tostring(G.state.why or"?"))))end
return#aq
end
function G.doubt_rows(panel,rows)if not OF.util.is_host()or#G.doubts==0 then return 0 end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Doubted times")),"host only: times the host could not believe stay out of the records until you lift the doubt"))for i=#G.doubts,1,-1 do
local d=G.doubts[i]
local text=OF.lang.fill("@ @",d.name,OF.speedrun.format_time(d.time)).." - "..OF.lang.t(d.label)table.insert(rows,panel.with_help(panel.with_right(panel.confirm_row("reclift"..i..d.name,
OF.lang.fill("Lift: @",text),255,215,0,function()G.lift(i)end),
OF.lang.t(G.DOUBT_WORDS[d.why]or d.why)),"press twice: the time counts after all and goes into the records"))table.insert(rows,panel.with_help(panel.confirm_row("recdrop"..i..d.name,
OF.lang.fill("Strike: @",text),255,140,90,function()G.forget_doubt(i)end),"press twice: the time never counts"))end
return#G.doubts
end
function G.row_has_ghost(cat,r)if r==nil then return false end
if G.local_book()then
return G.ghost.state.read and G.ghost.has(cat,r.who,r.v)end
return r.ghost==true
end
local function aj(bytes)if bytes>=1024*1024 then return string.format("%.1f MB",bytes/(1024*1024))end
return string.format("%.0f KB",math.ceil(bytes/1024))end
G.size_text=aj
G.GHOST_ROWS_MOST=12
function G.ghost_rows(panel,rows)
local cW=G.ghost
if not OF.util.is_host()or not cW.ready(false)then return 0 end
local bytes,count=cW.usage()table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("Record ghosts")),"host only: the top five's ghosts, kept on your computer - full, the oldest #5s go first, a #1 never"))table.insert(rows,panel.with_right(panel.label_row(OF.lang.fill("Storage: @ of @",aj(bytes),aj(cW.BUDGET))),OF.lang.fill("@ ghosts",count)))if cW.state.readonly or G.state.readonly then
table.insert(rows,panel.label_row(OF.lang.t("Ghosts are read-only: the save could not be read")))return count
end
local a8={}for cat,per in pairs(cW.kept)do
local n,size=0,0
for _,e in pairs(per)do n,size=n+1,size+(e.size or 0)end
a8[#a8+1]={cat=cat,n=n,size=size}end
table.sort(a8,function(x,y)if x.size~=y.size then return x.size>y.size end
return x.cat<y.cat
end)for i,c in ipairs(a8)do
if i>G.GHOST_ROWS_MOST then
table.insert(rows,panel.label_row(OF.lang.fill("And @ more.",#a8-G.GHOST_ROWS_MOST)))break
end
local _,label=G.rows(c.cat)table.insert(rows,panel.with_help(panel.with_right(panel.confirm_row("rgclear"..c.cat,
OF.lang.fill("Clear ghosts: @",label or c.cat),255,140,90,function()cW.clear(c.cat)end),
OF.lang.fill("@, @",c.n,aj(c.size))),"host only: press twice - this category's ghosts go, its records stay"))end
if count>0 or next(cW.state.broken)~=nil then
table.insert(rows,panel.with_help(panel.confirm_row("rgclearall",
OF.lang.t("Clear all ghosts"),255,140,90,function()cW.clear(nil)end),"host only: press twice - every ghost goes, every record stays; there is no undo"))end
return count
end
function G.mode_rows(panel,rows,bd)if bd==nil then return 0 end
return G.page_rows(panel,rows,"m."..G.squash(bd)..".","Lobby records",G.TOP,"Clear this mode's records",nil,true)end
G.BOARD_SIGN=0x6F
G.BOARD_REACH=450
G.BOARD_KINDS={{name="the speedrun records",prefix="r.s"},{name="the level race records",prefix="r."},{name="the game mode records",prefix="m."},}G.boards={}G.boardScan=0
function G.board_kind(o)if o==nil or o.oBehParams==nil then return nil end
local params=math.floor(o.oBehParams)if(params>>24)&0xFF~=G.BOARD_SIGN then return nil end
local kind=(params>>16)&0xFF
if G.BOARD_KINDS[kind]==nil then return nil end
return kind
end
function G.board_here()G.boardScan=G.boardScan-1
if G.boardScan<=0 then
G.boardScan=30
local found={}
local first=rawget(_G,"obj_get_first_with_behavior_id")
local bG=rawget(_G,"obj_get_next_with_same_behavior_id")if first~=nil and bG~=nil and id_bhvStaticObject~=nil then
local o=first(id_bhvStaticObject)while o~=nil do
if G.board_kind(o)~=nil then found[#found+1]=o end
o=bG(o)end
end
G.boards=found
end
local m=gMarioStates~=nil and gMarioStates[0]or nil
if m==nil or m.pos==nil then return nil end
local cD=G.BOARD_REACH*G.BOARD_REACH
for _,o in ipairs(G.boards)do
if OF.util.alive(o)and o.activeFlags~=0 then
local dx,dy,dz=m.pos.x-o.oPosX,m.pos.y-o.oPosY,m.pos.z-o.oPosZ
if dx*dx+dz*dz<=cD and math.abs(dy)<400 then return o,G.board_kind(o)end
end
end
return nil
end
function G.board_lines(bH,most)
local out={}for _,cat in ipairs(G.under(bH))do
if bH~="r."or string.sub(cat,1,3)~="r.s"then
local list,label,cE=G.rows(cat)if list~=nil and list[1]~=nil then
out[#out+1]={left=(label or cat)..": "..list[1].name,right=G.value_text(cat,list[1].v,cE)}if#out>=most then break end
end
end
end
return out
end
G.BOARD_LINES=10
G.boardFade=0
function G.draw_board()
local ak=OF.hud
if ak==nil or type(ak.plate)~="function"then return false end
if OF.util.asks(OF.hud,"in_round")and ak.in_round()then G.boardFade=0;return false end
if OF.panel~=nil and OF.panel.open==true then return false end
local o,kind=G.board_here()
local target=o~=nil and 1 or 0
G.boardFade=G.boardFade+(target-G.boardFade)*0.2
if G.boardFade<0.03 then G.boardKind=nil;return false end
if kind~=nil then G.boardKind=kind end
local spec=G.BOARD_KINDS[G.boardKind or 1]G.want(spec.prefix)
local lines=G.board_lines(spec.prefix,G.BOARD_LINES)if type(djui_hud_set_resolution)=="function"then djui_hud_set_resolution(RESOLUTION_DJUI)end
local sw=djui_hud_get_screen_width and djui_hud_get_screen_width()or 1280
local sh=djui_hud_get_screen_height and djui_hud_get_screen_height()or 720
local _,_,aN=ak.cap("body",1,"Ag")
local _,_,a_=ak.cap("heading",1,"Ag")
local pad,bX=14,6
local w=math.min(560,sw-32)
local h=pad+a_+bX*2+math.max(1,#lines)*(aN+bX)+pad
local x=math.floor((sw-w)/2)
local y=math.floor(sh*0.16)
local k=G.boardFade
ak.plate(x,y,w,h,{alpha=k,strip="accent"})ak.text_mid(OF.lang.t("Hall of Fame"),x+pad+6,y+pad+a_/2,"heading","accent",255*k,"left")ak.text_mid(ak.fit(OF.lang.t(spec.name),"body",w/2),x+w-pad,y+pad+a_/2,"body","ink2",220*k,"right")
local ry=y+pad+a_+bX*2
if#lines==0 then
ak.text_mid(OF.lang.t("No lobby records yet."),x+pad+6,ry+aN/2,"body","ink2",220*k,"left")end
for _,line in ipairs(lines)do
local rw=ak.ink_width(line.right,"body")ak.text_mid(ak.fit(line.left,"body",w-pad*2-rw-24),x+pad+6,ry+aN/2,"body","ink",240*k,"left")ak.text_mid(line.right,x+w-pad,ry+aN/2,"body","accent",240*k,"right")ry=ry+aN+bX
end
return true
end
function G.add_to_spawner()
local spawner=OF.spawner
if spawner==nil or type(spawner.LIST)~="table"or G.boardEntry~=nil then return false end
local model=E_MODEL_WOODEN_SIGNPOST
if id_bhvStaticObject==nil or model==nil then return false end
local variants={}for i,k in ipairs(G.BOARD_KINDS)do
variants[#variants+1]={name=k.name,value=i,first=G.BOARD_SIGN,model=model}end
G.boardEntry={key="halloffame",name="Hall of Fame board",bhv=id_bhvStaticObject,model=model,variants=variants}table.insert(spawner.LIST,G.boardEntry)return true
end
hook_event(HOOK_ON_MODS_LOADED,function()G.add_to_spawner()end)
