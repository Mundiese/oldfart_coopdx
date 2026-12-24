OF=OF or{}
OF.charselect=OF.charselect or{}
local G=OF.charselect
function G.present()return _G.charSelectExists==true and type(_G.charSelect)=="table"end
function G.name_of(av)if not G.present()then return nil end
local api=_G.charSelect
if type(api.character_get_current_number)~="function"then return nil end
if type(api.character_get_nickname)~="function"then return nil end
local ok,number=pcall(api.character_get_current_number,av)if not ok or type(number)~="number"then return nil end
local named,ad=pcall(api.character_get_nickname,number)if not named or type(ad)~="string"or ad==""then return nil end
return OF.util.plain(ad)end
function G.suffix(aw)
local name=G.name_of(aw)if name==nil or name=="Mario"then return""end
return"  ("..name..")"end
local ao={"character_edit","character_edit_costume","character_get_current_number","character_get_current_costume","character_get_current_table",}
function G.can_dress()if not G.present()then return false end
local api=_G.charSelect
for _,name in ipairs(ao)do
if type(api[name])~="function"then return false end
end
return true
end
local O={}
local N=nil
local function aJ(number,aV)return tostring(number)..":"..tostring(aV)end
local function ab()
local api=_G.charSelect
local ok,number=pcall(api.character_get_current_number,0)if not ok or type(number)~="number"then return nil end
local aM,aL=pcall(api.character_get_current_costume,0)if not aM or type(aL)~="number"then return nil end
local aN,row=pcall(api.character_get_current_table,number,aL)if not aN or type(row)~="table"then return nil end
return number,aL,row
end
local function aF(aK)if G.guards_mario_model()then return end
local m=gMarioStates[0]if m==nil or m.marioObj==nil then return end
OF.slots.set_model(m.marioObj,aK)end
function G.dress(P)if type(P)~="number"then return false end
if not G.can_dress()then return false end
local number,aR,row=ab()if number==nil then return false end
local key=aJ(number,aR)if O[key]==nil then
O[key]={number=number,alt=aR,model=tonumber(row.model)or tonumber(row.ogModel)}end
if tonumber(row.model)==P then
N=P
if OF.util.optional("obj_has_model_extended",1,gMarioStates[0]and gMarioStates[0].marioObj,P)~=1 then
aF(P)end
return true,false
end
local api=_G.charSelect
if not pcall(api.character_edit,number,nil,nil,nil,nil,P)then
return false,false
end
N=P
aF(P)return true,true
end
function G.undress()if next(O)==nil then
N=nil
return false
end
if not G.can_dress()then
O={}N=nil
return false
end
local api=_G.charSelect
for _,ax in pairs(O)do
if ax.model~=nil then
pcall(api.character_edit_costume,ax.number,ax.alt,nil,nil,nil,nil,ax.model)end
end
O={}N=nil
local _,_,row=ab()if row~=nil and tonumber(row.model)~=nil then aF(tonumber(row.model))end
return true
end
function G.dressed_as()return N
end
function G.forget_dress()O={}N=nil
end
function G.owns_player_list()return G.present()and G.their_list_gate()==nil
end
function G.their_list_gate()if not G.present()then return nil end
local ae=rawget(_G,"gServerSettings")if type(ae)~="table"then return nil end
local mt=getmetatable(ae)if type(mt)~="table"or type(mt.__index)~="function"then return nil end
if rawget(ae,"enablePlayerList")==nil then return nil end
return ae
end
function G.shut_their_list(aU)
local ak=G.their_list_gate()if ak==nil then return false end
local want=1
if aU then want=false end
if rawget(ak,"enablePlayerList")~=want then rawset(ak,"enablePlayerList",want)end
return true
end
function G.owns_nametag_health()return G.present()end
local function al(name,on)if not G.present()then return false end
local api=_G.charSelect
if type(api[name])~="function"then return false end
return(pcall(api[name],on==true))end
local function ag(name)if not G.present()then return nil end
local api=_G.charSelect
if type(api[name])~="function"then return nil end
local ok,aE=pcall(api[name])if not ok or type(aE)~="boolean"then return nil end
return aE
end
function G.restrict_palettes(on)return al("restrict_palettes",on)end
function G.restrict_movesets(on)return al("restrict_movesets",on)end
function G.palettes_restricted()return ag("are_palettes_restricted")end
function G.movesets_restricted()return ag("are_movesets_restricted")end
local ah=false
function G.round_allows_menu()if G.suppressed()then return false end
if OF.util.asks(OF.groups,"in_run")then
local aO,aP=pcall(OF.groups.in_run)if aO and aP==true then return false end
end
if not OF.util.asks(OF.gamemodes,"is_running")then return true end
local ok,aG
if OF.util.asks(OF.groups,"in_mode")then
ok,aG=pcall(OF.groups.in_mode)else
ok,aG=pcall(OF.gamemodes.is_running)end
if not ok then return true end
return aG~=true
end
function G.allows_their_menu()if not G.round_allows_menu()then return false end
local panel=OF.panel
if panel~=nil and type(panel.is_open)=="function"then
local ok,open=pcall(panel.is_open)if ok and open==true then return false end
end
return true
end
function G.hook_their_menu()if ah then return false end
if not G.present()then return false end
local api=_G.charSelect
if type(api.hook_allow_menu_open)~="function"then return false end
if not pcall(api.hook_allow_menu_open,G.allows_their_menu)then return false end
ah=true
return true
end
hook_event(HOOK_ON_MODS_LOADED,function()G.hook_their_menu()end)
local function aa(X)if not G.present()then return nil end
if type(X)~="number"then return nil end
local aW=gNetworkPlayers[X]if aW==nil or aW.connected~=true then return nil end
local rows=_G.charSelect.gCSPlayers
if type(rows)~="table"then return nil end
local row=rows[X]if type(row)~="table"then return nil end
return row
end
function G.in_menu(ay)
local row=aa(ay)return row~=nil and row.inMenu==true
end
G.CT_COUNT=5
G.BASE_CAM={[0]=1,[1]=1,[2]=0.8,[3]=1.1,[4]=1.1}G.SIZE_MIN,G.SIZE_MAX=0.5,2
local function call(name,...)if not G.present()then return nil end
local fn=_G.charSelect[name]if type(fn)~="function"then return nil end
local ok,a,b=pcall(fn,...)if not ok then return nil end
return a,b
end
function G.version()
local v=call("version_get_full")if type(v)~="table"then return nil end
local api,aH,aQ=tonumber(v.api),tonumber(v.major),tonumber(v.minor)if api==nil or aH==nil then return nil end
return api*10000+aH*100+(aQ or 0)end
function G.guards_mario_model()
local v=G.version()return v~=nil and v>=11603
end
function G.menu_open()if not G.present()then return false end
if call("is_menu_open")==true then return true end
return G.in_menu(0)end
function G.character_of(R)if type(R)~="number"then return nil end
local row=aa(R)if row==nil then return nil end
local base=tonumber(row.baseChar)if base==nil or base<0 or base>=G.CT_COUNT then base=nil end
local number=call("character_get_current_number",R)if type(number)~="number"then number=nil end
local aq
if R==0 then
aq=number~=nil and call("character_get_current_costume",0)or nil
else
aq=tonumber(row.currAlt)end
if type(aq)~="number"then aq=nil end
local entry=number~=nil and call("character_get_current_table",number,aq or 1)or nil
if type(entry)~="table"then entry=nil end
if base==nil and entry~=nil then
base=tonumber(entry.baseChar)if base~=nil and(base<0 or base>=G.CT_COUNT)then base=nil end
end
if base==nil then
local aX=gNetworkPlayers[R]base=aX~=nil and tonumber(aX.overrideModelIndex)or 0
end
local custom
if number~=nil then
custom=number>=G.CT_COUNT
else
local am=type(row.saveName)=="string"and row.saveName or""custom=am~="Default"and not am:find("_CoopDX$")end
return{number=number,alt=aq,base=base,custom=custom,model=tonumber(row.modelId),saveName=row.saveName,currAlt=tonumber(row.currAlt),camScale=entry~=nil and tonumber(entry.camScale)or nil}end
function G.base_type(ai)
local who=G.character_of(ai)if who~=nil then return who.base end
local aY=gNetworkPlayers~=nil and gNetworkPlayers[ai]or nil
local ct=aY~=nil and tonumber(aY.overrideModelIndex)or nil
if ct==nil or ct<0 or ct>=G.CT_COUNT then ct=0 end
return ct
end
function G.is_custom(az)
local who=G.character_of(az)return who~=nil and who.custom==true
end
function G.size_ratio(aA)
local who=G.character_of(aA)if who==nil or not who.custom or who.camScale==nil or who.camScale<=0 then return 1 end
local r=who.camScale/(G.BASE_CAM[who.base]or 1)if r<G.SIZE_MIN then r=G.SIZE_MIN elseif r>G.SIZE_MAX then r=G.SIZE_MAX end
return r
end
function G.body_key(aB)
local who=G.character_of(aB)if who==nil or not who.custom then return nil end
return"cs:"..tostring(who.saveName)..":"..tostring(who.currAlt or 1)end
function G.palette_preset(aC)
local row=aa(aC)return row~=nil and tonumber(row.presetPalette)or 0
end
function G.has_voice(aD)
local who=G.character_of(aD)if who==nil or who.model==nil then return false end
return type(call("character_get_voice",who.model))=="table"end
local J=nil
function G.can_switch()if not G.present()then return false end
local api=_G.charSelect
return type(api.character_set_current_number)=="function"and type(api.character_get_current_number)=="function"end
function G.borrow(number)if type(number)~="number"or not G.can_switch()then return false end
if G.suppressed()then return false end
local now=call("character_get_current_number",0)if type(now)~="number"then return false end
if now==number then return true end
if J==nil then
local aS=call("character_get_current_costume",0)J={number=now,alt=type(aS)=="number"and aS or 1,to=number}else
J.to=number
end
if not pcall(_G.charSelect.character_set_current_number,number,1)then return false end
return true
end
function G.give_back()if G.suppressed()then return false end
local was=J
J=nil
if was==nil or not G.can_switch()then return false end
local now=call("character_get_current_number",0)if now~=was.to then return false end
return(pcall(_G.charSelect.character_set_current_number,was.number,was.alt))end
function G.borrowing()return J~=nil
end
local T=nil
function G.suppressed()return T~=nil end
function G.suppressed_state()if T==nil then return nil end
return{number=T.number,alt=T.alt,preset=T.preset}end
function G.suppress_for_round()if not G.can_switch()then return false,false end
local api=_G.charSelect
local now=call("character_get_current_number",0)if type(now)~="number"then return false,false end
local aI=call("character_get_current_costume",0)if type(aI)~="number"then aI=1 end
local changed=false
if T==nil then
if J~=nil then
local b=J
J=nil
T={number=b.number,alt=b.alt}else
T={number=now,alt=aI}end
T.preset=G.palette_preset(0)G.undress()changed=true
end
if now~=0 or aI~=1 then
if G.menu_open()then return true,changed end
if not pcall(api.character_set_current_number,0,1)then return false,changed end
changed=true
end
return true,changed
end
local vanilla={on=false,toggle=nil,lock=nil,locked=nil,wrapped=false,real=nil}G.vanillaMoves=vanilla
local function U()
local api=_G.charSelect
if type(api)~="table"or type(api.get_option)~="function"or type(api.optionTableRef)~="table"then
return nil
end
local aT=api.optionTableRef.localMoveset
if type(aT)~="number"then return nil end
local ok,row=pcall(api.get_option,aT)if ok and type(row)=="table"then return row end
return nil
end
local function ap()
local api=_G.charSelect
if vanilla.wrapped or type(api)~="table"or type(api.character_get_current_number)~="function"then return end
local real=api.character_get_current_number
vanilla.real=real
vanilla.wrapped=true
api.character_get_current_number=function(aj,...)if vanilla.on and aj==nil then return 0 end
return real(aj,...)end
end
function G.hold_vanilla_moves(want)want=want==true
if not G.present()then
vanilla.on=false
vanilla.bare=want
return false
end
vanilla.bare=false
ap()if want==vanilla.on then
if want then
local row=U()if row~=nil and row.toggle~=0 then row.toggle=0 end
end
return false
end
local row=U()if want then
vanilla.toggle=row~=nil and row.toggle or nil
if row~=nil then
row.toggle=0
vanilla.lock,vanilla.locked=row.lock,row
row.lock=function()return"Forced Off"end
end
else
if row~=nil and vanilla.toggle~=nil then row.toggle=vanilla.toggle end
if vanilla.locked~=nil then vanilla.locked.lock=vanilla.lock end
vanilla.toggle,vanilla.lock,vanilla.locked=nil,nil,nil
end
vanilla.on=want
return true
end
function G.vanilla_action(m)if not(vanilla.on or vanilla.bare)or m==nil or m.playerIndex~=0 then return false end
local modes=OF.gamemodes
if modes==nil or type(modes.foreign_action)~="function"then return false end
local instead=modes.foreign_action(m,m.action)if instead==nil then return false end
set_mario_action(m,instead,0)return true
end
function G.restore_after_round()
local was=T
if was==nil then return false end
T=nil
G.undress()if G.can_switch()then
pcall(_G.charSelect.character_set_current_number,was.number,was.alt)end
return true
end
function G.restore_palette(np)if np==nil then return false end
OF.util.optional("network_player_reset_override_palette",nil,np)if not G.present()then return false end
local api=_G.charSelect
if type(api.update_preset_palette)~="function"then return false end
return(pcall(api.update_preset_palette,np))end
