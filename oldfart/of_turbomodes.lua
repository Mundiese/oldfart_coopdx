OF=OF or{}
local O=OF.turbosoccer
local P=OF.sscar
if O==nil or O.mode==nil or P==nil or P.KINDS==nil then return end
local N={}
OF.turbomodes=N
local aa="playing"
local function J()
return OF.util.asks(OF.util,"is_host")and OF.util.is_host()
end
N.GEOS={
tileRed="of_bt_tile_red_geo",tileBlue="of_bt_tile_blue_geo",
crackRed="of_bt_crack_red_geo",crackBlue="of_bt_crack_blue_geo",
tileOpen="of_bt_tile_open_geo",
puck="of_sp_puck_geo",
}
if OF.ball~=nil and OF.ball.LOOKS~=nil then
OF.ball.LOOKS.bt0={geo="of_ball_bt0_geo",radius=100}
for _,ad in ipairs({"red","blue"})do
for level=1,3 do
OF.ball.LOOKS["bt"..ad..level]={geo="of_ball_bt_"..ad..level.."_geo",radius=100}
end
end
OF.ball.LOOKS.rim={geo="of_ball_rim_geo",radius=100}
end
if OF.ball~=nil and type(OF.ball.resolve_at_load)=="function"then
local list={}
for _,geo in pairs(N.GEOS)do list[#list+1]=geo end
for _,L in pairs({"bt0","btred1","btred2","btred3","btblue1","btblue2","btblue3","rim"})do
if OF.ball.LOOKS[L]~=nil then list[#list+1]=OF.ball.LOOKS[L].geo end
end
table.sort(list)
OF.ball.resolve_at_load(list)
end
local G={
key="breakthrough",
TILES_KEY="ofM_BtTiles",
HIT_MIN=500,
CHARGE={2500,11000},
DOWN_MIN=250,
GAP_TICKS=12,
BOOST_REGEN=8,
gateDoors="of_shatterdome_bake_x_bt_gatedoors",
floorDress="of_shatterdome_bake_x_bt_floor",
}
O.VARIANTS.breakthrough=G
G.tiles={}
G.level,G.owner,G.force=1,0,0
G.seq,G.text,G.lastBreak=0,nil,-100
G.drawn={}
G.heardTiles={}
local NT=P.TILE_PER_SIDE*2
function G.reset_floor(side)
local list=P.tile_list()
for i=1,NT do
if side==nil or list[i].side==side then G.tiles[i]=0 end
end
end
G.reset_floor()
function G.pack()
local digits={}
for i=1,NT do digits[i]=tostring(G.tiles[i]or 0)end
return string.format("%.0f %.0f %.0f %.0f|%s",G.seq,G.level,G.owner,math.floor(G.force),
table.concat(digits))
end
function G.publish()
G.seq=G.seq+1
G.text=G.pack()
OF.util.publish(G.TILES_KEY,G.text)
end
function G.read()
local text=gGlobalSyncTable[G.TILES_KEY]
if type(text)~="string"or text==G.heardText then return nil end
G.heardText=text
local ae,digits=text:match("^([^|]*)|(%d*)$")
if ae==nil then return nil end
local w={}
for v in ae:gmatch("%S+")do w[#w+1]=tonumber(v)or 0 end
if not J()then
G.seq,G.level,G.owner,G.force=w[1]or 0,w[2]or 1,w[3]or 0,w[4]or 0
end
local T={}
for i=1,NT do
local v=tonumber(digits:sub(i,i))or 0
if not J()then G.tiles[i]=v end
if v>(G.heardTiles[i]or 0)then T[#T+1]=i end
G.heardTiles[i]=v
end
return T
end
function G.level_of(force)
if force>=G.CHARGE[2]then return 3 end
if force>=G.CHARGE[1]then return 2 end
return 1
end
function G.on_touch(gi,side,dv)
if not J()then return end
local changed=false
if dv>=G.HIT_MIN then
G.force=G.force+dv
local level=G.level_of(G.force)
if level~=G.level then G.level,changed=level,true end
end
if side~=G.owner then G.owner,changed=side,true end
if changed then G.publish()end
end
function G.land(A,b,am)
if b~=O.ball_now()or am<G.DOWN_MIN or G.owner==0 then return end
local step=b.step or 0
if step<G.lastBreak then G.lastBreak=-100 end
if step-G.lastBreak<=G.GAP_TICKS then return end
local i=P.tile_at(b.x,b.z)
if i==nil then return end
local t=P.tile_list()[i]
if t.side~=-G.owner then return end
if G.tiles[i]==2 then return end
G.lastBreak=step
for _,j in ipairs(P.tiles_round(i,G.level-1))do
if(G.tiles[j]or 0)<2 then G.tiles[j]=(G.tiles[j]or 0)+1 end
end
G.level,G.force=1,0
G.publish()
end
function G.field(A,host)
A.tileState=G.tiles
A.onLand=host and G.land or nil
end
function G.on_start()
G.level,G.owner,G.force,G.lastBreak=1,0,0,-100
G.heardText,G.heardTiles,G.started=nil,{},false
G.reset_floor()
if J()then G.publish()end
end
function G.on_kick(s)
if J()and(G.owner~=0 or G.level~=1)then
G.level,G.owner,G.force=1,0,0
G.publish()
end
end
function G.on_goal(side)
if not J()then return end
G.reset_floor(side)
G.level,G.owner,G.force=1,0,0
G.publish()
end
function G.cleanup(host)
for i=1,NT do
if G.drawn[i]~=nil then OF.gamemodes.hide_token("btTile"..i)end
end
G.drawn={}
G.heardText,G.heardTiles,G.started=nil,{},false
G.reset_floor()
G.level,G.owner,G.force=1,0,0
if host then OF.util.publish(G.TILES_KEY,nil)end
end
function G.car_tick(c,dt)
if O.boost_rule()=="normal"then c.boost=math.min(P.BOOST_MAX,(c.boost or 0)+G.BOOST_REGEN*dt)end
end
function G.geo_of(i)
local t=P.tile_list()[i]
local ab=G.tiles[i]or 0
if ab>=2 then return N.GEOS.tileOpen end
local red=t.side<0
if ab==1 then return red and N.GEOS.crackRed or N.GEOS.crackBlue end
return red and N.GEOS.tileRed or N.GEOS.tileBlue
end
function G.scenery(phase,frame)
if OF.util.asks(OF.venues,"dress_gate")and OF.venues.dressed(G.floorDress)then
OF.venues.dress_gate(nil,{G.floorDress})
end
local U=G.read()
local list=P.tile_list()
local tokens=OF.gamemodes.tokens or{}
local full=frame%30==0
for i=1,NT do
local geo=G.geo_of(i)
local name="btTile"..i
local al=tokens[name]
if G.drawn[i]~=geo or al==nil or(full and al.activeFlags==0)then
local t=list[i]
local x,y,z=O.to_world(t.x,0,t.z)
if O.show(name,geo,x,y,z,0,0,0)~=nil then G.drawn[i]=geo end
end
end
if U~=nil and#U>0 and G.started then
local t=list[U[1]]
O.burst(t.x,40,t.z,"tile")
OF.gamemodes.round_sound(SOUND_GENERAL_BREAK_BOX or SOUND_GENERAL_WALL_EXPLOSION)
end
G.started=true
end
function G.draw_ball(b,at)
local ag="bt0"
if G.owner~=0 then ag="bt"..(G.owner<0 and"red"or"blue")..G.level end
OF.ball.draw("ssBall",b,at,ag)
return true
end
function G.replay_spot(A,bx,by,bz,side)
return bx+700,520,bz-side*700
end
function G.hud(phase)
local H=OF.hud
if H==nil or H.state_line==nil then return end
local names={"Ball","Charged ball","Super charged ball"}
local text=OF.lang.t(names[G.level]or"Ball")
local ah="info"
local mine=O.side_of(0)
if G.owner~=0 then
text=OF.lang.fill("@ - @",text,OF.teams.side_name(G.owner<0 and"red"or"blue"))
ah=(mine~=nil and mine==G.owner)and"good"or"bad"
end
local ai=math.min(1,G.force/G.CHARGE[2])
H.state_line("btcharge",text,{prio=40,tone=ah,meter=ai})
end
local RR={key="rimrush",gateDoors="of_rimcourt_bake_x_rr_gatedoors"}
O.VARIANTS.rimrush=RR
function RR.draw_ball(b,at)
OF.ball.draw("ssBall",b,at,"rim")
return true
end
function RR.replay_spot(A,aq,by,av,side)
return aq*0.5,P.HOOP.rim+900,side*(A.L-P.HOOP.back-1300)
end
local X={key="puck",gateDoors="of_glacierrink_bake_x_sp_gatedoors"}
O.VARIANTS.puck=X
X.yaw=0
X.up={x=0,y=1,z=0}
function X.draw_ball(b,at)
X.yaw=(X.yaw+(b.wy or 0)/30)%(2*math.pi)
local u=X.up
local k=0.35
u.x,u.y,u.z=u.x+((b.ux or 0)-u.x)*k,u.y+((b.uy or 1)-u.y)*k,u.z+((b.uz or 0)-u.z)*k
local ux,uy,uz,ul=P.norm(u.x,u.y,u.z)
if ul<1e-6 then ux,uy,uz=0,1,0 end
local fx,fy,fz=math.sin(X.yaw),0,math.cos(X.yaw)
local d=fx*ux+fy*uy+fz*uz
local gx,gy,gz,gl=P.norm(fx-ux*d,fy-uy*d,fz-uz*d)
if gl<1e-6 then gx,gy,gz=P.norm(1-ux*ux,-ux*uy,-ux*uz)end
local aj,yaw,ao=P.euler6(gx,gy,gz,ux,uy,uz)
local h=P.PUCK_HALF or P.BALL_REST_Y
local ap=O.show("ssBall",N.GEOS.puck,at.x-ux*h,at.y-uy*h,at.z-uz*h,
aj%65536,yaw%65536,ao%65536)
if ap==nil then OF.ball.draw("ssBall",b,at)end
return true
end
local function row(key)
for _,r in ipairs(O.mode.options or{})do
if r.key==key then return r end
end
return nil
end
local function variant(spec)
local m={}
for k,v in pairs(O.mode)do m[k]=v end
m.key,m.name,m.blurb,m.blurbTeams=spec.key,spec.name,spec.blurb,spec.blurbTeams
m.aims={[aa]=spec.aim}
m.how,m.pointBanner,m.maps=spec.how,spec.banner or"GOAL",{}
local base=O.mode.contract
m.contract={
syncKeys={"ofM_BtTiles"},
late=base.late,leaves=base.leaves,death=base.death,emotes=base.emotes,
victory=base.victory,teamScore=base.teamScore,
endStats=spec.endStats or base.endStats,
controls=base.controls,
rules=spec.rules,
}
m.options={}
for _,key in ipairs(spec.rows)do
local r=row(key)
local own=spec.choiceHelp~=nil and spec.choiceHelp[key]or nil
if r~=nil and own~=nil then
local copy={}
for k,v in pairs(r)do copy[k]=v end
copy.choices={}
for i,c in ipairs(r.choices or{})do
local cc={}
for k,v in pairs(c)do cc[k]=v end
if own[c.key]~=nil then cc.help=own[c.key]end
copy.choices[i]=cc
end
r=copy
end
if r~=nil then m.options[#m.options+1]=r end
end
OF.gamemodes.options_changed()
m.terms=function()
local ak=OF.gamemodes.option_showing(m.key,"demos")
return OF.lang.fill(spec.terms,ak=="off"and"no demolitions"or"max-speed hits wreck")
end
return m
end
N.MODES={
variant({
key="breakthrough",name="Turbo Breakthrough",
blurb="cars, a charged ball, a floor of tiles - break through theirs",
blurbTeams="two sides of cars over a floor of hex tiles - charge the ball and smash through",
aim="Charge the ball and break through the other side's floor.",
how="No goals: each side's floor is hex tiles.\n"
.."The ball takes the colour of the side that touched it last.\n"
.."It cracks the other side's tiles where it lands, then opens them.\n"
.."Hard hits charge it: charged breaks 7 tiles, super charged 19.\n"
.."Through a hole is a goal; that floor is mended. Boost refills by itself.",
banner="BREAKTHROUGH",
terms="most breakthroughs wins, @",
rules="No goals: each side's floor is hex tiles. Charge the ball with hard hits and land it on the other side's floor to crack and open its tiles - through a hole is a point. Most breakthroughs wins.",
rows={"demos","boost","gravity","replay"},
choiceHelp={boost={normal="a third to start, it refills by itself"}},
}),
variant({
key="rimrush",name="Turbo Hoops",
blurb="cars, a ball, two hoops - pop it up and dunk it",
blurbTeams="two sides of cars on a court with a hoop at each end - pop it up and dunk it",
aim="Put the ball down through the other side's hoop.",
how="A hoop at each end: the ball must drop in from above.\n"
.."Hits from the ground lift the ball high - pop it and dunk.\n"
.."The kickoff is a jump ball: it flies straight up at GO.\n"
.."The wall over the hoop is the backboard. Most hoops wins.",
banner="HOOP",
terms="most hoops wins, @",
rules="A hoop at each end: pop the ball up off the ground and put it down through the other side's hoop from above. Most hoops wins.",
rows={"demos","boost","gravity","replay"},
}),
variant({
key="shellpuck",name="Turbo Puck",
blurb="cars on ice and a flat puck - bank it off the boards",
blurbTeams="two sides of cars on a rink and a puck that rides the boards - bank it in",
aim="Slide the puck into the other side's goal.",
how="A rink and a flat puck: it rides up the curved boards and back.\n"
.."It glides, slows on the ice and banks off the boards - aim the rebound.\n"
.."Hit it with your nose up off a jump and it lifts into the air.\n"
.."Cars drive, jump and fly as ever. No fouls, no penalty box.\n"
.."Most goals at the buzzer wins.",
terms="most goals on the ice wins, @",
rules="A rink and a flat puck that rides the curved boards: bank it and slide it into the other side's goal. Most goals at the buzzer wins.",
rows={"demos","boost","replay"},
}),
}
for _,m in ipairs(N.MODES)do OF.gamemodes.register(m)end
function N.ready()return true end
