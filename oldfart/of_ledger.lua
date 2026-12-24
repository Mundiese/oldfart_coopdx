OF=OF or{}
OF.ledger=OF.ledger or{}
local ledger=OF.ledger
local al=0
local am=-1
local O=5
local az=7
local G=7
local ab={[COURSE_BOB]=true,[COURSE_WF]=true,[COURSE_JRB]=true,[COURSE_CCM]=true,[COURSE_SSL]=true,[COURSE_SL]=true,[COURSE_WDW]=true,[COURSE_TTM]=true,[COURSE_THI]=true,[COURSE_RR]=true,[COURSE_WMOTR]=true,}ledger.COURSES={{num=COURSE_BOB,stars=G},{num=COURSE_WF,stars=G},{num=COURSE_JRB,stars=G},{num=COURSE_CCM,stars=G},{num=COURSE_BBH,stars=G},{num=COURSE_HMC,stars=G},{num=COURSE_LLL,stars=G},{num=COURSE_SSL,stars=G},{num=COURSE_DDD,stars=G},{num=COURSE_SL,stars=G},{num=COURSE_WDW,stars=G},{num=COURSE_TTM,stars=G},{num=COURSE_THI,stars=G},{num=COURSE_TTC,stars=G},{num=COURSE_RR,stars=G},{num=COURSE_BITDW,stars=1,name="Bowser in the Dark World"},{num=COURSE_BITFS,stars=1,name="Bowser in the Fire Sea"},{num=COURSE_BITS,stars=1,name="Bowser in the Sky"},{num=COURSE_PSS,stars=2,name="The Princess's Secret Slide"},{num=COURSE_COTMC,stars=1,name="Cavern of the Metal Cap"},{num=COURSE_TOTWC,stars=1,name="Tower of the Wing Cap"},{num=COURSE_VCUTM,stars=1,name="Vanish Cap under the Moat"},{num=COURSE_WMOTR,stars=1,name="Wing Mario over the Rainbow"},{num=COURSE_SA,stars=1,name="The Secret Aquarium"},{num=COURSE_CAKE_END,stars=0,name="The End"},}
function ledger.file_index()
local aK=get_current_save_file_num()if aK==nil or aK<1 then return 0 end
return aK-1
end
function ledger.file_number()
local aL=get_current_save_file_num()if aL==nil or aL<1 then return 1 end
return aL
end
local function U(flags,ad)if ad==nil or ad<1 then return false end
return OF.util.has_flag(flags,2^(ad-1))end
function ledger.star_name(ah,ae)
local name=nil
if OF.util.asks(OF.roundbrief,"star_name")then
name=OF.roundbrief.star_name(ah,ae)if name==""then name=nil end
end
if name==nil and get_star_name~=nil then
local ok,value=pcall(get_star_name,ah,ae)if ok and type(value)=="string"and value~=""then name=value end
end
if name==nil then name=OF.lang.fill("Star @",ae)end
return name
end
function ledger.course_name(entry)if entry.name~=nil then return entry.name end
return OF.util.course_name(entry.num)end
function ledger.cannon(ai)if not ab[ai]then return nil end
if type(save_file_is_cannon_unlocked)~="function"then return nil end
local ok,value=pcall(save_file_is_cannon_unlocked,ledger.file_index(),ai)if not ok or value==nil then return nil end
return value~=0
end
function ledger.coins(aj)if type(course_is_main_course)~="function"then return nil end
local ok,main=pcall(course_is_main_course,aj)if not ok or OF.util.flag(main)==0 then return nil end
if type(save_file_get_course_coin_score)~="function"then return nil end
local got,value=pcall(save_file_get_course_coin_score,ledger.file_index(),aj-1)if not got or type(value)~="number"then return nil end
return value
end
function ledger.coin_target()if gLevelValues==nil then return 100 end
local need=gLevelValues.coinsRequiredForCoinStar
if type(need)~="number"or need<=0 then return 100 end
return need
end
local function X(aA)for _,candidate in ipairs(ledger.COURSES)do
if candidate.num==aA then return candidate end
end
return nil
end
function ledger.star_numbers(entry)
local out={}if entry==nil then return out end
local aF=nil
if entry.stars==G and OF.util.asks(OF.romhack,"star_mask")and OF.util.asks(OF.romhack,"vanilla")then
local level=OF.util.optional("get_level_num_from_course_num",nil,entry.num)if level~=nil and not OF.romhack.vanilla(level)then
aF=OF.romhack.star_mask(entry.num)end
end
for aw=1,entry.stars do
if aF==nil or math.floor(aF/(2^(aw-1)))%2==1 then
out[#out+1]=aw
end
end
return out
end
function ledger.course_progress(P)
local entry=X(P)if entry==nil then return nil end
local flags=save_file_get_star_flags(ledger.file_index(),P-1)
local got,missing,only=0,0,nil
local aM=ledger.star_numbers(entry)for _,ax in ipairs(aM)do
if U(flags,ax)then
got=got+1
else
missing=missing+1
only=ax
end
end
return{num=P,name=ledger.course_name(entry),total=#aM,got=got,cannon=ledger.cannon(P),missingStar=(missing==1)and only or nil,}end
function ledger.course(J)
local entry=X(J)if entry==nil then return nil end
local flags=save_file_get_star_flags(ledger.file_index(),J-1)
local stars={}
local missing={}
local got=0
local aN=ledger.star_numbers(entry)for _,ag in ipairs(aN)do
local have=U(flags,ag)
local name=ledger.star_name(J,ag)table.insert(stars,{num=ag,name=name,have=have})if have then
got=got+1
else
table.insert(missing,name)end
end
return{num=J,name=ledger.course_name(entry),total=#aN,got=got,stars=stars,missing=missing,cannon=ledger.cannon(J),coins=ledger.coins(J),}end
function ledger.castle()
local flags=save_file_get_star_flags(ledger.file_index(),am)
local needs={}
local R=gBehaviorValues
if R~=nil then
needs[1]=R.ToadStar1Requirement
needs[2]=R.ToadStar2Requirement
needs[3]=R.ToadStar3Requirement
needs[4]=R.MipsStar1Requirement
needs[5]=R.MipsStar2Requirement
end
local total=ledger.star_count()
local stars={}
local got=0
for aa=1,O do
local have=U(flags,aa)
local need=needs[aa]if type(need)~="number"then need=nil end
table.insert(stars,{num=aa,name=ledger.star_name(al,aa),have=have,needs=need,waiting=(not have)and need~=nil and total>=need,})if have then got=got+1 end
end
return{got=got,total=O,stars=stars}end
function ledger.star_count()return save_file_get_total_star_count(ledger.file_index(),COURSE_MIN-1,COURSE_MAX-1)end
function ledger.star_total()
local total=O
for _,entry in ipairs(ledger.COURSES)do total=total+#ledger.star_numbers(entry)end
return total
end
ledger.DOORS={{flag=SAVE_FLAG_UNLOCKED_WF_DOOR,needs=1,name="Whomp's Fortress door",course=COURSE_WF},{flag=SAVE_FLAG_UNLOCKED_PSS_DOOR,needs=1,name="Secret Slide door",course=COURSE_PSS},{flag=SAVE_FLAG_UNLOCKED_CCM_DOOR,needs=3,name="Cool, Cool Mountain door",course=COURSE_CCM},{flag=SAVE_FLAG_UNLOCKED_JRB_DOOR,needs=3,name="Jolly Roger Bay door",course=COURSE_JRB},{flag=SAVE_FLAG_UNLOCKED_BITDW_DOOR,needs=8,name="Dark World door",course=COURSE_BITDW},{flag=SAVE_FLAG_UNLOCKED_BITFS_DOOR,needs=30,name="Fire Sea door",course=COURSE_BITFS},{flag=SAVE_FLAG_UNLOCKED_50_STAR_DOOR,needs=50,name="50 star door"},}
function ledger.door_name(entry)if entry==nil then return""end
local aB=entry.course~=nil and OF.util.asks(OF.romhack,"course_name")and OF.romhack.course_name(entry.course)or nil
if aB~=nil then return OF.lang.fill("@ door",aB)end
return entry.name
end
ledger.STAIRS_STARS=70
ledger.KEYS={{key=SAVE_FLAG_HAVE_KEY_1,door=SAVE_FLAG_UNLOCKED_BASEMENT_DOOR,name="Basement key",doorName="basement door"},{key=SAVE_FLAG_HAVE_KEY_2,door=SAVE_FLAG_UNLOCKED_UPSTAIRS_DOOR,name="Upstairs key",doorName="upstairs door"},}ledger.CAPS={{flag=SAVE_FLAG_HAVE_WING_CAP,name="Wing Cap",where="Tower of the Wing Cap"},{flag=SAVE_FLAG_HAVE_METAL_CAP,name="Metal Cap",where="Cavern of the Metal Cap"},{flag=SAVE_FLAG_HAVE_VANISH_CAP,name="Vanish Cap",where="Vanish Cap under the Moat"},}
local function ak()return save_file_get_flags()end
function ledger.has_flag(aR)return OF.util.has_flag(ak(),aR)end
local function aq()return{{flag=SAVE_FLAG_CAP_ON_GROUND,where="lying on the ground where it fell"},{flag=SAVE_FLAG_CAP_ON_KLEPTO,where="Klepto has it, in Shifting Sand Land"},{flag=SAVE_FLAG_CAP_ON_UKIKI,where="Ukiki has it, in Tall, Tall Mountain"},{flag=SAVE_FLAG_CAP_ON_MR_BLIZZARD,where="Mr. Blizzard has it, in Snowman's Land"},}end
function ledger.cap_holder()
local flags=ak()for _,entry in ipairs(aq())do
if entry.flag~=nil and OF.util.has_flag(flags,entry.flag)then
return entry.where
end
end
return nil
end
function ledger.world()return{{name="The moat is drained",on=ledger.has_flag(SAVE_FLAG_MOAT_DRAINED),note="Both pillars in the basement's flooded room have been pounded."},{name="The Dire, Dire Docks painting has slid back",on=ledger.has_flag(SAVE_FLAG_DDD_MOVED_BACK),note="Slides once Board Bowser's Sub is taken, and stays back."},}end
function ledger.nearly()
local out={}
local total=ledger.star_count()for _,entry in ipairs(ledger.KEYS)do
if ledger.has_flag(entry.key)and not ledger.has_flag(entry.door)then
table.insert(out,OF.lang.fill("The @ is in hand and its door has never been opened.",entry.name))end
end
for _,entry in ipairs(ledger.COURSES)do
if entry.stars>1 then
local course=ledger.course_progress(entry.num)if course~=nil and course.missingStar~=nil then
table.insert(out,OF.lang.fill("@ is one short: @",course.name,ledger.star_name(entry.num,course.missingStar)))end
end
end
local target=ledger.coin_target()for _,entry in ipairs(ledger.COURSES)do
if entry.stars==G then
local flags=save_file_get_star_flags(ledger.file_index(),entry.num-1)
local coins=ledger.coins(entry.num)if coins~=nil and coins>=target and not U(flags,az)then
table.insert(out,OF.lang.fill("@ has had @ coins in one go and never taken the coin star.",ledger.course_name(entry),coins))end
end
end
for _,entry in ipairs(ledger.DOORS)do
if total>=entry.needs and not ledger.has_flag(entry.flag)then
table.insert(out,OF.lang.fill("The @ takes @ and has never been opened.",ledger.door_name(entry),entry.needs))end
end
local castle=ledger.castle()for _,star in ipairs(castle.stars)do
if star.waiting then
table.insert(out,OF.lang.fill("@ is waiting - it wanted @ stars.",star.name,star.needs))end
end
if total<ledger.STAIRS_STARS then
local short=ledger.STAIRS_STARS-total
if short<=10 then
table.insert(out,OF.lang.fill("The endless stairs want @ stars - @ to go.",ledger.STAIRS_STARS,short))end
end
return out
end
function ledger.mips()
local castle=ledger.castle()
local total=ledger.star_count()
local taken=0
local T=nil
for _,star in ipairs(castle.stars)do
if star.num==4 or star.num==5 then
if star.have then
taken=taken+1
elseif star.needs~=nil then
if total>=star.needs then return star.name end
if T==nil or star.needs<T then T=star.needs end
end
end
end
if T~=nil then
return nil,OF.lang.fill("MIPS turns up in the basement at @ stars.",T)end
if taken>0 then
return nil,OF.lang.t("MIPS is not down there - both his stars are taken.")end
return nil,OF.lang.t("MIPS is not down there.")end
local aS=20
ledger.entries=ledger.entries or{}
function ledger.count()return#ledger.entries
end
function ledger.latest()return ledger.entries[1]end
function ledger.forget()ledger.entries={}return true
end
function ledger.clock_text()
local now=OF.util.optional("get_date_and_time",nil)if now==nil then return nil end
local aO,minute=now.hour,now.minute
if type(aO)~="number"or type(minute)~="number"then return nil end
return string.format("%02.0f:%02.0f",math.floor(aO),math.floor(minute))end
function ledger.record(what,was,now,aQ)if type(what)~="string"or what==""then return nil end
local entry={what=what,was=was,now=now,cause=aQ,at=ledger.clock_text(),}table.insert(ledger.entries,1,entry)while#ledger.entries>aS do
table.remove(ledger.entries,#ledger.entries)end
return entry
end
ledger.view=nil
ledger.courseNum=nil
local function N(aT)ledger.view=aT
if OF.panel~=nil then
OF.panel.scroll=0
OF.panel.cursor=1
end
end
function ledger.open()N("main")return true
end
function ledger.close()ledger.view=nil
ledger.courseNum=nil
if OF.panel~=nil then
OF.panel.scroll=0
OF.panel.cursor=1
end
return true
end
function ledger.page_title()if ledger.view==nil then return nil end
if ledger.view=="course"then return"Save file: a course"end
if ledger.view=="locks"then return"Save file: doors and keys"end
if ledger.view=="record"then return"Save file: what was changed"end
return"Save file: what it has done"end
function ledger.open_course(aC)ledger.courseNum=aC
N("course")return true
end
local function aG(panel,star)
local r,g,b=200,200,200
if star.have then r,g,b=255,255,255 end
return panel.label_row(panel.tick(star.have,star.name),r,g,b)end
local function ay(panel)
local rows={}
local total=ledger.star_count()
local whole=ledger.star_total()table.insert(rows,panel.label_row(OF.lang.fill("Save file @ - @ stars.",ledger.file_number(),total.." of "..whole)))table.insert(rows,panel.label_row(OF.lang.t("Reading only. Nothing on these pages changes the file.")))
local aD=ledger.nearly()if#aD>0 then
table.insert(rows,panel.header_row(OF.lang.t("One press away")))for _,line in ipairs(aD)do
table.insert(rows,panel.label_row(line,255,215,0))end
end
table.insert(rows,panel.header_row(OF.lang.t("The fifteen courses")))for _,entry in ipairs(ledger.COURSES)do
if entry.stars==G then
local course=ledger.course_progress(entry.num)
local r,g,b=255,255,255
if course.got==0 then r,g,b=160,160,160 end
if course.got==course.total then r,g,b=160,255,160 end
local mark=""if course.cannon==false then mark="  "..OF.lang.t("(cannon shut)")end
local aU=entry.num
table.insert(rows,panel.with_help(panel.with_right(panel.row(course.name..mark,r,g,b,function()ledger.open_course(aU)end),course.got.."/"..course.total),
OF.lang.t("opens this course and names every star in it")))end
end
table.insert(rows,panel.header_row(OF.lang.t("The other places")))for _,entry in ipairs(ledger.COURSES)do
if entry.stars>0 and entry.stars~=G then
local course=ledger.course_progress(entry.num)
local r,g,b=200,200,200
if course.got==course.total then r,g,b=160,255,160 end
if course.total==1 then
table.insert(rows,panel.label_row(panel.tick(course.got==1,course.name),r,g,b))else
local aV=entry.num
table.insert(rows,panel.with_help(panel.with_right(panel.row(course.name,r,g,b,function()ledger.open_course(aV)end),course.got.."/"..course.total),
OF.lang.t("opens this place and names every star in it")))end
end
end
table.insert(rows,panel.header_row(OF.lang.t("The castle's own five")))
local castle=ledger.castle()for _,star in ipairs(castle.stars)do
local text=panel.tick(star.have,star.name)
local aI=nil
if star.needs~=nil then
aI=OF.lang.fill("@ stars",star.needs)end
local r,g,b=200,200,200
if star.have then r,g,b=255,255,255 end
if star.waiting then r,g,b=255,215,0 end
table.insert(rows,panel.with_right(panel.label_row(text,r,g,b),aI))end
local aP,why=ledger.mips()if aP~=nil then
table.insert(rows,panel.label_row(OF.lang.fill("MIPS is loose in the basement, carrying @.",aP),255,215,0))else
table.insert(rows,panel.label_row(why))end
table.insert(rows,panel.with_help(panel.row(OF.lang.t("Keys, caps and doors..."),255,255,255,function()N("locks")end),
OF.lang.t("what the file has unlocked, and what is still shut")))
local changes=ledger.count()
local aJ=nil
if changes>0 then aJ=OF.lang.fill("@ so far",changes)end
table.insert(rows,panel.with_help(panel.with_right(panel.row(OF.lang.t("What has been changed, and what it was..."),255,255,255,function()N("record")end),aJ),"every edit this session, newest first, with what the file held before it"))table.insert(rows,panel.row(OF.lang.t("< Back to the save editor"),180,180,180,function()ledger.close()end))table.insert(rows,panel.back_row("fun"))return rows
end
local function ao(panel)
local rows={}
local course=ledger.course(ledger.courseNum)if course==nil then
table.insert(rows,panel.label_row(OF.lang.t("That course is not in this file.")))table.insert(rows,panel.row(OF.lang.t("< Back"),180,180,180,
function()N("main")end))return rows
end
table.insert(rows,panel.label_row(OF.lang.fill("@ - @ stars.",course.name,course.got.." of "..course.total)))for _,star in ipairs(course.stars)do
table.insert(rows,aG(panel,star))end
if course.cannon~=nil then
table.insert(rows,panel.with_help(panel.label_row(panel.tick(course.cannon,OF.lang.t("Cannon open")),course.cannon and 255 or 200,course.cannon and 255 or 200,course.cannon and 255 or 200),"a Bob-omb Buddy opens it, and the file remembers it for ever"))end
if course.coins~=nil then
local target=ledger.coin_target()table.insert(rows,panel.with_right(panel.label_row(
OF.lang.t("Best coins in one visit")),course.coins.."/"..target))end
if#course.missing>0 then
table.insert(rows,panel.header_row(OF.lang.t("Still out there")))for _,name in ipairs(course.missing)do
table.insert(rows,panel.label_row(name,255,215,0))end
end
table.insert(rows,panel.row(OF.lang.t("< Every course"),180,180,180,
function()N("main")end))table.insert(rows,panel.back_row("fun"))return rows
end
local function av(panel)
local rows={}
local total=ledger.star_count()table.insert(rows,panel.header_row(OF.lang.t("The two keys")))for _,entry in ipairs(ledger.KEYS)do
local through=ledger.has_flag(entry.door)
local aH=ledger.has_flag(entry.key)
local level,r,g,b=nil,200,200,200
if through then
level=OF.lang.fill("spent, @ open",entry.doorName)r,g,b=160,255,160
elseif aH then
level=OF.lang.t("in hand")r,g,b=255,215,0
end
table.insert(rows,panel.with_help(panel.level_right(panel.label_row(panel.tick(through or aH,entry.name),r,g,b),through or aH,level),"one of the two keys the castle locks a floor behind"))end
table.insert(rows,panel.header_row(OF.lang.t("The star doors")))for _,entry in ipairs(ledger.DOORS)do
local open=ledger.has_flag(entry.flag)
local r,g,b=200,200,200
if open then r,g,b=255,255,255 end
if not open and total>=entry.needs then r,g,b=255,215,0 end
table.insert(rows,panel.with_right(panel.label_row(panel.tick(open,ledger.door_name(entry)),r,g,b),
OF.lang.fill("@ stars",entry.needs)))end
table.insert(rows,panel.with_help(panel.with_right(panel.label_row(
OF.lang.t("The endless stairs"),total>=ledger.STAIRS_STARS and 255 or 200,total>=ledger.STAIRS_STARS and 255 or 200,total>=ledger.STAIRS_STARS and 255 or 200),
OF.lang.fill("@ stars",ledger.STAIRS_STARS)),"no tick box: the stairs keep no flag, so the count is asked every time"))table.insert(rows,panel.header_row(OF.lang.t("The three caps")))for _,entry in ipairs(ledger.CAPS)do
local on=ledger.has_flag(entry.flag)table.insert(rows,panel.with_right(panel.label_row(panel.tick(on,entry.name),on and 255 or 200,on and 255 or 200,on and 255 or 200),entry.where))end
local aE=ledger.cap_holder()if aE~=nil then
table.insert(rows,panel.with_help(panel.label_row(
OF.lang.fill("The cap is off: @",aE),255,215,0),"the game keeps this one to itself - the editor cannot write it"))end
table.insert(rows,panel.header_row(OF.lang.t("The castle itself")))for _,entry in ipairs(ledger.world())do
table.insert(rows,panel.with_help(panel.label_row(panel.tick(entry.on,entry.name),entry.on and 255 or 200,entry.on and 255 or 200,entry.on and 255 or 200),entry.note))end
table.insert(rows,panel.row(OF.lang.t("< Everything this file has done"),180,180,180,function()N("main")end))table.insert(rows,panel.back_row("fun"))return rows
end
local function ap(panel)
local rows={}table.insert(rows,panel.label_row(OF.lang.t("What has been done to this file since the lobby started.")))table.insert(rows,panel.label_row(OF.lang.t("Kept in memory, so it goes when the lobby does. The file's own history is not written down anywhere.")))if#ledger.entries==0 then
table.insert(rows,panel.label_row(OF.lang.t("Nothing has changed it this session."),160,255,160))end
for _,entry in ipairs(ledger.entries)do
local text=entry.what
if entry.cause~=nil then
text=OF.lang.fill("@ - @",text,entry.cause)end
local help=nil
if entry.was~=nil and entry.now~=nil then
help=OF.lang.fill("@ before this, @ after",entry.was,entry.now)elseif entry.was~=nil then
help=OF.lang.fill("it was @ before this",entry.was)end
table.insert(rows,panel.with_help(panel.with_right(panel.label_row(text,255,255,255),entry.at),help))end
table.insert(rows,panel.row(OF.lang.t("< Everything this file has done"),180,180,180,function()N("main")end))table.insert(rows,panel.back_row("fun"))return rows
end
function ledger.build_rows(panel)if ledger.view==nil then return nil end
if panel==nil then return nil end
if ledger.view=="course"then return ao(panel)end
if ledger.view=="locks"then return av(panel)end
if ledger.view=="record"then return ap(panel)end
return ay(panel)end
function ledger.build_entry_row(panel)return panel.with_help(panel.row(
OF.lang.t("Read the save - every star by name, and what changed..."),255,255,255,function()ledger.open()end),"reads the file and writes nothing - everything else on this page writes")end
