OF=OF or{}
OF.canvas=OF.canvas or{}
local G=OF.canvas
G.W,G.H=64,40
G.PALETTE={[0]={242,234,214},{24,22,28},{250,250,246},{226,46,46},{250,140,30},{252,220,40},{70,200,70},{30,120,60},{30,170,160},{50,110,230},{150,220,255},{140,70,210},{250,120,180},{130,80,40},{210,170,120},{150,150,156},}G.COLOURS=15
G.SIZES={0,1,2,4}G.SEND_EVERY=3
G.CODE="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"G.CLEAR_WINDOW=45
G.MODEL_K=0.25
G.EASEL_SCALE=2.0
G.BASE_W,G.BASE_H,G.BASE_Y,G.BASE_Z=160,100,110,4
function G.blank()
local t={}for i=1,G.W*G.H do t[i]=0 end
return t
end
function G.board()return{cells=G.blank(),ops={},redo={},dirty=true}end
function G.empty(cells)if cells==nil then return true end
for i=1,G.W*G.H do
if(cells[i]or 0)~=0 then return false end
end
return true
end
local W,H=G.W,G.H
function G.dab(cells,x,y,r,c)for dy=-r,r do
local yy=y+dy
if yy>=0 and yy<H then
for dx=-r,r do
local xx=x+dx
if xx>=0 and xx<W and dx*dx+dy*dy<=r*r+r then
cells[yy*W+xx+1]=c
end
end
end
end
end
local b1=G.dab
function G.line(cells,x0,y0,x1,y1,r,c)
local dx,dy=math.abs(x1-x0),-math.abs(y1-y0)
local co,cp=x0<x1 and 1 or-1,y0<y1 and 1 or-1
local aO=dx+dy
for _=1,200 do
b1(cells,x0,y0,r,c)if x0==x1 and y0==y1 then break end
local e2=2*aO
if e2>=dy then aO=aO+dy;x0=x0+co end
if e2<=dx then aO=aO+dx;y0=y0+cp end
end
end
function G.fill(cells,x,y,c)if x<0 or x>=W or y<0 or y>=H then return end
local from=cells[y*W+x+1]if from==c then return end
local R={y*W+x}
local n=0
while#R>0 and n<W*H do
local i=table.remove(R)if cells[i+1]==from then
cells[i+1]=c
n=n+1
local b2,b3=i%W,math.floor(i/W)if b2>0 then R[#R+1]=i-1 end
if b2<W-1 then R[#R+1]=i+1 end
if b3>0 then R[#R+1]=i-W end
if b3<H-1 then R[#R+1]=i+W end
end
end
end
function G.encode(points)
local out={}for i,p in ipairs(points)do
out[#out+1]=string.sub(G.CODE,p[1]+1,p[1]+1)..string.sub(G.CODE,p[2]+1,p[2]+1)if i>=120 then break end
end
return table.concat(out)end
function G.decode(text)
local a0={}if type(text)~="string"then return a0 end
for i=1,#text-1,2 do
local x=string.find(G.CODE,string.sub(text,i,i),1,true)
local y=string.find(G.CODE,string.sub(text,i+1,i+1),1,true)if x==nil or y==nil then return{}end
x,y=x-1,y-1
if x>=W or y>=H then return{}end
a0[#a0+1]={x,y}end
return a0
end
function G.apply(b,op,b4)
local cells=b.cells
if op.k=="s"then
local a1=G.decode(op.p)
local r=G.SIZES[op.z]or 1
local c=math.max(0,math.min(G.COLOURS,op.c or 1))for i=1,#a1 do
local a,p=a1[i-1]or a1[i],a1[i]G.line(cells,a[1],a[2],p[1],p[2],r,c)end
elseif op.k=="f"then
G.fill(cells,op.x or 0,op.y or 0,math.max(0,math.min(G.COLOURS,op.c or 1)))elseif op.k=="x"then
b.cells=G.blank()end
if b4 then table.insert(b.ops,op)end
b.dirty=true
end
function G.redraw(b)b.cells=G.blank()for _,op in ipairs(b.ops)do G.apply(b,op,false)end
b.dirty=true
end
function G.take_op(b,op)b.redo=b.redo or{}if op.k=="u"then
local ops=b.ops
local bf=ops[#ops]if bf==nil then return end
local group=bf.n
local first=#ops
while first>1 and ops[first-1].n==group do first=first-1 end
local aS={}for i=first,#ops do aS[#aS+1]=ops[i]end
for i=#ops,first,-1 do ops[i]=nil end
b.redo[#b.redo+1]=aS
G.redraw(b)return
end
if op.k=="r"then
local bg=table.remove(b.redo)if bg==nil then return end
for _,o in ipairs(bg)do G.apply(b,o,true)end
return
end
if#b.redo>0 then b.redo={}end
G.apply(b,op,true)end
function G.can_redo(b)return b~=nil and b.redo~=nil and#b.redo>0
end
function G.late_ops(b)
local out={}for _,op in ipairs(b.ops)do out[#out+1]=op end
local aT=b.redo or{}for i=#aT,1,-1 do
for _,op in ipairs(aT[i])do out[#out+1]=op end
end
for _=1,#aT do out[#out+1]={k="u",n=0}end
return out
end
function G.snap_push(aF,bh,bL,most)aF[#aF+1]=bL
while#aF>(most or 24)do table.remove(aF,1)end
for i=#bh,1,-1 do bh[i]=nil end
end
function G.snap_step(from,to,now)
local bi=table.remove(from)if bi==nil then return nil end
to[#to+1]=now
return bi
end
function G.pick(cF,cells,x,y,w,h,most)w,h,most=w or G.W,h or G.H,most or G.COLOURS
if cells==nil or x==nil or y==nil or x<0 or y<0 or x>=w or y>=h then return false end
local v=cells[y*w+x+1]or 0
if v<1 or v>most then return false end
cF.colour=v
return true
end
function G.encode_rle(cells)
local out,n={},W*H
local i=1
while i<=n do
local c=cells[i]or 0
local j=i
while j<n and j-i<63 and(cells[j+1]or 0)==c do j=j+1 end
out[#out+1]=string.sub(G.CODE,c+1,c+1)out[#out+1]=string.sub(G.CODE,j-i+1,j-i+1)i=j+1
end
return table.concat(out)end
function G.decode_rle(text)if type(text)~="string"or#text%2~=0 then return nil end
local cells,at,n={},0,W*H
for i=1,#text-1,2 do
local c=string.find(G.CODE,string.sub(text,i,i),1,true)
local a2=string.find(G.CODE,string.sub(text,i+1,i+1),1,true)if c==nil or a2==nil or c-1>G.COLOURS then return nil end
c=c-1
if at+a2>n then return nil end
for k=1,a2 do cells[at+k]=c end
at=at+a2
end
if at~=n then return nil end
return cells
end
function G.scale_of(e)return(e~=nil and e.scale)or G.EASEL_SCALE end
function G.canvas_size(e)
local s=G.scale_of(e)return G.BASE_W*s,G.BASE_H*s
end
function G.easel_frame(e)
local a=(e.yaw or 0)*math.pi/0x8000
local fx,fz=math.sin(a),math.cos(a)
local cq,rz=fz,-fx
local s=G.scale_of(e)return fx,fz,cq,rz,e.x+fx*G.BASE_Z*s,e.y+G.BASE_Y*s,e.z+fz*G.BASE_Z*s
end
local function aG(x,y,w,h,c,a)djui_hud_set_color(c[1],c[2],c[3],a or 255)djui_hud_render_rect(x,y,w,h)end
local aP=setmetatable({},{__mode="k"})
local function aE(cells)
local r=aP[cells]if r~=nil then return r end
local count,bt={},0
for i=1,W*H do
local v=cells[i]or 0
count[v]=(count[v]or 0)+1
if count[v]>(count[bt]or 0)then bt=v end
end
r={bg=bt}for row=0,H-1 do
local base=row*W
local col=0
while col<W do
local v=cells[base+col+1]or 0
local ap=col+1
while ap<W and(cells[base+ap+1]or 0)==v do ap=ap+1 end
if v~=bt then
local n=#r
r[n+1],r[n+2],r[n+3],r[n+4]=row,col,ap,v
end
col=ap
end
end
aP[cells]=r
return r
end
G.runs_of=aE
function G.draw_small(cells,x,y,bM)if cells==nil then return end
local r=aE(cells)
local s=bM/2
local fl=math.floor
aG(x,y,fl(x+W*s)-x,fl(y+H*s)-y,G.PALETTE[r.bg]or G.PALETTE[0])for i=1,#r,4 do
local row,c0,c1=r[i],r[i+1],r[i+2]
local b5,b6=fl(x+c0*s),fl(y+row*s)aG(b5,b6,fl(x+c1*s)-b5,fl(y+(row+1)*s)-b6,G.PALETTE[r[i+3]]or G.PALETTE[0])end
end
local aH,aU={x=0,y=0,z=0},{x=0,y=0,z=0}
local function aj(x,y,z)aH.x,aH.y,aH.z=x,y,z
if not OF.util.asks(OF.util,"world_screen")or not OF.util.world_screen(aH,aU)then return nil end
return aU.x,aU.y
end
function G.draw_on_easel(e,cells,keep)
local _,_,cr,cs,b7,b8,b9=G.easel_frame(e)
local cw,ct=G.canvas_size(e)
local hw,hh=cw/2,ct/2
local function corner(u,v)return aj(b7+cr*(u*hw),b8+v*hh,b9+cs*(u*hw))end
local bu,bN=corner(-1,1)
local bO,by=corner(1,1)
local cx,bP=corner(-1,-1)
local dx,dy=corner(1,-1)if bu==nil or bO==nil or cx==nil or dx==nil then
if keep~=nil then keep.quad=nil end
return false
end
if keep~=nil then
local q=keep.quadPts or{}keep.quadPts=q
q[1],q[2],q[3],q[4],q[5],q[6],q[7],q[8],q.ok=bu,bN,bO,by,cx,bP,dx,dy,true
keep.quad=q
end
local function at(u,v)
local tx,ty=bu+(bO-bu)*u,bN+(by-bN)*u
local ca,cb=cx+(dx-cx)*u,bP+(dy-bP)*u
return tx+(ca-tx)*v,ty+(cb-ty)*v
end
for row=0,H-1 do
local v0,v1,vm=row/H,(row+1)/H,(row+0.5)/H
local _,bB=at(0,v0)
local _,bC=at(0,v1)
local lx=at(0,vm)
local bD=at(1,vm)
local top,h=math.min(bB,bC),math.abs(bC-bB)+1
aG(math.min(lx,bD),top,math.abs(bD-lx),h,G.PALETTE[0])if cells~=nil then
local base=row*W
local aI,bj=cells[base+1],0
for col=1,W do
local v=col<W and cells[base+col+1]or-1
if v~=aI then
if aI~=0 then
local bE=at(bj/W,vm)
local bF=at(col/W,vm)aG(math.min(bE,bF),top,math.abs(bF-bE)+1,h,G.PALETTE[aI])end
aI,bj=v,col
end
end
end
end
return true
end
function G.quad_uv(q,cc,py)if q==nil or not q.ok or cc==nil or py==nil then return nil end
local top,bG=(q[2]+q[4])/2,(q[6]+q[8])/2
if bG-top<4 then return nil end
local v=(py-top)/(bG-top)
local u=0
for _=1,2 do
local left,a3=q[1]+(q[5]-q[1])*v,q[3]+(q[7]-q[3])*v
if a3-left<4 then return nil end
u=(cc-left)/(a3-left)
local t,cd=q[2]+(q[4]-q[2])*u,q[6]+(q[8]-q[6])*u
if cd-t<4 then return nil end
v=(py-t)/(cd-t)end
return u,v
end
function G.quad_point(q,u,v)if q==nil or not q.ok then return nil end
local ce,cf=q[1]+(q[3]-q[1])*u,q[2]+(q[4]-q[2])*u
local cu,by=q[5]+(q[7]-q[5])*u,q[6]+(q[8]-q[6])*u
return ce+(cu-ce)*v,cf+(by-cf)*v
end
function G.fresh_brush(aR)aR.colour,aR.size,aR.bucket=aR.colour or 1,aR.size or 2,false
aR.cursor,aR.stroke,aR.strokeN,aR.pending,aR.lastSend=nil,nil,aR.strokeN or 0,{},0
aR.clearArmed,aR.mouseWas,aR.stepHeld=0,0,{}aR.quad,aR.tray=nil,nil
end
local function ad()return OF.util.optional("get_global_timer",0)or 0
end
function G.step_button(cv,bk,button,frame)cv.stepHeld=cv.stepHeld or{}
local aV=cv.stepHeld
if OF.util.asks(OF.quickslots,"claims")and OF.quickslots.claims(button)then bk=0 end
if not OF.util.has_flag(bk or 0,button)then
aV[button]=nil
return false
end
local st=aV[button]if st==nil then
aV[button]={next=frame+((OF.input~=nil and OF.input.REPEAT_DELAY)or 17)}return true
end
if frame>=st.next then
st.next=frame+((OF.input~=nil and OF.input.REPEAT_INTERVAL)or 5)return true
end
return false
end
function G.tray_hit(cG,bQ,bR)
local aW=cG.tray
if bQ==nil or bR==nil or aW==nil then return nil end
for i=1,aW.n or 0 do
local b=aW[i]if bQ>=b.x and bQ<b.x+b.w and bR>=b.y and bR<b.y+b.h then return b end
end
return nil
end
function G.mouse_state(cB)
local aX=math.floor(tonumber(OF.util.optional("djui_hud_get_mouse_buttons_down",0))or 0)
local aq=0
for _,b in ipairs({L_MOUSE_BUTTON or 1,R_MOUSE_BUTTON or 4,M_MOUSE_BUTTON or 2})do
if OF.util.has_flag(aX,b)and not OF.util.has_flag(cB.mouseWas or 0,b)then aq=aq+b end
end
cB.mouseWas=aX
return aX,aq
end
function G.hold_mouse(cC,key,on)if cC.mouseOn==on then return end
cC.mouseOn=on
if OF.util.asks(OF.input,"hold_mouse")then OF.input.hold_mouse(key,on)end
end
function G.mouse_xy()return tonumber(OF.util.optional("djui_hud_get_mouse_x",nil)),tonumber(OF.util.optional("djui_hud_get_mouse_y",nil))end
local function O(br,bS,force)if#br.pending<2 and not(force and#br.pending>=1)then return end
bS({k="s",n=br.strokeN,c=br.stroke.c,z=br.stroke.z,p=G.encode(br.pending)})br.pending={br.pending[#br.pending]}br.lastSend=ad()end
local function aw(b_,bT,frame)if frame-b_.clearArmed<G.CLEAR_WINDOW then
b_.strokeN=b_.strokeN+1
bT({k="x",n=b_.strokeN})b_.clearArmed=0
else
b_.clearArmed=frame
end
end
function G.clear_armed(cD)return(cD.clearArmed or 0)>0 and ad()-cD.clearArmed<G.CLEAR_WINDOW
end
function G.paint_input(m,c,P,aa,bl,ak)
local bb,X=c.buttonPressed or 0,c.buttonDown or 0
local function ay(b)return OF.util.has_flag(bb,b)end
local frame=ad()G.hold_mouse(P,bl,true)
local aJ,ae=G.mouse_state(P)
local mx,my=G.mouse_xy()P.cursor=P.cursor or{W/2,H/2}P.pending=P.pending or{}P.strokeN=P.strokeN or 0
P.lastSend=P.lastSend or 0
P.clearArmed=P.clearArmed or 0
local sx,sy=c.stickX or 0,c.stickY or 0
if math.abs(sx)>8 or math.abs(sy)>8 then
local k=0.012+0.00008*math.max(math.abs(sx),math.abs(sy))P.cursor[1]=math.max(0,math.min(W-0.01,P.cursor[1]+sx*k))P.cursor[2]=math.max(0,math.min(H-0.01,P.cursor[2]-sy*k))P.padCursor=true
end
local u,v=G.quad_uv(P.quad,mx,my)
local U=u~=nil and u>=0 and u<1 and v>=0 and v<1
if U and(P.lastMx~=mx or P.lastMy~=my or aJ~=0)then
P.cursor[1],P.cursor[2]=u*W,v*H
P.padCursor=false
end
P.lastMx,P.lastMy=mx,my
local bz,cy=math.floor(P.cursor[1]),math.floor(P.cursor[2])if ak~=nil then P.canRedo=G.can_redo(ak)else P.canRedo=nil end
local av=not P.noDpad
local cg,bA=U_CBUTTONS or 0x0008,D_CBUTTONS or 0x0004
if(av and G.step_button(P,X,R_JPAD,frame))or(not av and G.step_button(P,X,cg,frame))then
P.colour=P.colour%G.COLOURS+1
end
if(av and G.step_button(P,X,L_JPAD,frame))or(not av and G.step_button(P,X,bA,frame))then
P.colour=(P.colour-2)%G.COLOURS+1
end
local aQ=tonumber(OF.util.optional("djui_hud_get_mouse_scroll_y",0))or 0
if(av and G.step_button(P,X,U_JPAD,frame))or G.step_button(P,X,R_CBUTTONS,frame)or aQ>0 then
P.size=math.min(#G.SIZES,P.size+1)end
if(av and G.step_button(P,X,D_JPAD,frame))or G.step_button(P,X,L_CBUTTONS,frame)or aQ<0 then
P.size=math.max(1,P.size-1)end
if OF.util.has_flag(ae,L_MOUSE_BUTTON or 1)then
local b=G.tray_hit(P,mx,my)if b~=nil then
if b.kind=="colour"then P.colour=b.val
elseif b.kind=="size"then P.size=b.val
elseif b.kind=="bucket"then P.bucket,P.picking=not P.bucket,false
elseif b.kind=="pick"then P.picking,P.bucket=not P.picking,false
elseif b.kind=="undo"then aa({k="u",n=0})elseif b.kind=="redo"then aa({k="r",n=0})elseif b.kind=="clear"then aw(P,aa,frame)end
OF.gamemodes.round_sound_throttled("cvtray",2,SOUND_MENU_CLICK_FILE_SELECT,nil)return b.kind
end
end
local aA=OF.util.has_flag(aJ,L_MOUSE_BUTTON or 1)
local aB=OF.util.has_flag(aJ,R_MOUSE_BUTTON or 4)
local aY=U and aA
local bU=OF.util.has_flag(X,A_BUTTON)and not aB
local bV=OF.util.has_flag(X,B_BUTTON)and not aA
local ax=P.picking and U and OF.util.has_flag(ae,L_MOUSE_BUTTON or 1)if ax or(ay(X_BUTTON or 0x0040)and ae==0)then
G.pick(P,ak~=nil and ak.cells or nil,bz,cy)if ax then P.picking=false end
end
local painting=bU or(aY and not P.bucket and not P.picking)
local ah=bV or(U and aB)if P.waitRelease then
if OF.util.has_flag(X,A_BUTTON)or aA or aB then
painting,ah=false,false
else
P.waitRelease=nil
end
end
if painting or ah then
local col=ah and 0 or P.colour
P.rubbing=ah
if P.stroke==nil or P.stroke.c~=col or P.stroke.z~=P.size then
if P.stroke~=nil then O(P,aa,true)end
P.strokeN=P.strokeN+1
P.stroke={c=col,z=P.size}P.pending={}end
local aZ=P.pending[#P.pending]if aZ==nil or aZ[1]~=bz or aZ[2]~=cy then P.pending[#P.pending+1]={bz,cy}end
if frame-P.lastSend>=G.SEND_EVERY or#P.pending>=100 then O(P,aa,false)end
elseif P.stroke~=nil then
O(P,aa,true)P.stroke,P.pending=nil,{}P.rubbing=false
else
P.rubbing=false
end
local aD=P.bucket and U and OF.util.has_flag(ae,L_MOUSE_BUTTON or 1)if ay(Z_TRIG)or(U and OF.util.has_flag(ae,M_MOUSE_BUTTON or 2))or aD then
P.strokeN=P.strokeN+1
aa({k="f",n=P.strokeN,c=P.colour,x=bz,y=cy})
OF.gamemodes.round_sound_throttled("cvfill",3,SOUND_GENERAL_SOFT_LANDING or SOUND_MENU_CLICK_FILE_SELECT,nil)end
if ay(L_TRIG)then aa({k="u",n=0})end
if ay(R_TRIG)then
if G.can_redo(ak)then
aa({k="r",n=0})P.clearArmed=0
else
aw(P,aa,frame)end
end
return nil
end
function G.flush(b0,bW)if b0.stroke~=nil and b0.pending~=nil and#b0.pending>=1 then O(b0,bW,true)end
b0.stroke,b0.pending=nil,{}end
local function H_()return OF.hud end
local function tw(text,token)return H_().ink_width(text,token or"body")end
G.tw=tw
function G.clear_corner(x,y,w,h)if OF.util.asks(OF.util,"in_round_corner")and OF.util.in_round_corner(x,y,w,h)then
local sh=djui_hud_get_screen_height()
local _,top=OF.util.round_meter_box(djui_hud_get_screen_width(),sh)return math.floor(top-2*sh/240-h-1)end
return y
end
function G.clear_board(x,y,w,h)
local cE=OF.util
local al,n=cE.boardBoxes,cE.boardBoxCount or 0
if type(al)~="table"then return x end
for i=1,n,4 do
local ch,cz,ci,cA=al[i],al[i+1],al[i+2],al[i+3]if ch~=nil and x<ci+6 and x+w>ch-6 and y<cA+6 and y+h>cz-6 then
x=math.floor(ci+8)end
end
return x
end
function G.chip_row(list,x,cj,size,bn,bX)
local bd=H_()
local bH=bd.glyph_set()
local at=x
for i,aK in ipairs(list)do
if i>1 then at=at+bd.S.s4 end
local gw=bd.glyph_width(aK[1],size,bH)if bn~=false then bd.glyph(aK[1],at,cj-size/2,size,255,bH)end
at=at+gw+bd.S.s2
local lw=tw(aK[2],"body")if bn~=false then bd.text_mid(aK[2],at,cj,"body",bX or"ink",235)end
at=at+lw
end
return at-x
end
G.KEYS={paint={pad="A",mouse="left",key="Jump"},rub={pad="B",mouse="right",key="Punch"},fill={pad="Z",mouse="middle",key="Crouch"},colour={pad="DPAD",padText="<>",key="D<+D>"},size={pad="DPAD",padText="^v",mouse="scroll",key="D^+Dv"},undo={pad="L",key="L"},clear={pad="R",key="R"},pick={pad="X",key="X"},redo={pad="R",key="R"},colourC={pad="C",padText="^v",key="C^+Cv"},sizeC={pad="C",padText="<>",mouse="scroll",key="C<+C>"},}
local function ab(cH,x,y,w,h,kind,ck)
local az=cH.trayBoxes
local n=az.n+1
local b=az[n]if b==nil then b={}az[n]=b end
b.x,b.y,b.w,b.h,b.kind,b.val=x,y,w,h,kind,ck
az.n=n
end
G.CARD={band=8,kick=40,rim=2,inset=24,type=0.36}
local ai,am={},nil
function G.dark_card(x,y,w,h,ag)
local C=OF.edge
if C==nil then return 0 end
local u=C.unit()
local bI=G.CARD
C.begin(1,u)
local t=math.max(1,math.floor(bI.rim*u+0.5))C.rect(x,y,w,h,C.INK,1)C.rect(x,y,w,t,C.ACC,1)C.rect(x,y+h-t,w,t,C.ACC,1)C.rect(x,y+t,t,h-2*t,C.ACC,1)C.rect(x+w-t,y+t,t,h-2*t,C.ACC,1)
local a4=0
if ag~=nil and ag~=""then
a4=math.floor((bI.band+bI.kick)*u)
local bo=(OF.lang~=nil and type(OF.lang.current)=="function")and OF.lang.current()or nil
if bo~=am then ai,am={},bo end
local word=ai[ag]if word==nil then
word=string.upper(OF.util.name_safe(OF.lang.t(ag)))ai[ag]=word
end
local a5=math.min(bI.inset*u,w/6)C.text_cap(C.fit(word,bI.type*u,w-2*a5),x+a5,y+bI.band*u+bI.kick*u/2+2*u,bI.type*u,C.ACC,1)end
C.finish()return a4
end
function G.hud_tray(aN,sw,cl,a_)
local Hh=H_()
local C=OF.edge
local K=G.KEYS
local u=math.min(sw/1920,cl/1080)
local J=math.max(14,math.floor(34*u))
local N=math.max(3,math.floor(6*u))
local pad=math.max(8,math.floor(14*u))
local aC=math.max(16,math.floor(26*u))
local a6=math.floor((G.CARD.band+G.CARD.kick)*u)
local a7=G.clear_armed(aN)
local tools={{"bucket",OF.lang.t("Bucket"),aN.bucket==true},{"pick",OF.lang.t("Pick colour"),aN.picking==true},{"undo",OF.lang.t("Undo"),false,"redo",OF.lang.t("Redo")},{"clear",a7 and OF.lang.t("Again to clear")or OF.lang.t("Clear"),a7}}
local ao={{K.paint,OF.lang.t("Paint")},{K.rub,OF.lang.t("Rub out")},{K.fill,OF.lang.t("Fill")},{K.pick,OF.lang.t("Pick colour")},{aN.noDpad and K.colourC or K.colour,OF.lang.t("Colour")},{aN.noDpad and K.sizeC or K.size,OF.lang.t("Brush")},{pair={{K.undo,OF.lang.t("Undo")},{K.redo,OF.lang.t("Redo")}}}}if a_~=nil then
for _,t in ipairs(a_.tools or{})do tools[#tools+1]=t end
for _,cm in ipairs(a_.hints or{})do ao[#ao+1]=cm end
end
local aL=5
local a8=aL*(J+N)-N
local T=math.max(a8,#G.SIZES*(J+N)-N)for _,t in ipairs(tools)do
local need=tw(t[2],"body")+2*pad
if t[4]~=nil then need=2*math.max(need,tw(t[5],"body")+2*pad)+N end
T=math.max(T,need)end
for _,bJ in ipairs(ao)do T=math.max(T,G.chip_row(bJ.pair or{bJ},0,0,aC,false))end
local a9=math.ceil(G.COLOURS/aL)
local w=math.floor(T+2*pad)
local h=math.floor(a6+pad+a9*(J+N)+(J+N)+#tools*(J+N)+pad+#ao*(aC+N))
local x=math.floor(sw-Hh.MARGIN-w)
local y=math.floor((cl-h)/2)y=G.clear_corner(x,y,w,h)G.dark_card(x,y,w,h,"Paint")
local aM,ba=C.PAPER,C.ACC
aN.trayBoxes=aN.trayBoxes or{n=0}aN.trayBoxes.n=0
local cn=x+pad+math.floor((T-a8)/2)
local by=y+a6
for i=1,G.COLOURS do
local c,r=(i-1)%aL,math.floor((i-1)/aL)
local bY,bp=cn+c*(J+N),by+r*(J+N)if i==aN.colour then Hh.rect(bY-3,bp-3,J+6,J+6,ba,255)end
Hh.rect(bY,bp,J,J,G.PALETTE[i],255)ab(aN,bY,bp,J,J,"colour",i)end
by=by+a9*(J+N)
local bx=x+pad+math.floor((T-(#G.SIZES*(J+N)-N))/2)for i=1,#G.SIZES do
local on=i==aN.size
Hh.rect(bx,by,J,J,on and C.LIT or C.CELL,255)if on then Hh.rect(bx,by+J-3,J,3,ba,255)end
local d=math.max(3,math.floor(J*(0.18+0.16*(i-1))))Hh.rect(bx+(J-d)/2,by+(J-d)/2,d,d,G.PALETTE[aN.colour]or G.PALETTE[1],255)ab(aN,bx,by,J,J,"size",i)bx=bx+J+N
end
by=by+J+N
for _,t in ipairs(tools)do
local on=t[3]==true
local bw=t[4]~=nil and math.floor((T-N)/2)or T
Hh.rect(x+pad,by,bw,J,on and C.LIT or C.CELL,255)if on then Hh.rect(x+pad,by+J-3,bw,3,ba,255)end
Hh.text_in(t[2],x+pad,by,bw,J,"body",on and ba or aM,255)ab(aN,x+pad,by,bw,J,t[1],nil)if t[4]~=nil then
local rx=x+pad+bw+N
local rw=T-bw-N
Hh.rect(rx,by,rw,J,C.CELL,255)Hh.text_in(t[5],rx,by,rw,J,"body",aN.canRedo==false and C.MUTE or aM,255)ab(aN,rx,by,rw,J,t[4],nil)end
by=by+J+N
end
by=by+pad
for _,bK in ipairs(ao)do
G.chip_row(bK.pair or{bK},x+pad,by+aC/2,aC,nil,aM)by=by+aC+N
end
aN.tray=aN.trayBoxes
return y,x
end
function G.hud_cursor(bs)
local bZ=H_()
local q=bs.quad
if q==nil then return end
local px,py=G.quad_point(q,(bs.cursor~=nil and bs.cursor[1]or W/2)/W,(bs.cursor~=nil and bs.cursor[2]or H/2)/H)if px==nil then return end
local bq=math.abs(q[3]-q[1])/W
local r=math.max(3,((G.SIZES[bs.size or 2]or 1)+0.5)*bq)bZ.arc(px,py,r+1,1,3,"shade",200,24)bZ.arc(px,py,r,1,2,(bs.bucket or bs.picking)and"accent"or"ink",255,24)if not bs.rubbing then
bZ.rect(px-2,py-2,4,4,G.PALETTE[bs.colour or 1]or G.PALETTE[1],255)end
end
function G.ready()return true end
