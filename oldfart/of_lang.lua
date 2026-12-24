OF=OF or{}
OF.lang=OF.lang or{}
local G=OF.lang
function G.game_language()if smlua_text_utils_get_language==nil then return"English"end
local ok,name=pcall(smlua_text_utils_get_language)if not ok or type(name)~="string"or name==""then return"English"end
return name
end
G.MENU_LANGUAGE="English"
function G.current()return G.MENU_LANGUAGE
end
function G.set_language(name)if type(name)~="string"or name==""then return false end
if name==G.MENU_LANGUAGE then return true end
G.MENU_LANGUAGE=name
local E=OF.edgeend
if E~=nil and type(E.forget_words)=="function"then E.forget_words()end
return true
end
G.STRINGS={}
function G.get(N)if type(N)~="string"then return N end
local U=G.STRINGS[G.current()]if U==nil then return N end
local translated=U[N]if type(translated)~="string"or translated==""then return N end
return translated
end
function G.t(ad)return G.get(ad)end
local function ai(value)if type(value)=="number"and value==math.floor(value)then
return string.format("%.0f",value)end
return tostring(value)end
local R="\\".."#FFFFFFFF".."\\"G.CLOSE=R
local T="\\".."#%x*".."\\"
local function closed(value)
local ab,at=nil,1
while true do
local from,to=string.find(value,T,at)if from==nil then break end
ab=string.sub(value,from,to)at=to+1
end
if ab==nil or string.upper(ab)==R then return value end
return value..R
end
function G.fill(ae,first,X)
local text=G.get(ae)
local J={}if first~=nil then J[#J+1]=first end
if X~=nil then J[#J+1]=X end
if#J==0 then return text end
local at=0
local ag=string.gsub(text,"@",function()at=at+1
if at>#J then return"@"end
return closed(ai(G.get(J[at])))end,#J)return ag
end
function G.holes(O)if type(O)~="string"then return 0 end
local n=0
for _ in string.gmatch(O,"@")do n=n+1 end
return n
end
function G.count(name)
local aa=G.STRINGS[name or"German"]if aa==nil then return 0 end
local n=0
for _ in pairs(aa)do n=n+1 end
return n
end
function G.plural(n,one,ah)
local value=tonumber(n)or 0
local P=(value==1 or ah==nil)and one or ah
if type(P)~="string"then return""end
return G.fill(P,tostring(n))end
