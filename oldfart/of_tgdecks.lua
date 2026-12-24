OF=OF or{}
OF.tgdecks=OF.tgdecks or{}
local G=OF.tgdecks
local TK=OF.tablekit
local floor,ax,min=math.floor,math.max,math.min
G.ALPHA="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$&()*+/:<=>?@[]^_{}~"
function G.id(ch)if ch==nil or ch==""or ch=="-"then return nil end
local k=string.find(G.ALPHA,ch,1,true)return k~=nil and k-1 or nil
end
local O={}for c,cf in ipairs({"r","y","g","b"})do
for k,kf in ipairs({"0","1","2","3","4","5","6","7","8","9","s","r","d"})do
O[(c-1)*13+k]=cf..kf
end
end
O[53],O[54]="w","w4"
local aj={"01","02","03","04","05","06","07","08","09","10","11","12","wild"}
local P={}for c,aI in ipairs({"r","y","g","b"})do
for n=1,12 do P[(c-1)*12+n]=string.format("%s%02.0f",aI,n)end
end
P[49],P[50]="w","s"
local ak={"bomb","snip","peek","dodge","pass2","scramble","swipe","halt","dud"}
local N={}for c,aJ in ipairs({"r","y","g","b"})do
for n=1,9 do N[(c-1)*9+n]=aJ..n end
end
for n=1,9 do N[36+n]="k"..n end
for a,af in ipairs({"enc","snz","gift","trd","stir"})do
for c,aK in ipairs({"r","y","g","b"})do N[45+(a-1)*4+c]=aK..af end
end
for k,w in ipairs({"star","star4","even","bounce","notso","rasp"})do N[65+k]=w end
local al={"share","level","lights","pass","snow","calm","show","rummage","bazaar","pairs","wrap","fresh","belt","swap","open","triple","whirl","look","purge","handdown"}G.DECKS={qc={hud="quad",files=O,back=54},tw={hud="tower",files=aj,back=13},sf={hud="fuse",files=ak,back=9},rg={hud="rungs",files=P,back=50},ru={hud="rumpus",files=N,back=71},rv={hud="rumpusev",files=al,back=20},}
local am={"0","1","2","3","4","5","6","7","8","9","Hop","Turn","+2"}G.QC_TONE={{178,30,58},{230,156,24},{18,128,104},{52,70,168}}G.SF_WORD={"Bob-omb","Snip","Peek","Dodge","Pass 2","Scramble","Swipe","Halt","Dud"}
function G.label(R,id)if id==nil then return""end
if R=="qc"then
if id==52 then return"Crown"elseif id==53 then return"Crown+4"end
return am[id%13+1]or"?"elseif R=="rg"then
if id==48 then return"Spark"elseif id==49 then return"Pause"end
return tostring(id%12+1)elseif R=="tw"then
return id==12 and"Mason"or tostring(id+1)elseif R=="ru"or R=="rv"then
local aw=OF.tgrumpus
if aw==nil then return"?"end
if R=="rv"then return aw.EV_WORDS[id+1]or"?"end
if aw.is_num(id)then return tostring(aw.num_of(id))end
if aw.is_shadow(id)then return"Shadow"end
if aw.act_of(id)~=nil then return aw.ACT_WORDS[aw.act_of(id)]or"?"end
return aw.WILD_WORDS[id]or"?"end
return G.SF_WORD[id+1]or"?"end
G.SF_HELP={"You took it? A Snip saves you - else you are out.","Hide a Bob-omb back in the pile.","See the next three cards of the pile.","End your turn without taking a card.","The next player plays two turns.","Shuffle the pile.","Take a random card from a player you pick.","Cancels another card within 3 s.","Two Duds together act as a Swipe."}G.QC_HELP={[10]="The next player sits out.",[11]="Play changes direction.",[12]="The next takes two cards and sits out."}G.RU_HELP={shadow="No colour: only on its number. Turns a Rumpus card.",[45]="Lay a second card at once - or take one.",[49]="A player of your pick sits his next turn out.",[53]="Give two cards of your pick to a player.",[57]="Take two random cards from a player, give him two.",[61]="Turns a Rumpus card at once.",[65]="Wild: name a colour or a number.",[66]="Wild: name a colour or a number - a player takes four.",[67]="Wild: a player with fewer cards takes until he has as many as you.",[68]="Aimed at you? Throw it back on a player of your pick.",[69]="A hand just emptied? It takes three, play goes on.",[70]="Only with exactly ten cards in hand - slips under the open card."}
function G.help(T,id)if id==nil then return nil end
if T=="sf"then return G.SF_HELP[id+1]end
if T=="rg"then
if id==48 then return"Wild: stands for any number or colour."elseif id==49 then return"Discard it: a player of your pick sits a turn out."end
return nil
end
if T=="rv"then return OF.tgrumpus~=nil and OF.tgrumpus.EV_HELP[id+1]or nil end
if T=="ru"then
if id>=36 and id<=44 then return G.RU_HELP.shadow end
if id>=45 and id<=64 then return G.RU_HELP[45+floor((id-45)/4)*4]end
return G.RU_HELP[id]end
if T=="qc"then
if id==52 then return"Wild: name a colour."elseif id==53 then return"Wild: name a colour, the next takes four."end
return G.QC_HELP[id%13]end
return nil
end
function G.geo(ab,id)
local d=G.DECKS[ab]
local file=id~=nil and d.files[id+1]or nil
if file==nil then return"of_ct_"..ab.."_back_geo"end
return"of_ct_"..ab.."_"..file.."_geo"end
function G.card(n,name,ay,aL,x,y,z,yaw,up,az)
local D=OF.ttdraw
local id=up~=false and G.id(aL)or nil
return D.put(n,name,G.geo(ay,id),x,y,z,TK.CARD_MODEL_K*D.CARD_SIZE,yaw,0,az or 0)end
function G.dealt(n,name,aA,aM,x,y,z,yaw,from,aB,up)
local D=OF.ttdraw
local px,py,pz,k=x,y,z,1
if from~=nil then px,py,pz,k=D.flight(n,name,x,y,z,from)end
local o=G.card(n,name,aA,aM,px,py,pz,yaw,up,0)if o~=nil then o.oFaceAngleRoll=floor((1-k)*0x8000)+(aB or 0)end
return o
end
function G.pile(n,name,ao,count,x,y,z,yaw,ap)
local D=OF.ttdraw
local aC=D.pool(n)
local put=function(nm,model,aN,py,aO,scale,aD)return aC:put(nm,model,aN,py,aO,scale,aD)end
return TK.put_pile_of_cards(put,name,count,x,y,z,yaw,D.model(G.geo(ao,nil)),D.model("of_tt_"..ao.."block_geo"),D.CARD_SIZE,ap)end
function G.faceup(n,name,aE,ae,x,y,z,yaw,most)
local count=#ae
local first=ax(1,count-(most or 3)+1)for k=first,count do
G.card(n,name..k,aE,ae[k],x,y+(k-first)*TK.CARD_STEP,z,(yaw+(k%5)*600)%0x10000,true,0)end
end
function G.hud_card(H2,U,aP,x,y,w,J,aq,aG)
local D=OF.ttdraw
local h=floor(w*180/128)y=y-(aq or 0)J=J or 255
local id=G.id(aP)if aG then J=floor(J*0.45)end
if(aq or 0)>0 then H2.rect(x-3,y-3,w+6,h+6,D.GOLD,J)end
local d=G.DECKS[U]if TK.draw_deck_cell(H2,d.hud,id~=nil and id or d.back,x,y,w,J)~=nil then return h end
local ad=D.CARD_INK
if U=="qc"and id~=nil and id<52 then ad=G.QC_TONE[floor(id/13)+1]end
if U=="ru"and id~=nil and OF.util.asks(OF.tgrumpus,"colour_of")and OF.tgrumpus.colour_of(id)~=nil then
ad=OF.tgrumpus.TONE[OF.tgrumpus.colour_of(id)]end
H2.rect(x,y,w,h,id==nil and D.BACK or ad,J)if id~=nil then H2.text(OF.lang.t(G.label(U,id)),x+4,y+3,"body","paper",J,"left")end
return h
end
function G.hud_cards(aH,aF,ag,cx,y,w,ah,ai,X,cursor,aa)
local D=OF.ttdraw
local count=#ag
if count==0 then return 0,0 end
ah=ah or 6
local step=w+ah
local total=count*step-ah
local x=floor(cx-total/2)
local h=0
for k=1,count do
local av=(X~=nil and X[k])and 14 or 0
h=G.hud_card(aH,aF,ag[k],x+(k-1)*step,y,w,ai,av,aa~=nil and aa[k])if cursor==k then aH.rect(x+(k-1)*step,y+h+8-av,w,6,D.GOLD,ai or 255)end
end
return total,h
end
function G.hand_width(count,sw)
local w=46
if count>10 then w=34 end
if count>16 then w=ax(18,floor((sw*0.9)/count)-4)end
return w
end
function G.ready()return true
end
