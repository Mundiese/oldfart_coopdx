local ad=OF.bind("djui_hud_get_mouse_buttons_down",0)
local aK=OF.bind("djui_is_chatbox_open",false)
local ay=OF.bind("djui_is_playerlist_open",false)
OF=OF or{}
OF.input=OF.input or{}
local input=OF.input
input.REPEAT_DELAY=17
input.REPEAT_INTERVAL=5
input.lastDown=0
input.down=0
input.stickX,input.stickY=0,0
input.pressedMask=0
input.releasedMask=0
local az=-1
local ap={}
local ab={}
local aI={A_BUTTON,B_BUTTON,Z_TRIG,START_BUTTON,U_JPAD,D_JPAD,L_JPAD,R_JPAD,L_TRIG,R_TRIG,U_CBUTTONS,D_CBUTTONS,L_CBUTTONS,R_CBUTTONS,}if Y_BUTTON~=nil then table.insert(aI,Y_BUTTON)end
if X_BUTTON~=nil then table.insert(aI,X_BUTTON)end
local function G()if get_global_timer~=nil then return get_global_timer()end
return nil
end
function input.blocked()
local br=(OF.spray or{}).painter
if br~=nil and br.open==true then return true end
if aK()==true then return true end
if ay()==true then return true end
local cw=OF.charselect
if cw~=nil and type(cw.menu_open)=="function"and cw.menu_open()then return true end
return false
end
input.DEVICE_HOLD=12
input.DEVICE_TRAVEL=8
input.DEVICE_DEAD=30
input.DEVICE_OFFSCREEN=-100
do
local O="none"input.touch={mouse=-1000000,button=-1000000,now=0}
local aA=0
local aB=0
local ak,aq=nil,nil
local function bB(aL)
local bW=aL("djui_hud_get_mouse_buttons_down",0)or 0
local cn=aL("djui_hud_get_mouse_scroll_y",0)or 0
local hard=bW~=0 or cn~=0
local x=aL("djui_hud_get_mouse_x",nil)
local y=aL("djui_hud_get_mouse_y",nil)if type(x)~="number"or type(y)~="number"or x<input.DEVICE_OFFSCREEN or y<input.DEVICE_OFFSCREEN then
ak,aq=nil,nil
return hard and"hard"or nil
end
if ak==nil then
ak,aq=x,y
return hard and"hard"or nil
end
local a3=math.abs(x-ak)+math.abs(y-aq)>=input.DEVICE_TRAVEL
if a3 then
ak,aq=x,y
end
if hard then return"hard"end
if a3 then return"soft"end
return nil
end
local function bN(m)if input.pressedMask~=0 then return"hard"end
local aM=m~=nil and m.controller or nil
if aM==nil then return nil end
local x=aM.stickX or 0
local y=aM.stickY or 0
if math.abs(x)>=input.DEVICE_DEAD or math.abs(y)>=input.DEVICE_DEAD then
return"soft"end
return nil
end
local aj=-1
function input.arbitrate(m,bX)
local stamp=G()if stamp~=nil and stamp==aj then return O end
aj=stamp
aA=aA+1
local ba=type(OF.util)=="table"and OF.util.optional or nil
if ba==nil then return O end
if bX then
ak,aq=nil,nil
return O
end
local bC=bB(ba)
local pad=bN(m)if bC~=nil then input.touch.mouse=aA end
if input.pressedMask~=0 then input.touch.button=aA end
input.touch.now=aA
local want=nil
if bC=="hard"then want="mouse"elseif pad=="hard"then want="pad"elseif bC=="soft"then want="mouse"elseif pad=="soft"then want="pad"end
if want==nil then return O end
if want==O then
aB=aA
return O
end
if O~="none"and aA-aB<input.DEVICE_HOLD then
return O
end
O=want
aB=aA
return O
end
function input.device()return O
end
function input.mouse_driving()return O=="mouse"end
function input.pad_driving()return O=="pad"end
function input.forget_device()O="none"aB=0
ak,aq=nil,nil
return true
end
end
input.KEY_FOR_BUTTON={A="Jump",B="Punch",Z="Crouch",X="X",Y="Y",L="L",R="R",START="Start"}
function input.key_label(aY)
local bs=OF.hud
local entry=bs~=nil and bs.ACTIONS~=nil and bs.ACTIONS[aY]or nil
local moves=bs~=nil and type(bs.move_words)=="function"if entry==nil then
entry=input.button_chip(tostring(aY))if entry==nil then return tostring(aY)end
end
if moves then
local word=bs.move_words(entry)if word~=nil then return word end
end
return entry.key or entry.pad or tostring(aY)end
function input.prompt_label(bb,bT)if bT==nil then
local b2=OF.hud
if b2~=nil and type(b2.glyph_set)=="function"then bT=b2.glyph_set()else bT=input.chip_set()end
end
if bT=="kbm"then return input.key_label(bb)end
local b3=OF.hud
local entry=b3~=nil and b3.ACTIONS~=nil and b3.ACTIONS[bb]or nil
if entry~=nil then return entry.padText or entry.pad end
return tostring(bb)end
input.BUTTON_TOKENS={A=true,B=true,Z=true,L=true,R=true,X=true,Y=true,START=true}
function input.button_chip(button)if input.BUTTON_TOKENS[button]~=true then return nil end
return{pad=button,key=input.KEY_FOR_BUTTON[button]}end
function input.button_said(button,cr)
local b4=OF.hud
local word=b4~=nil and type(b4.BUTTON_MOVE)=="table"and b4.BUTTON_MOVE[button]or nil
if word~=nil then
if OF.lang~=nil and type(OF.lang.t)=="function"then word=OF.lang.t(word)end
if cr=="none"then word=button.." "..word end
elseif cr=="none"then
return nil
else
word=input.button_word(button,"kbm")if word=="X"then word="X button"end
end
return"["..word.."]"end
input.KEY_FOR_C={["C-UP"]="C-Up",["C-DOWN"]="C-Down",["C-LEFT"]="C-Left",["C-RIGHT"]="C-Right"}
function input.button_word(name,bU)if type(name)~="string"or name==""then return name end
if bU==nil then
local b5=OF.hud
if b5~=nil and type(b5.glyph_set)=="function"then bU=b5.glyph_set()else bU=input.device()=="mouse"and"kbm"or"pad"end
end
if bU~="kbm"then return name end
local b6=OF.hud
local move=b6~=nil and type(b6.BUTTON_MOVE)=="table"and b6.BUTTON_MOVE[name]or nil
if move~=nil then
if OF.lang~=nil and type(OF.lang.t)=="function"then move=OF.lang.t(move)end
return move
end
return input.KEY_FOR_BUTTON[name]or input.KEY_FOR_C[name]or name
end
input.A_LEADS={}for word in string.gmatch("again as asks at beside bets blows boosts bursts buys confirms dashes digs ".."does dresses drops fires for grabs hands hits holds hop hops jumps lays leaps lets lifts marks ".."opens or paint paints passes picks pins places plays pops puts raises rises sets slows spins ".."splits sprints starts takes the then throttle throws ticks to topspin tosses turns twice uses ".."when with","%l+")do
input.A_LEADS[word]=true
end
input.BUTTON_VERBS={"Press","press","Hold","hold","Tap","tap","with","With","Use","use","then","holding","Holding","pressing","Release","release"}
local a4,aC,bt={kbm={},none={}},0,nil
local bd,bf,aZ,bg,bV,a5,a6
local function bD()
local b7=OF.hud
local cs=b7~=nil and type(b7.moves_generation)=="function"and b7.moves_generation()or false
if cs~=bt or bd~=input.button_said or bf~=input.button_word
or aZ~=input.BUTTON_TOKENS or bg~=input.KEY_FOR_BUTTON
or bV~=input.KEY_FOR_C or a5~=input.BUTTON_VERBS or a6~=input.A_LEADS
or aC>=256 then
a4,aC,bt={kbm={},none={}},0,cs
bd,bf,aZ=input.button_said,input.button_word,input.BUTTON_TOKENS
bg,bV,a5=input.KEY_FOR_BUTTON,input.KEY_FOR_C,input.BUTTON_VERBS
a6=input.A_LEADS
end
end
local bu
function input.button_text(text,bh)if type(text)~="string"or text==""then return text end
if bh==nil then
local b8=OF.hud
if b8~=nil and type(b8.glyph_set)=="function"then bh=b8.glyph_set()else bh=input.device()=="mouse"and"kbm"or"pad"end
end
if bh~="kbm"and bh~="none"then return text end
bD()
local store=a4[bh]
local kept=store[text]if kept==nil then
kept=bu(text,bh)store[text]=kept
aC=aC+1
end
return kept
end
bu=function(text,cF)
local cx=input.BUTTON_TOKENS
local function aE(b)return input.button_said(b,cF)end
text=string.gsub(text,"%f[%w](%u+)( ?%+ ?)(%u+)%f[^%w]",function(a,cI,b)if cx[a]and cx[b]and(aE(a)~=nil or aE(b)~=nil)then
return(aE(a)or a).."+"..(aE(b)or b)end
return nil
end)text=string.gsub(text,"%]( ?%+ ?)(%u+)%f[^%w]",function(cJ,b)
local word=cx[b]and aE(b)or nil
if word~=nil then return"]+"..word end
return nil
end)for _,cy in ipairs(input.BUTTON_VERBS)do
text=string.gsub(text,"%f[%a]("..cy.." )(%u+)%f[^%w]",function(cz,b)
local word=cx[b]and aE(b)or nil
if word~=nil then return cz..word end
return nil
end)end
local function b9(b,cG,word)if b=="A"and input.A_LEADS[word]~=true then return nil end
local bI=aE(b)if bI==nil then return nil end
return bI..cG..word
end
text=string.gsub(text,"%f[^\n%z]([ABZ])( )(%l+)",b9)text=string.gsub(text,"([;:.,?!%-] )([ABZ])( )(%l+)",function(mark,b,cH,word)
local done=b9(b,cH,word)if done==nil then return nil end
return mark..done
end)text=string.gsub(text,"%]( or )(%u+)%f[^%w]",function(co,b)
local word=cx[b]and aE(b)or nil
if word~=nil then return"]"..co..word end
return nil
end)text=string.gsub(text,"%((%u+)%)",function(b)return cx[b]and aE(b)or nil
end)text=string.gsub(text,"%f[^\n%z](%u+)( %- )",function(b,cA)
local word=cx[b]and aE(b)or nil
if word~=nil then return word..cA end
return nil
end)return text
end
function input.device_says(av,am)if av==nil then return am end
if am==nil then return av end
if input.device()=="pad"then return av end
if input.device()=="mouse"then return am end
if av==am then return av end
return av.."   "..am
end
input.MOUSE_BUTTONS={}for _,name in ipairs({"L_MOUSE_BUTTON","M_MOUSE_BUTTON","R_MOUSE_BUTTON"})do
local value=_G[name]if type(value)=="number"then table.insert(input.MOUSE_BUTTONS,value)end
end
input.mouseDown=0
input.mousePressedMask=0
local U=0
local aR=false
function input.poll_mouse(bY)
local aV=0
if not bY then
aV=ad()if type(aV)~="number"then aV=0 end
end
if not aR then
aR=true
U=aV
end
input.mousePressedMask=0
for _,button in ipairs(input.MOUSE_BUTTONS)do
if OF.util.has_flag(aV,button)and not OF.util.has_flag(U,button)then
input.mousePressedMask=input.mousePressedMask+button
end
end
input.mouseDown=aV
U=aV
return input.mousePressedMask
end
function input.mouse_pressed(button)if button==nil then return false end
return OF.util.has_flag(input.mousePressedMask,button)end
function input.mouse_held(button)if button==nil then return false end
return OF.util.has_flag(input.mouseDown,button)end
function input.mouse_busy()return input.mouseDown~=0
end
function input.forget_mouse()input.mouseDown=0
input.mousePressedMask=0
U=0
aR=false
return true
end
function input.arrows_are_keys(m)if m==nil or m.controller==nil then return false end
local x=m.controller.extStickX or 0
local y=m.controller.extStickY or 0
return math.abs(x)<input.DEVICE_DEAD and math.abs(y)<input.DEVICE_DEAD
end
input.ARROW_BUTTONS={up=U_CBUTTONS,down=D_CBUTTONS,left=L_CBUTTONS,right=R_CBUTTONS,}
function input.poll(m)if m==nil or m.playerIndex~=0 then return end
local stamp=G()if stamp~=nil and stamp==az then return end
az=stamp
input.lapse_mouse_holds(stamp)
local aU=input.blocked()
local bE=m.controller.buttonDown or 0
if aU then bE=0 end
input.down=bE
input.watch_drift(m.controller.stickX or 0,m.controller.stickY or 0)input.stickX,input.stickY=m.controller.stickX or 0,m.controller.stickY or 0
input.pressedMask=0
input.releasedMask=0
for _,button in ipairs(aI)do
local bJ=OF.util.has_flag(bE,button)
local bw=OF.util.has_flag(input.lastDown,button)if bJ and not bw then
input.pressedMask=input.pressedMask+button
ap[button]=0
ab[button]=input.REPEAT_DELAY
elseif bJ then
ap[button]=(ap[button]or 0)+1
ab[button]=(ab[button]or input.REPEAT_DELAY)-1
elseif bw then
if not aU then
input.releasedMask=input.releasedMask+button
end
ap[button]=nil
ab[button]=nil
end
end
input.lastDown=bE
local aS=0
if OF.vote~=nil and type(OF.vote.pad_mask)=="function"then aS=OF.vote.pad_mask()end
input.ballotMask=aS
input.ballotPressed=input.pressedMask&aS
if aS~=0 then input.pressedMask=input.pressedMask&~aS end
input.arbitrate(m,aU)input.poll_mouse(aU)end
function input.pressed(button)return OF.util.has_flag(input.pressedMask,button)end
function input.held(button)return OF.util.has_flag(input.down,button)end
function input.released(button)return OF.util.has_flag(input.releasedMask,button)end
function input.repeated(button)if input.pressed(button)then return true end
if not input.held(button)then return false end
if(ab[button]or 1)>0 then return false end
ab[button]=input.REPEAT_INTERVAL
return true
end
input.DRIFT_FRAMES=90
input.DRIFT_MOST=50
input.DRIFT_TWITCH=3
input.MENU_STICK_DEAD=30
input.drift={x=0,y=0}
local w,ae={x=0,y=0},0
function input.watch_drift(x,y)x,y=tonumber(x)or 0,tonumber(y)or 0
if math.abs(x)<8 and math.abs(y)<8 then
input.drift.x,input.drift.y=0,0
w.x,w.y,ae=x,y,0
return
end
if math.abs(x-w.x)<=input.DRIFT_TWITCH and math.abs(y-w.y)<=input.DRIFT_TWITCH then
ae=ae+1
else
ae=0
w.x,w.y=x,y
end
if ae>=input.DRIFT_FRAMES and math.abs(x)<=input.DRIFT_MOST
and math.abs(y)<=input.DRIFT_MOST then
input.drift.x,input.drift.y=w.x,w.y
end
end
function input.menu_stick(m)
local c=m~=nil and m.controller or nil
local x=c~=nil and(c.stickX or 0)or 0
local y=c~=nil and(c.stickY or 0)or 0
return x-input.drift.x,y-input.drift.y
end
local al=0
local ag=true
function input.stick_step(m)
local _,y=input.menu_stick(m)
local bZ=math.abs(y)<input.MENU_STICK_DEAD
if bZ then
ag=true
al=0
return 0
end
local step=0
if y>0 then step=-1 else step=1 end
if ag then
ag=false
al=input.REPEAT_DELAY
return step
end
al=al-1
if al>0 then return 0 end
al=input.REPEAT_INTERVAL
return step
end
local function without(value,button)
local bit=1
while bit<=button and bit<=0x8000 do
if OF.util.has_flag(button,bit)and OF.util.has_flag(value,bit)then value=value-bit end
bit=bit*2
end
return value
end
local N,aJ=0,nil
local J=0
function input.give_back(late)if late==true and J~=0 then
local m0=gMarioStates~=nil and gMarioStates[0]or nil
local c0=m0~=nil and m0.controller or nil
if c0~=nil then c0.buttonDown=(c0.buttonDown or 0)|J end
J=0
end
if N==0 then return false end
if aJ~=G()then
N=0
return false
end
local m=gMarioStates~=nil and gMarioStates[0]or nil
local c=m~=nil and m.controller or nil
local back=N
if late~=true and J~=0 then
back=back-(back&J)N=N&J
if c~=nil then c.buttonDown=(c.buttonDown or 0)|back end
return true
end
if c~=nil then c.buttonDown=(c.buttonDown or 0)|back end
N=0
return true
end
hook_event(HOOK_MARIO_UPDATE,function(m)if m~=nil and m.playerIndex==0 then input.give_back()end
end,OF.LOCAL_MARIO)hook_event(HOOK_UPDATE,function()input.give_back(true)end)
local START=START_BUTTON or 0x1000
input.ALL_BUT_START=0xFFFF&~START
function input.eat_presses(c)if c==nil then return end
c.buttonPressed=(c.buttonPressed or 0)&START
end
function input.clear_pad(c)if c==nil then return end
c.buttonDown=(c.buttonDown or 0)&START
c.buttonPressed=(c.buttonPressed or 0)&START
end
input.PAUSE_TAKERS={jail=true,starselect=true}
function input.take_pause(c,why)if c==nil or not input.PAUSE_TAKERS[why]then return false end
c.buttonDown,c.buttonPressed=0,0
return true
end
function input.take(m,button,late)if m==nil or m.controller==nil or button==nil then return end
if(m.playerIndex or 0)==0 then
local now=G()if aJ~=now then N,aJ=0,now end
local ca=(m.controller.buttonDown or 0)&button
N=N|ca
if late==true then J=J|ca end
end
m.controller.buttonDown=without(m.controller.buttonDown or 0,button)m.controller.buttonPressed=without(m.controller.buttonPressed or 0,button)end
function input.freeze(m)if m==nil then return end
input.poll(m)if OF.util.asks(OF.mapvote,"reads_pad")and OF.mapvote.reads_pad()then return end
m.controller.stickX=0
m.controller.stickY=0
m.controller.stickMag=0
if(m.playerIndex or 0)==0 then
local now=G()if aJ~=now then N,aJ=0,now end
N=N|(m.controller.buttonDown or 0)end
m.controller.buttonDown=input.only_start(m.controller.buttonDown)m.controller.buttonPressed=input.only_start(m.controller.buttonPressed)end
function input.only_start(bits)
local s=START_BUTTON or 0x1000
return OF.util.has_flag(bits or 0,s)and s or 0
end
function input.hold(m)if m==nil then return end
input.freeze(m)m.vel.x=0
m.vel.z=0
m.forwardVel=0
end
input.CAMERA_BUTTONS={U_CBUTTONS,D_CBUTTONS,L_CBUTTONS,R_CBUTTONS}input.PANEL_BUTTONS={A_BUTTON,B_BUTTON,Z_TRIG,START_BUTTON,U_JPAD,D_JPAD,L_JPAD,R_JPAD,L_TRIG,R_TRIG,}if Y_BUTTON~=nil then table.insert(input.PANEL_BUTTONS,Y_BUTTON)end
if X_BUTTON~=nil then table.insert(input.PANEL_BUTTONS,X_BUTTON)end
input.GATE_MASK=0
for _,button in ipairs(input.PANEL_BUTTONS)do
if button~=START_BUTTON then input.GATE_MASK=input.GATE_MASK|button end
end
function input.menu_has_pad()
local cK=OF.panel
if cK~=nil and cK.open==true then return true end
if OF.emotes~=nil and OF.emotes.open==true then return true end
local qc=OF.quickchat
if qc~=nil and qc.state~=nil and qc.state.open==true then return true end
local sc=OF.shortcuts
if sc~=nil and sc.wheel~=nil and sc.wheel.open==true then return true end
local sp=OF.spray
if sp~=nil and sp.gwheel~=nil and sp.gwheel.open==true then return true end
local cB=OF.cwheel
if cB~=nil and cB.screen~=nil and cB.screen.open==true then return true end
if OF.util.menu_has_screen()then return true end
return input.blocked()==true
end
input.WATCHED=aI
input.closeSwallow=0
function input.swallow_after_close()
local bO=0
for _,button in ipairs(input.PANEL_BUTTONS or{})do
if input.pressed(button)then bO=bO+button end
end
input.closeSwallow=bO
end
function input.swallow_step(m)
local cb=input.closeSwallow
if cb==0 or m==nil or m.controller==nil then return end
local left=0
for _,button in ipairs(input.PANEL_BUTTONS or{})do
if OF.util.has_flag(cb,button)and input.held(button)then
input.take(m,button)left=left+button
end
end
input.closeSwallow=left
end
function input.claim(m,b_,cc)if m==nil or m.controller==nil then return false end
for _,button in ipairs(b_ or{})do
input.take(m,button)end
if not cc then return true end
m.controller.stickX=0
m.controller.stickY=0
m.controller.stickMag=0
if cc=="dead"then
m.vel.x=0
m.vel.z=0
m.forwardVel=0
end
return true
end
function input.claim_camera(m)if m==nil or m.controller==nil then return false end
m.controller.extStickX=0
m.controller.extStickY=0
for _,button in ipairs(input.CAMERA_BUTTONS)do
if(m.playerIndex or 0)==0 and button~=nil and OF.util.has_flag(m.controller.buttonDown or 0,button)and not OF.util.has_flag(J,button)then
J=J+button
end
input.take(m,button)end
return true
end
input.MOVE_BUTTONS={A_BUTTON,B_BUTTON,Z_TRIG}
function input.lock_movement(m)if m==nil or m.controller==nil then return false end
for _,button in ipairs(input.MOVE_BUTTONS)do
input.take(m,button)end
m.controller.stickX=0
m.controller.stickY=0
m.controller.stickMag=0
if m.vel~=nil then
m.vel.x=0
m.vel.z=0
end
m.forwardVel=0
return true
end
local P={}
function input.hold_mouse(ah,on)if ah==nil then return false end
if on then
if P[ah]then return true end
local cd=OF.util.lend_mouse_look(ah)
local ct=OF.util.lend_hud_mouse(ah)if not cd and not ct then return false end
P[ah]={look=cd,hud=ct}return true
end
local bP=P[ah]if bP==nil then return false end
P[ah]=nil
if bP.look then OF.util.return_mouse_look(ah)end
if bP.hud then OF.util.return_hud_mouse(ah)end
return true
end
local aF={}
function input.hold_mouse_frame(bi)if bi==nil then return false end
aF[bi]=G()or 0
return input.hold_mouse(bi,true)end
function input.lapse_mouse_holds(now)now=now or G()or 0
for bK,at in pairs(aF)do
if now-at>1 then
aF[bK]=nil
input.hold_mouse(bK,false)end
end
end
function input.holds_mouse(ce)return P[ce]~=nil
end
function input.forget_mouse_holds()P={}return true
end
local function setting(key,kind,fallback)
local bj=OF.settings
if type(bj)~="table"then return fallback end
local value=bj[key]if type(value)~=kind then return fallback end
return value
end
local function aN(key,value)if type(OF.settings)=="table"then OF.settings[key]=value end
if type(value)=="boolean"then
if OF.store.save_bool~=nil then OF.store.save_bool("set_"..key,value)end
else
if OF.store.save_integer~=nil then OF.store.save_integer("set_"..key,value)end
end
end
input.OPEN_BUTTONS={{name="D-pad down",key="D-Down",button=D_JPAD},{name="D-pad up",key="D-Up",button=U_JPAD},{name="D-pad right",key="D-Right",button=R_JPAD},}
local aD={}
function input.hold_dpad(bk,on)if bk==nil then return false end
if on then aD[bk]=G()or 0 else aD[bk]=nil end
return true
end
function input.dpad_held()
local now=G()or 0
for cf,at in pairs(aD)do
if now-at<=1 then return true end
aD[cf]=nil
end
return false
end
local function aw()return input.OPEN_BUTTONS[1]end
function input.opener()return aw().button
end
function input.opener_name()return aw().name
end
function input.opener_key()return aw().key
end
input.WHEEL_BUTTONS=input.OPEN_BUTTONS
local a7={}
function input.wheel_choices()
local bl=input.opener()
local kept=a7[bl]if kept~=nil and kept.of==input.WHEEL_BUTTONS then return kept.list end
local free={}a7[bl]={of=input.WHEEL_BUTTONS,list=free}for _,entry in ipairs(input.WHEEL_BUTTONS)do
if entry.button~=bl then free[#free+1]=entry end
end
return free
end
local function aG()
local free=input.wheel_choices()if#free==0 then return nil end
return free[1]end
function input.wheel_button()
local entry=aG()if entry==nil then return nil end
return entry.button
end
function input.wheel_button_name()
local entry=aG()if entry==nil then return nil end
return entry.name
end
function input.wheel_button_key()
local entry=aG()if entry==nil then return nil end
return entry.key
end
local T={0.25,0.5,1.0,1.5,2.0}
local X=3
function input.forge_scale()
local index=setting("forgeSense","number",X)return T[index]or T[X]end
function input.forge_scale_index()
local index=setting("forgeSense","number",X)if T[index]==nil then return X end
return index
end
function input.forge_scale_count()return#T
end
function input.step_forge_scale()
local index=input.forge_scale_index()+1
if index>#T then index=1 end
aN("forgeSense",index)return true
end
function input.forge_inverts_pitch()return setting("forgeInvertPitch","boolean",false)end
function input.toggle_forge_invert_pitch()aN("forgeInvertPitch",not input.forge_inverts_pitch())return true
end
function input.forge_pitch(value)
local bQ=input.forge_inverts_pitch()if OF.util.asks(OF.camfeel,"sign_y")and OF.camfeel.sign_y()<0 then bQ=not bQ end
if bQ then return-value end
return value
end
input.FORGE_CAMERA={"chord","holding","off"}
function input.forge_camera()
local index=setting("forgeCamera","number",1)return input.FORGE_CAMERA[index]or input.FORGE_CAMERA[1]end
function input.step_forge_camera()
local index=setting("forgeCamera","number",1)+1
if index>#input.FORGE_CAMERA then index=1 end
aN("forgeCamera",index)return true
end
function input.panel_stop()if setting("stopDeadWhileOpen","boolean",false)then return"dead"end
return true
end
function input.toggle_panel_stop_dead()aN("stopDeadWhileOpen",not setting("stopDeadWhileOpen","boolean",false))return true
end
local aW={}
local function ai()
local bn=OF.settings
if type(bn)~="table"then return 0 end
local cg=bn.turboMask
if type(cg)~="number"then return 0 end
local a0=0
for _,entry in ipairs(input.TURBO_BUTTONS or{})do
if OF.util.has_flag(cg,entry.button)then a0=a0+entry.button end
end
return a0
end
local aQ=1
local b1=8
input.TURBO_RATES={8,4,2,1}
function input.snap_turbo_rate(rate)rate=tonumber(rate)if rate==nil or rate<aQ then return 4 end
local best,cu=input.TURBO_RATES[1],math.huge
for _,r in ipairs(input.TURBO_RATES)do
local d=math.abs(math.log(rate/r))if d<cu-1e-9 then best,cu=r,d end
end
return best
end
local function aO()
local bo=OF.settings
local rate=type(bo)=="table"and bo.turboRate or nil
if type(rate)~="number"or rate<aQ then return 4 end
return input.snap_turbo_rate(rate)end
function input.turbo(m)if m==nil or m.playerIndex~=0 or m.controller==nil then return 0 end
local ch=ai()if ch==0 then return 0 end
if not OF.groups.free_here()then
return 0
end
if OF.util.asks(OF.modeworld,"vanilla_now")and OF.modeworld.vanilla_now()then
return 0
end
if OF.util.optional("djui_is_chatbox_open",false)==true then return 0 end
if OF.util.menu_has_screen()then return 0 end
local rate=aO()
local bF=0
for _,button in ipairs(aI)do
if OF.util.has_flag(ch,button)then
if OF.util.has_flag(m.controller.buttonDown or 0,button)then
local ci=(aW[button]or 0)+1
if ci>=rate then
ci=0
local bx=m.controller.buttonPressed or 0
if not OF.util.has_flag(bx,button)then
m.controller.buttonPressed=bx+button
end
bF=bF+1
end
aW[button]=ci
else
aW[button]=nil
end
end
end
return bF
end
input.SPACE_JUMP_MODES={shooter=true,oitc=true,gungame=true,infected=true,rocketarena=true,bounty=true,domination=true,fuserush=true,ctf=true,oneflag=true}input.kbm={seen=false,pad=false,on=false,told=false}input.KBM_SNAPS=1
input.KBM_QUIET=90
input.KBM_HOLD=6
function input.kbm_step(m)
local c=m~=nil and m.controller or nil
if c==nil then return input.kbm.seen end
local now=input.touch.now
local ex,ey=c.extStickX or 0,c.extStickY or 0
local rx,ry=c.rawStickX or 0,c.rawStickY or 0
local function between(v)return math.abs(v)>input.DEVICE_DEAD and v~=127 and v~=-128 end
local function cj(v)return v==127 or v==-128 end
local b0=(input.kbm.lastRx or 0)==0 and(input.kbm.lastRy or 0)==0
input.kbm.lastRx,input.kbm.lastRy=rx,ry
local k=input.kbm
k.keyAt,k.padAt=k.keyAt or-1000000,k.padAt or-1000000
local aa,pad=false,false
if math.abs(ex)>=input.DEVICE_DEAD or math.abs(ey)>=input.DEVICE_DEAD
or between(rx)or between(ry)then
pad=true
k.snaps=0
elseif rx==-128 or ry==-128 then
aa=true
elseif b0 and(cj(rx)or cj(ry))and(rx==0 or ry==0)then
k.snaps=(k.snaps or 0)+1
if k.snaps>=input.KBM_SNAPS then aa=true end
end
if input.touch.mouse==now then aa=true end
if aa then k.keyAt=now end
if pad then k.padAt=now end
if not aa and not pad and input.touch.button==now
and now-k.keyAt>=input.KBM_QUIET and now-k.padAt>=1 then
pad=true
k.padAt=now
end
local bp=k.changedAt or-1000000
if aa and not k.seen and(now-bp>=input.KBM_HOLD or k.padAt<now)then
k.seen,k.pad,k.changedAt=true,false,now
elseif pad and not aa and not k.pad and(now-bp>=input.KBM_HOLD or k.keyAt<now)then
k.seen,k.pad,k.changedAt=false,true,now
end
return k.seen
end
input.chipSet="none"
function input.chip_set()
local want=nil
if input.kbm.seen then want="kbm"elseif input.kbm.pad then want="pad"else
local bL=input.device()if bL=="pad"then want="pad"elseif bL=="mouse"then want="kbm"end
end
if want~=nil then input.chipSet=want end
return input.chipSet
end
function input.space_jumps()
local gm=OF.gamemodes
if gm==nil or type(gm.is_running)~="function"or not gm.is_running()then return false end
if OF.groups~=nil and type(OF.groups.round_here)=="function"and not OF.groups.round_here()then return false end
local mode=type(gm.current)=="function"and gm.current()or nil
if mode==nil or input.SPACE_JUMP_MODES[mode.key]~=true then return false end
return input.kbm.seen==true
end
function input.shooter_keys(m)if m==nil or m.playerIndex~=0 or m.controller==nil then return false end
input.poll(m)input.kbm_step(m)
local on=input.space_jumps()if not on then
input.kbm.on,input.kbm.told=false,false
return false
end
input.kbm.on=true
if input.blocked()or OF.util.menu_has_screen()then return false end
local c=m.controller
local aH,R=c.buttonDown or 0,c.buttonPressed or 0
if OF.util.has_flag(aH,START_BUTTON)then
aH=aH-START_BUTTON
if not OF.util.has_flag(aH,A_BUTTON)then aH=aH+A_BUTTON end
end
if OF.util.has_flag(R,START_BUTTON)then
R=R-START_BUTTON
if not OF.util.has_flag(R,A_BUTTON)then R=R+A_BUTTON end
end
if M_MOUSE_BUTTON~=nil and input.mouse_pressed(M_MOUSE_BUTTON)then
if not OF.util.has_flag(aH,START_BUTTON)then aH=aH+START_BUTTON end
if not OF.util.has_flag(R,START_BUTTON)then R=R+START_BUTTON end
end
c.buttonDown,c.buttonPressed=aH,R
return true
end
input.TURBO_BUTTONS={{name="A",button=A_BUTTON},{name="B",button=B_BUTTON},}
function input.turbo_on(button)return OF.util.has_flag(ai(),button)end
function input.turbo_toggle(button)if type(OF.settings)~="table"or button==nil then return false end
local aX=ai()if OF.util.has_flag(aX,button)then
aX=aX-button
else
aX=aX+button
end
OF.settings.turboMask=aX
if OF.store.save_number~=nil then OF.store.save_number("set_turboMask",aX)end
return true
end
function input.reset_mine()if type(OF.settings)~="table"or(ai()or 0)==0 then return false end
OF.settings.turboMask=0
if OF.store.save_number~=nil then OF.store.save_number("set_turboMask",0)end
return true
end
function input.turbo_rate_stop()
local now=aO()for i,r in ipairs(input.TURBO_RATES)do
if r==now then return i end
end
return 2
end
function input.set_turbo_rate_stop(i)if type(OF.settings)~="table"then return false end
local rate=input.TURBO_RATES[math.floor(tonumber(i)or 0)]if rate==nil then return false end
OF.settings.turboRate=rate
if OF.store.save_number~=nil then OF.store.save_number("set_turboRate",rate)end
return true
end
function input.turbo_step_rate()return input.set_turbo_rate_stop(input.turbo_rate_stop()%#input.TURBO_RATES+1)end
input.TURBO_PICKS={{name="off",mask=0},{name="A",mask=A_BUTTON},{name="B",mask=B_BUTTON},{name="A and B",mask=A_BUTTON+B_BUTTON},}
function input.turbo_pick()
local cC=ai()for i,p in ipairs(input.TURBO_PICKS)do
if p.mask==cC then return i,p end
end
return 1,input.TURBO_PICKS[1]end
function input.set_turbo_pick(i)
local p=input.TURBO_PICKS[math.floor(tonumber(i)or 0)]if type(OF.settings)~="table"or p==nil then return false end
OF.settings.turboMask=p.mask
if OF.store.save_number~=nil then OF.store.save_number("set_turboMask",p.mask)end
return true
end
function input.turbo_rate()return aO()end
function input.pause_rows()
local rows={}
local picks={}for _,p in ipairs(input.TURBO_PICKS)do picks[#picks+1]=p.name end
rows[#rows+1]={name="Rapid fire",kind="choice",options=picks,index=(input.turbo_pick()),key="turbopick",step=function(dir)
local n=#input.TURBO_PICKS
input.set_turbo_pick((input.turbo_pick()-1+((dir or 1)<0 and-1 or 1))%n+1)end}
local bG={}for _,rate in ipairs(input.TURBO_RATES)do
bG[#bG+1]=string.format("about %.0f a second",30/rate)end
rows[#rows+1]={name="Repeat rate",kind="choice",options=bG,index=input.turbo_rate_stop(),key="turborate",step=function(dir)
local n=#input.TURBO_RATES
input.set_turbo_rate_stop((input.turbo_rate_stop()-1+((dir or 1)<0 and-1 or 1))%n+1)end}return rows
end
input.AIM_BUTTON=L_TRIG
input.AIM_TAKES={B_BUTTON}
local aP={}
local a_=0
local aT=-1
local bz=0
local bR={}
local bA={}for _,button in ipairs(input.AIM_TAKES)do bA[button]=true end
function input.aim_buttons()if OF.util.asks(OF.shooter,"weapon_of")then
local ok,shape=pcall(OF.shooter.weapon_of,0)if ok and shape~=nil then return bA end
end
return bR
end
function input.aim_held(m,button)if m~=nil and m.controller~=nil
and OF.util.has_flag(m.controller.buttonDown or 0,button)then
return true
end
local now=G()if now==nil or aT==nil then return false end
local cv=now-aT
return cv>=0 and cv<=1 and OF.util.has_flag(bz,button)end
function input.aim_layer(m)if m==nil or m.playerIndex~=0 or m.controller==nil then return 0 end
local bS=m.controller.buttonDown or 0
local takes=input.aim_buttons()
local ck=next(takes)~=nil
and OF.util.has_flag(bS,input.AIM_BUTTON)
local bH=0
for _,button in ipairs(input.AIM_TAKES)do
if OF.util.has_flag(bS,button)then
local cp=not OF.util.has_flag(a_,button)if cp and ck and takes[button]then aP[button]=true end
if aP[button]then
input.take(m,button)bH=bH+button
end
else
aP[button]=nil
end
end
a_=bS
aT=G()bz=bH
return bH
end
hook_event(HOOK_BEFORE_MARIO_UPDATE,function(m)if m.playerIndex==0 and OF.sounds.coin_step~=nil then OF.sounds.coin_step()end
input.poll(m)input.turbo(m)input.aim_layer(m)end)
OF.sounds=OF.sounds or{}
OF.sounds.MOVE=SOUND_MENU_CHANGE_SELECT
OF.sounds.PICK=SOUND_MENU_CLICK_FILE_SELECT
OF.sounds.BACK=SOUND_MENU_CAMERA_ZOOM_OUT
OF.sounds.OPEN=SOUND_MENU_PAUSE
OF.sounds.CLOSE=SOUND_MENU_REVERSE_PAUSE
OF.sounds.TAB=SOUND_MENU_CAMERA_ZOOM_IN
OF.sounds.DENIED=SOUND_MENU_CAMERA_BUZZ
OF.sounds.TICK=SOUND_MENU_MESSAGE_APPEAR
OF.sounds.COUNT=SOUND_GENERAL_COIN
OF.sounds.GO=SOUND_MENU_STAR_SOUND_LETS_A_GO
OF.sounds.WARN=SOUND_GENERAL_ENEMY_ALERT1
OF.sounds.SHOT=SOUND_GENERAL_RACE_GUN_SHOT
OF.sounds.CLOCK=SOUND_GENERAL2_SWITCH_TICK_FAST
OF.sounds.CLOCK_LAST=SOUND_GENERAL2_SWITCH_TICK_SLOW
OF.sounds.FINISH=SOUND_GENERAL_RACE_GUN_SHOT
OF.sounds.POOF=SOUND_OBJ_DEFAULT_DEATH
OF.sounds.CAUGHT=SOUND_MENU_CAMERA_BUZZ
OF.sounds.GOT_ONE=SOUND_GENERAL2_RIGHT_ANSWER
OF.sounds.CHIME=SOUND_MENU_COLLECT_SECRET
OF.sounds.BEST=SOUND_GENERAL2_RIGHT_ANSWER
OF.sounds.RECORD=SOUND_GENERAL2_STAR_APPEARS
local a8,a1=-1,{}
function OF.sounds.fresh(sound)if OF.sounds.dedupe==false or get_global_timer==nil then return true end
local now=get_global_timer()if now~=a8 then
a8,a1=now,{}end
if a1[sound]then return false end
a1[sound]=true
return true
end
function OF.sounds.play(sound)if sound==nil then return end
local m=gMarioStates[0]if m==nil or m.marioObj==nil then return end
if not OF.sounds.fresh(sound)then return end
play_sound(sound,rawget(_G,"gGlobalSoundSource")or m.marioObj.header.gfx.cameraToObject)end
function OF.sounds.play_body(sound)if sound==nil then return end
local m=gMarioStates[0]if m==nil or m.marioObj==nil then return end
if not OF.sounds.fresh(sound)then return end
play_sound(sound,m.marioObj.header.gfx.cameraToObject)end
function OF.sounds.play_from(cl,sound)if sound==nil then return end
local cm=cl~=nil and cl.header~=nil and cl.header.gfx or nil
if cm==nil or cm.cameraToObject==nil then
OF.sounds.play(sound)return
end
if not OF.sounds.fresh(sound)then return end
play_sound(sound,cm.cameraToObject)end
local ax=8
function OF.sounds.ladder(step)if type(step)~="number"then step=1 end
step=math.floor(OF.util.clamp(step,1,ax))
OF.sounds.play(SOUND_MENU_COLLECT_RED_COIN+((ax-step)<<16))end
OF.sounds.COIN_WORTH={yellow=1,red=2,blue=5}
local ao=0
local function a9()
local m=gMarioStates[0]
local cD=(ACT_FLAG_SWIMMING or 0)|(ACT_FLAG_METAL_WATER or 0)
local cq=SOUND_GENERAL_COIN_WATER~=nil and m~=nil and(m.action&cD)~=0
return cq and SOUND_GENERAL_COIN_WATER or SOUND_GENERAL_COIN
end
function OF.sounds.coin(worth,bM)worth=math.max(1,math.floor(tonumber(worth)or 1))
local sound=a9()
OF.sounds.play_body(sound)ao=ao+(worth-1)if bM~=nil and SOUND_MENU_COLLECT_RED_COIN~=nil then
local cE=math.floor(OF.util.clamp(bM,1,ax))-1
OF.sounds.play_body(SOUND_MENU_COLLECT_RED_COIN+(cE<<16))end
return sound
end
function OF.sounds.coin_step()if ao<=0 then return end
if get_global_timer~=nil and(get_global_timer()&1)~=0 then return end
ao=ao-1
OF.sounds.play_body(a9())end
local bq={{key="hello",name="Hello",char="CHAR_SOUND_HELLO"},{key="okey",name="Okey-dokey",char="CHAR_SOUND_OKEY_DOKEY"},{key="letsgo",name="Let's-a go",char="CHAR_SOUND_LETS_A_GO"},{key="herewego",name="Here we go",char="CHAR_SOUND_HERE_WE_GO"},{key="yahoo",name="Yahoo",char="CHAR_SOUND_YAHOO"},{key="yippee",name="Yippee",char="CHAR_SOUND_YAHOO_WAHA_YIPPEE"},{key="laugh",name="Laugh",char="CHAR_SOUND_HAHA"},{key="mamamia",name="Mamma mia",char="CHAR_SOUND_MAMA_MIA"},{key="doh",name="Doh",char="CHAR_SOUND_DOH"},{key="solong",name="So long-a Bowser",char="CHAR_SOUND_SO_LONGA_BOWSER"},{key="tired",name="I'm-a tired",char="CHAR_SOUND_IMA_TIRED"},{key="gameover",name="Game over",char="CHAR_SOUND_GAME_OVER"},{key="yawn",name="Yawn",char="CHAR_SOUND_YAWNING"},{key="snore",name="Snore",char="CHAR_SOUND_SNORING3"},{key="press",name="Press start to play",char="CHAR_SOUND_PRESS_START_TO_PLAY"},{key="punch",name="Punch",char="CHAR_SOUND_PUNCH_YAH"},{key="pound",name="Ground pound",char="CHAR_SOUND_GROUND_POUND_WAH"},{key="twirl",name="Twirl",char="CHAR_SOUND_TWIRL_BOUNCE"},{key="itsame",name="It's-a me",sound="SOUND_MENU_COIN_ITS_A_ME_MARIO"},{key="thankyou",name="Thank you",sound="SOUND_MENU_THANK_YOU_PLAYING_MY_GAME"},{key="peach",name="Peach thanks you",sound="SOUND_PEACH_THANK_YOU_MARIO"},{key="dear",name="Dear Mario",sound="SOUND_PEACH_DEAR_MARIO"},{key="stars",name="Power of the stars",sound="SOUND_PEACH_POWER_OF_THE_STARS"},{key="cake",name="Bake a cake",sound="SOUND_PEACH_BAKE_A_CAKE"},{key="bowser",name="Bowser laughs",sound="SOUND_MENU_BOWSER_LAUGH"},{key="roar",name="Bowser roars",sound="SOUND_OBJ2_BOWSER_ROAR"},{key="boo",name="Boo laughs",sound="SOUND_OBJ_BOO_LAUGH_LONG"},{key="koopa",name="Koopa talks",sound="SOUND_OBJ_KOOPA_TALK"},{key="bobomb",name="Bob-omb talks",sound="SOUND_OBJ_BOBOMB_BUDDY_TALK"},{key="king",name="King Bob-omb talks",sound="SOUND_OBJ_KING_BOBOMB_TALK"},{key="yoshi",name="Yoshi talks",sound="SOUND_GENERAL_YOSHI_TALK"},{key="ukiki",name="Ukiki chatters",sound="SOUND_OBJ_UKIKI_CHATTER_LONG"},{key="wiggler",name="Wiggler talks",sound="SOUND_OBJ_WIGGLER_TALK"},{key="penguin",name="Penguin yells",sound="SOUND_OBJ_BIG_PENGUIN_YELL"},{key="grunt",name="Boss grunts",sound="SOUND_OBJ2_BOSS_DIALOG_GRUNT"},}
OF.sounds.VOICES={}
OF.sounds.VOICE_ORDER={}for _,line in ipairs(bq)do
local constant=line.char or line.sound
local value=_G[constant]if type(value)=="number"and OF.sounds.VOICES[line.key]==nil then
local entry={key=line.key,name=line.name,constant=constant,char=line.char~=nil and value or nil,sound=line.sound~=nil and value or nil,}
OF.sounds.VOICES[line.key]=entry
table.insert(OF.sounds.VOICE_ORDER,entry)end
end
function OF.sounds.voice_count()return#OF.sounds.VOICE_ORDER
end
function OF.sounds.voice_name(key)
local entry=OF.sounds.VOICES[key]if entry==nil then return OF.lang.t("Silent")end
return OF.lang.t(entry.name)end
OF.sounds.VOICE_GAP=40
OF.sounds.lastVoiceAt=nil
function OF.sounds.say(key,m,force)
local entry=OF.sounds.VOICES[key]if entry==nil then return false end
local now=OF.util.optional("get_global_timer",0)or 0
if not force and OF.sounds.lastVoiceAt~=nil
and now-OF.sounds.lastVoiceAt<OF.sounds.VOICE_GAP
and now>=OF.sounds.lastVoiceAt then
return false
end
if m==nil then m=gMarioStates[0]end
if m==nil or m.marioObj==nil then return false end
OF.sounds.lastVoiceAt=now
if entry.char~=nil then
local play=OF.util.binding("play_character_sound")if play==nil then return false end
play(m,entry.char)return true
end
play_sound(entry.sound,m.marioObj.header.gfx.cameraToObject)return true
end
function OF.sounds.say_one_of(keys,m)if type(keys)~="table"or#keys==0 then return false end
local a2=keys
if#keys>1 and OF.sounds.lastVoiceKey~=nil then
a2={}for _,key in ipairs(keys)do
if key~=OF.sounds.lastVoiceKey then table.insert(a2,key)end
end
if#a2==0 then a2=keys end
end
local pick=a2[math.random(1,#a2)]
OF.sounds.lastVoiceKey=pick
return OF.sounds.say(pick,m)end
