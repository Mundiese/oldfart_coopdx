OF=OF or{}
OF.tags=OF.tags or{}
local tags=OF.tags
local bK=nil
local function asks(from,name)
local fn=bK
if fn==nil then
local c7=OF.util
fn=c7~=nil and c7.asks or nil
bK=fn
end
if fn~=nil then return fn(from,name)end
return from~=nil and from[name]~=nil
end
function tags.on()return OF.settings==nil or OF.settings.overheadTags~=false
end
function tags.set(value)if OF.settings==nil or OF.settings.set_overhead_tags==nil then
return false,"The settings file is not loaded."end
OF.settings.set_overhead_tags(value==true)return true
end
local bL=false
local aw=false
local bM=nil
function tags.in_a_round(a7)if aw and bM==a7 then return bL end
local ok,result=pcall(OF.groups.affects,a7)return ok and result==false
end
function tags.state(O)if type(O)~="number"then return nil end
if tags.in_a_round(O)then return nil end
if asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(O)then
return nil
end
if asks(OF.charselect,"in_menu")and OF.charselect.in_menu(O)then
return"in the menu"end
if asks(OF.idle,"in_menu")and OF.idle.in_menu(O)then
return tags.MENU_MARK
end
if asks(OF.idle,"is_idle")and OF.idle.is_idle(O)then
return"away"end
if asks(OF.mute,"is_muted")and OF.mute.is_muted(O)then
return"muted"end
return nil
end
tags.MENU_MARK="+"
function tags.compose(name,word)if type(name)~="string"or name==""then return nil end
if type(word)~="string"or word==""then return nil end
local full=name.." ("..word..")"if word==tags.MENU_MARK then full=name.." "..word end
return full
end
local cq=127
local function bN(value)value=tonumber(value)if value==nil then return 255 end
if value<0 then value=0 end
if value>255 then value=255 end
return cq+math.floor(value/2)end
function tags.side_colour(ax)if type(ax)~="number"then return nil end
if not tags.in_a_round(ax)then return nil end
if not(asks(OF.teams,"in_play")and asks(OF.teams,"colours_on")and asks(OF.teams,"find")and asks(OF.teams,"of"))then
return nil
end
if not OF.teams.in_play()then return nil end
if not OF.teams.colours_on()then return nil end
if asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(ax)then
return nil
end
local cd=OF.teams.find(OF.teams.of(ax))if cd==nil then return nil end
return bN(cd.r),bN(cd.g),bN(cd.b)end
function tags.tint(a8)
local r,g,b=tags.side_colour(a8)if r~=nil then return r,g,b end
return OF.util.player_color(a8)end
local bO={}
function tags.side_name(aM,name)if type(name)~="string"or name==""then return nil end
local r,g,b=tags.side_colour(aM)if r==nil then return nil end
if not(asks(OF.util,"plain")and asks(OF.util,"colour_escape"))then
return nil
end
local aa=bO[aM]if aa~=nil and aa.name==name
and aa.r==r and aa.g==g and aa.b==b then
return aa.drawn
end
local text=nil
local c8=OF.util.plain(name)if c8~=""then
text=OF.util.colour_escape(r,g,b)..c8
end
if aa==nil then
aa={}bO[aM]=aa
end
aa.name,aa.r,aa.g,aa.b,aa.drawn=name,r,g,b,text
return text
end
local ce=OF.TIER~=nil and OF.TIER.NORMAL or 10
function tags.rank_on()if not asks(OF.rules,"value")then return false end
return OF.rules.value("ranktag")==1
end
function tags.rank_colour(ay)if type(ay)~="number"then return nil end
if tags.in_a_round(ay)then return nil end
if not tags.rank_on()then return nil end
if not(asks(OF.perms,"tier")and asks(OF.perms,"tier_color"))then
return nil
end
if asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(ay)then
return nil
end
local tier=OF.perms.tier(ay)if type(tier)~="number"or tier<=ce then return nil end
return OF.perms.tier_color(tier)end
local bB={}
function tags.rank_name(aN,name)if type(name)~="string"or name==""then return nil end
local r,g,b=tags.rank_colour(aN)if r==nil then return nil end
if not(asks(OF.util,"plain")and asks(OF.util,"colour_escape"))then
return nil
end
local ab=bB[aN]if ab~=nil and ab.name==name
and ab.r==r and ab.g==g and ab.b==b then
return ab.drawn
end
local text=nil
local c9=OF.util.plain(name)if c9~=""then
text=OF.util.colour_escape(r,g,b)..c9
end
if ab==nil then
ab={}bB[aN]=ab
end
ab.name,ab.r,ab.g,ab.b,ab.drawn=name,r,g,b,text
return text
end
local b1=900
local a9=false
local aZ=0
function tags.heard_pass()a9=true end
local function bC()if not asks(OF.rules,"value")then return false end
if not asks(OF.util,"flag")then return false end
return OF.util.flag(OF.rules.value("nametags"))==0
end
local function aC(ba)if asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(ba)then
return true
end
if asks(OF.possess,"hides_from_world")and OF.possess.hides_from_world(ba)then
return true
end
return false
end
local function aG()if tags.in_a_round()then return false end
if not asks(OF.util,"connected_players")then return false end
local mine=gNetworkPlayers[0]if mine==nil then return false end
for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=0 and entry.np~=nil
and OF.groups.beside(entry.localIndex)and not aC(entry.localIndex)then
return true
end
end
return false
end
local function bP()if not tags.on()then return false end
if bC()then return false end
return aG()end
local cF=false
local function da()if not bC()then
cF=false
return
end
if cF then return end
if not aG()then return end
cF=true
if asks(OF.notify,"show")then
OF.notify.show("Name tags are off in this lobby, so no names are drawn","info",6)end
end
local function dJ()da()if not bP()then
a9=false
aZ=0
return
end
if a9 then aZ=0 else aZ=aZ+1 end
a9=false
end
hook_event(HOOK_UPDATE,dJ)
function tags.reaching()return aZ<b1
end
function tags.quiet()return aZ
end
function tags.note()if not(asks(OF.rules,"value")and asks(OF.util,"flag"))then return nil end
if OF.util.flag(OF.rules.value("nametags"))==0 then
return"nothing while Name tags is none"end
if not tags.reaching()then
return"something else is drawing the name tags"end
return nil
end
local bQ=1600
local function bo(m)if m==nil then return false end
local cr=tonumber(m.action)if cr==nil then return false end
return math.floor(cr/64)%8==ACT_GROUP_STATIONARY
end
local function cG(a0)if a0==0 then return true end
local mine,aU=gMarioStates[0],gMarioStates[a0]if mine==nil or aU==nil then return false end
if mine.pos==nil or aU.pos==nil then return false end
local dx=(tonumber(aU.pos.x)or 0)-(tonumber(mine.pos.x)or 0)
local dy=(tonumber(aU.pos.y)or 0)-(tonumber(mine.pos.y)or 0)
local dz=(tonumber(aU.pos.z)or 0)-(tonumber(mine.pos.z)or 0)return dx*dx+dy*dy+dz*dz<=bQ*bQ
end
local function cH(dI,m)if m==nil then return nil end
local cI=m.heldObj
if cI==nil then return nil end
for i=0,MAX_PLAYERS-1 do
local other=gMarioStates[i]if other~=nil and other.marioObj==cI then
local dK=gNetworkPlayers[i]if dK~=nil and type(dK.name)=="string"and dK.name~=""then
return dK.name
end
return nil
end
end
local spawner=OF.spawner
local list=spawner~=nil and spawner.LIST or nil
if type(list)~="table"then return nil end
for _,entry in ipairs(list)do
if entry.bhv~=nil and type(entry.name)=="string"then
local yes=obj_has_behavior_id(cI,entry.bhv)if yes~=nil and yes~=0 and yes~=false then return entry.name end
end
end
return nil
end
function tags.shaped(X)if type(X)~="number"then return nil end
if tags.in_a_round(X)then return nil end
if not asks(OF.rules,"tag_shape")then return nil end
local shape=OF.rules.tag_shape()if type(shape)~="number"or shape<2 then return nil end
local m=gMarioStates[X]if shape==2 then
if bo(m)then return nil end
return{name=""}end
if shape==3 then
if cG(X)then return nil end
return{name=""}end
local cS=cH(X,m)if cS==nil then return nil end
return cS
end
local ah={plain={},ranked={}}
local function a3(cs,a1,name,word)
local bp=tags.compose
local ap=cs[a1]if ap~=nil and ap.fn==bp
and ap.name==name and ap.word==word then
return ap.drawn
end
local full=bp(name,word)if ap==nil then
ap={}cs[a1]=ap
end
ap.fn,ap.name,ap.word,ap.drawn=bp,name,word,full
return full
end
function tags.name_cut(b2,drawn)for _,db in pairs(ah)do
local bR=db[b2]if bR~=nil and bR.drawn==drawn and drawn~=nil
and string.sub(drawn,1,#bR.name)==bR.name then
return#bR.name
end
end
return nil
end
local function b7(N,np)if tags.in_a_round(N)then
return tags.side_name(N,np.name)end
local aD=tags.rank_name(N,np.name)if OF.prizes~=nil and type(OF.prizes.title_name)=="function"then
local ok,ct=pcall(OF.prizes.title_name,N,aD or np.name)if ok and ct~=nil then aD=ct end
end
if not tags.on()then return aD end
local word=tags.state(N)if word==nil then return aD end
if aD==nil then
return a3(ah.plain,N,np.name,word)end
return a3(ah.ranked,N,aD,word)or a3(ah.plain,N,np.name,word)or aD
end
function tags.answer_for(aI)
local ec=gNetworkPlayers[aI]if ec==nil then return nil end
local aV=tags.shaped(aI)if aV==nil then aV=b7(aI,ec)end
if type(aV)=="table"then return aV.name end
return aV
end
local function bS(am,moved)if am==nil then return{pos=moved}end
if type(am)=="string"then return{name=am,pos=moved}end
if type(am)=="table"and am.pos==nil and am.name~=""then
return{name=am.name,pos=moved}end
return am
end
local function bT(bU,dV)if dV==nil or not asks(OF.modifiers,"mirror_world_pos")then return bU end
local moved=OF.modifiers.mirror_world_pos(dV)if moved==nil then return bU end
return bS(bU,moved)end
tags.mirrored=bT
function tags.turned_point(b3,bb)if bb==nil or not asks(OF.gravplayer,"over_head")then return bb end
local x,y,z=OF.gravplayer.over_head(b3,bb.x,bb.y,bb.z,tags.HEAD_ABOVE)if x==bb.x and y==bb.y and z==bb.z then return bb end
return{x=x,y=y,z=z}end
function tags.hook_answer(J,dc)a9=true
if asks(OF.forge,"previews_shown")and OF.forge.previews_shown()then return{name=""}end
local ed=gNetworkPlayers[J]if ed==nil then return end
if asks(OF.cheats,"drawn_invisible")and OF.cheats.drawn_invisible(J)then
return{name=""}end
if J~=0 and asks(OF.groups,"beside")and not OF.groups.beside(J)then
return{name=""}end
aw=false
bL=tags.in_a_round(J)bM=J
aw=true
local bd=tags.shaped(J)if bd==nil then bd=b7(J,ed)end
aw=false
local at=tags.turned_point(J,dc)if at~=dc then
local moved=asks(OF.modifiers,"mirror_world_pos")and OF.modifiers.mirror_world_pos(at)or nil
return bS(bd,moved or at)end
return bT(bd,dc)end
hook_event(HOOK_ON_NAMETAGS_RENDER,function(b4,ee)return tags.hook_answer(b4,ee)end)tags.RULE_BY_KEY={hideseek="none",sardines="none",prophunt="none",camohunt="none",shooter="shooter",rocketarena="shooter",oitc="shooter",snd="shooter",gungame="shooter",fuserush="shooter",infected="shooter",manhunt="hunt",copsandrobbers="hunt",frosttag="hunt",hotpotato="hunt",rabbitchase="hunt",wanted="hunt",deflect="hunt",assassins="ffa",turncoat="ffa",}tags.TEAM_RANGE=8000
tags.SIGHT_RANGE=4000
tags.SPECTATOR_RANGE=8000
tags.THROUGH_WALL=0.5
tags.NEAR_FADE={150,350}tags.FAR_FADE_SHARE=0.2
tags.SCALE={least=0.55,most=1.0,from=800}tags.COVERED=0.7
tags.HEAD=200
tags.GLYPH_SIZE=9
local U={}for _,name in ipairs({"ACT_START_CROUCHING","ACT_CROUCHING","ACT_STOP_CROUCHING","ACT_START_CRAWLING","ACT_CRAWLING","ACT_STOP_CRAWLING","ACT_IN_CANNON","ACT_DISAPPEARED"})do
local value=_G[name]if type(value)=="number"then U[value]=true end
end
tags.NO_TAG_ACTIONS=U
tags.HEAD_ABOVE=100
tags.HEAD_FRESH=1
function tags.head_point(m)if m==nil or m.pos==nil then return nil end
local k=1
local dd=m.marioObj
local cu=dd~=nil and dd.header~=nil and dd.header.gfx or nil
if cu~=nil and cu.scale~=nil and type(cu.scale.y)=="number"and cu.scale.y>0 then
k=cu.scale.y
end
local bq=m.marioBodyState
local stamp=bq~=nil and bq.updateHeadPosTime or nil
if type(stamp)=="number"and bq.headPos~=nil
and math.abs((get_global_timer()or 0)-stamp)<=tags.HEAD_FRESH then
return tags.turned_xyz(m,bq.headPos.x,bq.headPos.y+tags.HEAD_ABOVE*k,bq.headPos.z,tags.HEAD_ABOVE*k)end
return tags.turned_xyz(m,m.pos.x,m.pos.y+tags.HEAD*k,m.pos.z,tags.HEAD*k)end
function tags.turned_xyz(m,x,y,z,dL)if not asks(OF.gravplayer,"over_head")then return x,y,z end
return OF.gravplayer.over_head(m.playerIndex or 0,x,y,z,dL)end
function tags.round_point(mode,m)if mode~=nil and type(mode.tag_point)=="function"and m~=nil then
local ok,x,y,z=pcall(mode.tag_point,m.playerIndex)if ok and type(x)=="number"and type(y)=="number"and type(z)=="number"then
return x,y,z
end
end
return tags.head_point(m)end
function tags.own_forced()
local dZ=OF.groups
if dZ==nil or type(dZ.of)~="function"then return false end
local mine=dZ.of(0)if mine==dZ.RUN or mine==dZ.MODE then return true end
return type(dZ.is_busy)=="function"and dZ.is_busy(0)==true
end
function tags.own_shown()
local bV=rawget(_G,"gNametagsSettings")if bV~=nil and bV.showSelfTag==true then return true end
return tags.own_forced()end
local function P()
local modes=OF.gamemodes
if modes==nil or modes.is_running==nil or not modes.is_running()then return nil end
return modes.current~=nil and modes.current()or nil
end
function tags.no_tags_here()
local modes=OF.gamemodes
if modes==nil or type(modes.current)~="function"or type(modes.is_open)~="function"then return false end
local mode=modes.current()if mode==nil or type(mode.caps)~="table"or mode.caps.noTags~=true then return false end
if not modes.is_open()then return false end
if asks(OF.groups,"round_here")and not OF.groups.round_here(true)then return false end
return true
end
function tags.out_in_ink(mode)if mode==nil or mode.outTagsInk~=true then return false end
local modes=OF.gamemodes
return modes~=nil and type(modes.is_out)=="function"and modes.is_out(0)==true
end
function tags.round_rule(mode)mode=mode or P()if mode==nil then return nil end
if type(mode.tagRule)=="string"then return mode.tagRule end
if mode.noNametags then return"none"end
if mode.nameTag=="off"then return"none"end
if asks(OF.markers,"players_marked")and not OF.markers.players_marked(mode)then return"none"end
local de=tags.RULE_BY_KEY[mode.key]if de~=nil then return de end
if asks(OF.teams,"in_play")and OF.teams.in_play()then return"team"end
return"ffa"end
function tags.round_health(mode)if mode==nil then return false end
if mode.tagHealth~=nil then return mode.tagHealth==true end
return type(mode.lobbyRules)=="table"and mode.lobbyRules.health==1
end
function tags.health_share(mode,i)if mode~=nil and type(mode.tag_health)=="function"then
local ok,share,cT=pcall(mode.tag_health,i)if not ok or type(share)~="number"then return nil end
return math.max(0,math.min(1,share)),type(cT)=="number"and math.max(0,math.min(1,cT))or nil
end
if asks(OF.markers,"wedges")then
local w=OF.markers.wedges(i)if type(w)=="number"then return w/8,nil,w end
end
return nil
end
local function bf()if asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0)then return true end
local modes=OF.gamemodes
return modes~=nil and modes.is_out~=nil and modes.is_out(0)==true
end
function tags.reach(rule,cf,cJ)if cJ then return tags.SPECTATOR_RANGE,1 end
if rule==nil or rule=="none"then return nil end
local cY=asks(OF.teams,"in_play")and OF.teams.in_play()
local df=cY and OF.teams.same(0,cf)if rule=="team"then
if df then return tags.TEAM_RANGE,tags.THROUGH_WALL end
return tags.SIGHT_RANGE,0
end
if rule=="shooter"then
if df then return tags.TEAM_RANGE,tags.THROUGH_WALL end
return nil
end
if rule=="ffa"or rule=="hunt"then return tags.SIGHT_RANGE,0 end
return nil
end
function tags.round_hides(mode,bg)if asks(OF.warheads,"veiled")and OF.warheads.veiled(bg)then return true end
if mode==nil or type(mode.tag_hidden)~="function"then return false end
local ok,hidden=pcall(mode.tag_hidden,bg)return ok and hidden==true
end
function tags.round_alias(mode,cg)if mode==nil or type(mode.tag_alias)~="function"then return nil end
local ok,ch=pcall(mode.tag_alias,cg)if ok and type(ch)=="string"and ch~=""then return ch end
return nil
end
function tags.round_tone(rule,az,mode)
local dg=OF.hud
local modes=OF.gamemodes
if modes~=nil and modes.is_out~=nil and modes.is_out(az)then return"out","cross"end
if mode~=nil and type(mode.tag_tone)=="function"then
local ok,dh,dM=pcall(mode.tag_tone,az)if ok and dh~=nil then return dh,dM end
end
if rule=="ffa"then return"neutral",nil end
if asks(OF.teams,"in_play")and OF.teams.in_play()then
local key=OF.teams.of(az)
local shapes=dg~=nil and dg.TEAM_GLYPH or{red="circle",blue="square"}if key=="red"then return"red",shapes.red end
if key=="blue"then return"blue",shapes.blue end
if(key=="green"or key=="yellow")and OF.teams.find(key)~=nil then
return key,shapes[key]end
end
if rule=="hunt"and mode~=nil and type(mode.paint)=="function"then
local ok,aW=pcall(mode.paint,az)if ok and type(aW)=="table"and aW.r~=nil then return{aW.r,aW.g,aW.b},nil end
end
if dg~=nil then return"neutral",nil end
return{240,240,240},nil
end
local function cK(ef,d_)
local name=ef~=nil and ef.name or""if d_=="neutral"and asks(OF.util,"name_safe")then return OF.util.name_safe(name)end
if asks(OF.util,"plain")then name=OF.util.plain(name)end
return name
end
function tags.plays_in_round(i)
local modes=OF.gamemodes
if modes~=nil and modes.is_out~=nil and modes.is_out(i)then return false end
if modes~=nil and modes.role~=nil and modes.role(i)==modes.WAITING then return false end
if asks(OF.util,"can_play")and not OF.util.can_play(i)then return false end
return true
end
local ao={x=0,y=0,z=0}
local aO={x=0,y=0,z=0}tags.lastRound={}
local bD={}
function tags.FARTHEST_FIRST(a,b)return a.distance>b.distance end
tags.BEHIND_OVER=0.2
tags.OFF_X=640
tags.OFF_Y=200
function tags.behind_lens(eg,x,y,z)
local c,f=eg.pos,eg.focus
if c==nil or f==nil or x==nil then return false end
local fx,fy,fz=f.x-c.x,f.y-c.y,f.z-c.z
local dx,dy,dz=x-c.x,y-c.y,z-c.z
local di=fx*dx+fy*dy+fz*dz
if di>=0 then return false end
local over=tags.BEHIND_OVER
return di*di>over*over*(fx*fx+fy*fy+fz*fz)*(dx*dx+dy*dy+dz*dz)end
function tags.screen_size()
local wide=rawget(_G,"djui_hud_get_screen_width")
local high=rawget(_G,"djui_hud_get_screen_height")if type(wide)~="function"or type(high)~="function"then return nil end
local w,h=wide(),high()if type(w)~="number"or type(h)~="number"then return nil end
return w,h
end
function tags.on_screen(sx,sy,w,h)if type(sx)~="number"or type(sy)~="number"then return false end
if w==nil then w,h=tags.screen_size()end
if w==nil then return true end
return sx>=-tags.OFF_X and sx<=w+tags.OFF_X and sy>=-tags.OFF_Y and sy<=h+tags.OFF_Y
end
function tags.round_list()
local out={}
local mode=P()if mode==nil then return out end
if tags.no_tags_here()then return out end
local rule=tags.round_rule(mode)if OF.rules~=nil and OF.rules.tagsWhen==0 then rule="none"end
local a4=bf()if(rule==nil or rule=="none")and not a4 then return out end
if not asks(OF.util,"connected_players")or not asks(OF.util,"world_screen")then return out end
local lk=gLakituState
local mine=gNetworkPlayers[0]if lk==nil or lk.pos==nil or mine==nil then return out end
local dW=OF.hud
local ci=tags.round_health(mode)
local own=not a4 and rule~=nil and rule~="none"and tags.own_shown()
local markers,cv=OF.markers,OF.cheats
local cw=asks(markers,"hidden")
local bW=asks(cv,"drawn_invisible")
local cL,cZ=asks(markers,"sight"),asks(markers,"want_sight")
local c_,c0=tags.screen_size()for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
local eh=entry.np
local m=gMarioStates[i]if(i~=0 or own)and eh~=nil and m~=nil and m.pos~=nil and not U[m.action]and not(i==0 and m.action==ACT_FIRST_PERSON)then
local aP,walls=tags.reach(rule,i,a4)if i==0 then aP,walls=tags.SPECTATOR_RANGE,1 end
if aP~=nil then
local hx,hy,hz=tags.round_point(mode,m)
local dx,dy,dz=hx-lk.pos.x,hy-lk.pos.y,hz-lk.pos.z
local br=math.sqrt(dx*dx+dy*dy+dz*dz)if br<=aP and not tags.behind_lens(lk,hx,hy,hz)and(i==0 or OF.groups.beside(i))and tags.plays_in_round(i)and not aC(i)and not(cw and markers.hidden(i))and not(bW and cv.drawn_invisible(i))and not tags.round_hides(mode,i)then
aO.x,aO.y,aO.z=hx,hy,hz
if OF.util.world_screen(aO,ao)and tags.on_screen(ao.x,ao.y,c_,c0)then
if cZ and i~=0 then markers.want_sight(i)end
local d0=(cL and i~=0)and markers.sight(i)or 1
local a=math.max(d0,walls)
local nf=tags.NEAR_FADE
if i~=0 then a=a*math.max(0,math.min(1,(br-nf[1])/(nf[2]-nf[1])))end
local b8=aP*(1-tags.FAR_FADE_SHARE)if br>b8 then a=a*math.max(0,(aP-br)/(aP-b8))end
local cM,dN=tags.round_tone(rule,i,mode)if cM=="out"and dW~=nil and not tags.out_in_ink(mode)then a=a*dW.OUT_SHARE end
local S=tags.SCALE
local k=1-(br-S.from)/math.max(1,aP-S.from)*(S.most-S.least)
local scale=math.max(S.least,math.min(S.most,k))if a>0.02 then
local share,cU,cx=nil,nil,nil
if ci then share,cU,cx=tags.health_share(mode,i)end
local n=#out+1
local row=bD[n]if row==nil then row={};bD[n]=row end
row.index,row.x,row.y,row.scale=i,ao.x,ao.y,scale
row.alpha,row.tone,row.glyph=a,cM,dN
row.name,row.distance,row.wedges=tags.round_alias(mode,i)or cK(eh,cM),br,cx
row.health,row.pulse=share,cU
row.w,row.h=nil,nil
out[n]=row
end
end
end
end
end
end
if#out<2 then
tags.lastRound=out
return out
end
table.sort(out,tags.FARTHEST_FIRST)for _,t in ipairs(out)do
local w=8*#OF.util.plain(t.name)*t.scale+(t.glyph and(tags.GLYPH_SIZE+4)or 0)t.w,t.h=w,16*t.scale
end
local kept={}for i=1,#out do
local t=out[i]
local b9=false
for j=i+1,#out do
local n=out[j]
local ox=math.max(0,math.min(t.x+t.w/2,n.x+n.w/2)-math.max(t.x-t.w/2,n.x-n.w/2))
local oy=math.max(0,math.min(t.y,n.y)-math.max(t.y-t.h,n.y-n.h))if t.w*t.h>0 and ox*oy/(t.w*t.h)>tags.COVERED then b9=true break end
end
if not b9 then kept[#kept+1]=t end
end
tags.lastRound=kept
return kept
end
tags.FONT_GLYPHS={"ÁÅÂÀÃÄÇÉÊÈËÍÎÌÏÑÓÔÒÕÖÚÛÙÜÝŸáåâàãäçéêèëíîìïñóôòõöúûùüýÿæÆœŒðÐ","øØß¡¿БГДЖЗИЙЛПУФЦЧШЩЪЫЬѢЭЮЯЄабвгджзийклмнптфцчшщъыьѣэюяєČčĚě","ŠšŘřŽžŮůĎďŇňŤťęńśćźżłĘŃŚĆŹŻŁĄąЇїҐґ…、。『』ぁあぃいぅうぇえぉおかがきぎくぐけげこごさ","ざしじすずせぜそぞただちぢっつづてでとどなにぬねのはばぱひびぴふぶぷへべぺほぼぽまみむめもゃやゅゆょよらりるれろわをんァ","アィイゥウェエォオカガキギクグケゲコゴサザシジスズセゼソゾタダチヂッツヅテデトドナニヌネノハバパヒビピフブプヘベペホボポ","マミムメモャヤュユョヨラリルレロワヲンヴ・ー一丁七万丈三上下不与丑世丘両並中串丸丹主丼乃久之乏乗乙九乞也乱乳乾亀了予争事","二互五井亘亜亡交亨享京亭亮人仁仇今介仏仕他付仙代令以仮仰仲件任企伊伍伏伐休会伝伯伴伸伺似伽佃但位低住佐佑体何余作佳併使例","侍供依侠価侮侯侵便係促俊俗保信俣修俳俵俸俺倉個倍倒候借倣値倫倭倶倹偉偏偕停健偲側偵偶偽傍傑傘備催債傷傾働像僑僕僚僧儀億儒","償優儲允元兄充兆先光克免児党兜入全八公六共兵其具典兼内円冊再冒冗写冠冤冥冨冬冴冷凄准凌凍凝凡処凧凱凶凸凹出函刀刃分切刈刊","刑列初判別利到制刷券刺刻剃則削前剖剛剣剤剥副剰割創劇劉力功加劣助努励労効劾勅勇勉動勘務勝募勢勤勧勲匂包化北匠匡匹区医匿十","千升午半卑卒卓協南単博占卯印危即却卵卸卿厄厘厚原厦厨厳去参又及友双反収叔取受叙叢口古句叩只叫召可台叱史右叶号司各合吉吊同","名后吐向君吟否含吸吹吾呂呆呈呉告呑周呪味呼命和咲咸哀品員哨哲哺唄唆唇唐唯唱啄商問啓善喉喋喘喚喜喝喧喪喫喬営嗅嗜嗣嘆嘉嘘嘱","噂噛器噴噺嚇囃囚四回因団困囲図固国圏園土圧在圭地坂均坊坐坑坪垂型垣埋城域埴執培基埼堀堂堅堆堕堤堪堰報場堺塀塁塊塔塗塙塚塩","塾境墓増墜墨墳壁壇壊壌壕士壬壮声壱売壷変夏夕外多夜夢大天太夫央失夷奄奇奈奉奏契奔奥奨奪奮女奴好如妃妄妊妖妙妥妨妹妻姉始姑","姓委姚姜姫姻姿威娘娠娯娼婆婚婦婿媒媛嫁嫉嫌嫡嬉嬢子孔字存孜孝孟季孤学孫宅宇守安宋完宍宏宕宗官宙定宜宝実客宣室宮宰害宴宵家","容宿寂寄寅密富寒寓寛寝察寡寧審寮寸寺対寿封専射将尉尊尋導小少尖尚尭就尹尺尻尼尽尾尿局居屈届屋屏展属層履屯山岐岡岩岬岳岸峙","峠峡峨峯峰島峻崇崎崔崩嵐嵯嶋嶌嶺嶽巌川州巡巣工左巧巨差己已巳巴巷巻巽市布帆希帖帝帥師席帯帰帳常帽幅幌幕幡幣干平年幸幹幻幼","幽幾庁広庄床序底店府度座庫庭庵庶康庸廃廉廊廟廣延廷建弁弊式弓弔引弘弛弟弥弦弧弱張強弾当彗形彦彩彪彫彬彭彰影役彼往征径待律","後徐徒従得徘御復循微徳徴徹心必忌忍志忘忙応忠快念怒怖怜思怠急性怨怪恋恐恒恣恥恨恩恭息恵悌悔悟悠患悦悩悪悲悼情惇惑惚惜惟惣","惧惨惰想愁愉意愚愛感慈態慌慎慕慢慣慧慨慮慰慶憂憎憤憧憩憲憶憾懇懐懲懸成我戒或戦戯戴戸戻房所扇扉手才打払扱扶批承技抄把抑抒","投抗折抜択披抱抵抹押抽担拍拐拒拓拘拙招拝拠拡括拭拳拷拾持指挑挙挟挨挫振挺挿捉捕捜捧捨据掃授掌排掘掛採探接控推措掲揃描提揚","換握揮援揺損搜搬搭携搾摂摘摩摯撃撚撤撫播撮撲擁操擦擬支改攻放政故敏救敗教敢散敦敬数整敵敷文斉斎斐斑斗料斜斥斬断新方於施旅","旋族旗旛既日旧旨早旬旭旺昆昇昌明易昔星映春昨昭是昼時晃晋晩普景晴晶智暁暇暉暑暖暗暢暦暫暮暴曇曙曜曲更書曹曼曽替最月有朋服","朔朗望朝期木未末本札朱朴机朽杉李杏材村杖杜杞束条来杭杯東杵松板析枕林枚果枝枠枢枯架柄柏某染柔柚柱柳柴査柿栃栄栓栗校株核根","格栽桂桃案桐桑桜桝桟桧桶梁梅梓梨梯械梶棄棋棒棚棟森棺椅植椎椙検椿楊楕楠楢業極楼楽概榊榎榛構槌槍様槙槻槽樋標樟模権横樫樹樺","樽橋橘機橿檀檄檜櫛欄欠次欣欧欲欺欽款歌歓止正此武歩歪歯歳歴死殉殊残殖殴段殺殻殿毅母毎毒比毛毬氏民気水氷永汁求汎汐汗汚江池","汪決汽沈沖沙没沢河沸油治沼沿況泉泊泌法泡波泣泥注泰泳洋洒洗洛洞津洪洲洸活派流浄浅浙浜浦浩浪浮浴海浸消涙涯液涼淀淑淘淡深淳","淵混添清渇済渉渋渓渕渚減渡渥渦温測港湊湖湘湛湧湯湾湿満源準溜溝溢溥溶滅滋滑滝滞滴漁漂漆漏演漕漠漢漫漬漱漸潔潜潟潤潮澄澤激","濁濃濡濯瀋瀕瀬灘火灯灰災炉炊炎炒炭点為烈烏焉無焦然焼煎煕煙煥照煩煮熊熟熱燃燈燕燥爆爪父爽片版牌牙牛牝牟牡牢牧物牲特犀犠犬","犯状狂狐狙狛狩独狭狸狼猛猟猪猫献猶猷猿獄獅獣獲玄率玉王玩玲珂珍珠班現球理琉琢琴琵琶瑛瑞瑠環瓜瓦瓶甕甘甚生産甦用甫田由甲申","男町画界畏畑畔留畜畝畠略番異畳畿疎疑疫疲疾病症痕痛痢痴瘤療癌癒癖発登白百的皆皇皐皓皮皿盆益盗盛盟監盤盧目盲直相盾省眉看県","眞真眠眺眼着睡督睦瞑瞬瞳矛矢知矩短矯石砂研砕砦砲破硝硫硬硯碁碑碓碧確磁磐磨磯礁礎礒示礼社祇祈祉祐祖祝神祥票祭禁禄禅禍禎福","秀私秋科秒秘租秦秩称移稀程税稔稚稜種稲稼稽稿穀穂積穏穣穫穴究空突窃窒窓窪窮窯立竜章童竪端競竹竿笏笑笘笛笠符第笹筆等筋筑筒","答策箏箕算管箱箸節範篆篇築篠篤篭簑簗簡簿籍米粉粋粒粕粗粘粛粟粥粧精糖糞糧糸系糾紀約紅紋納純紘紙級紛素紡索紫累細紳紹紺終組","絆経結絞絡絢給統絵絶絹継続綜維綱網綴綺綾綿緊緋総緑緒線締編緩緯練緻縁縄縛縞縦縫縮績繁繊織繕繭繰缶罪置罰署罵罷羅羊美群義羽","翁翌習翔翠翫翻翼耀老考者耐耕耳聖聞聡聯聴職肇肉肌肖肝股肢肥肩肪肯育肺胃胆背胎胚胞胡胴胸能脂脅脇脈脊脚脩脱脳腎腐腕腫腰腸腹","膚膜膝膠膨膳臓臣臨自臭至致臼興舌舎舗舘舛舜舞舟舩航般舵舶船艇艦良色艶芋芙芝芥芦芭芯花芳芸芹芽苅苑苗若苦苫英茂茅茎茗茜茨茶","草荏荒荘荷荻菅菊菌菓菜菩華菱萌萩萬萱落葉著葛葦葬葵蒋蒔蒙蒲蒸蒼蓄蓋蓮蓼蔑蔡蔦蔭蔵蕃蕉蕨薄薔薦薩薪薫薬薮藁藍藏藝藤藩藻蘇蘭","虎虐虚虜虫虹蚊蚕蛇蛋蛍蛭蛮蜂蜜蜷蝶融蟹血衆行術街衛衝衡衣表衰衷袁袋袖被袴裁裂装裏裕補裸製裾複褐褒襄襟襲西要覆覇見規視覚覧","親観角解触言訂訃計討訓託記訟訪設許訳訴診証詐詔評詞詠試詩詫詰話該詳誇誉誌認誓誕誘語誠誤説読誰課調談請諌諏論諜諦諭諮諸諾謀","謄謎謙講謝謡謳謹識譜警議譲護讃谷豆豊豚象豪貝貞負財貢貧貨販貫責貯貰貴買貸費貼貿賀賃賄資賊賓賛賜賞賠賢質賭購贅贈贋赤赦走赳","赴起超越趙趣足距跡路跳践踊踏蹄蹴躍身車軌軍軒軟転軸軽較載輔輝輩輪輸轄轍轟辛辞辰辱農辺辻込迅迎近返迦迫迭述迷追退送逃逆透逐","逓途逗通逝速造逢連逮週進逸遂遅遇遊運遍過道達違遠遣遥適遭遮遷選遺遼避還邑那邦邪邸郁郊郎郡部郭郵郷都鄒鄭酉酌配酒酔酢酪酬酵","酷酸醍醜醤醸釈里重野量金釘釜針釣釧鈍鈴鉄鉛鉢鉱鉾銀銃銅銕銘銚銭鋭鋳鋼錠錦錫錬錯録鍋鍛鍵鍼鍾鎌鎖鎮鏡鐘鑑長門閉開閑間関閣閥","閲闇闊闘阜阪防阻阿附降限陛院陣除陥陪陰陳陵陶陸険陽隅隆隈隊階随隔際障隠隣隷隻隼雀雁雄雅集雇雌雑雛離難雨雪雫雰雲零雷電需震","霊霜霞霧露青靖静非面革靴鞍韓韮音韻響頂頃項順須預頑頒領頚頬頭頻頼題額顔顕願類顧風飛食飢飯飲飼飽飾餅養餌餓館饗首香馨馬駄駅","駆駐駒駿騎騒験騰驚骨髄高髪鬼魁魂魅魏魔魚魯鮎鮫鮭鮮鯉鯖鯛鯨鱒鱗鳥鳩鳳鳴鴈鴎鴨鴻鵜鵠鵬鶏鶴鷲鷹鷺鹿麓麗麦麹麺麻黄黎黒黙黛鼓","鼻齢龍！（）＜＞？～",}tags.STAR_FULL="\xE2\x98\x85"tags.STAR_HOLLOW="\xE2\x98\x86"tags.STAR_DEL="\127"tags.BOX_SHARE=0.62
tags.BOX_ALPHA=0.55
tags.NAME_TOKEN="body"tags.SLIDE_MOST=160
local ai=nil
function tags.glyph_known(dj)if type(dj)~="string"or dj==""then return false end
if#dj==1 then
local b=string.byte(dj)return b>=32 and b<=126
end
if ai==nil then
ai={}for _,row in ipairs(tags.FONT_GLYPHS or{})do
for c in string.gmatch(row,"[\1-\127\194-\244][\128-\191]*")do ai[c]=true end
end
end
return ai[dj]==true
end
local bh="\\".."#FFFFFFFF".."\\"
local aJ,aj={},0
function tags.name_pieces(text,r,g,b)text=tostring(text or"")
local aq=aJ[text]if aq~=nil and aq.r==r and aq.g==g and aq.b==b then return aq.out end
if aj>=128 then aJ,aj={},0 end
local fallback={r=r,g=g,b=b}
local source=text
if string.find(source,bh,1,true)~=nil then
source=string.gsub(source,bh,function()return"\\".."#"..string.format("%02x%02x%02x",r,g,b).."\\"end)end
local bs=OF.util
local runs=(bs~=nil and type(bs.colour_runs)=="function")and bs.colour_runs(source,fallback)or{{text=source,r=r,g=g,b=b}}
local out={}
local function cj(dX,run)if#dX>0 then
out[#out+1]={kind="text",text=table.concat(dX),r=run.r,g=run.g,b=run.b,own=run.own}end
return{}end
local dl=OF.hud
local dm=dl~=nil and type(dl.readable)=="function"and dl.readable or nil
for _,run in ipairs(runs)do
local dO=(bs~=nil and type(bs.plain)=="function")and bs.plain(run.text)or run.text
local own=run.r~=r or run.g~=g or run.b~=b
local rr,rg,rb=run.r,run.g,run.b
if own and dm~=nil then
rr,rg,rb=dm(rr,rg,rb)rr,rg,rb=math.floor(rr+0.5),math.floor(rg+0.5),math.floor(rb+0.5)end
run={text=run.text,r=rr,g=rg,b=rb,own=own or nil,tint=own or nil}
local bX={}for c1 in string.gmatch(dO,"[\1-\127\194-\244][\128-\191]*")do
if c1==tags.STAR_FULL or c1==tags.STAR_HOLLOW or c1==tags.STAR_DEL then
bX=cj(bX,run)out[#out+1]={kind=c1==tags.STAR_HOLLOW and"hollow"or"star",r=run.r,g=run.g,b=run.b,tint=run.tint}elseif tags.glyph_known(c1)then
bX[#bX+1]=c1
else
bX=cj(bX,run)out[#out+1]={kind="box",r=run.r,g=run.g,b=run.b}end
end
cj(bX,run)end
if aq==nil then
aq={}aJ[text]=aq
aj=aj+1
end
aq.r,aq.g,aq.b,aq.out=r,g,b,out
return out
end
tags.WORD_INK="ink"
local function bY()
local dn=OF.hud
local c=dn~=nil and type(dn.C)=="table"and dn.C[tags.WORD_INK]or nil
if type(c)=="table"then return c end
return{255,255,255}end
local aK,ak={},0
function tags.worded_pieces(text,cut,r,g,b)text=tostring(text or"")
local ad=aK[text]if ad~=nil and ad.cut==cut and ad.r==r and ad.g==g and ad.b==b then return ad.out end
if ak>=64 then aK,ak={},0 end
local out={}for _,p in ipairs(tags.name_pieces(string.sub(text,1,cut),r,g,b))do out[#out+1]=p end
local W=bY()for _,p in ipairs(tags.name_pieces(string.sub(text,cut+1),W[1],W[2],W[3]))do out[#out+1]=p end
if ad==nil then
ad={}aK[text]=ad
ak=ak+1
end
ad.cut,ad.r,ad.g,ad.b,ad.out=cut,r,g,b,out
return out
end
local function aA(d1)
local ei=OF.hud
local top,base=ei.cap(tags.NAME_TOKEN,d1,"A")return math.max(1,(base or 8)-(top or 0)),top or 0,base or 8
end
local function al(piece,dp,dq)if piece.kind=="text"then return(OF.hud.measure(piece.text,tags.NAME_TOKEN,dp))end
if piece.kind=="box"then return dq*tags.BOX_SHARE+2*dp end
local _,_,d2=OF.hud.star_slot(dq)return d2
end
local aE={x=0,y=0,width=0,height=0}
local aQ={x=0,y=0,side=0}
local ca={}tags.drawnNames=0
function tags.draw_name(pieces,eu,dr,av,bi,bt,ck,cy)
local dt=OF.hud
if dt==nil or pieces==nil or#pieces==0 then return 0 end
tags.drawnNames=tags.drawnNames+1
local bu,top,base=aA(av)
local g=ck and(tags.GLYPH_SIZE*av+4)or 0
local count=#pieces
local w=0
for i=1,count do
local ej=al(pieces[i],av,bu)ca[i]=ej
w=w+ej
end
w=w+g
local left=eu-w/2
local y=dr-(top+base)/2
local pk,cl,pY,cm=nil,nil,nil,nil
if bt~=nil then
cm=bt.mult or av
pk=cm/math.max(0.01,av)cl=bt.x-w*pk/2
pY=bt.y-(top+base)*pk/2
end
if ck then
dt.draw_glyph(ck,left+tags.GLYPH_SIZE*av/2,dr,tags.GLYPH_SIZE*av,cy,bi)end
local x=left+g
local px=cl~=nil and(cl+g*pk)or nil
local run=dt.outlined_run
for i=1,count do
local piece=pieces[i]
local ek=ca[i]if piece.kind=="text"then
if px~=nil then
run(piece.text,x,y,tags.NAME_TOKEN,piece.r,piece.g,piece.b,bi,av,px,pY,cm,piece.own)else
run(piece.text,x,y,tags.NAME_TOKEN,piece.r,piece.g,piece.b,bi,av,nil,nil,nil,piece.own)end
elseif piece.kind=="box"then
local el,du=bu*tags.BOX_SHARE,bu
local ev,by=x+av,dr-du/2
local t=math.max(1,av)
local a=bi*tags.BOX_ALPHA
for cN=1,4 do
local d3,d4,sw,sh=0,0,el,t
if cN==2 then d4=du-t
elseif cN==3 then sw,sh=t,du
elseif cN==4 then d3,sw,sh=el-t,t,du end
local from=nil
if px~=nil then
aE.x,aE.y=px+av*pk+d3*pk,bt.y-du*pk/2+d4*pk
aE.width,aE.height=sw*pk,sh*pk
from=aE
end
OF.util.rect(ev+d3,by+d4,sw,sh,piece.r,piece.g,piece.b,a,from)end
else
local dv,pad=OF.hud.star_slot(bu)
local pv=nil
if px~=nil then
aQ.x,aQ.y,aQ.side=px+pad*pk,bt.y-dv*pk/2,dv*pk
pv=aQ
end
OF.hud.name_star(piece.kind=="hollow"and"hollow"or"full",x,dr-bu/2,dr+bu/2,bi,pv,piece)end
x=x+ek
if px~=nil then px=px+ek*pk end
end
return w
end
tags.WORD_ROOM=16
tags.WORD_ROOM_SAMPLE="n"
local a5,bZ=nil,nil
local aR={x=0,y=0,mult=1}
local aH={x=0,y=0,mult=1}
local a6={}
local aB={}
function tags.word_room(d5)
local dw=OF.hud
if a5==nil or bZ~=dw.measure then
a5=dw.measure(string.rep(tags.WORD_ROOM_SAMPLE,tags.WORD_ROOM),tags.NAME_TOKEN,1)or 0
bZ=dw.measure
end
return a5*(d5 or 1)end
function tags.draw_worded(t,bw)
local b_=OF.hud
if b_==nil or type(t.cut)~="number"or type(b_.marquee_offset)~="function"then return false end
local ae,bI=t.scale,255*t.alpha
local b5=tags.drawnNames
local ag=tags.name_pieces(string.sub(t.name,1,t.cut),t.r,t.g,t.b)
local cn=aA(ae)
local nw=0
for i=1,#ag do nw=nw+al(ag[i],ae,cn)end
local room=tags.word_room(ae)if nw<=room or#ag==0 then return false end
local W=bY()
local word=tags.name_pieces(string.sub(t.name,t.cut+1),W[1],W[2],W[3])
local ww=0
for i=1,#word do ww=ww+al(word[i],ae,cn)end
local w=room+ww
local left=t.x-w/2
local _,top,base=aA(ae)
local y=t.y-(top+base)/2
local c2,aS,eo,bj=nil,nil,nil,nil
if bw~=nil then
bj=bw.mult or ae
c2=bj/math.max(0.01,ae)aS=bw.x-w*c2/2
eo=bw.y-(top+base)*c2/2
end
local frame=b_.marquee_frame("tag"..tostring(t.index),t.name)
local cO=math.max(1,cn)
local cz=nw-room+cO
local bx=math.max(0.01,ae)
local offset=b_.marquee_offset(cz/bx,frame)*bx
local aL=b_.marquee_offset(cz/bx,frame-1)if aL>offset/bx then aL=offset/bx end
local before=aL*bx
local run=b_.outlined_run
local bE=0
for i=1,#ag do
local piece=ag[i]if piece.kind=="text"then
local text=piece.text
local dP,ep=1,#text
while dP<=ep do
local c3=dP+1
while c3<=ep do
local c=string.byte(text,c3)if c<128 or c>191 then break end
c3=c3+1
end
local dQ=string.sub(text,dP,c3-1)dP=c3
local cV=b_.measure(dQ,tags.NAME_TOKEN,ae)or 0
local dR=left+bE-offset
local dS=cV>0 and(1-math.max(0,left-dR)/cV)or 0
local dA=math.max(0,math.min(1,((left+room)-(dR+cV))/cO))
local k=math.min(dS,dA)if dQ~=" "and k>0 then
if aS~=nil then
run(dQ,dR,y,tags.NAME_TOKEN,piece.r,piece.g,piece.b,bI*k,ae,aS+(bE-before)*c2,eo,bj,piece.own)else
run(dQ,dR,y,tags.NAME_TOKEN,piece.r,piece.g,piece.b,bI*k,ae,nil,nil,nil,piece.own)end
end
bE=bE+cV
end
else
local pw=al(piece,ae,cn)
local d6=left+bE-offset
local dT=1-math.max(0,left-d6)/math.max(1,pw)
local dB=math.max(0,math.min(1,((left+room)-(d6+pw))/cO))
local k=math.min(dT,dB)if k>0 then
a6[1]=piece
local from=nil
if aS~=nil then
aH.x,aH.y,aH.mult=aS+(bE-before+pw/2)*c2,bw.y,bj
from=aH
end
tags.draw_name(a6,d6+pw/2,t.y,ae,bI*k,from)a6[1]=nil
end
bE=bE+pw
end
end
for i=#aB,1,-1 do aB[i]=nil end
for i=1,#word do aB[i]=word[i]end
local from=nil
if aS~=nil then
aR.x,aR.y,aR.mult=aS+(room+ww/2)*c2,bw.y,bj
from=aR
end
tags.draw_name(aB,left+room+ww/2,t.y,ae,bI,from)tags.drawnNames=b5+1
return true
end
tags.slid={}
function tags.slide_from(index,x,y,d7)
local now=get_global_timer~=nil and get_global_timer()or 0
local T=tags.slid[index]
local aX=nil
if T~=nil and T.at==now-1
and math.abs(T.x-x)<=tags.SLIDE_MOST and math.abs(T.y-y)<=tags.SLIDE_MOST then
aX=T.from
if aX==nil then aX={};T.from=aX end
aX.x,aX.y,aX.mult=T.x,T.y,T.mult
end
if T==nil then T={};tags.slid[index]=T end
if T.at~=now then T.x,T.y,T.mult,T.at=x,y,d7,now end
return aX
end
tags.LOBBY_RANGE=8000
local R={x=0,y=0,z=0}
local G={x=0,y=0,z=0}
local bF={}tags.lastLobby={}
function tags.lobby_wanted()
local eq=OF.rules
if eq==nil then return true end
local v=type(eq.value)=="function"and eq.value("nametags")or nil
if type(v)~="number"and type(eq.tag_shape)=="function"then v=eq.tag_shape()end
return v~=0
end
local function bk()
local get=rawget(_G,"obj_get_first_with_behavior_id")
local id=rawget(_G,"id_bhvActSelector")if type(get)~="function"or id==nil then return false end
local ok,o=pcall(get,id)return ok and o~=nil
end
local function a_(i)if asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(i)then return true end
if OF.groups.hides_body(i)then return true end
return false
end
local aY={}tags.seatPicks=aY
local function bG(i,d8,cA)
local t=get_global_timer~=nil and get_global_timer()or 0
local e=aY[i]if e==nil then
e={}aY[i]=e
end
local pass=OF.hudPass or 0
if e.at==t and e.pass~=pass and e.np==d8 then return e end
e.at,e.np,e.pass=t,d8,pass
e.hidden=a_(i)if e.hidden then return e end
local aF=tags.hook_answer(i,nil)
local name=d8.name
if type(aF)=="string"then name=aF
elseif type(aF)=="table"and aF.name~=nil then name=aF.name end
e.name=name
e.cut=nil
if type(name)=="string"and name~=""then
e.cut=(type(aF)=="string")and tags.name_cut(i,aF)or nil
local r,g,b=255,255,255
if cA~=nil then r,g,b=cA(i)end
e.r,e.g,e.b=r or 255,g or 255,b or 255
end
return e
end
tags.seat_pick=bG
function tags.lobby_list()
local out={}tags.lastLobby=out
tags.lobbyWhy=nil
if tags.round_screen()then tags.lobbyWhy="round"return out end
if tags.no_tags_here()then tags.lobbyWhy="hiding"return out end
if not tags.lobby_wanted()then tags.lobbyWhy="rule"return out end
if not asks(OF.util,"world_screen")then tags.lobbyWhy="util"return out end
local mine=gNetworkPlayers[0]
local c4=gLakituState
if mine==nil or c4==nil or c4.pos==nil or mine.currAreaSyncValid==false then
tags.lobbyWhy="sync"return out
end
local b0=rawget(_G,"gNametagsSettings")
local cb=tags.own_shown()
local dC=b0~=nil and b0.showHealth==true
local count=rawget(_G,"network_player_connected_count")if not cb and type(count)=="function"and count()<=1 then tags.lobbyWhy="alone"return out end
if bk()then tags.lobbyWhy="acts"return out end
tags.heard_pass()
local cB=rawget(_G,"is_player_active")
local dY=rawget(_G,"djui_hud_get_fov_coeff")
local cC=asks(OF.modifiers,"mirror_world_pos")and OF.modifiers.mirror_world_pos or nil
local dD=asks(OF.util,"player_color")and OF.util.player_color or nil
local cP=nil
local c5,c6=tags.screen_size()for i=cb and 0 or 1,(MAX_PLAYERS or 16)-1 do
local m,dE=gMarioStates[i],gNetworkPlayers[i]if m~=nil and dE~=nil and dE.connected and m.pos~=nil
and(type(cB)~="function"or cB(m)~=0)and dE.currAreaSyncValid~=false and not U[m.action]and not(m.marioBodyState~=nil and m.marioBodyState.mirrorMario)and not(i==0 and m.action==ACT_FIRST_PERSON)then
local er,ew,ex=tags.head_point(m)if er~=nil then
G.x,G.y,G.z=er,ew,ex
if cC~=nil then
local moved=cC(G,G)if moved~=nil and moved~=G then
G.x,G.y,G.z=moved.x,moved.y,moved.z
end
end
local e=nil
if not tags.behind_lens(c4,G.x,G.y,G.z)and OF.util.world_screen(G,R)and tags.on_screen(R.x,R.y,c5,c6)then
e=bG(i,dE,dD)if e.hidden then e=nil end
end
if e~=nil then
local name=e.name
if type(name)=="string"and name~=""then
local dx,dy,dz=G.x-c4.pos.x,G.y-c4.pos.y,G.z-c4.pos.z
local dF=math.sqrt(dx*dx+dy*dy+dz*dz)
local S=tags.SCALE
local k=1-(dF-S.from)/math.max(1,tags.LOBBY_RANGE-S.from)*(S.most-S.least)
local scale=math.max(S.least,math.min(S.most,k))
local a=1
if i~=0 then a=math.min(255,(dE.fadeOpacity or 32)*8)/255 end
local cW=tonumber(R.z)or-1000
local dG=0
if cW<-1 then
if cP==nil then cP=type(dY)=="function"and dY()or 1 end
dG=(-300/cW)*cP
end
a=a*math.max(0,math.min(1,4-dG))if a>0.02 then
local n=#out+1
local row=bF[n]if row==nil then row={};bF[n]=row end
row.index,row.x,row.y,row.scale,row.alpha=i,R.x,R.y,scale,a
row.name,row.distance,row.r,row.g,row.b=name,dF,e.r,e.g,e.b
row.cut=e.cut
row.health=(dC and i~=0)and m.health or nil
out[n]=row
end
end
end
end
end
end
if#out>1 then table.sort(out,tags.FARTHEST_FIRST)end
tags.lastLobby=out
return out
end
local function b6(t,co)
local cQ=rawget(_G,"hud_render_power_meter_interpolated")
local cp=rawget(_G,"hud_render_power_meter")if t.health==nil or(cQ==nil and cp==nil)then return end
local bz=38*t.scale
local dH=aA(t.scale)
local x,y=t.x-bz/2,t.y-dH/2-bz-2
djui_hud_set_color(255,255,255,math.floor(255*t.alpha))if co~=nil and cQ~=nil then
local bJ=38*(co.mult or t.scale)cQ(t.health,co.x-bJ/2,co.y-dH/2-bJ-2,bJ,bJ,x,y,bz,bz)elseif cp~=nil then
cp(t.health,x,y,bz,bz)end
djui_hud_set_color(255,255,255,255)end
local function bl()
local list=tags.lobby_list()for _,t in ipairs(list)do
local cR=tags.slide_from(t.index,t.x,t.y,t.scale)if t.cut==nil or not tags.draw_worded(t,cR)then
local pieces=t.cut~=nil and tags.worded_pieces(t.name,t.cut,t.r,t.g,t.b)or tags.name_pieces(t.name,t.r,t.g,t.b)tags.draw_name(pieces,t.x,t.y,t.scale,255*t.alpha,cR)end
b6(t,cR)end
end
local function bn()
local cc=OF.hud
if cc==nil or P()==nil then return end
local modes=OF.gamemodes
if modes~=nil and type(modes.hears_round)=="function"and not modes.hears_round()then
return
end
if cc.blocked()or OF.util.menu_has_screen()then return end
local list=tags.round_list()for _,t in ipairs(list)do
local a=255*t.alpha
local bA=t.scale
local r,g,b=cc.colour(t.tone)
local pieces=tags.name_pieces(t.name,r,g,b)
local d9=tags.slide_from(t.index,t.x,t.y,bA)
local w=tags.draw_name(pieces,t.x,t.y,bA,a,d9,t.glyph,t.tone)if t.health~=nil then
local p=t.pulse or 0
local ea=math.max(24,w)+6*bA*p
local es=math.max(2,4*bA)+3*bA*p
local left=t.x-ea/2
local by=t.y+10*bA+2
local eb=t.health>=0.625 and"good"or(t.health>=0.375 and"warn"or"bad")cc.rect(left-1,by-1,ea+2,es+2,cc.C.outline,a*0.8)cc.rect(left,by,ea*t.health,es,eb,a)end
end
end
local function cD()if asks(OF.speedrun,"board_up")and OF.speedrun.board_up()then return end
if tags.round_screen()then
bn()else
bl()end
end
function tags.round_screen()if P()==nil then return false end
if asks(OF.groups,"round_here")and not OF.groups.round_here()then return false end
return true
end
local function bH()
local cX,aT=OF.hud,OF.modeworld
if cX==nil then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local cE=asks(aT,"own_pass_begin")and asks(aT,"own_pass_end")if cE then aT.own_pass_begin()end
local dU=type(cX.runs_begin)=="function"and cX.runs_begin()==true
local ok,et=pcall(cD)if dU then cX.runs_end()end
if cE then aT.own_pass_end()end
if not ok then error(et,0)end
end
local function a2()if not asks(OF.rules,"hold_engine_tags")then return end
OF.rules.hold_engine_tags(HOOK_ON_HUD_RENDER_BEHIND~=nil or P()~=nil or tags.no_tags_here())end
tags.engine_tags=a2
tags.render_behind=bH
if HOOK_ON_HUD_RENDER_BEHIND~=nil then
hook_event(HOOK_ON_HUD_RENDER_BEHIND,bH,{group="any"})end
hook_event(HOOK_UPDATE,a2)
function tags.build_row(panel)if panel==nil or panel.row==nil then return nil end
local on=tags.on()
local text=panel.tick(on,
OF.lang.t("Who is away or muted, over their head"))
local r,g,b=255,255,255
local help=OF.lang.t("away, muted and typing, over a head, and + while their menu is open")if not on then
r,g,b=150,150,150
else
local note=tags.note()if note~=nil then
help=OF.lang.t(note)r,g,b=150,150,150
end
end
return panel.with_help(panel.row(text,r,g,b,function()
OF.util.report(tags.set(not tags.on()))end),help)end
function tags.ready()return true
end
