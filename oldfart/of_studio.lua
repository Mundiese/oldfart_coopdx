OF=OF or{}
OF.studio=OF.studio or{}
local studio=OF.studio
studio.PLACE="the_studio"studio.PRESETS={{key="green",name="Green screen",rgb={0,177,64}},{key="blue",name="Blue screen",rgb={0,71,187}},{key="magenta",name="Magenta",rgb={255,0,255}},{key="white",name="White",rgb={255,255,255}},{key="black",name="Black",rgb={0,0,0}},}studio.colour=studio.colour or{0,177,64}if studio.shadowsOff==nil then studio.shadowsOff=true end
if studio.hudOff==nil then studio.hudOff=false end
if studio.flat==nil then studio.flat=false end
studio.worn=studio.worn or"off"studio.VERTICES={"the_studio_dl_Cube_001_mesh_layer_1_vtx_0","the_studio_dl_Cube_002_mesh_layer_1_vtx_0",}studio.painted=studio.painted or nil
studio.owed=studio.owed or false
function studio.paint(ah)
local r,g,b=255,255,255
if type(ah)=="table"then
r=math.floor(OF.util.clamp(tonumber(ah[1])or 255,0,255))g=math.floor(OF.util.clamp(tonumber(ah[2])or 255,0,255))b=math.floor(OF.util.clamp(tonumber(ah[3])or 255,0,255))end
local find=OF.util.binding("vtx_get_from_name")if find==nil then return 0 end
local written=0
for _,name in ipairs(studio.VERTICES)do
local ok,ai,count=pcall(find,name)if ok and ai~=nil then
count=tonumber(count)or 0
for i=0,count-1 do
local ab=OF.util.optional("vtx_get_vertex",nil,ai,i)if ab==nil then break end
ab.r,ab.g,ab.b=r,g,b
written=written+1
end
end
end
if written>0 then
studio.owed=false
if ah==nil then
studio.painted=nil
else
studio.painted=r.." "..g.." "..b
end
else
studio.owed=true
end
return written
end
function studio.hex(aj)aj=aj or studio.colour
return string.format("#%02X%02X%02X",math.floor(aj[1]or 0),math.floor(aj[2]or 0),math.floor(aj[3]or 0))end
function studio.preset_now()for _,ak in ipairs(studio.PRESETS)do
local aA=ak.rgb
if aA[1]==studio.colour[1]and aA[2]==studio.colour[2]and aA[3]==studio.colour[3]then
return ak.key
end
end
return nil
end
function studio.set_colour(aE)if type(aE)~="table"then return false end
local out={}for i=1,3 do
local value=tonumber(aE[i])if value==nil then return false end
out[i]=math.floor(OF.util.clamp(value,0,255))end
studio.colour=out
studio.settle()return true
end
function studio.set_preset(key)for _,al in ipairs(studio.PRESETS)do
if al.key==key then return studio.set_colour(al.rgb)end
end
return false
end
function studio.stop_names()
local names={}for _,aB in ipairs(studio.PRESETS)do names[#names+1]=aB.name end
names[#names+1]="your own colour"return names
end
function studio.stop_now()if not studio.mixing then
local now=studio.preset_now()for i,aC in ipairs(studio.PRESETS)do
if aC.key==now then return i end
end
end
return#studio.PRESETS+1
end
function studio.set_stop(i)
local am=studio.PRESETS[i]if am~=nil then
if studio.stop_now()==#studio.PRESETS+1 then
studio.ownRgb={studio.colour[1],studio.colour[2],studio.colour[3]}end
studio.mixing=false
return studio.set_preset(am.key)end
studio.mixing=true
return studio.set_colour(studio.ownRgb or studio.colour)end
function studio.reset_screen()
local green=studio.PRESETS[1].rgb
local c=studio.colour or{}
local moved=c[1]~=green[1]or c[2]~=green[2]or c[3]~=green[3]or studio.shadowsOff~=true or studio.hudOff~=false or studio.flat~=false
or studio.mixing==true
if not moved then return false end
studio.shadowsOff,studio.hudOff,studio.flat=true,false,false
studio.mixing=false
studio.set_colour(green)return true
end
function studio.level()if not OF.util.asks(OF.arena,"find")then return nil end
local place=OF.arena.find(studio.PLACE)if place==nil then return nil end
return place.level
end
function studio.here()
local level=studio.level()if level==nil then return false end
local np=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if np==nil then return false end
return np.currLevelNum==level
end
function studio.stands_down()if OF.groups~=nil then
return not OF.groups.free_here()end
return false
end
local function ad()if not OF.util.asks(OF.gamemodes,"current")then return nil end
if OF.gamemodes.state()==OF.gamemodes.OFF then return nil end
local mode=OF.gamemodes.current()
local aq=mode~=nil and mode.studio or nil
if type(aq)~="table"or type(aq.tint)~="table"then return nil end
return aq.tint
end
local function X()if not studio.here()then return false,false end
if studio.stands_down()then
local ae=ad()if ae==nil then return false,true end
return true,ae[1]or 255,ae[2]or 255,ae[3]or 255,false,false,false
end
local c=studio.colour
return true,c[1],c[2],c[3],studio.shadowsOff==true,studio.hudOff==true,studio.flat==true
end
local function av(wish)if wish==nil then return"off"end
return table.concat({wish.tint[1],wish.tint[2],wish.tint[3],tostring(wish.shadows),tostring(wish.hud),tostring(wish.flat)}," ")end
local N,ao,ax,ay,az,O,aa,T
local J={255,255,255}
local function U(on,r,g,b)if not studio.owed or not(on or r==true)then return end
if on then
J[1],J[2],J[3]=r,g,b
studio.paint(J)else
studio.paint(nil)end
end
function studio.settle(force)if not OF.util.asks(OF.modifiers,"wear_studio")then return false end
local on,r,g,b,P,aD,aw=X()if not force and N~=nil and N==studio.worn and on==ao and r==ax and g==ay
and b==az and P==O and aD==aa and aw==T then
U(on,r,g,b)return false
end
local wish=nil
if on then wish={tint={r,g,b},shadows=P,hud=aD,flat=aw}end
local key=av(wish)ao,ax,ay,az,O,aa,T=on,r,g,b,P,aD,aw
if key==studio.worn and not force then
N=key
U(on,r,g,b)return false
end
studio.worn=key
N=key
studio.paint(wish~=nil and wish.tint or nil)
local rest=nil
if wish~=nil then
rest={tint=nil,shadows=wish.shadows,hud=wish.hud,flat=wish.flat}end
OF.modifiers.wear_studio(rest)if wish~=nil and not studio.wasHere then studio.hintLeft=studio.HINT_FRAMES end
studio.wasHere=wish~=nil
return true
end
studio.HINT_FRAMES=180
studio.hintLeft=studio.hintLeft or 0
studio.HINT="Colours: Travel > Arenas > The Studio's walls and screen"
function studio.hint_line()if(studio.hintLeft or 0)<=0 then return nil end
if not studio.here()or studio.stands_down()then return nil end
return OF.lang.t(studio.HINT)end
hook_event(HOOK_ON_HUD_RENDER,function()
local line=studio.hint_line()if line==nil then return end
if OF.util.asks(OF.util,"menu_has_screen")and OF.util.menu_has_screen()then return end
djui_hud_set_resolution(RESOLUTION_DJUI)djui_hud_set_font(FONT_NORMAL)
local scale=0.8
local width=OF.util.width(line,scale)
local x=(djui_hud_get_screen_width()-width)*0.5
local y=djui_hud_get_screen_height()-90
OF.util.text(line,x,y,scale,255,255,255,255)end,{group="FREE"})hook_event(HOOK_UPDATE,function()studio.settle(false)if(studio.hintLeft or 0)>0 then studio.hintLeft=studio.hintLeft-1 end
end)hook_event(HOOK_ON_LEVEL_INIT,function()studio.settle(studio.worn~="off")end)
function studio.build_page(panel)
local rows={}
local here=studio.here()if here then
table.insert(rows,panel.label_row(
OF.lang.t("You are in the studio. Only your screen changes.")))else
table.insert(rows,panel.label_row(
OF.lang.t("Set up here; it is worn when you walk in.")))end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("The walls")),"the colour of the walls - you and everybody in it keep their own"))
local ag,R=studio.stop_now(),studio.stop_names()
local walls=panel.row(OF.lang.t("Walls"),255,255,255,function()studio.set_stop(ag%#R+1)end)walls=panel.with_slider(walls,ag-1,#R-1,function(wanted)studio.set_stop(wanted+1)end)table.insert(rows,panel.with_help(panel.picker_row(walls,OF.lang.t(R[ag]),false),
OF.lang.fill("paints the walls @ - the last stop mixes your own",studio.hex())))if ag==#R then
local function G(name,index)
local built=panel.row("   "..OF.lang.t(name),255,255,255,
function()
local ap={studio.colour[1],studio.colour[2],studio.colour[3]}ap[index]=ap[index]+16
if ap[index]>255 then ap[index]=0 end
studio.set_colour(ap)end)built=panel.with_slider(built,studio.colour[index],255,
function(wanted)
local aF={studio.colour[1],studio.colour[2],studio.colour[3]}aF[index]=wanted
studio.set_colour(aF)end)return panel.picker_row(built,string.format("%02X",math.floor(studio.colour[index])),false)end
table.insert(rows,panel.with_help(G("Wall red",1),"two hex digits of red - a press adds 16"))table.insert(rows,panel.with_help(G("Wall green",2),"two hex digits of green - a press adds 16"))table.insert(rows,panel.with_help(G("Wall blue",3),"two hex digits of blue - a press adds 16"))table.insert(rows,panel.label_row(
OF.lang.fill("The walls now: @",studio.hex())))end
table.insert(rows,panel.with_help(panel.header_row(OF.lang.t("The picture")),"what else is on your screen while you are in the studio"))table.insert(rows,panel.with_help(panel.row(panel.tick(studio.shadowsOff,OF.lang.t("Shadows off")),255,255,255,
function()studio.shadowsOff=not studio.shadowsOff
studio.settle()end),"nobody casts a shadow on the floor - back on at the door"))table.insert(rows,panel.with_help(panel.row(panel.tick(studio.hudOff,OF.lang.t("HUD off")),255,255,255,
function()studio.hudOff=not studio.hudOff
studio.settle()end),"no lives, coins or stars on screen - back on at the door"))table.insert(rows,panel.with_help(panel.row(panel.tick(studio.flat,OF.lang.t("Flat light")),255,255,255,
function()studio.flat=not studio.flat
studio.settle()end),"everybody in the studio lit evenly, no shading - off at the door"))table.insert(rows,panel.back_row())return rows
end
hook_event(HOOK_ON_MODS_LOADED,function()
local panel=OF.panel
if panel==nil or type(panel.PAGES)~="table"then return end
if panel.PAGES.studio~=nil then return end
panel.PAGES.studio={title="The Studio",tab="travel",up="travel",build=function()return studio.build_page(panel)end,}end)
function studio.ready()return studio.PRESETS~=nil and#studio.PRESETS==5
end
