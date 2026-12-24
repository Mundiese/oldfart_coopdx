OF=OF or{}
OF.tgstarsheet=OF.tgstarsheet or{}
local G=OF.tgstarsheet
local function TT()return OF.ttcore end
local function R()return OF.tgdice end
local floor,a0,min=math.floor,math.max,math.min
G.BOXES=13
G.UPPER_BONUS,G.UPPER_NEED=35,63
G.STAR_BONUS=100
G.NAMES={"Ones","Twos","Threes","Fours","Fives","Sixes","Three of a kind","Four of a kind","Full house","Small run","Long run","Five stars","Chance"}
function G.score(b,av)
local c=R().counts(av)
local aG=R().sum(av)if b>=1 and b<=6 then return c[b]*b end
local most,three,two=0,false,false
for v=1,6 do
if c[v]>most then most=c[v]end
if c[v]==3 then three=true end
if c[v]==2 then two=true end
end
if b==7 then return most>=3 and aG or 0 end
if b==8 then return most>=4 and aG or 0 end
if b==9 then return(three and two)and 25 or 0 end
local run=R().run(av)if b==10 then return run>=4 and 30 or 0 end
if b==11 then return run>=5 and 40 or 0 end
if b==12 then return most==5 and 50 or 0 end
if b==13 then return aG end
return 0
end
function G.totals(aQ,stars)
local aa,lower=0,0
for b=1,G.BOXES do
local v=aQ[b]if v~=nil then
if b<=6 then aa=aa+v else lower=lower+v end
end
end
local aA=aa>=G.UPPER_NEED and G.UPPER_BONUS or 0
return aa,aA,aa+aA+lower+(stars or 0)*G.STAR_BONUS
end
G.SCRATCH={1,12,2,3,11,10,9,8,4,7,5,6,13}
function G.best_box(aB,a5)
local best,at=-1,nil
for b=1,G.BOXES do
if aB[b]==nil then
local v=G.score(b,a5)if v>best then best,at=v,b end
end
end
if best==0 then
for _,b in ipairs(G.SCRATCH)do if aB[b]==nil then return b end end
end
return at
end
local aC="0123456789abcdefghijklmnopqrstuvwxyz"
local function a1(v)v=a0(0,min(36*36-1,floor(v)))
local hi,lo=floor(v/36),v%36
return string.sub(aC,hi+1,hi+1)..string.sub(aC,lo+1,lo+1)end
local function aH(s)
local ba,bb=string.find(aC,string.sub(s,1,1),1,true),string.find(aC,string.sub(s,2,2),1,true)if ba==nil or bb==nil then return nil end
return(ba-1)*36+bb-1
end
G.b36,G.un36=a1,aH
local function ab(a6)a6.dice,a6.mask,a6.rolls={0,0,0,0,0},0,0
end
local function am(aR,a7)
local count=#aR.order
local at=0
for k,s in ipairs(aR.order)do if s==a7 then at=k end end
for k=1,count do
local s=aR.order[(at+k-1)%count+1]if not aR.gone[s]then return s,(at+k-1)%count+1<=at end
end
return nil
end
local function ak(gs,aI)ab(gs)
local aJ,aE=am(gs,aI)if aJ==nil then
gs.over=true
gs.turn=0
return
end
if aE or aJ==aI then
if gs.round>=G.BOXES then
gs.over=true
gs.turn=0
return
end
gs.round=gs.round+1
end
gs.turn=aJ
end
function G.host_new(ai,rs,order,bd)ai.rng=bd
ai.stars=rs==2
ai.round=1
ai.boxes,ai.bonus,ai.gone={},{},{}for _,s in ipairs(order)do ai.boxes[s],ai.bonus[s]={},0 end
ab(ai)ai.turn=order[1]end
function G.host_resolve(bo)end
function G.host_ask(P,U,a2,x)if P.over or U~=P.turn then return false,"turn"end
if a2=="r"then
if P.rolls>=R().ROLLS then return false,"throws"end
local aw=P.rolls==0 and 0 or R().clean(x)if aw==31 then return false,"held"end
R().roll(P.rng,P.dice,aw)P.mask=aw
P.rolls=P.rolls+1
P.serial=(P.serial or 0)+1
P.ev={"r",U,P.rolls}P.resolve=R().ROLL
return true
end
if a2=="w"then
if P.rolls<1 then return false,"throw"end
local b=floor(tonumber(x)or 0)
local ag=P.boxes[U]if ag==nil or b<1 or b>G.BOXES or ag[b]~=nil then return false,"box"end
if P.stars and ag[12]==50 and G.score(12,P.dice)==50 then P.bonus[U]=P.bonus[U]+1 end
local v=G.score(b,P.dice)ag[b]=v
P.last={U,b}P.ev={"k",U,b*100+v}ak(P,U)return true
end
return false,"act"end
function G.host_auto(aS,aK)if aK~=aS.turn then return nil end
if aS.rolls==0 then return"r",0 end
return"w",G.best_box(aS.boxes[aK],aS.dice)end
function G.host_standin(ao,aL)if aL~=ao.turn then return nil end
if ao.rolls==0 then return"r",0 end
local aT=ao.boxes[aL]
local b=G.best_box(aT,ao.dice)
local v=G.score(b,ao.dice)if ao.rolls>=R().ROLLS or(b>=9 and b<=12 and v>0)then return"w",b end
local c=R().counts(ao.dice)
local keep,most=6,0
for f=6,1,-1 do if c[f]>most then keep,most=f,c[f]end end
local al=0
for k=1,R().COUNT do if ao.dice[k]==keep and most>=2 then al=R().with(al,k,true)end end
if al==31 then return"w",b end
return"r",al
end
function G.host_leave(aU,ax)aU.gone[ax]=true
if aU.turn==ax and not aU.over then ak(aU,ax)end
end
function G.total_of(bf,aM)
local _,_,total=G.totals(bf.boxes[aM]or{},bf.bonus[aM]or 0)return total
end
function G.result(bg)
local rows={}for _,s in ipairs(bg.order)do rows[#rows+1]={seat=s,score=G.total_of(bg,s)}end
return rows
end
function G.public(aj)
local sheets={}for k,s in ipairs(aj.order)do
local row={}for b=1,G.BOXES do
local v=aj.boxes[s][b]row[b]=v~=nil and a1(v)or".."end
sheets[k]=(aj.gone[s]and"x"or"")..tostring(s)..":"..table.concat(row)..":"..tostring(aj.bonus[s]or 0)end
return table.concat({"S"..aj.round,tostring(aj.turn or 0),tostring(aj.rolls),R().str(aj.dice),tostring(aj.mask),tostring(aj.serial or 0),table.concat(sheets,",")},"|")end
function G.read(bh)
local f={}for part in string.gmatch((bh or"").."|","([^|]*)|")do f[#f+1]=part end
if#f<7 or string.sub(f[1],1,1)~="S"then return nil end
local aN=R().parse(f[4])if aN==nil then return nil end
local aF={round=tonumber(string.sub(f[1],2))or 1,roller=tonumber(f[2])or 0,rolls=tonumber(f[3])or 0,dice=aN,mask=R().clean(f[5]),serial=tonumber(f[6])or 0,order={},sheet={}}for entry in string.gmatch(f[7]..",","([^,]*),")do
local a8,aO,aD,stars=string.match(entry,"^(x?)(%d+):([%w%.]+):(%d+)$")if aO~=nil and#aD==2*G.BOXES then
local s=tonumber(aO)
local row={}for b=1,G.BOXES do
local two=string.sub(aD,2*b-1,2*b)if two~=".."then row[b]=aH(two)end
end
local aV,aW,total=G.totals(row,tonumber(stars))aF.order[#aF.order+1]=s
aF.sheet[s]={boxes=row,stars=tonumber(stars)or 0,gone=a8=="x",upper=aV,bonus=aW,total=total}end
end
aF.key=aF.serial
return aF
end
function G.seat_word(t,i)
local s=t.vw and t.vw.sheet[i]if s==nil then return nil end
if s.gone then return OF.lang.fill("left - @",tostring(s.total))end
return OF.lang.fill("@ points",tostring(s.total))end
function G.status(n,t,i)
local ay=t.vw
if not ay or t.state~="T"then return nil end
if ay.roller==i then
if ay.rolls==0 then return OF.lang.t("Your turn - throw the dice"),"good"end
if ay.rolls>=R().ROLLS then return OF.lang.t("Write your dice into a box"),"good"end
return OF.lang.fill("Throw @ of 3 - or write your dice into a box",tostring(ay.rolls+1)),"good"end
local g=t.seats[ay.roller]if g==nil then return nil end
return OF.lang.fill("@ throws - round @ of 13",TT().name_of(g),tostring(ay.round)),"ink"end
function G.hints(t,i)
local aX=t.vw
if not aX or aX.roller~=i or t.state~="T"then return{}end
if aX.rolls==0 then return{{"A",OF.lang.t("Throw")}}end
local bi=TT().selection(TT().my_seat()or 0)or{}if(bi.row or 0)>0 then
return{{"Stick",OF.lang.t("Box")},{"A",OF.lang.t("Write it")}}end
if aX.rolls>=R().ROLLS then return{{"Stick",OF.lang.t("Down to the sheet")}}end
return{{"Stick",OF.lang.t("Die - down: sheet")},{"A",OF.lang.t("Hold")},{"Z",OF.lang.t("Throw the rest")}}end
local function N(aY,from,step)
local b=from
for _=1,G.BOXES do
b=b+step
if b<1 or b>G.BOXES then return nil end
if aY.boxes[b]==nil then return b end
end
return nil
end
function G.input(n,t,i,c,dx,dy,J)
local vw=t.vw
if not vw or t.state~="T"or vw.roller~=i then return end
R().sel_for(J,vw.key,vw.mask)
local T=vw.sheet[i]if T==nil then return end
if J.sheetKey~=vw.key then J.sheetKey,J.row=vw.key,(vw.rolls>=R().ROLLS)and(N(T,0,1)or 0)or 0 end
if vw.rolls==0 then J.row=0 end
if(J.row or 0)>0 then
if T.boxes[J.row]~=nil then J.row=N(T,0,1)or 0 end
if dy<0 then J.row=N(T,J.row,1)or J.row
elseif dy>0 then
local up=N(T,J.row,-1)if up~=nil then J.row=up elseif vw.rolls<R().ROLLS then J.row=0 end
end
if J.row>0 and TT().pressed(c,A_BUTTON or 0x8000)then TT().move(n,t,"w",J.row)end
return
end
if dy<0 and vw.rolls>0 then
J.row=N(T,0,1)or 0
return
end
R().input(n,t,c,dx,J,vw)end
function G.props(n,t,D,now)
local bj=t.vw
if not bj then return end
R().props(n,t,D,bj,now)end
function G.camera(n,t,i,D)if not t.vw then return nil end
return R().camera(n,t,i,D,"starsheet")end
function G.hear(n,t,e)
local D=OF.ttdraw
if e.kind=="r"then D.play(n,"dice")elseif e.kind=="k"then D.play(n,"chips")end
end
G.COL_W,G.ROW_H,G.NAME_W=64,25,172
function G.draw_sheet(H2,n,t,i,bl,sh,D)
local ap=t.vw
local a9=#ap.order
local w=G.NAME_W+a9*G.COL_W+24
local stars=t.rs==2
local rows=G.BOXES+(stars and 3 or 2)
local top=floor(sh*0.30)
local ad=a0(18,min(G.ROW_H,floor((sh-H2.MARGIN-170-top-50)/rows)))
local h=40+rows*ad+10
local x,y=floor(bl-H2.MARGIN-w),top
H2.plate(x,y,w,h,{strip="gold"})H2.text_mid(OF.lang.t("Star Sheet"),x+14,y+20,"body","gold",255,"left")
local live=ap.roller==i and t.state=="T"and ap.rolls>0
local a3=live and TT().selection(n)or nil
for k,s in ipairs(ap.order)do
local cx=x+G.NAME_W+(k-1)*G.COL_W+G.COL_W/2
local g=t.seats[s]
local name=g~=nil and TT().name_of(g)or"-"name=OF.util.short_name(name,6)H2.text_mid(name,cx,y+20,"caption",s==ap.roller and"good"or(s==i and"gold"or"ink2"),255,"center")end
local function aZ(r)return y+40+(r-1)*ad end
local O={}for b=1,6 do O[b]=b end
O[7]="upper"for b=7,G.BOXES do O[b+1]=b end
if stars then O[#O+1]="stars"end
O[#O+1]="total"
local r=0
for _,what in ipairs(O)do
r=r+1
local ry=aZ(r)if r%2==0 then H2.rect(x+6,ry,w-12,ad,{255,255,255},14)end
local word
if what=="upper"then word=OF.lang.fill("Bonus at @: +@",tostring(G.UPPER_NEED),tostring(G.UPPER_BONUS))elseif what=="stars"then word=OF.lang.t("Star bonus")elseif what=="total"then word=OF.lang.t("Total")else word=OF.lang.t(G.NAMES[what])end
local a4=a3~=nil and type(what)=="number"and(a3.row or 0)==what
if a4 then H2.rect(x+6,ry,w-12,ad,"accent",60)end
H2.text_mid(word,x+14,ry+ad/2,"caption",(what=="total")and"gold"or"ink",255,"left")for k,s in ipairs(ap.order)do
local ae=ap.sheet[s]
local bn=x+G.NAME_W+(k-1)*G.COL_W+G.COL_W/2
local X,ah=nil,"ink"if what=="upper"then
X,ah=tostring(ae.upper)..(ae.bonus>0 and" +"or""),ae.bonus>0 and"good"or"ink2"elseif what=="stars"then
if ae.stars>0 then X="+"..tostring(ae.stars*G.STAR_BONUS)end
elseif what=="total"then
X,ah=tostring(ae.total),"gold"else
local v=ae.boxes[what]if v~=nil then
X=tostring(v)ah=v==0 and"ink2"or"ink"elseif live and s==i then
X,ah=tostring(G.score(what,ap.dice)),a4 and"accent"or"ink2"end
end
if X~=nil then H2.text_mid(X,bn,ry+ad/2,"caption",ah,ae.gone and 120 or 255,"center")end
end
end
end
function G.hud(n,t,i,a_,sw,bk,D)
local az=t.vw
if not az then return end
G.draw_sheet(a_,n,t,i,sw,bk,D)if az.roller>0 and az.rolls>0 then
local base=floor(bk-a_.MARGIN-150)
local aP,cursor=az.mask,nil
if az.roller==i and t.state=="T"then
local aq=TT().selection(n)if aq~=nil and aq.diceKey==az.key then
aP=aq.mask or 0
if(aq.row or 0)==0 then cursor=aq.k end
end
end
local w=5*44+4*15+40
a_.plate(floor((sw-w)/2),base-8,w,62,{})R().hud_row(a_,sw/2,base+2,44,az.dice,aP,cursor,255)end
end
G.DEF={key="starsheet",name="Star Sheet",family="dice",seats={1,6},thumb="starsheet",blurb="five dice, thirteen boxes - fill the sheet for the highest total",venues={palace=true,mode=true},order=11,clock={turn=600},rulesets={{key="classic",name="Classic",clock=600,sheet={"1 to 6 players, five dice, up to three throws a turn: A throws, A holds, Z throws the rest.","Then write the dice into one free box (stick down to the sheet, A). 13 rounds.","Ones-Sixes: that face's sum; upper total 63 or more: +35.","Three / Four of a kind: all five's sum. Full house 25. Small run (4) 30, Long run (5) 40.","Five stars (five alike) 50. Chance: the sum. A box the dice do not fit takes 0.","The highest total wins; equal totals share. 20 s a decision.",}},{key="stars",name="Variant - star bonus",clock=600,sheet={"The classic sheet: 13 boxes, five dice, three throws a turn.","Ones-Sixes: that face's sum; upper total 63 or more: +35.","Three / Four of a kind: the sum. Full house 25. Runs 30 / 40. Five stars 50. Chance.","Star bonus: five alike again, once Five stars holds 50, adds 100.","The dice still go into a free box. The highest total wins; 20 s a decision.",}},},host_new=G.host_new,host_ask=G.host_ask,host_auto=G.host_auto,host_standin=G.host_standin,host_leave=G.host_leave,host_resolve=G.host_resolve,public=G.public,result=G.result,read=G.read,props=G.props,camera=G.camera,hud=G.hud,input=G.input,hear=G.hear,status=G.status,hints=G.hints,seat_word=G.seat_word,}
OF.ttpending=OF.ttpending or{}
OF.ttpending[#OF.ttpending+1]=G.DEF
function G.ready()return true
end
