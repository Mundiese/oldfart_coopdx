OF=OF or{}
OF.forgelook=OF.forgelook or{}
local G=OF.forgelook
G.KEY="ofForgeLook"G.ROW=5+1+3
G.MAX=math.floor((256+1)/(G.ROW+1))
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)if not ok then return nil end
return result
end
G.cache=nil
function G.list()
local F,S=OF.forge,OF.spawner
local aa=F~=nil and F.CATEGORIES or nil
if G.cache~=nil and G.cacheFor==aa then return G.cache end
local out,al={},{}for _,shelf in ipairs(aa or{})do
if not shelf.hidden then
for _,key in ipairs(shelf.keys or{})do
local row=S~=nil and S.find~=nil and S.find(key)or nil
local model=row~=nil and row.model or nil
if type(model)=="number"and model>0 and model~=E_MODEL_NONE
and model~=E_MODEL_ERROR_MODEL and not al[model]and not al[key]then
al[model],al[key]=true,true
out[#out+1]={key=key,name=row.name or key,model=model,shelf=shelf.name,index=#out+1}end
end
end
end
G.cache,G.cacheFor=out,aa
G.byKey={}for _,e in ipairs(out)do G.byKey[e.key]=e end
return out
end
function G.by_key(key)G.list()return G.byKey~=nil and G.byKey[key]or nil
end
G.TWINS={{"E_MODEL_BBH_TILTING_FLOOR_PLATFORM","of_lk_bbh_tilting_floor_platform_geo"},{"E_MODEL_BBH_TUMBLING_PLATFORM","of_lk_bbh_tumbling_platform_geo"},{"E_MODEL_BBH_TUMBLING_PLATFORM_PART","of_lk_bbh_tumbling_platform_part_geo"},{"E_MODEL_BETA_BOO_KEY","of_lk_beta_boo_key_geo"},{"E_MODEL_BIG_CHILL_BULLY","of_lk_big_chill_bully_geo"},{"E_MODEL_BITDW_FERRIS_WHEEL_AXLE","of_lk_bitdw_ferris_wheel_axle_geo"},{"E_MODEL_BITDW_SEESAW_PLATFORM","of_lk_bitdw_seesaw_platform_geo"},{"E_MODEL_BITFS_BLUE_POLE","of_lk_bitfs_blue_pole_geo"},{"E_MODEL_BITFS_SEESAW_PLATFORM","of_lk_bitfs_seesaw_platform_geo"},{"E_MODEL_BITFS_SINKING_CAGE_PLATFORM","of_lk_bitfs_sinking_cage_platform_geo"},{"E_MODEL_BITFS_SINKING_PLATFORMS","of_lk_bitfs_sinking_platforms_geo"},{"E_MODEL_BITFS_STRETCHING_PLATFORMS","of_lk_bitfs_stretching_platforms_geo"},{"E_MODEL_BITS_BLUE_PLATFORM","of_lk_bits_blue_platform_geo"},{"E_MODEL_BITS_OCTAGONAL_PLATFORM","of_lk_bits_octagonal_platform_geo"},{"E_MODEL_BITS_SEESAW_PLATFORM","of_lk_bits_seesaw_platform_geo"},{"E_MODEL_BITS_TILTING_W_PLATFORM","of_lk_bits_tilting_w_platform_geo"},{"E_MODEL_BITS_WARP_PIPE","of_lk_bits_warp_pipe_geo"},{"E_MODEL_BOB_SEESAW_PLATFORM","of_lk_bob_seesaw_platform_geo"},{"E_MODEL_BOOKEND","of_lk_bookend_geo"},{"E_MODEL_BOWSER_2_TILTING_ARENA","of_lk_bowser_2_tilting_arena_geo"},{"E_MODEL_BOWSER_WAVE","of_lk_bowser_wave_geo"},{"E_MODEL_BUBBA","of_lk_bubba_geo"},{"E_MODEL_CAP_SWITCH","of_lk_cap_switch_geo"},{"E_MODEL_CASTLE_BOWSER_TRAP","of_lk_castle_bowser_trap_geo"},{"E_MODEL_CHILL_BULLY","of_lk_chill_bully_geo"},{"E_MODEL_CLAM_SHELL","of_lk_clam_shell_geo"},{"E_MODEL_DDD_POLE","of_lk_ddd_pole_geo"},{"E_MODEL_ENEMY_LAKITU","of_lk_enemy_lakitu_geo"},{"E_MODEL_HMC_ELEVATOR_PLATFORM","of_lk_hmc_elevator_platform_geo"},{"E_MODEL_HMC_ROLLING_ROCK","of_lk_hmc_rolling_rock_geo"},{"E_MODEL_JRB_FALLING_PILLAR","of_lk_jrb_falling_pillar_geo"},{"E_MODEL_JRB_FLOATING_PLATFORM","of_lk_jrb_floating_platform_geo"},{"E_MODEL_LLL_MOVING_OCTAGONAL_MESH_PLATFORM","of_lk_lll_moving_octagonal_mesh_platform_geo"},{"E_MODEL_LLL_ROLLING_LOG","of_lk_lll_rolling_log_geo"},{"E_MODEL_LLL_ROTATING_BLOCK_FIRE_BARS","of_lk_lll_rotating_block_fire_bars_geo"},{"E_MODEL_LLL_ROTATING_HEXAGONAL_RING","of_lk_lll_rotating_hexagonal_ring_geo"},{"E_MODEL_LLL_SINKING_ROCK_BLOCK","of_lk_lll_sinking_rock_block_geo"},{"E_MODEL_LLL_TILTING_SQUARE_PLATFORM","of_lk_lll_tilting_square_platform_geo"},{"E_MODEL_METALLIC_BALL","of_lk_metallic_ball_geo"},{"E_MODEL_MR_I","of_lk_mr_i_geo"},{"E_MODEL_MR_I_IRIS","of_lk_mr_i_iris_geo"},{"E_MODEL_POKEY_BODY_PART","of_lk_pokey_body_part_geo"},{"E_MODEL_RR_DONUT_PLATFORM","of_lk_rr_donut_platform_geo"},{"E_MODEL_RR_ELEVATOR_PLATFORM","of_lk_rr_elevator_platform_geo"},{"E_MODEL_RR_OCTAGONAL_PLATFORM","of_lk_rr_octagonal_platform_geo"},{"E_MODEL_RR_ROTATING_BRIDGE_PLATFORM","of_lk_rr_rotating_bridge_platform_geo"},{"E_MODEL_RR_SEESAW_PLATFORM","of_lk_rr_seesaw_platform_geo"},{"E_MODEL_RR_SWINGING_PLATFORM","of_lk_rr_swinging_platform_geo"},{"E_MODEL_SL_SNOW_TRIANGLE","of_lk_sl_snow_triangle_geo"},{"E_MODEL_SPINY_BALL","of_lk_spiny_ball_geo"},{"E_MODEL_SSL_GRINDEL","of_lk_ssl_grindel_geo"},{"E_MODEL_SSL_MOVING_PYRAMID_WALL","of_lk_ssl_moving_pyramid_wall_geo"},{"E_MODEL_SSL_SPINDEL","of_lk_ssl_spindel_geo"},{"E_MODEL_TREASURE_CHEST_BASE","of_lk_treasure_chest_base_geo"},{"E_MODEL_TTC_CLOCK_HAND","of_lk_ttc_clock_hand_geo"},{"E_MODEL_TTC_ELEVATOR_PLATFORM","of_lk_ttc_elevator_platform_geo"},{"E_MODEL_TTC_LARGE_GEAR","of_lk_ttc_large_gear_geo"},{"E_MODEL_TTC_LARGE_TREADMILL","of_lk_ttc_large_treadmill_geo"},{"E_MODEL_TTC_PENDULUM","of_lk_ttc_pendulum_geo"},{"E_MODEL_TTC_PIT_BLOCK","of_lk_ttc_pit_block_geo"},{"E_MODEL_TTC_PIT_BLOCK_UNUSED","of_lk_ttc_pit_block_unused_geo"},{"E_MODEL_TTC_PUSH_BLOCK","of_lk_ttc_push_block_geo"},{"E_MODEL_TTC_ROTATING_CUBE","of_lk_ttc_rotating_cube_geo"},{"E_MODEL_TTC_ROTATING_HEXAGON","of_lk_ttc_rotating_hexagon_geo"},{"E_MODEL_TTC_ROTATING_PRISM","of_lk_ttc_rotating_prism_geo"},{"E_MODEL_TTC_ROTATING_TRIANGLE","of_lk_ttc_rotating_triangle_geo"},{"E_MODEL_TTC_SMALL_GEAR","of_lk_ttc_small_gear_geo"},{"E_MODEL_TTC_SMALL_TREADMILL","of_lk_ttc_small_treadmill_geo"},{"E_MODEL_TTC_SPINNER","of_lk_ttc_spinner_geo"},{"E_MODEL_TTM_ROLLING_LOG","of_lk_ttm_rolling_log_geo"},{"E_MODEL_TWEESTER","of_lk_tweester_geo"},{"E_MODEL_UNAGI","of_lk_unagi_geo"},{"E_MODEL_WATER_BOMB","of_lk_water_bomb_geo"},{"E_MODEL_WDW_ARROW_LIFT","of_lk_wdw_arrow_lift_geo"},{"E_MODEL_WDW_SQUARE_FLOATING_PLATFORM","of_lk_wdw_square_floating_platform_geo"},{"E_MODEL_WF_KICKABLE_BOARD","of_lk_wf_kickable_board_geo"},{"E_MODEL_WIGGLER_BODY","of_lk_wiggler_body_geo"},{"E_MODEL_YELLOW_SPHERE","of_lk_yellow_sphere_geo"},}
local J=nil
function G.safe_model(model)if type(model)~="number"then return model end
if J==nil then
J={}
local function own(name)
local id=OF.util.optional("smlua_model_util_get_id",nil,name)if type(id)~="number"or(E_MODEL_ERROR_MODEL~=nil and id==E_MODEL_ERROR_MODEL)then return nil end
return id
end
for _,row in ipairs(G.TWINS or{})do
local e=_G[row[1]]if type(e)=="number"and J[e]==nil then J[e]=own(row[2])or false end
end
local aC=OF.pets
if aC~=nil and type(aC.CATALOGUE)=="table"and type(aC.own_geo)=="function"then
for _,entry in ipairs(aC.CATALOGUE)do
if type(entry.model)=="number"and not J[entry.model]then
J[entry.model]=own(aC.own_geo(entry))or J[entry.model]or false
end
end
end
end
local t=J[model]return t or model
end
function G.base_model(o)return OF.util.optional("obj_get_model_id_extended",nil,o)end
function G.target_entry(o)if o==nil then return nil,"Nothing at the cursor to dress."end
local S=OF.spawner
if S~=nil and S.BLOCK~=nil and OF.util.optional("obj_has_behavior_id",0,o,S.BLOCK)~=0 then
return nil,"A block's look is its texture - the Paint tool changes it."end
if(tonumber(o.oSyncID)or 0)==0 then
return nil,"That one is not on every screen, so its look cannot change."end
local base=G.base_model(o)if base==nil or base==E_MODEL_NONE or base==0 then
return nil,"That one draws itself - it has no model to swap."end
if not OF.util.asks(OF.forge,"look_entry")then return nil,"The Forge is not loaded."end
return OF.forge.look_entry(o)end
function G.count()
local n=0
for _,entry in ipairs((OF.forge or{}).placed or{})do
if entry.look~=nil and entry.object~=nil and entry.object.activeFlags~=0 then n=n+1 end
end
return n
end
local function ae()
local aF=OF.groups
if aF~=nil and type(aF.free_here)=="function"and not aF.free_here()then return true end
local F=OF.forge
return F~=nil and type(F.room_is_held)=="function"and F.room_is_held()==true
end
G.ALLOW_KEY="ofFkLook"G.ALLOW_SETTING="forge_looks"
function G.allowed()if OF.util.is_host()then return OF.util.stored(G.ALLOW_SETTING,"1")~="0"end
local aD=OF.util.local_from_global(0)
local row=aD~=nil and gPlayerSyncTable[aD]or nil
return row==nil or row[G.ALLOW_KEY]~="0"end
function G.set_allowed(on)if not OF.util.is_host()then return false,"Only the host sets this."end
OF.util.store(G.ALLOW_SETTING,on and"1"or"0")
OF.util.publish_row(0,G.ALLOW_KEY,on and"1"or"0")return true,on and"Builders may change looks"or"Only the host changes looks now"end
hook_event(HOOK_ON_MODS_LOADED,function()if OF.util.is_host()then OF.util.publish_row(0,G.ALLOW_KEY,G.allowed()and"1"or"0")end
end,{group="FREE"})
function G.set(o,key,ap)if not OF.perms.can("spawn_object")then return false,"Your rank cannot do that.","spawn_object"end
if not OF.util.is_host()and not G.allowed()then return false,"The host has turned look changes off."end
if ae()then return false,"A round holds the lobby - looks wait until it is over."end
local entry,why=G.target_entry(o)if entry==nil then return false,why end
if key==nil or key==""or key==entry.key then
if entry.look==nil then return false,"It already wears its own look."end
if not ap and OF.util.asks(OF.forge,"remember_look")then OF.forge.remember_look(o,entry.look,nil)end
entry.look=nil
G.publish()G.apply()
OF.sounds.ui("back",OF.sounds.BACK)return true,"Back to its own look"end
local e=G.by_key(key)if e==nil then return false,"No such look."end
if entry.look==nil and G.count()>=G.MAX then
return false,OF.lang.fill("@ things in looks is the most one builder can show - give one its own back first",tostring(G.MAX))end
if not ap and OF.util.asks(OF.forge,"remember_look")then OF.forge.remember_look(o,entry.look,e.key)end
entry.look=e.key
G.publish()G.apply()
OF.sounds.ui("select",OF.sounds.PICK)
local own=OF.spawner.find(entry.key)return true,OF.lang.fill("Looks like @, acts like @",OF.lang.t(e.name),
OF.lang.t(own~=nil and own.name or entry.key or""))end
function G.publish()
local rows={}for _,entry in ipairs((OF.forge or{}).placed or{})do
local o=entry.object
local e=entry.look~=nil and G.by_key(entry.look)or nil
if e~=nil and o~=nil and o.activeFlags~=0 and(tonumber(o.oSyncID)or 0)~=0 then
rows[#rows+1]=tostring(o.oSyncID)..":"..tostring(e.index)end
end
local aq,used=OF.util.pack_rows(rows)G.lastText=aq
return OF.util.publish_row(0,G.KEY,aq),#rows-used
end
G.recs={}
local function O()return GRAPH_RENDER_INVISIBLE or 0x10 end
local function X(o,on)
local ab=o~=nil and o.header~=nil and o.header.gfx~=nil and o.header.gfx.node or nil
if ab==nil then return end
local has=OF.util.has_flag(ab.flags or 0,O())if on and not has then ab.flags=(ab.flags or 0)+O()end
if not on and has then ab.flags=ab.flags-O()end
end
local function am(U)if U==nil then return end
if U.o~=nil then
if OF.util.owns(U.o)then OF.util.optional("obj_mark_for_deletion",nil,U.o)end
U.o=nil
end
local t=U.target
if U.hid and t~=nil and t.activeFlags~=0 and(tonumber(t.oSyncID)or 0)==U.id then X(t,false)end
U.hid=false
G.recs[U.id]=nil
end
G.drop=am
function G.follow(ay)
local t,o=ay.target,ay.o
local av=t.header~=nil and t.header.gfx or nil
local sx,sy,sz=1,1,1
if av~=nil and av.scale~=nil then sx,sy,sz=av.scale.x or 1,av.scale.y or 1,av.scale.z or 1 end
local k=1
o.oPosX,o.oPosY,o.oPosZ=t.oPosX,t.oPosY,t.oPosZ
o.oFaceAnglePitch,o.oFaceAngleYaw,o.oFaceAngleRoll=t.oFaceAnglePitch,t.oFaceAngleYaw,t.oFaceAngleRoll
OF.util.optional("obj_scale_xyz",nil,o,sx*k,sy*k,sz*k)X(t,true)ay.hid=true
end
local function ag(o)if o==nil then return end
o.oFlags=OF.util.add_flag(tonumber(o.oFlags)or 0,OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE or 0)o.oOpacity=255
o.oIntangibleTimer=-1
o.oInteractType=0
end
local function ah(o)
local ak=G.recs[math.floor(tonumber(o.oBehParams)or-1)]if ak==nil or ak.o~=o then
OF.util.optional("obj_mark_for_deletion",nil,o)return
end
local t=ak.target
if t==nil or t.activeFlags==0 or(tonumber(t.oSyncID)or 0)~=ak.id then
am(ak)return
end
G.follow(ak)end
G.BHV=at_load("hook_behavior",nil,OBJ_LIST_DEFAULT or 4,false,ag,ah,"of forge look")
local function ax(P)
local t=P.target
local ad=G.safe_model(P.model)P.draw=ad
if ad==P.model and OF.util.asks(OF.slots,"safe")and not OF.slots.safe(P.model)then
P.refused=true
return false
end
local o=OF.util.asks(OF.slots,"spawn_non_sync")and OF.slots.spawn_non_sync(G.BHV,ad,t.oPosX,t.oPosY,t.oPosZ,nil)or nil
if o==nil then return false end
local got=OF.util.optional("obj_get_model_id_extended",nil,o)if got~=nil and got~=ad and got==E_MODEL_ERROR_MODEL
and OF.util.optional("obj_has_model_extended",1,o,E_MODEL_ERROR_MODEL)==0 then
got=ad
end
if got~=nil and got~=ad then
OF.util.optional("obj_mark_for_deletion",nil,o)P.refused=true
G.refusedHere=(G.refusedHere or 0)+1
return false
end
P.o=o
o.oBehParams=P.id
if OF.util.asks(OF.forge,"dress_like_pet")then OF.forge.dress_like_pet(o,P.model)end
G.follow(P)return true
end
G.dress=ax
G.walks=0
local ao={}
local split={}
function G.apply()if G.BHV==nil then return false end
local F=OF.forge
if G.lastText~=nil and G.lastText~=""then
G.publish()end
local list=G.list()
local want={}
local index=nil
for i=0,(MAX_PLAYERS or 16)-1 do
local row=gPlayerSyncTable[i]
local R=row~=nil and row[G.KEY]or nil
if type(R)=="string"and R~=""and(F==nil or type(F.seat_rows_here)~="function"or F.seat_rows_here(i))then
local ai=split[i]if ai==nil or ai.text~=R then
local rows={}for id,aG in string.gmatch(R,"(%d+):(%d+)")do rows[#rows+1]={tonumber(id),tonumber(aG)}end
ai={text=R,rows=rows}split[i]=ai
end
for _,r in ipairs(ai.rows)do
if list[r[2]]~=nil then want[r[1]]=r[2]end
end
end
end
for id,li in pairs(want)do
local N=G.recs[id]
local o=ao[id]if o==nil or o.activeFlags==0 or(tonumber(o.oSyncID)or 0)~=id then
if index==nil and F~=nil and type(F.level_by_sync_id)=="function"then
index=F.level_by_sync_id()G.walks=G.walks+1
end
o=index~=nil and index[id]or nil
ao[id]=o
end
local az=N~=nil and N.o~=nil
and(not OF.util.owns(N.o)or(tonumber(N.o.oBehParams)or-1)~=N.id)if az then N.o=nil end
if N~=nil and(az or N.li~=li or N.target~=o or(N.o==nil and not N.refused))then
am(N)N=nil
end
if N==nil and o~=nil then
local e=list[li]N={id=id,target=o,li=li,model=e.model,base=G.base_model(o)}G.recs[id]=N
ax(N)end
end
for id,aE in pairs(G.recs)do
if want[id]==nil then am(aE)end
end
return true
end
function G.worn(o)if o==nil then return nil end
local aA=G.recs[tonumber(o.oSyncID)or-1]if aA==nil or aA.target~=o then return nil end
return G.list()[aA.li]end
function G.forget()G.recs={}ao,split={},{}end
G.target=nil
function G.aimed(m)
local F=OF.forge
if F==nil or type(F.sighted)~="function"then return nil end
local o=F.sighted(m or gMarioStates[0],true)return o
end
function G.open_page(o)
local aB=OF.panel
if aB==nil or type(aB.show)~="function"then return false,"The mod menu is not loaded."end
local entry,why=G.target_entry(o)if entry==nil then return false,why end
G.target=o
if not aB.open then aB.show()end
if not aB.open then return false end
if OF.pickgrid~=nil then
OF.pickgrid.fromGame=true
OF.pickgrid.S=nil
end
aB.go("forgelook")return true
end
function G.input(m,input)if OF.util.has_flag(input.down,L_TRIG)then return false end
if input.pressed(B_BUTTON)then
OF.util.report(G.open_page(G.aimed(m)))
OF.input.take(m,B_BUTTON)return true
end
if OF.util.asks(OF.forge,"x_pressed")and OF.forge.x_pressed(m)then
OF.util.report(G.set(G.aimed(m),nil))
OF.input.take(m,X_BUTTON or 0x0040)return true
end
return false
end
function G.legend()
local o=G.aimed(gMarioStates[0])
local e=G.worn(o)
local line=e~=nil and OF.lang.fill("Look  -  B: another model (it looks like @)   X: its own look",OF.lang.t(e.name))or OF.lang.t("Look  -  B: the model the thing at the cursor wears")return line,OF.lang.fill("@ of @ looks shown   hitbox and behaviour stay its own",tostring(G.count()),tostring(G.MAX))end
function G.build_page(panel)
local rows={}
local o=G.target
local entry=o~=nil and o.activeFlags~=0 and G.target_entry(o)or nil
if entry==nil then
table.insert(rows,panel.info_row(OF.lang.t("Aim at a thing with the Look tool and press B"),
OF.lang.t("the grid shows the models it can wear")))table.insert(rows,panel.back_row())return rows
end
local own=OF.spawner.find(entry.key)
local T=OF.lang.t(own~=nil and own.name or entry.key or"")
local aj=entry.look~=nil and G.by_key(entry.look)or nil
table.insert(rows,panel.with_right(panel.header_row(OF.lang.t("Its own look")),aj~=nil and OF.lang.fill("looks like @",OF.lang.t(aj.name))or T))
local aw=panel.with_help(panel.gated_row("spawn_object",T,255,255,255,function()
OF.util.report(G.set(o,nil))if not(OF.util.asks(OF.pickgrid,"close_from_game")and OF.pickgrid.close_from_game())then panel.close()end
end),OF.lang.t("back to the model it was put down with"))aw.pickCell={key=entry.key,name=T,here=aj==nil}table.insert(rows,aw)
local shelf=nil
for _,e in ipairs(G.list())do
if e.shelf~=shelf then
shelf=e.shelf
table.insert(rows,panel.header_row(OF.lang.t(shelf or"")))end
local key=e.key
local r=panel.with_help(panel.gated_row("spawn_object",OF.lang.t(e.name),255,255,255,function()
OF.util.report(G.set(o,key))if not(OF.util.asks(OF.pickgrid,"close_from_game")and OF.pickgrid.close_from_game())then panel.close()end
end),OF.lang.fill("looks like this, acts like @",T))r.pickCell={key=key,name=OF.lang.t(e.name),here=aj~=nil and aj.key==key}table.insert(rows,r)end
table.insert(rows,panel.back_row())return rows
end
function G.more_rows(panel,rows)table.insert(rows,panel.with_right(panel.header_row(OF.lang.t("Looks")),
OF.lang.fill("@ of @",tostring(G.count()),tostring(G.MAX))))table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("The look of the thing at the cursor..."),255,255,255,function()
OF.util.report(G.open_page(G.aimed(gMarioStates[0])))end),OF.lang.t("the models it can wear - its hitbox and what it does stay its own")))table.insert(rows,panel.with_help(panel.gated_row("spawn_object",
OF.lang.t("Every look back to its own"),255,200,140,function()
local n=0
for _,entry in ipairs(OF.forge.placed or{})do
if entry.look~=nil then entry.look,n=nil,n+1 end
end
G.publish()G.apply()
OF.notify.show("@ thing(s) back in their own look","info",3,n)end),OF.lang.t("your things only; the Look tool in game does one")))end
hook_event(HOOK_ON_LEVEL_INIT,function()G.forget()end,{group="FREE"})if OF.forge~=nil then
OF.forge.look_input=G.input
OF.forge.look_legend=G.legend
end
function G.ready()return G.BHV~=nil and type(G.apply)=="function"end
