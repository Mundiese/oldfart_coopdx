OF=OF or{}
OF.mappacks=OF.mappacks or{}
local mappacks=OF.mappacks
mappacks.API=1
mappacks.API_MIN=1
mappacks.REGISTRY="OldfartMapPacks"
mappacks.TITLES={assets="the Asset Pack",core="the Map Pack",studio="the Studio Map Pack",
music="the Music Pack"}
if type(get_active_mod)=="function"then
mappacks.self=mappacks.self or get_active_mod()
end
local adopted=mappacks.adopted or{}
mappacks.adopted=adopted
mappacks.problems=mappacks.problems or{}
mappacks.rows=mappacks.rows or{}
local cache={levels=nil,owners=nil}
local function ak(name)
return(tostring(name or""):gsub("\\+#%x+\\+",""))
end
mappacks.plain_name=ak
local function ae(path)
return(tostring(path or""):gsub("\\","/"))
end
function mappacks.version_cmp(a,b)
local pa,pb={},{}
for n in tostring(a or""):gmatch("%d+")do pa[#pa+1]=tonumber(n)end
for n in tostring(b or""):gmatch("%d+")do pb[#pb+1]=tonumber(n)end
for i=1,math.max(#pa,#pb)do
local x,y=pa[i]or 0,pb[i]or 0
if x~=y then return x<y and-1 or 1 end
end
return 0
end
function mappacks.registry()
local reg=rawget(_G,mappacks.REGISTRY)
if type(reg)~="table"or type(reg.packs)~="table"then return nil end
return reg
end
function mappacks.mods()
local out={}
local aJ=rawget(_G,"gActiveMods")
if aJ==nil then return out end
local own=mappacks.self~=nil and mappacks.self.relativePath or nil
for i=0,511 do
local mod=aJ[i]
if mod==nil then break end
if mod.relativePath~=own then
local id,version=nil,nil
if OF.pack_identify~=nil then id,version=OF.pack_identify(mod.name)end
out[#out+1]={mod=mod,name=ak(mod.name),path=mod.relativePath,
id=id,version=version,index=i}
end
end
return out
end
local function ag(mod,sub)
if mod==nil or type(get_mod_files)~="function"then return{}end
local ok,got=pcall(get_mod_files,mod,sub)
return(ok and type(got)=="table")and got or{}
end
local function T(entry,reg)
if entry.id~=nil then return entry.id end
if reg~=nil then
for id,pack in pairs(reg.packs)do
if type(pack)=="table"and pack.mod==entry.path then return id end
end
end
return nil
end
local function aK()
if cache.owners~=nil then return cache.owners end
local out,reg={},mappacks.registry()
for _,entry in ipairs(mappacks.mods())do
local id=T(entry,reg)
for _,sub in ipairs({"levels","sound","actors","textures"})do
for _,path in ipairs(ag(entry.mod,sub))do
local p=ae(path)
if out[p]==nil then out[p]={id=id,entry=entry}end
end
end
end
cache.owners=out
return out
end
local U=nil
local function am(path)
if U==nil then
U={}
for _,p in ipairs(ag(mappacks.self,""))do U[ae(p)]=true end
end
return U[ae(path)]==true
end
mappacks.own_has=am
function mappacks.owner_of(path)
if am(path)then return"main"end
local o=aK()[ae(path)]
if o==nil then return nil end
return o.id or"other",o.entry
end
function mappacks.level_declared(script)
if type(script)~="string"or script==""then return false end
if cache.levels==nil then
local a2={}
local function add(path)
local base=ae(path):match("^levels/([^/]+)$")
if base~=nil and base:sub(-4)==".lvl"then a2[(base:match("^[^.]*"))]=true end
end
for _,p in ipairs(ag(mappacks.self,"levels"))do add(p)end
for p in pairs(aK())do add(p)end
cache.levels=a2
end
return cache.levels[script]==true
end
function mappacks.texture_there(name)
return mappacks.owner_of("textures/"..tostring(name)..".tex")~=nil
end
local function ah(pack)
for _,entry in ipairs(mappacks.mods())do
if entry.path==pack.mod and entry.name~=""then return entry.name end
end
return tostring(pack.title or pack.id)
end
local function problem(text,title)
local p=mappacks.problems
for _,one in ipairs(p)do
if one.text==text and one.title==title then return end
end
p[#p+1]={text=text,title=title,shown=false}
end
function mappacks.refusal(pack)
if type(pack)~="table"or type(pack.id)~="string"or pack.id==""then return"@ is not a pack"end
local api=tonumber(pack.api)
if api==nil then return"@ is not a pack"end
if api>mappacks.API then return"@ needs a newer Oldfart's Mod Menu"end
if api<mappacks.API_MIN then return"@ is too old for this Oldfart's Mod Menu"end
if pack.needs~=nil and mappacks.version_cmp(pack.needs,OF.VERSION)>0 then
return"@ needs a newer Oldfart's Mod Menu"
end
return nil
end
local aT={key="string",name="string"}
local function aZ(row)
if type(row)~="table"then return false end
for field,kind in pairs(aT)do
if type(row[field])~=kind or row[field]==""then return false end
end
return type(row.script)=="string"
end
local function ay(pack,az)
local arena=OF.arena
if arena==nil or type(arena.PLACES)~="table"or type(pack.places)~="table"then return 0 end
local n=0
local at=nil
if type(pack.after)=="string"then
for i,place in ipairs(arena.PLACES)do
if place.key==pack.after then at=i+1 end
end
end
for _,row in ipairs(pack.places)do
if not aZ(row)then
problem("@ carries a map row this version cannot read",az)
else
local had=mappacks.rows[row.key]
local mine=arena.find(row.key)
if had~=nil and had~=pack.id then
problem("@ carries a map another pack has - the first one is used",az)
elseif mine~=nil and mine.pack==nil and type(mine.script)=="string"
and am("levels/level_"..mine.script.."_entry.lvl")then
problem("@ carries a map this mod already has - this mod's is used",az)
elseif had==nil then
local place=mine
if place==nil then
place={}
if at~=nil then
table.insert(arena.PLACES,at,place)
at=at+1
else
table.insert(arena.PLACES,place)
end
end
for k,v in pairs(row)do place[k]=v end
place.pack=pack.id
place.sweep=place.sweep or{}
place.suits=place.suits or{}
place.onlyFor=place.onlyFor or{}
mappacks.rows[row.key]=pack.id
n=n+1
end
end
end
return n
end
local function aq(pack)
local venues=OF.venues
if venues==nil or type(venues.LAYOUTS)~="table"or type(pack.layouts)~="table"then return 0 end
local n=0
for key,layout in pairs(pack.layouts)do
if type(key)=="string"and type(layout)=="table"and mappacks.rows[key]==pack.id then
venues.LAYOUTS[key]=layout
n=n+1
end
end
if n>0 and venues.forget_keys~=nil then venues.forget_keys()end
return n
end
local function aA(pack)
if type(pack.models)~="table"then return 0 end
local n=0
for name,id in pairs(pack.models)do
if type(name)=="string"and type(id)=="number"and id~=E_MODEL_ERROR_MODEL then
if OF.MODEL_IDS[name]==nil then
OF.MODEL_IDS[name]=id
n=n+1
end
end
end
return n
end
local function av(pack)
local G=OF.gamemodes
if type(pack.surveys)~="table"or G==nil or type(G.SURVEY_SUGGESTED)~="table"then return 0 end
local n=0
for _,row in ipairs(pack.surveys)do
if type(row)=="table"and type(row.level)=="number"and type(row.keys)=="table"then
local area=tonumber(row.area)or 1
local ao=G.SURVEY_SUGGESTED[row.level]or{}
G.SURVEY_SUGGESTED[row.level]=ao
local a3=ao[area]or{}
ao[area]=a3
for key,value in pairs(row.keys)do
if type(key)=="string"and type(value)=="table"then
a3[key]=value
n=n+1
end
end
end
end
return n
end
mappacks.overrides=mappacks.overrides or{}
mappacks.OVERRIDE_REASON="its maps are switched off in Oldfart Studio"
mappacks.NEVER_HIDE={empty=true,empty2=true,the_studio=true}
local aU={"name","blurb","face","suits","onlyFor","script","base","area","act",
"pack","level","hidden","onlyModes","replacedBy","usedFor"}
local function ai(reg)
local out={}
if reg==nil then return out end
for _,id in ipairs(type(reg.order)=="table"and reg.order or{})do
local pack=reg.packs[id]
local state=adopted[id]
if type(pack)=="table"and type(pack.overrides)=="table"and state~=nil
and state.state=="adopted"then
for key,ov in pairs(pack.overrides)do
if type(key)=="string"and type(ov)=="table"then
local one=out[key]or{}
for field,value in pairs(ov)do one[field]=value end
out[key]=one
end
end
end
end
return out
end
local function ap(list)
local out={}
for _,v in ipairs(type(list)=="table"and list or{})do
if type(v)=="string"then out[#out+1]=v end
end
return out
end
local function aa(place)
if place.ofOriginal~=nil then return end
local kept={layout=OF.venues~=nil and OF.venues.LAYOUTS~=nil and OF.venues.LAYOUTS[place.key]or nil}
for _,field in ipairs(aU)do kept[field]=place[field]end
kept.has={}
for _,field in ipairs(aU)do kept.has[field]=place[field]~=nil end
place.ofOriginal=kept
end
local function aV(place)
local kept=place.ofOriginal
if kept==nil then return end
for _,field in ipairs(aU)do place[field]=kept.has[field]and kept[field]or nil end
if OF.venues~=nil and type(OF.venues.LAYOUTS)=="table"then
OF.venues.LAYOUTS[place.key]=kept.layout
end
end
local function aL(arena,key,X)
local place=arena.find(key)
if place==nil then return false end
aa(place)
local layouts=OF.venues~=nil and OF.venues.LAYOUTS or nil
if type(X.use)=="string"and X.use~=key then
local copy=arena.find(X.use)
if copy~=nil and copy.pack~=nil and type(copy.script)=="string"then
aa(copy)
for _,field in ipairs({"script","base","area","act","face","pack"})do
if copy[field]~=nil then place[field]=copy[field]end
end
if type(layouts)=="table"and layouts[X.use]~=nil then layouts[key]=layouts[X.use]end
place.replacedBy=X.use
copy.hidden,copy.usedFor,copy.level=true,key,nil
end
end
if type(X.name)=="string"and X.name~=""then place.name=X.name end
if type(X.blurb)=="string"then place.blurb=X.blurb end
if type(X.face)=="table"and type(X.face.top)=="string"and type(X.face.bottom)=="string"then
place.face={top=X.face.top,bottom=X.face.bottom}
end
if type(X.modes)=="table"then
local modes=ap(X.modes)
place.suits,place.onlyFor=modes,ap(modes)
place.onlyModes={}
for _,m in ipairs(modes)do place.onlyModes[m]=true end
end
if X.hide==true and not mappacks.NEVER_HIDE[key]then
place.hidden,place.level=true,nil
end
return true
end
function mappacks.apply_overrides()
local arena=OF.arena
if arena==nil or type(arena.PLACES)~="table"or arena.find==nil then return 0 end
for _,place in ipairs(arena.PLACES)do aV(place)end
local all=ai(mappacks.registry())
mappacks.overrides=all
local n=0
for key,a6 in pairs(all)do
if aL(arena,key,a6)then n=n+1 end
end
if OF.util.asks(OF.venues,"forget_keys")then OF.venues.forget_keys()end
return n
end
function mappacks.hidden(place)
return place~=nil and place.hidden==true
end
function mappacks.mode_allowed(place,aY)
if place==nil or type(place.onlyModes)~="table"then return true end
return place.onlyModes[aY]==true
end
function mappacks.switched_off_for(aF,keys)
local arena=OF.arena
if next(mappacks.overrides)==nil or arena==nil then return false end
local named={}
for _,key in ipairs(keys or{})do named[key]=true end
for _,place in ipairs(arena.PLACES or{})do
local kept=place.ofOriginal
if kept~=nil and(place.hidden or not mappacks.mode_allowed(place,aF))then
if named[place.key]then return true end
for _,list in ipairs({kept.onlyFor,kept.suits})do
for _,m in ipairs(type(list)=="table"and list or{})do
if m==aF then return true end
end
end
end
end
return false
end
function mappacks.adopt()
cache.owners,cache.levels=nil,nil
local reg=mappacks.registry()
local count=0
if reg~=nil then
local a_={}
for _,id in ipairs(type(reg.order)=="table"and reg.order or{})do
local pack=reg.packs[id]
if type(id)=="string"and not a_[id]and type(pack)=="table"then
a_[id]=true
local aM=ah(pack)
local why=mappacks.refusal(pack)
if why~=nil then
problem(why,aM)
adopted[id]=adopted[id]or{state="refused",why=why}
elseif adopted[id]==nil or adopted[id].state~="adopted"then
adopted[id]={state="adopted",places=ay(pack,aM),
layouts=aq(pack),models=aA(pack),
surveys=av(pack)}
count=count+1
end
end
end
for _,a4 in ipairs(type(reg.dups)=="table"and reg.dups or{})do
if type(a4)=="table"then
problem("@ is in the lobby twice - the first one is used",ah(a4))
end
end
end
mappacks.apply_overrides()
if OF.util.asks(OF.music,"adopt_packs")then OF.music.adopt_packs()end
local aj=0
if OF.util.asks(OF.venues,"adopt_exported")then aj=OF.venues.adopt_exported()end
if aj==0 and OF.util.asks(OF.arena,"resolve_custom_levels")then
OF.arena.resolve_custom_levels()
end
mappacks.adopts=(mappacks.adopts or 0)+1
cache.lacks=nil
if mappacks.lacks_assets()then problem(mappacks.NO_ASSETS_TOAST,nil)end
for _,mode in ipairs(OF.gamemodes~=nil and type(OF.gamemodes.LIST)=="table"and OF.gamemodes.LIST or{})do
if type(mode.afterPacks)=="function"then pcall(mode.afterPacks)end
end
return count,aj
end
mappacks.MAP_REASON="needs the Map Pack"
mappacks.ASSET_REASON="needs the Asset Pack"
mappacks.NO_ASSETS_TOAST="This lobby has no Asset Pack - what needs its models is greyed"
function mappacks.owned_missing(id)
if OF.PACKS_HERE~=nil and OF.PACKS_HERE[id]then return false end
for _,owner in pairs(OF.PACK_OWNED or{})do
if owner==id then return true end
end
return false
end
function mappacks.lacks_assets()
local aw=cache.lacks or{}
cache.lacks=aw
if aw.assets==nil then aw.assets=mappacks.owned_missing("assets")end
return aw.assets
end
function mappacks.lacks_maps()
local ax=cache.lacks or{}
cache.lacks=ax
if ax.maps==nil then ax.maps=mappacks.owned_missing("core")end
return ax.maps
end
function mappacks.gone(place)
if place~=nil and place.hidden==true then return true end
if place==nil or not mappacks.lacks_maps()then return false end
local id=mappacks.pack_of(place.key)
if id==nil or id=="main"then return false end
return place.level==nil
end
function mappacks.is_pack_reason(text)
if type(text)~="string"then return false end
return text==OF.lang.t(mappacks.MAP_REASON)or text==OF.lang.t(mappacks.ASSET_REASON)
end
mappacks.ASSET_GATES={
["of_anim.lua"]="with: of_gm_lastspark.lua - Last Spark's carried items",
["of_arms.lua"]="with: of_gm_shooter.lua - the shooter rounds' guns (the lobby rifle is of_cheats')",
["of_ground.lua"]="shim: the hard mode's hazard sheet; asks mod_file_exists and draws nothing without the pack",
["of_panes.lua"]="ok: breakable glass stands only on a pack venue's layout (`layout.glass`); no pack, no venue, no pane",
["of_ball.lua"]="shim: the one ball over terrain for modes and props; each ball mode is gated itself",
["of_boardride.lua"]="shim: the board under a rider; drawn as nothing without the pack",
["of_cabinet.lua"]="a.forge",
["of_cabinet_bricks.lua"]="a.forge",
["of_cabinet_duel.lua"]="a.forge",
["of_cabinet_gleam.lua"]="a.palace",
["of_cabinet_neon.lua"]="a.forge",
["of_cabinet_prism.lua"]="a.palace",
["of_cabinet_snake.lua"]="a.forge",
["of_cabinet_volley.lua"]="a.palace",
["of_catapult.lua"]="a.forge",
["of_charbox.lua"]="shim: the character boxes' crate; the character change itself needs no model",
["of_cheats.lua"]="c.sniper c.warpgun",
["of_foes.lua"]="with: of_liorah.lua - the bosses' and the horde's bodies",
["of_gm_shellbattle.lua"]="ok: the moving arena pieces (of_ba_*) stand only on the Turbo Battle arenas, a pack's venues; without the Asset Pack none is spawned (no model id)",
["of_forge.lua"]="a.forge",
["of_forgebounce.lua"]="a.forge",
["of_forgecoins.lua"]="a.forge",
["of_forgehaz.lua"]="a.forge",
["of_forgereact.lua"]="a.forge",
["of_forgegizmo.lua"]="a.forge",
["of_forgetravel.lua"]="a.forge",
["of_forgerides.lua"]="a.forge",
["of_forgemount.lua"]="a.forge",
["of_forgephys.lua"]="a.forge",
["of_forgelook.lua"]="ok: a look's own actor falls back to the game's model (look.safe_model)",
["of_forgemaker.lua"]="a.forge",
["of_forgeplay.lua"]="a.forge",
["of_forgewithin.lua"]="a.forge",
["of_gadgets.lua"]="p.grapplehook p.crawlbomb p.flashbang p.boomerang p.suctionjar",
["of_gamemodes.lua"]="shim: the team flag token every flag mode shares",
["of_gm_balloonbrawl.lua"]="m.balloonbrawl",
["of_gm_beaconwar.lua"]="m.beaconwar",
["of_gm_skytumble.lua"]="m.skytumble",
["of_glassorb.lua"]="with: of_gm_skytumble.lua - the turning and rocking parts Sky Tumble spawns",
["of_gm_railhaul.lua"]="m.railhaul",
["of_gm_blastgrid.lua"]="m.blastgrid",
["of_gm_bumperballs.lua"]="m.bumperballs",
["of_gm_camohunt.lua"]="m.camohunt",
["of_gm_crookedhand.lua"]="m.crookedhand",
["of_gm_drumroll.lua"]="m.drumroll",
["of_gm_flood.lua"]="m.flood",
["of_gm_football.lua"]="m.football",
["of_gm_giltframe.lua"]="m.giltframe",
["of_gm_glassbridge.lua"]="m.glassbridge",
["of_gm_golf.lua"]="m.golf",
["of_gm_hotrope.lua"]="m.hotrope",
["of_gm_icehockey.lua"]="m.icehockey",
["of_gm_inkrelay.lua"]="m.inkrelay",
["of_gm_lastspark.lua"]="m.lastspark",
["of_gm_lasttile.lua"]="m.lasttile",
["of_gm_neonwake.lua"]="m.neonwake",
["of_gm_noodlebrawl.lua"]="m.noodlebrawl",
["of_gm_plankpanic.lua"]="m.plankpanic",
["of_gm_shellrace.lua"]="m.shellrace",
["of_gm_shooter.lua"]="m.shooter m.oitc m.gungame m.rocketarena m.laststanding m.ctf m.domination m.snd m.oneflag m.railhaul",
["of_gm_skyaces.lua"]="m.skyaces",
["of_gm_splitsecond.lua"]="m.splitsecond",
["of_gm_wallrush.lua"]="m.wallrush",
["of_gm_booksquirm.lua"]="m.booksquirm",
["of_gm_bombxing.lua"]="ok: the twelve gate pads (of_panel_arrows_geo) are drawn only when the model id resolves; without the Asset Pack the gates stand unmarked and the round plays the same",
["of_gm_swarmblaster.lua"]="m.swarmblaster",
["of_gm_teeter.lua"]="m.teeter",
["of_gm_tennis.lua"]="m.tennis",
["of_gm_tethertower.lua"]="m.tethertower",
["of_gm_turbosoccer.lua"]="m.turbosoccer",
["of_gm_volleyball.lua"]="m.volleyball",
["of_grips.lua"]="p.glider",
["of_gunship.lua"]="a.forge",
["of_hordeai.lua"]="m.horde",
["of_hordearms.lua"]="m.horde",
["of_hordedress.lua"]="m.horde",
["of_hordekinds.lua"]="m.horde",
["of_hordeshow.lua"]="m.horde",
["of_hzrimeholt.lua"]="m.horde",
["of_hzwarden.lua"]="m.horde",
["of_hzworld.lua"]="m.horde",
["of_kit.lua"]="p.bulletride p.drill",
["of_kitmore.lua"]="p.bunnyears",
["of_kitmove.lua"]="p.cape p.polevault p.ropespool",
["of_kitplus.lua"]="p.rewindwatch p.grapplevine p.rock p.bellsuit",
["of_koitems.lua"]="m.knockout",
["of_liorah.lua"]="a.forge",
["of_mech.lua"]="a.forge",
["of_spider.lua"]="a.forge",
["of_logic.lua"]="a.forge",
["of_markers.lua"]="shim: the ring slots under a player marker",
["of_mc_billiards.lua"]="a.palace",
["of_mc_bowling.lua"]="a.palace",
["of_mc_claw.lua"]="a.palace",
["of_mc_darts.lua"]="a.palace",
["of_mc_hoops.lua"]="a.palace",
["of_mc_prizes.lua"]="a.palace",
["of_mc_puck.lua"]="a.palace",
["of_mc_kicker.lua"]="a.palace",
["of_mc_rollball.lua"]="a.palace",
["of_modifiers.lua"]="shim: the over-the-shoulder cloud a view stands on",
["of_neonkit.lua"]="with: of_gm_neonwake.lua - the neon arenas",
["of_noodle.lua"]="with: of_gm_noodlebrawl.lua - Noodle Brawl's figures",
["of_palace.lua"]="a.palace",
["of_pets.lua"]="ok: a pet without its own actor walks as the game's own creature (pets.model_of)",
["of_pinball.lua"]="a.forge",
["of_powerups.lua"]="p.hammer p.ice p.pearl",
["of_reels.lua"]="a.palace",
["of_ring.lua"]="shim: the boundary ring of light every ring mode shares",
["of_scaler.lua"]="shim: the lava sheets a scaled course redraws",
["of_shellcart.lua"]="with: of_gm_shellrace.lua - Turbo Racer's cart",
["of_shootmove.lua"]="with: of_gm_shooter.lua - the shooter rounds' blades",
["of_skydome.lua"]="shim: the custom sky's dome and weather; the level's own sky stays",
["of_spawner.lua"]="a.forge",
["of_spray.lua"]="f.spray",
["of_stretch.lua"]="a.forge",
["of_tables.lua"]="a.palace",
["of_tg_bombdice.lua"]="a.palace",
["of_tg_baccarat.lua"]="a.palace",
["of_tg_gofish.lua"]="a.palace",
["of_tg_maexchen.lua"]="a.palace",
["of_tgdecks.lua"]="a.palace",
["of_tg_checkers.lua"]="a.palace",
["of_tg_chess.lua"]="a.palace",
["of_tg_dots.lua"]="a.palace",
["of_tg_fleet.lua"]="a.palace",
["of_tg_fivecard.lua"]="a.palace",
["of_tg_fourrow.lua"]="a.palace",
["of_tg_plankpanic.lua"]="a.palace",
["of_tg_holdem.lua"]="a.palace",
["of_tg_mancala.lua"]="a.palace",
["of_tg_memory.lua"]="a.palace",
["of_tg_mill.lua"]="a.palace",
["of_tg_reversi.lua"]="a.palace",
["of_tg_starwheel.lua"]="a.palace",
["of_tgdice.lua"]="a.palace",
["of_tg_toad21.lua"]="a.palace",
["of_tg_ttt.lua"]="a.palace",
["of_ttdraw.lua"]="a.palace",
["of_tank.lua"]="a.forge",
["of_molotov.lua"]="p.molotov",
["of_throws.lua"]="m.dodgeball",
["of_toys.lua"]="p.spikeegg p.eggtoss p.ribbonbeam",
["of_turbomodes.lua"]="m.breakthrough m.rimrush m.shellpuck",
["of_turncoatgear.lua"]="m.turncoat",
["of_venues.lua"]="shim: venue props belong to the Map Pack's maps; a venue the lobby has draws its own",
["of_warheads.lua"]="p.whirlwell",
["of_wpnanim.lua"]="with: of_gm_shooter.lua - the shooter rounds' guns in the hand",
}
mappacks.EXTRA_GATES={}
local R=nil
local function aW()
if R~=nil then return R end
R={}
for _,value in pairs(mappacks.ASSET_GATES)do
if not value:find(":")then
for key in value:gmatch("%S+")do R[key]=true end
end
end
for _,key in ipairs(mappacks.EXTRA_GATES)do R[key]=true end
return R
end
function mappacks.gating()
return mappacks.lacks_assets()
end
function mappacks.lock_reason(key)
if key==nil or not mappacks.lacks_assets()then return nil end
if aW()[key]then return mappacks.ASSET_REASON end
return nil
end
function mappacks.mode_says(mode)
if mode==nil or mode.key==nil then return nil end
local why=mappacks.lock_reason("m."..mode.key)
if why~=nil then return OF.lang.t(why)end
local G=OF.gamemodes
if G~=nil and G.pack_maps_missing~=nil and G.pack_maps_missing(mode.key)then
local nowhere=G.nowhere_to_play(mode.key)
if mappacks.is_pack_reason(nowhere)then return nowhere end
end
return nil
end
function mappacks.feature_says(key)
local why=mappacks.lock_reason(key)
return why~=nil and OF.lang.t(why)or nil
end
function mappacks.has(key)
local place=OF.util.asks(OF.arena,"find")and OF.arena.find(key)or nil
return place~=nil and place.level~=nil
end
function mappacks.pack_of(key)
local place=OF.util.asks(OF.arena,"find")and OF.arena.find(key)or nil
if place~=nil and place.pack~=nil then return place.pack end
if OF.PACK_OWNED~=nil and OF.PACK_OWNED["place:"..tostring(key)]~=nil then
return OF.PACK_OWNED["place:"..tostring(key)]
end
if place~=nil then return"main"end
return nil
end
function mappacks.missing(key)
if mappacks.has(key)then return nil end
local id=mappacks.pack_of(key)
local place=OF.util.asks(OF.arena,"find")and OF.arena.find(key)or nil
local name=place~=nil and place.name or tostring(key)
local title=mappacks.TITLES[id or""]
if title==nil then return name.." is not in this lobby"end
return name.." is in "..title..", which this lobby does not have"
end
function mappacks.list()
local out,reg,aX={},mappacks.registry(),{}
for _,entry in ipairs(mappacks.mods())do
local id=T(entry,reg)
if id~=nil then
local pack=reg~=nil and reg.packs[id]or nil
local a=adopted[id]
aX[id]=true
out[#out+1]={id=id,title=entry.name,version=entry.version or(pack and pack.version),
kind=pack~=nil and pack.kind or nil,
state=a~=nil and a.state or(pack~=nil and"waiting"or"files only"),
why=a~=nil and a.why or nil,places=a~=nil and a.places or 0,
models=a~=nil and a.models or 0}
end
end
if reg~=nil then
for _,aN in ipairs(type(reg.dups)=="table"and reg.dups or{})do
if type(aN)=="table"then
out[#out+1]={id=aN.id,title=ah(aN),version=aN.version,kind=aN.kind,
state="duplicate",places=0,models=0}
end
end
for _,id in ipairs(reg.order or{})do
if not aX[id]and type(reg.packs[id])=="table"then
aX[id]=true
local a=adopted[id]
out[#out+1]={id=id,title=tostring(reg.packs[id].title or id),version=reg.packs[id].version,
kind=reg.packs[id].kind,state=a~=nil and a.state or"waiting",
why=a~=nil and a.why or nil,places=a~=nil and a.places or 0,models=a~=nil and a.models or 0}
end
end
end
return out
end
local aE={
adopted="in use",waiting="loaded, not read yet",duplicate="in the lobby twice - not used",
["files only"]="its files are used",
}
function mappacks.pack_rows(panel)
local rows={}
local list=mappacks.list()
local aB,al=mappacks.lacks_maps(),mappacks.lacks_assets()
if#list==0 and not aB and not al then return rows end
table.insert(rows,panel.header_row(OF.lang.t("Oldfart's packs")))
for _,p in ipairs(list)do
local state=aE[p.state]or tostring(p.state)
if p.state=="refused"and p.why~=nil then
state=OF.lang.t("refused").." - "..(tostring(p.why):gsub("^@%s*",""))
end
local warn=p.state=="refused"or p.state=="duplicate"
local line=tostring(p.title or p.id)
if p.version~=nil and not line:find(tostring(p.version),1,true)then
line=line.."  v"..tostring(p.version)
end
table.insert(rows,panel.with_help(panel.with_right(
warn and panel.label_row(line,255,200,120)or panel.label_row(line),state),
warn and OF.lang.t("the host was told when the lobby opened; the first copy, or none, is used")
or OF.lang.t("a pack of this mod's: its version and whether this lobby uses it")))
if p.state=="adopted"and((p.places or 0)>0 or(p.models or 0)>0)then
table.insert(rows,panel.with_help(panel.label_row("   "..OF.lang.fill("@ map(s), @ model(s) handed over",
tostring(p.places or 0),tostring(p.models or 0))),
OF.lang.t("what the pack gave this mod when the lobby opened")))
end
end
if aB then
table.insert(rows,panel.with_help(panel.label_row(
OF.lang.t("No Map Pack: its maps are hidden, modes that need them are greyed"),255,200,120),
OF.lang.t("install Oldfart's Mod Menu Map Pack beside the mod menu to play them")))
end
if al then
table.insert(rows,panel.with_help(panel.label_row(
OF.lang.t("No Asset Pack: what spawns its models is greyed"),255,200,120),
OF.lang.t("install Oldfart's Mod Menu Asset Pack beside the mod menu for every model")))
end
return rows
end
function mappacks.music_rows()
local out,reg={},mappacks.registry()
if reg==nil then return out end
for _,id in ipairs(reg.order or{})do
local pack=reg.packs[id]
if adopted[id]~=nil and adopted[id].state=="adopted"and type(pack.music)=="table"then
for _,row in ipairs(pack.music)do
if type(row)=="table"and type(row.file)=="string"then
row.pack=id
out[#out+1]=row
end
end
end
end
return out
end
function mappacks.model(name)
local get=OF.shadowed~=nil and OF.shadowed.smlua_model_util_get_id or smlua_model_util_get_id
return get(name)
end
function mappacks.has_model(name)
return OF.MODEL_IDS~=nil and OF.MODEL_IDS[name]~=nil
end
local frames=0
local J=mappacks.handles or{}
mappacks.handles=J
local P={}
local aC=60
local aO=32
local function ab(path,stream)
return ae(path)..(stream and"#stream"or"#sample")
end
local function want(pack,item)
local reg=mappacks.registry()
if reg==nil then return false end
reg.want=type(reg.want)=="table"and reg.want or{}
for _,w in ipairs(reg.want)do
if w.pack==pack.id and w.key==item.key then return true end
end
item.pack=pack.id
reg.want[#reg.want+1]=item
return true
end
function mappacks.audio(path,stream)
path=ae(path)
local key=ab(path,stream)
local got=J[key]
if got then return got,"ready"end
if got==false then return nil,"failed"end
local owner=mappacks.owner_of(path)
if owner=="main"then
local aP=stream and audio_stream_load or audio_sample_load
local ok,aQ=false,nil
if type(aP)=="function"then ok,aQ=pcall(aP,path)end
J[key]=(ok and aQ)or false
return J[key]or nil,J[key]and"ready"or"failed"
end
if owner==nil or owner=="other"then return nil,"missing"end
local reg=mappacks.registry()
local pack=reg~=nil and reg.packs[owner]or nil
if type(pack)~="table"or not pack.serves or(adopted[owner]~=nil and adopted[owner].state~="adopted")then
return nil,"missing"
end
local ad=nil
if type(pack.audio)=="table"then ad=pack.audio[key]end
if ad then
J[key]=ad
return ad,"ready"
end
if ad==false then
J[key]=false
return nil,"failed"
end
want(pack,{key=key,path=path,stream=stream==true})
return nil,"pending"
end
function mappacks.prefetch(paths,stream)
for _,path in ipairs(paths or{})do mappacks.audio(path,stream)end
end
local aG=setmetatable({},{__mode="k"})
local early={}
mappacks.EARLY_PER_FRAME=4
local function aH()
local n=0
while#early>0 and n<mappacks.EARLY_PER_FRAME do
local path=table.remove(early,1)
if J[ab(path,false)]==nil then
mappacks.audio(path,false)
n=n+1
end
end
end
mappacks.PREFETCH_AGAIN=150
function mappacks.prefetch_rows(rows)
if type(rows)~="table"then return false end
if OF.output_muted~=nil and OF.output_muted("start")then return false end
local now=frames or 0
local aI=aG[rows]
if aI==true or(aI~=nil and now-aI<mappacks.PREFETCH_AGAIN and now>=aI)then return false end
local missing=false
local function a5(path)
if type(path)=="string"and path:sub(1,6)=="sound/"then
if J[ab(path,false)]~=nil then return end
if mappacks.owner_of(path)=="main"then
early[#early+1]=path
return
end
local _,state=mappacks.audio(path,false)
if state=="missing"then missing=true end
end
end
for _,row in pairs(rows)do
if type(row)=="table"and row.file==nil then
for _,take in ipairs(row)do a5(take)end
else
a5(type(row)=="table"and row.file or row)
end
end
aG[rows]=missing and now or true
return true
end
function mappacks.play(path,pos,volume)
local aR,state=mappacks.audio(path,false)
if aR~=nil and type(audio_sample_play)=="function"then
return(pcall(audio_sample_play,aR,pos or gMarioStates[0].pos,volume or 1))
end
if state~="pending"or#P>=aO then return false end
P[#P+1]={path=path,x=pos and pos.x,y=pos and pos.y,z=pos and pos.z,
volume=volume or 1,left=aC}
return true
end
function mappacks.sequence(name,seq,bank,volume)
if type(name)~="string"or(seq~=nil and type(seq)~="number")then return"missing"end
local owner=mappacks.owner_of("sound/"..name..".m64")
local reg=mappacks.registry()
local pack=(owner~=nil and reg~=nil)and reg.packs[owner]or nil
if type(pack)~="table"or not pack.serves or(adopted[owner]~=nil and adopted[owner].state~="adopted")then
return"missing"
end
local key="seq:"..(seq or"new")..":"..name
if type(pack.audio)=="table"and pack.audio[key]~=nil then
local got=pack.audio[key]
if not got then return"failed"end
return"ready",type(got)=="number"and got or seq
end
want(pack,{key=key,seq=seq,alloc=seq==nil or nil,bank=bank or 37,
volume=volume or 75,name=name})
return"pending"
end
function mappacks.sequence_forget(name)
local reg=mappacks.registry()
if reg==nil or type(name)~="string"then return end
local a0=":"..name
for _,pack in pairs(reg.packs)do
if type(pack)=="table"and type(pack.audio)=="table"then
for key in pairs(pack.audio)do
if type(key)=="string"and key:sub(1,4)=="seq:"and key:sub(-#a0)==a0 then
pack.audio[key]=nil
end
end
end
end
end
function mappacks.mod_name(id)
local reg=mappacks.registry()
for _,entry in ipairs(mappacks.mods())do
if T(entry,reg)==id then return entry.name end
end
return nil
end
local function a1()
if#P==0 then return end
local keep={}
for _,d in ipairs(P)do
local aS,state=mappacks.audio(d.path,false)
if aS~=nil then
local pos=gMarioStates[0].pos
if d.x~=nil then pos={x=d.x,y=d.y,z=d.z}end
if type(audio_sample_play)=="function"then pcall(audio_sample_play,aS,pos,d.volume)end
elseif state=="pending"then
d.left=d.left-1
if d.left>0 then keep[#keep+1]=d end
end
end
P=keep
end
local function aD()
if OF.notify==nil or OF.notify.show==nil then return end
if type(network_is_server)~="function"or not network_is_server()then return end
for _,p in ipairs(mappacks.problems)do
if not p.shown then
p.shown=true
OF.notify.show(p.text,"warn",8,p.title)
return
end
end
end
hook_event(HOOK_UPDATE,function()
aH()
a1()
frames=frames+1
if frames%30==0 then aD()end
end)
function mappacks.ready()return true end
