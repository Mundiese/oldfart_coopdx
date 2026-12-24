OF=OF or{}
OF.foes=OF.foes or{}
OF.foes.RIGS=OF.foes.RIGS or{}
OF.foes.CLIPS=OF.foes.CLIPS or{}
OF.foes.RIGS.knight=[[
root    -       0    0    0
hips    root    0  540    0
chest   hips    0  100    0
head    chest   0  265    8
armR    chest -170  220    0
foreR   armR   -8 -210    0
handR   foreR  -4 -200    0
sword   handR   0  -40    6
armL    chest  170  220    0
foreL   armL    8 -210    0
handL   foreL   4 -200    0
cape1   chest   0  240  -95
cape2   cape1   0 -280  -23
thighR  hips  -85  -20    0
shinR   thighR -5 -235    0
footR   shinR  -2 -233    0
thighL  hips   85  -20    0
shinL   thighL  5 -235    0
footL   shinL   2 -233    0
]]
OF.foes.CLIPS.knight={
{"idle",60,true,[[
 0: @ 0 -10 0 | chest 4 0 0 | head -2 0 0 | armR -18 0 -10 | foreR -48 0 0 | sword 100 -8 0 | armL -8 0 8 | foreL -28 0 0 | thighR -12 0 -6 | shinR 22 0 0 | footR -10 0 6 | thighL -12 0 6 | shinL 22 0 0 | footL -10 0 -6 | cape1 4 0 0 | cape2 4 0 0
30: @ 0 -14 0 | chest 7 0 0 | head -4 0 0 | armR -20 0 -11 | foreR -50 0 0 | sword 102 -8 0 | armL -10 0 9 | foreL -30 0 0 | thighR -14 0 -6 | shinR 26 0 0 | footR -12 0 6 | thighL -14 0 6 | shinL 26 0 0 | footL -12 0 -6 | cape1 6 0 0 | cape2 8 0 0
]]},
{"walk",48,true,[[
 0: *idle | @ 0 -16 0 | hips 0 6 0 | chest 4 -6 0 | armL -22 0 8 | thighR -26 0 -4 | shinR 10 0 0 | footR 16 0 4 | thighL 20 0 4 | shinL 26 0 0 | footL -6 0 -4 | cape2 12 0 0
12: @ 0 -2 0 | thighR -6 0 -4 | shinR 12 0 0 | footR -6 0 4 | thighL -10 0 4 | shinL 56 0 0 | footL -18 0 -4 | cape2 4 0 0
24: @ 0 -16 0 | hips 0 -6 0 | chest 4 6 0 | armL 8 0 8 | thighR 20 0 -4 | shinR 26 0 0 | footR -6 0 4 | thighL -26 0 4 | shinL 10 0 0 | footL 16 0 -4 | cape2 12 0 0
36: @ 0 -2 0 | thighR -10 0 -4 | shinR 56 0 0 | footR -18 0 4 | thighL -6 0 4 | shinL 12 0 0 | footL -6 0 -4 | cape2 4 0 0
]]},
{"swing1",56,false,[[
 0: *idle
20<: @ 0 -20 0 | hips 0 -20 0 | chest -6 -40 0 | head 0 30 0 | armR -150 0 -40 | foreR -60 0 0 | sword 60 0 0 | armL -40 0 20 | foreL -40 0 0 | thighR -10 0 -10 | shinR 30 0 0 | footR -10 0 10 | thighL -24 0 10 | shinL 30 0 0 | footL 0 0 -10 | cape1 -4 0 0 | cape2 -10 0 0
26>: @ 0 -40 30 | hips 0 25 0 | chest 26 45 0 | head -10 -30 0 | armR -70 0 50 | foreR -10 0 0 | sword 20 0 0 | armL -10 0 30 | foreL -30 0 0 | thighR -50 0 -10 | shinR 50 0 0 | footR 0 0 10 | thighL 20 0 10 | shinL 30 0 0 | footL -40 0 -10 | cape1 -8 0 0 | cape2 14 0 0
40: @ 0 -38 30 | chest 24 40 0 | armR -66 0 48
56: *idle
]]},
{"swing2",46,false,[[
 0: @ 0 -40 30 | hips 0 25 0 | chest 26 45 0 | head -10 -30 0 | armR -70 0 50 | foreR -10 0 0 | sword 20 0 0 | armL -10 0 30 | foreL -30 0 0 | thighR -50 0 -10 | shinR 50 0 0 | footR 0 0 10 | thighL 20 0 10 | shinL 30 0 0 | footL -40 0 -10 | cape1 20 0 0 | cape2 30 0 0
12<: @ 0 -30 20 | hips 0 30 0 | chest 10 60 0 | head 0 -20 0 | armR -110 0 70 | foreR -40 0 0 | sword 60 0 0 | armL -20 0 30
18>: @ 0 -44 50 | hips 0 -25 0 | chest 22 -45 0 | head -6 30 0 | armR -60 0 -70 | foreR -10 0 0 | sword 20 0 0 | armL -30 0 20 | thighR 20 0 -10 | shinR 30 0 0 | footR -40 0 10 | thighL -50 0 10 | shinL 50 0 0 | footL 0 0 -10 | cape1 10 0 0 | cape2 -20 0 0
30: @ 0 -40 50 | chest 20 -40 0 | armR -62 0 -64
46: *idle
]]},
{"swing3",64,false,[[
 0: *idle
30<: @ 0 0 0 | chest -14 0 0 | head -10 0 0 | armR -175 0 -10 | foreR -40 0 0 | sword 40 0 0 | armL -170 0 -24 | foreL -40 0 0 | thighR -10 0 -6 | shinR 10 0 0 | footR 0 0 6 | thighL -30 0 6 | shinL 20 0 0 | footL 10 0 -6 | cape1 -10 0 0 | cape2 -20 0 0
36>: @ 0 -70 40 | chest 50 0 0 | head 10 0 0 | armR -80 0 -10 | foreR -10 0 0 | sword 10 0 0 | armL -80 0 -30 | foreL -10 0 0 | thighR -60 0 -6 | shinR 70 0 0 | footR -10 0 6 | thighL 20 0 6 | shinL 40 0 0 | footL -50 0 -6 | cape1 -42 0 0 | cape2 10 0 0
50: @ 0 -66 40 | chest 46 0 0
64: *idle
]]},
{"thrust",60,false,[[
 0: *idle
24<: @ 0 -30 -20 | hips 0 -30 0 | chest 0 -40 0 | head 0 30 0 | armR -60 0 -30 | foreR -80 0 0 | sword 140 0 0 | armL -60 0 20 | foreL -60 0 0 | thighR 10 0 -6 | shinR 40 0 0 | footR -40 0 6 | thighL -40 0 6 | shinL 20 0 0 | footL 20 0 -6 | cape2 -10 0 0
32>: @ 0 -40 60 | hips 0 10 0 | chest 30 20 0 | head -20 -10 0 | armR -90 0 0 | foreR -10 0 0 | sword 76 0 0 | armL -20 0 30 | foreL -40 0 0 | thighR -60 0 -6 | shinR 50 0 0 | footR 10 0 6 | thighL 30 0 6 | shinL 20 0 0 | footL -50 0 -6 | cape1 -24 0 0 | cape2 14 0 0
44: @ 0 -38 60
60: *idle
]]},
{"slam",80,false,[[
 0: *idle
30<: @ 0 10 0 | chest -20 0 0 | head -16 0 0 | armR -178 0 -8 | foreR -50 0 0 | sword 40 0 0 | armL -172 0 -22 | foreL -50 0 0 | thighR -6 0 -6 | shinR 6 0 0 | footR 0 0 6 | thighL -6 0 6 | shinL 6 0 0 | footL 0 0 -6 | cape1 -10 0 0 | cape2 -24 0 0
36>: @ 0 -80 40 | chest 60 0 0 | head 0 0 0 | armR -70 0 -6 | foreR -6 0 0 | sword 40 0 0 | armL -70 0 -24 | foreL -6 0 0 | thighR -70 0 -8 | shinR 90 0 0 | footR -20 0 8 | thighL -20 0 8 | shinL 60 0 0 | footL -40 0 -8 | cape1 -50 0 0 | cape2 12 0 0
62: @ 0 -78 40 | chest 58 0 0
80: *idle
]]},
{"leap",70,false,[[
 0: *idle
16<: @ 0 -80 0 | chest 30 0 0 | head 10 0 0 | armR -40 0 -20 | foreR -60 0 0 | sword 90 0 0 | armL -20 0 20 | thighR -60 0 -6 | shinR 100 0 0 | footR -40 0 6 | thighL -60 0 6 | shinL 100 0 0 | footL -40 0 -6 | cape2 -20 0 0
22: @ 0 0 0 | chest -10 0 0 | head -10 0 0 | armR -170 0 -20 | foreR -40 0 0 | sword 60 0 0 | armL -150 0 -30 | foreL -40 0 0 | thighR -30 0 -6 | shinR 60 0 0 | footR 0 0 6 | thighL 10 0 6 | shinL 30 0 0 | footL 0 0 -6 | cape1 20 0 0 | cape2 30 0 0
36: @ 0 0 0 | chest -16 0 0
42>: @ 0 -90 30 | chest 60 0 0 | head 0 0 0 | armR -70 0 -6 | foreR -6 0 0 | sword 40 0 0 | armL -70 0 -24 | foreL -6 0 0 | thighR -80 0 -8 | shinR 100 0 0 | footR -20 0 8 | thighL -10 0 8 | shinL 90 0 0 | footL -60 0 -8 | cape1 -48 0 0 | cape2 8 0 0
56: @ 0 -88 30
70: *idle
]]},
{"grab",80,false,[[
 0: *idle
18<: @ 0 -30 20 | chest 30 -20 0 | head -10 0 0 | armL -100 0 10 | foreL -10 0 0 | thighL -40 0 6 | shinL 30 0 0 | footL 10 0 -6 | thighR 10 0 -6 | shinR 20 0 0 | footR -30 0 6
24: armL -96 0 10 | foreL -20 0 0
40: @ 0 0 0 | chest -10 0 0 | head -20 0 0 | armL -170 0 10 | foreL -20 0 0 | thighL -12 0 6 | shinL 22 0 0 | footL -10 0 -6 | thighR -12 0 -6 | shinR 22 0 0 | footR -10 0 6
54>: @ 0 -40 20 | chest 40 0 0 | head 10 0 0 | armL -60 0 20 | foreL -10 0 0 | thighL -40 0 6 | shinL 50 0 0 | footL -10 0 -6 | cape1 -32 0 0 | cape2 10 0 0
66: @ 0 -38 20
80: *idle
]]},
{"cast",70,false,[[
 0: *idle
34<: @ 0 10 0 | chest -12 0 0 | head -20 0 0 | armR -180 0 -6 | foreR 0 0 0 | sword 90 0 0 | armL -175 0 -14 | foreL 0 0 0 | cape1 -10 0 0 | cape2 -20 0 0
46>: @ 0 -70 20 | chest 40 0 0 | head 10 0 0 | armR -60 0 -10 | foreR -20 0 0 | sword 140 0 0 | armL -60 0 -26 | foreL -20 0 0 | thighR -50 0 -6 | shinR 80 0 0 | footR -30 0 6 | thighL -10 0 6 | shinL 60 0 0 | footL -50 0 -6 | cape1 -34 0 0 | cape2 10 0 0
60: @ 0 -68 20
70: *idle
]]},
{"stagger",30,false,[[
 0: *idle
 6<: @ 0 -20 -30 | chest -20 0 10 | head -30 0 0 | armR -40 0 -50 | armL -40 0 40 | thighR 20 0 -6 | shinR 30 0 0 | thighL -20 0 6 | shinL 20 0 0
30: *idle
]]},
{"kneel",100,false,[[
 0: *idle
14>: @ 0 -230 0 | chest 40 0 0 | head 30 0 0 | armR -40 0 -20 | foreR -40 0 0 | sword 120 0 0 | armL -30 0 20 | foreL -40 0 0 | thighR -90 0 -6 | shinR 90 0 0 | footR 0 0 6 | thighL 0 0 6 | shinL 120 0 0 | footL -30 0 -6 | cape1 -34 0 0 | cape2 14 0 0
50: @ 0 -226 0 | chest 44 0 0 | head 36 0 0
84: @ 0 -230 0 | chest 40 0 0 | head 30 0 0
100: *idle
]]},
{"phase",110,false,[[
 0: *idle
30: @ 0 -70 20 | chest 40 0 0 | head 10 0 0 | armR -60 0 -10 | foreR -20 0 0 | sword 140 0 0 | armL -60 0 -26 | foreL -20 0 0 | thighR -50 0 -6 | shinR 80 0 0 | footR -30 0 6 | thighL -10 0 6 | shinL 60 0 0 | footL -50 0 -6 | cape1 -34 0 0 | cape2 10 0 0
60<: @ 0 0 0 | chest -20 0 0 | head -40 0 0 | armR -40 0 -80 | foreR -20 0 0 | sword 100 0 0 | armL -40 0 80 | foreL -20 0 0 | thighR -12 0 -10 | shinR 22 0 0 | footR -10 0 10 | thighL -12 0 10 | shinL 22 0 0 | footL -10 0 -10 | cape1 -20 0 0 | cape2 -40 0 0
84: @ 0 -4 0 | chest -18 0 0 | head -36 0 0
110: *idle
]]},
{"death",120,false,[[
 0: *idle
20: @ 0 -20 -20 | chest -20 0 0 | head -30 0 0 | armR -30 0 -30 | armL -30 0 30
40>: @ 0 -260 0 | chest 30 0 0 | head 20 0 0 | thighR 0 0 -10 | shinR 120 0 0 | footR -30 0 10 | thighL 0 0 10 | shinL 120 0 0 | footL -30 0 -10 | armR -10 0 -20 | foreR -10 0 0 | sword 60 0 0 | armL -10 0 20 | foreL -10 0 0
70: @ 0 -262 0 | chest 34 0 0 | head 30 0 0
100>: @ 0 -420 100 | hips 70 0 0 | chest 20 0 0 | head 20 0 0 | armR -120 0 -40 | armL -120 0 40 | thighR -60 0 -10 | shinR 100 0 0 | thighL -60 0 10 | shinL 100 0 0
120: @ 0 -424 102
]]},
{"dormant",80,true,[[
 0: @ 0 -230 0 | chest 30 0 0 | head 30 0 0 | armR -60 0 20 | foreR -50 0 0 | sword 150 0 0 | armL -60 0 -20 | foreL -50 0 0 | thighR -90 0 -6 | shinR 90 0 0 | footR 0 0 6 | thighL 0 0 6 | shinL 120 0 0 | footL -30 0 -6 | cape1 -26 0 0 | cape2 22 0 0
40: @ 0 -233 0 | chest 32 0 0 | head 33 0 0
]]},
{"wake",60,false,[[
 0: *dormant
30: @ 0 -100 0 | chest 10 0 0 | head -20 0 0 | thighR -40 0 -6 | shinR 50 0 0 | thighL -20 0 6 | shinL 50 0 0 | footL -20 0 -6
44<: @ 0 0 0 | chest -14 0 0 | head -30 0 0 | armR -18 0 -10 | foreR -48 0 0 | sword 100 -8 0 | armL -40 0 60 | foreL -30 0 0 | thighR -12 0 -6 | shinR 22 0 0 | footR -10 0 6 | thighL -12 0 6 | shinL 22 0 0 | footL -10 0 -6
60: *idle
]]},
{"raise",200,false,[[
 0: *idle
18<: @ 0 6 0 | chest -10 0 0 | head -24 0 0 | armR -178 0 -8 | foreR -6 0 0 | sword 92 0 0 | armL -34 0 46 | foreL -40 0 0 | cape1 6 0 0 | cape2 -4 0 0
56: @ 0 10 0 | chest -14 0 0 | head -34 0 0 | armR -180 0 -6 | foreR -4 0 0 | sword 90 0 0 | armL -40 0 56 | foreL -30 0 0
60>: @ 0 -16 0 | chest -6 0 0 | head -30 0 0 | armL -30 0 40
156: @ 0 -10 0 | chest -8 0 0 | head -28 0 0 | armR -178 0 -8 | foreR -6 0 0 | sword 92 0 0 | armL -34 0 46 | foreL -40 0 0
178<: @ 0 -40 20 | chest 30 0 0 | head 0 0 0 | armR -70 0 -10 | foreR -30 0 0 | sword 130 0 0 | armL -20 0 20 | foreL -30 0 0 | cape1 -24 0 0 | cape2 8 0 0
200: *idle
]]},
{"spin",130,false,[[
 0: *idle
 8: @ 0 -16 0 | chest 6 20 0 | armR -70 0 -40 | foreR -70 0 0 | sword 100 0 0 | armL -20 0 40
14: sword 220 0 0 | chest 6 -10 0 | armR -80 0 -10
20: sword 340 0 0 | chest 6 20 0 | armR -70 0 -40
26: sword 460 0 0 | chest 6 -10 0 | armR -80 0 -10
32: sword 580 0 0 | chest 4 0 0 | armR -70 0 -30
40<: @ 0 20 0 | chest -18 0 0 | head -14 0 0 | armR -178 0 -6 | foreR -40 0 0 | sword 580 0 0 | armL -172 0 -20 | foreL -40 0 0 | cape1 -6 0 0 | cape2 -16 0 0
48>: @ 0 -96 40 | chest 50 0 0 | head 10 0 0 | armR -66 0 -10 | foreR -50 0 0 | sword 510 0 0 | armL -66 0 -26 | foreL -50 0 0 | thighR -70 0 -8 | shinR 90 0 0 | footR -20 0 8 | thighL -20 0 8 | shinL 60 0 0 | footL -40 0 -8 | cape1 -42 0 0 | cape2 12 0 0
94: @ 0 -92 40 | chest 48 0 0
112<: @ 0 -30 10 | chest 20 0 0 | armR -40 0 -20 | foreR -50 0 0 | sword 500 0 0 | cape1 -16 0 0 | cape2 6 0 0
130: *idle
]]},
{"drag",120,false,[[
 0: *idle
18<: @ 0 -50 0 | hips 0 30 0 | chest 26 30 0 | head 0 -24 0 | armR -30 0 -50 | foreR -20 0 0 | sword 170 0 0 | armL -30 0 40 | foreL -40 0 0 | thighR -40 0 -8 | shinR 50 0 0 | thighL -10 0 8 | shinL 40 0 0 | cape1 -20 0 0 | cape2 8 0 0
50: @ 0 -46 0 | hips 0 0 0 | chest 26 0 0 | armR -36 0 -30 | sword 170 0 0
80: @ 0 -50 0 | hips 0 -24 0 | chest 26 -30 0 | head 0 24 0 | armR -40 0 -10 | sword 168 0 0
98: @ 0 -30 0 | hips 0 -10 0 | chest 14 -10 0 | armR -30 0 -16 | sword 140 0 0
120: *idle
]]},
{"breath",84,false,[[
 0: *idle
20<: @ 0 4 -10 | chest -22 0 0 | head -40 0 0 | armR -30 0 -30 | armL -40 0 50 | foreL -60 0 0 | cape1 6 0 0 | cape2 -6 0 0
26>: @ 0 -30 30 | chest 32 0 0 | head 26 0 0 | armL -30 0 40 | foreL -30 0 0 | cape1 -26 0 0 | cape2 10 0 0
52: @ 0 -32 30 | chest 34 0 0 | head 22 0 0
84: *idle
]]},
{"throw",50,false,[[
 0: *idle
24<: @ 0 -20 -20 | hips 0 -30 0 | chest -12 -60 0 | head 0 40 0 | armR -170 0 -70 | foreR -40 0 0 | sword 60 0 0 | armL -40 0 60 | foreL -30 0 0 | thighR 10 0 -6 | thighL -30 0 6 | cape1 6 0 0 | cape2 -10 0 0
30>: @ 0 -40 40 | hips 0 25 0 | chest 24 50 0 | head -10 -30 0 | armR -90 0 50 | foreR -6 0 0 | sword 30 0 0 | armL -10 0 30 | thighR -40 0 -6 | thighL 20 0 6 | cape1 -20 0 0 | cape2 12 0 0
40: @ 0 -38 40 | chest 22 46 0
50: *idle
]]},
{"punch",46,false,[[
 0: *idle
12<: @ 0 -24 0 | chest 6 30 0 | armL -50 0 40 | foreL -100 0 0 | armR -30 0 -30 | foreR -40 0 0
16>: @ 0 -30 50 | chest 16 -30 0 | armL -92 0 -6 | foreL -4 0 0 | cape1 -14 0 0
26<: @ 0 -24 30 | chest 6 -30 0 | armR -50 0 -40 | foreR -100 0 0 | armL -40 0 30 | foreL -60 0 0
30>: @ 0 -30 60 | chest 16 30 0 | armR -92 0 6 | foreR -4 0 0 | cape1 -14 0 0
46: *idle
]]},
{"sweep",76,false,[[
 0: *idle
18<: @ 0 -96 -14 | hips 0 -54 0 | chest 30 -40 0 | head -10 72 0 | armR -40 0 -84 | foreR -30 0 0 | sword 152 0 0 | armL -30 0 52 | foreL -44 0 0 | thighR -72 0 -10 | shinR 104 0 0 | footR -30 0 10 | thighL -20 0 14 | shinL 72 0 0 | footL -44 0 -10 | cape1 -22 0 0 | cape2 22 0 0
24>: @ 0 -104 0 | hips 0 70 0 | chest 32 60 0 | head -10 -24 0 | armR -62 0 -92 | foreR -20 0 0 | sword 172 0 0 | cape1 -30 0 0 | cape2 24 0 0
30: hips 0 200 0 | chest 32 90 0 | head -12 -44 0 | cape1 -26 0 0 | cape2 26 0 0
36: @ 0 -100 6 | hips 0 330 0 | chest 30 46 0 | head -10 -12 0 | armR -54 0 -74 | cape1 -20 0 0 | cape2 22 0 0
42: @ 0 -96 6 | hips 0 364 0 | chest 28 10 0 | head -8 4 0 | armR -50 0 -66 | cape1 -14 0 0 | cape2 16 0 0
58: @ 0 -92 4 | hips 0 360 0 | chest 26 6 0 | head -6 0 0
76: *idle | hips 0 360 0
]]},
{"hold",96,false,[[
 0: *idle
 8<: @ 0 -30 0 | chest 18 0 0 | head 10 0 0 | armR -40 0 -30 | foreR -60 0 0 | armL -40 0 40 | foreL -60 0 0 | thighR -24 0 -6 | shinR 34 0 0 | thighL -24 0 6 | shinL 34 0 0
22<: @ 0 20 -10 | chest -24 0 0 | head -30 0 0 | armR -185 0 -6 | foreR -30 0 0 | sword 50 0 0 | armL -178 0 -16 | foreL -30 0 0 | thighR -8 0 -8 | shinR 10 0 0 | footR 0 0 8 | thighL -30 0 8 | shinL 30 0 0 | footL 10 0 -8 | cape1 -10 0 0 | cape2 -26 0 0
30: @ 0 24 -12 | chest -28 0 0 | head -32 0 0 | armR -190 0 -4 | sword 46 0 0 | armL -182 0 -14 | cape2 -30 0 0
40: @ 0 22 -10 | chest -26 0 0 | head -30 0 0 | armR -188 0 -5 | sword 48 0 0 | armL -180 0 -15 | cape2 -27 0 0
46>: @ 0 -92 50 | chest 64 0 0 | head 6 0 0 | armR -72 0 -6 | foreR -6 0 0 | sword 36 0 0 | armL -72 0 -22 | foreL -6 0 0 | thighR -76 0 -8 | shinR 96 0 0 | footR -20 0 8 | thighL -14 0 8 | shinL 64 0 0 | footL -44 0 -8 | cape1 -52 0 0 | cape2 14 0 0
52: @ 0 -96 52 | chest 68 0 0 | cape1 -46 0 0 | cape2 22 0 0
72: @ 0 -86 50 | chest 60 0 0
96: *idle
]]},
{"crescent",90,false,[[
 0: *idle
18<: @ 0 -24 -10 | hips 0 -30 0 | chest -10 -50 0 | head 0 40 0 | armR -170 0 -60 | foreR -40 0 0 | sword 50 0 0 | armL -40 0 40 | foreL -40 0 0 | thighL -24 0 10 | shinL 30 0 0
26>: @ 0 -52 30 | hips 0 30 0 | chest 30 50 0 | head -10 -30 0 | armR -60 0 60 | foreR -10 0 0 | sword 20 0 0 | armL -10 0 30 | thighR -40 0 -10 | shinR 50 0 0 | thighL 20 0 10 | shinL 30 0 0 | cape1 -16 0 0 | cape2 16 0 0
38<: @ 0 -40 30 | hips 0 40 0 | chest 14 70 0 | head 0 -30 0 | armR -130 0 80 | foreR -40 0 0 | sword 60 0 0
46>: @ 0 -58 40 | hips 0 -30 0 | chest 26 -55 0 | head -6 30 0 | armR -60 0 -70 | foreR -10 0 0 | sword 20 0 0 | armL -30 0 30 | thighR 20 0 -10 | shinR 30 0 0 | thighL -44 0 10 | shinL 50 0 0 | cape1 -10 0 0 | cape2 -18 0 0
58<: @ 0 -40 20 | hips 0 -50 0 | chest 10 -80 0 | head 0 60 0 | armR -100 0 -90 | sword 40 0 0
66>: @ 0 -62 -20 | hips 0 60 0 | chest 30 110 0 | head 0 -60 0 | armR -80 0 70 | foreR -10 0 0 | sword 20 0 0 | cape1 20 0 0 | cape2 -24 0 0
76: @ 0 -56 -16 | hips 0 56 0 | chest 26 100 0 | head 0 -54 0
90: *idle
]]},
{"bloom",120,false,[[
 0: *idle
22<: @ 0 20 0 | chest -18 0 0 | head -20 0 0 | armR -176 0 -10 | foreR -20 0 0 | sword 160 0 0 | armL -170 0 -20 | foreL -20 0 0 | cape1 -10 0 0 | cape2 -24 0 0
30>: @ 0 -110 30 | chest 56 0 0 | head 10 0 0 | armR -60 0 -10 | foreR -10 0 0 | sword 170 0 0 | armL -60 0 -26 | foreL -10 0 0 | thighR -80 0 -8 | shinR 100 0 0 | footR -20 0 8 | thighL -10 0 8 | shinL 80 0 0 | footL -60 0 -8 | cape1 -46 0 0 | cape2 10 0 0
36: @ 0 -114 30 | chest 60 0 0 | cape1 -40 0 0 | cape2 18 0 0
50: @ 0 -104 30 | chest 52 0 0 | head 14 0 0
60<: @ 0 -90 30 | chest 46 -20 0 | head 0 20 0
66>: @ 0 -118 30 | chest 60 25 0 | head 10 -20 0 | cape1 -44 0 0
92: @ 0 -110 30 | chest 56 4 0 | head 10 -4 0
120: *idle
]]},
{"summon",110,false,[[
 0: *idle
16<: @ 0 -34 0 | chest 22 0 0 | head 10 0 0 | armR -40 0 -30 | foreR -60 0 0 | armL -30 0 40 | thighR -30 0 -6 | shinR 40 0 0 | thighL -30 0 6 | shinL 40 0 0
28>: @ 0 16 0 | chest -18 0 0 | head -36 0 0 | armR -182 0 -8 | foreR -4 0 0 | sword 92 0 0 | armL -40 0 60 | foreL -20 0 0 | cape1 8 0 0 | cape2 -6 0 0
34: @ 0 10 0 | chest -14 0 0 | head -32 0 0 | armL -38 0 56
66: @ 0 14 0 | chest -16 0 0 | head -36 0 0 | armL -44 0 64 | cape2 -10 0 0
90<: @ 0 -36 20 | chest 26 0 0 | head 0 0 0 | armR -70 0 -10 | foreR -30 0 0 | sword 130 0 0 | armL -20 0 20 | foreL -30 0 0
110: *idle
]]},
{"dash",34,false,[[
 0: *idle
 8<: @ 0 -72 -20 | chest 40 0 0 | head -20 0 0 | armR -40 0 -40 | foreR -40 0 0 | sword 150 0 0 | armL -50 0 30 | thighR -70 0 -6 | shinR 90 0 0 | footR -20 0 6 | thighL 10 0 6 | shinL 60 0 0 | footL -40 0 -6 | cape1 -20 0 0 | cape2 30 0 0
12>: @ 0 -60 40 | chest 50 0 0 | head -30 0 0 | armR -20 0 -60 | sword 170 0 0 | thighR -50 0 -6 | shinR 40 0 0 | thighL 40 0 6 | shinL 30 0 0 | cape1 30 0 0 | cape2 40 0 0
20: @ 0 -66 40 | chest 50 0 0 | thighR 30 0 -6 | thighL -50 0 6 | cape2 46 0 0
26<: @ 0 -50 20 | chest 30 0 0 | head -10 0 0 | cape1 0 0 0 | cape2 20 0 0
34: *idle
]]},
{"roar",56,false,[[
 0: *idle
14<: @ 0 -50 0 | chest 32 0 0 | head 20 0 0 | armR -30 0 -40 | foreR -60 0 0 | armL -30 0 40 | foreL -60 0 0 | cape1 -26 0 0 | cape2 8 0 0
18>: @ 0 10 -10 | chest -28 0 0 | head -42 0 0 | armR -40 0 -100 | foreR -10 0 0 | armL -40 0 100 | foreL -10 0 0 | cape1 14 0 0 | cape2 -10 0 0
42: @ 0 8 -10 | chest -26 0 0 | head -40 0 0
56: *idle
]]},
}
local foes=OF.foes
OF.knight=OF.knight or{}
local knight=OF.knight
knight.NAME="Vorhelm, the Elemental Warden"
knight.ARENA=2600
knight.WAKE_AT=1700
knight.RESET_AFTER=150
knight.ELEMENTS={[0]="fire",[1]="ice",[2]="storm"}
knight.ELEMENT_NAMES={[0]="Fire",[1]="Ice",[2]="Storm"}
knight.COLOURS={[0]={255,120,30},[1]={90,196,255},[2]={176,120,255}}
function knight.live(o)
if o==nil then return false end
local flags=o.activeFlags
return type(flags)=="number"and flags~=0
end
knight.CFG_KEY="ofKnightCfg"
knight.STAR_INDEX=6
local N,T,O,R,ah,P=10,11,12,13,14,15
local av,aj,am,ae,U,ao,al,aC=16,17,18,19,20,21,22,23
local X,aa,ad,ap,ak,aq,ay=24,25,26,27,28,29,30
knight.A={SWING1=N,SWING2=T,SWING3=O,THRUST=R,SLAM=ah,
LEAP=P,GRAB=av,CAST=aj,KNEEL=am,PHASE=ae,DORMANT=U,
RESET=ao,WAKE=al,STAGGER=aC,STORMSIG=X,FIRESIG=aa,
ICEDRAG=ad,FROST=ap,THROW=ak,PUNCH=aq,ROAR=ay}
function knight.cfg_on(which)
local v=gGlobalSyncTable~=nil and gGlobalSyncTable[knight.CFG_KEY]or nil
if type(v)~="string"then v="s1m1"end
return string.find(v,which,1,true)~=nil
end
function knight.set_cfg(star,music)
if gGlobalSyncTable==nil then return end
local value=(star and"s1"or"s0")..(music and"m1"or"m0")
if OF.util~=nil and type(OF.util.publish)=="function"then
OF.util.publish(knight.CFG_KEY,value)
else
gGlobalSyncTable[knight.CFG_KEY]=value
end
end
function knight.element_for(hp,a1)
if a1<=0 then return 0 end
if hp>a1*2/3 then return 0 end
if hp>a1/3 then return 1 end
return 2
end
function knight.in_arena(o,x,z)
local dx,dz=x-o.oHomeX,z-o.oHomeZ
return dx*dx+dz*dz<=knight.ARENA*knight.ARENA
end
function knight.players_in_arena(o)
local n=0
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
if foes.alive(m)and knight.in_arena(o,m.pos.x,m.pos.z)and math.abs(m.pos.y-o.oHomeY)<1500 then
n=n+1
end
end
return n
end
local function el(cg)
if cg.fin then return knight.ELEMENTS[(cg.seed or 0)%3]end
return knight.ELEMENTS[cg.aux or 0]
end
local function ai(c2,tag)return tostring(c2.act)..(tag or"")end
function knight.capture_spots(o,c3)
local spots={}
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
if foes.alive(m)and knight.in_arena(o,m.pos.x,m.pos.z)then
spots[#spots+1]={x=m.pos.x,y=foes.floor_at(m.pos.x,m.pos.y,m.pos.z),z=m.pos.z}
end
end
for k=1,3 do
local a=(o.oFaceAngleYaw or 0)/32768*math.pi+k*2.1
local x,z=o.oPosX+math.sin(a)*520,o.oPosZ+math.cos(a)*520
spots[#spots+1]={x=x,y=foes.floor_at(x,o.oPosY,z),z=z}
end
c3.spots=spots
return spots
end
knight.RECOVER={[N]=24,[T]=26,[O]=40,[R]=36,[ah]=30,
[P]=40,[av]=30,[aj]=30,[X]=30,[aa]=40,[ad]=30,
[ap]=36,[ak]=10,[aq]=24,[ay]=20}
knight.NEW_ACTS={[X]=true,[aa]=true,[ad]=true,[ap]=true,
[ak]=true,[aq]=true,[ay]=true}
function knight.choose(o,bD,d)
local r=math.random()
if knight.bare(bD)then
if d<520 and r<0.3 then return av end
if d<900 then return aq end
return nil
end
local aZ=knight.choose_special(o,bD,d,r)
if aZ~=nil then return aZ end
if knight.choose_v1~=nil then return knight.choose_v1(o,bD,d,math.random())end
if d<700 then
if d<460 and r<0.14 then return av end
if r<0.62 then return N end
if r<0.82 then return ah end
return R
elseif d<1450 then
if(bD.castCool or 0)==0 and r<0.34 then return aj end
if r<0.68 then return R end
return P
end
if(bD.castCool or 0)==0 and r<0.5 then return aj end
return P
end
knight.SIG_COOL,knight.SIG_COOL_FINALE,knight.THROW_COOL=330,200,720
function knight.choose_special(o,bx,d,r)
local e,ba=bx.aux or 0,knight.finale(o,bx)
if(bx.sigCool or 0)==0 and d<2200 and r<(ba and 0.5 or 0.32)then
local aA={}
if e==0 or ba then aA[#aA+1]=aa end
if e==1 or ba then
aA[#aA+1]=ad
if d<900 then aA[#aA+1]=ap end
end
if e==2 or ba then
aA[#aA+1]=X
aA[#aA+1]=aa
end
if#aA>0 then
bx.sigCool=ba and knight.SIG_COOL_FINALE or knight.SIG_COOL
return aA[math.random(1,#aA)]
end
end
if(bx.throwCool or 0)==0 and d>800 and d<2400 and r>0.82 then
bx.throwCool=knight.THROW_COOL
return ak
end
return nil
end
function knight.landing(o,m)
local x,z=m.pos.x,m.pos.z
local dx,dz=x-o.oPosX,z-o.oPosZ
local d=math.sqrt(dx*dx+dz*dz)
if d>1700 then x,z=o.oPosX+dx/d*1700,o.oPosZ+dz/d*1700 end
if not knight.in_arena(o,x,z)then x,z=(x+o.oHomeX)/2,(z+o.oHomeZ)/2 end
return x,foes.floor_at(x,o.oPosY+400,z),z
end
local a2={[N]="swing1",[T]="swing2",[O]="swing3",[R]="thrust",
[ah]="slam",[P]="leap",[av]="grab",[aj]="cast",[am]="kneel",
[ae]="phase",[al]="wake",[aC]="stagger",[X]="raise",
[aa]="spin",[ad]="drag",[ap]="breath",[ak]="throw",[aq]="punch",
[ay]="roar"}
knight.CLIP=a2
knight.AIM_UNTIL={[X]=16,[aa]=40,[ad]=16,[ap]=22,[ak]=24,
[aq]=10,[ay]=0}
function knight.think(o,G,bE)
local aT=foes.REELS.knight
local a=G.act
if G.cool>0 then G.cool=G.cool-1 end
if(G.castCool or 0)>0 then G.castCool=G.castCool-1 end
if(G.sigCool or 0)>0 then G.sigCool=G.sigCool-1 end
if(G.throwCool or 0)>0 then G.throwCool=G.throwCool-1 end
if(G.roarCool or 0)>0 then G.roarCool=G.roarCool-1 end
if(G.sweepCool or 0)>0 then G.sweepCool=G.sweepCool-1 end
if(G.bigCool or 0)>0 then G.bigCool=G.bigCool-1 end
if knight.fade_threat~=nil then knight.fade_threat(G)end
G.poise=math.max(0,(G.poise or 0)-0.04)
if a==U then
foes.stand(o)
local li,d=foes.nearest(o.oPosX,o.oPosY,o.oPosZ,knight.WAKE_AT)
if li~=nil or o.oHealth<(G.maxHp or o.oHealth)then
G.players=math.max(1,knight.players_in_arena(o))
G.maxHp=foes.max_hp(bE,G.players)
o.oHealth=G.maxHp
foes.set_act(o,G,al)
G.target=li~=nil and foes.gi_of(li)or-1
end
return
end
if a==ao then
local dx,dz=o.oHomeX-o.oPosX,o.oHomeZ-o.oPosZ
if dx*dx+dz*dz<150*150 then
foes.stand(o)
o.oHealth=G.maxHp or o.oHealth
G.aux,G.poise,G.away=0,0,0
foes.set_act(o,G,U)
else
foes.steer(o,foes.yaw_to(o.oPosX,o.oPosZ,o.oHomeX,o.oHomeZ),12,0x400)
end
return
end
if knight.players_in_arena(o)==0 then
G.away=(G.away or 0)+1
if G.away>knight.RESET_AFTER and a~=ae then
foes.set_act(o,G,ao)
return
end
else
G.away=0
local n=knight.players_in_arena(o)
if n>(G.players or 1)then
local was=G.maxHp or o.oHealth
G.players=n
G.maxHp=foes.max_hp(bE,n)
o.oHealth=o.oHealth+(G.maxHp-was)
end
end
local want=knight.element_for(o.oHealth,G.maxHp or o.oHealth)
if want>(G.aux or 0)and a~=ae and a~=P then
G.nextAux=want
foes.set_act(o,G,ae)
G.invuln=110
return
end
local m,d=foes.aim(o,G,bE)
local yaw=m~=nil and foes.yaw_to(o.oPosX,o.oPosZ,m.pos.x,m.pos.z)or o.oFaceAngleYaw
if knight.crowded(o,G)and(G.roarCool or 0)==0 and a~=ay and a~=ae and a~=am
and a~=P and a~=al then
G.roarCool=knight.ROAR_COOL
foes.set_act(o,G,ay)
foes.stand(o)
return
end
if knight.V1_ACTS~=nil and knight.V1_ACTS[a]then
knight.v1_think(o,G,m,d,yaw)
return
end
if knight.NEW_ACTS[a]then
foes.stand(o)
if m~=nil and G.t<(knight.AIM_UNTIL[a]or 0)then foes.face(o,yaw,0x300)end
if a==ad and G.t>=18 and G.t<=80 then foes.face(o,yaw,0x120)end
local F=knight.FROST
if a==ap and G.t>=F.from and G.t<=F.to then
if math.floor(G.t)==F.from or G.frostYaw==nil then
G.frostYaw=o.oFaceAngleYaw
G.frostDir=((G.seed or 0)%2==0)and 1 or-1
end
local k=(G.t-F.from)/math.max(1,F.to-F.from)
local off=math.floor((k*2-1)*F.sweep/360*65536)*(G.frostDir or 1)
o.oFaceAngleYaw=(G.frostYaw+off)&0xFFFF
o.oMoveAngleYaw=o.oFaceAngleYaw
elseif a~=ap then
G.frostYaw=nil
end
if foes.done(G,aT,a2[a])then
local cI=knight.finale(o,G)
G.cool=math.floor((knight.RECOVER[a]or 30)*(cI and 0.6 or 1))
foes.set_act(o,G,foes.ACT_IDLE)
end
return
end
if a==al or a==aC or a==am then
foes.stand(o)
if foes.done(G,aT,a2[a])then
foes.set_act(o,G,foes.ACT_IDLE)
G.cool=a==al and 10 or 20
end
return
elseif a==ae then
foes.stand(o)
if math.floor(G.t)==60 then G.aux=G.nextAux or G.aux end
if foes.done(G,aT,"phase")then
foes.set_act(o,G,foes.ACT_IDLE)
G.cool=10
end
return
elseif a==N or a==T or a==O or a==R or a==ah
or a==av or a==aj then
local clip=a2[a]
local aU=({[N]=20,[T]=12,[O]=30,[R]=24,
[ah]=30,[av]=16,[aj]=34})[a]
if G.t<aU-4 and m~=nil then foes.face(o,yaw,0x200)end
if a==R and G.t>=24 and G.t<=32 then
foes.steer(o,o.oFaceAngleYaw,40,0)
elseif(a==N or a==T or a==O)and G.t>=aU and G.t<=aU+6 then
foes.steer(o,o.oFaceAngleYaw,14,0)
else
foes.stand(o)
end
local chain=(a==N and G.t==34 and m~=nil and d<900 and math.random()<0.65 and T)
or(a==T and G.t==26 and m~=nil and d<900 and math.random()<0.45 and O)or nil
if chain~=nil then
foes.set_act(o,G,chain)
return
end
if foes.done(G,aT,clip)then
G.chained=false
G.cool=knight.RECOVER[a]or 30
if a==aj then G.castCool=300 end
foes.set_act(o,G,foes.ACT_IDLE)
end
return
elseif a==P then
local t=G.t
if t<16 then
foes.stand(o)
if m~=nil and t<12 then
foes.face(o,yaw,0x400)
G.lx,G.ly,G.lz=knight.landing(o,m)
end
if t==15 then G.fx0,G.fy0,G.fz0,G.leapSeed=o.oPosX,o.oPosY,o.oPosZ,G.seed end
elseif t<=42 then
if G.fx0==nil or G.leapSeed~=G.seed then
G.fx0,G.fy0,G.fz0,G.leapSeed=o.oPosX,o.oPosY,o.oPosZ,G.seed
end
local s=(t-16)/26
local lx,ly,lz=G.lx or o.oPosX,G.ly or o.oPosY,G.lz or o.oPosZ
o.oPosX=G.fx0+(lx-G.fx0)*s
o.oPosZ=G.fz0+(lz-G.fz0)*s
o.oPosY=G.fy0+(ly-G.fy0)*s+4*650*s*(1-s)
o.oVelY,o.oForwardVel=0,0
else
foes.stand(o)
end
if foes.done(G,aT,"leap")then
G.cool=knight.RECOVER[P]
foes.set_act(o,G,foes.ACT_IDLE)
end
return
end
if m==nil then
foes.stand(o)
if a~=foes.ACT_IDLE then foes.set_act(o,G,foes.ACT_IDLE)end
return
end
local pick=nil
if G.comboFor~=nil and knight.combo~=nil then
pick=knight.combo(o,G,d,G.comboFor)
G.comboFor=nil
G.chainDepth=pick~=nil and(G.chainDepth or 0)+1 or 0
end
if pick==nil and G.cool==0 then
pick=knight.choose(o,G,d)
G.chainDepth=0
end
if pick~=nil then
foes.set_act(o,G,pick)
G.seed=math.random(1,99999)
G.chained=false
G.comboFor=pick
if pick==P then G.lx,G.ly,G.lz=knight.landing(o,m)end
foes.stand(o)
return
end
if G.cool==1 and knight.pick_target~=nil then knight.pick_target(o,G)end
if d>(knight.bare(G)and 420 or 640)then
if a~=foes.ACT_WALK then foes.set_act(o,G,foes.ACT_WALK)end
foes.steer(o,yaw,knight.finale(o,G)and 13 or 10,0x280)
else
if a~=foes.ACT_IDLE then foes.set_act(o,G,foes.ACT_IDLE)end
foes.face(o,yaw,0x280)
foes.stand(o)
end
end
function knight.strikes(o,aF)
local a,t=aF.act,aF.t
local e=el(aF)
local list={}
if a==N and t>=20 and t<=26 then
list[1]={kind="arc",r0=60,r1=1000,a0=-110,a1=75,y0=-30,y1=700,dmg=2,kb="heavy",id=ai(aF)}
elseif a==T and t>=12 and t<=18 then
list[1]={kind="arc",r0=60,r1=1000,a0=-75,a1=110,y0=-30,y1=700,dmg=2,kb="heavy",id=ai(aF)}
elseif a==O and t>=30 then
if t<=36 then
list[#list+1]={kind="box",f0=80,f1=1060,s0=-120,s1=120,y0=-30,y1=650,dmg=3,kb="heavy",id=ai(aF)}
end
if t>=36 and t<=58 then
local f=700+(t-36)*40
local x,z=foes.ahead(o,f)
list[#list+1]={kind="disc",x=x,z=z,r=110,y0=-40,y1=160,dmg=1,kb="light",el=e,id=ai(aF,"w"),sx=x,sz=z}
end
elseif a==R and t>=24 and t<=33 then
list[1]={kind="box",f0=0,f1=1150,s0=-110,s1=110,y0=-30,y1=600,dmg=2,kb="heavy",id=ai(aF)}
elseif a==ah and t>=36 then
local ix,iz=foes.ahead(o,720)
if t<=40 then
list[#list+1]={kind="box",f0=120,f1=1000,s0=-100,s1=100,y0=-30,y1=500,dmg=3,kb="launch",el=e,id=ai(aF)}
end
if t<=72 then
list[#list+1]={kind="ring",x=ix,z=iz,r=60+(t-36)*32,w=36,h=60,y0=-60,y1=100,
dmg=1,kb="light",el=e,id=ai(aF,"r"),sx=ix,sz=iz}
end
elseif a==P and t>=42 then
if t<=46 then
list[#list+1]={kind="disc",x=o.oPosX,z=o.oPosZ,r=320,y0=-60,y1=600,dmg=3,kb="launch",el=e,id=ai(aF)}
end
if t<=70 then
list[#list+1]={kind="ring",x=o.oPosX,z=o.oPosZ,r=100+(t-42)*38,w=36,h=60,y0=-60,y1=100,
dmg=1,kb="light",el=e,id=ai(aF,"r")}
end
elseif a==ae and t>=60 and t<=86 then
list[1]={kind="ring",x=o.oPosX,z=o.oPosZ,r=100+(t-60)*42,w=44,h=70,y0=-60,y1=120,
dmg=1,kb="launch",el=knight.ELEMENTS[aF.nextAux or aF.aux or 0],id=ai(aF)}
elseif a==aj and t>=46 then
knight.cast_strikes(o,aF,t,e,list)
end
knight.new_strikes(o,aF,list)
if knight.v1_strikes~=nil then knight.v1_strikes(o,aF,list)end
return list
end
function knight.cast_strikes(o,bg,t,e,list)
if e=="fire"then
if t<=72 then
local f=160+(t-46)*48
for k=-2,2 do
local x,z=knight.line_point(o,bg,k*20,f)
list[#list+1]={kind="disc",x=x,z=z,r=95,y0=-40,y1=220,dmg=2,kb="heavy",el="fire",
id=ai(bg,"f"),sx=o.oPosX,sz=o.oPosZ}
end
end
elseif e=="ice"then
if t<=52 then
for _,p in ipairs(bg.spots or{})do
list[#list+1]={kind="disc",x=p.x,z=p.z,r=170,baseY=p.y,y0=-40,y1=320,dmg=2,kb="launch",el="ice",
id=ai(bg,"i"),sx=p.x,sz=p.z}
end
end
else
for _,p in ipairs(bg.spots or{})do
if t<=49 then
list[#list+1]={kind="disc",x=p.x,z=p.z,r=150,baseY=p.y,y0=-40,y1=900,dmg=2,kb="heavy",el="storm",
id=ai(bg,"b"),sx=p.x,sz=p.z}
elseif t<=66 then
list[#list+1]={kind="ring",x=p.x,z=p.z,r=40+(t-49)*28,w=30,h=60,baseY=p.y,y0=-40,y1=100,
dmg=1,kb="light",el="storm",id=ai(bg,"c"),sx=p.x,sz=p.z}
end
end
end
end
function knight.line_point(o,ch,cJ,bF)
local yaw=(ch.castYaw or o.oFaceAngleYaw or 0)/32768*math.pi+math.rad(cJ)
return(ch.castX or o.oPosX)+math.sin(yaw)*bF,(ch.castZ or o.oPosZ)+math.cos(yaw)*bF
end
knight.BODY_R,knight.TOP,knight.STOMP_COOL,knight.SHOVE=215,150,75,10
knight.HEIGHT={stand=950,low=700}
function knight.height(cK)
local a=cK~=nil and cK.act or nil
if a==U or a==am or a==al or a==foes.ACT_DEATH then return knight.HEIGHT.low end
return knight.HEIGHT.stand
end
function knight.is_knight(o)
if o==nil or foes.BHV.knight==nil or obj_has_behavior_id==nil then return false end
return obj_has_behavior_id(o,foes.BHV.knight)~=0
end
knight.stompAt=-1000
function knight.allow_touch(m,o)
if m==nil or m.playerIndex~=0 or not knight.is_knight(o)then return nil end
local c4=foes.state[o]
local b7=ACT_FLAG_AIR~=nil and((m.action or 0)&ACT_FLAG_AIR)~=0
local top=o.oPosY+knight.height(c4)
if b7 and m.pos.y<top-knight.TOP and knight.is_blow(m)then
knight.blow_in_flight(m,o)
return false
end
if not b7 or(m.vel.y or 0)>=0 then return nil end
if m.pos.y<top-knight.TOP then return false end
local now=foes.frame or 0
if now-knight.stompAt<knight.STOMP_COOL then return false end
knight.stompAt=now
knight.shove={o=o,n=knight.SHOVE}
return nil
end
function knight.body(o,ci)
if obj_set_hitbox_radius_and_height~=nil then
local h=knight.height(ci)
if o.hitboxHeight~=h then obj_set_hitbox_radius_and_height(o,190,h)end
end
local m=gMarioStates[0]
if m==nil or m.marioObj==nil or not foes.alive(m)or ci.act==ao then return end
local top=o.oPosY+knight.height(ci)
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
local d=math.sqrt(dx*dx+dz*dz)
local sh=knight.shove
if sh~=nil and sh.o==o then
sh.n=sh.n-1
if sh.n<=0 then knight.shove=nil end
local cj,ck=dx,dz
if d<1 then cj,ck=sins(o.oFaceAngleYaw),coss(o.oFaceAngleYaw)d=1 end
m.vel.x,m.vel.z=cj/d*34,ck/d*34
m.faceAngle.y=atan2s(ck,cj)
m.forwardVel=34
end
if d>=knight.BODY_R or m.pos.y>=top-20 or m.pos.y+160<o.oPosY-40 then return end
local ux,uz
if d<1 then
ux,uz=-sins(o.oFaceAngleYaw),-coss(o.oFaceAngleYaw)
else
ux,uz=dx/d,dz/d
end
m.pos.x,m.pos.z=o.oPosX+ux*knight.BODY_R,o.oPosZ+uz*knight.BODY_R
local aV=(m.vel.x or 0)*ux+(m.vel.z or 0)*uz
if aV<0 then
m.vel.x,m.vel.z=m.vel.x-aV*ux,m.vel.z-aV*uz
end
local fx,fz=sins(m.faceAngle.y),coss(m.faceAngle.y)
if(m.forwardVel or 0)>0 and fx*ux+fz*uz<-0.3 then m.forwardVel=0 end
if(m.vel.y or 0)>0 and m.pos.y<top-knight.TOP then m.vel.y=math.min(m.vel.y,10)end
knight.pushed=(knight.pushed or 0)+1
end
knight.BLOW_COOL=20
knight.blowAt=-1000
function knight.is_blow(m)
local a=m.action or 0
return a==ACT_DIVE or(ACT_JUMP_KICK~=nil and a==ACT_JUMP_KICK)
end
function knight.blow_in_flight(m,o)
local a=m.action or 0
local bh=ACT_JUMP_KICK~=nil and a==ACT_JUMP_KICK
if not knight.is_blow(m)then return false end
if bh and atan2s~=nil then
local bG=atan2s(o.oPosZ-m.pos.z,o.oPosX-m.pos.x)
local off=((bG-(m.faceAngle.y or 0))+0x8000)%0x10000-0x8000
if off<-0x2AAA or off>0x2AAA then return false end
end
local now=foes.frame or 0
if now-knight.blowAt<knight.BLOW_COOL then return false end
knight.blowAt=now
local word=bh and(ATTACK_KICK_OR_TRIP or 2)or(ATTACK_FAST_ATTACK or 5)
o.oInteractStatus=(INT_STATUS_INTERACTED or 0x8000)|(INT_STATUS_WAS_ATTACKED or 0x4000)|word
if bh then mario_set_forward_vel(m,-16)end
return true
end
if type(hook_event)=="function"and HOOK_ALLOW_INTERACT~=nil then
hook_event(HOOK_ALLOW_INTERACT,knight.allow_touch)
end
function knight.guard(o,bi,aI,aN,bH)
aN=aN or 1
local a=bi.act
if a==ae or a==al or a==ao or a==U or(bi.invuln or 0)>0 then
return a==U and 1 or 0
end
local _,_,a_=foes.local_of(o,aI.x,aI.z)
local back=math.abs(a_)>115
if aI.atk==6 then return 0 end
if(aI.atk==3 or aI.atk==4)and aI.y~=nil
and aI.y<o.oPosY+knight.height(bi)-knight.TOP-60 then
return 0
end
local low=(aI.y or o.oPosY)<o.oPosY+260
if a==am then
if aI.atk==3 or aI.atk==4 or back then
if not bH then bi.crit=30 end
return aN*4
end
return aN*2
end
local a3=aN*((low and math.abs(a_)>45)and 2 or 1)
if knight.bare(bi)then
a3=a3*knight.BARE_TAKES
aN=math.floor(aN*knight.BARE_TAKES+0.5)
end
if not bH then bi.poise=(bi.poise or 0)+a3 end
return back and aN*2 or aN
end
function knight.flinch(o,a4,b8,cL)
if knight.add_threat~=nil then knight.add_threat(a4,b8~=nil and b8.gi or nil,cL)end
local bW=12+3*math.max(0,(a4.players or 1)-1)
if(a4.poise or 0)>=bW and a4.act~=am and a4.act~=P then
a4.poise=0
foes.set_act(o,a4,am)
return
end
if a4.act==U then foes.set_act(o,a4,al)end
end
function knight.tangible(o,c5)
return c5.act~=ao
end
knight.FX_AGAIN=12
function knight.fx(o,aO)
local a,t=aO.act,math.floor(aO.t)
knight.lastSeen=foes.frame or 0
aO.fin=knight.finale(o,aO)
o.oAnimState=((aO.aux or 0)%3)*knight.SWORD_STATES+knight.sword_state(o,aO)
local e=el(aO)
local bb=aO.aux or 0
local bj=aO.fxT
if aO.fxAct==a and bj~=nil and t<=bj and t>=bj-knight.FX_AGAIN then
foes.muted=true
local ok,cM=pcall(knight.fx_cues,o,aO,a,t,e,bb)
foes.muted=false
if not ok then error(cM,0)end
return
end
aO.fxAct,aO.fxT=a,t
knight.fx_cues(o,aO,a,t,e,bb)
end
function knight.fx_cues(o,aJ,a,t,e,aH)
if(a==foes.ACT_WALK or a==ao)and(t%24==0)then
foes.sound(o,"SOUND_OBJ_BOWSER_WALK")
if set_camera_shake_from_point~=nil then set_camera_shake_from_point(SHAKE_POS_SMALL or 1,o.oPosX,o.oPosY,o.oPosZ)end
end
if a==al and t==40 then foes.sound(o,"SOUND_OBJ2_BOWSER_ROAR")end
if t==2 and(a==N or a==T)then
foes.sound(o,"SOUND_ACTION_KEY_SWISH")
local x,z=foes.ahead(o,520,a==N and 120 or-120)
foes.mark(x,o.oPosY,z,520,a==N and 20 or 12,3)
end
if(a==N and t==20)or(a==T and t==12)or(a==O and t==30)then
foes.sound(o,"SOUND_GENERAL_SWISH_AIR")
end
if a==O and t==2 then
local x,z=foes.ahead(o,600)
foes.mark(x,o.oPosY,z,420,30,3)
foes.sound(o,"SOUND_OBJ_BOWSER_TAIL_PICKUP")
end
if a==R and t==2 then
for k=1,4 do
local x,z=foes.ahead(o,k*260)
foes.mark(x,o.oPosY,z,130,26,3)
end
foes.sound(o,"SOUND_OBJ_BOWSER_INHALING")
end
if a==R and t==24 then foes.sound(o,"SOUND_GENERAL_SWISH_AIR_2")end
if a==ah and t==2 then
local x,z=foes.ahead(o,720)
foes.mark(x,o.oPosY,z,460,36,3)
foes.sound(o,"SOUND_OBJ2_BOWSER_ROAR")
end
if(a==ah and t==36)or(a==O and t==36)or(a==P and t==42)then
local x,z=o.oPosX,o.oPosZ
if a~=P then x,z=foes.ahead(o,720)end
local y=foes.floor_at(x,o.oPosY,z)
if a~=O then foes.wave(x,y,z,a==P and 100 or 60,a==P and 38 or 32,a==P and 28 or 36,1.4,aH)end
foes.sound(o,"SOUND_GENERAL_BIG_POUND")
if set_camera_shake_from_point~=nil then set_camera_shake_from_point(SHAKE_POS_LARGE or 3,x,y,z)end
knight.element_burst(x,y,z,e,a==P and 6 or 4)
if e=="ice"and a~=O then
aJ.frost={x=x,z=z,r=knight.FROST_R,till=(aJ.clock or 0)+knight.FROST_FRAMES}
foes.mark(x,y,z,knight.FROST_R,knight.FROST_FRAMES,1)
end
end
knight.frost_step(o,aJ)
if a==O and t>=36 and t<=58 and t%3==0 then
local x,z=foes.ahead(o,700+(t-36)*40)
knight.element_burst(x,foes.floor_at(x,o.oPosY,z),z,e,1)
end
if a==P and t==1 then
local m=foes.mario_of_gi(aJ.target)
local x,z=aJ.lx,aJ.lz
if x==nil and m~=nil then x,z=m.pos.x,m.pos.z end
if x~=nil then foes.mark(x,o.oPosY,z,340,44,3)end
foes.sound(o,"SOUND_OBJ_KING_BOBOMB_JUMP")
end
if a==av and t==2 then foes.sound(o,"SOUND_OBJ_BOWSER_INHALING")end
if a==am and t==14 then
foes.sound(o,"SOUND_OBJ2_KING_BOBOMB_DAMAGE")
foes.dust(o,0,80)
end
if(aJ.crit or 0)>0 then
aJ.crit=aJ.crit-1
if aJ.crit==29 then knight.held_sound(o,knight.EXPLODE,knight.EXPLODE_FRAMES)end
end
if a==ae then
if t==30 then foes.sound(o,"SOUND_GENERAL_BIG_POUND")end
if t==58 then foes.sound(o,"SOUND_OBJ2_BOWSER_ROAR")end
if t==60 then
local c=aJ.nextAux or aH
foes.wave(o.oPosX,foes.floor_at(o.oPosX,o.oPosY,o.oPosZ),o.oPosZ,100,42,26,1.8,c)
knight.element_burst(o.oPosX,o.oPosY,o.oPosZ,knight.ELEMENTS[c],8)
if set_camera_shake_from_point~=nil then set_camera_shake_from_point(SHAKE_POS_LARGE or 3,o.oPosX,o.oPosY,o.oPosZ)end
end
end
if a==aj then knight.cast_fx(o,aJ,t,e,aH)end
if a==foes.ACT_DEATH and t==1 then foes.sound(o,"SOUND_OBJ_BOWSER_DEFEATED")end
knight.new_fx(o,aJ,t,e,aH)
if knight.v1_fx~=nil then
knight.v1_fx(o,aJ,t,e,aH)
knight.trail_fx(o,aJ,t,e)
end
if a~=U and a~=foes.ACT_DEATH and t%9==0 and e=="fire"then
local x,z=foes.ahead(o,260,-150)
foes.flame(x,o.oPosY+120,z,12,2.4,3)
end
end
knight.heldSounds={}
function knight.sound_source()
local m=gMarioStates~=nil and gMarioStates[0]or nil
local mo=m~=nil and m.marioObj or nil
if mo~=nil and mo.header~=nil and mo.header.gfx~=nil and mo.header.gfx.cameraToObject~=nil then
return mo.header.gfx.cameraToObject
end
return rawget(_G,"gGlobalSoundSource")
end
knight.EXPLODE="SOUND_GENERAL2_BOWSER_EXPLODE"
knight.EXPLODE_FRAMES=96
function knight.held_sound(o,name,frames)
local id=_G[name]
if id==nil or o==nil or play_sound==nil or foes.muted then return false end
local br=knight.sound_source()
if br==nil then return false end
play_sound(id,br)
local bI=(foes.frame or 0)+(frames or 30)
for _,h in ipairs(knight.heldSounds)do
if h.id==id and h.o==o then
h.till,h.vec=math.max(h.till,bI),br
return true
end
end
knight.heldSounds[#knight.heldSounds+1]={id=id,vec=br,o=o,till=bI}
return true
end
function knight.cut_sounds(all)
local now,keep,cut=foes.frame or 0,{},{}
for _,h in ipairs(knight.heldSounds)do
local cl=knight.live(h.o)and foes.state[h.o]or nil
local over=all or now>=h.till or cl==nil or not knight.awake(cl)or cl.act==foes.ACT_DEATH
if over then
cut[#cut+1]=h
else
keep[#keep+1]=h
end
end
for _,h in ipairs(cut)do
local bs=false
for _,k in ipairs(keep)do if k.id==h.id then bs=true end end
if not bs and type(stop_sound)=="function"then
local a5=knight.sound_source()
if a5~=nil and a5~=h.vec then pcall(stop_sound,h.id,a5)end
pcall(stop_sound,h.id,h.vec)
end
end
if#knight.heldSounds>0 and#keep==0 and type(stop_sounds_in_continuous_banks)=="function"then
pcall(stop_sounds_in_continuous_banks)
end
knight.heldSounds=keep
end
knight.FROST_R,knight.FROST_FRAMES,knight.FROST_SPEED=380,120,14
function knight.frost_step(o,bX)
local f=bX.frost
if f==nil then return end
if(bX.clock or 0)>f.till then
bX.frost=nil
return
end
local m=gMarioStates[0]
if m==nil or not foes.alive(m)then return end
local dx,dz=m.pos.x-f.x,m.pos.z-f.z
if dx*dx+dz*dz<=f.r*f.r and(m.pos.y-foes.floor_at(m.pos.x,m.pos.y,m.pos.z))<40 then
if(m.forwardVel or 0)>knight.FROST_SPEED then m.forwardVel=knight.FROST_SPEED end
bX.chilled=true
end
end
function knight.element_burst(x,y,z,e,n)
for k=1,n do
local a=k*2*math.pi/n
local px,pz=x+math.cos(a)*90*(n>1 and 1 or 0),z+math.sin(a)*90*(n>1 and 1 or 0)
if e=="fire"then
foes.flame(px,y+20,pz,22,5,4)
elseif e=="ice"then
foes.fx(foes.FX_SPIKE,foes.FX_MODEL.spike,px,y,pz,34,0.9,1,function(f)f.oFaceAngleYaw=(k*9000)&0xFFFF end)
else
if k==1 then foes.fx(foes.FX_BOLT,foes.FX_MODEL.bolt,x,y,z,8,1,2)end
foes.flame(px,y+20,pz,14,3,6,true)
end
end
end
function knight.cast_fx(o,aP,t,e,bJ)
if t>=2 and(aP.castFor~=aP.seed or aP.castX==nil)then
aP.castFor=aP.seed
foes.sound(o,"SOUND_OBJ_BOWSER_INHALING")
aP.castX,aP.castZ,aP.castYaw=o.oPosX,o.oPosZ,o.oFaceAngleYaw
if e=="fire"then
for k=-2,2 do
for _,cm in ipairs({420,820,1220})do
local x,z=knight.line_point(o,aP,k*20,cm)
foes.mark(x,o.oPosY,z,110,44,0)
end
end
else
for _,p in ipairs(knight.capture_spots(o,aP))do
foes.mark(p.x,p.y,p.z,e=="ice"and 180 or 160,44,bJ)
end
end
end
if t==34 then foes.sound(o,"SOUND_GENERAL2_ROTATING_BLOCK_ALERT")end
if t==46 then
if e=="fire"then knight.held_sound(o,"SOUND_AIR_BOWSER_SPIT_FIRE",28)else foes.sound(o,e=="ice"and"SOUND_OBJ_SNOWMAN_EXPLODE"or"SOUND_GENERAL_EXPLOSION7")end
if set_camera_shake_from_point~=nil then set_camera_shake_from_point(SHAKE_POS_MEDIUM or 2,o.oPosX,o.oPosY,o.oPosZ)end
if e=="ice"then
for _,p in ipairs(aP.spots or{})do
foes.fx(foes.FX_SPIKE,foes.FX_MODEL.spike,p.x,p.y,p.z,60,1.6,1,function(f)f.oFaceAngleYaw=math.random(0,0xFFFF)end)
end
elseif e=="storm"then
for _,p in ipairs(aP.spots or{})do
foes.fx(foes.FX_BOLT,foes.FX_MODEL.bolt,p.x,p.y,p.z,10,1.2,2)
end
end
end
if e=="storm"and t==49 then
for _,p in ipairs(aP.spots or{})do foes.wave(p.x,p.y,p.z,40,28,17,1,2)end
end
if e=="fire"and t>=46 and t<=72 and t%2==0 then
local f=160+(t-46)*48
for k=-2,2 do
local x,z=knight.line_point(o,aP,k*20,f)
foes.flame(x,foes.floor_at(x,o.oPosY,z)+30,z,20,4.5,2)
end
end
end
knight.STORM_WAVES={66,96,126}
knight.STORM_WAVES_FINALE={66,92,118,144}
knight.STORM_TELL=24
knight.STORM_R=230
knight.STORM_APART=520
knight.FIRE_RING={at=48,speed=58,w=70,h=110,r0=220,reach=3300,second=64}
knight.DRAG={from=18,to=80,step=38,turn=0x0380,every=3,rise=6,stay=18,r=120}
knight.SLICK_FRAMES=180
knight.FROST={from=26,to=52,reach=1300,half=26,frames=90,mash=8,sweep=70}
knight.FLY={release=28,out=26,orbit=120,back=24,r=2000,y=220,hit=200}
knight.FLY.total=knight.FLY.out+knight.FLY.orbit+knight.FLY.back
knight.BARE_TAKES=1.5
knight.ROAR={at=18,speed=46,w=120,h=520,r0=200,last=42,near=650,hold=30}
knight.ROAR_COOL=300
knight.FINALE=0.15
knight.SWORD_STATES=7
knight.WIND=2.2
function knight.roll(seed,cn)
local h=((seed or 0)*1103515245+(cn or 0)*2654435761+12345)&0x7FFFFFFF
h=((h~(h>>13))*1274126177)&0x7FFFFFFF
h=h~(h>>16)
return(h%100003)/100003
end
function knight.player_count(c6)
local bK=foes.KINDS.knight or{hp=40,hpPer=20}
return math.max(1,math.floor(((c6.maxHp or bK.hp)-bK.hp)/math.max(1,bK.hpPer)+1.5))
end
function knight.finale(o,co)
if co==nil or co.act==foes.ACT_DEATH then return false end
return(o.oHealth or 0)>0 and(o.oHealth or 0)<=(co.maxHp or o.oHealth or 1)*knight.FINALE
end
function knight.bare(cp)
return cp~=nil and cp.sw~=nil and cp.sw>=0
end
function knight.sword_state(o,bY)
local a,t=bY.act,math.floor(bY.t or 0)
if knight.bare(bY)or(a==ak and t>=knight.FLY.release)then return 6 end
if a==X then
if t>=20 and t<32 then return 1 end
if t>=32 and t<44 then return 2 end
if t>=44 and t<160 then return 3 end
end
if a==aa and t>=20 and t<112 then return 4 end
if bY.fin then return 5 end
return 0
end
function knight.crowded(o,bZ)
local near,here=0,math.max(1,knight.players_in_arena(o))
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
if foes.alive(m)then
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
if dx*dx+dz*dz<knight.ROAR.near*knight.ROAR.near and math.abs(m.pos.y-o.oPosY)<400 then
near=near+1
end
end
end
local need=math.max(3,math.ceil(here*0.3))
if near>=need then bZ.crowd=(bZ.crowd or 0)+1 else bZ.crowd=0 end
return(bZ.crowd or 0)>=knight.ROAR.hold
end
function knight.bolt_spots(o,a6,w)
a6.boltCache=a6.boltCache or{}
local key=tostring(a6.seed or 0)..":"..w
if a6.boltCache[key]~=nil then return a6.boltCache[key]end
local n=math.min(18,7+knight.player_count(a6))
local out={}
local a7=w*1000
for _=1,n do
for _=1,8 do
a7=a7+1
local r=(knight.ARENA-50)*math.sqrt(knight.roll(a6.seed,a7))
local a=2*math.pi*knight.roll(a6.seed,a7+500)
local x,z=o.oHomeX+math.sin(a)*r,o.oHomeZ+math.cos(a)*r
local ok=true
for _,p in ipairs(out)do
local dx,dz=p.x-x,p.z-z
if dx*dx+dz*dz<knight.STORM_APART*knight.STORM_APART then ok=false break end
end
if ok then
out[#out+1]={x=x,z=z,y=foes.floor_at(x,o.oHomeY+400,z)}
break
end
end
end
a6.boltCache={[key]=out}
return out
end
function knight.storm_waves(c7)
return c7.fin and knight.STORM_WAVES_FINALE or knight.STORM_WAVES
end
function knight.fire_rings(cN)
local f=knight.FIRE_RING
if(cN.aux or 0)>=2 or cN.fin then return{f.at,f.second}end
return{f.at}
end
function knight.blade_at(o,b_,s)
local F=knight.FLY
local yaw=(b_.throwYaw or o.oFaceAngleYaw or 0)/32768*math.pi
local hx,hz=b_.throwX or o.oPosX,b_.throwZ or o.oPosZ
local c8,c9=hx+math.sin(yaw)*1500-o.oHomeX,hz+math.cos(yaw)*1500-o.oHomeZ
local cq=math.atan(c8,c9)
local dir=((b_.seed or 0)%2==0)and 1 or-1
local y=o.oHomeY+F.y
local function aK(a)return o.oHomeX+math.sin(a)*F.r,o.oHomeZ+math.cos(a)*F.r end
if s<=F.out then
local k=s/F.out
local sx,sz=hx+math.sin(yaw)*300,hz+math.cos(yaw)*300
local da,db=aK(cq)
return sx+(da-sx)*k,y,sz+(db-sz)*k
elseif s<=F.out+F.orbit then
local x,z=aK(cq+dir*2*math.pi*(s-F.out)/F.orbit)
return x,y,z
end
local k=math.min(1,(s-F.out-F.orbit)/F.back)
local cO,cP=aK(cq)
return cO+(o.oPosX-cO)*k,y+(o.oPosY+500-y)*k,cP+(o.oPosZ-cP)*k
end
function knight.drag_step(o,bk,t)
local D=knight.DRAG
if t==D.from or bk.drag==nil or bk.drag.seed~=bk.seed then
local x,z=foes.ahead(o,650,-170)
bk.drag={seed=bk.seed,x=x,z=z,yaw=o.oFaceAngleYaw or 0,pts={},t=t}
end
local d=bk.drag
if t<=d.t or t>D.to then return d end
d.t=t
local m=foes.mario_of_gi(bk.target)
if m~=nil and foes.alive(m)then d.yaw=foes.turn(d.yaw,foes.yaw_to(d.x,d.z,m.pos.x,m.pos.z),D.turn)end
local a=d.yaw/32768*math.pi
d.x,d.z=d.x+math.sin(a)*D.step,d.z+math.cos(a)*D.step
if(t-D.from)%D.every==0 then
local p={x=d.x,z=d.z,born=t,y=foes.floor_at(d.x,o.oPosY+300,d.z)}
d.pts[#d.pts+1]=p
p.fresh=true
end
return d
end
knight.slick={}
function knight.add_slick(x,z,r,frames,tag)
knight.slick[#knight.slick+1]={x=x,z=z,r=r,till=(foes.frame or 0)+frames,tag=tag}
end
function knight.slick_under(m)
if m==nil or m.playerIndex~=0 or#knight.slick==0 then return false end
local now=foes.frame or 0
for i=#knight.slick,1,-1 do
local p=knight.slick[i]
if now>p.till then
table.remove(knight.slick,i)
else
local dx,dz=m.pos.x-p.x,m.pos.z-p.z
if dx*dx+dz*dz<=p.r*p.r then return true end
end
end
return false
end
if type(hook_event)=="function"and HOOK_MARIO_OVERRIDE_FLOOR_CLASS~=nil then
hook_event(HOOK_MARIO_OVERRIDE_FLOOR_CLASS,function(m,b0)
if knight.slick_under(m)then return SURFACE_CLASS_VERY_SLIPPERY end
end)
end
knight.frozen=nil
function knight.freeze_me(m)
if knight.frozen~=nil or not foes.can_be_hurt(m)then return false end
knight.frozen={till=(foes.frame or 0)+knight.FROST.frames,n=0,last=0,x=m.pos.x,y=m.pos.y,z=m.pos.z,
gen=OF.roomGen}
local pu=OF.powerups
if pu~=nil and type(pu.wound)=="function"then pu.wound(m,1)else m.hurtCounter=math.min(250,(m.hurtCounter or 0)+4)end
foes.sound_at(m.pos.x,m.pos.y,m.pos.z,"SOUND_OBJ_SNOWMAN_EXPLODE")
for k=1,5 do
local a=k*2*math.pi/5
knight.frozen.fx=knight.frozen.fx or{}
knight.frozen.ser=knight.frozen.ser or{}
knight.frozen.fx[k]=foes.fx(foes.FX_SPIKE,foes.FX_MODEL.spike,m.pos.x+math.sin(a)*50,m.pos.y,
m.pos.z+math.cos(a)*50,knight.FROST.frames,0.9,1,function(f)f.oFaceAngleYaw=(k*13107)&0xFFFF end)
knight.frozen.ser[k]=foes.fx_ser(knight.frozen.fx[k])
end
return true
end
function knight.frozen_tick()
local f=knight.frozen
if f==nil then return end
local m=gMarioStates[0]
if m==nil then knight.frozen=nil return end
if f.gen~=OF.roomGen then
knight.frozen=nil
m.freeze=0
return
end
local cQ=m.controller~=nil and(m.controller.rawStickX or 0)or 0
local sy=m.controller~=nil and(m.controller.rawStickY or 0)or 0
local v=math.abs(cQ)>=math.abs(sy)and cQ or sy
if v>50 and f.last<=0 then f.n,f.last=f.n+1,1 elseif v<-50 and f.last>=0 then f.n,f.last=f.n+1,-1 end
if f.n>=knight.FROST.mash or(foes.frame or 0)>f.till or not foes.alive(m)then
knight.frozen=nil
m.freeze=0
m.invincTimer=math.max(m.invincTimer or 0,30)
foes.sound_at(m.pos.x,m.pos.y,m.pos.z,"SOUND_GENERAL_BREAK_BOX")
for k,s in ipairs(f.fx or{})do
if foes.fx_ours(s,f.gen,f.ser[k])then s.oHealth=math.min(s.oHealth or 0,(s.oTimer or 0)+6)end
end
return
end
m.freeze=math.max(m.freeze or 0,2)
m.pos.x,m.pos.z=f.x,f.z
m.vel.x,m.vel.z,m.forwardVel=0,0,0
end
knight.decals=setmetatable({},{__mode="k"})
function knight.arena_change(o,dr,e)
local aQ=knight.decals[o]
for k,f in ipairs(aQ or{})do
if foes.fx_ours(f,aQ.gen,aQ.ser~=nil and aQ.ser[k]or nil)then obj_mark_for_deletion(f)end
end
knight.decals[o]=nil
for i=#knight.slick,1,-1 do
if knight.slick[i].tag=="crust"then table.remove(knight.slick,i)end
end
local y=foes.floor_at(o.oHomeX,o.oHomeY+400,o.oHomeZ)
foes.wave(o.oHomeX,y,o.oHomeZ,200,70,34,1.2,e%3)
end
function knight.wind_tick(o,cr)
if(cr.aux or 0)~=2 or not knight.awake(cr)or cr.act==foes.ACT_DEATH then return end
local m=gMarioStates[0]
if not foes.alive(m)or knight.frozen~=nil then return end
local dx,dz=m.pos.x-o.oHomeX,m.pos.z-o.oHomeZ
if dx*dx+dz*dz>(knight.ARENA-200)^2 or math.abs(m.pos.y-o.oHomeY)>600 then return end
local a=(foes.frame or 0)/30*0.05
m.pos.x=m.pos.x+math.sin(a)*knight.WIND
m.pos.z=m.pos.z+math.cos(a)*knight.WIND
end
local function aR(level)
if OF.util.asks(OF.warden,"flash")then OF.warden.flash(level)end
end
function knight.new_strikes(o,aE,list)
local a,t=aE.act,math.floor(aE.t or 0)
if a==X then
for w,at in ipairs(knight.storm_waves(aE))do
local s0=at+knight.STORM_TELL
if t>=s0 and t<=s0+5 then
for _,p in ipairs(knight.bolt_spots(o,aE,w))do
list[#list+1]={kind="disc",x=p.x,z=p.z,r=knight.STORM_R,baseY=p.y,y0=-40,
y1=900,dmg=2,kb="heavy",el="storm",id=ai(aE,"l"..w),sx=p.x,sz=p.z}
end
end
end
elseif a==aa then
local F=knight.FIRE_RING
local x,z=foes.ahead(o,360)
for k,at in ipairs(knight.fire_rings(aE))do
local r=F.r0+(t-at)*F.speed
if t>=at and r<=F.reach then
list[#list+1]={kind="ring",x=x,z=z,r=r,w=F.w,h=F.h,y0=-60,y1=160,
dmg=2,kb="heavy",el="fire",id=ai(aE,"fr"..k),sx=x,sz=z}
end
end
elseif a==ad and aE.drag~=nil then
local D=knight.DRAG
for _,p in ipairs(aE.drag.pts)do
local b9=t-p.born
if b9>=D.rise and b9<=D.stay then
list[#list+1]={kind="disc",x=p.x,z=p.z,r=D.r,baseY=p.y,y0=-40,y1=330,
dmg=2,kb="launch",el="ice",id=ai(aE,"d"),sx=p.x-1,sz=p.z}
end
end
elseif a==aq then
if t>=16 and t<=19 then
list[#list+1]={kind="arc",r0=60,r1=760,a0=-5,a1=80,y0=-30,y1=650,dmg=2,kb="heavy",id=ai(aE,"pl")}
elseif t>=30 and t<=33 then
list[#list+1]={kind="arc",r0=60,r1=760,a0=-80,a1=5,y0=-30,y1=650,dmg=2,kb="heavy",id=ai(aE,"pr")}
end
elseif a==ay then
local cs=knight.ROAR
if t>=cs.at and t<=cs.last then
list[#list+1]={kind="ring",x=o.oPosX,z=o.oPosZ,r=cs.r0+(t-cs.at)*cs.speed,w=cs.w,h=cs.h,
y0=-60,y1=600,dmg=1,kb="heavy",id=ai(aE)}
end
end
if knight.bare(aE)and aE.sw>2 then
local x,y,z=knight.blade_at(o,aE,aE.sw)
list[#list+1]={kind="disc",x=x,z=z,r=knight.FLY.hit,baseY=y-knight.FLY.y,y0=-40,
y1=knight.FLY.y+140,dmg=2,kb="heavy",el=el(aE),id="blade"..tostring(aE.seed or 0),sx=x,sz=z}
end
end
function knight.new_fx(o,st,t,e,bL)
local a=st.act
if knight.awake(st)and a~=foes.ACT_DEATH and(foes.frame or 0)%5==0 then
local k=foes.frame or 0
local ca=(k*2.399)%(2*math.pi)
local x,z=o.oPosX+math.sin(ca)*170,o.oPosZ+math.cos(ca)*120
local y=o.oPosY+250+(k*37)%650
local pe=st.fin and(k//5)%3 or(st.aux or 0)
if pe==0 then
foes.flame(x,y,z,18,1.3,7)
elseif pe==1 then
foes.flame(x,y,z,18,1.0,4,true)
else
foes.fx(foes.FX_FLAME,E_MODEL_SPARKLES or E_MODEL_BLUE_FLAME,x,y,z,14,1.2,0,function(f)f.oVelY=9 end)
end
end
if a==X then
if t==2 then foes.sound(o,"SOUND_OBJ_BOWSER_INHALING")end
if t==20 or t==32 or t==44 then foes.sound(o,"SOUND_GENERAL2_ROTATING_BLOCK_ALERT")end
if t==58 then
local x,z=foes.ahead(o,40,-180)
foes.fx(foes.FX_BOLT,foes.FX_MODEL.bolt,x,o.oPosY+1500,z,14,1.4,2)
foes.fx(foes.FX_BOLT,foes.FX_MODEL.bolt,x,o.oPosY+2900,z,14,1.4,2)
foes.sound(o,"SOUND_GENERAL_VOLCANO_EXPLOSION")
aR(2)
if set_camera_shake_from_point~=nil then set_camera_shake_from_point(SHAKE_POS_MEDIUM or 2,o.oPosX,o.oPosY,o.oPosZ)end
end
for w,at in ipairs(knight.storm_waves(st))do
if t==at then
for _,p in ipairs(knight.bolt_spots(o,st,w))do
foes.mark(p.x,p.y,p.z,knight.STORM_R,knight.STORM_TELL+6,4)
end
foes.sound(o,"SOUND_GENERAL2_ROTATING_BLOCK_ALERT")
elseif t==at+knight.STORM_TELL then
for _,p in ipairs(knight.bolt_spots(o,st,w))do
foes.fx(foes.FX_BOLT,foes.FX_MODEL.bolt,p.x,p.y,p.z,9,1.1,2)
end
foes.sound(o,"SOUND_GENERAL_BOWSER_BOMB_EXPLOSION")
aR(w%2==0 and 2 or 1)
elseif t==at+knight.STORM_TELL+2 then
for _,p in ipairs(knight.bolt_spots(o,st,w))do foes.wave(p.x,p.y,p.z,40,22,10,0.8,2)end
end
end
elseif a==aa then
local F=knight.FIRE_RING
if t==2 then
foes.sound(o,"SOUND_OBJ_BOWSER_SPINNING")
local x,z=foes.ahead(o,360)
foes.mark(x,o.oPosY,z,520,F.at,3)
end
if t==20 then knight.held_sound(o,"SOUND_AIR_BLOW_FIRE",28)end
if t>=20 and t<46 and t%3==0 then
local x,z=foes.ahead(o,200,-170)
foes.flame(x,o.oPosY+300+(t%9)*30,z,12,2.2,3)
end
local x,z=foes.ahead(o,360)
local y=foes.floor_at(x,o.oPosY,z)
for _,at in ipairs(knight.fire_rings(st))do
if t==at then
local bM=math.floor((F.reach-F.r0)/F.speed)
foes.wave(x,y,z,F.r0,F.speed,bM,2.4,0)
foes.wave(x,y,z,F.r0-30,F.speed,bM,1.0,3)
knight.element_burst(x,y,z,"fire",6)
foes.sound(o,"SOUND_GENERAL_BIG_POUND")
knight.held_sound(o,"SOUND_AIR_BOWSER_SPIT_FIRE",24)
if set_camera_shake_from_point~=nil then set_camera_shake_from_point(SHAKE_POS_LARGE or 3,x,y,z)end
end
end
if t>=F.at and t<112 and t%6==0 then foes.flame(x,y+40,z,14,3.2,3)end
elseif a==ad then
if t==2 then foes.sound(o,"SOUND_OBJ_BOWSER_TAIL_PICKUP")end
if t>=knight.DRAG.from and t<=knight.DRAG.to then
local d=knight.drag_step(o,st,t)
local p=d.pts[#d.pts]
if p~=nil and p.fresh then
p.fresh=false
foes.mark(p.x,p.y,p.z,130,knight.DRAG.rise+4,1)
foes.sound_at(p.x,p.y,p.z,"SOUND_OBJ_SNOW_SAND1")
if#d.pts%4==1 then
knight.add_slick(p.x,p.z,280,knight.SLICK_FRAMES)
foes.mark(p.x,p.y,p.z,280,knight.SLICK_FRAMES,1)
end
end
end
if st.drag~=nil then
for _,p in ipairs(st.drag.pts)do
if t-p.born==knight.DRAG.rise then
foes.fx(foes.FX_SPIKE,foes.FX_MODEL.spike,p.x,p.y,p.z,knight.DRAG.stay-knight.DRAG.rise+10,1.3,1,
function(f)f.oFaceAngleYaw=(p.born*9000)&0xFFFF end)
end
end
end
elseif a==ap then
local bz=knight.FROST
if t==2 then
foes.sound(o,"SOUND_OBJ_BOWSER_INHALING")
for _,cR in ipairs({-bz.sweep,-bz.sweep/2,0,bz.sweep/2,bz.sweep})do
local yaw=(o.oFaceAngleYaw or 0)/32768*math.pi+math.rad(cR)
for k,bN in ipairs({450,900})do
foes.mark(o.oPosX+math.sin(yaw)*bN,o.oPosY,o.oPosZ+math.cos(yaw)*bN,140+k*60,bz.from,1)
end
end
end
if t>=bz.from and t<=bz.to then
if t%2==0 then
for k=-1,1 do
local yaw=(o.oFaceAngleYaw or 0)/32768*math.pi+math.rad(k*18)
local bl=200+((t-bz.from)%12)*100
foes.flame(o.oPosX+math.sin(yaw)*bl,o.oPosY+700-bl*0.5,o.oPosZ+math.cos(yaw)*bl,
10,3.0,-4,true)
end
end
if t==bz.from then knight.held_sound(o,"SOUND_AIR_HOWLING_WIND",bz.to-bz.from+6)end
local m=gMarioStates[0]
if m~=nil and foes.alive(m)and(st.frostHit or-1)~=st.seed then
local cS,dc,bA,dd=foes.local_of(o,m.pos.x,m.pos.z)
if cS>0 and dd<=bz.reach and math.abs(bA)<=bz.half and m.pos.y<o.oPosY+700 then
if knight.freeze_me(m)then st.frostHit=st.seed end
end
end
end
elseif a==ak then
if t==4 then
foes.sound(o,"SOUND_OBJ_BOWSER_TAIL_PICKUP")
for k=0,23 do
local cb=k*math.pi/12
foes.mark(o.oHomeX+math.sin(cb)*knight.FLY.r,o.oHomeY,o.oHomeZ+math.cos(cb)*knight.FLY.r,150,
knight.FLY.release+knight.FLY.out+knight.FLY.orbit-4,3)
end
end
if t==knight.FLY.release then
st.sw,st.throwYaw,st.throwX,st.throwZ=0,o.oFaceAngleYaw,o.oPosX,o.oPosZ
foes.sound(o,"SOUND_OBJ_BOWSER_SPINNING")
end
elseif a==aq then
if t==2 or t==18 then
local x,z=foes.ahead(o,520,t==2 and 200 or-200)
foes.mark(x,o.oPosY,z,300,14,3)
foes.sound(o,"SOUND_ACTION_KEY_SWISH")
end
if t==16 or t==30 then foes.sound(o,"SOUND_GENERAL_SWISH_AIR")end
elseif a==ay then
if t==1 then
foes.mark(o.oPosX,o.oPosY,o.oPosZ,950,knight.ROAR.at,3)
foes.sound(o,"SOUND_OBJ_BOWSER_INHALING")
end
if t==knight.ROAR.at then
foes.sound(o,"SOUND_OBJ2_BOWSER_ROAR")
foes.wave(o.oPosX,foes.floor_at(o.oPosX,o.oPosY,o.oPosZ),o.oPosZ,knight.ROAR.r0,knight.ROAR.speed,
knight.ROAR.last-knight.ROAR.at,3.0,bL%3)
if set_camera_shake_from_point~=nil then set_camera_shake_from_point(SHAKE_POS_LARGE or 3,o.oPosX,o.oPosY,o.oPosZ)end
end
end
if st.sw~=nil then
if st.sw>=0 and a~=ak or(a==ak and t>knight.FLY.release)then st.sw=st.sw+1 end
local b=knight.blade and knight.blade[o]or nil
if st.sw>knight.FLY.total then
st.sw=nil
if foes.fx_ours(b,knight.bladeGen[o],knight.bladeSer[o])then obj_mark_for_deletion(b)end
knight.blade[o]=nil
foes.sound(o,"SOUND_GENERAL_BIG_POUND")
else
if not foes.fx_ours(b,knight.bladeGen[o],knight.bladeSer[o])then
b=foes.fx(foes.FX_HELD,foes.FX_MODEL.blade,o.oPosX,o.oPosY+500,o.oPosZ,9999,1.0,(st.aux or 0)%3)
knight.blade[o],knight.bladeGen[o],knight.bladeSer[o]=b,OF.roomGen,foes.fx_ser(b)
end
if b~=nil then
local x,y,z=knight.blade_at(o,st,math.max(0,st.sw))
b.oPosX,b.oPosY,b.oPosZ=x,y,z
if st.sw%6==0 then foes.sound_at(x,y,z,"SOUND_OBJ_BOWSER_SPINNING")end
end
end
end
if a==al and t==44 then knight.arena_change(o,st,st.aux or 0)end
if a==ae and t==30 then
knight.held_sound(o,knight.EXPLODE,knight.EXPLODE_FRAMES)
aR(1)
end
if a==ae and t==60 then
knight.arena_change(o,st,st.nextAux or st.aux or 0)
aR(2)
end
if st.fin and not st.finSeen then
st.finSeen=true
foes.sound(o,"SOUND_OBJ2_BOWSER_ROAR")
knight.element_burst(o.oPosX,o.oPosY,o.oPosZ,"storm",6)
aR(2)
end
if a==ao or a==U then st.finSeen=false end
end
knight.blade=setmetatable({},{__mode="k"})
knight.bladeGen=setmetatable({},{__mode="k"})
knight.bladeSer=setmetatable({},{__mode="k"})
local ab,ag,J,az,aw,ax=31,32,33,34,35,36
knight.A.SWEEP,knight.A.HOLD,knight.A.CRESCENT,knight.A.BLOOM=ab,ag,J,az
knight.A.SUMMON,knight.A.DASH=aw,ax
knight.V1_ACTS={[ab]="sweep",[ag]="hold",[J]="crescent",[az]="bloom",
[aw]="summon",[ax]="dash"}
for a,clip in pairs(knight.V1_ACTS)do knight.CLIP[a]=clip end
knight.RECOVER[ab],knight.RECOVER[ag],knight.RECOVER[J]=44,40,30
knight.RECOVER[az],knight.RECOVER[aw],knight.RECOVER[ax]=36,30,40
knight.SWEEP={at=24,last=31,r=1150,h=170,behind=110,near=1300,cool=260}
knight.HOLD={up=40,fall=46,delays={0,14,28},len=96,reach=1250,side=180,line=70,lineFrom=900}
knight.CRESCENT={cuts={{at=26,c=-35},{at=46,c=35},{at=66,c=180,late=true}},
r0=260,speed=62,w=80,h=140,hw=60}
knight.BLOOM={first={at=34,bands={{450,200},{1450,200},{2300,150}}},
second={at=70,bands={{950,300},{1950,300}}},tell=30,h=330,gap=760}
knight.SUMMON={waves={40,62,84},tell=26,r=280,extra=3}
knight.DASH={from=10,run=34,aim=10,go=10,speed=120,runs=3,burst=22,r=170,body=320}
knight.DASH.len=knight.DASH.from+knight.DASH.run*knight.DASH.runs+14
knight.BIG_COOL,knight.BIG_COOL_FINALE=420,260
knight.COMBOS={
[0]={[O]={ag,0.45},[R]={J,0.3},[ag]={ab,0.25}},
[1]={[R]={ab,0.5},[J]={az,0.35},[T]={ag,0.4},
[ah]={J,0.4}},
[2]={[ax]={ah,0.6},[P]={ab,0.55},[J]={ag,0.45},
[ag]={J,0.4}},
}
function knight.hold_delay(de)
local d=knight.HOLD.delays
return d[((de.seed or 0)%#d)+1]
end
function knight.hold_fall(df)return knight.HOLD.fall+knight.hold_delay(df)end
function knight.hold_time(o,cT)
local t,H,dl=cT.t or 0,knight.HOLD,knight.hold_delay(cT)
if t<H.up then return t end
if t<H.up+dl then return H.up-2+2*math.abs(math.sin(t*0.7))end
return t-dl
end
function knight.dash_time(o,dg)
local t,D=dg.t or 0,knight.DASH
if t<D.from then return 0 end
local s=t-D.from
if s>=D.run*D.runs then return D.run end
return s%D.run
end
function knight.v1_len(cU)
local a=cU.act
if a==ag then return knight.HOLD.len+knight.hold_delay(cU)end
if a==ax then return knight.DASH.len end
return foes.clip_len(foes.REELS.knight,knight.V1_ACTS[a])
end
function knight.behind(o)
local n=0
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
if foes.alive(m)and math.abs(m.pos.y-o.oPosY)<500 then
local _,_,bB,d=foes.local_of(o,m.pos.x,m.pos.z)
if d<knight.SWEEP.near and math.abs(bB)>knight.SWEEP.behind then n=n+1 end
end
end
return n
end
function knight.add_threat(b1,ct,cV)
if ct==nil then return end
b1.threat=b1.threat or{}
b1.threat[ct]=(b1.threat[ct]or 0)+30*(cV or 1)
end
function knight.fade_threat(cu)
if cu.threat==nil then return end
for dh,v in pairs(cu.threat)do
v=v*0.996
cu.threat[dh]=v>0.5 and v or nil
end
end
function knight.pick_target(o,aG)
aG.lastOn=aG.lastOn or{}
aG.moves=(aG.moves or 0)+1
local best,aS,n=nil,-1e9,0
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
if foes.alive(m)and knight.in_arena(o,m.pos.x,m.pos.z)and math.abs(m.pos.y-o.oHomeY)<1500 then
n=n+1
local gi=foes.gi_of(i)
local dx,dz=m.pos.x-o.oPosX,m.pos.z-o.oPosZ
local d=math.sqrt(dx*dx+dz*dz)
local cv=aG.moves-(aG.lastOn[gi]or(aG.moves-6))
local score=(aG.threat~=nil and aG.threat[gi]or 0)+900/(1+d/450)+40*math.min(cv,8)
+math.random()*120
if gi==aG.target and(aG.streak or 0)>=3 then score=score-100000 end
if score>aS then best,aS=gi,score end
end
end
if best==nil then return nil end
if best==aG.target then aG.streak=(aG.streak or 0)+1 else aG.streak=1 end
aG.target=best
aG.lastOn[best]=aG.moves
return best
end
function knight.choose_v1(o,a8,d,r)
local e,a0=a8.aux or 0,knight.finale(o,a8)
if(a8.sweepCool or 0)==0 and knight.behind(o)>0 and r<0.7 then
a8.sweepCool=knight.SWEEP.cool
return ab
end
if(a8.bigCool or 0)==0 and r>0.55 then
local aD={}
if e==0 or a0 then aD[#aD+1]=aw end
if e==1 or a0 then aD[#aD+1]=az end
if e==2 or a0 then aD[#aD+1]=ax end
if e>=1 and not a0 then aD[#aD+1]=aw end
a8.bigCool=a0 and knight.BIG_COOL_FINALE or knight.BIG_COOL
return aD[math.random(1,#aD)]
end
local w
if d<700 then
w={{N,30},{ah,12},{R,8},{ag,14},{ab,8},
{av,d<460 and 7 or 0},{J,6}}
elseif d<1450 then
w={{R,18},{J,24},{ag,10},{P,14},
{aj,(a8.castCool or 0)==0 and 16 or 0}}
else
w={{P,26},{J,22},{aj,(a8.castCool or 0)==0 and 22 or 0},
{ax,(e>=2 or a0)and 12 or 0}}
end
local bO=0
for _,p in ipairs(w)do bO=bO+p[2]end
local pick=math.random()*bO
for _,p in ipairs(w)do
pick=pick-p[2]
if pick<=0 and p[2]>0 then
if p[1]==ab then a8.sweepCool=knight.SWEEP.cool end
return p[1]
end
end
return N
end
function knight.combo(o,b2,d,after)
local row=knight.COMBOS[(b2.aux or 0)%3]
if knight.finale(o,b2)then row=knight.COMBOS[(b2.seed or 0)%3]end
local c=row~=nil and row[after]or nil
if c==nil or(b2.chainDepth or 0)>=2 then return nil end
if c[1]==ab and knight.behind(o)==0 and d>900 then return nil end
if math.random()<c[2]then return c[1]end
return nil
end
function knight.v1_think(o,aY,m,d,yaw)
local a,t=aY.act,math.floor(aY.t or 0)
if a==ax then
local D=knight.DASH
local s=t-D.from
local k=s>=0 and s//D.run or-1
local w=s>=0 and s%D.run or-1
if k>=0 and k<D.runs and w<D.aim then
foes.stand(o)
if w==0 and k>0 then knight.pick_target(o,aY)end
local tm=foes.mario_of_gi(aY.target)
if tm~=nil then
local ty=foes.yaw_to(o.oPosX,o.oPosZ,tm.pos.x,tm.pos.z)
foes.face(o,ty,0x800)
aY.dashYaw=ty
end
elseif k>=0 and k<D.runs and w<D.aim+D.go then
foes.steer(o,aY.dashYaw or o.oFaceAngleYaw,D.speed,0)
local dx,dz=o.oPosX-o.oHomeX,o.oPosZ-o.oHomeZ
if dx*dx+dz*dz>(knight.RING_R-300)^2 then foes.stand(o)end
else
foes.stand(o)
end
elseif a==ag then
foes.stand(o)
if t<knight.HOLD.up and m~=nil then foes.face(o,yaw,0x260)end
elseif a==J then
foes.stand(o)
if m~=nil and(t<22 or(t>30 and t<42))then foes.face(o,yaw,0x300)end
elseif a==ab then
foes.stand(o)
else
foes.stand(o)
if m~=nil and t<20 then foes.face(o,yaw,0x300)end
end
if t>=knight.v1_len(aY)then
local cW=knight.finale(o,aY)
aY.cool=math.floor((knight.RECOVER[a]or 30)*(cW and 0.6 or 1))
foes.set_act(o,aY,foes.ACT_IDLE)
end
end
function knight.v1_rec(o,a9)
local r=a9.v1
if r==nil or r.act~=a9.act or r.seed~=a9.seed or(a9.t or 0)<(r.t or 0)-8 then
r={act=a9.act,seed=a9.seed,x=o.oPosX,y=o.oPosY,z=o.oPosZ,yaw=o.oFaceAngleYaw or 0,
spots={},cuts={},trail={},t=a9.t or 0}
a9.v1=r
end
r.t=a9.t or 0
return r
end
function knight.summon_spots(o,cw,w)
local out={}
for i=0,(MAX_PLAYERS or 16)-1 do
local m=gMarioStates[i]
if foes.alive(m)and knight.in_arena(o,m.pos.x,m.pos.z)then
out[#out+1]={x=m.pos.x,z=m.pos.z,y=foes.floor_at(m.pos.x,m.pos.y,m.pos.z)}
end
end
local b3=knight.SUMMON.extra+knight.player_count(cw)//3
for k=1,b3 do
local rr=(knight.RING_R-200)*math.sqrt(knight.roll(cw.seed,w*100+k))
local cX=2*math.pi*knight.roll(cw.seed,w*100+k+50)
local x,z=o.oHomeX+math.sin(cX)*rr,o.oHomeZ+math.cos(cX)*rr
out[#out+1]={x=x,z=z,y=foes.floor_at(x,o.oHomeY+400,z)}
end
return out
end
function knight.tell(x,y,z,r,frames,bd)
foes.mark(x,y,z,r,frames+4,bd)
foes.fx(foes.FX_FILL,foes.FX_MODEL.fill,x,foes.floor_at(x,y,z)+4,z,frames,r/100,bd)
end
function knight.slash_fx(o,x,y,z,yaw,r0,speed,cx,bP,pitch,spin)
return foes.fx(foes.FX_SLASH,foes.FX_MODEL.slash,x,y,z,cx,1.0,bP,function(f)
f.oFaceAngleYaw=yaw&0xFFFF
f.oFaceAnglePitch=pitch or 0
f.oVelY,f.oForwardVel=r0,speed
f.oAngleVelYaw=spin or 0
end)
end
function knight.pillar_fx(x,y,z,r,height,cy,bQ)
return foes.fx(foes.FX_PILLAR,foes.FX_MODEL.pillar,x,y,z,cy,r/100,bQ,function(f)
f.oVelY=height/1000
end)
end
local bR={fire=0,ice=1,storm=2}
function knight.v1_strikes(o,aL,list)
local a,t=aL.act,math.floor(aL.t or 0)
if knight.V1_ACTS[a]==nil then return end
local e=el(aL)
local r=knight.v1_rec(o,aL)
if a==ab then
local S=knight.SWEEP
if t>=S.at and t<=S.last then
list[#list+1]={kind="arc",r0=0,r1=S.r,a0=-180,a1=180,y0=-40,y1=S.h,dmg=2,
kb="heavy",id=ai(aL,"sw")}
end
elseif a==ag then
local H,aW=knight.HOLD,knight.hold_fall(aL)
if t>=aW and t<=aW+4 then
list[#list+1]={kind="box",f0=0,f1=H.reach,s0=-H.side,s1=H.side,y0=-40,y1=650,
dmg=3,kb="launch",el=e,id=ai(aL,"h")}
end
if t>=aW+2 and t<=aW+26 then
local f=H.lineFrom+(t-aW-2)*H.line
if f<knight.RING_R+400 then
local x,z=foes.ahead(o,f)
list[#list+1]={kind="disc",x=x,z=z,r=190,y0=-40,y1=170,dmg=2,kb="heavy",
el=e,id=ai(aL,"hl"),sx=o.oPosX,sz=o.oPosZ}
end
end
elseif a==J then
local C=knight.CRESCENT
for k,cut in ipairs(C.cuts)do
if not cut.late or(aL.aux or 0)>=1 or knight.finale(o,aL)then
local c=r.cuts[k]
local cc=C.r0+(t-cut.at)*C.speed
if c~=nil and t>=cut.at and cc<=knight.RING_R+300 then
list[#list+1]={kind="band",x=c.x,z=c.z,yaw=c.yaw,c=cut.c,hw=C.hw,r=cc,
w=C.w,h=C.h,y0=-60,y1=C.h+60,dmg=2,kb="heavy",el=e,
id=ai(aL,"c"..k),sx=c.x,sz=c.z}
end
end
end
elseif a==az then
local B=knight.BLOOM
for k,bS in ipairs({B.first,B.second})do
if t>=bS.at and t<=bS.at+4 then
for j,band in ipairs(bS.bands)do
list[#list+1]={kind="ring",x=r.x,z=r.z,r=band[1],w=band[2],h=B.h,y0=-60,
y1=B.h+80,dmg=2,kb="launch",el="ice",id=ai(aL,"b"..k..j),
sx=r.x,sz=r.z}
end
end
end
elseif a==aw then
local S=knight.SUMMON
for w,at in ipairs(S.waves)do
local spots=r.spots[w]
if spots~=nil and t>=at and t<=at+4 then
for _,p in ipairs(spots)do
list[#list+1]={kind="disc",x=p.x,z=p.z,r=S.r,baseY=p.y,y0=-40,y1=700,
dmg=2,kb="heavy",el="fire",id=ai(aL,"m"..w),sx=p.x,sz=p.z}
end
end
end
elseif a==ax then
local D=knight.DASH
local s=t-D.from
local w=s>=0 and s%D.run or-1
if s>=0 and s<D.run*D.runs and w>=D.aim and w<D.aim+D.go then
list[#list+1]={kind="disc",x=o.oPosX,z=o.oPosZ,r=D.body,y0=-40,y1=800,dmg=2,
kb="heavy",el="storm",id=ai(aL,"d"..(s//D.run))}
end
for _,p in ipairs(r.trail)do
if t>=p.born+D.burst and t<=p.born+D.burst+3 then
list[#list+1]={kind="disc",x=p.x,z=p.z,r=D.r,baseY=p.y,y0=-40,y1=900,
dmg=2,kb="heavy",el="storm",id=ai(aL,"t"..p.run),sx=p.x,sz=p.z}
end
end
end
end
function knight.v1_fx(o,bC,t,e,cY)
local a=bC.act
if knight.V1_ACTS[a]==nil then return end
local r=knight.v1_rec(o,bC)
local ec=bR[e]or 0
local fy=foes.floor_at(o.oPosX,o.oPosY,o.oPosZ)
if a==ab then
local S=knight.SWEEP
if t==2 then
knight.tell(o.oPosX,fy,o.oPosZ,S.r,S.at-2,3)
foes.sound(o,"SOUND_OBJ_BOWSER_TAIL_PICKUP")
end
if t==S.at-6 then foes.sound(o,"SOUND_ACTION_KEY_SWISH")end
if t==S.at then
for k=0,2 do
knight.slash_fx(o,o.oPosX,fy+90,o.oPosZ,(o.oFaceAngleYaw or 0)+k*0x5555,S.r*0.92,0,12,3,
0,0x1400)
end
foes.wave(o.oPosX,fy,o.oPosZ,200,64,15,0.8,ec%3)
foes.sound(o,"SOUND_GENERAL_SWISH_AIR")
foes.sound(o,"SOUND_OBJ_BOWSER_SPINNING")
end
if t>=S.at and t<=S.last and t%2==0 then
local cd=(o.oFaceAngleYaw or 0)/32768*math.pi+(t-S.at)*0.9
foes.flame(o.oPosX+math.sin(cd)*900,fy+40,o.oPosZ+math.cos(cd)*900,12,2.0,1,e=="ice")
end
elseif a==ag then
local H,aM=knight.HOLD,knight.hold_fall(bC)
if t==2 then
foes.sound(o,"SOUND_OBJ_BOWSER_INHALING")
for k=1,4 do
local x,z=foes.ahead(o,k*300)
foes.mark(x,fy,z,180,aM+2,3)
end
local x,z=foes.ahead(o,700)
foes.fx(foes.FX_FILL,foes.FX_MODEL.fill,x,fy+4,z,aM-2,4.2,3)
end
if t==aM-8 then
local x,z=foes.ahead(o,40,-150)
knight.pillar_fx(x,o.oPosY+900,z,60,900,8,4)
foes.sound(o,"SOUND_GENERAL_SHORT_STAR")
end
if t==aM then
knight.slash_fx(o,o.oPosX,fy+450,o.oPosZ,o.oFaceAngleYaw or 0,H.reach*0.6,0,10,ec,0x4000,0)
local x,z=foes.ahead(o,760)
local y=foes.floor_at(x,o.oPosY,z)
foes.sound(o,"SOUND_GENERAL_BIG_POUND")
knight.held_sound(o,knight.EXPLODE,knight.EXPLODE_FRAMES)
if set_camera_shake_from_point~=nil then set_camera_shake_from_point(SHAKE_POS_LARGE or 3,x,y,z)end
foes.wave(x,y,z,80,40,20,1.6,ec)
knight.element_burst(x,y,z,e,5)
end
if t>=aM+2 and t<=aM+26 and t%3==0 then
local f=H.lineFrom+(t-aM-2)*H.line
if f<knight.RING_R+400 then
local x,z=foes.ahead(o,f)
knight.element_burst(x,foes.floor_at(x,o.oPosY,z),z,e,1)
end
end
elseif a==J then
local C=knight.CRESCENT
for k,cut in ipairs(C.cuts)do
local on=not cut.late or(bC.aux or 0)>=1 or knight.finale(o,bC)
if on and t==cut.at-16 then
local yaw=(o.oFaceAngleYaw or 0)+math.floor(cut.c/360*65536)
local ce=yaw/32768*math.pi
foes.mark(o.oPosX+math.sin(ce)*900,fy,o.oPosZ+math.cos(ce)*900,420,18,3)
foes.sound(o,"SOUND_ACTION_KEY_SWISH")
end
if on and t==cut.at and r.cuts[k]==nil then
r.cuts[k]={x=o.oPosX,z=o.oPosZ,yaw=(o.oFaceAngleYaw or 0)/65536*360}
local cz=math.floor((knight.RING_R+300-C.r0)/C.speed)
knight.slash_fx(o,o.oPosX,fy+70,o.oPosZ,(o.oFaceAngleYaw or 0)+math.floor(cut.c/360*65536),
C.r0,C.speed,cz,ec,0,0)
foes.sound(o,"SOUND_GENERAL_SWISH_AIR_2")
foes.sound(o,e=="fire"and"SOUND_OBJ_FLAME_BLOWN"or(e=="ice"and"SOUND_OBJ_SNOW_SAND1"or"SOUND_GENERAL_ELEVATOR_LAND"))
end
end
elseif a==az then
local B=knight.BLOOM
if t==1 then r.x,r.y,r.z=o.oPosX,fy,o.oPosZ end
for k,bt in ipairs({B.first,B.second})do
if t==bt.at-B.tell then
for _,band in ipairs(bt.bands)do
foes.wave(r.x,r.y,r.z,band[1]-band[2],0,B.tell,0.25,1)
foes.wave(r.x,r.y,r.z,band[1]+band[2],0,B.tell,0.25,1)
end
foes.sound(o,"SOUND_GENERAL2_ROTATING_BLOCK_ALERT")
end
if t==bt.at then
for _,band in ipairs(bt.bands)do
foes.wave(r.x,r.y,r.z,band[1],0,18,3.2,1)
local n=math.max(3,math.floor(2*math.pi*band[1]/B.gap))
for j=1,n do
local bT=j*2*math.pi/n+k*0.3
local x,z=r.x+math.sin(bT)*band[1],r.z+math.cos(bT)*band[1]
foes.fx(foes.FX_SPIKE,foes.FX_MODEL.spike,x,foes.floor_at(x,r.y+300,z),z,26,2.0,1,
function(f)f.oFaceAngleYaw=math.floor(bT/math.pi*32768)&0xFFFF end)
end
end
foes.sound(o,"SOUND_OBJ_SNOWMAN_EXPLODE")
foes.sound(o,"SOUND_GENERAL_BIG_POUND")
if set_camera_shake_from_point~=nil then set_camera_shake_from_point(SHAKE_POS_MEDIUM or 2,r.x,r.y,r.z)end
end
end
elseif a==aw then
local S=knight.SUMMON
if t==28 then
local x,z=foes.ahead(o,40,-180)
knight.pillar_fx(x,o.oPosY+1000,z,80,3000,30,0)
foes.sound(o,"SOUND_GENERAL_VOLCANO_EXPLOSION")
end
for w,at in ipairs(S.waves)do
if t==at-S.tell and r.spots[w]==nil then
r.spots[w]=knight.summon_spots(o,bC,w)
for _,p in ipairs(r.spots[w])do
knight.tell(p.x,p.y,p.z,S.r,S.tell,0)
knight.pillar_fx(p.x,p.y,p.z,S.r*0.6,1400,S.tell,0)
end
foes.sound(o,"SOUND_GENERAL2_ROTATING_BLOCK_ALERT")
end
if t==at-10 and r.spots[w]~=nil then
for _,p in ipairs(r.spots[w])do foes.flame(p.x,p.y+1500,p.z,10,6.0,-148)end
knight.held_sound(o,"SOUND_AIR_BOWSER_SPIT_FIRE",12)
end
if t==at and r.spots[w]~=nil then
for _,p in ipairs(r.spots[w])do
foes.wave(p.x,p.y,p.z,60,26,12,1.2,0)
foes.flame(p.x,p.y+30,p.z,22,5.0,3)
end
foes.sound(o,"SOUND_GENERAL_BIG_POUND")
if set_camera_shake_from_point~=nil then set_camera_shake_from_point(SHAKE_POS_SMALL or 1,o.oPosX,o.oPosY,o.oPosZ)end
end
end
elseif a==ax then
local D=knight.DASH
local s=t-D.from
if s>=0 and s<D.run*D.runs then
local k,w=s//D.run,s%D.run
if w==1 then
for j=1,5 do
local x,z=foes.ahead(o,j*300)
foes.mark(x,fy,z,170,D.aim+2,4)
end
foes.sound(o,"SOUND_GENERAL2_ROTATING_BLOCK_ALERT")
end
if w==D.aim then
foes.sound(o,"SOUND_GENERAL_SWISH_AIR")
foes.sound(o,"SOUND_GENERAL_ELEVATOR_LAND")
end
if w>=D.aim and w<D.aim+D.go and w%2==0 then
local p={x=o.oPosX,y=fy,z=o.oPosZ,born=t,run=k}
r.trail[#r.trail+1]=p
foes.mark(p.x,p.y,p.z,D.r,D.burst+2,4)
foes.flame(p.x,p.y+40,p.z,14,2.2,4,true)
end
end
for _,p in ipairs(r.trail)do
if t==p.born+D.burst then
foes.fx(foes.FX_BOLT,foes.FX_MODEL.bolt,p.x,p.y,p.z,8,0.9,2)
if p.run~=nil and(p.born%4==0)then
foes.sound_at(p.x,p.y,p.z,"SOUND_GENERAL_BOWSER_BOMB_EXPLOSION")
if OF.util.asks(OF.warden,"flash")then OF.warden.flash(1)end
end
end
end
end
end
function knight.trail_fx(o,di,t,e)
local a=di.act
local cA=bR[e]or 0
local b4=foes.floor_at(o.oPosX,o.oPosY,o.oPosZ)
local yaw=o.oFaceAngleYaw or 0
if(a==N and t==21)then
knight.slash_fx(o,o.oPosX,b4+380,o.oPosZ,yaw-0x0800,950,0,9,cA,0,-0x0900)
elseif(a==T and t==13)then
knight.slash_fx(o,o.oPosX,b4+380,o.oPosZ,yaw+0x0800,950,0,9,cA,0,0x0900)
elseif(a==O and t==31)or(a==ah and t==37)then
knight.slash_fx(o,o.oPosX,b4+500,o.oPosZ,yaw,900,0,10,cA,0x4000,0)
elseif a==aq and(t==16 or t==30)then
knight.slash_fx(o,o.oPosX,b4+400,o.oPosZ,yaw+(t==16 and 0x1C00 or-0x1C00),700,0,7,3,0,0)
end
end
function knight.star(x,y,z)
local course=gNetworkPlayers~=nil and gNetworkPlayers[0]~=nil and gNetworkPlayers[0].currCourseNum or nil
if(course==nil or course==(COURSE_NONE or 0))and spawn_no_exit_star~=nil then
return spawn_no_exit_star(x,y,z)
end
return spawn_default_star(x,y,z)
end
function knight.reward(o,dt)
if not knight.cfg_on("s1")or spawn_default_star==nil then return end
o.oBehParams=(knight.STAR_INDEX&0xFF)<<24
knight.star(o.oPosX,o.oPosY+400,o.oPosZ)
end
foes.define("knight",{
name=knight.NAME,hp=40,hpPer=20,radius=190,height=950,wall=160,touch=0,coins=20,
sight=2600,leash=knight.ARENA,deathLen=120,deathSound="SOUND_OBJ_KING_WHOMP_DEATH",
acts={
[foes.ACT_IDLE]={clip="idle"},[foes.ACT_WALK]={clip="walk"},
[foes.ACT_HIT]={clip="stagger"},[foes.ACT_DEATH]={clip="death"},
[N]={clip="swing1"},[T]={clip="swing2"},[O]={clip="swing3"},
[R]={clip="thrust"},[ah]={clip="slam"},[P]={clip="leap"},
[av]={clip="grab"},[aj]={clip="cast"},[am]={clip="kneel"},
[ae]={clip="phase"},[U]={clip="dormant"},[ao]={clip="walk"},
[al]={clip="wake"},[aC]={clip="stagger"},
[X]={clip="raise"},[aa]={clip="spin"},[ad]={clip="drag"},
[ap]={clip="breath"},[ak]={clip="throw"},[aq]={clip="punch"},
[ay]={clip="roar"},
[ab]={clip="sweep"},[ag]={clip="hold",time=knight.hold_time},
[J]={clip="crescent"},[az]={clip="bloom"},[aw]={clip="summon"},
[ax]={clip="dash",time=knight.dash_time},
},
start=function(o,dj)dj.act=U end,
think=knight.think,strikes=knight.strikes,guard=knight.guard,flinch=knight.flinch,
tangible=knight.tangible,fx=function(o,cB)knight.fx(o,cB)knight.grab_hold(o,cB)knight.body(o,cB)end,
reward=knight.reward,stays=function(o)return knight.stays(o)end,streamHome=true,
awake=function(dm)return knight.awake(dm)end,
})
knight.GRAB_PATH={{24,330,170,300},{40,200,160,980},{54,430,150,60}}
function knight.hand_at(o,t)
local p=knight.GRAB_PATH
local a,b=p[1],p[#p]
for i=1,#p-1 do
if t>=p[i][1]and t<=p[i+1][1]then a,b=p[i],p[i+1]end
end
local s=b[1]>a[1]and math.max(0,math.min(1,(t-a[1])/(b[1]-a[1])))or 1
local cZ,cC,up=a[2]+(b[2]-a[2])*s,a[3]+(b[3]-a[3])*s,a[4]+(b[4]-a[4])*s
local x,z=foes.ahead(o,cZ,cC)
return x,o.oPosY+up,z
end
function knight.grab_hold(o,bf)
local m=gMarioStates[0]
if bf.act~=av or m==nil then
bf.held=nil
return
end
local t=math.floor(bf.t)
if bf.held==nil and t>=18 and t<=24 and foes.can_be_hurt(m)then
local cf,bU=foes.local_of(o,m.pos.x,m.pos.z)
if cf>140 and cf<580 and bU>-170 and bU<260 and m.pos.y<o.oPosY+480 then
bf.held=true
foes.sound_at(m.pos.x,m.pos.y,m.pos.z,"SOUND_MARIO_WAAAOOOW")
end
end
if bf.held==true then
local x,y,z=knight.hand_at(o,t)
m.pos.x,m.pos.y,m.pos.z=x,y-80,z
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.freeze=math.max(m.freeze or 0,2)
if t>=54 then
bf.held=false
m.freeze=0
foes.hurt(m,{dmg=3,kb="launch",el=el(bf),id="grab"},o.oPosX,o.oPosZ)
end
end
end
knight.DEDUPE_EVERY=15
function knight.rank(o)
local cD=foes.st(o)
local b5=knight.awake(cD)and cD.act~=foes.ACT_DEATH
local cE=math.max(0,(cD.maxHp or o.oHealth or 0)-(o.oHealth or 0))
return(b5 and 1000000 or 0)+cE*10
end
function knight.dedupe()
if not foes.decider()then return 0 end
local list={}
foes.each(function(o,key)
if key=="knight"and o.activeFlags~=0 then list[#list+1]=o end
end)
if#list<2 then return 0 end
local removed=0
local bn={}
for i=1,#list do
for j=i+1,#list do
local a,b=list[i],list[j]
if not bn[a]and not bn[b]then
local dx,dz=a.oHomeX-b.oHomeX,a.oHomeZ-b.oHomeZ
local c_,c0=a.oPosX-b.oPosX,a.oPosZ-b.oPosZ
local reach=knight.ARENA*2
if math.min(dx*dx+dz*dz,c_*c_+c0*c0)<reach*reach then
local ra,rb=knight.rank(a),knight.rank(b)
local bo=b
if ra<rb or(ra==rb and(a.oSyncID or 0)>(b.oSyncID or 0))then bo=a end
bn[bo]=true
foes.remove(bo)
removed=removed+1
end
end
end
end
return removed
end
function knight.stays(o)
local cF=o~=nil and foes.state[o]or nil
if cF==nil or not knight.awake(cF)or cF.act==foes.ACT_DEATH then return false end
local v=OF.venues
return v~=nil and type(v.room_shared)=="function"and v.room_shared()==true
end
knight.RING_R=knight.ARENA-150
knight.RING_GLOW=180
knight.PORT_EVERY=45
knight.joined=nil
knight.awakeSeen=setmetatable({},{__mode="k"})
knight.portAt=-1000
function knight.ring_id(o)return"vorhelm"..tostring(o.oSyncID or 0)end
function knight.venue_boss(o)
local w=OF.warden
return w~=nil and type(w.here)=="function"and w.here()==true
end
function knight.in_ring(o,m)
local dx,dz=m.pos.x-o.oHomeX,m.pos.z-o.oHomeZ
return dx*dx+dz*dz<knight.RING_R*knight.RING_R and math.abs(m.pos.y-o.oHomeY)<1500
end
function knight.port_spot(o)
local dn=foes.gi_of(0)or 0
for k=0,7 do
local a=dn*2.39996+k*0.785
local r=knight.RING_R*(0.7-(k%2)*0.12)
local x,z=o.oHomeX+math.sin(a)*r,o.oHomeZ+math.cos(a)*r
local f=find_floor_height~=nil and find_floor_height(x,o.oHomeY+600,z)or o.oHomeY
if f~=nil and f>-10000 and math.abs(f-o.oHomeY)<500 then return x,f,z end
end
return o.oHomeX+600,o.oHomeY,o.oHomeZ
end
function knight.port_in(o,m)
local now=foes.frame or 0
if now-knight.portAt<knight.PORT_EVERY then return false end
knight.portAt=now
local x,y,z=knight.port_spot(o)
m.pos.x,m.pos.y,m.pos.z=x,y+40,z
m.vel.x,m.vel.y,m.vel.z,m.forwardVel=0,0,0,0
m.faceAngle.y=foes.yaw_to(x,z,o.oHomeX,o.oHomeZ)
if set_mario_action~=nil and ACT_FREEFALL~=nil then set_mario_action(m,ACT_FREEFALL,0)end
m.invincTimer=math.max(m.invincTimer or 0,45)
foes.sound_at(x,y,z,"SOUND_GENERAL_VANISH_SFX")
if OF.util.asks(OF.ring,"get")then
foes.wave(x,y,z,40,18,16,1.0,2)
foes.flame(x,y+60,z,22,2.2,6)
end
knight.ported=(knight.ported or 0)+1
return true
end
function knight.fight_tick()
if(foes.frame or 0)-(knight.lastSeen or-1000)>30 and not knight.ringsUp then
knight.joined=nil
foes.revive_want("knight",nil)
return
end
local bp={}
local m=gMarioStates[0]
local rest=foes.dormant()
local aX=nil
foes.each(function(o,key)
if key~="knight"or o.activeFlags==0 then return end
local c1=foes.st(o)
local id=knight.ring_id(o)
local fighting=knight.awake(c1)and c1.act~=foes.ACT_DEATH and not rest
and knight.venue_boss(o)
if not fighting then
if knight.joined==o then knight.joined=nil end
knight.awakeSeen[o]=nil
return
end
bp[id]=true
aX=o
if OF.util.asks(OF.ring,"set")then
OF.ring.set(id,{x=o.oHomeX,y=o.oHomeY,z=o.oHomeZ,r=knight.RING_R,role="vorhelm",
mode="wall",glow=knight.RING_GLOW,scope="free",
holds=function(p)return knight.joined==o and foes.alive(p)end})
end
knight.awakeSeen[o]=true
if m==nil or not foes.alive(m)then return end
local inside=knight.in_ring(o,m)
if knight.joined~=o and knight.live(knight.joined)then return end
if knight.joined~=o then
if inside then
knight.joined=o
elseif knight.venue_boss(o)then
knight.joined=o
knight.port_in(o,m)
end
elseif not inside then
if knight.venue_boss(o)then
knight.port_in(o,m)
elseif not knight.in_ring(o,m)then
local dx,dz=m.pos.x-o.oHomeX,m.pos.z-o.oHomeZ
if dx*dx+dz*dz>(knight.RING_R+400)^2 then knight.joined=nil end
end
end
end)
if knight.joined~=nil and not knight.live(knight.joined)then knight.joined=nil end
foes.revive_want("knight",aX~=nil and function(mm)return knight.in_ring(aX,mm)end or nil)
if OF.util.asks(OF.ring,"rings")then
local drop={}
for id in pairs(OF.ring.rings)do
if string.sub(id,1,7)=="vorhelm"and not bp[id]then drop[#drop+1]=id end
end
for _,id in ipairs(drop)do OF.ring.clear(id)end
end
knight.ringsUp=next(bp)~=nil
end
knight.trail=setmetatable({},{__mode="k"})
function knight.awake(cG)
return cG~=nil and cG.act~=U and cG.act~=ao
end
function knight.nearest_awake()
local best,bu=nil,(knight.ARENA+900)^2
local m=gMarioStates[0]
if m==nil or(foes.frame or 0)-(knight.lastSeen or-1000)>30 then return nil end
foes.each(function(o,key)
if key~="knight"or o.activeFlags==0 then return end
local dp=foes.st(o)
if not knight.awake(dp)then return end
local dx,dz=m.pos.x-o.oHomeX,m.pos.z-o.oHomeZ
local d=dx*dx+dz*dz
if d<bu then best,bu=o,d end
end)
return best
end
function knight.hud()
local aB=OF.hud
if aB==nil or type(aB.screen)~="function"then return end
if OF.util.menu_has_screen()then return end
local o=knight.nearest_awake()
if o==nil then return end
local cH=foes.st(o)
local w,h=aB.screen()
local bw=math.floor(w*0.56)
local bV=14
local x=math.floor((w-bw)/2)
local y=h-92
local b6=math.max(1,cH.maxHp or o.oHealth or 1)
local k=math.max(0,math.min(1,(o.oHealth or 0)/b6))
local tr=knight.trail[o]or k
if tr<k then tr=k else tr=tr+(k-tr)*0.04 end
knight.trail[o]=tr
aB.plate(x-10,y-40,bw+20,bV+46,{alpha=0.92})
aB.text(knight.NAME,x,y-34,"body","ink",255,"left")
aB.rect(x,y,bw,bV,aB.C.shade,230)
aB.rect(x,y,math.floor(bw*tr),bV,aB.C.ink2,150)
aB.rect(x,y,math.floor(bw*k),bV,knight.COLOURS[cH.aux or 0],255)
aB.rect(x,y,math.floor(bw*k),2,aB.C.edge,90)
for _,n in ipairs({1/3,2/3})do aB.rect(x+math.floor(bw*n),y-2,2,bV+4,aB.C.outline,220)end
if cH.fin then aB.text("His last stand",x+bw/2,y-62,"body","red",255,"center")end
if knight.frozen~=nil then
aB.text("Frozen - mash the stick to break free!",math.floor(w/2),math.floor(h*0.42),"body","ink",255,"center")
end
end
knight.MUSIC="of:of_rising"
knight.playing=nil
function knight.music_want()
if not knight.cfg_on("m1")then return nil end
local j=knight.joined
if knight.live(j)then
local js=foes.st(j)
if knight.awake(js)and js.act~=foes.ACT_DEATH and not foes.dormant()then return knight.MUSIC end
end
local o=knight.nearest_awake()
if o==nil then return nil end
local dq=foes.st(o)
local m=gMarioStates[0]
local dx,dz=m.pos.x-o.oHomeX,m.pos.z-o.oHomeZ
if dq.act~=foes.ACT_DEATH and dx*dx+dz*dz<(knight.ARENA+600)^2 then return knight.MUSIC end
return nil
end
function knight.music_tick()
local want=knight.music_want()
if want==knight.playing then return end
knight.playing=want
if OF.util.asks(OF.music,"set_fight")then OF.music.set_fight(want)end
end
function knight.tick()
if#knight.heldSounds>0 then knight.cut_sounds(false)end
if(foes.frame or 0)%knight.DEDUPE_EVERY==0 and(foes.frame or 0)-(knight.lastSeen or-1000)<30 then
knight.dedupe()
end
knight.fight_tick()
knight.music_tick()
knight.frozen_tick()
local o=knight.nearest_awake()
if o~=nil then knight.wind_tick(o,foes.st(o))end
end
function knight.spawn_here()
local m=gMarioStates[0]
local sp=OF.spawner
if sp==nil or type(sp.spawn_at)~="function"then return nil end
local yaw=m.faceAngle.y or 0
local x=m.pos.x+sins(yaw)*900
local z=m.pos.z+coss(yaw)*900
return sp.spawn_at("knight",x,foes.floor_at(x,m.pos.y+200,z),z,(yaw+0x8000)&0xFFFF)
end
function knight.clear()
local n=0
foes.each(function(o,key)
if key=="knight"then
foes.remove(o)
n=n+1
end
end)
return n
end
hook_event(HOOK_ON_HUD_RENDER,function()
knight.hud()
if OF.dancer~=nil and type(OF.dancer.hud)=="function"then OF.dancer.hud()end
if OF.mech~=nil and type(OF.mech.hud)=="function"then OF.mech.hud()end
if OF.spider~=nil and type(OF.spider.hud)=="function"then OF.spider.hud()end
end,{group="FREE"})
hook_event(HOOK_UPDATE,knight.tick)
knight.STAR_SAVE_TEXT="You won the boss's\nstar! Mario gains more\npower from the castle.\nDo you want to Save?\n//Yes////No"
function knight.star_dialog(bq)
if DIALOG_013==nil or bq~=DIALOG_013 then return nil end
local np,m=gNetworkPlayers[0],gMarioStates[0]
if np==nil or m==nil or np.currCourseNum~=(COURSE_NONE or 0)then return nil end
if ACT_STAR_DANCE_NO_EXIT==nil or m.action~=ACT_STAR_DANCE_NO_EXIT then return nil end
return nil,knight.STAR_SAVE_TEXT
end
hook_event(HOOK_ON_DIALOG,knight.star_dialog)
function knight.ready()return foes.KINDS.knight~=nil end
