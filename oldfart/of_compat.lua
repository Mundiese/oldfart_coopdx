OF=OF or{}
OF.compat=OF.compat or{}
local G=OF.compat
function G.version()
local text=type(SM64COOPDX_VERSION)=="string"and SM64COOPDX_VERSION or""
local N,O,P=string.match(text,"(%d+)%.(%d+)%.?(%d*)")return tonumber(N)or 0,tonumber(O)or 0,tonumber(P)or 0
end
function G.at_least(J,R)
local a,b=G.version()if a~=J then return a>J end
return b>=R
end
local base=nil
function G.array_base()if base~=nil then return base end
local renamed=type(level_parse_script)=="function"or type(level_create_warp_node)=="function"if renamed or G.at_least(1,6)then base=0 else base=1 end
return base
end
function G.forget()base=nil end
function G.c_index(i)return i-1+G.array_base()end
function G.c_at(list,i)if list==nil then return nil end
return list[G.c_index(i)]end
function G.part_index(part)return(tonumber(part)or 0)+G.array_base()end
function G.level_parse()if type(level_parse_script)=="function"then return level_parse_script end
if type(level_script_parse)=="function"then return level_script_parse end
return nil
end
function G.create_warp_node()if type(level_create_warp_node)=="function"then return level_create_warp_node end
if type(area_create_warp_node)=="function"then return area_create_warp_node end
return nil
end
