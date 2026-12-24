OF=OF or{}
OF.sign=OF.sign or{}
local G=OF.sign
local bb="ofSign"
local a1="|"
local aI=40
local ROWS=3
local aA=50
local aB=12
local dc=14
G.TITLE_MULT=0.9
G.LINE_MULT=1.15
local aJ=50
local aK=250
local X=100
local N={on=false,title="",rows={"","","",""},x=aA,y=aB,size=X,}
local function ag(value)value=math.floor(tonumber(value)or X)if value<aJ then return aJ end
if value>aK then return aK end
return value
end
G.SIZE_MIN=aJ
G.SIZE_MAX=aK
G.DEFAULT_SIZE=X
local J="sign_"
local function bD()
OF.util.store_bool(J.."on",N.on)
OF.util.store(J.."title",N.title)for i=1,ROWS do
OF.util.store(J.."row"..i,N.rows[i])end
OF.util.store_integer(J.."x",N.x)
OF.util.store_integer(J.."y",N.y)
OF.util.store_integer(J.."size",N.size)end
N.on=OF.store.load_bool(J.."on",false)N.title=OF.store.load(J.."title","")for i=1,ROWS do
N.rows[i]=OF.store.load(J.."row"..i,"")end
N.x=OF.store.load_integer(J.."x",aA)N.y=OF.store.load_integer(J.."y",aB)N.size=ag(OF.store.load_integer(J.."size",X))
local bz="%"..a1
local bA="([^%"..a1.."]*)%"..a1
local P=string.char(92)
local ce=P.."#(%x%x%x%x%x%x)"..P
local aU,aL=string.char(1),string.char(2)
function G.keep_colours(text)text=tostring(text or"")
local codes={}text=string.gsub(text,"["..aU..aL.."]","")text=string.gsub(text,P.."#(%x)(%x)(%x)"..P,function(a,b,c)return P.."#"..a..a..b..b..c..c..P
end)text=string.gsub(text,ce,function(dd)codes[#codes+1]=dd
return aU..string.char(64+#codes)..aL
end)text=string.gsub(text,P.."#%x*","")text=string.gsub(text,P,"")text=string.gsub(text,aU.."(.)"..aL,function(c2)
local c1=codes[string.byte(c2)-64]return c1~=nil and(P.."#"..c1..P)or""end)return text
end
local function clean(text)text=tostring(text or"")text=string.gsub(text,bz,"/")text=G.keep_colours(text)if#text>aI then
text=string.sub(text,1,aI)text=string.gsub(text,P.."#%x*$","")text=string.gsub(text,P.."$","")end
return text
end
local function R(value)value=math.floor(tonumber(value)or 0)if value<0 then return 0 end
if value>100 then return 100 end
return value
end
function G.pack(a2)
local parts={a2.on and"1"or"0",clean(a2.title)}for i=1,ROWS do table.insert(parts,clean(a2.rows[i]))end
table.insert(parts,tostring(R(a2.x)))table.insert(parts,tostring(R(a2.y)))table.insert(parts,tostring(ag(a2.size)))return table.concat(parts,a1)end
function G.parse(bE)
local ax={on=false,title="",rows={},x=aA,y=aB,size=X}for i=1,ROWS do ax.rows[i]=""end
if type(bE)~="string"or bE==""then return ax end
local parts={}for piece in string.gmatch(bE..a1,bA)do
table.insert(parts,piece)end
ax.on=parts[1]=="1"ax.title=clean(parts[2]or"")for i=1,ROWS do ax.rows[i]=clean(parts[2+i]or"")end
ax.x=R(parts[3+ROWS]or aA)ax.y=R(parts[4+ROWS]or aB)ax.size=ag(parts[5+ROWS]or X)return ax
end
function G.showing()
local cf=gGlobalSyncTable
if cf==nil then return G.parse(nil)end
local bg=G.parse(cf[bb])if OF.util.asks(OF.welcome,"fill_names")then
bg.title=OF.welcome.fill_names(bg.title,0)for i=1,ROWS do bg.rows[i]=OF.welcome.fill_names(bg.rows[i],0)end
end
return bg
end
function G.on()
local cg=gGlobalSyncTable
if cg==nil then return false end
local bh=cg[bb]if type(bh)~="string"or string.byte(bh,1)~=49 then
return false
end
return#bh==1 or string.sub(bh,2,2)==a1
end
function G.lines()
local ct=G.showing()
local out={}for i=1,ROWS do
if ct.rows[i]~=""then table.insert(out,ct.rows[i])end
end
return out
end
function G.has_content()
local cu=G.showing()if cu.title~=""then return true end
for i=1,ROWS do
if cu.rows[i]~=""then return true end
end
return false
end
function G.publish()if not OF.util.is_host()then return false,"Only the host puts up a sign."end
OF.util.publish(bb,G.pack(N))return true
end
function G.apply(change)
local cB,why=OF.util.allowed("message")if not cB then
return false,why or"Somebody of a higher rank puts the sign up."end
if change~=nil then change(N)end
N.x=R(N.x)N.y=R(N.y)bD()return G.publish()end
function G.set_showing(value)return G.apply(function(cP)cP.on=value and true or false end)end
function G.set_title(text)return G.apply(function(cQ)cQ.title=clean(text)end)end
function G.set_row(index,text)index=math.floor(tonumber(index)or 0)if index<1 or index>ROWS then
return false,"The sign has three lines, numbered one to three."end
return G.apply(function(cR)cR.rows[index]=clean(text)end)end
function G.set_spot(x,y)return G.apply(function(cv)if x~=nil then cv.x=R(x)end
if y~=nil then cv.y=R(y)end
end)end
function G.set_size(value)return G.apply(function(cS)cS.size=ag(value)end)end
function G.size()if not G.on()or not G.has_content()then return nil end
local width,height,lines=G.measure()return width,height,#lines
end
local function bB(want,ch,height)if ch<=0 or height<=0 then return want end
local bq=djui_hud_get_screen_width()
local br=djui_hud_get_screen_height()if type(bq)~="number"or type(br)~="number"then return want end
if bq<=0 or br<=0 then return want end
local cT=(bq-8)/ch
local cw=(br-8)/height
local room=cT
if cw<room then room=cw end
if room>=1 then return want end
return want*room
end
function G.measure()
local bC=G.showing()
local bF=ag(bC.size)/100
local bG,height,lines=G.lay_out(bC,bF)
local ci=bB(bF,bG,height)if ci<bF then
bG,height,lines=G.lay_out(bC,ci)end
return bG,height,lines,bC
end
function G.lay_out(aC,aV)
local H=OF.hud
local pad=dc*aV
local bH=8*aV
local bX=6*aV
local aW,height=0,pad
local lines={}if aC.title~=""then
local bZ=G.TITLE_MULT*aV
local w=H.measure(aC.title,"title",bZ)
local top,_,cJ=H.cap("title",bZ,aC.title)if w>aW then aW=w end
table.insert(lines,{text=aC.title,token="title",mult=bZ,scale=H.TYPE.title.scale*bZ,top=top,height=cJ,gap=bH,title=true})height=height+cJ+bH
end
for i=1,ROWS do
if aC.rows[i]~=""then
local b_=G.LINE_MULT*aV
local w=H.measure(aC.rows[i],"body",b_)
local top,_,cK=H.cap("body",b_,aC.rows[i])if w>aW then aW=w end
table.insert(lines,{text=aC.rows[i],token="body",mult=b_,scale=H.TYPE.body.scale*b_,top=top,height=cK,gap=bX})height=height+cK+bX
end
end
local cL=lines[#lines]
local c3=cL~=nil and cL.gap or 0
lines.pad=pad
return aW+pad*2,height+pad-c3,lines,pad
end
function G.place(x,y,width,height,db,cC)
local modes=OF.gamemodes
if not(OF.util.asks(modes,"is_open")and modes.is_open())then return x,y end
if not OF.util.asks(OF.hud,"round_zones")then return x,y end
for _,z in ipairs(OF.hud.round_zones())do
if x<z.x+z.w and x+width>z.x and y<z.y+z.h and y+height>z.y then
local co=(z.y+z.h+4)-y
local up=(y+height)-(z.y-4)
local cD=y+co+height<=cC-4
local cx=y-up>=4
if cD and(co<=up or not cx)then
y=y+co
elseif cx then
y=y-up
end
end
end
return x,y
end
local function cM()if not G.on()or not G.has_content()then return end
if not OF.groups.free_here()then
return
end
if OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)G.drawnAt=G.draw()return
end
function G.draw()
local H=OF.hud
local width,height,lines,cy=G.measure()
local a3=djui_hud_get_screen_width()
local a4=djui_hud_get_screen_height()
local x=(a3-width)*((cy.x or 50)/100)
local y=(a4-height)*((cy.y or 50)/100)if x<4 then x=4 end
if y<4 then y=4 end
if x+width>a3-4 then x=a3-width-4 end
if y+height>a4-4 then y=a4-height-4 end
x,y=G.place(x,y,width,height,a3,a4)
local bs=OF.util.gold()
local edge=H.accent_lift~=nil and H.accent_lift({bs.r,bs.g,bs.b})or{bs.r,bs.g,bs.b}H.plate(x,y,width,height,{alpha=1,lit=true})H.rect(x+4,y,width-4,1,H.C.ink,40)H.rect(x,y,4,height,edge,255)
local pad=lines.pad or 0
local at=y+pad
for _,line in ipairs(lines)do
H.name(line.text,x+pad,at-line.top,line.token,line.title and edge or"ink",255,"left",nil,{mult=line.mult})at=at+line.height+(line.gap or 0)end
return{x=x,y=y,w=width,h=height}end
hook_event(HOOK_ON_HUD_RENDER,cM,{group="FREE"})
local function aT(m)if m==nil or m.playerIndex~=0 then return end
if not OF.util.is_host()then return end
if not N.on then return end
G.publish()end
hook_event(HOOK_ON_PLAYER_CONNECTED,aT)
OF.util=OF.util or{}
OF.util.missing=OF.util.missing or{}
local cj=" (host only)"
local aR={}
local function b0()if not OF.util.asks(OF.perms,"can")then return true end
return OF.perms.can("message")and true or false
end
local function bI()if not OF.util.asks(OF.perms,"required")or not OF.util.asks(OF.perms,"tier_name")then
return" (a higher rank)"end
local name=OF.perms.tier_name(OF.perms.required("message"))if type(name)~="string"or name==""then return" (a higher rank)"end
return" ("..name.."+)"end
local function aD(name,...)
local fn=_G[name]if type(fn)~="function"then
OF.util.missing[name]=true
return nil
end
local ok,index=pcall(fn,...)if ok and type(index)=="number"then return index end
return nil
end
local function aX(write,name,...)
local index=aD(name,...)if index~=nil then
table.insert(aR,{index=index,name=(select(1,...)),write=write})end
end
local function ay(name,...)aX(false,name,...)end
local function az(name,...)aX(true,name,...)end
local function a5(name,...)aD(name,...)end
local a6=nil
local aY=nil
function G.name_the_widgets()
local host=OF.util.is_host()
local written=b0()and""or bI()if a6==host and aY==written then return false end
local rename=_G["update_mod_menu_element_name"]if type(rename)~="function"then return false end
a6,aY=host,written
for _,entry in ipairs(aR)do
local ck=entry.write and written or(host and""or cj)if#entry.name+#ck<64 then
pcall(rename,entry.index,entry.name..ck)end
end
return true
end
local T=3
local ap=24
local bR="abcdefghijklmnopqrstuvwxyz".."ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ',.-&!?~"
local ah="signsay_"
local written={on=false,lines={}}
local function aS(text)text=tostring(text or"")if OF.util~=nil and type(OF.util.plain)=="function"then
text=OF.util.plain(text)end
local out={}for index=1,#text do
local de=string.sub(text,index,index)if string.find(bR,de,1,true)~=nil then
table.insert(out,de)end
end
return(string.match(table.concat(out),"^%s*(.-)%s*$"))end
local function a7(text)return string.sub(aS(text),1,ap)end
for i=1,T do
written.lines[i]=a7(OF.store.load(ah..i,""))end
written.on=OF.store.load_bool(ah.."on",false)
local function aa()
OF.util.store_bool(ah.."on",written.on)for i=1,T do
OF.util.store(ah..i,written.lines[i]or"")end
end
G.WRITE_LINES=T
G.WRITE_MAX=ap
function G.written_lines()
local out={}for i=1,T do
local line=written.lines[i]if line~=nil and line~=""then table.insert(out,line)end
end
return out
end
function G.written_says()
local lines=G.written_lines()if#lines==0 then return nil end
return table.concat(lines,"\n")end
function G.written_row()return table.concat(G.written_lines()," / ")end
local aq
function G.written_on()return written.on==true and aq()==true
end
aq=function()
local cE,why=OF.util.allowed("message")if not cE then
return false,why or"Somebody of a higher rank writes the boards."end
return true
end
function G.set_written_line(index,text)index=math.floor(tonumber(index)or 0)if index<1 or index>T then
return false,"A signpost has three lines, numbered one to three."end
local cF,why=aq()if not cF then return false,why end
local line=aS(text)if#line>ap then
return false,"A signpost line is "..ap.." characters at most."end
written.lines[index]=line
aa()return true
end
function G.set_written(on)
local cG,why=aq()if not cG and on then return false,why end
written.on=on and true or false
aa()return true
end
function G.clear_written()
local cH,why=aq()if not cH then return false,why end
for i=1,T do written.lines[i]=""end
aa()return true
end
for i=1,T do
az("hook_mod_menu_inputbox","Signpost line "..i,written.lines[i],ap,function(index,value)
OF.util.report(G.set_written_line(i,value))end)end
az("hook_mod_menu_checkbox","Signposts say what you wrote",written.on,function(index,value)
OF.util.report(G.set_written(value))end)az("hook_mod_menu_button","Clear what you wrote",
function()OF.util.report(G.clear_written())end)a5("hook_mod_menu_button","Leave a signpost where I stand",
function()OF.util.report(G.ask_for_post())end)a5("hook_mod_menu_button","Take my nearest signpost down",
function()OF.util.report(G.ask_to_take_post())end)ay("hook_mod_menu_button","Clear this level's signposts",function()
local cU=gNetworkPlayers[0]if cU==nil or not cU.connected then
OF.util.report(false,"You are not standing anywhere yet.")return
end
OF.util.report(G.clear_posts(cU.currLevelNum,cU.currAreaIndex))end)ay("hook_mod_menu_checkbox","Show the sign",N.on,
function(index,value)N.on=value
bD()
OF.util.report(G.apply(nil))end)ay("hook_mod_menu_inputbox","Sign title",N.title,aI,
function(index,value)
OF.util.report(G.set_title(value))end)for i=1,ROWS do
ay("hook_mod_menu_inputbox","Line "..i,N.rows[i],aI,
function(index,value)
OF.util.report(G.set_row(i,value))end)end
ay("hook_mod_menu_slider","Sign across",N.x,0,100,
function(index,value)
OF.util.report(G.set_spot(value,nil))end)ay("hook_mod_menu_slider","Sign down",N.y,0,100,
function(index,value)
OF.util.report(G.set_spot(nil,value))end)ay("hook_mod_menu_slider","Sign size",N.size,aJ,aK,
function(index,value)
OF.util.report(G.set_size(value))end)hook_event(HOOK_UPDATE,G.name_the_widgets)
local ae={"ofSignPosts","ofSignPosts2"}
local a8="ofSignPostsOn"
local aM=192
local av={"ofSignSaid","ofSignSaid2"}
local bi=192
local ai="|"
local bd=";"G.SAID_KEYS=av
G.SAID_CHUNK=bi
G.POST_SHAPES={{say="Try ~",takes="act"},{say="~ ahead",takes="spot prize"},{say="~ above",takes="spot prize"},{say="~ below",takes="spot prize"},{say="~ behind you",takes="spot prize"},{say="Careful, ~",takes="spot mood"},{say="Nothing here but ~",takes="spot prize mood"},{say="This way to ~",takes="spot prize"},{say="Wrong way for ~",takes="prize"},{say="Needs ~",takes="act mood"},{say="Time for ~",takes="act mood"},{say="Thanks for ~",takes="mood"},}G.POST_THINGS={{say="a long jump",kind="act"},{say="a wall kick",kind="act"},{say="a ground pound",kind="act"},{say="a backflip",kind="act"},{say="a dive",kind="act"},{say="a triple jump",kind="act"},{say="a run-up",kind="act"},{say="a swim",kind="act"},{say="a climb",kind="act"},{say="a slide",kind="act"},{say="a pit",kind="spot"},{say="deep water",kind="spot"},{say="the ledge",kind="spot"},{say="the corner",kind="spot"},{say="the wall",kind="spot"},{say="quicksand",kind="spot"},{say="lava",kind="spot"},{say="the wind",kind="spot"},{say="ice",kind="spot"},{say="a shortcut",kind="spot"},{say="the way back",kind="spot"},{say="the long way",kind="spot"},{say="a dead end",kind="spot"},{say="the ceiling",kind="spot"},{say="a star",kind="prize"},{say="a red coin",kind="prize"},{say="a cap",kind="prize"},{say="a key",kind="prize"},{say="a secret",kind="prize"},{say="the coins",kind="prize"},{say="a switch",kind="prize"},{say="the door",kind="prize"},{say="the top",kind="prize"},{say="the exit",kind="prize"},{say="trouble",kind="mood"},{say="help",kind="mood"},{say="company",kind="mood"},{say="patience",kind="mood"},{say="a laugh",kind="mood"},{say="a mistake",kind="mood"},{say="luck",kind="mood"},{say="practice",kind="mood"},}
local am=#G.POST_THINGS+1
local aw=(#G.POST_SHAPES+1)*am
G.SAID_BASE=aw
local function cl(text)return(string.gsub(tostring(text or""),"\n",ai))..bd
end
local function bw(piece)
local lines={}for line in string.gmatch(tostring(piece or"")..ai,"([^%"..ai.."]*)%"..ai)do
line=a7(line)if line~=""then table.insert(lines,line)end
if#lines>=T then break end
end
if#lines==0 then return nil end
return table.concat(lines,"\n")end
function G.said()
local out={}
local text=OF.util.joined(av)if type(text)~="string"or text==""then return out end
for piece in string.gmatch(text,"([^%"..bd.."]*)%"..bd)do
table.insert(out,bw(piece)or false)end
return out
end
local function aE(shape,kind)if shape==nil or kind==nil then return false end
return string.find(" "..shape.takes.." "," "..kind.." ",1,true)~=nil
end
function G.post_choices(b1)
local out={}
local shape=G.POST_SHAPES[b1]if shape==nil then return out end
for index,thing in ipairs(G.POST_THINGS)do
if aE(shape,thing.kind)then table.insert(out,index)end
end
return out
end
function G.post_phrase_count()
local total=0
for index=1,#G.POST_SHAPES do
total=total+#G.post_choices(index)end
return total
end
function G.post_id(aj,ak)aj=math.floor(tonumber(aj)or 0)ak=math.floor(tonumber(ak)or 0)if G.POST_SHAPES[aj]==nil then return 0 end
if G.POST_THINGS[ak]==nil then return 0 end
if not aE(G.POST_SHAPES[aj],G.POST_THINGS[ak].kind)then return 0 end
return aj*am+ak
end
function G.post_parts(id)id=math.floor(tonumber(id)or 0)if id<=0 then return nil,nil end
local bj=math.floor(id/am)
local bk=id%am
local shape=G.POST_SHAPES[bj]
local thing=G.POST_THINGS[bk]if shape==nil or thing==nil then return nil,nil end
if not aE(shape,thing.kind)then return nil,nil end
return bj,bk
end
function G.post_says(id,c4)id=math.floor(tonumber(id)or 0)if id>aw then
local list=c4 or G.said()
local text=list[id-aw]if type(text)~="string"or text==""then return nil end
return text
end
local bl,b2=G.post_parts(id)if bl==nil then return nil end
return(string.gsub(G.POST_SHAPES[bl].say,"~",G.POST_THINGS[b2].say))end
local aZ=4
local aF={{key="level",width=2},{key="area",width=1},{key="x",width=3,step=aZ,bias=true},{key="y",width=3,step=aZ,bias=true},{key="z",width=3,step=aZ,bias=true},{key="yaw",width=1},{key="say",width=2},{key="who",width=1},}
local a9="0123456789abcdefghijklmnopqrstuvwxyz"
local U=0
for _,field in ipairs(aF)do
U=U+field.width
end
local a_=#ae*math.floor(aM/U)
local b3=400
G.POST_MOST=a_
G.POST_ENTRY=U
G.POST_KEYS=ae
G.POST_CHUNK=aM
local function a0(width)return math.floor(36^width+0.5)end
local function bS(value,width)
local cN=a0(width)value=math.floor(tonumber(value)or 0)if value<0 then value=0 end
if value>cN-1 then value=cN-1 end
local out=""for _=1,width do
local cz=value%36
out=string.sub(a9,cz+1,cz+1)..out
value=math.floor(value/36)end
return out
end
local function bT(text)if type(text)~="string"or text==""then return nil end
local value=0
for index=1,#text do
local at=string.find(a9,string.sub(text,index,index),1,true)if at==nil then return nil end
value=value*36+(at-1)end
return value
end
function G.post_pack(c5)
local out={}for _,field in ipairs(aF)do
local value=tonumber(c5[field.key])or 0
if field.step~=nil then value=math.floor(value/field.step+0.5)end
if field.bias then value=value+math.floor(a0(field.width)/2)end
table.insert(out,bS(value,field.width))end
return table.concat(out)end
function G.post_unpack(text,c6)if type(text)~="string"or#text~=U then return nil end
local bJ,at={},1
for _,field in ipairs(aF)do
local value=bT(string.sub(text,at,at+field.width-1))if value==nil then return nil end
if field.bias then value=value-math.floor(a0(field.width)/2)end
if field.step~=nil then value=value*field.step end
bJ[field.key]=value
at=at+field.width
end
local says=G.post_says(bJ.say,c6)if says==nil then return nil end
if bJ.say>aw then bJ.wrote=says end
return bJ
end
function G.posts_on()if gGlobalSyncTable==nil then return true end
local value=gGlobalSyncTable[a8]if value==nil then return true end
return value~=false
end
function G.set_posts_on(value)if not OF.util.is_host()then
return false,"Only the host switches signposts off."end
OF.util.publish(a8,value and true or false)return true
end
function G.posts()
local text=OF.util.joined(ae)
local c7=G.said()
local list={}if type(text)~="string"then return list end
local at=1
while at+U-1<=#text do
local cO=G.post_unpack(string.sub(text,at,at+U-1),c7)if cO~=nil then table.insert(list,cO)end
at=at+U
end
return list
end
function G.posts_in(level,area)
local out={}if level==nil then return out end
for _,cp in ipairs(G.posts())do
if cp.level==level and cp.area==area then
table.insert(out,cp)if#out>=a_ then break end
end
end
return out
end
local function bx(bn)
local cV=gNetworkPlayers[bn]
local m=gMarioStates[bn]if cV==nil or not cV.connected or m==nil or m.pos==nil then return nil end
return cV.currLevelNum,cV.currAreaIndex,m
end
local function aG(aN)if OF.groups.plays(aN)then return true end
local me=gNetworkPlayers[aN]if me==nil then return false end
for j=0,MAX_PLAYERS-1 do
local np=gNetworkPlayers[j]if j~=aN and np~=nil and np.connected
and np.currLevelNum==me.currLevelNum
and np.currAreaIndex==me.currAreaIndex
and np.currActNum==me.currActNum
and OF.groups.plays(j)then
return true
end
end
return false
end
G.room_has_round=aG
local function ab(list)if not OF.util.is_host()then
return false,"Only the host writes the lobby's signposts."end
local b4,parts={},{}for _,bK in ipairs(list)do
if type(bK.wrote)=="string"and bK.wrote~=""then
local at=nil
for index,entry in ipairs(b4)do
if entry==bK.wrote then at=index end
end
if at==nil then
table.insert(b4,bK.wrote)at=#b4
end
bK.say=aw+at
end
end
for _,entry in ipairs(b4)do
table.insert(parts,cl(entry))end
local aO=OF.util.chunk_parts(parts,bi)if aO==nil or#aO>#av then
return false,"Too many written signposts to send.","said"end
parts={}for _,c8 in ipairs(list)do
table.insert(parts,G.post_pack(c8))end
local bL=OF.util.chunk_parts(parts,aM)if bL==nil or#bL>#ae then
return false,"Too many signposts to send."end
local ok=true
for index,key in ipairs(ae)do
if not OF.util.publish(key,bL[index]or"")then ok=false end
end
for index,key in ipairs(av)do
if not OF.util.publish(key,aO[index]or"")then ok=false end
end
return ok
end
function G.leave_post(al,id,text)if not OF.util.is_host()then
return false,"Only the host writes the lobby's signposts."end
if not G.posts_on()then
return false,"This lobby has signposts switched off."end
if OF.perms.tier(al)<OF.perms.required("chat",al)then
return false,"Your rank cannot do that.","chat"end
if text~=nil then
if text==""then return false,"Nothing is written on it yet."end
local word=OF.util.asks(OF.filter,"blocks")and OF.filter.blocks(text)or nil
if word~=nil then
return false,"The lobby filter will not have that word on a board."end
elseif G.post_says(id)==nil then
return false,"That is not something a signpost can say."end
local level,area,m=bx(al)if level==nil then return false,"That player is not anywhere yet."end
if aG(al)then
return false,"No signposts where a round is being played."end
local df=gNetworkPlayers[al]
local list=G.posts()while#list>=a_ do table.remove(list,1)end
table.insert(list,{level=level,area=area,x=m.pos.x,y=m.pos.y,z=m.pos.z,yaw=math.floor(((m.faceAngle.y+0x8000)%0x10000)/0x10000*36)%36,say=math.floor(tonumber(id)or 0),wrote=text,who=(df~=nil and df.globalIndex)or 0,})
local ok,why,which=ab(list)while ok==false and which=="said"do
local bM=nil
for index=1,#list-1 do
if type(list[index].wrote)=="string"and list[index].wrote~=""then
bM=index
break
end
end
if bM==nil then break end
table.remove(list,bM)ok,why,which=ab(list)end
return ok,why
end
function G.take_post(bo)if not OF.util.is_host()then
return false,"Only the host writes the lobby's signposts."end
local level,area,m=bx(bo)if level==nil then return false,"That player is not anywhere yet."end
local dg=gNetworkPlayers[bo]
local who=(dg~=nil and dg.globalIndex)or 0
local list=G.posts()
local best,bf=nil,nil
for index,bN in ipairs(list)do
if bN.level==level and bN.area==area and bN.who==who then
local dx,dz=bN.x-m.pos.x,bN.z-m.pos.z
local away=math.sqrt(dx*dx+dz*dz)if away<=b3 and(bf==nil or away<bf)then
best,bf=index,away
end
end
end
if best==nil then return false,"None of your signposts is within reach."end
table.remove(list,best)return ab(list)end
function G.clear_posts(level,area)if not OF.util.is_host()then
return false,"Only the host writes the lobby's signposts."end
if level==nil then return ab({})end
local kept={}for _,cq in ipairs(G.posts())do
if cq.level~=level or cq.area~=area then
table.insert(kept,cq)end
end
return ab(kept)end
local bt={}
local ad=nil
local ao={}
local aP=0
local b5=10
local function bU(b6,text)if ao[b6]==nil then
local id=OF.util.optional("smlua_text_utils_allocate_dialog",nil)if type(id)~="number"or id<0 then return nil end
ao[b6]=id
end
OF.util.optional("smlua_text_utils_dialog_replace",nil,ao[b6],1,3,30,200,text)return ao[b6]end
local function b7()for index,object in pairs(bt)do
if OF.util.owns(object)then
OF.util.optional("obj_mark_for_deletion",nil,object)end
bt[index]=nil
end
end
local function bp()
local arena=OF.arena
if not OF.util.asks(arena,"armed_set")then return false end
if type(arena.OPTIONS)~="table"then return false end
local cA=arena.armed_set()if type(cA)~="table"then return false end
for _,cm in ipairs(arena.OPTIONS)do
if cA[cm.key]then
for _,bV in ipairs(arena[cm.list]or{})do
if bV==id_bhvMessagePanel then return true end
end
end
end
return false
end
function G.posts_held_for_round()return not OF.groups.affects(0)or OF.groups.shares_room()end
local function bO()if not G.posts_on()then return nil end
if bp()then return nil end
if G.posts_held_for_round()then return nil end
local cW=gNetworkPlayers[0]if cW==nil or not cW.connected then return nil end
local out=tostring(cW.currLevelNum).." "..tostring(cW.currAreaIndex)for _,key in ipairs(ae)do
local piece=gGlobalSyncTable[key]out=out.." "..(type(piece)=="string"and piece or"")end
for _,key in ipairs(av)do
local piece=gGlobalSyncTable[key]out=out.." "..(type(piece)=="string"and piece or"")end
return out
end
local function bW()
local c9=gNetworkPlayers[0]if c9==nil then return false end
local here=G.posts_in(c9.currLevelNum,c9.currAreaIndex)
local all=true
for da,bP in ipairs(here)do
local text=G.post_says(bP.say)if text~=nil and OF.util.asks(OF.welcome,"fill_names")then
text=OF.welcome.fill_names(text,0)end
if text~=nil then
local cn=bU(da,text)
local cX=function(o)o.oFaceAngleYaw=math.floor(bP.yaw*0x10000/36)o.oFaceAnglePitch=0
o.oFaceAngleRoll=0
o.oMoveAngleYaw=o.oFaceAngleYaw
if cn~=nil then o.oBehParams2ndByte=cn end
end
local object=OF.util.optional("spawn_non_sync_object",nil,id_bhvMessagePanel,E_MODEL_WOODEN_SIGNPOST,bP.x,bP.y,bP.z,cX)if object~=nil then OF.util.own(object,id_bhvMessagePanel)end
if object==nil then
all=false
else
table.insert(bt,object)end
end
end
return all
end
function G.post_frame()aP=aP+1
if aP<b5 then return false end
aP=0
local want=bO()if want==ad then return false end
b7()if want==nil then
ad=nil
return true
end
if bW()then ad=want else ad=nil end
return true
end
hook_event(HOOK_UPDATE,G.post_frame)
local O={shape=1,thing=nil}
function G.post_draft()
local aH=G.post_choices(O.shape)if#aH==0 then
O.shape=1
aH=G.post_choices(O.shape)end
local at=nil
for index,thing in ipairs(aH)do
if thing==O.thing then at=index end
end
if at==nil then
at=1
O.thing=aH[1]end
return O.shape,O.thing,at,aH
end
local function ba(at,count,step)if count<=0 then return 1 end
return((at-1+step)%count)+1
end
function G.reset_options()if not OF.util.is_host()or G.posts_on()then return false end
return G.set_posts_on(true)==true
end
function G.reset_mine()
local cr,cs=G.post_draft()
local moved=written.on==true
if written.on then
written.on=false
aa()end
O.shape,O.thing=1,nil
local shape,thing=G.post_draft()return moved or shape~=cr or thing~=cs
end
function G.step_post_shape(step)O.shape=ba(O.shape,#G.POST_SHAPES,step or 1)O.thing=nil
G.post_draft()return true
end
function G.step_post_thing(step)
local _,_,at,bY=G.post_draft()O.thing=bY[ba(at,#bY,step or 1)]return true
end
function G.post_draft_says()
local b8,b9=G.post_draft()return G.post_says(G.post_id(b8,b9))end
function G.ask_for_post()if G.written_on()then
local text=G.written_says()if text==nil then return false,"Nothing is written on it yet."end
if OF.util.is_host()then return G.leave_post(0,0,text)end
if not OF.util.asks(OF.net,"host_does")then
return false,"Only the host leaves a signpost in their own words."end
return OF.net.host_does("signsay",nil,nil,(string.gsub(text,"\n",ai)))end
local ca,cb=G.post_draft()
local id=G.post_id(ca,cb)if id==0 then return false,"That is not something a signpost can say."end
if not OF.util.asks(OF.net,"host_does")then
return G.leave_post(0,id)end
return OF.net.host_does("signpost",id)end
function G.ask_to_take_post()if not OF.util.asks(OF.net,"host_does")then return G.take_post(0)end
return OF.net.host_does("signdown")end
function G.build_posts_page(panel)
local rows={}
local cY=gNetworkPlayers[0]
local level=cY~=nil and cY.currLevelNum or nil
local area=cY~=nil and cY.currAreaIndex or nil
local here=level~=nil and G.posts_in(level,area)or{}
local on=G.posts_on()table.insert(rows,panel.with_help(panel.level_right(panel.host_row("settings",panel.tick(on,
OF.lang.t("Signposts players leave")),255,220,120,
function()OF.util.report(G.set_posts_on(not on))end,panel.ask_host(G.SWITCH_ACTION,on and"off"or"on")),on,OF.lang.fill("@ up",tostring(#G.posts()))),
OF.lang.t("off takes every board down and lets nobody leave another")))table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("What yours would say")),
OF.lang.t("picked from a fixed list here, or typed in the Mod Menu")))
local bu=G.written_on()
local bQ=panel.gated_row("message",panel.tick(bu,OF.lang.t("Say the words you wrote")),255,220,120,
function()OF.util.report(G.set_written(not bu))end)bQ.mine=true
table.insert(rows,panel.with_help(bQ,
OF.lang.t("the three lines are typed in the Mod Menu, on page two")))
local aQ,cc,at,cI=G.post_draft()
local shape=G.POST_SHAPES[aQ]
local thing=G.POST_THINGS[cc]table.insert(rows,panel.with_help(panel.with_slider(panel.with_right(panel.row(OF.lang.t("The shape"),255,220,120,
function()G.step_post_shape(1)end),shape~=nil and shape.say or""),aQ-1,#G.POST_SHAPES-1,
function(wanted)G.step_post_shape(wanted+1-aQ)end),
OF.lang.t("the sentence, with a gap in it for the thing below")))table.insert(rows,panel.with_help(panel.with_slider(panel.with_right(panel.row(OF.lang.t("The thing"),255,220,120,
function()G.step_post_thing(1)end),thing~=nil and thing.say or""),at-1,math.max(#cI-1,0),
function(wanted)G.step_post_thing(wanted+1-at)end),
OF.lang.t("only the ones that fit the shape above are offered")))
local says=bu and G.written_row()or(G.post_draft_says()or"")table.insert(rows,panel.with_help(panel.with_walk(panel.label_row(says~=""and("\""..says.."\"")or OF.lang.t("Nothing is written on it yet"),200,200,200)),
OF.lang.t("what somebody walking up to it will read in the text box")))table.insert(rows,panel.with_help(panel.gated_row("signpost",
OF.lang.t("Leave it where you stand"),140,255,160,
function()OF.util.report(G.ask_for_post())end),
OF.lang.t("a wooden board is planted at your feet for everybody")))table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("The ones already up")),
OF.lang.t("a board outlives whoever left it, and the lobby forgets the oldest")))table.insert(rows,panel.with_help(panel.with_walk(panel.with_right(panel.label_row(OF.lang.t("In this level")),tostring(#here))),
OF.lang.t("how many are standing where you are, and nothing keeps ".."them apart any more")))table.insert(rows,panel.with_help(panel.gated_row("signpost",
OF.lang.t("Take down your nearest one"),255,200,120,
function()OF.util.report(G.ask_to_take_post())end),
OF.lang.t("only a board you left yourself, and only within a few steps")))table.insert(rows,panel.with_help(panel.host_row("settings",
OF.lang.t("Clear this level's signposts"),255,140,90,
function()OF.util.report(G.clear_posts(level,area))end,panel.ask_host(G.CLEAR_ACTION,level,area)),
OF.lang.t("every board where you are standing, whoever left it")))table.insert(rows,panel.with_help(panel.gated_confirm_row("settings","clearposts",OF.lang.t("Clear every signpost in the lobby"),255,140,90,
function()if OF.util.is_host()then
OF.util.report(G.clear_posts(nil,nil))else
OF.util.report(OF.net.cohost_does(G.CLEAR_ACTION,"all"))end
end),
OF.lang.t("the whole castle at once, which nothing puts back")))if type(panel.pop_gather)=="function"then
rows=panel.pop_gather(rows,{panel.text_is(OF.lang.t("Take down your nearest one")),panel.text_is(OF.lang.t("Clear this level's signposts")),panel.text_is(OF.lang.t("Clear every signpost in the lobby")),},OF.lang.t("Take down..."),OF.lang.t("your nearest board, this level's, or every one in the lobby"))end
table.insert(rows,panel.back_row())return rows
end
G.SWITCH_ACTION="signswitch"G.CLEAR_ACTION="signclear"hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.asks(OF.net,"register_cohost_action")then
OF.net.register_cohost_action(G.SWITCH_ACTION,"settings",function(_,x)return G.set_posts_on(x=="on")end)
OF.net.register_cohost_action(G.CLEAR_ACTION,"settings",function(_,x,y)if x=="all"then return G.clear_posts(nil,nil)end
local level,area=tonumber(x),tonumber(y)if level==nil then return false,"No level to clear."end
return G.clear_posts(level,area or 1)end)end
if OF.util.asks(OF.net,"register_action")then
OF.net.register_action("signpost","signpost",function(cZ,x)return G.leave_post(cZ,tonumber(x))end)
OF.net.register_action("signdown","signpost",function(c_)return G.take_post(c_)end)
OF.net.register_action("signsay","message",function(c0,_,_,z)if not OF.util.is_host()then return false,"Only the host."end
local text=bw(z)if text==nil then return false,"Nothing is written on it yet."end
return G.leave_post(c0,0,text)end)end
local panel=OF.panel
if panel==nil or type(panel.PAGES)~="table"then return end
if panel.PAGES.signposts~=nil then return end
panel.PAGES.signposts={title="Signposts",tab="room",up="forge",build=function()return G.build_posts_page(panel)end,}end)
function G.summary()
local cd=G.showing()if not cd.on or not G.has_content()then return"no sign"end
local count=#G.lines()if cd.title~=""then
return cd.title.." ("..count.." line(s))"end
return count.." line(s)"end
