local ag=OF.bind("get_global_timer",0)
OF=OF or{}
OF.golf=OF.golf or{}
local GF=OF.golf
GF.KEY="golf"
GF.ROLE="golfer"
local function at_load(name,...)
local fn=(OF.shadowed~=nil and OF.shadowed[name])or _G[name]
if type(fn)~="function"then return nil end
local ok,result=pcall(fn,...)
if not ok then return nil end
return result
end
GF.FIELD={halfX=5000,halfZ=4000,bank=700}
GF.CUP={r=30,green=430,fairway=230}
GF.HOLES={
{tx=-3800,tz=2800,cx=-1000,cz=2400,par=4},
{tx=-500,tz=2900,cx=1400,cz=1700,par=4},
{tx=2300,tz=2500,cx=3300,cz=1500,par=3},
{tx=3700,tz=700,cx=1500,cz=-2600,par=5},
{tx=900,tz=-3100,cx=-1800,cz=-2100,par=4},
{tx=-2500,tz=-1500,cx=-3400,cz=300,par=3},
}
GF.PONDS={
{x=2550,z=-700,r=520},
{x=-3050,z=-650,r=380},
}
GF.POND_DEPTH=60
GF.TREES={
{-4879,-32,-3827,"oak",2,0.96,14708},
{-4525,6,-3180,"birch",2,1.04,41225},
{-4513,3,-2837,"birch",2,1.11,462},
{-4512,-5,-1597,"pine",3,0.80,49521},
{-4586,0,-1225,"birch",2,1.00,1184},
{-4581,0,-616,"oak",1,0.97,62832},
{-4821,32,-29,"oak",1,0.96,34807},
{-4934,48,-54,"bush",2,1.15,47869},
{-4739,-13,1165,"pine",1,0.87,33182},
{-4587,-40,1572,"oak",2,1.02,55277},
{-4740,-69,2666,"pine",3,0.93,47919},
{-4706,-69,2751,"bush",2,1.09,1936},
{-4879,-84,3470,"oak",4,1.08,50051},
{-4026,73,-3778,"oak",1,0.91,27721},
{-4291,28,-3158,"pine",3,1.16,18931},
{-4272,17,-2723,"oak",3,1.14,53157},
{-4151,21,-2642,"bush",2,1.18,52126},
{-4343,-28,-938,"birch",2,0.94,38281},
{-4008,-82,1414,"oak",4,0.99,30754},
{-3630,114,-3800,"birch",1,0.86,45838},
{-3703,87,-3248,"birch",1,0.99,13724},
{-3751,77,-3145,"bush",2,0.90,42715},
{-3632,50,-2638,"oak",2,1.00,8146},
{-3655,-139,926,"pine",2,1.10,964},
{-3530,-107,1588,"birch",3,1.11,27954},
{-3594,42,3408,"birch",1,0.88,59716},
{-3221,121,-3281,"oak",1,1.07,3562},
{-3359,118,-3356,"bush",3,0.82,59416},
{-3210,61,-2576,"oak",2,1.04,63224},
{-3255,-58,-1574,"oak",2,0.96,58194},
{-3165,-47,-1673,"bush",2,0.94,42750},
{-3239,-99,-1220,"oak",4,0.84,33783},
{-3387,-85,-1296,"bush",1,1.16,46904},
{-3199,-169,1030,"oak",4,0.84,63723},
{-3017,-98,1879,"oak",3,0.81,35099},
{-2905,-96,1904,"bush",1,1.19,19856},
{-2954,124,3748,"birch",1,0.90,41172},
{-2765,126,-3191,"birch",1,1.07,2138},
{-2822,122,-3144,"bush",3,1.08,26569},
{-2739,-149,1495,"pine",2,0.81,53216},
{-2575,133,3641,"pine",1,0.93,27692},
{-2722,131,3676,"bush",2,1.16,52101},
{-2118,128,-3629,"oak",1,0.95,49392},
{-2211,55,-2616,"birch",1,0.98,6883},
{-2225,70,-2687,"bush",2,1.04,44512},
{-2017,-172,-519,"pine",1,0.99,48185},
{-1935,-198,502,"birch",2,1.15,26993},
{-2278,-127,1675,"pine",2,1.03,8113},
{-2374,-132,1642,"bush",3,1.25,62855},
{-2135,-62,2142,"oak",4,0.82,12429},
{-2076,-65,2113,"bush",1,1.26,12418},
{-2276,72,3080,"oak",1,0.96,40990},
{-2188,73,3091,"bush",3,0.94,50028},
{-2120,121,3493,"oak",1,0.86,22902},
{-1648,91,-3653,"pine",1,1.09,24471},
{-1648,89,-3587,"bush",1,1.05,32530},
{-1751,71,-3063,"oak",3,0.89,44532},
{-1830,85,-3182,"bush",3,1.29,13270},
{-1410,-125,-571,"oak",3,1.13,35201},
{-1340,-121,-513,"bush",1,1.15,8485},
{-1513,-156,60,"birch",3,0.92,44441},
{-1645,-167,-76,"bush",1,1.18,6780},
{-1542,-157,598,"oak",2,0.87,17572},
{-1512,-156,463,"bush",1,1.03,31652},
{-1700,-159,985,"birch",2,1.16,25575},
{-1678,40,2875,"oak",3,1.16,61051},
{-1683,101,3420,"oak",4,1.12,20817},
{-1818,116,3515,"bush",3,1.29,25147},
{-1183,45,-3676,"oak",2,1.15,51856},
{-1178,17,-3089,"oak",1,0.93,45572},
{-1108,12,-3139,"bush",3,1.19,63697},
{-1176,-67,-1483,"oak",2,1.16,43458},
{-1019,-90,-409,"pine",1,1.13,11177},
{-1043,40,3071,"oak",1,0.98,41277},
{-1133,45,3081,"bush",3,0.90,5817},
{-439,-26,-3764,"oak",1,0.81,57421},
{-373,-28,-3826,"bush",3,1.28,8099},
{-605,-35,-3286,"pine",2,1.17,51481},
{-570,-65,-1955,"oak",4,0.82,13200},
{-370,-62,-1576,"birch",2,0.98,51394},
{-225,-60,-1534,"bush",3,0.80,20767},
{-686,-62,-1167,"birch",3,0.80,3098},
{-670,-61,-1188,"bush",2,1.03,38545},
{-409,9,555,"oak",3,0.87,29568},
{-441,14,1073,"oak",4,0.95,53054},
{-539,-2,1003,"bush",1,1.26,8921},
{-554,3,1427,"pine",1,1.16,38766},
{-580,-2,1334,"bush",3,1.26,8378},
{-442,19,3395,"pine",3,0.97,64338},
{-23,-61,-3723,"oak",1,1.13,20444},
{-163,-54,-3684,"bush",3,1.25,38491},
{128,-81,-1979,"oak",1,1.16,55815},
{169,-63,-1670,"pine",1,0.95,22106},
{256,-56,-1597,"bush",2,0.83,8200},
{35,-21,-1032,"pine",2,0.85,48025},
{30,35,-226,"birch",2,0.81,50297},
{141,95,1018,"birch",3,1.13,5086},
{6,76,1365,"oak",1,1.12,38518},
{24,61,1995,"pine",3,0.92,255},
{609,-96,-3582,"pine",1,0.91,21654},
{569,-102,-3433,"bush",1,0.94,19836},
{444,-66,-1775,"oak",1,0.81,39899},
{529,-59,-1720,"bush",2,1.15,7848},
{481,45,-595,"oak",3,0.88,16688},
{353,22,-740,"bush",2,1.09,40073},
{363,89,80,"pine",3,1.09,50943},
{581,130,452,"pine",1,0.95,23356},
{666,141,561,"bush",1,0.91,8599},
{620,143,1111,"pine",3,1.18,42743},
{473,10,2945,"birch",1,0.99,51588},
{369,13,2925,"bush",1,1.11,31316},
{358,-43,3594,"oak",4,0.82,3414},
{995,-65,-2032,"oak",4,1.05,33361},
{888,68,-609,"oak",4,0.84,41067},
{1201,170,1054,"birch",2,1.10,601},
{1246,167,1090,"bush",2,0.99,62305},
{1151,81,2366,"oak",3,0.82,48853},
{1035,79,2370,"bush",3,1.03,54292},
{896,-28,3247,"oak",1,1.17,51099},
{1043,-27,3227,"bush",1,1.09,49683},
{1659,-80,-3526,"pine",3,0.86,44669},
{1787,-72,-3446,"bush",2,1.03,39214},
{1631,28,-1470,"oak",4,1.15,51799},
{1537,50,-1152,"pine",1,1.16,56221},
{1712,101,-677,"oak",1,0.94,8368},
{1564,98,-634,"bush",2,1.28,43595},
{1387,146,49,"oak",4,1.17,60052},
{1356,149,107,"bush",2,0.85,43432},
{1534,161,306,"birch",1,0.97,41943},
{1643,154,159,"bush",3,1.04,25212},
{1453,171,1020,"pine",2,1.16,56105},
{1444,166,1069,"bush",2,1.18,22482},
{1402,-92,3717,"oak",4,0.95,54818},
{1260,-103,3834,"bush",1,1.23,39048},
{2161,-63,-3670,"birch",2,1.07,23001},
{2163,-62,-3662,"bush",3,1.05,30010},
{1975,137,-188,"oak",4,0.97,65183},
{1899,155,280,"oak",2,0.93,34289},
{1924,-25,3166,"oak",4,1.13,19874},
{2417,-41,-3521,"oak",1,0.83,24949},
{2327,-50,-3580,"bush",2,0.87,40282},
{2555,-13,-3273,"oak",1,1.20,50024},
{2443,-10,-3135,"bush",2,1.21,1898},
{2517,31,-2682,"pine",3,1.07,39856},
{2459,23,-2718,"bush",2,1.05,3043},
{2754,123,70,"pine",1,1.07,11546},
{2612,122,413,"oak",2,0.83,32324},
{2570,83,1482,"pine",3,1.11,47198},
{2541,91,1378,"bush",3,1.19,19383},
{2695,-6,2722,"pine",1,1.14,16640},
{2468,-20,3037,"pine",1,0.91,17809},
{3125,-50,-3859,"oak",1,0.80,54998},
{3166,-56,-3913,"bush",2,0.85,35981},
{2974,38,-3030,"oak",1,0.84,41673},
{2885,40,-2947,"bush",2,1.11,30847},
{2975,120,-1990,"oak",4,0.91,21077},
{3086,127,-2021,"bush",3,1.16,6635},
{3060,142,-1567,"oak",2,0.88,58903},
{2996,-11,2461,"oak",2,0.80,4062},
{3091,-23,2594,"bush",3,1.11,50898},
{3142,-43,3165,"pine",1,1.19,3796},
{3019,-35,3024,"bush",1,0.83,14581},
{3103,-51,3513,"oak",2,1.02,12279},
{2957,-54,3563,"bush",1,0.86,5420},
{3466,-20,-3686,"pine",2,0.90,50907},
{3354,-19,-3655,"bush",1,1.30,63238},
{3779,48,-3219,"oak",1,1.12,2488},
{3733,53,-3175,"bush",2,0.99,15573},
{3736,123,-2509,"oak",2,0.88,62413},
{3671,151,-2065,"oak",1,0.83,16037},
{3751,164,-1556,"birch",3,0.83,49454},
{3439,-48,3227,"oak",1,1.17,20529},
{4098,-31,-3874,"pine",3,0.95,34323},
{4039,-28,-3840,"bush",1,1.05,30701},
{4142,52,-3212,"pine",3,0.91,30366},
{4205,139,-2193,"oak",2,0.92,61019},
{4115,142,-2205,"bush",2,0.89,49095},
{4094,157,-1476,"birch",1,1.05,57615},
{4264,136,-1046,"pine",2,1.02,12997},
{4390,134,-1181,"bush",3,0.81,42770},
{4193,111,-582,"oak",3,1.05,13122},
{4077,-36,1166,"oak",4,1.18,62151},
{4058,-60,1592,"oak",4,1.19,14420},
{3977,-44,1493,"bush",1,0.95,29559},
{4123,-78,2115,"pine",2,1.12,33678},
{4038,-42,3489,"oak",1,0.97,62684},
{4522,-18,-3868,"oak",2,1.02,33284},
{4596,58,-3102,"pine",3,1.12,47306},
{4768,73,-2822,"oak",3,0.86,9272},
{4636,107,-1036,"pine",3,0.95,8650},
{4526,82,-486,"pine",3,1.05,3867},
{4577,-45,998,"birch",2,1.08,1738},
{4807,-84,1835,"oak",1,1.03,51016},
{4535,-29,3561,"oak",4,1.18,60629},
{4547,-22,3657,"bush",1,0.84,7922},
}
GF.BUNKERS={
{x=-1350,z=2050,r=150},
{x=-700,z=2780,r=120},
{x=1050,z=1450,r=140},
{x=3050,z=1150,r=120},
{x=3620,z=1800,r=130},
{x=1900,z=-2950,r=150},
{x=1150,z=-2250,r=120},
{x=2600,z=-1900,r=160},
{x=-1450,z=-1750,r=140},
{x=-3050,z=600,r=120},
}
GF.COURSES={
dunemere={
name="Dunemere Links",
field={halfX=5400,halfZ=4000,bank=900},
holes={
{tx=-4600,tz=2900,cx=-1800,cz=1900,par=4},
{tx=-1300,tz=2600,cx=300,cz=2000,par=3},
{tx=4600,tz=-2200,cx=0,cz=-2900,par=5},
{tx=-400,tz=-2000,cx=-3200,cz=-2700,par=4},
{tx=-2600,tz=-1300,cx=-3600,cz=-2300,par=3},
{tx=-3500,tz=-1100,cx=-4300,cz=2000,par=4},
},
ponds={
{x=-5900,z=950,r=115,y=-91},
{x=-5880,z=954,r=115,y=-91},
{x=-5839,z=962,r=115,y=-91},
{x=-5778,z=973,r=115,y=-91},
{x=-5697,z=989,r=115,y=-91},
{x=-5595,z=1009,r=115,y=-91},
{x=-5473,z=1032,r=115,y=-91},
{x=-5331,z=1059,r=115,y=-91},
{x=-5169,z=1091,r=115,y=-91},
{x=-5012,z=1123,r=115,y=-91},
{x=-4862,z=1155,r=115,y=-91},
{x=-4719,z=1189,r=115,y=-91},
{x=-4581,z=1223,r=115,y=-91},
{x=-4450,z=1259,r=115,y=-96},
{x=-4325,z=1295,r=115,y=-102},
{x=-4206,z=1331,r=115,y=-105},
{x=-4094,z=1369,r=115,y=-106},
{x=-3986,z=1409,r=115,y=-106},
{x=-3883,z=1451,r=115,y=-106},
{x=-3784,z=1495,r=115,y=-106},
{x=-3691,z=1542,r=115,y=-106},
{x=-3602,z=1591,r=115,y=-106},
{x=-3517,z=1643,r=115,y=-108},
{x=-3438,z=1697,r=115,y=-114},
{x=-3362,z=1753,r=115,y=-121},
{x=-3292,z=1811,r=115,y=-127},
{x=-3227,z=1870,r=115,y=-132},
{x=-3166,z=1931,r=115,y=-136},
{x=-3109,z=1994,r=115,y=-138},
{x=-3058,z=2058,r=115,y=-138},
{x=-3011,z=2123,r=115,y=-138},
{x=-2969,z=2191,r=115,y=-138},
{x=-2931,z=2259,r=115,y=-138},
{x=-2895,z=2332,r=115,y=-138},
{x=-2861,z=2409,r=115,y=-138},
{x=-2828,z=2489,r=115,y=-138},
{x=-2797,z=2573,r=115,y=-138},
{x=-2767,z=2662,r=115,y=-138},
{x=-2739,z=2754,r=115,y=-138},
{x=-2712,z=2850,r=115,y=-138},
{x=-2688,z=2950,r=115,y=-138},
{x=-2663,z=3053,r=115,y=-138},
{x=-2640,z=3159,r=115,y=-138},
{x=-2617,z=3269,r=115,y=-138},
{x=-2595,z=3381,r=115,y=-138},
{x=-2574,z=3497,r=115,y=-138},
{x=-2554,z=3616,r=115,y=-138},
{x=-2534,z=3738,r=115,y=-138},
{x=-2516,z=3862,r=115,y=-138},
{x=-2499,z=3972,r=115,y=-138},
{x=-2485,z=4066,r=115,y=-138},
{x=-2473,z=4144,r=115,y=-138},
{x=-2464,z=4206,r=115,y=-138},
{x=-2457,z=4253,r=115,y=-138},
{x=-2452,z=4284,r=115,y=-138},
{x=-2450,z=4300,r=115,y=-138},
},
bunkers={
{x=-2150,z=1650,r=110},
{x=-1500,z=2250,r=110},
{x=50,z=1650,r=140},
{x=650,z=2350,r=120},
{x=1500,z=-2500,r=150},
{x=400,z=-2550,r=105},
{x=-350,z=-3250,r=105},
{x=-2750,z=-2350,r=110},
{x=-4650,z=1650,r=120},
{x=-3900,z=2350,r=110},
{x=-2990,z=-1910,r=105},
{x=-3356,z=-1688,r=105},
{x=-3134,z=-2054,r=105},
{x=-3500,z=-1832,r=105},
{x=-3278,z=-2198,r=105},
{x=-3644,z=-1976,r=105},
},
trees={
{-4952,-5,-3778,"pine",3,0.94,54680},
{-5067,36,-3887,"bush",2,1.11,57564},
{-5083,54,-3828,"pine",1,0.76,26971},
{-4920,-4,-2625,"pine",2,0.95,2242},
{-4880,-22,-2752,"bush",3,1.08,37920},
{-5049,15,-2566,"bush",3,0.83,32563},
{-5316,-38,185,"pine",3,1.18,59705},
{-5209,-34,82,"bush",3,0.97,9317},
{-5349,11,1741,"oak",4,0.83,10023},
{-5290,5,1898,"pine",3,0.79,64807},
{-5393,33,2483,"pine",2,0.91,41578},
{-3950,30,-3802,"bush",3,1.00,8611},
{-3915,68,-3632,"bush",3,0.85,46367},
{-4077,88,-3640,"bush",3,0.86,43756},
{-4427,68,-11,"pine",3,0.88,54729},
{-4401,75,-128,"oak",3,0.95,12538},
{-4211,1,3640,"bush",2,0.80,44529},
{-4141,5,3683,"pine",3,1.13,44767},
{-3274,54,695,"pine",3,1.07,35643},
{-3216,53,586,"pine",1,0.89,49912},
{-3241,-30,3358,"bush",1,1.01,52110},
{-3395,-27,3455,"pine",2,0.78,26257},
{-2407,-14,-1948,"bush",2,0.84,50855},
{-2497,-14,-2102,"pine",3,0.82,17035},
{-2507,-26,-1930,"bush",3,0.92,49464},
{-2628,0,-37,"pine",2,0.91,49481},
{-2714,5,-5,"pine",1,0.85,33887},
{-2555,35,777,"bush",1,0.90,7593},
{-2654,38,743,"pine",3,0.78,29469},
{-2613,44,623,"bush",3,1.07,15043},
{-1490,183,-3570,"bush",3,0.83,60370},
{-1476,176,-3519,"pine",2,0.94,31571},
{-1282,-19,-1192,"bush",2,1.14,912},
{-1398,-33,-1105,"pine",1,1.15,55798},
{-1764,-35,205,"pine",1,0.81,7736},
{-1856,-35,51,"bush",3,0.80,5153},
{-1301,-33,872,"pine",2,1.03,1308},
{-1293,-35,849,"bush",2,1.04,42285},
{-1444,-16,1051,"pine",3,0.91,12657},
{-900,61,-3949,"oak",3,1.04,17192},
{-818,44,-3930,"bush",1,0.79,5645},
{-864,85,-2678,"pine",3,1.11,10620},
{-744,69,-2678,"pine",1,1.00,36065},
{-504,23,-1308,"bush",1,0.93,13840},
{-676,13,-1340,"bush",2,0.84,25696},
{-342,35,-1361,"oak",3,0.94,11929},
{-557,13,65,"bush",3,0.88,19255},
{-715,-13,26,"bush",1,0.96,53514},
{-604,-24,175,"bush",3,0.91,17406},
{-680,-6,1620,"bush",3,1.06,40822},
{-830,-4,1520,"pine",2,0.96,53441},
{-368,56,2910,"oak",4,1.13,41110},
{-540,77,2961,"pine",1,1.08,25749},
{-473,68,3064,"pine",3,0.93,17421},
{-693,158,3730,"bush",3,1.01,34630},
{-565,201,3819,"bush",2,0.83,25607},
{-734,84,3554,"pine",3,1.12,58210},
{301,134,-3574,"pine",1,0.87,41369},
{275,124,-3734,"oak",4,0.89,26875},
{583,-46,-2214,"bush",3,0.85,63880},
{686,-53,-2266,"bush",2,1.03,31557},
{360,39,-1170,"pine",2,0.83,30241},
{243,34,-1071,"pine",3,1.13,32230},
{435,124,3628,"pine",3,0.86,12816},
{396,210,3760,"bush",1,0.85,64873},
{1429,101,-3849,"pine",1,0.88,33588},
{1502,139,-3710,"pine",3,1.06,11149},
{1605,55,-3886,"pine",2,0.97,12271},
{1384,-47,-1618,"bush",3,1.16,49469},
{1211,-50,-1626,"bush",2,0.85,40475},
{1480,-30,-1653,"bush",3,0.78,52033},
{1072,22,-1220,"pine",2,1.12,61586},
{960,-2,-1384,"bush",1,1.04,63318},
{1005,-6,-1393,"pine",3,0.77,20140},
{1113,83,-224,"bush",1,1.12,58075},
{1226,84,-116,"pine",1,0.92,4426},
{1329,-21,1623,"pine",3,0.95,62237},
{1359,-32,1712,"pine",2,0.85,16327},
{1373,-28,1692,"pine",1,0.78,4931},
{1422,-76,3238,"bush",3,1.16,18610},
{1422,-76,3256,"bush",2,1.10,23338},
{1842,153,-1655,"oak",4,0.88,26700},
{1885,165,-1784,"pine",2,0.93,26912},
{1740,74,-1815,"pine",1,0.85,54775},
{1900,43,-367,"bush",3,0.98,1921},
{1736,64,-302,"bush",1,1.15,51390},
{1946,33,-404,"pine",1,1.04,26446},
{1870,-80,2574,"pine",1,0.81,48387},
{1998,-54,2424,"oak",2,0.94,46428},
{1696,-67,2406,"pine",3,0.90,23511},
{2947,168,-3878,"bush",2,1.12,1797},
{3108,225,-3713,"pine",3,1.06,32487},
{2856,35,-3062,"bush",2,0.87,38819},
{2872,39,-3017,"bush",3,0.90,53943},
{2768,131,-1971,"pine",1,1.04,13036},
{2637,181,-1971,"bush",1,0.99,1502},
{2619,211,-1894,"bush",2,1.11,52803},
{3172,-11,-847,"pine",3,1.05,31968},
{3002,-20,-749,"pine",2,0.88,1582},
{2826,-42,-60,"bush",2,1.01,45515},
{2846,-45,-180,"bush",2,1.03,1404},
{2956,21,912,"bush",3,0.89,33993},
{3115,26,970,"bush",2,0.82,23849},
{2885,66,1548,"bush",2,1.07,43217},
{2965,91,1531,"bush",1,0.80,43997},
{3146,57,2538,"pine",1,0.88,10359},
{3018,45,2545,"bush",3,1.06,51916},
{3834,82,-3964,"bush",1,1.10,57128},
{3717,155,-3796,"bush",2,0.90,62844},
{4176,7,-2738,"bush",1,1.17,18022},
{4310,0,-2625,"bush",2,0.96,4721},
{3807,46,-1715,"pine",2,1.07,38444},
{3948,57,-1887,"bush",1,1.14,34252},
{3727,46,-1854,"bush",3,0.96,29785},
{3905,-20,-987,"bush",1,0.84,59143},
{3918,-30,-895,"bush",2,0.94,33255},
{3768,-4,-1107,"bush",2,0.76,470},
{4148,-31,122,"bush",2,0.94,47834},
{4231,-43,198,"bush",3,1.05,32282},
{4216,-29,144,"pine",3,0.98,980},
{3679,-51,939,"bush",2,0.86,5829},
{3736,-73,805,"bush",2,1.05,8965},
{3700,-16,1081,"bush",2,1.04,49827},
{3974,-10,1496,"bush",2,1.07,6429},
{3987,-45,1332,"pine",2,1.00,57104},
{4080,-61,1328,"bush",1,1.13,36327},
{3741,80,2880,"bush",2,1.02,31771},
{3635,82,2926,"bush",3,0.99,59142},
{3740,80,2917,"pine",1,0.92,30528},
{5029,1,-3408,"bush",2,1.13,14501},
{5079,-2,-3330,"bush",1,1.04,45040},
{5197,0,-3527,"oak",3,0.79,44911},
{4688,0,-2720,"bush",3,0.93,5154},
{4838,3,-2645,"bush",2,0.82,21197},
{5084,9,-1157,"pine",2,0.88,3641},
{5189,2,-1202,"bush",3,0.87,41749},
{4660,27,-232,"bush",1,1.02,63165},
{4573,53,-223,"bush",2,0.86,25340},
{4567,-78,687,"oak",2,1.09,38076},
{4694,-66,687,"pine",3,1.03,34954},
{4859,20,2470,"bush",2,0.95,7537},
{4797,16,2393,"bush",1,1.03,10702},
{4871,37,2620,"bush",2,0.93,50376},
},
},
cragspire={
name="Cragspire Highlands",
field={halfX=5400,halfZ=4400,bank=900,top=2600},
holes={
{tx=-4500,tz=-3700,cx=-1700,cz=-2100,par=4},
{tx=-1200,tz=-3300,cx=600,cz=-2600,par=3},
{tx=1300,tz=-1700,cx=3500,cz=-3400,par=4},
{tx=4700,tz=-900,cx=1100,cz=2000,par=5},
{tx=-300,tz=3300,cx=-1500,cz=2700,par=3},
{tx=-2700,tz=1100,cx=-4500,cz=-1300,par=4},
},
ponds={
{x=3300,z=1500,r=850,y=-176},
{x=216,z=2094,r=170,y=-220},
{x=-1500,z=2700,r=820,y=-180,isle=470},
{x=-450,z=-5600,r=200,y=772},
{x=-448,z=-5572,r=200,y=757},
{x=-443,z=-5516,r=200,y=668},
{x=-436,z=-5431,r=200,y=429},
{x=-427,z=-5319,r=200,y=65},
{x=-415,z=-5178,r=200,y=-172},
{x=-401,z=-5009,r=200,y=-186},
{x=-384,z=-4812,r=200,y=-195},
{x=-366,z=-4588,r=200,y=-196},
{x=-346,z=-4377,r=200,y=-196},
{x=-326,z=-4180,r=200,y=-196},
{x=-305,z=-3997,r=200,y=-196},
{x=-283,z=-3828,r=200,y=-196},
{x=-260,z=-3673,r=200,y=-196},
{x=-237,z=-3533,r=200,y=-196},
{x=-212,z=-3406,r=200,y=-202},
{x=-188,z=-3294,r=200,y=-220},
{x=-168,z=-3180,r=200,y=-241},
{x=-154,z=-3064,r=200,y=-264},
{x=-145,z=-2947,r=200,y=-288},
{x=-142,z=-2828,r=200,y=-312},
{x=-145,z=-2708,r=200,y=-329},
{x=-152,z=-2586,r=200,y=-351},
{x=-166,z=-2462,r=200,y=-379},
{x=-184,z=-2338,r=200,y=-397},
{x=-206,z=-2214,r=200,y=-412},
{x=-231,z=-2092,r=200,y=-423},
{x=-259,z=-1972,r=200,y=-432},
{x=-291,z=-1853,r=200,y=-439},
{x=-325,z=-1736,r=200,y=-446},
{x=-362,z=-1620,r=200,y=-453},
{x=-403,z=-1506,r=200,y=-461},
{x=-447,z=-1394,r=200,y=-472},
{x=-485,z=-1295,r=200,y=-483},
{x=-518,z=-1211,r=200,y=-486},
{x=-545,z=-1141,r=200,y=-486},
{x=-567,z=-1084,r=200,y=-486},
{x=-584,z=-1042,r=200,y=-486},
{x=-595,z=-1014,r=200,y=-486},
{x=-600,z=-1000,r=200,y=-486},
},
bunkers={
{x=-2100,z=-1700,r=150},
{x=-1350,z=-2500,r=120},
{x=1050,z=-2250,r=120},
{x=3050,z=-3050,r=140},
{x=3900,z=-3100,r=120},
{x=1550,z=1650,r=140},
{x=2400,z=650,r=160},
{x=-4150,z=-1000,r=120},
{x=-4850,z=-1650,r=110},
},
trees={
{-4915,1004,-3928,"pine",3,1.06,51726},
{-5196,-3,123,"birch",2,0.94,36617},
{-5109,2,189,"pine",1,1.07,61827},
{-4959,-6,860,"birch",3,0.84,14889},
{-5069,5,759,"pine",1,0.94,3871},
{-5307,-133,1976,"pine",3,0.85,36067},
{-5347,-128,1951,"pine",3,0.82,29661},
{-5280,-147,2049,"pine",3,1.09,54047},
{-5207,-260,2911,"pine",2,0.95,62273},
{-5353,-264,3014,"pine",1,1.14,62924},
{-5043,-249,2772,"pine",1,0.78,18551},
{-5272,-385,3885,"pine",1,0.91,56794},
{-5239,-379,3849,"pine",1,1.13,63219},
{-4393,-127,1696,"birch",1,0.82,308},
{-4427,-132,1809,"birch",3,0.93,27884},
{-4390,-129,1725,"pine",2,1.10,45891},
{-4271,-160,2103,"pine",2,0.97,46640},
{-4194,-179,2262,"pine",3,0.98,12610},
{-4546,-255,2782,"pine",2,1.13,34622},
{-4703,-236,2663,"pine",3,0.90,7011},
{-4276,-318,3301,"bush",2,1.07,26485},
{-4125,-294,3134,"pine",3,1.04,12902},
{-4316,-320,3293,"pine",3,0.93,14812},
{-3666,144,-2191,"birch",2,1.02,11635},
{-3806,137,-2103,"pine",1,0.98,10734},
{-3959,-141,1330,"pine",1,0.81,57207},
{-4121,-127,1281,"pine",1,0.99,32061},
{-4019,-173,2060,"pine",2,1.03,16359},
{-3846,-189,2091,"pine",2,1.07,62973},
{-3917,-176,1964,"birch",2,1.11,43019},
{-3917,-253,2872,"pine",3,1.12,57456},
{-4010,-273,3015,"pine",2,1.06,34931},
{-3917,-285,3548,"birch",2,0.93,1800},
{-3833,-270,3664,"birch",2,0.86,42050},
{-4047,-289,3911,"pine",1,1.14,1739},
{-3979,-272,4077,"pine",2,0.78,7841},
{-3169,355,-3693,"pine",3,0.80,15230},
{-3276,337,-3581,"pine",2,1.10,5529},
{-3325,120,-1610,"pine",1,0.99,52654},
{-3174,132,-1626,"pine",2,0.76,36960},
{-3164,122,-1453,"birch",3,0.83,52750},
{-3359,213,-864,"pine",3,1.10,50834},
{-3361,252,-762,"pine",2,0.88,13165},
{-3216,137,-846,"bush",2,1.06,39672},
{-3285,-233,2121,"pine",3,0.84,40973},
{-3241,-235,2122,"pine",3,1.01,32173},
{-3269,-234,2115,"pine",2,0.84,34706},
{-3099,-205,2760,"birch",1,1.14,15217},
{-3145,-223,2589,"birch",2,1.01,12362},
{-2784,375,-3972,"pine",2,1.06,64357},
{-2931,381,-4021,"pine",2,0.83,58666},
{-2703,374,-4012,"pine",2,1.07,19252},
{-2515,329,-3506,"pine",1,0.94,10238},
{-2567,336,-3557,"pine",3,0.82,18850},
{-2478,327,-3495,"pine",2,0.91,59796},
{-2436,279,-3020,"bush",3,1.16,18298},
{-2342,293,-3143,"pine",1,1.04,16959},
{-2481,270,-2968,"pine",3,0.94,586},
{-2721,147,-1504,"birch",3,0.85,37799},
{-2637,154,-1626,"pine",2,0.82,34468},
{-2565,149,-1551,"pine",1,0.90,60020},
{-2757,25,-366,"birch",2,0.90,22507},
{-2580,-27,-451,"birch",3,0.77,23615},
{-2728,37,-236,"birch",3,0.90,9619},
{-2569,-207,2179,"pine",3,0.82,32601},
{-2451,-182,2024,"pine",3,1.13,54485},
{-2526,-203,2158,"pine",1,1.08,20041},
{-2575,-177,2646,"pine",1,1.14,36604},
{-2576,-134,3455,"pine",1,1.17,19626},
{-2503,-137,3483,"pine",3,0.81,2401},
{-2629,-182,3994,"pine",2,1.16,44349},
{-2453,-205,4156,"pine",2,1.08,42476},
{-2805,-187,4012,"pine",3,0.78,44532},
{-1965,309,-3448,"pine",1,0.83,11457},
{-1800,315,-3592,"pine",3,1.01,30846},
{-1840,-209,3911,"pine",1,0.84,17856},
{-1858,-205,3865,"pine",2,0.77,6177},
{-1196,366,-3946,"pine",2,0.93,51458},
{-1275,369,-4056,"pine",2,1.10,19798},
{-1319,351,-3830,"pine",2,1.08,52031},
{-1199,-117,204,"pine",2,0.93,34039},
{-1066,-107,63,"pine",3,0.83,17176},
{-1391,-141,863,"birch",1,1.13,14794},
{-1431,-115,771,"pine",3,0.78,43329},
{-1307,-134,742,"birch",1,1.00,43201},
{-1409,-165,1387,"pine",2,1.09,14553},
{-1230,-146,1345,"bush",1,0.88,61372},
{-1513,-161,1535,"bush",1,0.94,4449},
{-766,-68,-418,"pine",3,0.96,38259},
{-703,-61,-458,"pine",1,0.93,55860},
{-731,-71,-386,"birch",2,0.95,43160},
{-930,-112,226,"pine",3,1.04,60466},
{-1021,-117,293,"pine",3,1.14,38946},
{-850,-108,329,"pine",1,0.88,4350},
{-962,-116,781,"pine",1,1.04,7744},
{-795,-87,955,"pine",1,1.12,26374},
{-729,-80,1348,"birch",1,0.94,35506},
{-739,-79,1277,"pine",3,1.11,58652},
{-785,-85,1267,"pine",2,0.80,6835},
{-669,-339,4087,"pine",2,1.07,59317},
{-628,-348,4123,"pine",2,0.89,57737},
{-609,-320,3948,"birch",1,0.89,13827},
{-30,-19,-220,"pine",2,0.82,29735},
{-5,-6,-385,"pine",3,1.10,46570},
{-304,-50,425,"pine",1,1.07,7692},
{-385,-66,320,"pine",2,0.89,42648},
{-156,-20,673,"pine",1,0.88,39790},
{-90,-19,542,"pine",2,0.93,19096},
{-19,-13,519,"pine",1,1.11,37397},
{-237,-39,1305,"pine",3,1.00,19455},
{-227,-52,1420,"pine",3,0.85,13194},
{-346,-155,2112,"bush",2,1.16,39895},
{-524,-159,2233,"pine",2,1.10,51453},
{13,448,2891,"pine",2,1.03,54061},
{168,419,3010,"birch",3,0.82,42909},
{485,318,-3884,"pine",2,1.11,39376},
{567,333,-4048,"pine",3,1.07,18471},
{619,262,-3612,"birch",3,1.18,23889},
{458,294,-3663,"birch",1,0.88,20299},
{438,83,-1625,"birch",1,0.98,52310},
{611,71,-1460,"birch",3,0.95,44535},
{381,88,-1672,"pine",3,1.05,63994},
{370,57,-1084,"pine",2,1.12,43568},
{333,57,-1094,"pine",1,0.88,17543},
{426,65,-265,"pine",3,1.04,32121},
{417,63,-308,"pine",2,0.89,47073},
{450,69,-254,"pine",3,0.80,58064},
{268,6,686,"pine",1,0.81,13901},
{146,-2,761,"pine",3,1.09,20931},
{443,-7,857,"pine",3,1.06,33228},
{368,-99,1666,"pine",1,1.04,47369},
{503,-90,1547,"pine",1,0.87,31690},
{320,348,3528,"pine",1,1.08,31635},
{394,353,3365,"pine",2,0.77,47123},
{271,-382,4135,"pine",2,1.01,15563},
{204,-373,3975,"pine",1,1.02,64420},
{1167,246,-3890,"bush",2,0.97,59665},
{1029,246,-3830,"pine",2,0.99,31356},
{1067,263,-3323,"pine",1,1.09,58552},
{978,218,-3436,"pine",3,1.10,409},
{1269,127,-1027,"pine",1,1.13,6532},
{1372,141,-1023,"birch",1,1.02,31731},
{1192,127,105,"birch",1,0.92,19456},
{1266,135,26,"pine",2,0.93,3186},
{1094,140,-55,"pine",1,0.99,9842},
{1201,-34,981,"pine",3,0.92,18335},
{1198,-43,1027,"pine",1,0.96,37241},
{1218,-35,987,"pine",1,0.94,36675},
{1044,-386,3432,"birch",1,0.89,16764},
{1138,-386,3601,"pine",3,1.08,63312},
{1084,-371,4078,"pine",1,0.94,48880},
{1172,-376,3960,"pine",2,0.81,18972},
{937,-372,4098,"pine",3,0.99,57689},
{1726,246,-4158,"birch",1,1.06,64497},
{1721,250,-4094,"pine",3,0.98,37970},
{1601,255,-4150,"birch",2,0.84,9648},
{1712,405,-3405,"birch",2,1.05,42372},
{1618,356,-3525,"pine",1,1.03,8890},
{1695,407,-3294,"pine",2,0.80,23451},
{1890,368,-2716,"birch",1,1.08,23324},
{2007,375,-2860,"birch",1,0.86,36141},
{1809,186,-1492,"birch",3,1.15,8094},
{1768,180,-1508,"pine",2,0.86,20986},
{1739,188,-979,"pine",1,0.90,19238},
{1908,208,-1154,"birch",2,1.03,18942},
{1808,197,-1061,"pine",3,1.08,32386},
{1529,161,-506,"pine",3,1.11,29746},
{1427,158,-456,"pine",2,0.83,10961},
{1648,76,358,"pine",1,0.98,57125},
{1698,51,529,"pine",2,0.93,28529},
{1805,7,820,"bush",2,0.96,35984},
{1929,-2,883,"pine",3,0.78,65321},
{1852,-264,2301,"pine",1,1.11,41998},
{1924,-276,2412,"pine",1,0.83,62386},
{1553,-269,2523,"pine",2,1.05,57158},
{1444,-289,2666,"birch",3,0.94,47148},
{1834,-306,3173,"pine",2,0.97,2032},
{1736,-319,3260,"pine",3,0.75,47303},
{1906,-367,4051,"pine",3,0.92,62385},
{1835,-361,3986,"pine",3,0.98,41035},
{2485,461,-1662,"pine",2,0.93,1340},
{2370,450,-1749,"birch",1,0.82,22387},
{2516,197,-878,"pine",3,0.94,16644},
{2365,203,-868,"pine",3,0.93,23763},
{2338,153,-331,"pine",2,0.98,45533},
{2363,162,-271,"pine",3,0.81,57741},
{2247,195,196,"pine",2,0.86,4701},
{2309,206,317,"pine",2,0.81,61055},
{2503,-260,2887,"birch",2,0.95,10248},
{2352,-268,2956,"pine",1,1.08,60267},
{2310,-328,3798,"pine",3,0.93,59063},
{2335,-326,3782,"bush",1,0.79,42262},
{2173,-327,3781,"pine",1,0.85,58616},
{3019,714,-2270,"birch",1,1.19,34283},
{3075,721,-2203,"pine",3,1.14,3864},
{3177,733,-2265,"pine",2,0.95,22359},
{2973,162,-915,"pine",1,1.12,17575},
{3008,154,-905,"birch",2,0.80,19301},
{3115,137,-847,"pine",1,0.90,20291},
{2971,122,-366,"pine",2,0.85,22638},
{2791,140,-404,"pine",1,0.79,5759},
{3092,110,-259,"pine",3,0.98,21287},
{2788,-287,3355,"pine",1,0.88,53457},
{2740,-292,3427,"pine",1,1.01,11654},
{3173,-383,4103,"pine",2,0.87,9106},
{3271,-391,4186,"pine",1,1.01,56120},
{3150,-370,3962,"birch",1,0.83,26948},
{3401,750,-4269,"pine",3,1.08,47287},
{3398,752,-4124,"birch",2,1.11,38399},
{3650,-279,3193,"birch",1,1.05,58510},
{3739,-314,3362,"pine",1,0.96,59815},
{3483,-385,4048,"pine",1,1.13,27418},
{3508,-392,4147,"pine",3,0.96,55018},
{4163,799,-4045,"birch",2,1.06,51565},
{4172,801,-4139,"birch",3,1.12,53525},
{4372,806,-3279,"pine",1,0.93,37777},
{4260,800,-3395,"pine",1,1.05,12537},
{4276,744,-2715,"birch",2,1.12,54859},
{4196,762,-2890,"bush",1,0.80,63666},
{4221,745,-2691,"pine",2,0.95,28951},
{4233,84,-1162,"pine",1,0.98,60833},
{4055,91,-1199,"pine",3,0.88,32269},
{4222,70,-1030,"pine",2,0.90,44186},
{4092,-23,311,"pine",1,1.07,14245},
{3923,-8,238,"pine",1,1.03,38863},
{4004,-364,3790,"birch",3,1.08,27313},
{4071,-342,3644,"pine",2,0.97,48840},
{4112,-344,3673,"birch",1,1.04,31643},
{4992,892,-4125,"birch",3,0.83,38499},
{4815,869,-4273,"pine",2,1.11,38985},
{4860,130,-2071,"pine",2,1.16,27760},
{4905,122,-1990,"pine",3,0.85,1884},
{4823,94,-1441,"pine",3,1.10,44664},
{4886,93,-1498,"pine",1,0.91,62813},
{4796,94,-1421,"pine",2,0.85,15306},
{4855,-26,-420,"pine",3,1.17,44276},
{4992,-18,-493,"pine",1,1.04,18843},
{4683,-18,720,"pine",2,0.84,34775},
{4845,-19,677,"pine",3,1.07,15675},
{4778,-21,631,"birch",2,0.97,49632},
{4919,-92,1675,"pine",3,1.15,6198},
{5080,-92,1635,"pine",3,1.02,55182},
{4645,-106,2133,"pine",1,1.14,48269},
{4630,-93,2196,"pine",3,1.07,61075},
{4546,-99,1980,"pine",2,0.75,45834},
{4738,-172,2908,"pine",1,1.14,33078},
{4891,-217,2902,"pine",3,1.01,15151},
{4717,-177,2953,"pine",3,0.80,56687},
{4712,-237,3175,"pine",2,0.97,30671},
{4881,-251,3155,"pine",3,0.77,28826},
{4985,-352,3995,"birch",2,0.80,22826},
{4870,-385,4166,"bush",2,1.03,60841},
{5136,-322,3830,"pine",2,0.95,821},
},
},
}
GF.COURSES=GF.COURSES or{}
GF.COURSES.cloverlinks={name="Clover Links",field=GF.FIELD,holes=GF.HOLES,ponds=GF.PONDS,
bunkers=GF.BUNKERS,trees=GF.TREES}
GF.course=nil
function GF.use_course(key)
local C=key~=nil and GF.COURSES[key]or nil
if C==nil then C,key=GF.COURSES.cloverlinks,nil end
GF.course=key
GF.FIELD,GF.HOLES,GF.PONDS,GF.BUNKERS,GF.TREES=C.field,C.holes,C.ponds,C.bunkers,C.trees
return key
end
GF.MAP_MARGIN=1500
GF.PAR_SIGN_REACH=900
function GF.par_for(len)
if len<2100 then return 3 end
if len<3600 then return 4 end
return 5
end
local function P(bP,name)
local v=type(bP)=="table"and bP[name]or nil
if type(v)~="table"then return{}end
if v.x~=nil then return{v}end
local out={}
for _,p in ipairs(v)do if type(p)=="table"and p.x~=nil then out[#out+1]=p end end
return out
end
function GF.map_course(place)
if type(place)~="table"then return nil end
local modes=OF.gamemodes
local ok,aP=pcall(modes.venue_survey,place)
if not ok or type(aP)~="table"then return nil end
local ak,aY=P(aP,"gfTee"),P(aP,"gfCup")
local n=math.min(#ak,#aY)
if n==0 then return nil end
local box=P(aP,"gfBounds")
local aq=0
if#box<2 then
box,aq={},GF.MAP_MARGIN
for k=1,n do box[#box+1]=ak[k]box[#box+1]=aY[k]end
end
local x0,x1,z0,z1=math.huge,-math.huge,math.huge,-math.huge
for _,p in ipairs(box)do
x0,x1=math.min(x0,p.x),math.max(x1,p.x)
z0,z1=math.min(z0,p.z),math.max(z1,p.z)
end
local o={x=(x0+x1)/2,y=ak[1].y,z=(z0+z1)/2}
local holes={}
for k=1,n do
local t,c=ak[k],aY[k]
local h={tx=t.x-o.x,tz=t.z-o.z,ty=t.y-o.y,cx=c.x-o.x,cz=c.z-o.z,cy=c.y-o.y}
h.par=GF.par_for(math.sqrt((h.tx-h.cx)^2+(h.tz-h.cz)^2))
holes[k]=h
end
for par=3,5 do
for _,br in ipairs(P(aP,"gfPar"..par))do
local best,a7=nil,GF.PAR_SIGN_REACH^2
for k=1,n do
local d=(ak[k].x-br.x)^2+(ak[k].z-br.z)^2
if d<a7 then best,a7=k,d end
end
if best~=nil then holes[best].par=par end
end
end
local key=OF.util.asks(OF.venues,"at")and OF.venues.at(place.level,place.area or 1)or nil
return{key=key or"map",name="",origin=o,holes=holes,ponds={},bunkers={},trees={},
field={halfX=(x1-x0)/2+aq,halfZ=(z1-z0)/2+aq,bank=0}}
end
GF.BALL_R=14
GF.CLUBS={
{key="driver",name="Driver",v=82,angle=24,spread=1.5,len=66,lie=56},
{key="iron",name="Iron",v=62,angle=30,spread=1.0,len=62,lie=61},
{key="wedge",name="Wedge",v=46,angle=50,spread=0.8,len=60,lie=63},
{key="putter",name="Putter",v=24,angle=0,spread=0.0,len=56,lie=70},
}
GF.PUTTER=4
GF.MATERIAL={gravity=2.0,bounce=0.38,roll=0.95,air=0.997,wall=0.6,touch=1,cap=120,
buoyancy=0}
GF.LIES={
tee={roll=0.95,bounce=1.0,power=1.0,wild=1.0,name="the tee"},
fairway={roll=0.95,bounce=1.0,power=1.0,wild=1.0,name="the fairway"},
fringe={roll=0.965,bounce=0.8,power=1.0,wild=1.0,name="the fringe"},
green={roll=0.982,bounce=0.6,power=1.0,wild=1.0,name="the green"},
rough={roll=0.90,bounce=0.7,power=0.82,wild=3.0,name="the rough"},
sand={roll=0.80,bounce=0.15,power=0.6,wild=4.0,name="a bunker"},
water={roll=0.80,bounce=0.1,power=0.5,wild=4.0,name="the water"},
}
GF.FEEL={
rise=34,sweet=0.08,over=0.12,address=170,standOff=46,aimRate=0x0120,portDelay=20,
catch=15,lip=26,rest=0.5,restFrames=10,longest=30*14,
holeTime=150,afterFirst=30,between=4,limitOver=4,
}
GF.POINTS={ace=10,[-3]=8,[-2]=6,[-1]=4,[0]=3,[1]=2,[2]=1}
GF.WORDS={[-3]="ALBATROSS",[-2]="EAGLE",[-1]="BIRDIE",[0]="PAR",[1]="BOGEY",[2]="DOUBLE BOGEY"}
GF.ST={REST=0,MOVING=1,HOLED=2,OUT=3}
GF.MOVE={ADDRESS=0,BACK=1,THROUGH=2,CHEER=3}
GF.KEY_HOLE="ofM_GfHole"
GF.ROW_BALL="ofGfBall"
GF.GEO={
ball={"of_gf_ball_1_geo","of_gf_ball_2_geo","of_gf_ball_3_geo","of_gf_ball_4_geo","of_gf_ball_5_geo",
"of_gf_ball_6_geo","of_gf_ball_7_geo","of_gf_ball_8_geo"},
club={"of_gf_club_driver_geo","of_gf_club_iron_geo","of_gf_club_wedge_geo","of_gf_club_putter_geo"},
}
GF.CLIP={address="of_gf_address",swing="of_gf_swing",putt="of_gf_putt",cheer="of_gf_cheer"}
GF.SWING={top=14,impact=17,length=53,puttTop=8,puttImpact=11,puttLength=33}
local S={b=nil,st=0,strokes=0,hole=0,last=nil,still=0,moving=0,club=1,aim=0,
charge=nil,aWas=false,bWas=false,zWas=false,origin=nil,others={},holeText=nil,
holeInfo=nil,sent=-999,sentText=nil,done=nil,watch=0,total=0,meterShow=nil,
swingAt=nil,power=0,said=nil,restAt=nil,ported=false,preview=nil}
GF.state=S
local H={hole=0,startAt=0,firstAt=0,nextAt=nil,published=nil,total=0}
GF.host=H
local function J()
return ag()or 0
end
local function ab()
local b9=gNetworkPlayers[0]
return b9~=nil and b9.globalIndex or 0
end
local ae={x=0,y=0,z=0}
GF.NOWHERE=ae
function GF.origin()
if S.origin~=nil then return S.origin end
local now=J()
if S.nowhereAt==now then return ae end
S.nowhereAt=now
local modes=OF.gamemodes
local here=modes.round_place~=nil and modes.round_place()or nil
local c=here~=nil and modes.surveyed(here,"gfOrigin",true)or nil
local course=here~=nil and GF.map_course(here)or nil
if c==nil and course==nil then
local np=gNetworkPlayers[0]
if np~=nil then
local mine={level=np.currLevelNum,area=np.currAreaIndex,act=np.currActNum}
c=modes.surveyed(mine,"gfOrigin",true)
course=GF.map_course(mine)
if c~=nil or course~=nil then here=mine end
end
end
if course~=nil and here~=nil then
S.origin={x=course.origin.x,y=course.origin.y,z=course.origin.z,level=here.level,
area=here.area or 1}
GF.COURSES[course.key]=course
GF.use_course(course.key)
return S.origin
end
if c==nil or here==nil then return ae end
S.origin={x=c.x or 0,y=c.y or 0,z=c.z or 0,level=here.level,area=here.area or 1}
GF.use_course(OF.util.asks(OF.venues,"at")and OF.venues.at(here.level,here.area or 1)or nil)
return S.origin
end
function GF.hole_count()
local pick=OF.gamemodes.option_now("holes")
if pick=="three"then return math.min(3,#GF.HOLES)end
return#GF.HOLES
end
local function ground(x,y,z,fallback)
local h=OF.util.optional("find_floor_height",nil,x,(y or 0)+600,z)
if type(h)~="number"or h<-10000 then return fallback end
return h
end
GF.ground=ground
function GF.tee(k)
local o,H1=GF.origin(),GF.HOLES[k]or GF.HOLES[1]
local x,z=o.x+H1.tx,o.z+H1.tz
if H1.ty~=nil then return x,ground(x,o.y+H1.ty-500,z,o.y+H1.ty),z end
return x,ground(x,o.y+(GF.FIELD.top or 600)-600,z,o.y),z
end
function GF.share_left(k,bU)
local tx,_,tz=GF.tee(k)
local cx,_,cz=GF.cup(k)
local whole=math.sqrt((tx-cx)^2+(tz-cz)^2)
if whole<1 then return 0 end
return math.max(0,math.min(100,100*(bU or 0)/whole))
end
function GF.cup(k)
local o,bs=GF.origin(),GF.HOLES[k]or GF.HOLES[1]
local x,z=o.x+bs.cx,o.z+bs.cz
if bs.cy~=nil then return x,ground(x,o.y+bs.cy-500,z,o.y+bs.cy),z end
return x,ground(x,o.y+(GF.FIELD.top or 600)-600,z,o.y),z
end
local function aZ(ca,cc,bV,bW,cF,cG)
local dx,dz=cF-bV,cG-bW
local L2=dx*dx+dz*dz
local t=0
if L2>0 then t=OF.util.clamp(((ca-bV)*dx+(cc-bW)*dz)/L2,0,1)end
local qx,qz=bV+dx*t,bW+dz*t
return math.sqrt((ca-qx)^2+(cc-qz)^2),t
end
function GF.lie_at(x,z)
local o=GF.origin()
local rx,rz=x-o.x,z-o.z
for _,bX in ipairs(GF.PONDS)do
local d2=(rx-bX.x)^2+(rz-bX.z)^2
if d2<bX.r*bX.r and(bX.isle==nil or d2>=bX.isle*bX.isle)then return"water"end
end
for _,B in ipairs(GF.BUNKERS)do
if(rx-B.x)^2+(rz-B.z)^2<B.r*B.r then return"sand"end
end
for _,h in ipairs(GF.HOLES)do
local d=math.sqrt((rx-h.cx)^2+(rz-h.cz)^2)
if d<GF.CUP.green then return"green"end
if d<GF.CUP.green+60 then return"fringe"end
if(rx-h.tx)^2+(rz-h.tz)^2<150*150 then return"tee"end
end
for k=1,#GF.HOLES do
if GF.in_fairway(k,rx,rz)then return"fairway"end
end
return"rough"
end
GF.FAIRWAY={t0=0.12,n=8}
function GF.fairway_width(k,t)
local F=GF.FAIRWAY
local f=(t-F.t0)/(1-F.t0)*F.n
local i=math.max(0,math.min(F.n-1,math.floor(f)))
local a=f-i
local w0=GF.CUP.fairway*(1+0.18*math.sin(1.9*i+2.3*(k-1)))
local w1=GF.CUP.fairway*(1+0.18*math.sin(1.9*(i+1)+2.3*(k-1)))
return w0+(w1-w0)*a
end
function GF.in_fairway(k,cd,ce)
local h=GF.HOLES[k]
local d,t=aZ(cd,ce,h.tx,h.tz,h.cx,h.cz)
local t0=GF.FAIRWAY.t0
if t>t0 then return d<GF.fairway_width(k,t)end
local cH,sz=h.tx+(h.cx-h.tx)*t0,h.tz+(h.cz-h.tz)*t0
return math.sqrt((cd-cH)^2+(ce-sz)^2)<GF.fairway_width(k,t0)
end
function GF.pond_at(x,z)
local o=GF.origin()
for _,bQ in ipairs(GF.PONDS)do
local cf=(x-o.x-bQ.x)^2+(z-o.z-bQ.z)^2
if cf<bQ.r*bQ.r and(bQ.isle==nil or cf>=bQ.isle*bQ.isle)then return bQ end
end
return nil
end
function GF.out_of_field(x,z)
local o=GF.origin()
return math.abs(x-o.x)>GF.FIELD.halfX+150 or math.abs(z-o.z)>GF.FIELD.halfZ+150
end
local function a_()
return OF.ball.new(0,0,0,GF.BALL_R)
end
function GF.ball()
if S.b==nil then S.b=a_()end
return S.b
end
function GF.tee_spot(k,cI)
local x,y,z=GF.tee(k)
local cx,_,cz=GF.cup(k)
local dx,dz=cx-x,cz-z
local d=math.max(1,math.sqrt(dx*dx+dz*dz))
local ux,uz=dx/d,dz/d
local cJ,cK=-uz,ux
local bt=(cI or 0)%16
local across=((bt%8)-3.5)*34
local back=math.floor(bt/8)*-46
local ch,ci=x+cJ*across+ux*back,z+cK*across+uz*back
return ch,ground(ch,y,ci,y)+GF.BALL_R,ci,math.floor(math.atan(ux,uz)*32768/math.pi)%65536
end
function GF.start_hole(k)
local b=GF.ball()
local x,y,z,yaw=GF.tee_spot(k,ab())
b.x,b.y,b.z,b.vx,b.vy,b.vz=x,y,z,0,0,0
b.grounded,b.turn=true,0
S.hole,S.st,S.strokes,S.still,S.moving=k,GF.ST.REST,0,0,0
S.last={x=x,y=y,z=z}
S.charge,S.done,S.said,S.swingAt=nil,nil,nil,nil
S.restAt,S.ported=J(),false
S.club=1
S.aim=yaw
local m=gMarioStates[0]
if m~=nil then
local a=yaw*math.pi/32768
m.pos.x,m.pos.z=x-math.sin(a)*160,z-math.cos(a)*160
m.pos.y=ground(m.pos.x,y,m.pos.z,y)+4
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.y=yaw
set_mario_action(m,ACT_IDLE,0)
end
GF.publish(true)
end
local aQ={}
function GF.world(lie)
local w=aQ[lie]
if w==nil then
local L=GF.LIES[lie]or GF.LIES.rough
local a8={}
for k,v in pairs(GF.MATERIAL)do a8[k]=v end
a8.roll=L.roll
a8.bounce=GF.MATERIAL.bounce*L.bounce
w={material=a8,surface="normal"}
aQ[lie]=w
end
return w
end
function GF.step()
if S.st~=GF.ST.MOVING then return nil end
local b=GF.ball()
local lie=GF.lie_at(b.x,b.z)
local ev=OF.ball.step(b,GF.world(lie))
S.moving=S.moving+1
local cx,cy,cz=GF.cup(S.hole)
local dx,dz=b.x-cx,b.z-cz
local d=math.sqrt(dx*dx+dz*dz)
local flat=math.sqrt(b.vx*b.vx+b.vz*b.vz)
local F=GF.FEEL
if d<GF.CUP.r and b.y<cy+GF.BALL_R*2.5 and(flat<F.catch or(b.vy<0 and b.y<cy+40))then
return GF.holed()
elseif d<GF.CUP.r+GF.BALL_R*0.5 and flat>=F.catch and flat<F.lip and b.y<cy+GF.BALL_R*2 then
local a=(math.random()-0.5)*2.0
local cj,sa=math.cos(a),math.sin(a)
b.vx,b.vz=(b.vx*cj-b.vz*sa)*0.5,(b.vx*sa+b.vz*cj)*0.5
OF.gamemodes.round_sound(SOUND_GENERAL_METAL_POUND or 0)
S.said="lip"
end
local bu=GF.pond_at(b.x,b.z)
local o=GF.origin()
if(bu~=nil and b.y<o.y+GF.pond_level(bu)+GF.BALL_R)or ev.water then
return GF.penalty("water")
end
if GF.out_of_field(b.x,b.z)or ev.out~=nil then return GF.penalty("out")end
if flat<F.rest and b.grounded then S.still=S.still+1 else S.still=0 end
if S.still>=F.restFrames or ev.rest or S.moving>F.longest then
b.vx,b.vy,b.vz=0,0,0
S.st,S.still=GF.ST.REST,0
S.last={x=b.x,y=b.y,z=b.z}
S.restAt,S.ported=J(),false
GF.publish(true)
GF.pickup_check()
end
return ev
end
function GF.pond_level(cE)
if cE.y~=nil then return cE.y end
local x,z=cE.x,cE.z
local base=110*math.sin(x/1700.0)*math.cos(z/1900.0)+70*math.sin((x+z)/1300.0)
+45*math.cos(x/900.0-z/1100.0)
return base-GF.POND_DEPTH
end
function GF.penalty(why)
local b=GF.ball()
S.strokes=S.strokes+1
local L=S.last
if L~=nil then b.x,b.y,b.z=L.x,L.y,L.z end
b.vx,b.vy,b.vz,b.grounded=0,0,0,true
S.st,S.still=GF.ST.REST,0
S.restAt,S.ported=J(),false
OF.gamemodes.round_sound(why=="water"and(SOUND_ACTION_UNKNOWN430 or SOUND_GENERAL_BIG_POUND or 0)
or(SOUND_MENU_CAMERA_BUZZ or 0))
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("call",OF.lang.t(why=="water"and"IN THE WATER"or"OUT OF BOUNDS"),
OF.lang.t("one stroke - played again from where it lay"),{quiet=false})
end
GF.publish(true)
GF.pickup_check()
return{penalty=why}
end
function GF.pickup_check()
local h=GF.HOLES[S.hole]
if h==nil or S.st~=GF.ST.REST then return false end
if S.strokes>=h.par+GF.FEEL.limitOver then
S.st=GF.ST.OUT
S.done={strokes=h.par+GF.FEEL.limitOver+1,points=0}
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("call",OF.lang.t("PICKED UP"),OF.lang.t("no points on this hole"),{})
end
GF.publish(true)
return true
end
return false
end
function GF.holed()
local b=GF.ball()
local cx,cL,cz=GF.cup(S.hole)
b.x,b.y,b.z,b.vx,b.vy,b.vz=cx,cL-GF.BALL_R*1.2,cz,0,0,0
S.st=GF.ST.HOLED
local h=GF.HOLES[S.hole]
local over=S.strokes-h.par
local bw=S.strokes==1 and GF.POINTS.ace or(GF.POINTS[math.max(-3,over)]or 0)
S.done={strokes=S.strokes,points=bw}
local row=gPlayerSyncTable[0]
local had=OF.util.asks(OF.util,"row_score")and OF.util.row_score(row)or 0
OF.util.publish_row(0,"ofScore",had+bw)
S.total=S.total+S.strokes
GF.publish(true)
local word=S.strokes==1 and"HOLE IN ONE"or(GF.WORDS[math.max(-3,over)]or
OF.lang.fill("+@",tostring(over)))
if OF.util.asks(OF.hud,"banner")then
OF.hud.banner("call",OF.lang.t(word),OF.lang.fill("+@ points",tostring(bw)),{})
end
OF.gamemodes.round_sound(SOUND_MENU_STAR_SOUND or SOUND_GENERAL_COIN or 0)
local m=gMarioStates[0]
if m~=nil and GF.ACT_SWING~=nil and over<=0 then
set_mario_action(m,GF.ACT_SWING,0)
m.actionState,m.actionTimer=GF.MOVE.CHEER,0
end
local c_=OF.replay
if OF.util.asks(c_,"start_point")then
local now=OF.gamemodes.since_start()
c_.start_point(0,"gfBall"..tostring(ab()),60,now+2,now+2)
end
return{holed=true}
end
local ck="%.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f %.0f"
function GF.pack()
local b=GF.ball()
return string.format(ck,S.hole,math.min(99,S.strokes),S.st,OF.util.clamp(b.x,-99999,99999),
OF.util.clamp(b.y,-99999,99999),OF.util.clamp(b.z,-99999,99999),math.floor(b.vx*10+0.5),
math.floor(b.vy*10+0.5),math.floor(b.vz*10+0.5))
end
function GF.unpack(text)
if type(text)~="string"then return nil end
local v={}
for word in string.gmatch(text,"%S+")do v[#v+1]=tonumber(word)end
if#v<9 then return nil end
for k=1,9 do
if v[k]==nil or v[k]~=v[k]or math.abs(v[k])>1000000 then return nil end
end
return{hole=math.floor(v[1]),strokes=math.floor(v[2]),st=math.floor(v[3]),x=v[4],y=v[5],z=v[6],
vx=v[7]/10,vy=v[8]/10,vz=v[9]/10}
end
function GF.publish(now)
local t=J()
local every=S.st==GF.ST.MOVING and 3 or 30
if now~=true and t-S.sent<every then return false end
local text=GF.pack()
S.sent=t
if text==S.sentText and now~=true and S.st~=GF.ST.MOVING then return false end
S.sentText=text
OF.util.publish_row(0,"ofGfBall",text)
return true
end
function GF.hole_info()
local text=gGlobalSyncTable[GF.KEY_HOLE]
if text~=S.holeText then
S.holeText=text
S.holeInfo=nil
if type(text)=="string"then
local v={}
for word in string.gmatch(text,"%S+")do v[#v+1]=tonumber(word)end
if#v>=3 and v[1]~=nil and v[2]~=nil and v[3]~=nil then
S.holeInfo={hole=math.floor(v[1]),startAt=v[2]/10,firstAt=v[3]/10}
end
end
end
return S.holeInfo
end
function GF.time_left()
local aE=GF.hole_info()
if aE==nil then return nil end
local now=OF.gamemodes.since_start()
local left=aE.startAt+GF.FEEL.holeTime-now
if aE.firstAt>0 then left=math.min(left,aE.firstAt+GF.FEEL.afterFirst-now)end
return math.max(0,left)
end
function GF.golfers()
local out={}
for _,entry in ipairs(OF.util.connected_players())do
local i=entry.localIndex
if OF.gamemodes.role(i)==GF.ROLE and OF.util.can_play(i)then
local row=gPlayerSyncTable[i]
local r=row~=nil and GF.unpack(row[GF.ROW_BALL])or nil
out[#out+1]={localIndex=i,np=entry.np,row=r}
end
end
return out
end
function GF.host_frame()
local now=OF.gamemodes.since_start()
if H.hole==0 then
H.hole,H.startAt,H.firstAt,H.nextAt=1,now,0,nil
end
local aC=GF.golfers()
local all,a9=#aC>0,false
for _,g in ipairs(aC)do
local r=g.row
local a0=r~=nil and r.hole==H.hole and(r.st==GF.ST.HOLED or r.st==GF.ST.OUT)
if r~=nil and r.hole==H.hole and r.st==GF.ST.HOLED then a9=true end
if not a0 then all=false end
end
if a9 and H.firstAt==0 then H.firstAt=now end
local aF=H.startAt+GF.FEEL.holeTime
if H.firstAt>0 then aF=math.min(aF,H.firstAt+GF.FEEL.afterFirst)end
if H.nextAt==nil and(all or now>=aF)then H.nextAt=now+GF.FEEL.between end
if H.nextAt~=nil and now>=H.nextAt then
if H.hole>=GF.hole_count()then
GF.host_finish()
return
end
H.hole,H.startAt,H.firstAt,H.nextAt=H.hole+1,now,0,nil
end
local text=string.format("%.0f %.0f %.0f",H.hole,math.floor(H.startAt*10),math.floor(H.firstAt*10))
if text~=H.published then
H.published=text
OF.util.publish("ofM_GfHole",text)
end
end
function GF.host_finish()
local best,names=OF.gamemodes.best_of(OF.gamemodes.with_role(GF.ROLE),function(entry)
local row=gPlayerSyncTable[entry.localIndex]
return OF.util.asks(OF.util,"row_score")and OF.util.row_score(row)or 0
end)
if best==nil then
OF.gamemodes.finish("Nobody finished the course.")
elseif#names>1 then
OF.gamemodes.finish((best==1 and"The course is played - a draw at 1 point."or"The course is played - a draw at @ points."),nil,best)
else
OF.gamemodes.finish("@ wins the course with @ points.",names[1],names[1],best)
end
end
GF.ACT_SWING=at_load("allocate_mario_action",
(ACT_GROUP_STATIONARY or 0)|(ACT_FLAG_STATIONARY or 0x200))
function GF.club_now()
if S.st==GF.ST.REST and S.b~=nil and GF.lie_at(S.b.x,S.b.z)=="green"then return GF.PUTTER end
return S.club
end
function GF.clip_for(m)
local bY,C,W=GF.MOVE,GF.CLIP,GF.SWING
local bZ,t=m.actionState or 0,m.actionTimer or 0
local b_=math.floor((m.actionArg or 0)/1000)
local power=((m.actionArg or 0)%1000)/100
local av=b_==GF.PUTTER
if bZ==bY.BACK then
return av and C.putt or C.swing,math.floor(power*(av and W.puttTop or W.top))
end
if bZ==bY.THROUGH then
local top=av and W.puttTop or W.top
local f=top+t
return av and C.putt or C.swing,math.min(f,(av and W.puttLength or W.length)-1)
end
if bZ==bY.CHEER then return C.cheer,math.min(t,44)end
return C.address,math.floor(J()/1)%40
end
local function ao(m)
if m==nil then return false end
m.actionTimer=(m.actionTimer or 0)+1
m.vel.x,m.vel.z,m.forwardVel=0,0,0
local name,frame=GF.clip_for(m)
if not(OF.util.asks(OF.anim,"wear")and OF.anim.wear(m,name,frame))then
OF.util.optional("set_character_animation",nil,m,CHAR_ANIM_IDLE_HEAD_CENTER)
end
local cl=m.actionState or 0
if cl==GF.MOVE.THROUGH then
local b0=math.floor((m.actionArg or 0)/1000)==GF.PUTTER
local W=GF.SWING
local through=b0 and(W.puttLength-W.puttTop)or(W.length-W.top)
if m.actionTimer>through then set_mario_action(m,ACT_IDLE,0)end
end
if cl==GF.MOVE.CHEER and m.actionTimer>46 then set_mario_action(m,ACT_IDLE,0)end
local step=perform_ground_step~=nil and perform_ground_step(m)or nil
if step==GROUND_STEP_LEFT_GROUND then set_mario_action(m,ACT_FREEFALL,0)end
return false
end
GF.act_swing=ao
if GF.ACT_SWING~=nil then at_load("hook_mario_action",GF.ACT_SWING,{every_frame=ao})end
function GF.stand_over(m)
local b=GF.ball()
local a=S.aim*math.pi/32768
local cM,cN=math.sin(a),math.cos(a)
local off=GF.FEEL.standOff
m.pos.x,m.pos.z=b.x+cN*off,b.z-cM*off
m.pos.y=ground(m.pos.x,b.y,m.pos.z,b.y)
m.faceAngle.y=(S.aim-0x4000)%65536
if m.marioObj~=nil then m.marioObj.header.gfx.angle.y=m.faceAngle.y end
end
function GF.meter_at(ba)
local cO=GF.FEEL.rise
local top=1+GF.FEEL.over
local up=cO*top
if ba<=up then return ba/cO,false end
if ba<=2*up then return(2*up-ba)/cO,false end
return 0,true
end
function GF.launch(b,power,off)
local c=GF.CLUBS[GF.club_now()]or GF.CLUBS[1]
local lie=GF.LIES[GF.lie_at(b.x,b.z)]or GF.LIES.rough
local clean=power>=1-GF.FEEL.sweet and power<=1
local over=math.max(0,power-1)
local a=S.aim*math.pi/32768+math.rad(off or 0)
local v=c.v*math.min(1,power)*lie.power*(clean and 1.03 or 1)*(1+over*0.6)
local up=math.rad(c.angle)
return math.sin(a)*v*math.cos(up),v*math.sin(up),math.cos(a)*v*math.cos(up),c,lie,clean,over
end
function GF.strike(power)
local b=GF.ball()
local c0=GF.CLUBS[GF.club_now()]or GF.CLUBS[1]
local b1=GF.LIES[GF.lie_at(b.x,b.z)]or GF.LIES.rough
local bx=power>=1-GF.FEEL.sweet and power<=1
local bb=math.max(0,power-1)
local aR=c0.spread*b1.wild*(bx and 0.5 or 1.5)*(bb>0 and 3 or 1)
local off=(math.random()*2-1)*aR+(bb>0 and aR*0.8 or 0)
local cP,vy,cQ,c,_,clean=GF.launch(b,power,off)
b.vx,b.vy,b.vz=cP,vy,cQ
if c.angle>0 then b.y=b.y+2 end
b.grounded=c.angle==0
S.st,S.moving,S.still=GF.ST.MOVING,0,0
S.strokes=S.strokes+1
S.last={x=b.x,y=b.y,z=b.z}
S.watch=J()
S.meterShow={v=power,at=J(),clean=clean}
S.preview=nil
OF.gamemodes.round_sound(c.angle==0 and(SOUND_ACTION_HIT_3 or 0)or(SOUND_ACTION_HIT_2 or SOUND_ACTION_HIT or 0))
GF.publish(true)
end
function GF.press(m,bd,bI,bJ)
local now=J()
local MV=GF.MOVE
local cm=m.actionState or 0
local ad=GF.club_now()
if cm==MV.THROUGH then
local top=ad==GF.PUTTER and GF.SWING.puttTop or GF.SWING.top
local bz=ad==GF.PUTTER and GF.SWING.puttImpact or GF.SWING.impact
if S.swingAt~=nil and(m.actionTimer or 0)>=bz-top then
GF.strike(S.power)
S.swingAt=nil
end
return"through"
end
if cm==MV.CHEER then return"cheer"end
if bI and S.charge==nil then
set_mario_action(m,ACT_IDLE,0)
return"leave"
end
if bJ and S.charge==nil and ad~=GF.PUTTER then
S.club=S.club%(#GF.CLUBS-1)+1
OF.gamemodes.round_sound(SOUND_MENU_CHANGE_SELECT or 0)
end
local cn=m.controller.stickX or 0
if math.abs(cn)>8 and S.charge==nil then
local k=cn/64
local rate=GF.FEEL.aimRate*(ad==GF.PUTTER and 0.4 or 1)
S.aim=math.floor(S.aim-k*rate)%65536
GF.stand_over(m)
end
if bd and S.charge==nil then
S.charge={at=now}
end
if S.charge~=nil then
local v,bf=GF.meter_at(now-S.charge.at)
m.actionState=MV.BACK
m.actionArg=ad*1000+math.floor(v*100)
if not bd or bf then
S.charge=nil
if bf then
m.actionState,m.actionArg=MV.ADDRESS,ad*1000
return"spent"
end
S.power=math.max(0.05,v)
S.swingAt=now
m.actionState,m.actionTimer=MV.THROUGH,0
m.actionArg=ad*1000+math.floor(v*100)
return"swing"
end
return"charge"
end
m.actionArg=ad*1000
return nil
end
local function aS(m)
if m==nil or m.playerIndex~=0 then return false end
if OF.gamemodes.current()~=GF.mode or OF.gamemodes.state()~=OF.gamemodes.ACTIVE then return false end
return OF.gamemodes.role(0)==GF.ROLE
end
local mode={
key="golf",
name="Golf",
blurb="golf for everybody at once - your own ball, hole after hole, points against par",
how="Everybody plays the same hole at once, each with their own ball.\n"
.."Once your ball stops you are taken to it, ready to swing.\n"
.."Stick aims, Z changes the club, hold A and let go to swing.\n"
.."The line shows where the ball lands at the meter's power.\n"
.."Gold at the top is the clean strike - past it, red, you slice.\n"
.."Each hole pays points against its par - most points wins.",
aims={[GF.ROLE]="Hole out in as few strokes as you can."},
aimInLine=true,
minPlayers=1,
teams=false,
maps={},
mapCourse={need={"gfTee","gfCup"},also={"gfBounds","gfPar3","gfPar4","gfPar5"}},
room={sweep={"cannons"},rules={interactions=0}},
defaultLimit=0,
music=SEQ_LEVEL_GRASS,
contract={
syncKeys={"ofM_GfHole"},
late="play",
leaves=function(aG,why)return GF.leaves(aG,why)end,
death="fake",
respawn="own",
emotes="wheel",
victory="stand",
endStats={"Points"},
controls={
{button="Stick",text="Walk to your ball - at the address: aim"},
{button="B",text="Stand over your ball / walk away"},
{button="Hold A",text="At the address: fill the meter, let go to swing"},
{button="Z",text="At the address: change the club (the putter on the green by itself)"},
},
rules="Everybody plays the same hole at once, each with their own ball. Once your ball stops you are "
.."taken to it. Aim the line, hold A and let go to swing - gold at the top is the clean strike. "
.."Each hole pays points against its par; most points after the last hole wins.",
},
options={
{key="toball",name="To your ball",
help="how a golfer gets to their ball once it has stopped",
choices={
{key="port",name="taken there",help="set at the address as soon as your ball stops"},
{key="walk",name="walk",help="walk to your ball and press B, as fast as you like"},
}},
{key="holes",name="Holes",
help="how much of the course the round plays",
choices={
{key="all",name="all of them",help="the whole course"},
{key="three",name="the first three",help="a quick round of three holes"},
}},
},
}
GF.mode=mode
function mode.setup(players)
for _,entry in ipairs(players)do
OF.gamemodes.set_role(entry.localIndex,GF.ROLE)
end
S.origin=nil
H.hole,H.startAt,H.firstAt,H.nextAt,H.published=0,0,0,nil,nil
return true
end
function mode.on_start()
S.origin,S.b,S.hole,S.st,S.strokes,S.others=nil,nil,0,GF.ST.REST,0,{}
S.charge,S.done,S.holeText,S.holeInfo,S.sent,S.sentText=nil,nil,nil,nil,-999,nil
S.total,S.meterShow,S.swingAt,S.said=0,nil,nil,nil
S.aWas,S.bWas,S.zWas=false,false,false
end
function mode.late_join(aH)
local _=aH
return GF.ROLE
end
function mode.player_done(ai)
local st
if ai==0 then
st=S.st
else
local row=gPlayerSyncTable[ai]
local r=row~=nil and GF.unpack(row[GF.ROW_BALL])or nil
st=r~=nil and r.st or nil
end
return st==GF.ST.HOLED or st==GF.ST.OUT
end
function mode.may_attack(a1,bA)
local _=a1
local _v=bA
return false
end
function GF.address(m,b2)
local b=S.b
if b==nil or GF.ACT_SWING==nil then return false end
local cx,_,cz=GF.cup(S.hole)
S.aim=math.floor(math.atan(cx-b.x,cz-b.z)*32768/math.pi)%65536
set_mario_action(m,GF.ACT_SWING,0)
m.actionState,m.actionTimer,m.actionArg=GF.MOVE.ADDRESS,0,GF.club_now()*1000
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
GF.stand_over(m)
S.ported=true
if b2 then
OF.util.optional("play_transition",nil,WARP_TRANSITION_FADE_FROM_COLOR or 0,10,0,0,0)
GF.camera_snap()
end
return true
end
function GF.port_due(m)
if OF.gamemodes.option_now("toball")=="walk"then return false end
if S.ported or S.st~=GF.ST.REST or S.b==nil or S.restAt==nil then return false end
if J()-S.restAt<GF.FEEL.portDelay then return false end
if not OF.util.can_play(0)or(m.health or 0x880)<0x100 then return false end
return true
end
function mode.before_mario_update(m)
if not aS(m)or m.controller==nil then return end
if OF.util.menu_has_screen()then return end
if OF.util.asks(OF.replay,"hold_mario")and OF.replay.hold_mario(m)then return end
local A,B,Z=A_BUTTON or 0x8000,B_BUTTON or 0x4000,Z_TRIG or 0x2000
local a2=m.controller.buttonDown or 0
local bg,bh,bi=OF.util.has_flag(a2,A),OF.util.has_flag(a2,B),OF.util.has_flag(a2,Z)
local bj,bK=bh and not S.bWas,bi and not S.zWas
S.aWas,S.bWas,S.zWas=bg,bh,bi
if GF.ACT_SWING~=nil and m.action==GF.ACT_SWING then
GF.press(m,bg,bj,bK)
if OF.util.asks(OF.input,"take")then
OF.input.take(m,A)
OF.input.take(m,B)
OF.input.take(m,Z)
end
m.controller.stickX,m.controller.stickY,m.controller.stickMag=0,0,0
return
end
if GF.port_due(m)then
GF.address(m,true)
return
end
if bj and S.st==GF.ST.REST and S.b~=nil and GF.ACT_SWING~=nil then
local b=S.b
local d=math.sqrt((m.pos.x-b.x)^2+(m.pos.z-b.z)^2)
if d<GF.FEEL.address and math.abs(m.pos.y-b.y)<200 then
GF.address(m,false)
if OF.util.asks(OF.input,"take")then OF.input.take(m,B)end
end
end
end
function mode.scenery()
local aI=OF.gamemodes.state()
if aI~=OF.gamemodes.ACTIVE and aI~=OF.gamemodes.COUNTDOWN then
GF.unghost_all()
return
end
if aI==OF.gamemodes.ACTIVE then
local a3=GF.hole_info()
if a3~=nil and OF.gamemodes.role(0)==GF.ROLE and a3.hole~=S.hole and GF.origin().level~=nil then
GF.start_hole(a3.hole)
end
GF.step()
GF.publish(false)
GF.camera()
end
GF.draw()
end
function mode.update()
end
local G=nil
function GF.camera_snap()G=nil end
function GF.camera_at(bR)if bR~=nil then G=bR end return G end
local function put(v,x,y,z)
if v~=nil then v.x,v.y,v.z=x,y,z end
end
function GF.camera()
local m=gMarioStates[0]
local s=gLakituState
if m==nil or s==nil or S.b==nil then return false end
if(OF.util.asks(OF.replay,"holds_camera")and OF.replay.holds_camera())
or(OF.util.asks(OF.spectate,"is_spectating")and OF.spectate.is_spectating(0))then
G=nil
return false
end
local b=S.b
local px,py,pz,fx,fy,fz
local aJ=GF.ACT_SWING~=nil and m.action==GF.ACT_SWING and(m.actionState or 0)~=GF.MOVE.CHEER
local bB=S.st==GF.ST.MOVING and J()-S.watch<30*5
if aJ and S.st~=GF.ST.MOVING then
local a=S.aim*math.pi/32768
local co,cp=math.sin(a),math.cos(a)
px,py,pz=b.x-co*360,b.y+250,b.z-cp*360
fx,fy,fz=b.x+co*640,b.y-20,b.z+cp*640
elseif bB then
local vx,vz=b.vx,b.vz
local v=math.sqrt(vx*vx+vz*vz)
if v<1 then
local a=S.aim*math.pi/32768
vx,vz,v=math.sin(a),math.cos(a),1
end
px,py,pz=b.x-vx/v*520,b.y+230,b.z-vz/v*520
fx,fy,fz=b.x,b.y,b.z
else
if G~=nil then
G=nil
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0.3,0.3,0.8,0.3
end
return false
end
if G==nil then
G={px=px,py=py,pz=pz,fx=fx,fy=fy,fz=fz}
else
local k,kf=0.18,0.35
G.px,G.py,G.pz=G.px+(px-G.px)*k,G.py+(py-G.py)*k,G.pz+(pz-G.pz)*k
G.fx,G.fy,G.fz=G.fx+(fx-G.fx)*kf,G.fy+(fy-G.fy)*kf,G.fz+(fz-G.fz)*kf
end
local gy=ground(G.px,G.py,G.pz,G.py-100)
if G.py<gy+60 then G.py=gy+60 end
put(s.pos,G.px,G.py,G.pz)
put(s.curPos,G.px,G.py,G.pz)
put(s.goalPos,G.px,G.py,G.pz)
put(s.focus,G.fx,G.fy,G.fz)
put(s.curFocus,G.fx,G.fy,G.fz)
put(s.goalFocus,G.fx,G.fy,G.fz)
s.posHSpeed,s.posVSpeed,s.focHSpeed,s.focVSpeed=0,0,0,0
return true
end
local aw={}
local function X(geo)
local al=aw[geo]
if al==nil then
al=false
if OF.util.optional("mod_file_exists",false,"actors/"..geo..".bin")then
local id=OF.util.optional("smlua_model_util_get_id",nil,geo)
if type(id)=="number"and id~=E_MODEL_ERROR_MODEL then al=id end
end
aw[geo]=al
end
return al~=false and al or nil
end
GF.model_of=X
local function aj(cq,x,y,z)
local model=X(GF.GEO.ball[(cq%8)+1])
if model==nil then return nil end
return OF.gamemodes.show_token("gfBall"..tostring(cq),model,{x=x,y=y,z=z})
end
function GF.place_club(m,token,bC)
if OF.icehockey~=nil and type(OF.icehockey.place_stick)=="function"then
local C=GF.CLUBS[bC]or GF.CLUBS[1]
local cR=m.actionState or 0
local cs=cR==GF.MOVE.ADDRESS or bC==GF.PUTTER
local a=m.faceAngle.y or 0
local cS,cT=m.pos.x+sins(a)*GF.FEEL.standOff,m.pos.z+coss(a)*GF.FEEL.standOff
local floor=ground(cS,m.pos.y,cT,m.pos.y)
return OF.icehockey.place_stick(m,token,{pin=cs,floor=floor,len=C.len,lie=C.lie,lift=0.3})
end
return false
end
GF.FLAG={scale=0.5,sink=14}
function GF.draw_flags()
local modes=OF.gamemodes
local o=GF.origin()
for k=1,#GF.HOLES do
local name="gfFlag"..tostring(k)
if o.level~=nil and k<=GF.hole_count()then
local x,y,z=GF.cup(k)
local t=modes.mark_flag(name,{x=x,y=y-GF.FLAG.sink,z=z},nil,"yellow")
if t~=nil then OF.util.optional("obj_scale",nil,t,GF.FLAG.scale)end
else
modes.hide_token(name)
end
end
end
GF.TREE_FADE={near=420,lane=190}
S.trees=nil
local function ax(row,b3)
return string.format("of_gf_tree_%s%.0f_%sgeo",row[4],row[5],b3 and"fade_"or"")
end
function GF.drop_trees()
if S.trees==nil then return end
for _,t in ipairs(S.trees)do
if OF.util.owns(t.o)then OF.util.optional("obj_mark_for_deletion",nil,t.o)end
end
S.trees=nil
end
function GF.draw_trees()
local o=GF.origin()
local ct=gNetworkPlayers[0]
if o==ae or o.level==nil or ct==nil or ct.currLevelNum~=o.level then
if S.trees~=nil then GF.drop_trees()end
return
end
if S.trees~=nil and S.trees[1]~=nil and not OF.util.owns(S.trees[1].o)then S.trees=nil end
if S.trees==nil then
S.trees={}
for _,row in ipairs(GF.TREES)do
local model=X(ax(row,false))
if model~=nil then
local x,y,z=o.x+row[1],o.y+row[2],o.z+row[3]
local size,yaw=row[6],row[7]
local bS=OF.slots.spawn_non_sync(id_bhvStaticObject,model,x,y,z,function(it)
it.oFaceAngleYaw,it.oMoveAngleYaw=yaw,yaw
OF.util.optional("obj_scale",nil,it,size)
end)
if bS~=nil then
S.trees[#S.trees+1]={o=bS,row=row,x=x,z=z,size=size,fade=false}
end
end
end
if#S.trees==0 then return end
end
local bk=gLakituState
local m=gMarioStates[0]
if bk==nil or bk.pos==nil or m==nil then return end
local cu,ez=bk.pos.x,bk.pos.z
local lx,lz=m.pos.x-cu,m.pos.z-ez
local ll=lx*lx+lz*lz
local F=GF.TREE_FADE
for _,t in ipairs(S.trees)do
local dx,dz=t.x-cu,t.z-ez
local near=F.near*t.size
local ay=dx*dx+dz*dz<near*near
if not ay and ll>1 then
local u=(dx*lx+dz*lz)/ll
if u>0 and u<1 then
local cv,cw=dx-lx*u,dz-lz*u
local bD=F.lane*t.size
ay=cv*cv+cw*cw<bD*bD
end
end
if ay~=t.fade and OF.util.owns(t.o)then
local model=X(ax(t.row,ay))
if model~=nil then
OF.slots.set_model(t.o,model)
t.fade=ay
end
end
end
end
GF.GHOST_JUMP=300
local U,R,am={},{},{}
function GF.ghost_others(list)
local GL=OF.ghostlook
if GL==nil or GL.wear_body==nil then return false end
local want={}
for _,g in ipairs(list or{})do
local i=g.localIndex
local m=i~=nil and i~=0 and gMarioStates[i]or nil
local o=m~=nil and m.marioObj or nil
if o~=nil and OF.gamemodes.in_place_room(GF.origin(),i)then
want[i]=true
if R[i]==nil then R[i]=o.hookRender or 0 end
o.hookRender=1
GL.wear_body(i,true)
local at=am[i]
if at~=nil and U[i]and(m.pos.x-at.x)^2+(m.pos.z-at.z)^2>GF.GHOST_JUMP^2 then
GL.vanish_at(at.x,at.y,at.z)
GL.vanish_at(m.pos.x,m.pos.y,m.pos.z)
end
am[i]={x=m.pos.x,y=m.pos.y,z=m.pos.z}
U[i]=true
end
end
for i in pairs(U)do
if not want[i]then GF.unghost(i)end
end
return true
end
function GF.unghost(i)
local b4=OF.ghostlook
if b4~=nil and b4.wear_body~=nil then b4.wear_body(i,false)end
local m=gMarioStates[i]
if m~=nil and m.marioObj~=nil and R[i]~=nil then m.marioObj.hookRender=R[i]end
U[i],R[i],am[i]=nil,nil,nil
end
function GF.unghost_all()
for i in pairs(U)do GF.unghost(i)end
end
GF.ghosted=U
function GF.draw()
local mine=ab()
local a4,az={},{}
GF.draw_flags()
GF.draw_trees()
if S.b~=nil and S.st~=GF.ST.OUT then
local b=S.b
local t=aj(mine,b.x,b.y,b.z)
if t~=nil then
local flat=math.sqrt((b.vx or 0)^2+(b.vz or 0)^2)
if flat>0.5 then S.ballYaw=math.floor(math.atan(b.vx,b.vz)*32768/math.pi)%65536 end
t.oFaceAngleYaw=S.ballYaw or 0
t.oFaceAnglePitch=math.floor((b.turn or 0)*32768/math.pi)%65536
a4[mine]=true
end
end
local now=J()
local aD=GF.golfers()
GF.ghost_others(aD)
for _,g in ipairs(aD)do
local gi=g.np~=nil and g.np.globalIndex or nil
if gi~=nil and gi~=mine and g.row~=nil and g.row.hole==S.hole and g.row.st~=GF.ST.OUT then
local r=g.row
local aT=S.others[gi]
local key=string.format("%.0f %.0f %.0f %.0f",r.x,r.y,r.z,r.st)
if aT==nil or aT.key~=key then
aT={key=key,at=now,x=r.x,y=r.y,z=r.z}
S.others[gi]=aT
end
local bE=math.min(6,now-aT.at)
local x,y,z=r.x,r.y,r.z
if r.st==GF.ST.MOVING then x,y,z=x+r.vx*bE,y+r.vy*bE,z+r.vz*bE end
if aj(gi,x,y,z)~=nil then a4[gi]=true end
end
local m=gMarioStates[g.localIndex]
local bl="gfClub"..tostring(gi or 0)
if m~=nil and GF.ACT_SWING~=nil and m.action==GF.ACT_SWING and gi~=nil
and OF.gamemodes.in_place_room(GF.origin(),g.localIndex)then
az[gi]=true
local bF=math.max(1,math.min(#GF.CLUBS,math.floor((m.actionArg or 0)/1000)))
local model=X(GF.GEO.club[bF])
local t=model~=nil and OF.gamemodes.show_token(bl,model,{x=m.pos.x,y=m.pos.y,z=m.pos.z})or nil
if t~=nil then GF.place_club(m,t,bF)end
else
OF.gamemodes.hide_token(bl)
end
end
for k=0,15 do
if not a4[k]then OF.gamemodes.hide_token("gfBall"..tostring(k))end
if not az[k]then OF.gamemodes.hide_token("gfClub"..tostring(k))end
end
end
function mode.host_update()
if OF.gamemodes.state()==OF.gamemodes.ACTIVE then GF.host_frame()end
end
function mode.on_timeout()
GF.host_finish()
end
local O={at=nil,holes=nil}
local function aB()
local modes=OF.gamemodes
local here=modes.round_place~=nil and modes.round_place()or nil
if here==nil then
local bL=gNetworkPlayers[0]
if bL~=nil then here={level=bL.currLevelNum,area=bL.currAreaIndex,act=bL.currActNum}end
end
if here==nil then return GF.COURSES.cloverlinks.holes end
local at=tostring(here.level)..":"..tostring(here.area or 1)..":"..tostring(here.act or 0)
if O.at==at and O.holes~=nil then return O.holes end
local course=GF.map_course(here)
if course~=nil then
O.at,O.holes=at,course.holes
return course.holes
end
local key=OF.util.asks(OF.venues,"at")and OF.venues.at(here.level,here.area or 1)or nil
local C=key~=nil and GF.COURSES[key]or nil
return(C or GF.COURSES.cloverlinks).holes
end
function mode.terms()
local holes=aB()
local three=OF.gamemodes.option_showing(mode.key,"holes")=="three"
local n=three and math.min(3,#holes)or#holes
local par=0
for k=1,n do par=par+(holes[k].par or 4)end
if three then return OF.lang.fill("the first three holes, par @",tostring(par))end
return OF.lang.fill("all @ holes, par @",tostring(n),tostring(par))
end
function mode.standing(aK)
if not OF.util.can_play(aK)then return"AWAY"end
return nil
end
function GF.leaves(T,why)
local _=why
local bM=T~=nil and gNetworkPlayers[T]or nil
if bM~=nil then
S.others[bM.globalIndex]=nil
OF.gamemodes.hide_token("gfBall"..tostring(bM.globalIndex))
OF.gamemodes.hide_token("gfClub"..tostring(bM.globalIndex))
end
if T~=nil then GF.unghost(T)end
return true
end
function mode.end_stat(key,aL)
if key~="Points"then return nil end
return OF.util.row_score(gPlayerSyncTable[aL])
end
function mode.pauseControls()
return{
{"move","Walk to your ball - at the address: aim"},
{"attack","Stand over your ball / walk away"},
{"jump","At the address: hold to fill the meter, let go to swing"},
{"crouch","At the address: change the club"},
{"camera","Camera"},
}
end
function mode.targets(bG)
local _=bG
if S.hole==0 or GF.origin().level==nil then return nil end
local cx,cU,cz=GF.cup(S.hole)
local out={{id="cup",pos={x=cx,y=cU+240,z=cz},label=OF.lang.fill("Hole @",tostring(S.hole)),
tone="target",priority=70,compass="offscreen"}}
if S.b~=nil and S.st==GF.ST.REST then
out[#out+1]={id="myball",pos={x=S.b.x,y=S.b.y+30,z=S.b.z},label="Your ball",
tone="self",priority=80,compass="offscreen"}
end
return out
end
GF.PREVIEW={marks={0.25,0.5,0.75,1.0},steps=160,dot=2,quant=0.02,width=3}
local N={key=nil,runs={}}
function GF.preview(power)
local b=S.b
if b==nil then return nil end
local q=GF.PREVIEW.quant
local p=math.floor(power/q+0.5)*q
local key=string.format("%.0f %.0f %.0f %.0f %.0f",S.aim,GF.club_now(),b.x,b.y,b.z)
if N.key~=key then N.key,N.runs=key,{}end
local run=N.runs[p]
if run~=nil then return run end
local c=OF.ball.new(b.x,b.y,b.z,b.radius)
c.turn=0
local cV,cW,cX,aM=GF.launch(c,math.max(0.02,p),0)
c.vx,c.vy,c.vz=cV,cW,cX
if aM.angle>0 then c.y=c.y+2 end
c.grounded=aM.angle==0
local aU,a5,rest,aN={{x=c.x,y=c.y,z=c.z}},nil,nil,nil
local ap,aV=0,aM.angle>0
local cx,cY,cz=GF.cup(S.hole)
for k=1,GF.PREVIEW.steps do
local b5=OF.ball.step(c,GF.world(GF.lie_at(c.x,c.z)))
if k%GF.PREVIEW.dot==0 then aU[#aU+1]={x=c.x,y=c.y,z=c.z}end
if aV and c.grounded and a5==nil then
a5={x=c.x,y=c.y,z=c.z}
aV=false
end
local bH=GF.pond_at(c.x,c.z)
local o=GF.origin()
if(bH~=nil and c.y<o.y+GF.pond_level(bH)+GF.BALL_R)or b5.water then aN="water"break end
if GF.out_of_field(c.x,c.z)or b5.out~=nil then aN="out"break end
if(c.x-cx)^2+(c.z-cz)^2<GF.CUP.r^2 and c.y<cY+GF.BALL_R*2.5 then aN="cup"break end
local flat=math.sqrt(c.vx*c.vx+c.vz*c.vz)
if flat<GF.FEEL.rest and c.grounded then ap=ap+1 else ap=0 end
if ap>=GF.FEEL.restFrames or b5.rest then break end
end
rest={x=c.x,y=c.y,z=c.z}
aU[#aU+1]=rest
run={pts=aU,land=a5 or rest,rest=rest,fate=aN,putt=aM.angle==0}
N.runs[p]=run
return run
end
function GF.forget_preview()N.key,N.runs=nil,{}end
local function aa()
local m=gMarioStates[0]
return m~=nil and GF.ACT_SWING~=nil and m.action==GF.ACT_SWING and S.st==GF.ST.REST
and((m.actionState or 0)==GF.MOVE.ADDRESS or(m.actionState or 0)==GF.MOVE.BACK)
end
function GF.draw_aim()
if not aa()or S.b==nil then return false end
local aW=OF.util
if not aW.asks(aW,"world_ring")or not aW.asks(aW,"world_line")then return false end
local now=J()
local ah=S.charge~=nil
local power=ah and GF.meter_at(now-S.charge.at)or 1
local run=GF.preview(power)
if run==nil then return false end
for _,mk in ipairs(GF.PREVIEW.marks)do
local r=GF.preview(mk)
if r~=nil then
local at=r.putt and r.rest or r.land
aW.zone_ring({x=at.x,y=at.y+1-GF.BALL_R,z=at.z},16,16,2,255,255,255,150)
end
end
local over=power>1
local cr,cg,cb=255,222,90
if over then cr,cg,cb=255,92,72 elseif run.fate=="water"or run.fate=="out"then cr,cg,cb=255,140,90 end
local aX=run.pts
local bn=ah and 235 or 150
local ex,ey,cA,cB,cC,cD
if aW.asks(aW,"view_axis")then ex,ey,cA,cB,cC,cD=aW.view_axis()end
if ex~=nil and aW.asks(aW,"stroke_screen")and aW.asks(aW,"project_seen")then
local w=GF.PREVIEW.width
local bN,py,pd
for k=1,#aX do
local q=aX[k]
local d=(q.x-ex)*cB+(q.y-ey)*cC+(q.z-cA)*cD
local sx,sy
if d>0 then sx,sy=aW.project_seen(nil,q.x,q.y,q.z)end
if sx~=nil then
if bN~=nil then
aW.stroke_screen(nil,pd,d,bN,py,sx,sy,w,cr,cg,cb,bn)
djui_hud_render_rect(sx-w*0.5,sy-w*0.5,w,w)
end
bN,py,pd=sx,sy,d
else
bN,py,pd=nil,nil,nil
end
end
else
for k=1,#aX-1 do
local a,b=aX[k],aX[k+1]
if a~=nil and b~=nil then aW.world_line(a,b,GF.PREVIEW.width,cr,cg,cb,bn)end
end
end
local a6,rest=run.land,run.rest
if not run.putt then
aW.zone_ring({x=a6.x,y=a6.y+1-GF.BALL_R,z=a6.z},26,24,3,cr,cg,cb,230)
end
aW.zone_ring({x=rest.x,y=rest.y+1-GF.BALL_R,z=rest.z},run.putt and 22 or 46,28,3,255,255,255,
ah and 220 or 140)
return true
end
GF.METER={w=180,h=8,x=0.60,y=0.84}
function GF.draw_meter()
local bo=OF.hud
if bo==nil or not OF.util.asks(bo,"labelled_bar")then return end
local now=J()
local v,after,clean=nil,nil,false
if S.charge~=nil then
v=GF.meter_at(now-S.charge.at)
elseif S.meterShow~=nil and now-S.meterShow.at<30 then
v,after,clean=S.meterShow.v,now-S.meterShow.at,S.meterShow.clean
end
local aO=aa()
if v==nil and not aO then return end
v=v or 0
local top=1+GF.FEEL.over
local sw,sh=bo.screen()
local M=GF.METER
local x,y=math.floor(sw*M.x),math.floor(sh*M.y)
if OF.util.roundMeterCorner and OF.util.asks(OF.util,"round_meter_box")then
local left=OF.util.round_meter_box(sw,sh)
local bT=math.ceil(6*sh/240)
if x+M.w>left-bT then x=math.floor(left-bT-M.w)end
end
local bO=after~=nil and math.floor(255*(1-after/30))or 255
local b6=v>1 and"bad"or((v>=1-GF.FEEL.sweet)and"accent"or"target")
local b7=GF.CLUBS[GF.club_now()]or GF.CLUBS[1]
local aA=nil
if after~=nil then
aA=OF.lang.t(v>1 and"SLICED"or(clean and"CLEAN"or(v>0.6 and"GOOD"or"SHORT")))
else
aA=string.format("%.0f%%",math.floor(v*100+0.5))
end
local bp={}
for k,cZ in ipairs(GF.PREVIEW.marks)do bp[k]=cZ/top end
bo.labelled_bar(x,y,M.w,v/top,b6,OF.lang.t(b7.name),{h=M.h,alpha=bO,figure=aA,
marks=bp,bands={{(1-GF.FEEL.sweet)/top,1/top,"accent"},{1/top,1,"bad"}}})
end
function GF.draw_prompt()
local bq=OF.hud
if bq==nil or not OF.util.asks(bq,"prompt")then return end
local m=gMarioStates[0]
if m==nil or S.st~=GF.ST.REST or S.b==nil then return end
if aa()then
if S.charge==nil then bq.prompt("jump",OF.lang.t("Hold to swing"))end
return
end
local d=math.sqrt((m.pos.x-S.b.x)^2+(m.pos.z-S.b.z)^2)
if d<GF.FEEL.address then bq.prompt("attack",OF.lang.t("Address the ball"))end
end
function mode.hud()
GF.draw_aim()
GF.draw_meter()
GF.draw_prompt()
if S.hole==0 or not OF.util.asks(OF.hud,"state_line")then return end
local h=GF.HOLES[S.hole]
if h==nil then return end
local left=GF.time_left()
local text
if S.st==GF.ST.HOLED or S.st==GF.ST.OUT then
text=OF.lang.fill("Hole @ done - waiting for the others (@ s)",tostring(S.hole),
string.format("%.0f",left or 0))
else
local lie=S.b~=nil and(GF.LIES[GF.lie_at(S.b.x,S.b.z)]or GF.LIES.rough).name or""
local cx,_,cz=GF.cup(S.hole)
local b8=S.b~=nil and math.sqrt((S.b.x-cx)^2+(S.b.z-cz)^2)or 0
text=OF.lang.fill("Hole @ - par @",tostring(S.hole),tostring(h.par)).." - "
..OF.lang.fill("stroke @ - @",tostring(S.strokes+1),lie).." - "
..OF.lang.fill("@% of the hole to go - @ s",string.format("%.0f",GF.share_left(S.hole,b8)),
string.format("%.0f",left or 0))
end
OF.hud.state_line("golf",text,{prio=60,tone="accent"})
end
function mode.cleanup()
GF.unghost_all()
for k=0,15 do
OF.gamemodes.hide_token("gfBall"..tostring(k))
OF.gamemodes.hide_token("gfClub"..tostring(k))
end
for k=1,#GF.HOLES do OF.gamemodes.hide_token("gfFlag"..tostring(k))end
GF.forget_preview()
GF.drop_trees()
S.b,S.origin,S.hole,S.charge,S.done,S.others=nil,nil,0,nil,nil,{}
local lk=gLakituState
if G~=nil and lk~=nil then
lk.posHSpeed,lk.posVSpeed,lk.focHSpeed,lk.focVSpeed=0.3,0.3,0.8,0.3
end
G=nil
local m=OF.groups.was_in("MODE")and gMarioStates[0]or nil
if m~=nil and GF.ACT_SWING~=nil and m.action==GF.ACT_SWING then set_mario_action(m,ACT_IDLE,0)end
OF.util.publish_row(0,"ofGfBall","")
if OF.util.is_host()then
OF.util.publish("ofM_GfHole",nil)
H.hole,H.published=0,nil
end
return true
end
function mode.death_place(from)
local _=from
if S.last~=nil then return{x=S.last.x,y=S.last.y+20,z=S.last.z}end
return nil
end
OF.gamemodes.register(mode)
