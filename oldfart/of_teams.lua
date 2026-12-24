OF=OF or{}
OF.teams=OF.teams or{}
local teams=OF.teams
teams.NONE=""
teams.ALL={
{key="red",name="Red",r=255,g=75,b=62,body={r=230,g=32,b=30}},
{key="blue",name="Blue",r=60,g=120,b=255,body={r=30,g=80,b=230}},
{key="green",name="Green",r=70,g=215,b=95,body={r=30,g=170,b=50}},
{key="yellow",name="Yellow",r=255,g=215,b=50,body={r=235,g=190,b=20}},
}
teams.LIST={teams.ALL[1],teams.ALL[2]}
teams.COUNT_KEY="ofTeamCount"
function teams.valid_count(n)
n=tonumber(n)
if n==3 or n==4 then return n end
return 2
end
function teams.set_count(n)
n=teams.valid_count(n)
for i=1,#teams.ALL do
teams.LIST[i]=i<=n and teams.ALL[i]or nil
end
return#teams.LIST
end
function teams.count()
return#teams.LIST
end
function teams.spread(points,n)
local chosen={}
if type(points)~="table"or points[1]==nil then return chosen end
chosen[1]=points[1]
while#chosen<n and#chosen<#points do
local best,aF=nil,-1
for _,p in ipairs(points)do
local gap=math.huge
for _,c in ipairs(chosen)do
local dx,dz=(p.x or 0)-(c.x or 0),(p.z or 0)-(c.z or 0)
gap=math.min(gap,dx*dx+dz*dz)
end
if gap>aF then best,aF=p,gap end
end
if best==nil or aF<=0 then break end
chosen[#chosen+1]=best
end
return chosen
end
function teams.follow_count()
local want=teams.valid_count(gGlobalSyncTable[teams.COUNT_KEY])
if#teams.LIST~=want then teams.set_count(want)end
return want
end
teams.QUARTER_KEYS={red="flankRed",blue="flankBlue",
green="flankGreen",yellow="flankYellow"}
teams.THIRD_KEYS={red="triRed",blue="triBlue",green="triGreen"}
local function R(key)
local layouts=OF.venues~=nil and OF.venues.LAYOUTS or nil
local layout=type(key)=="string"and layouts~=nil and layouts[key]or nil
local survey=layout~=nil and layout.survey or nil
if type(survey)~="table"then return nil end
return survey
end
function teams.four_sided_venue(key)
local survey=R(key)
if survey==nil then return false end
return(survey.ctfGreen~=nil and survey.ctfYellow~=nil)
or(survey.flankGreen~=nil and survey.flankYellow~=nil)
end
teams.OPEN_RINGS={bowser1=4,bowser2=4}
teams.ZONE_SPAN={[3]=3000,[4]=6000}
teams.ZONE_GAP={[3]=1500,[4]=2000}
teams.ZONE_PER=3
teams.ZONE_PASSES=3
teams.ZONE_KEYS={[3]="zone3",[4]="zone4"}
local function J(p,q)
local dx,dz=p.x-q.x,p.z-q.z
return dx*dx+dz*dz
end
local aQ=setmetatable({},{__mode="k"})
local function a9(X,n)
local cx,cz=0,0
for _,p in ipairs(X)do cx,cz=cx+p.x,cz+p.z end
cx,cz=cx/#X,cz/#X
local mid={x=cx,z=cz}
local U,best,ad={},1,-1
for i,p in ipairs(X)do
local g=J(p,mid)
if g>ad then best,ad=i,g end
end
U[1]=best
while#U<n do
best,ad=nil,-1
for i,p in ipairs(X)do
local g=math.huge
for _,s in ipairs(U)do g=math.min(g,J(p,X[s]))end
if g>ad then best,ad=i,g end
end
if best==nil or ad<=0 then return nil end
U[#U+1]=best
end
local ay={}
for _=1,teams.ZONE_PASSES do
for i,p in ipairs(X)do
local at,near=1,math.huge
for k,s in ipairs(U)do
local g=J(p,X[s])
if g<near then at,near=k,g end
end
ay[i]=at
end
for k=1,n do
local pick,least=U[k],math.huge
for i,p in ipairs(X)do
if ay[i]==k then
local bP=0
for j,q in ipairs(X)do
if ay[j]==k then bP=bP+math.sqrt(J(p,q))end
end
if bP<least then pick,least=i,bP end
end
end
U[k]=pick
end
end
local out={}
for k=1,n do
local home=X[U[k]]
local bh={home=home,spots={home},
angle=math.atan(home.x-cx,home.z-cz)%(2*math.pi)}
for i,p in ipairs(X)do
if ay[i]==k and i~=U[k]then bh.spots[#bh.spots+1]=p end
end
if#bh.spots<teams.ZONE_PER then return nil end
out[k]=bh
end
table.sort(out,function(p,q)return p.angle<q.angle end)
local order=n==4 and{1,3,2,4}or{1,3,2}
local bQ={}
for at,side in ipairs(order)do bQ[side]=out[at]end
return bQ
end
function teams.zones(aR,n)
if type(aR)~="table"or#aR<n*teams.ZONE_PER then return nil end
local aG=aQ[aR]
if aG==nil then
aG={}
aQ[aR]=aG
end
if aG[n]==nil then aG[n]=a9(aR,n)or false end
return aG[n]or nil
end
function teams.zone_sides(bi)
if type(bi)~="table"or bi[1]==nil then return 2 end
local x0,x1,z0,z1=math.huge,-math.huge,math.huge,-math.huge
for _,p in ipairs(bi)do
x0,x1=math.min(x0,p.x),math.max(x1,p.x)
z0,z1=math.min(z0,p.z),math.max(z1,p.z)
end
local span=math.min(x1-x0,z1-z0)
for n=4,3,-1 do
if span>=teams.ZONE_SPAN[n]then
local zones=teams.zones(bi,n)
local apart=zones~=nil
for i=1,n do
for j=i+1,n do
if apart and J(zones[i].home,zones[j].home)
<teams.ZONE_GAP[n]*teams.ZONE_GAP[n]then
apart=false
end
end
end
if apart then return n end
end
end
return 2
end
teams.POOL_KEYS={"points","flankRed","flankBlue","flankGreen","flankYellow",
"ctfRed","ctfBlue","ctfGreen","ctfYellow"}
local aq=setmetatable({},{__mode="k"})
function teams.venue_pool(key)
if type(key)~="string"then return nil end
local layouts=OF.venues~=nil and OF.venues.LAYOUTS or nil
local layout=layouts~=nil and layouts[key]or nil
if layout==nil then return nil end
if aq[layout]~=nil then return aq[layout]end
local bj={}
local turn=OF.util.asks(OF.venues,"to_angle")and OF.venues.to_angle or nil
local function add(row)
if type(row)=="table"and type(row[1])=="number"then
bj[#bj+1]={x=row[1],y=row[2]or 0,z=row[3]or 0,
yaw=(turn~=nil and type(row[4])=="number")and turn(row[4])or 0}
end
end
local survey=type(layout.survey)=="table"and layout.survey or{}
for _,name in ipairs(teams.POOL_KEYS)do
for _,row in ipairs(survey[name]or{})do add(row)end
end
for _,row in ipairs(layout.spawns or{})do add(row)end
aq[layout]=bj
return bj
end
function teams.level_pool(place)
if not OF.util.asks(OF.gamemodes,"surveyed_list")then return nil end
return OF.gamemodes.surveyed_list(place,"points")
end
function teams.venue_sides(key)
if teams.four_sided_venue(key)then return 4 end
local survey=R(key)
if survey~=nil and survey.triRed~=nil and survey.triBlue~=nil
and survey.triGreen~=nil then
return 3
end
if type(key)=="string"and teams.OPEN_RINGS[key]~=nil then
return teams.OPEN_RINGS[key]
end
if survey==nil then return 2 end
if survey.zone4~=nil then return 4 end
if survey.zone3~=nil then return 3 end
return 2
end
function teams.sides_at(av,place)
if type(av)=="string"and av~=""then
return teams.venue_sides(av)
end
if type(place)=="table"and type(place.level)=="number"then
local key=OF.util.asks(OF.venues,"at")
and OF.venues.at(place.level,place.area or 1)or nil
if key~=nil then return teams.venue_sides(key)end
return teams.zone_sides(teams.level_pool(place))
end
return 2
end
function teams.four_sided_at(bK,place)
return teams.sides_at(bK,place)>=4
end
function teams.home_key(side,key)
if#teams.LIST<=2 then return nil end
local survey=R(key)
if survey==nil then return nil end
if#teams.LIST==3 and survey.triRed~=nil and survey.triBlue~=nil
and survey.triGreen~=nil then
return teams.THIRD_KEYS[side]
end
if not teams.four_sided_venue(key)then return nil end
return teams.QUARTER_KEYS[side]
end
function teams.side_spots(side,place)
if#teams.LIST<=2 or type(place)~="table"then return nil end
local index=nil
for i,team in ipairs(teams.LIST)do
if team.key==side then index=i end
end
if index==nil then return nil end
local key=OF.util.asks(OF.venues,"at")
and OF.venues.at(place.level,place.area or 1)or nil
local bb=key~=nil and teams.home_key(side,key)or nil
if bb~=nil and OF.util.asks(OF.gamemodes,"surveyed_list")then
local list=OF.gamemodes.surveyed_list(place,bb)
if list~=nil and list[1]~=nil then return list end
end
local bk=nil
if key~=nil then
bk=teams.walked_zone(key,index)
else
local zones=teams.zones(teams.level_pool(place),#teams.LIST)
bk=zones~=nil and zones[index]or nil
end
if bk==nil then return nil end
local out={}
for i,bl in ipairs(bk.spots)do
out[i]={x=bl.x,y=bl.y,z=bl.z,yaw=bl.yaw}
if OF.util.asks(OF.warp,"land_spot")then out[i]=OF.warp.land_spot(out[i])end
end
return out
end
teams.ZONE_KEY="ofSideZones"
teams.ZONE_NEAR=1500
teams.ZONE_CALM=2
teams.FLIP_AFTER=6
teams.FLIP_COOLDOWN=20
function teams.zone_owners(text)
local n=#teams.LIST
local owner,bX={},{}
if type(text)=="string"and#text==n then
for i=1,n do
local k=tonumber(text:sub(i,i))
if k==nil or k<1 or k>n or bX[k]then owner={}break end
owner[i],bX[k]=k,true
end
end
if owner[n]==nil then
owner={}
for i=1,n do owner[i]=i end
end
return owner
end
function teams.zone_text(owner)
local parts={}
for i=1,#teams.LIST do parts[i]=tostring(owner[i]or i)end
return table.concat(parts)
end
function teams.zone_of(side)
if not teams.in_play()then return side end
local index=nil
for i,team in ipairs(teams.LIST)do
if team.key==side then index=i end
end
if index==nil then return side end
local owner=teams.zone_owners(gGlobalSyncTable[teams.ZONE_KEY])
local team=teams.LIST[owner[index]]
return team~=nil and team.key or side
end
function teams.zone_step(G,counts,now)
local n=#teams.LIST
G=G or{}
G.owner=G.owner or teams.zone_owners(nil)
G.pressure=G.pressure or{}
G.movedAt=G.movedAt or{}
G.leftAt=G.leftAt or{}
local function near(cf,key)return(counts[cf]or{})[key]or 0 end
local function aS(bY,bB)
local key,bL=teams.LIST[bB].key,0
for _,team in ipairs(teams.LIST)do
if team.key~=key then bL=bL+near(bY,team.key)end
end
return bL,near(bY,key)
end
local ae={}
for aK=1,n do ae[G.owner[aK]]=aK end
for bn=1,n do
local bZ,b8=aS(bn,ae[bn])
local p=G.pressure[bn]or 0
if bZ>0 and bZ>b8 then p=p+1 else p=math.max(0,p-teams.ZONE_CALM)end
G.pressure[bn]=p
end
local changed=false
for aj=1,n do
local N=ae[aj]
local moved=G.movedAt[N]
if(G.pressure[aj]or 0)>=teams.FLIP_AFTER
and(moved==nil or now-moved>=teams.FLIP_COOLDOWN)then
local here=aS(aj,N)
local best,aw,aL=nil,here,-1
for other=1,n do
local left=G.leftAt[other]
local b9=left~=nil and left.side==N
and now-left.at<teams.FLIP_COOLDOWN
if other~=aj and not b9 then
local bM,bR=aS(other,N)
if bM<aw or(bM==aw and best~=nil and bR>aL)then
best,aw,aL=other,bM,bR
end
end
end
if best~=nil then
local am=ae[best]
G.owner[N],G.owner[am]=best,aj
ae[best],ae[aj]=N,am
G.movedAt[N],G.movedAt[am]=now,now
G.leftAt[aj]={side=N,at=now}
G.leftAt[best]={side=am,at=now}
G.pressure[aj],G.pressure[best]=0,0
changed=true
end
end
end
return G,changed
end
teams.zoneState=nil
function teams.zone_tick(now)
if not OF.util.is_host()or not teams.in_play()then return false end
local modes=OF.gamemodes
if not OF.util.asks(modes,"zone_spawns")or modes.state()~=modes.ACTIVE then return false end
local mode=modes.current()
if mode==nil or mode.spawnFlips~=true then return false end
local zones={}
for k,team in ipairs(teams.LIST)do
zones[k]=modes.zone_spawns(team.key,mode)
if zones[k]==nil then return false end
end
local counts={}
local ca=teams.ZONE_NEAR*teams.ZONE_NEAR
for k=1,#zones do counts[k]={}end
for _,entry in ipairs(modes.participants())do
local m=gMarioStates[entry.localIndex]
local key=teams.of(entry.localIndex)
if m~=nil and m.pos~=nil and teams.find(key)~=nil
and(type(m.health)~="number"or m.health>0xff)then
for k,spots in ipairs(zones)do
for _,b_ in ipairs(spots)do
local dx,dz=m.pos.x-b_.x,m.pos.z-b_.z
if dx*dx+dz*dz<=ca then
counts[k][key]=(counts[k][key]or 0)+1
break
end
end
end
end
end
local changed
teams.zoneState,changed=teams.zone_step(teams.zoneState,counts,now)
if changed then
OF.util.publish(teams.ZONE_KEY,teams.zone_text(teams.zoneState.owner))
end
return changed
end
function teams.zone_reset()
teams.zoneState=nil
if OF.util.is_host()then OF.util.publish(teams.ZONE_KEY,"")end
end
teams.PAIR_GAP=1500
teams.PAIR_CLEAR=1.5
teams.PAIR_RADII={2000,1600,1200,900}
teams.PAIR_BEARINGS={0,math.pi/2,math.pi/4,3*math.pi/4}
teams.PAIR_WING=0.55
local ax=setmetatable({},{__mode="k"})
function teams.pair_zones(T)
if type(T)~="table"or T[2]==nil then return nil end
local b0=ax[T]
if b0~=nil then return b0 or nil end
local a,b,far=nil,nil,-1
for i=1,#T do
for j=i+1,#T do
local g=J(T[i],T[j])
if g>far then a,b,far=i,j,g end
end
end
if a==nil or far<teams.PAIR_GAP*teams.PAIR_GAP then
ax[T]=false
return nil
end
local zones={{T[a]},{T[b]}}
local clear=teams.PAIR_CLEAR*teams.PAIR_CLEAR
for i,p in ipairs(T)do
if i~=a and i~=b then
local ga,gb=J(p,T[a]),J(p,T[b])
if ga*clear<=gb then
zones[1][#zones[1]+1]=p
elseif gb*clear<=ga then
zones[2][#zones[2]+1]=p
end
end
end
ax[T]=zones
return zones
end
function teams.pair_ring(cl,cy,cm,bS,n)
if type(cl)~="number"or type(cm)~="number"or type(bS)~="function"then return nil end
n=math.max(2,math.min(4,math.floor(tonumber(n)or 2)))
local reach=teams.PAIR_WING*2/n
for _,radius in ipairs(teams.PAIR_RADII)do
for _,bV in ipairs(teams.PAIR_BEARINGS)do
local zones={}
for k=1,n do
local at=bV+(k-1)*2*math.pi/n
local aT={}
for _,bo in ipairs({0,reach,-reach})do
local x=cl+math.sin(at+bo)*radius
local z=cm+math.cos(at+bo)*radius
local y=bS(x,z)
if type(y)=="number"then
aT[#aT+1]={x=x,y=y,z=z,
yaw=math.floor(((at+bo+math.pi)%(2*math.pi))*0x8000/math.pi)}
elseif bo==0 then
aT=nil
break
end
end
if aT==nil then break end
zones[k]=aT
end
if zones[n]~=nil then return zones end
end
end
return nil
end
local az=setmetatable({},{__mode="k"})
function teams.walked_zone(key,index)
local n=#teams.LIST
local survey=R(key)
local homes=survey~=nil and survey[teams.ZONE_KEYS[n]or""]or nil
local bp=teams.venue_pool(key)
if type(homes)~="table"or homes[n]==nil or bp==nil then return nil end
local aH=az[bp]
if aH==nil then
aH={}
az[bp]=aH
end
if aH[n]==nil then
local zones={}
for k=1,n do
local row=homes[k]
zones[k]={home={x=row[1],y=row[2]or 0,z=row[3]or 0,
yaw=OF.util.asks(OF.venues,"to_angle")
and OF.venues.to_angle(row[4]or 0)or 0}}
zones[k].spots={zones[k].home}
end
for _,p in ipairs(bp)do
local at,near=1,math.huge
for k=1,n do
local g=J(p,zones[k].home)
if g<near then at,near=k,g end
end
if near>1 then table.insert(zones[at].spots,p)end
end
aH[n]=zones
end
return aH[n][index]
end
function teams.sides_for(aI)
local modes=OF.gamemodes
if modes==nil then return 2 end
local what,value=nil,nil
if modes.place_for~=nil then what,value=modes.place_for(aI)end
if what==nil and modes.default_place~=nil then what,value=modes.default_place(aI)end
local mode=modes.BY_KEY~=nil and modes.BY_KEY[aI]or nil
if what=="arena"then return teams.mode_cap(mode,value,teams.sides_at(value,nil))end
if what=="level"then return teams.mode_cap(mode,nil,teams.sides_at(nil,value))end
local cg=gNetworkPlayers~=nil and gNetworkPlayers[0]or nil
if cg==nil then return 2 end
local here={level=cg.currLevelNum,area=cg.currAreaIndex}
local key=OF.util.asks(OF.venues,"at")and OF.venues.at(here.level,here.area)or nil
return teams.mode_cap(mode,key,teams.sides_at(nil,here))
end
function teams.mode_cap(mode,key,n)
if type(mode)~="table"or type(mode.sidesStages)~="table"then return n end
local most=type(key)=="string"and mode.sidesStages[key]or nil
return tonumber(most)or 2
end
function teams.min_per_side(mode)
if type(mode)=="table"and type(mode.minPerSide)=="number"then
return math.max(teams.MIN_PER_SIDE,math.floor(mode.minPerSide))
end
return teams.MIN_PER_SIDE
end
function teams.fair_count(want,players,per)
want=teams.valid_count(want)
players=tonumber(players)or 0
per=tonumber(per)or teams.MIN_PER_SIDE
local fits={}
for n=want,3,-1 do
if players>=n*per then fits[#fits+1]=n end
end
if fits[1]==nil then return 2 end
for _,n in ipairs(fits)do
if players%n==0 then return n end
end
if players%2==0 then return 2 end
return fits[1]
end
teams.PICK_COUNT={two=2,three=3,four=4}
function teams.sides_wanted(mode,players,where)
if type(mode)~="table"or mode.fourSides~=true then return 2 end
if not OF.util.asks(OF.gamemodes,"option_now")then return 2 end
local want=teams.PICK_COUNT[OF.gamemodes.option_now("sides")or""]or 2
if want<=2 then return 2 end
if type(where)=="table"then
local key=where.arena
if key==nil and type(where.place)=="table"and OF.util.asks(OF.venues,"at")then
key=OF.venues.at(where.place.level,where.place.area or 1)
end
want=math.min(want,teams.mode_cap(mode,key,teams.sides_at(where.arena,where.place)))
if want<=2 then return 2 end
end
return teams.fair_count(want,players,teams.min_per_side(mode))
end
function teams.four_wanted(mode,players,where)
return teams.sides_wanted(mode,players,where)==4
end
function teams.find(key)
for _,team in ipairs(teams.ALL)do
if team.key==key then return team end
end
return nil
end
function teams.of(bq)
local row=gPlayerSyncTable[bq]
if row==nil then return teams.NONE end
return row.ofTeam or teams.NONE
end
function teams.side_name(key)
local team=teams.find(key)
if team==nil then return""end
local modes=OF.gamemodes
local mode=modes~=nil and modes.current~=nil and modes.current()or nil
local names=mode~=nil and mode.sideNames or nil
if type(names)=="table"and type(names[key])=="string"and names[key]~=""then
return names[key]
end
return team.name
end
function teams.name_of(br)
local team=teams.find(teams.of(br))
if team==nil then return""end
return teams.side_name(team.key)
end
function teams.color_of(bs)
local team=teams.find(teams.of(bs))
if team==nil then return 255,255,255 end
return team.r,team.g,team.b
end
function teams.same(b1,b2)
local a=teams.of(b1)
if a==teams.NONE then return false end
return a==teams.of(b2)
end
function teams.members(key)
local list={}
for _,entry in ipairs(OF.gamemodes.participants())do
if teams.of(entry.localIndex)==key then table.insert(list,entry)end
end
return list
end
function teams.in_play()
return gGlobalSyncTable.ofTeamsOn==true
end
function teams.refuses_hit(attacker,aU)
if attacker==nil or aU==nil then return false end
if not teams.in_play()then return false end
if not teams.same(attacker.playerIndex,aU.playerIndex)then return false end
local mode=OF.util.asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
if mode~=nil and type(mode.friendlyFire)=="function"
and mode.friendlyFire(attacker,aU)then
return false
end
return true
end
teams.MIN_PER_SIDE=2
function teams.min_room(mode)
if type(mode)=="table"and type(mode.sidesFrom)=="number"then
return math.max(#teams.LIST,math.floor(mode.sidesFrom))
end
return#teams.LIST*teams.MIN_PER_SIDE
end
function teams.share(count,players)
if count==nil or count<=0 then return 0 end
return math.ceil(players/#teams.LIST)/count
end
teams.BASE_STRENGTH=100
teams.FORM_SPREAD=60
teams.FAIR_GAP=25
local aV,ak=nil,{}
local function bC(name)
local bD=OF.util.joined(OF.stats.NIGHT_KEYS)
if bD~=aV then
aV,ak=bD,{}
if OF.util.asks(OF.stats,"form_board")then
for _,entry in ipairs(OF.stats.form_board())do
ak[entry.name]=entry.rate
end
end
end
return ak[name]
end
function teams.strength(aA)
local out=teams.BASE_STRENGTH
local cn=gNetworkPlayers[aA]
if cn~=nil then
local rate=bC(OF.util.plain(cn.name or""))
if rate==nil and OF.util.asks(OF.fair,"names_of")then
for _,ch in ipairs(OF.fair.names_of(aA))do
for _,entry in ipairs(OF.util.asks(OF.stats,"form_board")and OF.stats.form_board()or{})do
if string.lower(entry.name or"")==string.lower(OF.util.plain(ch:sub(3)))then rate=entry.rate end
end
end
end
if rate~=nil then
out=out+(rate-0.5)*teams.FORM_SPREAD
end
end
return out
end
local function bd(place,b3)
if b3 then return math.floor((place-1)/2)+(place-1)end
return place-1
end
local function worth(total,count,cb)
if count<=0 then return 0 end
return(total/count)
-teams.BASE_STRENGTH*(teams.share(count,cb)-1)
end
local function bE(order,b4)
local total,count={0,0},{0,0}
for place,entry in ipairs(order)do
local at=(bd(place,b4)%2)+1
total[at]=total[at]+teams.strength(entry.localIndex)
count[at]=count[at]+1
end
local bT=#order
return math.abs(worth(total[1],count[1],bT)
-worth(total[2],count[2],bT))
end
function teams.balance_many(players,n)
local sorted={}
for _,entry in ipairs(players)do sorted[#sorted+1]=entry end
table.sort(sorted,function(a,b)
local first,bF=teams.strength(a.localIndex),teams.strength(b.localIndex)
if first~=bF then return first>bF end
return a.localIndex<b.localIndex
end)
local turn=(gGlobalSyncTable.ofTeamRound or 0)%n
OF.util.publish("ofTeamRound",(gGlobalSyncTable.ofTeamRound or 0)+1)
for place,entry in ipairs(sorted)do
local co,cd=(place-1)//n,(place-1)%n
local side=(co%2==0)and(cd+1)or(n-cd)
side=((side-1+turn)%n)+1
OF.util.publish_row(entry.localIndex,"ofTeam",teams.LIST[side].key)
end
return true
end
function teams.balance(players)
if not OF.util.is_host()then return false end
if#teams.LIST>2 then return teams.balance_many(players,#teams.LIST)end
local turn=(gGlobalSyncTable.ofTeamRound or 0)%2
OF.util.publish("ofTeamRound",(gGlobalSyncTable.ofTeamRound or 0)+1)
local bt,sorted={},{}
for _,entry in ipairs(players)do
table.insert(bt,entry)
table.insert(sorted,entry)
end
table.sort(sorted,function(a,b)
local first,bG=teams.strength(a.localIndex),teams.strength(b.localIndex)
if first~=bG then return first>bG end
return a.localIndex<b.localIndex
end)
local order,bH=bt,false
if bE(sorted,true)+teams.FAIR_GAP<=bE(bt,false)then
order,bH=sorted,true
end
local sides={}
for place=1,#order do sides[place]=(bd(place,bH)%2)+1 end
sides=teams.mix(order,sides)
for place,entry in ipairs(order)do
local side=((sides[place]-1+turn)%2)+1
OF.util.publish_row(entry.localIndex,"ofTeam",teams.LIST[side].key)
end
teams.remember_sides(order,sides)
return true
end
teams.lastTogether=teams.lastTogether or{}
local function aW(a,b)
if a>b then a,b=b,a end
return a.."|"..b
end
local function aO(entry)
return OF.util.player_id(entry.localIndex)
or("g"..tostring(entry.np~=nil and entry.np.globalIndex or entry.localIndex))
end
function teams.remember_sides(order,sides)
local aX={}
for i=1,#order do
for j=i+1,#order do
if sides[i]==sides[j]then
aX[aW(aO(order[i]),aO(order[j]))]=true
end
end
end
teams.lastTogether=aX
end
function teams.repeats(order,sides)
local ci,n=teams.lastTogether,0
for i=1,#order do
for j=i+1,#order do
if sides[i]==sides[j]
and ci[aW(aO(order[i]),aO(order[j]))]then
n=n+1
end
end
end
return n
end
local function aM(order,sides)
local total,count={0,0},{0,0}
for place,entry in ipairs(order)do
local at=sides[place]
total[at]=total[at]+teams.strength(entry.localIndex)
count[at]=count[at]+1
end
local bU=#order
return math.abs(worth(total[1],count[1],bU)
-worth(total[2],count[2],bU))
end
teams.MIX_PASSES=4
function teams.mix(order,sides)
local ao=teams.repeats(order,sides)
if ao==0 then return sides end
local bW=aM(order,sides)+teams.FAIR_GAP
for _=1,teams.MIX_PASSES do
local aY=false
for i=1,#order do
for j=i+1,#order do
if sides[i]~=sides[j]then
sides[i],sides[j]=sides[j],sides[i]
local now=teams.repeats(order,sides)
if now<ao and aM(order,sides)<=bW then
ao=now
aY=true
else
sides[i],sides[j]=sides[j],sides[i]
end
end
end
end
if not aY or ao==0 then break end
end
return sides
end
function teams.set_sides_on(on)
return OF.util.publish("ofTeamsOn",on==true)
end
local function bN()
teams.dealtByBalance=false
for i=0,MAX_PLAYERS-1 do
OF.util.publish_row(i,"ofTeam",teams.NONE)
end
OF.util.publish("ofTeamsOn",false)
OF.util.publish(teams.COUNT_KEY,2)
teams.set_count(2)
teams.zone_reset()
end
function teams.set_here(bu,key)
if not OF.util.is_host()then return false,"Only the host can do that."end
if key~=teams.NONE and teams.find(key)==nil then return false,"No such team."end
OF.util.publish_row(bu,"ofTeam",key)
return true
end
function teams.clear_all()
if not OF.util.is_host()then return false end
if teams.in_play()and OF.util.asks(OF.gamemodes,"is_running")
and OF.gamemodes.is_running()then
return false,"The round is being played in sides - stop it first."
end
bN()
return true
end
function teams.by_nature(mode)
return mode~=nil and mode.teams=="always"
end
teams.heldNote=nil
teams.countNote=nil
teams.COUNT_WORDS={[2]="two",[3]="three",[4]="four"}
function teams.say_held_note()
local cut=teams.countNote
teams.countNote=nil
if cut~=nil and teams.heldNote==nil and OF.util.asks(OF.notify,"send_all")then
OF.gamemodes.tell_round("Sides: @ asked, @ dealt - lobby or map could not split even.",
"info",6,teams.COUNT_WORDS[cut.asked]or"?",teams.COUNT_WORDS[cut.got]or"?")
return true
end
local need=teams.heldNote
if need==nil then return false end
teams.heldNote=nil
if not OF.util.asks(OF.notify,"send_all")then return false end
OF.gamemodes.tell_round("Sides need @ players - playing it as a free-for-all.",
"info",6,need)
return true
end
function teams.begin(mode,players,where)
if not OF.util.is_host()then return teams.in_play()end
teams.heldNote=nil
if mode==nil or not mode.teams then
bN()
return false
end
local count=teams.sides_wanted(mode,#players,where)
local asked=mode.fourSides==true and OF.util.asks(OF.gamemodes,"option_now")
and teams.PICK_COUNT[OF.gamemodes.option_now("sides")or""]or 2
teams.countNote=(asked>count)and{asked=asked,got=count}or nil
OF.util.publish(teams.COUNT_KEY,count)
teams.set_count(count)
teams.zone_reset()
if#players<teams.min_room(mode)then
bN()
teams.heldNote=teams.min_room(mode)
return false
end
OF.util.publish("ofTeamsOn",true)
teams.dealtByBalance=true
teams.balance(players)
return true
end
teams.forged=teams.forged or 0
function teams.repair_row(aB)
if teams.in_play()then return false end
if not OF.util.is_host()then return false end
local row=gPlayerSyncTable[aB]
if row==nil then return false end
local side=row.ofTeam
if side==nil or side==""or side==teams.NONE then return false end
OF.util.publish_row(aB,"ofTeam",teams.NONE)
teams.forged=teams.forged+1
OF.guard.tell(OF.lang.t(
"Somebody is handing out sides. Put back. /kick removes them."),
"Somebody is handing out sides",8)
return true
end
for i=0,MAX_PLAYERS-1 do
hook_on_sync_table_change(gPlayerSyncTable[i],"ofTeam",i,function()
teams.repair_row(i)
end)
end
function teams.score(key)
local total=0
for _,entry in ipairs(teams.members(key))do
total=total+OF.util.score(entry.localIndex)
end
return total
end
function teams.totals(...)
local first=...
local bw={}
if type(first)=="table"then
bw=first
else
local cj={...}
for index,team in ipairs(teams.ALL)do bw[team.key]=cj[index]end
end
local out={}
for _,team in ipairs(teams.LIST)do
local value=tonumber(bw[team.key])
if value==nil then value=teams.score(team.key)end
out[team.key]=value
end
return out
end
function teams.ranking(...)
local b5=teams.totals(...)
local list={}
for index,team in ipairs(teams.LIST)do
list[#list+1]={team=team,score=b5[team.key],at=index}
end
table.sort(list,function(p,q)
if p.score~=q.score then return p.score>q.score end
return p.at<q.at
end)
return list
end
function teams.leader(...)
if#teams.LIST<=2 then
local bI=teams.totals(...)
local red,blue=bI.red,bI.blue
if red==blue then return nil,red,blue end
if red>blue then return teams.find("red"),red,blue end
return teams.find("blue"),red,blue
end
local list=teams.ranking(...)
local first,aZ=list[1].score,list[2].score
if first==aZ then return nil,first,aZ end
return list[1].team,first,aZ
end
function teams.result_text(...)
local aC,r,b=teams.leader(...)
if#teams.LIST>2 then
local list=teams.ranking(...)
if aC==nil then
local level=0
for _,entry in ipairs(list)do
if entry.score==list[1].score then level=level+1 end
end
if level==#list then return"A draw, "..list[1].score.." each."end
return"A draw at the top, "..list[1].score.." each."
end
local a_={}
for _,entry in ipairs(list)do a_[#a_+1]=tostring(entry.score)end
return teams.side_name(aC.key).." wins it, "..table.concat(a_," to ").."."
end
if aC==nil then
return"A draw, "..r.." each."
end
return teams.side_name(aC.key).." wins it, "..math.max(r,b)
.." to "..math.min(r,b).."."
end
function teams.last_side_standing(bJ)
local aP={}
for _,team in ipairs(teams.LIST)do
aP[team.key]=0
for _,entry in ipairs(teams.members(team.key))do
if bJ(entry.localIndex)then aP[team.key]=aP[team.key]+1 end
end
end
local a0=nil
local count=0
for _,team in ipairs(teams.LIST)do
if aP[team.key]>0 then
a0=team
count=count+1
end
end
if count==0 then return false end
if count>1 then return nil end
return a0
end
local function P(key,bx)
local total,count={},{}
local bz=1
for _,team in ipairs(teams.LIST)do
total[team.key],count[team.key]=0,0
for _,entry in ipairs(teams.members(team.key))do
total[team.key]=total[team.key]+teams.strength(entry.localIndex)
count[team.key]=count[team.key]+1
bz=bz+1
end
end
total[key]=total[key]+teams.strength(bx)
count[key]=count[key]+1
local high,low=nil,nil
for _,team in ipairs(teams.LIST)do
local w=worth(total[team.key],count[team.key],bz)
if high==nil or w>high then high=w end
if low==nil or w<low then low=w end
end
return(high or 0)-(low or 0)
end
teams.gap_joining=P
function teams.add_late(O)
if not teams.in_play()then return nil end
if not OF.util.is_host()then return nil end
if#teams.LIST>2 then
local size=nil
for _,team in ipairs(teams.LIST)do
local n=#teams.members(team.key)
if size==nil or n<size then size=n end
end
local ag={}
for _,team in ipairs(teams.LIST)do
if#teams.members(team.key)==size then ag[#ag+1]=team end
end
local pick,ap=ag[1],nil
for _,team in ipairs(ag)do
local gap=P(team.key,O)
if ap==nil or gap<ap then pick,ap=team,gap end
end
for _,team in ipairs(ag)do
if team~=pick and P(team.key,O)-ap<teams.FAIR_GAP
and teams.score(team.key)<teams.score(pick.key)then
pick=team
end
end
OF.util.publish_row(O,"ofTeam",pick.key)
OF.gamemodes.forget_participants()
return pick.key
end
local red,blue=teams.LIST[1],teams.LIST[2]
local pick=red
local a1,aN=#teams.members(red.key),#teams.members(blue.key)
if aN<a1 then
pick=blue
elseif aN==a1 then
local bf=P(red.key,O)
local a2=P(blue.key,O)
if math.abs(bf-a2)>=teams.FAIR_GAP then
if a2<bf then pick=blue end
elseif teams.score(blue.key)<teams.score(red.key)then
pick=blue
end
end
OF.util.publish_row(O,"ofTeam",pick.key)
OF.gamemodes.forget_participants()
return pick.key
end
local function bg(key)
local count=0
for _,entry in ipairs(OF.util.connected_players())do
if teams.of(entry.localIndex)==key then count=count+1 end
end
return count
end
function teams.hollow()
if not teams.in_play()then return nil end
local empty,a3=nil,0
for _,team in ipairs(teams.LIST)do
if bg(team.key)==0 then empty=team else a3=a3+1 end
end
if a3==0 then return nil end
return empty
end
function teams.left(cc)
if not OF.util.is_host()then return false end
if not teams.in_play()then return false end
if not OF.util.asks(OF.gamemodes,"state")then return false end
OF.util.forget_player_cache()
OF.gamemodes.forget_participants()
if OF.gamemodes.state()==OF.gamemodes.COUNTDOWN then
if teams.dealtByBalance~=true then return false end
local players=OF.gamemodes.participants()
if#players<teams.min_room(OF.gamemodes.current())then return false end
teams.balance(players)
return true
end
local bO=teams.hollow()
if bO==nil then return teams.even_out()~=nil end
if#teams.LIST>2 and teams.even_out()~=nil then return true end
if OF.util.asks(OF.gamemodes,"hold_for_drop")and OF.gamemodes.hold_for_drop(bO.key)then
return true
end
if OF.util.asks(OF.gamemodes,"in_series")and OF.gamemodes.in_series()
and OF.util.asks(OF.gamemodes,"back_to_lobby")then
OF.gamemodes.back_to_lobby()
return true
end
OF.gamemodes.abandon("@ have nobody left in the lobby.",teams.side_name(bO.key))
return true
end
teams.EVEN_GAP=2
function teams.balances(mode)
if mode==nil or not mode.teams then return false end
if mode.unevenSides==true then return false end
if mode.resultsBy=="survival"then return false end
return true
end
function teams.pick_mover(key)
local mode=OF.util.asks(OF.gamemodes,"current")and OF.gamemodes.current()or nil
local best,al,a4=nil,nil,nil
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
if teams.of(i)==key then
local a5=false
if mode~=nil and type(mode.carries)=="function"then
local ok,held=pcall(mode.carries,i)
a5=ok and held==true
end
if not a5 then
local row=gPlayerSyncTable[i]
local score=OF.util.row_score(row)
local cp=gNetworkPlayers[i]
local b6=cp~=nil and cp.globalIndex or i
if best==nil or score<al
or(score==al and b6>a4)then
best,al,a4=i,score,b6
end
end
end
end
return best
end
function teams.even_out()
if not OF.util.is_host()or not teams.in_play()then return nil end
if not OF.util.asks(OF.gamemodes,"state")then return nil end
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return nil end
if not teams.balances(OF.gamemodes.current())then return nil end
OF.util.forget_player_cache()
local big,small,most,least=nil,nil,-1,math.huge
for _,team in ipairs(teams.LIST)do
local n=bg(team.key)
if n>most then big,most=team,n end
if n<least then small,least=team,n end
end
if big==nil or small==nil or most-least<teams.EVEN_GAP then return nil end
local mover=teams.pick_mover(big.key)
if mover==nil then return nil end
OF.util.publish_row(mover,"ofTeam",small.key)
OF.gamemodes.forget_participants()
if OF.util.asks(OF.notify,"send_all")then
local cq=gNetworkPlayers[mover]
OF.gamemodes.tell_round("@ moved to @ to even the sides.","info",5,
cq~=nil and cq.name or"?",teams.side_name(small.key))
end
return mover
end
local a6=nil
function teams.watch_own_side()
local now=teams.in_play()and teams.of(0)or teams.NONE
local was=a6
a6=now
if was==nil or was==teams.NONE or now==teams.NONE or was==now then return false end
if not OF.util.asks(OF.gamemodes,"state")or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
return false
end
teams.repaint(0)
local m=gMarioStates[0]
local at=OF.util.asks(OF.gamemodes,"team_respawn")
and OF.gamemodes.team_respawn(now,m~=nil and m.pos or nil)or nil
local ck=gNetworkPlayers[0]
if at~=nil and m~=nil and ck~=nil and OF.util.asks(OF.doorways,"put_at")
and(at.level==nil or at.level==ck.currLevelNum)
and(at.area==nil or at.area==ck.currAreaIndex)then
OF.doorways.put_at(m,at.x,at.y,at.z)
end
return true
end
local ai=0
hook_event(HOOK_UPDATE,function()
teams.follow_count()
teams.watch_own_side()
ai=ai+1
if ai>=30 then
ai=0
teams.zone_tick(math.floor((OF.util.optional("get_global_timer",0)or 0)/30))
end
end)
function teams.survival_text(team)
if team==false then
return#teams.LIST>2 and"Every side went down at once."or"Both sides went down at once."
end
if team==nil then return""end
return teams.side_name(team.key).." won."
end
local ba={CAP,SHIRT}
local painted={}
local function ah(aa)
if OF.settings~=nil and OF.settings.teamColours==false then return nil end
if teams.in_play()then
local cs=OF.gamemodes
if cs~=nil and OF.util.asks(cs,"state")and cs.state()~=cs.OFF
and not OF.groups.plays(aa)then
return nil
end
local key=teams.of(aa)
if key==teams.NONE then return nil end
local team=teams.find(key)
if team==nil then return nil end
return"team:"..key,team.body or team
end
if OF.gamemodes==nil or OF.gamemodes.state()==OF.gamemodes.OFF then
return nil
end
local mode=OF.gamemodes.current()
if aa==0 and not(mode~=nil and mode.paintsSelf==true)then
return nil
end
if mode==nil or mode.paint==nil then return nil end
local a7=mode.paint(aa)
if a7==nil then return nil end
return"role:"..tostring(a7.key),a7
end
function teams.paint_wanted(bA)
return(ah(bA))
end
function teams.painting_anybody()
for _,entry in ipairs(OF.util.connected_players())do
if ah(entry.localIndex)~=nil then return true end
end
return false
end
function teams.repaint(aD)
if aD==nil then
painted={}
return true
end
painted[aD]=nil
return true
end
function teams.paint()
for _,entry in ipairs(OF.util.connected_players())do
local ab=entry.localIndex
local wanted,aE=ah(ab)
if painted[ab]~=wanted then
local np=gNetworkPlayers[ab]
if np~=nil then
if aE==nil then
if OF.util.asks(OF.charselect,"restore_palette")then
OF.charselect.restore_palette(np)
else
network_player_reset_override_palette(np)
end
else
for _,part in ipairs(ba)do
network_player_set_override_palette_color(np,part,
{r=aE.r,g=aE.g,b=aE.b})
end
end
end
painted[ab]=wanted
end
end
end
hook_event(HOOK_UPDATE,teams.paint)
hook_event(HOOK_ON_PLAYER_DISCONNECTED,function(m)
if m==nil then return end
painted[m.playerIndex]=nil
teams.left(m.playerIndex)
end)
function teams.colours_on()
return OF.settings==nil or OF.settings.teamColours~=false
end
function teams.set_colours(value)
if OF.settings==nil then return false end
OF.settings.set_team_colours(value)
return true
end
function teams.draw_sides()
return false
end
local function aJ(ce)
if ce==nil then return nil end
for i=0,MAX_PLAYERS-1 do
local other=gMarioStates[i]
if other~=nil and other.marioObj==ce then return i end
end
return nil
end
hook_event(HOOK_ALLOW_INTERACT,function(m,cr,a8)
if a8~=INTERACT_PLAYER then return nil end
if not teams.in_play()then return nil end
if m==nil or m.playerIndex==nil then return nil end
local other=aJ(cr)
if other==nil then return nil end
if not teams.same(m.playerIndex,other)then return nil end
return false
end)
hook_event(HOOK_ALLOW_PVP_ATTACK,function(attacker,b7)
if teams.refuses_hit(attacker,b7)then return false end
end)
