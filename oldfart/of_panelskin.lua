OF=OF or{}
OF.panelskin=OF.panelskin or{}
local G=OF.panelskin
local function H()return OF.hud end
G.ROW_SCALE=0.85
G.ROW_GAP=6
local ak={X="on",x="on",[" "]="off",["-"]="some"}
local av={}
local P,R,O={},{},0
function G.split_boxes(text)
if type(text)~="string"or string.byte(text,1)~=91 then return av,text end
local kept=P[text]
if kept~=nil then return kept,R[text]end
local al,rest=G.parse_boxes(text)
if O>=256 then P,R,O={},{},0 end
P[text],R[text]=al,rest
O=O+1
return al,rest
end
function G.parse_boxes(text)
local U={}
if type(text)~="string"then return U,text end
local at=1
while true do
local box=string.match(text,"^%[([xX%s%-])%]%s",at)
if box==nil then break end
U[#U+1]=ak[box]or"off"
at=at+4
end
return U,string.sub(text,at)
end
function G.player_ink(X)
local aw=OF.util
if X==nil or aw==nil or type(aw.player_color)~="function"then return nil end
local r,g,b=aw.player_color(X)
local aH=H()
if type(aH.readable)=="function"then r,g,b=aH.readable(r,g,b)end
return math.floor(r+0.5),math.floor(g+0.5),math.floor(b+0.5)
end
local ag={
["Click"]="left",["Drag"]="left",["Click left [x]"]="left",
["Right-click"]="right",["Wheel"]="scroll",["Wheel on the bar"]="scroll",
}
local ab={["^v"]={"Up","Down"},["<>"]={"Left","Right"}}
local function aa(word,out)
local ax=ab[word]
if ax~=nil then
out[#out+1]={glyph={pad=ax[1]},set="pad"}
out[#out+1]={glyph={pad=ax[2]},set="pad"}
return true
end
local az,rest=string.match(word,"^(%a+)%+(.+)$")
if az~=nil then
out[#out+1]={glyph={pad=az},set="pad"}
out[#out+1]={sep="+"}
return aa(rest,out)
end
local a,b=string.match(word,"^(%a+)/(%a+)$")
if a~=nil then
out[#out+1]={glyph={pad=a},set="pad"}
out[#out+1]={sep="/"}
out[#out+1]={glyph={pad=b},set="pad"}
return true
end
if word=="D-pad"then
out[#out+1]={glyph={pad="DPAD",padText="D-pad"},set="pad"}
return true
end
if string.match(word,"^%a+$")and#word<=5 then
out[#out+1]={glyph={pad=word},set="pad"}
return true
end
return false
end
local N,J={},0
function G.key_pieces(key)
key=tostring(key or"")
local kept=N[key]
if kept~=nil then return kept end
if J>=256 then N,J={},0 end
kept=G.parse_key_pieces(key)
N[key]=kept
J=J+1
return kept
end
function G.parse_key_pieces(key)
local out={}
local ah,am=string.match(key,"^(.-)   (.+)$")
local aF=ah~=nil and{ah,am}or{key}
for i,word in ipairs(aF)do
if i>1 then out[#out+1]={sep="/"}end
local aA=ag[word]
local ad,more=string.match(word,"^(%S+) key$"),nil
if ad==nil then ad,more=string.match(word,"^(%S+) key %+ (%S+)$")end
if ad~=nil then
local spec=more~=nil and(ad.."+"..more)or ad
out[#out+1]={glyph={pad=spec,key=spec,literal=true},set="kbm"}
elseif aA~=nil then
out[#out+1]={glyph={mouse=aA,pad=word,key=word},set="kbm"}
elseif not aa(word,out)then
out[#out+1]={word=word}
end
end
return out
end
G.CHIP=18
function G.key_width(key,scale)
local H=OF.hud
local w=0
for _,piece in ipairs(G.key_pieces(key))do
if piece.glyph~=nil then w=w+H.glyph_width(piece.glyph,G.CHIP,piece.set)
elseif piece.sep~=nil then w=w+H.measure(piece.sep,"caption")+6
else w=w+H.glyph_width({pad=piece.word,key=piece.word},G.CHIP,"kbm")end
w=w+2
end
return math.max(0,w-2)
end
function G.legend_width(aB,scale,aI)
local w=0
for i,aC in ipairs(aB)do
w=w+G.key_width(aC.key,scale)+4
+OF.util.width(OF.lang.t(aC.label),scale)
if i<#aB then w=w+aI end
end
return w
end
function G.detail_row(r,level,rows,index)
if r==nil then return nil end
local panel=OF.panel
local name=OF.util.plain(tostring(r.confirming or r.text or""))
name=string.gsub(name,"^%s*%[.%]%s*%[.%]%s*","")
name=string.gsub(name,"^%s*%[.%]%s*","")
if r.heading then name=string.gsub(name,"^%s*[%+%-]%s+","")end
local help=r.help~=nil and OF.util.say_buttons(OF.lang.t(r.help),true)or nil
if r.grid~=nil and OF.util.asks(panel,"grid_col")then
local col=panel.grid_col(r)
local aj=col~=nil and r.grid.cells[col]or nil
if aj~=nil then
name=OF.util.plain(tostring(aj.name or""))
help=aj.help~=nil and OF.util.say_buttons(OF.lang.t(aj.help),true)or help
end
end
if type(help)=="string"then help=string.upper(string.sub(help,1,1))..string.sub(help,2)end
if r.nameRaw~=nil and OF.util.asks(OF.util,"name_safe")then
local T=OF.util.plain(tostring(r.nameRaw))
local at,to=string.find(name,T,1,true)
if T~=""and at~=nil then
local aD=OF.util.name_safe(tostring(r.nameRaw))
if aD~=T then
name=string.sub(name,1,at-1)..aD.."\\".."#FFFFFFFF".."\\"..string.sub(name,to+1)
end
end
end
local ao=string.find(name,"%.%.%.$")~=nil
local aE=ao or(OF.util.asks(panel,"is_door")and panel.is_door(r))
local ae=name
if ao and not r.heading and not r.danger and r.slider==nil and not panel.row_ticks(r)then
ae=string.sub(name,1,-4)
end
local row={name=ae,help=help,now=level}
if r.heading then
local folded=string.match(OF.util.plain(tostring(r.text or"")),"^%s*%+")~=nil
if folded then
row.kindWord="A SECTION, FOLDED"
row.help=(help~=nil and(help..". ")or"")..OF.util.say_buttons("Press A to open it.",true)
else
local count=tonumber(r.held)
if count==nil then
count=0
for i=(index or 0)+1,#(rows or{})do
if rows[i].heading or rows[i].outside==true then break end
count=count+1
end
end
row.kindWord=count==1 and"A SECTION, 1 ROW"or string.format("A SECTION, %.0f ROWS",count)
row.help=(help~=nil and(help..". ")or"")..OF.util.say_buttons("Press A to fold it away.",true)
end
elseif r.danger then
row.kind="double"
elseif r.slider~=nil and(r.slider.steps or 0)>0 then
row.kind="slider"
if r.kicker~=nil then row.kindWord=r.kicker end
elseif panel.row_ticks(r)then
row.kind="toggle"
elseif aE then
row.kind="page"
elseif r.action~=nil then
row.kindWord="PRESS TO USE"
end
if r.action==nil and not r.heading and(r.needs~=nil or r.hostOnly)then
if r.hostOnly then
row.disabled="Only the host can use this one."
else
row.disabled=OF.lang.fill("Your rank needs to be @ or higher for this.",
tostring(OF.perms.tier_name(r.needs)or r.needs))
end
end
if r.packNeeds~=nil then
local why=tostring(r.packNeeds)
row.disabled=why:sub(1,1):upper()..why:sub(2).." - this lobby does not have it."
row.now=nil
end
if r.localIndex~=nil then
local pr,pg,pb=G.player_ink(r.localIndex)
if pr~=nil then row.colour={pr,pg,pb}end
end
return row
end
function G.feed_push(text)
local aK=H()
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
local ap=nil
if np~=nil then
local r,g,b=G.player_ink(0)
if r~=nil then ap={r,g,b}end
end
local line=tostring(text or"")
local kind="done"
local page,rest=string.match(line,"^(.-:%s)(.*)$")
if rest==nil then page,rest="",line end
local box=string.match(rest,"^%[(.)%]")
if box~=nil then
kind=(box=="X"or box=="x")and"off"or"on"
while string.match(rest,"^%[.%]%s*")do rest=string.gsub(rest,"^%[.%]%s*","",1)end
line=page..rest..(kind=="on"and" - on"or" - off")
end
if OF.notify==nil or type(OF.notify.line_mine)~="function"then return false end
return OF.notify.line_mine(line,kind,ap)
end
G.FOOT_MOST=5
function G.footer_keys(aG,aJ)
local mine={}
for _,ay in ipairs(aG or{})do
if#mine>=G.FOOT_MOST then break end
local key=tostring(ay.key or"")
local ai,aq=string.match(key,"^(.-)   (.+)$")
if ai~=nil then key=aJ and aq or ai end
mine[#mine+1]={key=key,label=ay.label,nav=ay.nav}
end
return mine
end
