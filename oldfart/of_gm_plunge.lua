OF=OF or{}
local PL={}
OF.gm_plunge=PL
local K={
ROLE="plunging",ROLE_HOME="home",
R=30,BODY_LO=20,BODY_HI=90,
RIM_REACH=150,
FALL=36,FLARE=20,TUCK=56,GRAV=2.4,BRAKE=3.0,
DRIFT=26,ACC=2.4,DRAG=1.8,DEAD=0.15,
FADE_OUT=8,HOLD=14,CLEAR_HOLD=45,ARRIVE_FADE=10,
TOP_START=260,
WARN=0.5,
CAM_UP=640,CAM_BACK=240,CAM_DOWN=1500,CAM_AHEAD=420,CAM_MARGIN=110,CAM_EASE=0.35,
DECK_BACK=420,DECK_UP=700,DECK_DOWN=450,
DECK_AHEAD=300,
GUST_ROW=400,GUST_LANE=440,GUST_SCALE=4.5,
SHOW_ABOVE=300,SHOW_BELOW=4200,
HIDE_OVER=100,
POOL_SLACK=12,
WATCH_AFTER=75,
LAST_CALL={short=60,long=120,all=0},
YAW=0,
}
PL.K=K
PL.SETS={}
PL.DEFAULT_SET="plungewells"
PL.SETS.plungewells={}
PL.SETS.plungewells.WELL={top=16000,depth=12000,half=900,wall=200,room=1500,roomUp=1600,gap=6000,rim=40,pool=500}
PL.SETS.plungewells.WELLS={
{n=1,name="Brick Well",wall="brredworn",band="brreddark",deck="flagstone",plate="castleworn",edge="glowamber",lamp="lanternwarm",basin="poolblue",glow="amber",px=0,pz=0,ph=340},
{n=2,name="Gear Chimney",wall="copperpatina",band="brasspipes",deck="diamondplate",plate="rfcopper",edge="glowamber",lamp="lanternwarm",basin="poolblue",glow="amber",px=470,pz=470,ph=300},
{n=3,name="Gale Vault",wall="steelplate",band="steelvent",deck="steelgrate",plate="rivetedplate",edge="glowblue",lamp="lanterncool",basin="poolblue",glow="cyan",px=-480,pz=0,ph=280},
{n=4,name="Shutter Mill",wall="steeldark",band="hazardstripes",deck="diamondplate",plate="rustplate",edge="glowamber",lamp="lanternwarm",basin="poolblue",glow="amber",px=0,pz=-460,ph=290},
{n=5,name="Laser Core",wall="obsidian",band="marbleblack",deck="obsidianbrick",plate="obsidian",edge="glowpink",lamp="lanterncool",basin="poolwhite",glow="pink",px=0,pz=0,ph=250},
}
PL.SETS.plungewells.PIECES={
{s=1,kind="gate",d=2000,t=140,x0=-450,x1=450,z0=-450,z1=450},
{s=1,kind="bar",d=3600,t=120,r=820,arms=2,w=140,spin=30,phase=0,look="beamoak",hub="rfcopper"},
{s=1,kind="gate",d=5200,t=140,x0=-780,x1=-180,z0=-300,z1=300},
{s=1,kind="gate",d=6800,t=140,x0=180,x1=780,z0=-300,z1=300},
{s=1,kind="bar",d=8400,t=120,r=820,arms=2,w=140,spin=-36,phase=90,look="beamoak",hub="rfcopper"},
{s=1,kind="gate",d=10000,t=900,x0=-460,x1=460,z0=-460,z1=460},
{s=2,kind="bar",d=1800,t=120,r=840,arms=2,w=150,spin=40,phase=0,look="goldplate",hub="copperplate"},
{s=2,kind="bar",d=3200,t=120,r=820,arms=4,w=150,spin=-35,phase=20,look="goldplate",hub="copperplate"},
{s=2,kind="bar",d=4600,t=120,r=840,arms=2,w=150,spin=60,phase=0,look="copperplate",hub="goldplate"},
{s=2,kind="bar",d=5000,t=120,r=840,arms=2,w=150,spin=-60,phase=0,look="copperplate",hub="goldplate"},
{s=2,kind="gate",d=6400,t=140,x0=-650,x1=50,z0=-650,z1=50},
{s=2,kind="bar",d=7600,t=120,r=820,arms=3,w=160,spin=55,phase=0,look="goldplate",hub="copperplate"},
{s=2,kind="bar",d=8800,t=120,r=840,arms=4,w=150,spin=-70,phase=45,look="copperplate",hub="goldplate"},
{s=2,kind="bar",d=10000,t=120,r=840,arms=2,w=160,spin=90,phase=0,look="goldplate",hub="copperplate"},
{s=2,kind="gate",d=10800,t=700,x0=150,x1=790,z0=150,z1=790},
{s=3,kind="fan",d=1400,t=1800,dir="+x",speed=13,pulse=0,duty=1},
{s=3,kind="gate",d=3400,t=140,x0=-800,x1=-240,z0=-280,z1=280},
{s=3,kind="fan",d=4000,t=1800,dir="-z",speed=14,pulse=0,duty=1},
{s=3,kind="bar",d=4800,t=120,r=820,arms=2,w=140,spin=35,phase=0,look="steelplate",hub="glowblue"},
{s=3,kind="gate",d=6200,t=140,x0=-280,x1=280,z0=240,z1=800},
{s=3,kind="fan",d=6800,t=2600,dir="-x",speed=17,pulse=3.2,duty=0.5},
{s=3,kind="gate",d=7800,t=140,x0=260,x1=800,z0=-300,z1=300},
{s=3,kind="gate",d=9000,t=140,x0=-300,x1=300,z0=-300,z1=300},
{s=3,kind="fan",d=9400,t=1200,dir="+z",speed=15,pulse=0,duty=1},
{s=3,kind="gate",d=10600,t=800,x0=-760,x1=-200,z0=-280,z1=280},
{s=4,kind="shutter",d=1800,t=120,axis="x",c=0,gmin=180,gmax=1000,per=3.0,ph=0,look="rustplate"},
{s=4,kind="gate",d=3000,t=600,x0=-860,x1=-260,z0=-860,z1=860},
{s=4,kind="gate",d=4600,t=600,x0=-100,x1=500,z0=-860,z1=860},
{s=4,kind="shutter",d=6000,t=120,axis="z",c=200,gmin=180,gmax=900,per=2.6,ph=0.25,look="rustplate"},
{s=4,kind="slider",d=7200,t=140,axis="x",a=-450,b=450,hw=260,hd=260,oc=0,per=4.0,ph=0,look="steeldark"},
{s=4,kind="shutter",d=8400,t=120,axis="x",c=-200,gmin=200,gmax=900,per=2.2,ph=0.5,look="rustplate"},
{s=4,kind="shutter",d=8900,t=120,axis="z",c=0,gmin=200,gmax=900,per=2.2,ph=0,look="rustplate"},
{s=4,kind="gate",d=10000,t=900,x0=-350,x1=350,z0=-760,z1=-160},
{s=5,kind="sweep",d=1800,t=40,axis="z",a=-700,b=700,per=4.0,ph=0,w=40,look="laser"},
{s=5,kind="sweep",d=3000,t=40,axis="x",a=-700,b=700,per=3.4,ph=0.3,w=40,look="laser"},
{s=5,kind="sweep",d=3000,t=40,axis="z",a=700,b=-700,per=4.4,ph=0,w=40,look="laser"},
{s=5,kind="grid",d=4400,t=40,step=360,per=3.0,w=40},
{s=5,kind="bar",d=5800,t=40,r=850,arms=4,w=60,spin=70,phase=0,look="laser",hub="obsidian"},
{s=5,kind="gate",d=7000,t=140,x0=40,x1=560,z0=-560,z1=-40},
{s=5,kind="bar",d=8200,t=40,r=850,arms=2,w=60,spin=95,phase=0,look="laser",hub="obsidian"},
{s=5,kind="bar",d=8600,t=40,r=850,arms=2,w=60,spin=-95,phase=90,look="laser",hub="obsidian"},
{s=5,kind="curtain",d=10000,t=30,a=-450,b=450,gw=520,per=8.0,ph=0},
{s=5,kind="gate",d=10700,t=750,x0=-300,x1=300,z0=-300,z1=300},
}
PL.SETS.rimefall={}
PL.SETS.rimefall.WELL={top=15000,depth=10000,half=1100,wall=200,room=1800,roomUp=1400,ring=5600,rim=40,pool=500}
PL.SETS.rimefall.WELLS={
{n=1,name="Frost Gate",wall="icebrick",band="snowbrick",deck="snowpacked",plate="icepacked",edge="glowblue",lamp="lanterncool",basin="poolblue",glow="cyan",px=0,pz=0,ph=330},
{n=2,name="Icicle Comb",wall="frostedrock",band="crystalblue",deck="icepacked",plate="icebrick",edge="glowblue",lamp="lanterncool",basin="poolblue",glow="cyan",px=-550,pz=650,ph=300},
{n=3,name="Floe Drift",wall="snowbrick",band="icepacked",deck="snowfresh",plate="frostedrock",edge="glowgreen",lamp="lanterncool",basin="poolblue",glow="green",px=0,pz=650,ph=300},
{n=4,name="Glacier Teeth",wall="flagslate",band="crystalblue",deck="snowpacked",plate="icebrick",edge="glowblue",lamp="lanterncool",basin="poolblue",glow="cyan",px=550,pz=-50,ph=290},
{n=5,name="Aurora Crown",wall="crystalamethyst",band="starpanel",deck="marblewhitecalm",plate="runestone",edge="glowpink",lamp="lanterncool",basin="poolwhite",glow="pink",px=0,pz=0,ph=250},
}
PL.SETS.rimefall.PIECES={
{s=1,kind="gate",d=1800,t=120,x0=-1000,x1=-100,z0=-600,z1=600},
{s=1,kind="gate",d=3200,t=120,x0=100,x1=1000,z0=-600,z1=600},
{s=1,kind="gate",d=4600,t=120,x0=-600,x1=600,z0=100,z1=1000},
{s=1,kind="bar",d=6000,t=120,r=1020,arms=2,w=150,spin=25,phase=0,look="crystalblue",hub="icebrick"},
{s=1,kind="gate",d=7400,t=120,x0=-600,x1=600,z0=-1000,z1=-100},
{s=1,kind="gate",d=8600,t=800,x0=-450,x1=450,z0=-450,z1=450},
{s=2,kind="bar",d=1600,t=120,r=1040,arms=3,w=160,spin=30,phase=0,look="crystalblue",hub="icebrick"},
{s=2,kind="gate",d=2800,t=120,x0=-1000,x1=0,z0=-1000,z1=0},
{s=2,kind="bar",d=3800,t=120,r=1040,arms=2,w=160,spin=-40,phase=45,look="crystalblue",hub="icebrick"},
{s=2,kind="gate",d=5000,t=120,x0=0,x1=1000,z0=0,z1=1000},
{s=2,kind="bar",d=6200,t=120,r=1040,arms=3,w=160,spin=45,phase=0,look="crystalblue",hub="icebrick"},
{s=2,kind="bar",d=6600,t=120,r=1040,arms=3,w=160,spin=-45,phase=60,look="icepacked",hub="icebrick"},
{s=2,kind="gate",d=7800,t=120,x0=-1000,x1=0,z0=0,z1=1000},
{s=2,kind="gate",d=8800,t=600,x0=-900,x1=-200,z0=300,z1=1000},
{s=3,kind="fan",d=1400,t=2000,dir="+x",speed=10,pulse=0,duty=1},
{s=3,kind="slider",d=2200,t=140,axis="x",a=-500,b=500,hw=320,hd=320,oc=0,per=5.0,ph=0,look="icepacked"},
{s=3,kind="slider",d=3600,t=140,axis="z",a=500,b=-500,hw=320,hd=320,oc=0,per=4.4,ph=0.25,look="icepacked"},
{s=3,kind="fan",d=4400,t=1800,dir="-z",speed=12,pulse=3.0,duty=0.6},
{s=3,kind="gate",d=5000,t=140,x0=-1000,x1=-300,z0=-350,z1=350},
{s=3,kind="slider",d=6400,t=140,axis="x",a=-500,b=500,hw=300,hd=300,oc=-400,per=3.6,ph=0,look="icepacked"},
{s=3,kind="fan",d=7200,t=1200,dir="+z",speed=12,pulse=0,duty=1},
{s=3,kind="gate",d=8600,t=700,x0=-350,x1=350,z0=300,z1=1000},
{s=4,kind="shutter",d=1800,t=120,axis="x",c=0,gmin=240,gmax=1200,per=3.0,ph=0,look="icebrick"},
{s=4,kind="gate",d=3000,t=500,x0=-1050,x1=-350,z0=-1050,z1=1050},
{s=4,kind="shutter",d=4200,t=120,axis="z",c=-300,gmin=240,gmax=1000,per=2.6,ph=0.3,look="icebrick"},
{s=4,kind="gate",d=5200,t=500,x0=350,x1=1050,z0=-1050,z1=1050},
{s=4,kind="shutter",d=6400,t=120,axis="x",c=500,gmin=260,gmax=900,per=2.2,ph=0,look="icebrick"},
{s=4,kind="shutter",d=6900,t=120,axis="z",c=0,gmin=260,gmax=900,per=2.2,ph=0.5,look="icebrick"},
{s=4,kind="gate",d=8400,t=900,x0=200,x1=900,z0=-400,z1=300},
{s=5,kind="fan",d=1400,t=3000,dir="-x",speed=9,pulse=0,duty=1},
{s=5,kind="bar",d=2000,t=40,r=1050,arms=3,w=60,spin=50,phase=0,look="laser",hub="runestone"},
{s=5,kind="slider",d=3200,t=140,axis="z",a=-450,b=450,hw=300,hd=300,oc=300,per=4.0,ph=0,look="crystalblue"},
{s=5,kind="bar",d=4400,t=40,r=1050,arms=2,w=60,spin=-70,phase=30,look="laser",hub="runestone"},
{s=5,kind="curtain",d=5600,t=30,a=-500,b=500,gw=560,per=7.0,ph=0},
{s=5,kind="slider",d=6800,t=140,axis="x",a=450,b=-450,hw=280,hd=280,oc=-300,per=3.4,ph=0.5,look="crystalblue"},
{s=5,kind="bar",d=7800,t=40,r=1050,arms=4,w=60,spin=60,phase=0,look="laser",hub="runestone"},
{s=5,kind="gate",d=8800,t=700,x0=-300,x1=300,z0=-300,z1=300},
}
PL.SETS.cinderbore={}
PL.SETS.cinderbore.WELL={top=17000,depth=14000,half=760,wall=220,room=1400,roomUp=1600,gap=3800,row=2000,rim=40,pool=500}
PL.SETS.cinderbore.WELLS={
{n=1,name="Ash Chute",wall="basaltrough",band="basaltcolumns",deck="basalttop",plate="basaltbrick",edge="glowamber",lamp="lanternwarm",basin="poolblue",glow="amber",px=0,pz=0,ph=300},
{n=2,name="Piston Bore",wall="brickscorched",band="steelcorrugated",deck="steelgrate",plate="steelcorrugated",edge="glowamber",lamp="lanternwarm",basin="poolblue",glow="amber",px=350,pz=350,ph=260},
{n=3,name="Vent Gauntlet",wall="sandstonered",band="steelvent",deck="flagcracked",plate="rfclaydark",edge="glowamber",lamp="lanternwarm",basin="poolblue",glow="amber",px=0,pz=0,ph=260},
{n=4,name="Magma Comb",wall="obsidianbrick",band="magmacrust",deck="basalttop",plate="obsidian",edge="glowamber",lamp="lanternwarm",basin="poolblue",glow="amber",px=0,pz=0,ph=280},
{n=5,name="Core Breach",wall="magmacrust",band="basaltcolumns",deck="obsidianbrick",plate="basaltbrick",edge="glowpink",lamp="lanterncool",basin="poolwhite",glow="pink",px=-200,pz=200,ph=220},
}
PL.SETS.cinderbore.PIECES={
{s=1,kind="gate",d=2500,t=900,x0=-700,x1=-100,z0=-350,z1=350},
{s=1,kind="bar",d=5000,t=120,r=700,arms=2,w=140,spin=30,phase=0,look="basaltbrick",hub="magmacrust"},
{s=1,kind="gate",d=7500,t=900,x0=100,x1=700,z0=-350,z1=350},
{s=1,kind="bar",d=10000,t=120,r=700,arms=2,w=140,spin=-36,phase=90,look="basaltbrick",hub="magmacrust"},
{s=1,kind="gate",d=12000,t=1000,x0=-350,x1=350,z0=-350,z1=350},
{s=2,kind="slider",d=2400,t=200,axis="x",a=-350,b=350,hw=260,hd=300,oc=0,per=3.6,ph=0,look="steeldark"},
{s=2,kind="slider",d=2900,t=200,axis="z",a=350,b=-350,hw=300,hd=260,oc=0,per=3.6,ph=0,look="steeldark"},
{s=2,kind="gate",d=6000,t=140,x0=-700,x1=0,z0=-700,z1=0},
{s=2,kind="slider",d=8800,t=200,axis="x",a=-350,b=350,hw=280,hd=300,oc=250,per=3.6,ph=0,look="steeldark"},
{s=2,kind="slider",d=9500,t=200,axis="z",a=-350,b=350,hw=300,hd=280,oc=250,per=3.6,ph=0.25,look="steeldark"},
{s=2,kind="gate",d=12200,t=800,x0=0,x1=700,z0=0,z1=700},
{s=3,kind="fan",d=1400,t=2400,dir="+x",speed=12,pulse=2.4,duty=0.5},
{s=3,kind="gate",d=3000,t=140,x0=-700,x1=-150,z0=-300,z1=300},
{s=3,kind="fan",d=4000,t=2400,dir="-x",speed=12,pulse=2.4,duty=0.5},
{s=3,kind="gate",d=5600,t=140,x0=150,x1=700,z0=-300,z1=300},
{s=3,kind="fan",d=7000,t=3000,dir="+z",speed=14,pulse=3.0,duty=0.6},
{s=3,kind="gate",d=8600,t=140,x0=-300,x1=300,z0=-700,z1=-150},
{s=3,kind="fan",d=9400,t=1800,dir="-z",speed=10,pulse=0,duty=1},
{s=3,kind="gate",d=12000,t=800,x0=-300,x1=300,z0=-300,z1=300},
{s=4,kind="bar",d=2400,t=120,r=700,arms=2,w=150,spin=45,phase=0,look="magmacrust",hub="basaltbrick"},
{s=4,kind="bar",d=2800,t=120,r=700,arms=2,w=150,spin=-45,phase=90,look="magmacrust",hub="basaltbrick"},
{s=4,kind="gate",d=5200,t=140,x0=-700,x1=700,z0=-700,z1=-100},
{s=4,kind="bar",d=7000,t=120,r=700,arms=3,w=150,spin=55,phase=0,look="magmacrust",hub="basaltbrick"},
{s=4,kind="bar",d=7400,t=120,r=700,arms=3,w=150,spin=-55,phase=60,look="magmacrust",hub="basaltbrick"},
{s=4,kind="bar",d=7800,t=120,r=700,arms=2,w=150,spin=70,phase=0,look="magmacrust",hub="basaltbrick"},
{s=4,kind="gate",d=10000,t=140,x0=100,x1=700,z0=-700,z1=700},
{s=4,kind="bar",d=11200,t=120,r=700,arms=4,w=150,spin=-40,phase=0,look="magmacrust",hub="basaltbrick"},
{s=4,kind="gate",d=12400,t=800,x0=-400,x1=400,z0=-400,z1=400},
{s=5,kind="shutter",d=2200,t=120,axis="x",c=0,gmin=200,gmax=900,per=2.4,ph=0,look="magmacrust"},
{s=5,kind="bar",d=2700,t=40,r=720,arms=2,w=60,spin=70,phase=0,look="laser",hub="obsidian"},
{s=5,kind="shutter",d=3200,t=120,axis="z",c=0,gmin=200,gmax=900,per=2.4,ph=0.5,look="magmacrust"},
{s=5,kind="fan",d=5600,t=1600,dir="-x",speed=14,pulse=2.0,duty=0.5},
{s=5,kind="slider",d=6400,t=140,axis="z",a=-350,b=350,hw=260,hd=260,oc=250,per=3.0,ph=0,look="basaltbrick"},
{s=5,kind="bar",d=6900,t=40,r=720,arms=3,w=60,spin=-80,phase=0,look="laser",hub="obsidian"},
{s=5,kind="shutter",d=9600,t=120,axis="x",c=-250,gmin=220,gmax=800,per=2.0,ph=0,look="magmacrust"},
{s=5,kind="shutter",d=10000,t=120,axis="z",c=250,gmin=220,gmax=800,per=2.0,ph=0.5,look="magmacrust"},
{s=5,kind="bar",d=10500,t=40,r=720,arms=4,w=60,spin=50,phase=0,look="laser",hub="obsidian"},
{s=5,kind="gate",d=12200,t=900,x0=-450,x1=50,z0=-50,z1=450},
}
PL.CLIP="of_pl_skydive"
local function J(v,a,b)if v<a then return a elseif v>b then return b end return v end
local function ak(v,target,up,down)
if v<target then return math.min(target,v+up)end
return math.max(target,v-(down or up))
end
local function T()return OF.util.optional("get_global_timer",0)or 0 end
for _,bR in pairs(PL.SETS)do
local lists={}
for i,p in ipairs(bR.PIECES)do
p.id=i
lists[p.s]=lists[p.s]or{}
table.insert(lists[p.s],p)
end
bR.byShaft=lists
end
local aB={}
function PL.parts(n)return aB[n]or{}end
local function X(t,per,ph)
if per==nil or per<=0 then return 0 end
return 0.5-0.5*math.cos(2*math.pi*(t/per+(ph or 0)))
end
PL.swing=X
function PL.blink(t,on,off,ph)
local per=on+off
local u=(t+(ph or 0))%per
if u<on then return"on"end
if u>=per-K.WARN then return"warn"end
return"off"
end
function PL.gust(p,t)
if(p.pulse or 0)<=0 then return"on"end
return PL.blink(t,p.pulse*p.duty,p.pulse*(1-p.duty),0)
end
function PL.grid_set(p,t)
local half=p.per/2
local u=t%p.per
local b8=u<half and"x"or"z"
local into=u%half
return b8,into>=half-K.WARN
end
function PL.curtain_gap(p,t)return p.a+(p.b-p.a)*X(t,p.per,p.ph)end
function PL.gap(p,t)return p.gmin+(p.gmax-p.gmin)*X(t,p.per,p.ph)end
function PL.blades(p,t)
local out={}
local base=math.rad((p.phase or 0)+(p.spin or 0)*t)
for k=0,(p.arms or 2)-1 do out[#out+1]=base+k*2*math.pi/(p.arms or 2)end
return out
end
local W=nil
function PL.use(key)
if PL.SETS[key]==nil then key=PL.DEFAULT_SET end
if PL.setKey==key then return false end
local aC=PL.SETS[key]
PL.setKey=key
PL.WELL,PL.WELLS,PL.PIECES,PL.COUNT=aC.WELL,aC.WELLS,aC.PIECES,#aC.WELLS
W,aB=aC.WELL,aC.byShaft
return true
end
PL.use(PL.DEFAULT_SET)
function PL.part_hit(p,x,z,top,b9,t,aD)
aD=aD or K.R
if b9<p.d or top>p.d+p.t then return false end
local kind=p.kind
if kind=="gate"then
return not(x-aD>=p.x0 and x+aD<=p.x1 and z-aD>=p.z0 and z+aD<=p.z1)
elseif kind=="bar"then
local bk=p.look=="laser"and 40 or p.w*0.8
if x*x+z*z<=(bk+aD)*(bk+aD)then return true end
for _,a in ipairs(PL.blades(p,t))do
local dx,dz=math.sin(a),math.cos(a)
local u=x*dx+z*dz
local v=-x*dz+z*dx
if u>=-aD and u<=p.r+aD and math.abs(v)<=p.w/2+aD then return true end
end
return false
elseif kind=="sweep"then
local s=p.a+(p.b-p.a)*X(t,p.per,p.ph)
local bH=p.axis=="x"and x or z
return math.abs(bH-s)<=p.w/2+aD
elseif kind=="shutter"then
local g=PL.gap(p,t)
local a0=p.axis=="x"and x or z
return a0-aD<p.c-g/2 or a0+aD>p.c+g/2
elseif kind=="slider"then
local s=p.a+(p.b-p.a)*X(t,p.per,p.ph)
local u,v=x,z
if p.axis~="x"then u,v=z,x end
return not(u-aD>=s-p.hw and u+aD<=s+p.hw and v-aD>=p.oc-p.hd and v+aD<=p.oc+p.hd)
elseif kind=="grid"then
local ca=PL.grid_set(p,t)
local across=ca=="x"and z or x
local k=math.floor(across/p.step+0.5)
return math.abs(across-k*p.step)<=p.w/2+aD
elseif kind=="curtain"then
local g=PL.curtain_gap(p,t)
return math.abs(x-g)>p.gw/2-aD
end
return false
end
function PL.wind(n,d,t)
local wx,wz=0,0
for _,p in ipairs(PL.parts(n))do
if p.kind=="fan"and d>=p.d and d<=p.d+p.t and PL.gust(p,t)=="on"then
local s=p.speed
if p.dir=="+x"then wx=wx+s elseif p.dir=="-x"then wx=wx-s
elseif p.dir=="+z"then wz=wz+s else wz=wz-s end
end
end
return wx,wz
end
function PL.in_pool(n,x,z)
local w=PL.WELLS[n]
local h=w.ph+K.POOL_SLACK
return math.abs(x-w.px)<=h and math.abs(z-w.pz)<=h
end
function PL.judge(n,x,z,d,t)
local top,cb=d-K.BODY_HI,d-K.BODY_LO
if math.abs(x)>W.half-K.R or math.abs(z)>W.half-K.R then return"wall"end
if d>=W.depth-W.rim then
if PL.in_pool(n,x,z)then return"pool"end
return"floor"
end
for _,p in ipairs(PL.parts(n))do
if p.kind~="fan"and PL.part_hit(p,x,z,top,cb,t)then return p.kind end
end
return nil
end
function PL.fall_step(v,sx,sy,bI,bV,cF,cG)
local aE=math.sqrt(sx*sx+sy*sy)
if aE<K.DEAD then sx,sy,aE=0,0,0 end
if aE>1 then sx,sy=sx/aE,sy/aE end
local tx=-sx*K.DRIFT+(cF or 0)
local tz=sy*K.DRIFT+(cG or 0)
local rate=aE>0 and K.ACC or K.DRAG
v.x=ak(v.x,tx,rate)
v.z=ak(v.z,tz,rate)
local want=-(bI and K.FLARE or(bV and K.TUCK or K.FALL))
v.y=ak(v.y,want,K.BRAKE,K.GRAV)
return v
end
function PL.place()
local aZ=OF.gamemodes.roundLevel
if aZ~=nil then return{level=aZ.level,area=aZ.area or 1}end
local np=gNetworkPlayers[0]
if np==nil then return nil end
return{level=np.currLevelNum,area=np.currAreaIndex}
end
local al,P=nil,nil
function PL.wells()
local place=PL.place()
if place==nil then return nil end
local key=tostring(place.level)..":"..tostring(place.area)
if al==key and P~=nil then return P end
al,P=key,nil
local V=OF.venues
local venue=(V~=nil and type(V.at)=="function")and V.at(place.level,place.area)or nil
if PL.use(venue)and PL.drop_parts~=nil then PL.drop_parts()end
local ok,bl=pcall(OF.gamemodes.venue_survey,place)
if not ok or type(bl)~="table"or type(bl.plTop)~="table"then return nil end
local out={level=place.level,area=place.area}
for i,s in ipairs(bl.plTop)do
if type(s)=="table"and s.x~=nil then out[i]={x=s.x,y=s.y,z=s.z+(W.half+W.room)/2}end
end
if#out<PL.COUNT then return nil end
P=out
return out
end
function PL.forget_wells()al,P=nil,nil end
function PL.deck_spot(c,n,gi)
local at=c[n]
local k=(gi or 0)%16
local side,bW=math.floor(k/4),k%4
local u=(bW-1.5)*300
local v=(W.half+W.room)/2
local x,z,yaw
if side==0 then x,z,yaw=u,-v,0
elseif side==1 then x,z,yaw=v,u,270
elseif side==2 then x,z,yaw=-u,v,180
else x,z,yaw=-v,-u,90 end
return{x=at.x+x,y=at.y,z=at.z+z,yaw=yaw}
end
local function bn(i)return gPlayerSyncTable[i]end
function PL.splits_of(i)
local row=bn(i)
local text=row~=nil and row.ofSplits or nil
local n,bd,bo=string.match(type(text)=="string"and text or"","^(%d+)|(%d+)|(%d+)$")
return tonumber(n)or 0,tonumber(bd)or 0,tonumber(bo)or 0
end
function PL.time_text(seconds)
local av=math.floor(math.max(0,tonumber(seconds)or 0)*10+0.5)
return string.format("%.0f:%02.0f.%.0f",av//600,(av//10)%60,av%10)
end
function PL.compare(a,b)
if a.cleared~=b.cleared then return a.cleared>b.cleared end
if a.tenths~=b.tenths then return a.tenths<b.tenths end
return a.draw<b.draw
end
local ap={}
function PL.board()
local out={}
for _,entry in ipairs(OF.gamemodes.played())do
local i=entry.localIndex
local r=ap[i]or{}
ap[i]=r
local n,bf,aW=PL.splits_of(i)
r.localIndex,r.name=i,entry.np.name
r.cleared,r.touches,r.tenths=n,bf,aW
r.score=n
r.home=n>=PL.COUNT
r.draw=OF.gamemodes.tie_draw(entry.np.globalIndex or i,13)
r.right=r.home and PL.time_text(aW/10)or OF.lang.fill("@/@",tostring(n),tostring(PL.COUNT))
out[#out+1]=r
end
table.sort(out,PL.compare)
for k,r in ipairs(out)do
local aN=out[k-1]
if aN~=nil and aN.cleared==r.cleared and aN.tenths==r.tenths then r.place=aN.place
else r.place=k end
end
return out
end
local mode={
key="plunge",
name="Plunge",
blurb="dive down five deep shafts, steer past bars, fans and lasers, land in the pool",
how="Jump into the shaft and steer while you fall: the stick drifts you.\n"
.."Hold A to spread wide and fall slower, hold Z to tuck in and fall faster.\n"
.."Touch anything - wall, bar, shutter, live laser - and you are back at the top.\n"
.."Land in the small pool at the bottom to clear the shaft; five, each harder.\n"
.."Fans push, shutters open and shut, lasers sweep and blink: all warn first.\n"
.."The total time wins; at the buzzer, the most shafts cleared.",
aims={[K.ROLE]="Fall through all five shafts into their pools.",
[K.ROLE_HOME]="Home - watch the rest fall."},
minPlayers=1,
teams=false,
symmetric=true,
maps={},
mapCourse={need={"plTop"}},
defaultLimit=420,
music=SEQ_LEVEL_SLIDE,
boardTitle="Plunge",
boardOwn=true,
resultsBy="splits",
fixedCamera=true,
room={sweep={"cannons","enemies","hazards"},rules={interactions=PLAYER_INTERACTIONS_NONE}},
options={
{key="lastcall",name="After the winner",
help="how long the others have to finish once somebody has",
choices={
{key="short",name="60 seconds",help="a minute to finish once the first is home"},
{key="long",name="2 minutes",help="two minutes to finish once the first is home"},
{key="all",name="until everybody is home",help="the clock is the only end"},
}},
},
}
PL.mode=mode
mode.board=PL.board
function mode.terms()
return OF.lang.t("five shafts, total time wins")
end
local S={}
PL.S=S
local function ad()
S.shaft,S.state,S.timer,S.at,S.splits,S.touches,S.done=1,"arrive",0,nil,{},0,false
S.placed,S.homeAt,S.watching,S.fade,S.cause=false,nil,false,0,nil
S.eye=nil
end
ad()
local function U()
local bp=0
for _,s in ipairs(S.splits)do bp=bp+math.floor(s*10+0.5)end
return bp
end
local function aa()
OF.util.publish_row(0,"ofScore",#S.splits)
OF.util.publish_row(0,"ofSplits",string.format("%.0f|%.0f|%.0f",#S.splits,S.touches,U()))
end
function mode.setup(players,bg)
local _=bg
for _,entry in ipairs(players)do OF.gamemodes.set_role(entry.localIndex,K.ROLE)end
PL.lastCallFrom=nil
end
function mode.late_join(aO)
OF.gamemodes.set_role(aO,K.ROLE)
return K.ROLE
end
function mode.on_start()
ad()
PL.forget_wells()
PL.lastCallFrom=nil
end
local function at_load(name,...)
local f=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(f)~="function"then return nil end
return f(...)
end
PL.ACT=at_load("allocate_mario_action",
(ACT_GROUP_AIRBORNE or 0x80)|(ACT_FLAG_AIR or 0x800)|(ACT_FLAG_INTANGIBLE or 0x10000000))
local ag={}
for _,name in ipairs({"ACT_LEDGE_GRAB","ACT_LEDGE_CLIMB_SLOW_1","ACT_LEDGE_CLIMB_SLOW_2",
"ACT_LEDGE_CLIMB_DOWN","ACT_LEDGE_CLIMB_FAST","ACT_HANGING","ACT_HANG_MOVING","ACT_START_HANGING",
"ACT_WALL_KICK_AIR"})do
if type(_G[name])=="number"then ag[_G[name]]=true end
end
PL.HANGING=ag
local function O(n)
local c=PL.wells()
return c~=nil and c[n]or nil,c
end
local function ao(m,x,y,z)
m.pos.x,m.pos.y,m.pos.z=x,y,z
m.vel.x,m.vel.y,m.vel.z=0,0,0
m.forwardVel=0
m.peakHeight=y
local o=m.marioObj
if o~=nil then
o.oPosX,o.oPosY,o.oPosZ=x,y,z
if o.header~=nil and o.header.gfx~=nil and o.header.gfx.pos~=nil then
o.header.gfx.pos.x,o.header.gfx.pos.y,o.header.gfx.pos.z=x,y,z
end
OF.util.skip_interpolation(o)
end
OF.util.optional("skip_camera_interpolation",nil)
end
local function R(m,bh)
local vx,vy,vz=m.vel.x,m.vel.y,m.vel.z
if PL.ACT~=nil and m.action~=PL.ACT then OF.util.optional("set_mario_action",nil,m,PL.ACT,0)end
if bh then
m.vel.x,m.vel.z=J(vx,-K.DRIFT,K.DRIFT),J(vz,-K.DRIFT,K.DRIFT)
m.vel.y=math.min(0,vy)
end
m.faceAngle.y=K.YAW
end
local function ai(m,n,bJ)
local at,c=O(n)
if at==nil then return false end
local cc=gNetworkPlayers[0]
local spot=PL.deck_spot(c,n,cc~=nil and cc.globalIndex or 0)
OF.util.optional("set_mario_action",nil,m,ACT_IDLE or 0x0C400201,0)
if OF.util.asks(OF.doorways,"put_at")then OF.doorways.put_at(m,spot.x,spot.y+10,spot.z)end
ao(m,spot.x,spot.y+10,spot.z)
local yaw=math.floor(spot.yaw/360*65536)%65536
if yaw>=0x8000 then yaw=yaw-0x10000 end
m.faceAngle.y=yaw
m.health=0x880
S.deckYaw=spot.yaw
if bJ then S.at=OF.gamemodes.since_start()end
S.state,S.timer,S.eye="deck",0,nil
return true
end
local function a1(m,bK)
if S.state~="dive"then return end
S.touches=S.touches+1
S.state,S.timer,S.cause="fade",0,bK
aa()
OF.gamemodes.round_sound_throttled("plhit",6,SOUND_MARIO_ATTACKED or SOUND_MENU_CAMERA_BUZZ,nil)
local _=m
end
local function aA(m)
local n=S.shaft
local bq=OF.gamemodes.since_start()-(S.at or OF.gamemodes.since_start())
S.splits[n]=bq
S.state,S.timer="clear",0
aa()
OF.util.optional("set_mario_action",nil,m,ACT_WATER_PLUNGE or 0x300022E2,0)
m.vel.y=-30
OF.gamemodes.cue("good")
if n>=PL.COUNT then
S.done=true
local total=U()/10
OF.util.publish_row(0,"ofGmTime",total)
OF.gamemodes.set_role(0,K.ROLE_HOME)
S.homeAt=T()
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.t("ALL FIVE!"),PL.time_text(total),{quiet=true})
end
elseif OF.util.asks(OF.hud,"banner")then
OF.hud.banner("objective",OF.lang.fill("SHAFT @ CLEARED",tostring(n)),PL.time_text(bq),
{quiet=true})
end
end
local function bL(m)
local c=m.controller
if c==nil then return 0,0 end
return J((c.stickX or 0)/64,-1,1),J((c.stickY or 0)/64,-1,1)
end
local function br(m,button)
local c=m.controller
return c~=nil and button~=nil and OF.util.has_flag(c.buttonDown or 0,button)
end
function PL.act_dive(m)
if m.playerIndex~=0 then
m.peakHeight=m.pos.y
m.pos.x,m.pos.y,m.pos.z=m.pos.x+(m.vel.x or 0),m.pos.y+(m.vel.y or 0),m.pos.z+(m.vel.z or 0)
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil then
o.header.gfx.pos.x,o.header.gfx.pos.y,o.header.gfx.pos.z=m.pos.x,m.pos.y,m.pos.z
end
return 0
end
m.peakHeight=m.pos.y
m.faceAngle.y=K.YAW
m.forwardVel=0
if S.state~="dive"or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
m.vel.x,m.vel.y,m.vel.z=0,0,0
return 0
end
local at=O(S.shaft)
if at==nil then return 0 end
local t=OF.gamemodes.since_start()
local d=at.y-m.pos.y
local cH,cI=PL.wind(S.shaft,d,t)
local cJ,cK=bL(m)
PL.fall_step(m.vel,cJ,cK,br(m,A_BUTTON),br(m,Z_TRIG),cH,cI)
m.pos.x,m.pos.y,m.pos.z=m.pos.x+m.vel.x,m.pos.y+m.vel.y,m.pos.z+m.vel.z
local cd,ce=m.pos.x-at.x,m.pos.z-at.z
local v=PL.judge(S.shaft,cd,ce,at.y-m.pos.y,t)
if v=="pool"then
aA(m)
elseif v~=nil then
m.pos.x,m.pos.z=at.x+J(cd,-(W.half-K.R),W.half-K.R),at.z+J(ce,-(W.half-K.R),W.half-K.R)
m.pos.y=math.max(m.pos.y,at.y-W.depth+W.rim)
a1(m,v)
end
local o=m.marioObj
if o~=nil and o.header~=nil and o.header.gfx~=nil then
o.header.gfx.pos.x,o.header.gfx.pos.y,o.header.gfx.pos.z=m.pos.x,m.pos.y,m.pos.z
end
return 0
end
if PL.ACT~=nil then at_load("hook_mario_action",PL.ACT,{every_frame=PL.act_dive})end
function PL.look(m)
if PL.ACT==nil or m==nil or m.action~=PL.ACT then return end
local o=m.marioObj
if o==nil or o.header==nil or o.header.gfx==nil then return end
local f=T()+(m.playerIndex or 0)*7
local bX=OF.util.asks(OF.anim,"mode_wear")and OF.anim.mode_wear(m,PL.CLIP,f)
if not bX then OF.util.optional("set_mario_animation",nil,m,MARIO_ANIM_AIRBORNE_ON_STOMACH or 0)end
local bM=J(-(m.vel.x or 0)/K.DRIFT,-1,1)
local up=J((m.vel.z or 0)/K.DRIFT,-1,1)
local g=o.header.gfx.angle
g.y=K.YAW
g.z=math.floor(bM*0x0C00)
g.x=math.floor(-up*0x0800)
end
local function a_(m,at)
local cL,cM=math.abs(m.pos.x-at.x),math.abs(m.pos.z-at.z)
return cL>W.room-20 or cM>W.room-20 or m.pos.y>at.y+W.roomUp-300 or m.pos.y<at.y-400
end
local function aj(m)
local at=O(S.shaft)
if at==nil then return end
S.timer=S.timer+1
local st=S.state
if st=="arrive"then
if ai(m,S.shaft,true)then
aa()
if S.shaft>1 then S.fade=1 end
if S.shaft>1 and OF.util.asks(OF.hud,"banner")then
OF.hud.banner("call",OF.lang.fill("SHAFT @",tostring(S.shaft)),
OF.lang.t(PL.WELLS[S.shaft].name),{quiet=true})
end
end
return
end
if st=="deck"then
m.peakHeight=m.pos.y
local lx,lz=m.pos.x-at.x,m.pos.z-at.z
local bs=math.abs(lx)<W.half-K.R and math.abs(lz)<W.half-K.R
local cf=OF.util.has_flag(m.action or 0,ACT_FLAG_AIR or 0x800)
local bN=math.abs(lx)<W.half+K.RIM_REACH and math.abs(lz)<W.half+K.RIM_REACH
if(ag[m.action or 0]and bN)or(bs and m.pos.y<at.y-5 and(cf or m.pos.y<at.y-60))then
m.pos.x=at.x+J(lx,-(W.half-120),W.half-120)
m.pos.z=at.z+J(lz,-(W.half-120),W.half-120)
S.state,S.timer="dive",0
R(m,not ag[m.action or 0])
return
end
if a_(m,at)then ai(m,S.shaft,false)end
return
end
if st=="dive"then
if m.action~=PL.ACT then R(m,true)end
local cN,cO=math.abs(m.pos.x-at.x),math.abs(m.pos.z-at.z)
if cN>W.half or cO>W.half or m.pos.y>at.y+50 then a1(m,"wall")end
return
end
if st=="fade"then
S.fade=S.timer/K.FADE_OUT
if S.timer>=K.FADE_OUT then
R(m,false)
ao(m,at.x,at.y-K.TOP_START,at.z)
S.state,S.timer,S.eye="hold",0,nil
end
return
end
if st=="hold"then
S.fade=1-S.timer/K.HOLD
if m.action~=PL.ACT then R(m,false)end
ao(m,at.x,at.y-K.TOP_START,at.z)
if S.timer>=K.HOLD then S.state,S.timer,S.fade="dive",0,0 end
return
end
if st=="clear"then
m.peakHeight=m.pos.y
if S.done then
if S.timer>=K.CLEAR_HOLD then S.state="done"end
return
end
if S.timer>=K.CLEAR_HOLD then S.fade=(S.timer-K.CLEAR_HOLD)/K.ARRIVE_FADE end
if S.timer>=K.CLEAR_HOLD+K.ARRIVE_FADE then
S.shaft=S.shaft+1
S.state,S.timer="arrive",0
end
return
end
if st=="done"then
m.peakHeight=m.pos.y
if not S.watching and S.homeAt~=nil and T()-S.homeAt>K.WATCH_AFTER then
local who=PL.best_faller()
if who~=nil and OF.util.asks(OF.spectate,"start")then
S.watching=OF.spectate.start(who)==true
end
S.homeAt=nil
end
end
end
PL.step_states=aj
function PL.best_faller()
local best,a2=nil,-1
for _,entry in ipairs(OF.gamemodes.with_role(K.ROLE))do
local i=entry.localIndex
if i~=0 and entry.np~=nil then
local n=PL.splits_of(i)
if n>a2 then best,a2=entry.np.globalIndex,n end
end
end
return best
end
function mode.before_mario_update(m)
if m==nil or m.playerIndex~=0 or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if not OF.util.can_play(0)then return end
if PL.wells()==nil then return end
aj(m)
PL.deck_stick(m)
end
function mode.update()
local bY=S.state
local bO=bY=="fade"or bY=="hold"or(bY=="clear"and not S.done and S.timer>=K.CLEAR_HOLD)
if not bO and S.fade>0 then S.fade=math.max(0,S.fade-1/K.ARRIVE_FADE)end
end
function mode.cleanup()
local m=gMarioStates[0]
if m~=nil and PL.ACT~=nil and m.action==PL.ACT then
OF.util.optional("set_mario_action",nil,m,ACT_FREEFALL or 0x0100088C,0)
end
if S.watching and OF.util.asks(OF.spectate,"stop")then OF.spectate.stop()end
PL.free_cam_back()
PL.strips_back()
PL.drop_parts()
ad()
PL.forget_wells()
PL.lastCallFrom=nil
return true
end
function PL.eye_for(n,bZ,b_,d,ex,ez,up)
local a3,a4=bZ,b_-K.CAM_BACK
ex=ex~=nil and ex+(a3-ex)*K.CAM_EASE or a3
ez=ez~=nil and ez+(a4-ez)*K.CAM_EASE or a4
local x0,x1,z0,z1=-W.room,W.room,-W.room,W.room
if d>40 then x0,x1,z0,z1=-W.half,W.half,-W.half,W.half end
local aP=d-K.CAM_UP
local dd=d-K.BODY_HI
while dd>aP do
if dd<30 then
local r=W.room
x0,x1,z0,z1=math.max(x0,-r),math.min(x1,r),math.max(z0,-r),math.min(z1,r)
else
x0,x1,z0,z1=math.max(x0,-W.half),math.min(x1,W.half),math.max(z0,-W.half),math.min(z1,W.half)
for _,p in ipairs(PL.parts(n))do
if p.kind=="gate"and dd>=p.d-40 and dd<=p.d+p.t+40 then
local aq=20
if bZ>=p.x0+aq and bZ<=p.x1-aq and b_>=p.z0+aq and b_<=p.z1-aq then
x0,x1=math.max(x0,p.x0),math.min(x1,p.x1)
z0,z1=math.max(z0,p.z0),math.min(z1,p.z1)
else
aP=p.d+p.t+60
end
end
end
end
dd=dd-30
end
local want=d-aP
if up~=nil and want>up then want=up+math.min(want-up,24)end
local mx=K.CAM_MARGIN
local bt,bu=x0+mx,x1-mx
local bw,bx=z0+mx,z1-mx
if bt>bu then bt,bu=(x0+x1)/2,(x0+x1)/2 end
if bw>bx then bw,bx=(z0+z1)/2,(z0+z1)/2 end
return J(ex,bt,bu),J(ez,bw,bx),d-want,want
end
function PL.watched()
local sp=OF.spectate
if sp==nil or sp.free or sp.target==nil or not OF.util.asks(sp,"is_active")or not sp.is_active()then
return nil
end
local li=OF.util.asks(OF.util,"local_from_global")and OF.util.local_from_global(sp.target)or nil
local cg=li~=nil and gNetworkPlayers[li]or nil
if li==nil or li==0 or cg==nil or not cg.connected or gMarioStates[li]==nil then return nil end
return li,gMarioStates[li]
end
function PL.shaft_at_pos(x,z)
local c=PL.wells()
if c==nil then return nil end
for n=1,PL.COUNT do
local at=c[n]
if at~=nil and math.abs(x-at.x)<W.room and math.abs(z-at.z)<W.room then return n,at end
end
return nil
end
function PL.watch_shot()
local bP,t=PL.watched()
if bP==nil then
PL.watchEye=nil
return nil
end
local n,at=PL.shaft_at_pos(t.pos.x,t.pos.z)
if n==nil then return nil end
local b0,b1=t.pos.x-at.x,t.pos.z-at.z
local d=at.y-t.pos.y
local e=PL.watchEye
if e~=nil and(e.li~=bP or e.n~=n)then e=nil end
if d<40 then
PL.watchEye={li=bP,n=n}
local p,a=PL.deck_lens(at,b0,b1,t.pos.y,PL.side_yaw(b0,b1))
return p.x,p.y,p.z,a.x,a.y,a.z
end
local ch,ci,ed,up=PL.eye_for(n,b0,b1,d,e~=nil and e.x or nil,e~=nil and e.z or nil,
e~=nil and e.up or nil)
PL.watchEye={li=bP,n=n,x=ch,z=ci,up=up}
return at.x+ch,at.y-ed,at.z+ci,t.pos.x,t.pos.y-K.CAM_DOWN,t.pos.z+K.CAM_AHEAD
end
mode.spectate_shot=PL.watch_shot
local function aw()
if OF.util.asks(OF.spectate,"is_active")and OF.spectate.is_active()then return false end
if OF.util.optional("is_transition_playing",false)==true then return false end
return gLakituState~=nil and gLakituState.pos~=nil
end
function PL.camera_frame()
if S.state=="done"and S.watching then return end
if not aw()then return end
local m=gMarioStates[0]
if m==nil or m.area==nil or m.area.camera==nil then return end
local at=O(S.shaft)
if at==nil then return end
local cj=gNetworkPlayers[0]
if cj==nil or cj.currLevelNum~=PL.wells().level then
PL.free_cam_back()
return
end
PL.hold_cam()
local b2,b3=m.pos.x-at.x,m.pos.z-at.z
local d=at.y-m.pos.y
if S.state=="deck"then
local p,a=PL.deck_lens(at,b2,b3,m.pos.y,S.deckYaw or PL.side_yaw(b2,b3))
PL.put_lens(m,p,a,true)
S.eye=nil
return
end
local e=S.eye
local ck,cl,cP,up=PL.eye_for(S.shaft,b2,b3,d,e~=nil and e.x or nil,e~=nil and e.z or nil,
e~=nil and e.up or nil)
S.eye={x=ck,z=cl,up=up}
local p={x=at.x+ck,y=at.y-cP,z=at.z+cl}
local a={x=m.pos.x,y=m.pos.y-K.CAM_DOWN,z=m.pos.z+K.CAM_AHEAD}
PL.put_lens(m,p,a)
end
function PL.deck_lens(at,b4,b5,y,bz)
local r=math.rad(bz or 0)
local fx,fz=math.sin(r),math.cos(r)
local a5=W.room-K.CAM_MARGIN
local px,pz=J(b4-fx*K.DECK_BACK,-a5,a5),J(b5-fz*K.DECK_BACK,-a5,a5)
local a6=math.max(K.DECK_AHEAD,-(b4*fx+b5*fz)*0.5)
local p={x=at.x+px,y=y+K.DECK_UP,z=at.z+pz}
local a={x=at.x+b4+fx*a6,y=at.y-K.DECK_DOWN,z=at.z+b5+fz*a6}
return p,a
end
function PL.side_yaw(cm,cn)
if math.abs(cn)>=math.abs(cm)then return cn<=0 and 0 or 180 end
return cm<=0 and 90 or 270
end
function PL.lens_yaw(p,a)
local dx,dz=p.x-a.x,p.z-a.z
if dx*dx+dz*dz<=1 then return 0x8000 end
return math.floor(math.atan(dx,dz)*0x8000/math.pi+0.5)%0x10000
end
function PL.hold_cam()
if PL.camLent then return true end
if not OF.util.asks(OF.util,"lend_free_cam")then return false end
OF.util.lend_free_cam("plunge")
PL.camLent=true
return true
end
function PL.free_cam_back()
if not PL.camLent then return false end
PL.camLent=false
if OF.util.asks(OF.util,"return_free_cam")then OF.util.return_free_cam("plunge")end
return true
end
function PL.deck_stick(m)
if S.state~="deck"or m==nil or m.area==nil or m.area.camera==nil or not aw()then return false end
local at=O(S.shaft)
local co=gNetworkPlayers[0]
if at==nil or co==nil or co.currLevelNum~=PL.wells().level then return false end
PL.hold_cam()
local cp,cq=m.pos.x-at.x,m.pos.z-at.z
local p,a=PL.deck_lens(at,cp,cq,m.pos.y,S.deckYaw or PL.side_yaw(cp,cq))
m.area.camera.yaw=PL.lens_yaw(p,a)
return true
end
function PL.put_lens(m,p,a,turn)
PL.lensFrames=(PL.lensFrames or 0)+1
local s=gLakituState
s.pos.x,s.pos.y,s.pos.z=p.x,p.y,p.z
s.curPos.x,s.curPos.y,s.curPos.z=p.x,p.y,p.z
s.goalPos.x,s.goalPos.y,s.goalPos.z=p.x,p.y,p.z
s.focus.x,s.focus.y,s.focus.z=a.x,a.y,a.z
s.curFocus.x,s.curFocus.y,s.curFocus.z=a.x,a.y,a.z
s.goalFocus.x,s.goalFocus.y,s.goalFocus.z=a.x,a.y,a.z
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
s.roll=0
local yaw=turn and PL.lens_yaw(p,a)or 0x8000
s.yaw=yaw
local ax=m.area.camera
ax.pos.x,ax.pos.y,ax.pos.z=p.x,p.y,p.z
ax.focus.x,ax.focus.y,ax.focus.z=a.x,a.y,a.z
ax.yaw=yaw
end
local pool=nil
local function aQ()
if pool==nil and OF.util.asks(OF.mgkit,"pool")then pool=OF.mgkit.pool()end
return pool
end
local models={}
local function block(look)
local key="blk"..look
if models[key]==nil then
models[key]=(OF.util.asks(OF.mgkit,"block_model")and OF.mgkit.block_model(key))or false
end
return models[key]or nil
end
local am={}
local function strip(ae)
local nk=OF.neonkit
if nk==nil or not OF.util.asks(nk,"strip_geo")then return nil end
local key="strip"..ae
if models[key]==nil then
models[key]=nk.model(nk.strip_geo(ae))or false
end
if models[key]and not am[ae]and OF.util.asks(OF.texscroll,"own")then
OF.texscroll.own(nk.strip_list(ae),nk.STRIP_PACE or 2,0,"plunge")
am[ae]=true
end
return models[key]or nil
end
function PL.strips_back()
if OF.util.asks(OF.texscroll,"own_release")then OF.texscroll.own_release("plunge")end
am={}
end
local function bS(aX)
local nk=OF.neonkit
if nk==nil or not OF.util.asks(nk,"orb_model")then return nil end
local key="orb"..aX
if models[key]==nil then models[key]=nk.orb_model(aX)or false end
return models[key]or nil
end
local function a7(cr)return math.floor(cr*32768/math.pi+0.5)%65536 end
local function N(c_,id,look,cQ,y0,cR,w,h,cs,yaw)
local model=block(look)
if model==nil then return end
c_:put(id,model,cQ,y0,cR,{yaw=yaw or 0,scale={w/200,h/200,cs/200}})
end
local function G(c0,id,bA,x,y,z,yaw,ct)
local model=strip(bA)
if model==nil then return end
c0:put(id,model,x,y,z,{yaw=a7(yaw-math.pi/2),pitch=0x4000,scale={ct/400,1,1}})
end
local aF,aG=0,-1
local function hidden(d0,d1)return d1>=aF and d0<=aG end
local function a8()return(T()//4)%2==0 end
local ab={}
PL.DRAW=ab
function ab.bar(cu,p,at,y,t)
local a9=p.look=="laser"
if a9 then
local o=bS("red")
if o~=nil then cu:put(p.id.."h",o,at.x,y-p.t/2,at.z,{scale=0.6})end
else
local hub=p.w*1.6
N(cu,p.id.."h",p.hub or"steeldark",at.x,y-p.t-20,at.z,hub,p.t+40,hub)
end
for k,a in ipairs(PL.blades(p,t))do
local dx,dz=math.sin(a),math.cos(a)
local cx,cz=at.x+dx*p.r/2,at.z+dz*p.r/2
if a9 then
G(cu,p.id.."b"..k,"red",cx,y-p.t/2,cz,a,p.r)
else
N(cu,p.id.."b"..k,p.look,cx,y-p.t,cz,p.w,p.t,p.r,a7(a))
N(cu,p.id.."t"..k,"glowamber",at.x+dx*(p.r-30),y-p.t-4,at.z+dz*(p.r-30),
p.w+8,p.t+8,60,a7(a))
end
end
end
local function ay(cY,id,at,y,axis,s,bB)
for side=-1,1,2 do
local x,z
if axis=="x"then x,z=s,side*(W.half-30)else x,z=side*(W.half-30),s end
N(cY,id.."e"..side,"steeldark",at.x+x,y-60,at.z+z,80,120,60)
local o=bS(bB)
if o~=nil then cY:put(id.."o"..side,o,at.x+x,y-20,at.z+z,{scale=0.35})end
end
end
function ab.sweep(cS,p,at,y,t)
local s=p.a+(p.b-p.a)*X(t,p.per,p.ph)
local bC=2*W.half
if p.axis=="x"then
G(cS,p.id,"red",at.x+s,y-p.t/2,at.z,0,bC)
else
G(cS,p.id,"red",at.x,y-p.t/2,at.z+s,math.pi/2,bC)
end
ay(cS,p.id,at,y,p.axis,s,"red")
end
function ab.shutter(cC,p,at,y,t)
local g=PL.gap(p,t)
local cT,cU=-W.half,p.c-g/2
local cV,cW=p.c+g/2,W.half
local aR=2*W.half
for k,aH in ipairs({{cT,cU},{cV,cW}})do
local bD=aH[2]-aH[1]
if bD>2 then
local bT=(aH[1]+aH[2])/2
local edge=k==1 and aH[2]or aH[1]
if p.axis=="x"then
N(cC,p.id.."p"..k,p.look,at.x+bT,y-p.t,at.z,bD,p.t,aR)
N(cC,p.id.."e"..k,"hazardstripes",at.x+edge+(k==1 and-20 or 20),y-p.t-3,
at.z,40,p.t+6,aR-4)
else
N(cC,p.id.."p"..k,p.look,at.x,y-p.t,at.z+bT,aR,p.t,bD)
N(cC,p.id.."e"..k,"hazardstripes",at.x,y-p.t-3,at.z+edge+(k==1 and-20 or 20),
aR-4,p.t+6,40)
end
end
end
end
function ab.slider(cv,p,at,y,t)
local s=p.a+(p.b-p.a)*X(t,p.per,p.ph)
local u0,u1,v0,v1=s-p.hw,s+p.hw,p.oc-p.hd,p.oc+p.hd
local H=W.half
local bQ={{-H,u0,-H,H},{u1,H,-H,H},{u0,u1,-H,v0},{u0,u1,v1,H}}
for k,r in ipairs(bQ)do
local ua,ub,va,vb=r[1],r[2],r[3],r[4]
if ub-ua>2 and vb-va>2 then
local x0,x1,z0,z1=ua,ub,va,vb
if p.axis~="x"then x0,x1,z0,z1=va,vb,ua,ub end
N(cv,p.id.."r"..k,p.look,at.x+(x0+x1)/2,y-p.t,at.z+(z0+z1)/2,
x1-x0,p.t,z1-z0)
end
end
local aI,aJ,aK,aL=u0,u1,v0,v1
if p.axis~="x"then aI,aJ,aK,aL=v0,v1,u0,u1 end
local yy=y+4
G(cv,p.id.."n1","amber",at.x+(aI+aJ)/2,yy,at.z+aK,math.pi/2,aJ-aI)
G(cv,p.id.."n2","amber",at.x+(aI+aJ)/2,yy,at.z+aL,math.pi/2,aJ-aI)
G(cv,p.id.."n3","amber",at.x+aI,yy,at.z+(aK+aL)/2,0,aL-aK)
G(cv,p.id.."n4","amber",at.x+aJ,yy,at.z+(aK+aL)/2,0,aL-aK)
end
local bi={["+x"]=math.pi/2,["-x"]=-math.pi/2,["+z"]=0,["-z"]=math.pi}
local function aS()
if models.gust==nil then
local ft=OF.forgetravel
models.gust=(ft~=nil and OF.util.asks(ft,"model")and ft.model("wind"))or false
end
return models.gust or nil
end
function ab.fan(cZ,p,at,y,t)
local bE=PL.gust(p,t)
if bE=="off"or(bE=="warn"and not a8())then return end
local yaw=bi[p.dir]or 0
local dx,dz=math.sin(yaw),math.cos(yaw)
local rx,rz=dz,-dx
local model=aS()
local rows=math.max(1,math.floor(p.t/K.GUST_ROW))
local ba=2*(W.half-160)
local pace=0.25+(p.speed or 12)*0.02
for r=0,rows-1 do
local b6=y-200-r*K.GUST_ROW
local bF=at.y-b6
if not hidden(bF-20,bF+20)then
for k=-1,1 do
if model~=nil then
local phase=(t*pace+(k+1)/3+r*0.37)%1
local bb=-ba/2+phase*ba
local u=k*K.GUST_LANE+((r%2)*2-1)*90
local sc=K.GUST_SCALE*(0.8+0.4*math.sin(phase*math.pi))
cZ:put(p.id.."w"..r..k,model,at.x+dx*bb+rx*u,b6,at.z+dz*bb+rz*u,
{yaw=a7(yaw),pitch=0x4000,scale={sc,sc*1.6,sc}})
else
local u=k*520
G(cZ,p.id.."w"..r..k,"cyan",at.x+rx*u,b6,at.z+rz*u,yaw,1200)
end
end
end
end
end
function ab.grid(cD,p,at,y,t)
local bU,warn=PL.grid_set(p,t)
local other=bU=="x"and"z"or"x"
local aT=2*W.half
local n=math.floor(W.half/p.step)
for k=-n,n do
local c=k*p.step
if bU=="x"then
G(cD,p.id.."x"..k,"red",at.x,y-p.t/2,at.z+c,math.pi/2,aT)
else
G(cD,p.id.."z"..k,"red",at.x+c,y-p.t/2,at.z,0,aT)
end
if warn and a8()then
if other=="x"then
G(cD,p.id.."wx"..k,"white",at.x,y-p.t/2+4,at.z+c,math.pi/2,aT)
else
G(cD,p.id.."wz"..k,"white",at.x+c,y-p.t/2+4,at.z,0,aT)
end
end
end
end
function ab.curtain(cw,p,at,y,t)
local H=W.half-20
local g=PL.curtain_gap(p,t)
local half=p.gw/2
local n=math.floor(H/90)
for k=-n,n do
local x=k*90
if math.abs(x-g)>half+20 then
G(cw,p.id.."s"..k,"red",at.x+x,y-p.t/2,at.z,0,2*H)
end
end
G(cw,p.id.."l","amber",at.x+g-half,y-p.t/2,at.z,0,2*H)
G(cw,p.id.."r","amber",at.x+g+half,y-p.t/2,at.z,0,2*H)
G(cw,p.id.."m","amber",at.x+g,y+2,at.z,0,2*H)
ay(cw,p.id,at,y,"x",g,"amber")
end
function PL.drop_parts()
if pool~=nil then pool:clear()end
end
function PL.draw_parts()
local cE=aQ()
if cE==nil then return end
local n,at,m,up=S.shaft,O(S.shaft),gMarioStates[0],S.eye~=nil and S.eye.up or K.CAM_UP
local cX,them=PL.watched()
if cX~=nil then
n,at=PL.shaft_at_pos(them.pos.x,them.pos.z)
m=them
up=PL.watchEye~=nil and PL.watchEye.up or K.CAM_UP
elseif S.state=="done"then
at=nil
end
PL.partsFor=at~=nil and n or nil
if at==nil or m==nil or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then
cE:sweep()
return
end
local t=OF.gamemodes.since_start()
local d=at.y-m.pos.y
aF,aG=d-up-150,d-K.BODY_HI-K.HIDE_OVER
for _,p in ipairs(PL.parts(n))do
local fn=ab[p.kind]
local bottom=p.d+p.t
if fn~=nil and bottom>=d-K.SHOW_ABOVE and p.d<=d+K.SHOW_BELOW
and(p.kind=="fan"or not hidden(p.d,bottom))then
fn(cE,p,at,at.y-p.d,t)
end
end
cE:sweep()
end
function mode.scenery()
if OF.gamemodes.state()==OF.gamemodes.OFF then
PL.drop_parts()
return
end
local c=PL.wells()
local cy=gNetworkPlayers[0]
if c==nil or cy==nil or cy.currLevelNum~=c.level then
PL.drop_parts()
return
end
PL.draw_parts()
end
function PL.last_call()
local b7=OF.gamemodes.option_now("lastcall")or"short"
return K.LAST_CALL[b7]or K.LAST_CALL.short
end
function PL.first_home()
local first,ah
for _,entry in ipairs(OF.gamemodes.played())do
local n,_,aY=PL.splits_of(entry.localIndex)
if n>=PL.COUNT and(ah==nil or aY<ah)then first,ah=entry,aY end
end
return first,ah
end
function PL.end_now()
local aU=PL.board()
local top=aU[1]
if top==nil or top.cleared<=0 then
OF.gamemodes.finish("Nobody reached a pool.")
elseif aU[2]~=nil and aU[2].place==top.place then
OF.gamemodes.finish(OF.lang.fill((top.cleared==1 and"Time - a draw at 1 shaft."or"Time - a draw at @ shafts."),tostring(top.cleared)))
elseif top.home then
OF.gamemodes.finish("@ plunged all five in @.",top.name,top.name,PL.time_text(top.tenths/10))
else
OF.gamemodes.finish("@ got the furthest down.",top.name,top.name)
end
end
function mode.host_update()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return end
if PL.wells()==nil then
PL.noWells=(PL.noWells or 0)+1
if PL.noWells>150 then OF.gamemodes.abandon("Plunge is played on Plunge Wells.")end
return
end
PL.noWells=0
local first=PL.first_home()
if first==nil then return end
if#OF.gamemodes.contending(K.ROLE)==0 then
PL.end_now()
return
end
local call=PL.last_call()
if call<=0 then return end
if PL.lastCallFrom==nil then PL.lastCallFrom=OF.gamemodes.since_start()end
if OF.gamemodes.since_start()-PL.lastCallFrom>=call then PL.end_now()end
end
function mode.still_winnable()
return#OF.gamemodes.with_role(K.ROLE)+#OF.gamemodes.with_role(K.ROLE_HOME)>=1
end
function mode.on_timeout()
PL.end_now()
end
function mode.hud()
local c=PL.wells()
if c==nil then return end
local cA=gNetworkPlayers[0]
if cA~=nil and cA.currLevelNum~=c.level then
OF.gamemodes.away_banner("The shafts are somewhere else")
return
end
local now=OF.gamemodes.since_start()
if OF.util.asks(OF.hud,"state_line")and OF.gamemodes.role(0)==K.ROLE then
local n=math.min(S.shaft,PL.COUNT)
local aM=S.state=="clear"or S.at==nil
local here=aM and(S.splits[n]or 0)or(now-S.at)
local total=U()/10+(aM and 0 or here)
local what=tostring(n).."/"..tostring(PL.COUNT).." "..OF.lang.t(PL.WELLS[n].name)
local az=PL.time_text(here).."   "..OF.lang.fill("total @",PL.time_text(total))
if S.state=="deck"then az=OF.lang.t("jump in!").."   "..az end
OF.hud.state_line("plshaft",OF.lang.fill("Shaft @  -  @",what,az),{prio=20,tone="cold"})
end
local aV=PL.board()
if OF.util.asks(OF.gamemodes,"board_cap")then
aV=OF.gamemodes.board_cap(aV,OF.gamemodes.SIDE_BOARD_ROWS or 16)
end
OF.util.board(djui_hud_get_screen_width()*0.03,djui_hud_get_screen_height()*0.24,
OF.lang.t("Plunge"),aV,{width=200,column=120})
if S.fade>0 and djui_hud_render_rect~=nil then
djui_hud_set_resolution(RESOLUTION_DJUI)
djui_hud_set_color(0,0,0,math.floor(J(S.fade,0,1)*255))
djui_hud_render_rect(0,0,djui_hud_get_screen_width()+2,djui_hud_get_screen_height()+2)
end
end
mode.contract={
late="play",
death="fake",
respawn="own",
leaves=function(i,why)return i,why end,
endStats={"Time","Place","Touches"},
controls={
{button="A",text="Hold while falling: spread wide, fall slower"},
{button="Z",text="Hold while falling: tuck in, fall faster"},
},
rules="Five deep shafts: jump in, steer while you fall and land in the pool at the bottom. Touching "
.."anything puts you back at the top of that shaft. The total time wins; at the buzzer, the most "
.."shafts cleared.",
}
function mode.death_place(from)
local _=from
local at,c=O(S.shaft)
if at==nil then return nil end
if not S.done then S.state,S.timer="deck",0 end
local cB=gNetworkPlayers[0]
local spot=PL.deck_spot(c,S.shaft,cB~=nil and cB.globalIndex or 0)
return{x=spot.x,y=spot.y,z=spot.z,yaw=spot.yaw,level=c.level,area=c.area}
end
function mode.end_stat(key,i)
if key=="Time"then
local n,_,bG=PL.splits_of(i)
if n>=PL.COUNT then return PL.time_text(bG/10)end
return OF.lang.fill("@/@",tostring(n),tostring(PL.COUNT))
end
if key=="Place"then return OF.gamemodes.board_stat("Place",i)end
if key=="Touches"then
local _,bj=PL.splits_of(i)
return bj
end
return nil
end
OF.gamemodes.hook(mode,HOOK_MARIO_UPDATE,function(m)
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE and OF.gamemodes.state()~=OF.gamemodes.MOMENT then return end
PL.look(m)
end)
OF.gamemodes.hook(mode,HOOK_ON_PLAY_MODE_UPDATE,function()
if OF.gamemodes.state()~=OF.gamemodes.ACTIVE or not OF.util.can_play(0)then return end
PL.camera_frame()
end)
OF.gamemodes.register(mode)
