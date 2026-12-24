OF=OF or{}
OF.runsave=OF.runsave or{}
local J=OF.runsave
local groups=OF.groups
local function asks(t,name)return t~=nil and type(t[name])=="function"end
local function opt(name,fallback,...)
local fn=rawget(_G,name)if type(fn)~="function"then return fallback end
local ok,a,b=pcall(fn,...)if not ok then return fallback end
if a==nil then return fallback end
return a,b
end
local function X(v,b)return math.floor((tonumber(v)or 0)/b)%2==1 end
J.HOME_KEY="ofRsH"J.STORE_KEY="rs_cell"J.PACKET_SHARE="rsshare"J.TAG_DDD,J.TAG_MIST=0xD7,0xA5
J.NODE_DDD,J.NODE_MIST=0x107,0x1205
J.COURSES=25
J.EXISTS=SAVE_FLAG_FILE_EXISTS or 1
J.CAP_BITS=(SAVE_FLAG_CAP_ON_GROUND or 0x10000)+(SAVE_FLAG_CAP_ON_KLEPTO or 0x20000)+(SAVE_FLAG_CAP_ON_UKIKI or 0x40000)+(SAVE_FLAG_CAP_ON_MR_BLIZZARD or 0x80000)J.GATES={{"gLevelValues","infiniteStairsRequirement"},{"gLevelValues","wingCapLookUpReq"},{"gBehaviorValues","MipsStar1Requirement"},{"gBehaviorValues","MipsStar2Requirement"},{"gBehaviorValues","ToadStar1Requirement"},{"gBehaviorValues","ToadStar2Requirement"},{"gBehaviorValues","ToadStar3Requirement"},{"gBehaviorValues","GrateStarRequirement"},}J.TEMPLATE={{(COURSE_DDD or 9)-1,1},{(COURSE_CCM or 4)-1,16},{(COURSE_JRB or 3)-1,1}}J.state=J.state or{frame=0,rec=nil,win={},pre=nil,preFrame=-1,gates=nil,jrb=nil,levelFrame=0,pending=nil,returning=nil,doorText=false,hold=nil,hubs={},lids=0,stars=0,snow=nil,tagged=nil,setAt=0,lastFree=nil,hostIdle=0,hostBoot=true,wasActive=false}
local S=J.state
local function N()return math.floor(tonumber(opt("get_current_save_file_num",1))or 1)end
function J.home_file()
local h=gGlobalSyncTable~=nil and tonumber(gGlobalSyncTable[J.HOME_KEY])or nil
if h~=nil and h>=1 and h<=4 then return math.floor(h)end
return S.loadFile or N()end
function J.cell_file()return J.home_file()==4 and 3 or 4
end
function J.on_cell()return N()==J.cell_file()end
local function O()return groups~=nil and asks(groups,"mine")and groups.mine()~=groups.FREE
end
function J.active()return O()and J.on_cell()end
local function aN(backup)if opt("save_file_get_using_backup_slot",nil)~=backup then
opt("save_file_set_using_backup_slot",nil,backup)end
end
local function ae()aN(true)end
local function ag()aN(false)end
J.HUBS={{vanilla=LEVEL_CASTLE_GROUNDS},{vanilla=LEVEL_CASTLE},{vanilla=LEVEL_CASTLE_COURTYARD},}
function J.register()if type(level_register)~="function"or groups==nil then return 0 end
local rows={}for _,row in ipairs(groups.HUB_CLONES or{})do rows[row.vanilla]=row end
local n=0
for file=1,4 do
S.hubs[file]=S.hubs[file]or{}for _,hub in ipairs(J.HUBS)do
local row=rows[hub.vanilla]
local part=row~=nil and type(row.short)=="string"and row.short:gsub("^of_hub_","")or nil
local entry=part~=nil and("level_of_hubf"..file.."_"..part.."_entry")or""
local have=true
if type(mod_file_exists)=="function"then
local ok,b_=pcall(mod_file_exists,"levels/"..entry..".lvl")if ok and b_==false then have=false end
end
if have and row~=nil and part~=nil and S.hubs[file][hub.vanilla]==nil then
local ok,number=pcall(level_register,entry,COURSE_NONE or 0,row.name,"of_hubf"..file..part,row.reach,row.echo[1],row.echo[2],row.echo[3])number=ok and tonumber(number)or nil
if number~=nil and number>=50 then
number=math.floor(number)S.hubs[file][hub.vanilla]=number
groups.add_clone(number,hub.vanilla)n=n+1
end
end
end
end
return n
end
function J.hub_for(vanilla,g)if g==nil or g==groups.FREE then return nil end
local cn=S.hubs[J.cell_file()]return cn~=nil and cn[vanilla]or nil
end
local G={f=0,phase="idle",began=0,since=0,floorB=0,floorL=0,base=0,rel=0}
OF.transition=G
G.IN,G.LOGO_IN,G.MIN_HOLD=9,8,24
G.OUT,G.SETTLE,G.NOLOAD,G.HARD=12,9,45,150
G.SHINE_PASS,G.SHINE_PAUSE,G.SHINE_MAX=30,12,0.48
G.ROWS,G.TEXT_ROWS,G.STRIPS=24,6,8
G.SIZE=0.45
local function aO(v)return v<0 and 0 or(v>1 and 1 or v)end
G.OWNERS={["mode start"]="MODE",["mode end"]="MODE",["run start"]="RUN",["run end"]="RUN"}G.EXTEND={warp=true,curtain=true}G.REOPEN=90
G.RETURN_WINDOW=300
function G.mine_ok(why)
local want=G.OWNERS[why]if want==nil or groups==nil or type(groups.mine)~="function"then return true end
return groups.mine()==groups[want]end
function G.watch()
local bV=G
if groups==nil or type(groups.mine)~="function"then return end
local mine=groups.mine()
local gm=OF.gamemodes
local az=mine==groups.MODE and gm~=nil and type(gm.state)=="function"and gm.state()~=gm.OFF
local aJ=mine==groups.RUN
if mine~=groups.FREE then bV.lastIn=bV.f end
if bV.wasMode==nil then bV.wasMode,bV.wasRun=az,aJ return end
if az~=bV.wasMode then
bV.wasMode=az
if az then
local b0=type(gm.current)=="function"and gm.current()or nil
local nm=b0~=nil and type(b0.name)=="string"and OF.lang~=nil
and OF.lang.t(b0.name)or nil
bV.open("mode start",nm~=nil and"Starting"or nil,nm)else
bV.open("mode end","Back to","the lobby")end
end
if aJ~=bV.wasRun then
bV.wasRun=aJ
if aJ then
local sr=OF.speedrun
local cA=sr~=nil and type(sr.run_name)=="function"and sr.run_name()or nil
bV.open("run start",cA~=nil and"Starting"or nil,cA)else
bV.open("run end","Back to","the lobby")end
end
end
function G.begin(why,label,what,cg)
local aP=G
if aP.EXTEND[why]then
aP.watch()if aP.phase=="idle"and cg=="return"and aP.lastIn~=nil
and aP.f-aP.lastIn<aP.RETURN_WINDOW and aP.returnFor~=aP.lastIn then
aP.returnFor=aP.lastIn
aP.open(aP.wasRun and"run end"or"mode end","Back to","the lobby")return
end
if aP.phase=="idle"then return end
elseif aP.OWNERS[why]~=nil then
if not aP.mine_ok(why)then return end
if aP.phase=="idle"and aP.closed~=nil and aP.closed.why==why
and aP.f-aP.closed.at<aP.REOPEN then
return
end
end
aP.open(why,label,what)end
function G.open(why,label,what)
local bb=G
if bb.phase=="idle"then
bb.began,bb.floorB,bb.floorL=bb.f,0,0
bb.base=groups~=nil and groups.loads or 0
else
bb.floorB,bb.floorL=bb.alphas()end
if bb.phase=="idle"then bb.shineAt,bb.label,bb.what=nil,nil,nil end
if label~=nil then bb.label,bb.what=label,what end
bb.phase,bb.since,bb.why="hold",bb.f,why
end
function G.alphas()
local bJ=G
if bJ.phase=="idle"then return 0,0 end
if bJ.phase=="out"then
local k=1-aO((bJ.f-bJ.rel)/bJ.OUT)return k*bJ.outB,k*bJ.outL
end
local b=bJ.f-bJ.since
return aO(bJ.floorB+b/bJ.IN),aO(bJ.floorL+(b-bJ.IN*(1-bJ.floorB))/bJ.LOGO_IN)end
function G.active()return G.phase~="idle"end
function G.close()
local cR=G
cR.phase="idle"cR.closed={why=cR.why,at=cR.f}end
function G.publish()
local cS=G
local up=cS.phase~="idle"if up==(cS.rowUp==true)then return end
cS.rowUp=up
if OF.util~=nil and type(OF.util.publish_row)=="function"then
OF.util.publish_row(0,"ofTrans",up and 1 or 0)end
end
function G.any_up(list)for _,e in ipairs(list or{})do
local cB=type(e)=="table"and e.localIndex or e
local row=type(cB)=="number"and gPlayerSyncTable~=nil and gPlayerSyncTable[cB]or nil
if row~=nil and tonumber(row.ofTrans)==1 then return true end
end
return false
end
function G.step(bd)
local aK=G
aK.f=aK.f+1
if aK.phase=="idle"then return end
local over=aK.f-aK.began>=aK.HARD
if aK.phase=="out"then
if aK.f-aK.rel>=aK.OUT+aK.SETTLE or over then aK.close()end
return
end
local b=aK.f-aK.since
local ch=b>=aK.IN+aK.LOGO_IN+aK.MIN_HOLD
if over or(ch and bd)then
if over then aK.close()return end
aK.outB,aK.outL=aK.alphas()aK.phase,aK.rel="out",aK.f
end
end
function G.loaded()
local cr=G
if S.pending~=nil or S.returning~=nil or S.curtain~=nil then return false end
if groups==nil then return cr.f-cr.since>=cr.NOLOAD end
if(groups.loads or 0)<=cr.base and cr.f-cr.since<cr.NOLOAD then return false end
if type(groups.arrived)=="function"and groups.arrived()~=true then return false end
if OF.scaler~=nil and type(OF.scaler.course_read)=="function"and not OF.scaler.course_read()then
return false
end
return true
end
function G.draw()
local ap=G
local cC,bW=ap.alphas()if cC<=0 and bW<=0 then return end
djui_hud_set_resolution(RESOLUTION_DJUI)
local w,h=djui_hud_get_screen_width(),djui_hud_get_screen_height()djui_hud_set_color(0,0,0,math.floor(cC*255+0.5))djui_hud_render_rect(0,0,w,h)if bW<=0 then return end
if ap.info==nil then
ap.info=false
if get_texture_info~=nil then
local ok,bf=pcall(get_texture_info,"oflogo512")if ok and type(bf)=="table"and(bf.width or 0)>0 and(bf.height or 0)>0 then
ap.info=bf
end
end
end
if not ap.info then return end
local bX=FONT_MENU~=nil and djui_hud_set_font~=nil and djui_hud_measure_text~=nil
local cD=type(ap.label)=="string"and ap.label or"Loading"
local what=type(ap.what)=="string"and ap.what~=""and ap.what or nil
local b1,g2=h*0.035,h*0.008
local h1=what and h*0.045 or h*0.07
local h2=what and h*0.07 or 0
local bS=h1+(what and(g2+h2)or 0)
local aL=math.min(h*ap.SIZE,h*0.94-b1-bS)
local b2=(h-(aL+b1+bS))/2
local size=aL*(1+0.015*math.sin(ap.f*math.pi/30))
local x0,top=(w-size)/2,b2+(aL-size)/2
local sx,sy=size/ap.info.width,size/ap.info.height
local lines={}if bX then
djui_hud_set_font(FONT_MENU)
local function put(text,hh,y,cE,cs)
local ts=hh/48
local tw=djui_hud_measure_text(text)*ts
if tw>w*0.8 then ts=ts*w*0.8/tw tw=w*0.8 end
lines[#lines+1]={text=text,ts=ts,tw=tw,tx=(w-tw)/2,ty=y+(hh-48*ts)/2,dim=cE,dots=cs}end
local y1=b2+aL+b1
put(cD,h1,y1,what~=nil,what~=nil and math.floor(ap.f/10)%4 or nil)if what then put(what,h2,y1+h1+g2,false,nil)end
end
djui_hud_set_color(255,255,255,math.floor(bW*255+0.5))djui_hud_render_texture(ap.info,x0,top,sx,sy)for _,L in ipairs(lines)do
djui_hud_set_color(255,255,0,math.floor(bW*(L.dim and 0.8 or 1)*255+0.5))djui_hud_print_text(L.text,L.tx,L.ty,L.ts)if L.dots~=nil and L.dots>0 then
djui_hud_print_text(string.rep(".",L.dots),L.tx+L.tw,L.ty,L.ts)end
end
if bW>=1 and ap.shineAt==nil then ap.shineAt=ap.f end
if ap.shineAt==nil or djui_hud_render_texture_tile==nil then return end
local k=((ap.f-ap.shineAt)%(ap.SHINE_PASS+ap.SHINE_PAUSE))/ap.SHINE_PASS
if k>=1 then return end
local bw,aM=size*0.30,size*0.35
local lo,hi=x0,x0+size
for _,L in ipairs(lines)do lo,hi=math.min(lo,L.tx),math.max(hi,L.tx+L.tw)end
local c=lo-bw/2-aM/2+(hi-lo+bw+aM)*k
local cz,S=ap.ROWS,ap.STRIPS
local function aq(i)
local u=math.abs((i-0.5)/S*2-1)
local v=1-u
return ap.SHINE_MAX*bW*v*v*(3-2*v)end
for r=1,cz do
local v=(r-0.5)/cz
local cF=c+aM*(0.5-v)
local ry,cV=top+size*(r-1)/cz,size/cz
local cG,co=(r-1)*ap.info.height/cz,ap.info.height/cz
for i=1,S do
local l,rr=cF-bw/2+bw*(i-1)/S,cF-bw/2+bw*i/S
local a=aq(i)
local cl,cH=math.max(l,x0),math.min(rr,x0+size)if cH>cl and a>0 then
djui_hud_set_color(255,255,255,math.floor(a*255+0.5))
local cp=(cH-cl)/sx
djui_hud_render_texture_tile(ap.info,cl,ry,sx*co/cp,sy,(cl-x0)/sx,cG,cp,co)end
end
end
if djui_hud_set_scissor~=nil and djui_hud_reset_scissor~=nil then
local TR=ap.TEXT_ROWS
for _,L in ipairs(lines)do
for r=1,TR do
local v=(r-0.5)/TR
local cI=c+aM*(0.5-v)
local cT,cU=L.ty+48*L.ts*(r-1)/TR,48*L.ts/TR
for i=1,S do
local l,rr=cI-bw/2+bw*(i-1)/S,cI-bw/2+bw*i/S
local ct,cJ=math.max(l,L.tx),math.min(rr,L.tx+L.tw)
local a=aq(i)if cJ>ct and a>0 then
djui_hud_set_scissor(ct,cT,cJ-ct,cU)djui_hud_set_color(255,255,255,math.floor(a*255+0.5))djui_hud_print_text(L.text,L.tx,L.ty,L.ts)djui_hud_reset_scissor()end
end
end
end
end
end
local ah
function J.before_warp(level,area,aj,b3,why)if not O()then
if why=="save cell"or S.returning~=nil or N()==J.home_file()then return false end
if not J.go_home_file()then return false end
S.homeNext={level=level,area=area,act=aj,node=b3,why=why}return true
end
if J.on_cell()then return false end
if asks(groups,"pinned_list")and groups.pinned_list(groups.mine())then return false end
if S.pending~=nil then
if why~="save cell"and S.pending.level==level and S.pending.act==aj then return true end
return false
end
local kind=groups.kind_of(level)if kind~="course"and kind~="secret"then return false end
if S.hubs[J.cell_file()]==nil or S.hubs[J.cell_file()][LEVEL_CASTLE_GROUNDS]==nil then return false end
S.pending={level=level,area=area,act=aj,node=b3,why=why,frame=S.frame}ah()groups.warp(LEVEL_CASTLE_GROUNDS,1,1,nil,"save cell")return true
end
if groups~=nil then
function groups.hopPending()return S.pending~=nil or S.returning~=nil
end
end
local function aA()
local np=gNetworkPlayers[0]return np~=nil and np.currLevelSyncValid and np.currAreaSyncValid
and not(asks(groups,"warping")and groups.warping())end
S.curtain=S.curtain or nil
function J.curtain_on()
local c=S.curtain
if c==nil then return false end
if S.pending~=nil or S.returning~=nil then c.since=nil return true end
local loads=groups~=nil and groups.loads or 0
c.since=c.since or S.frame
c.base=c.base or loads
if loads>c.base or S.frame-c.since>90 then S.curtain=nil return false end
return true
end
function ah()if S.curtain==nil then S.curtain={armed=S.frame}end
S.curtain.since,S.curtain.base=nil,nil
if OF.transition~=nil then OF.transition.begin("curtain")end
end
local function aQ()
local p=S.pending
if p==nil then return end
if S.frame-p.frame>600 or not O()then S.pending=nil return end
if not J.on_cell()or not aA()then return end
S.pending=nil
groups.warp(p.level,p.area,p.act,p.node,p.why)end
local T=groups~=nil and groups.return_place or nil
function J.go_home_file()
local cq=S.hubs[J.home_file()]
local level=cq~=nil and cq[LEVEL_CASTLE_GROUNDS]or nil
if level==nil or type(warp_to_warpnode)~="function"then return false end
ag()
local bK=warp_to_warpnode(level,1,0,0x04)==true
if not bK and asks(groups,"hack_entry")then
local entry=groups.hack_entry(LEVEL_CASTLE_GROUNDS)if entry~=nil then bK=warp_to_warpnode(level,entry.area,0,entry.node)==true end
end
if not bK then return false end
S.returning={frame=S.frame}ah()return true
end
if groups~=nil and T~=nil then
function groups.return_place()if N()~=J.home_file()and J.go_home_file()then return"file"end
return T()end
end
local function bq()if O()then S.returning,S.homeNext=nil,nil return end
ag()if S.returning~=nil then
if S.frame-S.returning.frame>600 then S.returning,S.homeNext=nil,nil return end
if N()~=J.home_file()or not aA()then return end
S.returning=nil
local R=S.homeNext
S.homeNext=nil
if R~=nil then
groups.warp(R.level,R.area,R.act,R.node,R.why)return
end
if T~=nil then T()end
return
end
if N()==J.home_file()then S.homeTries=0 return end
if S.frame>150 and S.frame%30==0 and aA()and(S.homeTries or 0)<J.HOME_TRIES then
S.homeTries=(S.homeTries or 0)+1
J.go_home_file()end
end
J.HOME_TRIES=2
local function aB(key)return{key=key,stars={},coins={},cannons={},flags=0,moved=false,fresh=true}end
local function aC()
local cu=N()-1
local r=aB(nil)for c=0,J.COURSES-1 do
r.stars[c]=tonumber(opt("save_file_get_star_flags",0,cu,c))or 0
if c<15 then r.coins[c]=tonumber(opt("save_file_get_course_coin_score",0,cu,c))or 0 end
if opt("save_file_is_cannon_unlocked",0,cu,c)==1 then r.cannons[c]=true end
end
r.flags=(tonumber(opt("save_file_get_flags",0))or 0)&~J.EXISTS
r.moved=X(r.flags,SAVE_FLAG_DDD_MOVED_BACK or 0x100)return r
end
local function bg()if not O()then return nil end
local g=groups.mine()if g==groups.PRACTICE then return"P"..tostring(groups.serial(g)or 0)end
return(g==groups.RUN and"R"or"M")..tostring(groups.serial(g)or 0)end
function J.record()return S.rec
end
function J.has_star(aZ,bL)
local r=S.rec
if r==nil then return false end
return X(r.stars[aZ]or 0,2^bL)end
function J.course_total()
local r=S.rec
if r==nil then return 0 end
local n=0
for c=0,J.COURSES-1 do
local v=r.stars[c]or 0
for b=0,6 do if X(v,2^b)then n=n+1 end end
end
return n
end
function J.total()
local castle=tonumber(opt("save_file_get_course_star_count",0,N()-1,-1))or 0
return J.course_total()+castle
end
function J.star_bits(a_)
local r=S.rec
return r~=nil and(r.stars[a_]or 0)or 0
end
local function aH()
local modes=OF.gamemodes
if modes==nil or not asks(modes,"current")then return false end
local mode=modes.current()return mode~=nil and mode.collectsStars==true
end
local function share(kind,course,bits)if groups.mine()~=groups.MODE or OF.util==nil then return end
local data={ofp=J.PACKET_SHARE,ser=groups.serial(groups.MODE),k=kind,c=course,b=bits}for _,cK in ipairs(groups.audience(groups.MODE))do
if cK~=0 then OF.util.send_to_player(cK,data,false,{plain=true})end
end
end
local function apply(kind,course,bits)
local r=S.rec
if r==nil then return end
if kind=="s"then r.stars[course]=(r.stars[course]or 0)|bits
elseif kind=="c"then r.cannons[course]=true
elseif kind=="f"then r.flags=r.flags|bits
elseif kind=="u"then r.flags=r.flags&~bits
elseif kind=="m"then r.moved=bits==1 end
end
local function bM(data)if data==nil or data.ofp~=J.PACKET_SHARE then return end
if groups.mine()~=groups.MODE or tonumber(data.ser)~=groups.serial(groups.MODE)then return end
local li=type(data.from)=="number"and network_local_index_from_global(data.from)or nil
if li==nil or li<=0 or groups.of(li)~=groups.MODE then return end
local course,bits=tonumber(data.c)or 0,tonumber(data.b)or 0
if course<0 or course>=J.COURSES or bits<0 then return end
if data.k=="s"or data.k=="c"or data.k=="f"or data.k=="u"or data.k=="m"then
apply(data.k,math.floor(course),math.floor(bits))end
end
local function a4()
local b4=J.cell_file()-1
ae()for c=0,J.COURSES-1 do
local s=tonumber(opt("save_file_get_star_flags",0,b4,c))or 0
if opt("save_file_is_cannon_unlocked",0,b4,c)==1 then s=s|0x80 end
if s~=0 then opt("save_file_remove_star_flags",nil,b4,c,s)end
if c<15 then
local want=S.rec~=nil and(S.rec.coins[c]or 0)or 0
if(tonumber(opt("save_file_get_course_coin_score",0,b4,c))or 0)~=want then
opt("save_file_set_course_coin_score",nil,b4,c,want)end
end
end
end
local function ab()
local cL=J.cell_file()-1
ag()for _,t in ipairs(J.TEMPLATE)do
local have=tonumber(opt("save_file_get_star_flags",0,cL,t[1]))or 0
if not X(have,t[2])then opt("save_file_set_star_flags",nil,cL,t[1],t[2])end
end
ae()end
local function ai(r)
local modes=OF.gamemodes
local mode=modes~=nil and asks(modes,"current")and modes.current()or nil
if mode==nil then return false end
local save=OF.save
if mode.capsUnlocked==true or mode.castleOpen==true then
for _,cv in ipairs(save~=nil and save.CAP_FLAGS or{})do r.flags=r.flags|cv end
end
if mode.castleOpen~=true then return true end
for _,entry in ipairs(save~=nil and save.FLAGS or{})do
if entry.key~="moat"and type(entry.flag)=="number"then r.flags=r.flags|entry.flag end
end
local b5=save~=nil and save.CASTLE_SECRET_MASK or 0x1F
r.flags=r.flags|(b5<<24)for c=0,J.COURSES-1 do
local b6=0x7F
if save~=nil and type(save.course_mask)=="function"then
local ok,m=pcall(save.course_mask,c+1)if ok and type(m)=="number"then b6=m end
end
r.stars[c]=(r.stars[c]or 0)|b6
if c<15 then r.cannons[c]=true end
end
return true
end
J.open_record=ai
local function U(r)
local out=aB(r.key)out.flags,out.moved=r.flags,r.moved
for c,v in pairs(r.stars)do out.stars[c]=v end
for c,v in pairs(r.coins)do out.coins[c]=v end
for c,v in pairs(r.cannons)do out.cannons[c]=v end
return out
end
function J.record_copy()if S.rec==nil then return nil end
return U(S.rec)end
function J.record_put(r)if type(r)~="table"or groups.mine()~=groups.PRACTICE or S.rec==nil then return false end
local key=S.rec.key
S.rec=U(r)S.rec.key=key
S.rec.fresh=false
return true
end
local function aR(key)if groups.mine()==groups.PRACTICE then
S.rec=S.lastFree~=nil and U(S.lastFree)or aB(key)S.rec.key=key
elseif groups.mine()==groups.MODE and S.lastFree~=nil then
S.rec=U(S.lastFree)S.rec.key=key
ai(S.rec)elseif groups.mine()==groups.MODE then
S.rec=aB(key)ai(S.rec)else
S.rec=aB(key)if type(J.runSeed)=="function"then
local ok,bits=pcall(J.runSeed)if ok and type(bits)=="number"then S.rec.flags=math.floor(bits)end
end
end
S.rec.fresh=false
a4()ab()end
local function project(m)
local r=S.rec
if r==nil then return end
ae()
local f=tonumber(opt("save_file_get_flags",0))or 0
local a5=f&~r.flags&~J.EXISTS
if a5~=0 then opt("save_file_clear_flags",nil,a5)end
local missing=r.flags&~f&~J.EXISTS&~J.CAP_BITS
if missing~=0 and S.frame>=S.setAt then
opt("save_file_set_flags",nil,missing)S.setAt=S.frame+30
end
S.pre=tonumber(opt("save_file_get_flags",0))or 0
S.preValid=true
local total=J.total()m.numStars=total
opt("hud_set_value",nil,HUD_DISPLAY_STARS,total)end
local function ci()
local r=S.rec
if r==nil or not S.preValid or S.pre==nil then return end
S.preValid=false
ae()
local now=tonumber(opt("save_file_get_flags",0))or 0
local added=now&~S.pre&~J.EXISTS
local removed=S.pre&~now&~J.EXISTS
if added~=0 then r.flags=r.flags|added;share("f",0,added)end
if removed~=0 then r.flags=r.flags&~removed;share("u",0,removed)end
end
local function al(why)
local w=S.win
if w.geo~=nil or w.pick~=nil or w.cannon~=nil then
if why~=nil and asks(groups,"fault")then groups.fault("save window left open",why)end
w.geo,w.pick,w.cannon=nil,nil,nil
end
if J.active()then ae()end
end
local function br()
local m=gMarioStates[0]if m==nil or m.area==nil or m.area.root==nil then return 0 end
local found=0
local function walk(n,bT)if n==nil or bT>60 then return end
local first,guard=n,0
repeat
if n.type==GRAPH_NODE_TYPE_GENERATED_LIST then
local g=cast_graph_node(n)if g~=nil and(n.hookProcess or 0)==0 then
if g.parameter==J.NODE_DDD then n.hookProcess=J.TAG_DDD found=found+1 end
if g.parameter==J.NODE_MIST then n.hookProcess=J.TAG_MIST found=found+1 end
end
end
if n.children~=nil then walk(n.children,bT+1)end
n=n.next
guard=guard+1
until n==nil or n==first or guard>400
end
walk(m.area.root.node,0)return found
end
local function bh(bN)
local mk=bN.hookProcess
if mk~=J.TAG_DDD and mk~=J.TAG_MIST then return end
if not J.active()or S.rec==nil then return end
if mk==J.TAG_DDD and J.has_star((COURSE_DDD or 9)-1,0)then
ag()
local f=tonumber(opt("save_file_get_flags",0))or 0
local moved=SAVE_FLAG_DDD_MOVED_BACK or 0x100
if S.rec.moved and not X(f,moved)then opt("save_file_set_flags",nil,moved)elseif not S.rec.moved and X(f,moved)then opt("save_file_clear_flags",nil,moved)end
S.win.geo=mk
elseif mk==J.TAG_MIST and J.has_star((COURSE_JRB or 3)-1,0)then
bN.flags=bN.flags&0xFF
ag()S.win.geo=mk
end
end
local function bs(cw)
local cM=cw.hookProcess
if S.win.geo==nil or cM~=S.win.geo then return end
if cM==J.TAG_DDD and S.rec~=nil and not S.rec.moved then
if X(tonumber(opt("save_file_get_flags",0))or 0,SAVE_FLAG_DDD_MOVED_BACK or 0x100)then
S.rec.moved=true
share("m",0,1)end
end
ae()S.win.geo=nil
end
J.SNOW_HELPER=hook_behavior(nil,OBJ_LIST_DEFAULT,true,function(h)
local aD=S.snowHead
ag()opt("bhv_snowmans_head_init",nil)ae()if aD~=nil and aD.activeFlags~=0 and h.oAction==1 then
aD.oPosX,aD.oPosY,aD.oPosZ=h.oPosX,h.oPosY,h.oPosZ
aD.oAction=1
end
obj_mark_for_deletion(h)end,nil,"bhvOfRunSnowHelper")
local ax=nil
local function bi(h)
local bO=ax
if bO==nil then return end
h.oBehParams=bO.oBehParams
h.oBehParams2ndByte=bO.oBehParams2ndByte
end
local function bt()if S.snow==false or S.rec==nil then return end
if gNetworkPlayers[0].currCourseNum~=(COURSE_CCM or 4)or gNetworkPlayers[0].currAreaIndex~=1 then
S.snow=false
return
end
if not J.has_star((COURSE_CCM or 4)-1,4)then S.snow=false return end
local am=obj_get_first_with_behavior_id(id_bhvSnowmansHead)if am==nil then return end
S.snowHead=am
if am.oAction==0 then am.oAction=1 end
ax=am
spawn_non_sync_object(J.SNOW_HELPER,E_MODEL_NONE,am.oPosX,am.oPosY,am.oPosZ,bi)ax=nil
S.snow=false
end
local function aS(level)return level==LEVEL_BOWSER_1 or level==LEVEL_BOWSER_2 or level==LEVEL_BOWSER_3
end
local function bu(o,id)return id~=nil and o~=nil and obj_has_behavior_id(o,id)~=0
end
local function bx(o)
local bz=(o.oBehParams>>24)&0xFF
if bz==1 then return o.oPosY>500 and SAVE_FLAG_UNLOCKED_PSS_DOOR or SAVE_FLAG_UNLOCKED_WF_DOOR end
if bz==3 then return o.oPosX<0 and SAVE_FLAG_UNLOCKED_CCM_DOOR or SAVE_FLAG_UNLOCKED_JRB_DOOR end
if bz==8 then return SAVE_FLAG_UNLOCKED_BITDW_DOOR end
if bz==30 then return SAVE_FLAG_UNLOCKED_BITFS_DOOR end
if bz==50 then return SAVE_FLAG_UNLOCKED_50_STAR_DOOR end
return 0
end
local function bA(a6)
local d=gBehaviorValues.dialogs
local id=d.DoorNeedKeyDialog
if a6==1 then id=d.DoorNeed1StarDialog
elseif a6==3 then id=d.DoorNeed3StarsDialog
elseif a6==8 then id=d.DoorNeed8StarsDialog
elseif a6==30 then id=d.DoorNeed30StarsDialog
elseif a6==50 then id=d.DoorNeed50StarsDialog
elseif a6==70 then id=d.DoorNeed70StarsDialog end
return id
end
local function aT(m,o)
local a7=(o.oBehParams>>24)&0xFF
J.doorSeen={req=a7,action=m.action,oAction=o.oAction,total=J.total(),frame=S.frame}if a7==0 then return nil end
if o.oAction~=0 then return false end
local total=J.total()if m.action==ACT_WALKING or m.action==ACT_DECELERATING then
if total>=a7 then
local arg=should_push_or_pull_door(m,o)
local b7=(arg&1)~=0 and ACT_PULLING_DOOR or ACT_PUSHING_DOOR
m.interactObj,m.usedObj=o,o
if(o.oInteractionSubtype&INT_SUBTYPE_STAR_DOOR)~=0 then b7=ACT_ENTERING_STAR_DOOR end
local b8=bx(o)if b8~=0 and not X(opt("save_file_get_flags",0),b8)then b7=ACT_UNLOCKING_STAR_DOOR end
set_mario_action(m,b7,arg)elseif not S.doorText then
S.doorText=true
set_mario_action(m,ACT_READING_AUTOMATIC_DIALOG,(bA(a7)<<16)+(a7-total))end
elseif m.action==ACT_IDLE and S.doorText and a7==70 then
m.interactObj,m.usedObj=o,o
set_mario_action(m,ACT_ENTERING_STAR_DOOR,should_push_or_pull_door(m,o))end
return false
end
groups.add_interact=OF.add_interact
local function a0(p)if p.token==nil or OF.group_member==nil then return true end
if OF.group_member(p.token)then return true end
return p.token=="FREE"and groups.lends(p.file)end
local function a1(m,o,aU)
local refused=false
local bU=OF.costWatch
for _,p in ipairs(OF.interactPlugins or{})do
if a0(p)then
local cj,bj=OF.hookNow,OF.hookScope
if bU then OF.hookNow,OF.hookScope="HOOK_ALLOW_INTERACT plug-in "..tostring(p.file),p.scope end
local ok,bB=pcall(p.fn,m,o,aU)if bU then
OF.hookNow,OF.hookScope=cj,bj
if OF.hookSeen~=nil then OF.hookSeen("HOOK_ALLOW_INTERACT plug-in "..tostring(p.file),HOOK_ALLOW_INTERACT,ok,bB)end
end
if ok and bB==false then refused=true end
end
end
return refused
end
local function aE(m,o,P)if a1(m,o,P)then return false end
if asks(groups,"refuses_touch")and groups.refuses_touch(m,o,P)then return false end
if m==nil or m.playerIndex~=0 or o==nil then return nil end
if not O()then return nil end
if groups.mine()==groups.MODE and OF.gamemodes~=nil and asks(OF.gamemodes,"current")then
local b9=OF.gamemodes.current()if b9~=nil and type(b9.refuses_pickup)=="function"then
local ok,no=pcall(b9.refuses_pickup,m,P)if ok and no==true then return false end
end
end
if P==INTERACT_STAR_OR_KEY and groups.mine()==groups.MODE and not aH()then
return false
end
if not J.active()or S.rec==nil then return nil end
if P==INTERACT_DOOR then return aT(m,o)end
if P~=INTERACT_STAR_OR_KEY then return nil end
local cN=gNetworkPlayers[0]
local course=cN.currCourseNum or 0
if course<1 or course>J.COURSES or aS(cN.currLevelNum)then return nil end
if bu(o,id_bhvBowserKey)or bu(o,id_bhvGrandStar)then return nil end
ag()S.win.pick={course=course-1,index=(o.oBehParams>>24)&0x1F}return nil
end
local function a2(m,o,ca,bk)if m==nil or m.playerIndex~=0 then return end
local p=S.win.pick
if p==nil then return end
S.win.pick=nil
ae()if bk==false or S.rec==nil then return end
local bit=math.floor(2^p.index)S.rec.stars[p.course]=(S.rec.stars[p.course]or 0)|bit
share("s",p.course,bit)if p.course<15 then
local coins=math.floor(m.numCoins or 0)if coins>(S.rec.coins[p.course]or 0)then
S.rec.coins[p.course]=coins
opt("save_file_set_course_coin_score",nil,J.cell_file()-1,p.course,coins)end
end
local total=J.total()m.numStars=total
opt("hud_set_value",nil,HUD_DISPLAY_STARS,total)end
local function aI(m)if m.action~=ACT_READING_NPC_DIALOG and m.action~=ACT_WAITING_FOR_DIALOG then return end
local b=obj_get_nearest_object_with_behavior_id(m.marioObj,id_bhvBobombBuddyOpensCannon)if b==nil or dist_between_objects(m.marioObj,b)>600 then return end
if b.oBobombBuddyCannonStatus~=(BOBOMB_BUDDY_CANNON_UNOPENED or 0)then return end
ag()S.win.cannon=b
end
local function aV()
local b=S.win.cannon
if b==nil then return end
S.win.cannon=nil
ae()if b.activeFlags~=0 and b.oBobombBuddyCannonStatus~=(BOBOMB_BUDDY_CANNON_UNOPENED or 0)and S.rec~=nil then
local course=gNetworkPlayers[0].currCourseNum or 0
S.rec.cannons[course]=true
S.rec.cannonOpening=course
share("c",course,1)end
end
local function av(on)
local R_=OF.rules
if R_==nil or type(R_.lend_field)~="function"then return end
if on then
S.gates=true
local course=J.course_total()for _,gate in ipairs(J.GATES)do
local base=tonumber(R_.field_base(gate[1],gate[2]))if base~=nil then R_.lend_field("run",gate[1],gate[2],math.max(0,base-course))end
end
S.jrb=true
if J.has_star((COURSE_JRB or 3)-1,0)then
R_.lend_field("run","gLevelValues","jrbDarkenSkybox",0)else
R_.lend_field("run","gLevelValues","jrbDarkenSkybox",nil)end
return
end
if S.gates~=nil then
for _,gate in ipairs(J.GATES)do R_.lend_field("run",gate[1],gate[2],nil)end
S.gates=nil
end
if S.jrb~=nil then R_.lend_field("run","gLevelValues","jrbDarkenSkybox",nil)end
S.jrb=nil
end
local bl={"id_bhvStar","id_bhvSpawnedStar","id_bhvSpawnedStarNoLevelExit","id_bhvStarSpawnCoordinates","id_bhvUkikiCageStar"}
local function bC()
local course=(gNetworkPlayers[0].currCourseNum or 0)-1
if course<0 or S.rec==nil or(S.rec.stars[course]or 0)==0 then return end
for _,name in ipairs(bl)do
local id=rawget(_G,name)
local o=id~=nil and obj_get_first_with_behavior_id(id)or nil
while o~=nil do
local cb=obj_has_model_extended(o,E_MODEL_TRANSPARENT_STAR)if J.has_star(course,(o.oBehParams>>24)&0x1F)and cb~=true and cb~=1 then
obj_set_model_extended(o,E_MODEL_TRANSPARENT_STAR)end
o=obj_get_next_with_same_behavior_id(o)end
end
end
local function bD()
local r=S.rec
local course=gNetworkPlayers[0].currCourseNum or 0
if r==nil or not r.cannons[course]then return end
local o=obj_get_first_with_behavior_id(id_bhvCannonClosed)while o~=nil do
local bY=obj_get_next_with_same_behavior_id(o)if r.cannonOpening==course and o.oAction==(CANNON_TRAP_DOOR_ACT_CLOSED or 0)then
o.oAction=CANNON_TRAP_DOOR_ACT_CAM_ZOOM or 1
elseif o.oAction==(CANNON_TRAP_DOOR_ACT_CLOSED or 0)and r.cannonOpening~=course then
obj_mark_for_deletion(o)elseif o.oAction==(CANNON_TRAP_DOOR_ACT_OPENING or 2)and o.oTimer>=80 then
obj_mark_for_deletion(o)end
o=bY
end
end
local function bE(ay)if not J.active()or S.rec==nil then return nil end
if S.frame-S.levelFrame>240 then return nil end
local cO=gNetworkPlayers[0]
local course=cO~=nil and cO.currCourseNum or 0
if course<1 or course>15 or(S.rec.stars[course-1]or 0)==0 then return nil end
local d=gBehaviorValues.dialogs
if ay==d.VanishCourseDialog or ay==d.MetalCourseDialog or ay==d.WingCourseDialog then
return nil
end
return false
end
local function bF(level,g)
local a8=groups.entryActChooser
if type(a8)~="function"then return nil end
local ok,a9=pcall(a8,level,g)a9=ok and tonumber(a9)or nil
if a9~=nil and a9>=1 and a9<=6 then return math.floor(a9)end
return nil
end
J.HOLD_NODE={[COURSE_BOB or 1]={1,0x32},[COURSE_WF or 2]={1,0x34},[COURSE_JRB or 3]={1,0x35},[COURSE_CCM or 4]={1,0x33},[COURSE_HMC or 6]={3,0x34},[COURSE_LLL or 7]={3,0x32},[COURSE_SSL or 8]={3,0x33},[COURSE_DDD or 9]={3,0x35},[COURSE_SL or 10]={2,0x36},[COURSE_WDW or 11]={2,0x32},[COURSE_TTM or 12]={2,0x34},[COURSE_THI or 13]={2,0x37},[COURSE_TTC or 14]={2,0x35},[COURSE_RR or 15]={2,0x3A},}J.BBH_HOLD={1,0x0A}
local bn={"id_bhvPaintingStarCollectWarp","id_bhvPaintingDeathWarp","id_bhvLaunchStarCollectWarp"}
local function a3(cx)for _,name in ipairs(bn)do
local id=rawget(_G,name)
local o=id~=nil and obj_get_first_with_behavior_id(id)or nil
while o~=nil do
if o.oBehParams2ndByte==cx then return o end
o=obj_get_next_with_same_behavior_id(o)end
end
return nil
end
local function aw(level,bG,bP)
local course=tonumber(opt("get_level_course_num",0,level))or 0
local row=J.HOLD_NODE[course]if course==(COURSE_BBH or 5)then
row=groups.vanilla_of(bG)==LEVEL_CASTLE_COURTYARD and J.BBH_HOLD or nil
end
local cc=row~=nil and row[1]==bP and a3(row[2])or nil
return cc~=nil and row or nil,cc
end
function J.round_shuts(level)
local modes=OF.gamemodes
if modes==nil or not asks(modes,"holding")or modes.holding()==nil then return false end
if asks(modes,"may_leave_level")and modes.may_leave_level()then return false end
return asks(modes,"holds_level")and not modes.holds_level(level)end
function J.entry_hold(level,g,bQ,bR,aa,ak)
local why=nil
local aW=nil
local venues=OF.venues
if g==nil or g==groups.FREE then why="free"elseif J.round_shuts(level)then
local row=aw(level,aa,ak)if row==nil then
why="shut by the round, no return node"else
aW={destLevel=aa,destArea=ak,destWarpNode=row[2]}why="shut by the round"S.shutAt=S.frame
if S.shutToast==nil or S.frame-S.shutToast>60 then
S.shutToast=S.frame
if asks(OF.notify,"show")then OF.notify.show("You are in a round - back you go.","warn",4)end
end
end
elseif bF(level,g)~=nil then why="fixed act"elseif g==groups.MODE and gLevelValues~=nil and OF.util.flag(gLevelValues.disableActs)==1 then
why="every act at once"elseif not asks(venues,"select_open")or venues.SOURCES==nil then why="no select"elseif S.holdDest~=nil and S.holdDest.level==level
and(S.hold~=nil or(venues.selecting~=nil and venues.selecting.key=="of_run_"..tostring(level)))then
why="held again"aW=S.holdDest.dest
elseif venues.selecting~=nil then why="a select is up"elseif groups.kind_of(aa)~="hub"then why="not from a hub"else
local row,bo=aw(level,aa,ak)if bo==nil then
why="no return node in this area"else
S.hold={level=level,area=bQ,node=bR,frame=S.frame,x=bo.oPosX,y=bo.oPosY,z=bo.oPosZ}aW={destLevel=aa,destArea=ak,destWarpNode=row[2]}S.holdDest={level=level,dest=aW}why="held on node "..tostring(row[2])end
end
J.lastHold=why
return aW
end
local function bH(level)return tonumber(opt("get_level_course_num",0,level))or 0
end
function J.only_act(level)if groups.mine()~=groups.MODE then return nil end
local modes=OF.gamemodes
local cd=modes~=nil and asks(modes,"current")and modes.current()or nil
if type(cd)~="table"or type(cd.only_act)~="function"then return nil end
local ok,ba=pcall(cd.only_act,level)ba=ok and tonumber(ba)or nil
if ba~=nil and ba>=1 and ba<=6 then return math.floor(ba)end
return nil
end
function J.select_source(level)
local course=bH(level)return{n=6,wanted=function()return O()end,taken=function(i)return J.has_star(course-1,i-1)end,skip=function(i)
local only=J.only_act(level)return only~=nil and i~=only
end,dim=function(i)
local only=J.only_act(level)return only~=nil and i~=only
end,coin=function()if course<1 or course>15 then return nil end
return{taken=J.has_star(course-1,6)}end,screen=function(cursor)
local name=asks(OF.util,"course_name")and OF.util.course_name(course)or""
local cP=opt("get_star_name","",course,cursor)return{best=S.rec~=nil and(S.rec.coins[course-1]or 0)or 0,world=name,number=course,act=cP}end,}end
local function bI()
local h=S.hold
if h==nil then return end
local m=gMarioStates[0]if not h.landed and S.frame-h.frame<450 then return end
S.hold=nil
local y=find_floor_height(h.x,h.y+100,h.z)if y>-10000 then
m.pos.x,m.pos.y,m.pos.z=h.x,y,h.z
m.vel.x,m.vel.y,m.vel.z=0,0,0
end
set_mario_action(m,ACT_IDLE,0)if OF.venues~=nil and type(OF.venues.select_still)=="function"then OF.venues.select_still(m)end
local venues=OF.venues
if not asks(venues,"select_open")then return end
local key="of_run_"..tostring(h.level)venues.SOURCES[key]=J.select_source(h.level)
local away={level=h.level,area=h.area,act=1,pick=true,key=key}if not venues.select_open(key,away)then
groups.warp(h.level,h.area,1,h.node,"no select")end
end
local function ad(m)if m.action==ACT_EXIT_AIRBORNE or m.action==ACT_EXIT_LAND_SAVE_DIALOG or m.action==ACT_DEATH_EXIT
or m.action==ACT_SPECIAL_EXIT_AIRBORNE or m.action==ACT_SPECIAL_DEATH_EXIT then
local y=find_floor_height(m.pos.x,m.pos.y+100,m.pos.z)if y>-10000 then m.pos.y=y end
m.vel.x,m.vel.y,m.vel.z=0,0,0
set_mario_action(m,ACT_IDLE,0)return true
end
return false
end
local function aX()
local v=OF.venues
local s=v~=nil and v.selecting or nil
local cy=s~=nil and type(s.key)=="string"and string.sub(s.key,1,7)=="of_run_"if not cy then
if S.camHeld then
S.camHeld=false
opt("camera_unfreeze",nil)end
return
end
if not S.camHeld then
S.camHeld=true
opt("camera_freeze",nil)end
local m=gMarioStates[0]
local c=m.area~=nil and m.area.camera or nil
local L=gLakituState
if c~=nil and L~=nil then
c.pos.x,c.pos.y,c.pos.z=L.pos.x,L.pos.y,L.pos.z
c.focus.x,c.focus.y,c.focus.z=L.focus.x,L.focus.y,L.focus.z
end
ad(m)if OF.venues~=nil and type(OF.venues.select_still)=="function"then OF.venues.select_still(m)end
end
local function aG()
local ce=J.cell_file()-1
local was=opt("save_file_get_using_backup_slot",false)ag()
local parts,empty={},true
for c=0,J.COURSES-1 do
local s=tonumber(opt("save_file_get_star_flags",0,ce,c))or 0
if opt("save_file_is_cannon_unlocked",0,ce,c)==1 then s=s|0x80 end
local coins=c<15 and(tonumber(opt("save_file_get_course_coin_score",0,ce,c))or 0)or 0
if s~=0 or coins~=0 then empty=false end
parts[#parts+1]=s.."."..coins
end
aN(was)if empty then return(ce+1).."|e"end
return(ce+1).."|b|"..table.concat(parts,",")end
function J.cell_restore(note)
local file,kind,data=string.match(note or"","^(%d)|(%a)|?(.*)$")file=tonumber(file)if file==nil or file<1 or file>4 then return false end
local fi=file-1
if kind=="e"then
opt("save_file_erase",nil,fi)return true
end
local was=opt("save_file_get_using_backup_slot",false)ag()
local c=0
for s,coins in string.gmatch(data or"","(%d+)%.(%d+)")do
s,coins=tonumber(s),tonumber(coins)
local have=tonumber(opt("save_file_get_star_flags",0,fi,c))or 0
if opt("save_file_is_cannon_unlocked",0,fi,c)==1 then have=have|0x80 end
if have&~s~=0 then opt("save_file_remove_star_flags",nil,fi,c,have&~s)end
if s&~have~=0 then opt("save_file_set_star_flags",nil,fi,c,s&~have)end
if c<15 then opt("save_file_set_course_coin_score",nil,fi,c,coins)end
c=c+1
end
opt("save_file_do_save",nil,fi,true)aN(was)return true
end
J.RESTORE_AFTER=10
J.diskLog=J.diskLog or{}
local function aF()if OF.util==nil or not OF.util.is_host()then return end
if S.frame%30~=0 then return end
local ck=groups.has_list(groups.MODE)or groups.has_list(groups.RUN)or(groups.PRACTICE~=nil and groups.has_list(groups.PRACTICE))
local note=OF.util.stored(J.STORE_KEY,"")if ck then
S.hostIdle=0
S.hostBoot=false
if note==""then
note=S.pristine or aG()
OF.util.store(J.STORE_KEY,note)J.diskLog[#J.diskLog+1]="noted "..note
end
return
end
if note==""then
S.hostBoot=false
if not J.on_cell()then S.pristine=aG()end
return
end
S.hostIdle=S.hostIdle+1
if S.hostIdle<J.RESTORE_AFTER and not S.hostBoot then return end
if J.on_cell()then return end
local ok=J.cell_restore(note)J.diskLog[#J.diskLog+1]="restored "..tostring(ok).." "..note..(S.hostBoot and" at load"or"")if ok then OF.util.clear(J.STORE_KEY)end
S.hostBoot=false
end
local function aY(m)if m==nil or m.playerIndex~=0 then return end
if G.active()and asks(OF.input,"hold")then OF.input.hold(m)end
if S.shutAt~=nil then
if S.frame-S.shutAt>90 then S.shutAt=nil else ad(m)end
end
if not J.active()then return end
if S.rec==nil then return end
if(m.collidedObjInteractTypes&INTERACT_DOOR)==0 and m.action~=ACT_READING_AUTOMATIC_DIALOG then
S.doorText=false
end
project(m)aI(m)end
local function update()S.frame=S.frame+1
if S.curtain~=nil and S.curtain.armed~=nil and J.curtain_on()then
if not G.active()then G.begin("curtain")end
end
G.watch()G.step(G.phase=="hold"and G.loaded())G.publish()if S.frame==1 then S.loadFile=N()end
if S.win.geo~=nil then al("a node window")end
if S.win.pick~=nil then al(nil)end
aV()if asks(OF.util,"is_host")and OF.util.is_host()and gGlobalSyncTable~=nil and S.loadFile~=nil
and gGlobalSyncTable[J.HOME_KEY]~=S.loadFile and not O()and S.frame>2 then
OF.util.publish(J.HOME_KEY,S.loadFile)end
local cf,bZ=pcall(aF)if not cf and asks(groups,"fault")then groups.fault("save cell note threw",bZ)end
if not O()then
bq()if S.rec~=nil then S.rec=nil end
if S.wasActive then
S.wasActive=false
av(false)end
if S.frame%30==0 and N()==J.home_file()and aA()then
S.lastFree=aC()end
return
end
aQ()if not J.on_cell()then
aN(true)return
end
local key=bg()if S.rec==nil or S.rec.key~=key then aR(key)end
S.wasActive=true
ci()ae()av(true)bI()aX()if S.tagged~=gMarioStates[0].area then
S.tagged=gMarioStates[0].area
br()end
bt()bD()if S.frame%5==0 then bC()end
end
local function bp()S.levelFrame=S.frame
S.tagged=nil
S.snow=nil
S.win.geo,S.win.pick=nil,nil
if J.active()and S.rec~=nil then
ab()a4()if S.rec.cannonOpening~=nil then S.rec.cannonOpening=nil end
end
end
if groups~=nil then
OF.groups.hubFor=J.hub_for
OF.groups.beforeWarp=J.before_warp
OF.groups.entryHold=J.entry_hold
end
hook_event(HOOK_UPDATE,update)
local function ao()G.draw()end
hook_event(HOOK_ON_HUD_RENDER,ao,{group="ROUND"})hook_event(HOOK_ON_HUD_RENDER,ao,{group="FREE"})hook_event(HOOK_ON_WARP,function()if S.hold~=nil and S.frame>S.hold.frame then S.hold.landed=true end
end)hook_event(HOOK_ON_LEVEL_INIT,bp)hook_event(HOOK_BEFORE_MARIO_UPDATE,aY,OF.LOCAL_MARIO)hook_event(HOOK_ALLOW_INTERACT,aE)hook_event(HOOK_ON_INTERACT,a2)hook_event(HOOK_ON_DIALOG,bE)hook_event(HOOK_BEFORE_GEO_PROCESS,bh,{route={marks={J.TAG_DDD,J.TAG_MIST}}})hook_event(HOOK_ON_GEO_PROCESS,bs,{route={marks={J.TAG_DDD,J.TAG_MIST}}})hook_event(HOOK_ON_PACKET_RECEIVE,bM)hook_event(HOOK_USE_ACT_SELECT,function()if O()then return false end
local cm=OF.bonusstars
if cm~=nil and cm.freeSelectOff then return nil end
local rh=OF.romhack
if rh~=nil and type(rh.active)=="function"and rh.active()and cm~=nil
and string.sub(tostring(cm.lastHold or""),1,4)~="held"then
local cQ=gNetworkPlayers[0]if type(rh.studio_entry)=="function"and cQ~=nil and rh.studio_entry(cQ.currLevelNum)=="secret"then
return false
end
return nil
end
return false
end)J.register()
function J.ready()return true
end
