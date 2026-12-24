OF=OF or{}
OF.guard=OF.guard or{}
local guard=OF.guard
guard.truth=guard.truth or{}guard.owned=guard.owned or{}
function guard.remember(key,value)guard.truth[key]=value
guard.owned[key]=true
end
guard.repairs=guard.repairs or 0
local G=0
local ae=30*20
local J=0
function guard.putting_back()return J>0
end
local function al(key,value)J=J+1
gGlobalSyncTable[key]=value
J=J-1
end
local function R(value)if value==""then return nil end
return value
end
guard.REPAIRS_A_FRAME=2
guard.repairsDeferred=guard.repairsDeferred or 0
local U,O,N=-1,{},{}
local function X(kind,key)
local now=OF.util.optional("get_global_timer",0)or 0
if now~=U then U,O=now,{}end
local tag=kind..key
O[tag]=(O[tag]or 0)+1
if O[tag]<=guard.REPAIRS_A_FRAME then return true end
if N[tag]==nil then
N[tag]={kind=kind,key=key}guard.repairsDeferred=guard.repairsDeferred+1
end
return false
end
function guard.run_deferred()if next(N)==nil then return 0 end
local av=N
N={}
local ran=0
for _,one in pairs(av)do
if one.kind=="g"then guard.repair(one.key)else guard.repair_mine(one.key)end
ran=ran+1
end
return ran
end
function guard.repair(key)if not OF.util.is_host()then return false end
if not guard.owned[key]then return false end
local wanted=guard.truth[key]if gGlobalSyncTable[key]==wanted then return false end
if not X("g",key)then return false end
local was=gGlobalSyncTable[key]al(key,R(wanted))if OF.wireWatch then OF.note_sync(key,was~=R(wanted))end
guard.repairs=guard.repairs+1
guard.note(tostring(key))return true
end
function guard.tell(am,ap,seconds)if G>0 then return false end
G=ae
OF.util.chat(am,"warn")
OF.notify.show(ap,"bad",seconds or 6)return true
end
local ag=12
guard.forgeries=guard.forgeries or{}guard.ledgerCount=guard.ledgerCount or 0
guard.together=guard.together
local aa=0
local T={}
local ao={10,100,1000}
local P=nil
local function ad()
local here={}for _,entry in ipairs(OF.util.connected_players())do
if entry.localIndex~=0 then
local id=OF.util.player_id(entry.localIndex)if id~=nil then here[id]=OF.util.plain(entry.np.name)end
end
end
return here
end
local function ab()if not OF.util.asks(OF.chatlog,"add_system")then return end
local names=guard.witnesses()
local line=#names>0 and table.concat(names,", ")or""if line==P then return end
P=line
if#names==0 then
OF.chatlog.add_system(OF.lang.t("nobody has been here for every forgery - somebody left, or it is more than one machine"))return
end
OF.chatlog.add_system(OF.lang.fill("in the lobby for every forgery so far: @",line))end
function guard.note(what)if what==nil or what==""then return false end
guard.ledgerCount=guard.ledgerCount+1
local here=ad()if guard.together==nil then
guard.together=here
else
local kept={}for id,_ in pairs(guard.together)do
if here[id]~=nil then kept[id]=here[id]end
end
guard.together=kept
end
local count=(guard.forgeries[what]or 0)+1
guard.forgeries[what]=count
if count==1 and aa<ag
and OF.util.asks(OF.chatlog,"add_system")then
aa=aa+1
T[what]=true
OF.chatlog.add_system(OF.lang.fill("put back a forgery: @",what))elseif T[what]and OF.util.asks(OF.chatlog,"add_system")then
for _,at in ipairs(ao)do
if count==at then
OF.chatlog.add_system(OF.lang.fill("put back @ - @ times now",what,tostring(count)))end
end
end
ab()return true
end
function guard.forget_forged()guard.forgeries={}guard.ledgerCount=0
guard.together=nil
aa=0
T={}P=nil
return true
end
function guard.witnesses()
local names={}for _,name in pairs(guard.together or{})do
table.insert(names,name)end
table.sort(names)return names
end
function guard.watch(key)hook_on_sync_table_change(gGlobalSyncTable,key,key,function()guard.repair(key)end)end
hook_event(HOOK_UPDATE,function()if G>0 then G=G-1 end
guard.run_deferred()end)
function guard.forget_report()G=0
end
function guard.quiet_for()return G
end
hook_event(HOOK_ON_LEVEL_INIT,function()guard.forget_report()end)guard.GUARDED={"ofM_OfFlag","ofM_OfDrop","ofM_OfHome","ofM_OfBase","ofM_OfLevel","ofM_OfArea","ofM_OfRed","ofM_OfBlue","ofM_OfTarget","ofM_OfRound","ofPerms","ofLocks","ofPerms2","ofPerms3","ofPerms4","ofPerms5","ofPerms6","ofPerms7","ofPerms8","ofPerms9","ofFilter","ofBoardTonight","ofBoardTonight2","ofGmKey","ofGmWinner","ofQueueNext","ofGmOpts","ofArenaPlace","ofMessage","ofRunStars","ofShow","ofShape","ofUndoWarp","ofDoors","ofDoorsFar","ofM_CourseFloor","ofCpHouse","ofGM","ofGR","ofRsH","ofArenaEnemies","ofArenaHazards","ofArenaSweep","ofGmLimit","ofGmSeed","ofGmFair","ofGmSecs","ofGmFinal","ofGmFinal2","ofM_GmBlastTurn","ofM_GmBlastLeft","ofM_GmBlastTimer","ofM_GmBlastCycle","ofM_GmBlastCount","ofM_GmBlastRow","ofM_GmBlastUsed","ofM_GmBlastBoom","ofM_KoSD","ofKoItems","ofM_HillLevel","ofM_HillArea","ofM_HillX","ofM_HillY","ofM_HillZ","ofM_HillTarget","ofChaos","ofChaosNext","ofCorpse","ofChaosStunt","ofChaosWild","ofChaosNot","ofRoomCostume","ofRoomFacing","ofRoomHats","ofRoomHatFit","ofRoomPowers","ofRoomPowers2","ofRoomPowers3","ofLearn","ofM_CrownTarget","ofM_CrownStreak","ofM_CrownStreak2","ofM_CrownStreak3","ofM_CrownActive","ofM_CrownNeed","ofM_CrownNeed2","ofM_CrownNeed3","ofM_MhRunner","ofM_MhHead","ofLavaFront","ofShuffleSeed","ofTexMix","ofShuffleShape","ofChaosDeck","ofSign","ofSignPosts","ofSignPosts2","ofSignPostsOn","ofSignSaid","ofSignSaid2","ofWelcome","ofHouse","ofM_FloodAt","ofM_FloodLevel","ofM_FloodArea","ofM_FloodSpots","ofCp1a","ofCp1b","ofCp2a","ofCp2b","ofCp3a","ofCp3b","ofCp4a","ofCp4b","ofM_FloodMvAt","ofM_HexAt","ofM_HexLevel","ofM_HexArea","ofM_HexGone","ofM_HeatAt","ofM_HeatLevel","ofM_HeatArea","ofM_HeatCall","ofM_RollAt","ofM_RollLevel","ofM_RollArea","ofM_CtfRedS","ofM_CtfBlueS","ofM_CtfTarget","ofM_CtfLevel","ofM_CtfArea","ofM_CtfRedBase","ofM_CtfBlueBase","ofM_CtfRedDrop","ofM_CtfBlueDrop","ofM_BankAt","ofM_BankLevel","ofM_BankArea","ofCoinFever","ofM_RingAt","ofM_RingLevel","ofM_RingArea","ofM_RingR","ofM_RingTarget","ofM_RcSeed","ofM_RcGrid","ofM_RcOrder","ofM_RcKo","ofM_BountyTarget","ofM_ShootTo","ofM_SkyTo","ofM_RushPool","ofM_CrCellAt","ofM_FtTally","ofM_FuseTo","ofM_SilverPts","ofM_SilverSeed","ofM_SilverTo","ofM_WantedIs","ofM_WantedLeft","ofM_WantedBy","ofM_WantedSeq","ofM_WantedTo","ofM_RcPts","ofM_RcAt","ofM_RcGot","ofM_RcPen","ofM_RcTo","ofM_HzState","ofHzWin","ofM_HzPts","ofHzWorld","ofHzWorld2","ofHzKit","ofHzPerk","ofHzSpec","ofHzSpit","ofHzSum","ofHzSum2","ofHzWorks","ofHzMeter","ofHzGondola","ofM_BsAt","ofM_BsBombs","ofM_BsBombs2","ofM_BsBombs3","ofM_BsBombs4","ofM_BsBombs5","ofM_BsBombs6","ofM_BsGot","ofM_BsTo","ofM_FgAt","ofM_FgFlies","ofM_FgFlies2","ofM_FgFlies3","ofM_FgGot","ofM_FgTo","ofM_SdSpots","ofM_SdState","ofM_SdBomb","ofM_LkAt","ofM_LkSpin","ofM_LkSpin2","ofM_LkGot","ofM_LkTo","ofM_OcAt","ofM_OcBit","ofM_MrAt","ofM_MrBig","ofM_MrGot","ofM_SkSeal","ofM_SkCopy","ofM_NwArena","ofM_DbA","ofM_DbB","ofM_BkBall","ofM_BkScore","ofM_HkPuck","ofM_HkScore","ofM_GfHole","ofM_TnLad","ofM_TnC1","ofM_TnC2","ofM_TnC3","ofM_TnC4","ofM_TnB1","ofM_TnB2","ofM_TnB3","ofM_TnB4","ofM_RhGame","ofM_RhCart","ofM_BwBeacon","ofM_BwItems","ofM_BwBuff","ofM_BwStat","ofM_BwSd","ofM_SqCfg","ofM_SqNow","ofM_SqTake","ofM_SqRes","ofM_SqPts","ofM_SqLife","ofM_SqClr","ofM_SqStk","ofM_SqBos","ofM_SqBoo","ofM_TbGame","ofM_TbRun","ofM_TbPts","ofM_PpB1","ofM_PpB2","ofM_PpB3","ofM_PpB4","ofM_PpT1","ofM_PpT2","ofM_PpT3","ofM_PpT4","ofM_PpSeat","ofM_PpAt","ofM_PpGot","ofM_PpTok","ofM_PpAr","ofM_MpAt","ofM_GtAt","ofM_TlAt","ofM_TlS","ofM_TlB","ofM_TlG","ofM_TlR","ofM_TlP1","ofM_TlP2","ofM_TlP3","ofM_TlP4","ofM_TlP5","ofM_TlP6","ofM_TlP7","ofM_TlP8","ofM_TlP9","ofM_TlPa","ofM_TlPb","ofM_OrbArena","ofM_CoilArena","ofM_OrbBot1","ofM_OrbBot2","ofM_OrbBot3","ofM_OrbBot4","ofM_OrbBot5","ofM_OrbBot6","ofM_OrbBot7","ofM_OrbBot8","ofM_OrbBot9","ofM_OrbBot10","ofM_OrbBot11","ofM_OrbBot12","ofM_OrbBotFed","ofM_OrbBotBite","ofM_CoilBot1","ofM_CoilBot2","ofM_CoilBot3","ofM_CoilBot4","ofM_CoilBot5","ofM_CoilBot6","ofM_CoilBot7","ofM_CoilBot8","ofM_CoilBot9","ofM_CoilBot10","ofM_CoilBot11","ofM_CoilBot12","ofM_CoilBotCut","ofM_PatchArena","ofM_PatchBook","ofM_BbField","ofM_LsT1","ofM_LsT2","ofM_LsT3","ofM_LsT4","ofM_LsBook","ofM_CkT1","ofM_CkT2","ofM_CkT3","ofM_CkT4","ofM_CkT5","ofM_CkTour","ofM_CkBook","ofM_TtTour","ofM_TtBoard","ofTtA1","ofTtA2","ofTtA3","ofTtA4","ofTtA5","ofTtA6","ofTtA7","ofTtA8","ofTtA9","ofTtA10","ofTtA11","ofTtA12","ofTtA13","ofTtA14","ofTtA15","ofTtA16","ofTtB1","ofTtB2","ofTtB3","ofTtB4","ofTtB5","ofTtB6","ofTtB7","ofTtB8","ofTtB9","ofTtB10","ofTtB11","ofTtB12","ofTtB13","ofTtB14","ofTtB15","ofTtB16","ofTtC1","ofTtC2","ofTtC3","ofTtC4","ofTtC5","ofTtC6","ofTtC7","ofTtC8","ofTtC9","ofTtC10","ofTtC11","ofTtC12","ofTtC13","ofTtC14","ofTtC15","ofTtC16","ofCoinShow","ofM_MpPlan","ofM_MpCall","ofM_MpGot","ofM_MpTo","ofM_MpLives","ofM_GtS","ofM_GtBook","ofM_GtSalt","ofM_IrS","ofM_IrAt","ofM_IrFav","ofM_LlS","ofM_LlBook","ofM_LlR","ofStorm","ofM_TtAt","ofM_TtSeat","ofM_TtT1","ofM_TtT2","ofM_TtT3","ofM_TtT4","ofM_TtT5","ofM_TtT6","ofM_TtT7","ofM_TtT8","ofM_TtFx","ofM_TtSpell","ofM_TtPh","ofM_TwAt","ofM_TwSeat","ofM_TwCp","ofM_TwRank","ofM_SgAt","ofM_SgSeat","ofM_SgSet","ofM_SgPts","ofSgBall","ofM_NbAt","ofM_NbRnd","ofM_NbTeam","ofM_NbWins","ofM_NbTw","ofM_NbCrate","ofM_NbGot","ofPbHi","ofMcClaw","ofMcBr","ofMcBrD","ofBl1","ofBl2","ofBl3","ofBl4","ofBw1","ofBw2","ofBw3","ofBw4","ofDt1","ofDt2","ofDt3","ofDt4","ofDt5","ofDt6","ofDt7","ofDt8","ofDt9","ofDt10","ofDt11","ofDt12","ofDt13","ofDt14","ofDt15","ofDt16","ofRlSeats","ofRlRest","ofCbAsnake","ofCbDsnake","ofCbAbricks","ofCbDbricks","ofCbAneon","ofCbDneon","ofCbApaddle","ofCbDpaddle","ofCbApinball","ofCbDpinball","ofCbAbilliards","ofCbDbilliards","ofCbAbowling","ofCbDbowling","ofCbAdarts","ofCbDdarts","ofCbAhoops","ofCbDhoops","ofCbAvolley","ofCbDvolley","ofCbAprism","ofCbDprism","ofM_SbAt","ofM_SbWave","ofM_SwPts","ofM_SbMul","ofM_SbBomb","ofM_SbDrop","ofM_SbBoom","ofM_SbGot","ofM_RktTarget","ofM_RktPickPts","ofM_RktPickAt","ofM_RktRunes","ofM_OitcPts","ofM_DmQuad","ofM_RushTarget","ofM_SpotsAt","ofM_SpotsAt2","ofM_SpotsAt3","ofM_SpotsAt4","ofM_SpotsLevel","ofM_SpotsArea","ofM_SpotsGrab","ofM_SpotsRound","ofM_HpFuse","ofM_HpRound","ofM_HpStartFuse","ofM_HpFuses2","ofM_HpBlown","ofM_HpBlown2","ofM_TcFound","ofM_TcEnd","ofM_TcRoles","ofM_TcFloor","ofM_TcMines","ofM_TcTraps","ofM_TcHeal","ofTcKarma","ofWhPlaced","ofWhFree","ofM_TcRnd","ofM_TcSheet","ofM_TcTest","ofM_TcJam","ofM_TcAmmo","ofQueueOn","ofQueueLeft","ofQueueLoop","ofQueueEnds","ofQueueWhy","ofQueueRound","ofQueueStar","ofQueueGap","ofGmCardSecs","ofSwapLeft","ofSwapEvery","ofPlaylist","ofAlwaysOn","ofTourney","ofTourBoard","ofRunLevel","ofRunAct","ofRunMode","ofRunTitle","ofRunRando","ofRunRandoKinds","ofRunTeams","ofRunTeamTime","ofRunLine","ofRunTeamSet1","ofRunTeamSet2","ofRunTeamSet3","ofRunTeamSet4","ofRunRecord","ofRoundLead","ofGmRoomBy","ofRunOpts","ofDemonOpts","ofClonesOpts","ofGravClock","ofSprayOpts","ofOnOff","ofLogic","ofWires","ofWires2","ofWires3","ofWires4","ofWires5","ofWires6","ofWires7","ofWires8","ofPetEat","ofRandoView","ofRandoEntries","ofM_DomAt","ofM_DomLevel","ofM_DomArea","ofM_DomCap","ofM_ShootAt","ofM_HillPts","ofM_GdPlan","ofM_DomRed","ofM_DomBlue","ofM_DomGreen","ofM_DomYellow","ofM_DomTarget","ofM_DomLost","ofTeamsOn","ofTeamRound","ofTeamCount","ofSideZones","ofQueueVote","ofQueueRematch","ofVoteWait","ofM_CourseOrder","ofRoundMusic","ofTogether","ofRopeLen","ofRopeBite","ofToss","ofWarp","ofStandings","ofMvCard","ofMvLeft","ofMvWon","ofGroundTide","ofM_SbRule","ofM_SbPts","ofM_SbCoins","ofM_SbShine","ofM_FbBall","ofM_FbScore","ofM_FbAt","ofM_FbTarget","ofM_VbBall","ofM_VbScore","ofM_VbAt","ofM_VbTarget","ofM_SsAt","ofM_SsState","ofM_SsBall","ofM_SsEvent","ofM_SsPads","ofM_BtTiles","ofBxBombs","ofBxBombs2","ofBxBombs3","ofBxBombs4","ofBxBombs5","ofM_BmField","ofM_BmAt","ofM_BmBoard","ofM_BmGot","ofM_BmLoose","ofM_BmPow","ofM_BmSD","ofM_BmSeats","ofM_BmBack","ofM_BmBombs","ofM_BmBombs2","ofM_BmBombs3","ofM_BmBombs4","ofM_BmBombs5","ofM_BmBombs6","ofM_BmBurst","ofM_BmBurst2","ofM_BmBurst3","ofM_BmBurst4","ofM_GlassAt","ofM_GlassLevel","ofM_GlassArea","ofM_GlassState","ofM_DfAt","ofDfBall","ofChompAt","ofM_PhProps","ofM_PhBad","ofPoll","ofRtv","ofReady","ofCountdown","ofBonus","ofKnightCfg","ofDancerCfg","ofMechCfg","ofSpiderCfg","ofDoorOwed",}guard.GUARDED_SET={}for _,key in ipairs(guard.GUARDED)do guard.GUARDED_SET[key]=true end
guard.DELEGATED={ofRules=true,ofMods=true,ofVote=true,ofClearNow=true,ofRules2=true,ofRules3=true,ofRules4=true,ofMods2=true,ofMods3=true,ofMods4=true,ofRoundMods=true,ofRoundRules=true,ofRunRules=true,ofRoomCheats=true,ofRoomCheats2=true,ofRoomCheats3=true,ofRoomCheats4=true,ofRoomCheats5=true,ofWhoDid=true,ofGmState=true,ofGmElapsed=true,ofGmCount=true,ofGmPlace=true,ofGmPaid=true,ofM_CtfRed=true,ofM_CtfBlue=true,ofM_LineLight=true,ofArenaClear=true,ofM_HpHolder=true,ofM_HpBoom=true,ofM_HpHolders2=true,ofM_Crown=true,ofM_Crown2=true,ofM_Crown3=true,ofMusic=true,ofRunState=true,ofRunElapsed=true,ofVision=true,ofColours=true,ofLock=true,ofMusicVol=true,ofBingoSeed=true,ofBingoMode=true,ofEnemy=true,ofMove=true,ofHarsh=true,ofNoBoxes=true,}for _,key in ipairs(guard.GUARDED)do guard.watch(key)end
function guard.begin(key)return guard.GUARDED_SET[key]==true
end
function guard.report()return guard.repairs
end
guard.MY_ROW={{key="ofMuted",wanted=false},{key="ofJailed",wanted=nil},}
local function same(a,b)if a==nil or a==false or a==""then return b==nil or b==false or b==""end
return a==b
end
local function aj(row,wanted)if wanted==nil or wanted==""then return row==nil or row==""end
if wanted==false then return row==nil or row==false or row==""end
return row==wanted
end
guard.MINE={{key="ofSpectating",start=false},{key="ofTcFx",start=0},{key="ofArmsHud",start=""},{key="ofGunDrop",start=""},{key="ofGunTake",start=""},{key="ofIdle",start=false},{key="ofInMenu",start=false},{key="ofPicking",start=false},{key="ofSteerYaw",start=nil},{key="ofChar",start=0},{key="ofScale",start=1.0},{key="ofCheats",start=nil},{key="ofCheats2",start=nil},{key="ofCheats3",start=nil},{key="ofCheats4",start=nil},{key="ofCheats5",start=nil},{key="ofUnseen",start=false},{key="ofTasPlay",start=false},{key="ofClones",start=0},{key="ofClonesGone",start=0},{key="ofInvisible",start=0},{key="ofCoinSpill",start=0},{key="ofForgeSize",start=nil},{key="ofForgeReach",start=nil},{key="ofForgeMoved",start=nil},{key="ofForgeLook",start=nil},{key="ofForgeTint",start=nil},{key="ofForgeTint2",start=nil},{key="ofFrBox",start=nil},{key="ofFxBln",start=nil},{key="ofHsFresh",start=false},{key="ofHsFrozen",start=false},{key="ofStill",start=false},{key="ofBingoMarks",start=0},{key="ofPresses",start=0},{key="ofMvPick",start=0},{key="ofDoorMine",start=nil},{key="ofScore",start=0},{key="ofGmTime",start=0},{key="ofHpGrab",start=0},{key="ofHpGrabAt",start=1},{key="ofSpotsClaim",start=0},{key="ofBonusTook",start=""},{key="ofRollAim",start=0},{key="ofBankHeld",start=0},{key="ofRcState",start=nil},{key="ofDhState",start=nil},{key="ofNwOut",start=""},{key="ofOrb",start=""},{key="ofOrbFed",start=""},{key="ofCoil",start=""},{key="ofCoilHit",start=""},{key="ofOrbBite",start=""},{key="ofCoilCut",start=""},{key="ofPatch",start=""},{key="ofPatchHit",start=""},{key="ofNwHit",start=""},{key="ofBb",start=""},{key="ofBbClaim",start=""},{key="ofLsBet",start=""},{key="ofCkBet",start=""},{key="ofMpHit",start=""},{key="ofMpMole",start=""},{key="ofGtVote",start=0},{key="ofIrStar",start=0},{key="ofTlMe",start=""},{key="ofTtCur",start=""},{key="ofTwMe",start=""},{key="ofLink",start=0},{key="ofAct",start=0},{key="ofSgSwing",start="0 0 0 0 0 0 0"},{key="ofSgHit",start="0 0"},{key="ofSgLives",start=0},{key="ofNbHp",start="100 -1"},{key="ofNbGun",start="0 0 0"},{key="ofNbTake",start=0},{key="ofSbMe",start=""},{key="ofGfBall",start=""},{key="ofFkOn",start=nil},{key="ofFkMelt",start=nil},{key="ofFkLook",start=nil},{key="ofDown",start=0},{key="ofGmDeaths",start=0},{key="ofTrans",start=0},{key="ofSqV",start=nil},{key="ofFrStack",start=0},{key="ofFrBoom",start=0},{key="ofBountyAt",start=""},{key="ofBountyTo",start=-1},{key="ofBountySeq",start=0},{key="ofHzLife",start=""},{key="ofBalAt",start=nil},{key="ofBalFound",start=nil},{key="ofPhProp",start=0},{key="ofPhLift",start=0},{key="ofOitcKills",start=0},{key="ofRktBlast",start=""},{key="ofRktGrab",start=0},{key="ofRktShot",start=""},{key="ofRktDownBy",start=""},{key="ofKoGrab",start=0},{key="ofKoUse",start=""},{key="ofKoShare",start=""},{key="ofKoRev",start=""},{key="ofSplits",start=""},{key="ofBrHit",start=0},{key="ofHold",start=nil},{key="ofHeld",start=nil},{key="ofPerch",start=nil},{key="ofWorn",start=nil},{key="ofRunTime",start=0},{key="ofRunGot",start=0},{key="ofRunMine",start=""},{key="ofRunPick",start=0},{key="ofSplitGot",start=0},{key="ofVoted",start=""},{key="ofNoRace",start=false},{key="ofNoRun",start=false},{key="ofCrownTo",start=nil},{key="ofCrownGave",start=0},{key="ofCrownDied",start=0},{key="ofKoPct",start=0},{key="ofKoKOs",start=0},{key="ofKoFall",start=nil},{key="ofCostume",start=""},{key="ofHat",start=""},{key="ofPet",start=""},{key="ofPetName",start=""},{key="ofFacing",start=false},{key="ofMyShape",start=""},{key="ofPossess",start=""},{key="ofEmote",start=0},{key="ofTicks",start=""},{key="ofMhDied",start=0},{key="ofMhCard",start=nil},{key="ofPhoto",start=false},{key="ofGmBlastPress",start=0},{key="ofCapeSpin",start=0},{key="ofShotFar",start=0},{key="ofSilverGot",start=0},{key="ofSbState",start=nil},{key="ofSbGrab",start=nil},{key="ofPermadead",start=false},{key="ofFbKick",start=""},{key="ofVbHit",start=""},{key="ofSsStat",start=""},{key="ofSsDemo",start=""},{key="ofChPose",start=""},{key="ofChDecoy",start=""},{key="ofBallRide",start=""},{key="ofGlassRow",start=0},{key="ofGlassFell",start=0},{key="ofPanes",start=""},{key="ofGdPos",start=""},{key="ofDfParry",start="0 0 0"},{key="ofDfHit",start="0 0"},{key="ofDfLives",start=0},{key="ofGravity",start=0},{key="ofFcCp",start=""},{key="ofCrys",start=""},}guard.SHARED={ofRole="modes.set_role",}guard.ROW_OWNER={ofTcFx="mine",ofSpectating="mine",ofArmsHud="mine",ofGunDrop="mine",ofGunTake="mine",ofIdle="mine",ofScale="mine",ofCheats="mine",ofCheats2="mine",ofCheats3="mine",ofCheats4="mine",ofCheats5="mine",ofUnseen="mine",ofTasPlay="mine",ofClones="mine",ofClonesGone="mine",ofInvisible="mine",ofCoinSpill="mine",ofForgeSize="mine",ofForgeReach="mine",ofForgeMoved="mine",ofForgeLook="mine",ofForgeTint="mine",ofForgeTint2="mine",ofFrBox="mine",ofFxBln="mine",ofHsFresh="mine",ofMhDied="mine",ofMhCard="mine",ofHsFrozen="mine",ofStill="mine",ofBingoMarks="mine",ofPresses="mine",ofDoorMine="mine",ofMvPick="mine",ofMuted="host",ofJailed="host",ofTier="host",ofCrHeld="host",ofFrStack="mine",ofFrBoom="mine",ofFtIce="host",ofSeatBack="host",ofChips="host",ofTitle="host",ofBadge="host",ofAuLease="host",ofRole="shared",ofTeam="host",ofRope="host",ofBond="host",ofCrew="host",ofSteerYaw="mine",ofChar="mine",ofScore="mine",ofGmTime="mine",ofSpotsClaim="mine",ofBonusTook="mine",ofRollAim="mine",ofBankHeld="mine",ofBountyAt="mine",ofBountyTo="mine",ofBountySeq="mine",ofHzLife="mine",ofBalAt="mine",ofBalFound="mine",ofPhProp="mine",ofPhLift="mine",ofOitcKills="mine",ofRktBlast="mine",ofRktGrab="mine",ofRktShot="mine",ofRktDownBy="mine",ofKoGrab="mine",ofKoUse="mine",ofKoShare="mine",ofKoRev="mine",ofHpGrab="mine",ofHpGrabAt="mine",ofRcState="mine",ofDhState="mine",ofNwOut="mine",ofOrb="mine",ofOrbFed="mine",ofCoil="mine",ofCoilHit="mine",ofOrbBite="mine",ofCoilCut="mine",ofPatch="mine",ofPatchHit="mine",ofNwHit="mine",ofBb="mine",ofBbClaim="mine",ofLsBet="mine",ofCkBet="mine",ofMpHit="mine",ofMpMole="mine",ofGtVote="mine",ofIrStar="mine",ofTlMe="mine",ofTtCur="mine",ofTwMe="mine",ofLink="mine",ofAct="mine",ofSgSwing="mine",ofSgHit="mine",ofSgLives="mine",ofNbHp="mine",ofNbGun="mine",ofNbTake="mine",ofSbMe="mine",ofGfBall="mine",ofFkOn="mine",ofFkMelt="mine",ofFkLook="mine",ofDown="mine",ofGmDeaths="mine",ofTrans="mine",ofSqV="mine",ofFrStack="mine",ofFrBoom="mine",ofSplits="mine",ofBrHit="mine",ofRunTime="mine",ofRunGot="mine",ofRunMine="mine",ofRunPick="mine",ofRunSide="host",ofSplitGot="mine",ofVoted="mine",ofNoRace="mine",ofNoRun="mine",ofCrownTo="mine",ofCrownGave="mine",ofCrownDied="mine",ofKoPct="mine",ofKoKOs="mine",ofKoFall="mine",ofGmBlastPress="mine",ofCapeSpin="mine",ofShotFar="mine",ofCostume="mine",ofFacing="mine",ofMyShape="mine",ofHat="mine",ofPet="mine",ofPetName="mine",ofPossess="mine",ofEmote="mine",ofInMenu="mine",ofPicking="mine",ofHold="mine",ofHeld="mine",ofPerch="mine",ofWorn="mine",ofTicks="mine",ofPhoto="mine",ofSilverGot="mine",ofSbState="mine",ofSbGrab="mine",ofPermadead="mine",ofFbKick="mine",ofVbHit="mine",ofSsStat="mine",ofSsDemo="mine",ofChPose="mine",ofChDecoy="mine",ofBallRide="mine",ofGlassRow="mine",ofGlassFell="mine",ofPanes="mine",ofGdPos="mine",ofDfParry="mine",ofDfHit="mine",ofDfLives="mine",ofGravity="mine",ofFcCp="mine",ofCrys="mine",}guard.mine=guard.mine or{}guard.mineRepairs=guard.mineRepairs or 0
guard.MINE_KEYS={}for _,entry in ipairs(guard.MINE)do
guard.MINE_KEYS[entry.key]=true
if guard.mine[entry.key]==nil then guard.mine[entry.key]=entry.start end
end
function guard.remember_mine(key,value)if value~=value then return false end
if guard.pre_fence()then guard.preFence[key]={v=value}end
if not guard.MINE_KEYS[key]then return false end
guard.mine[key]=value
return true
end
function guard.mine_before(key)return{mine=guard.mine[key],pre=guard.preFence[key]}end
function guard.mine_undo(key,before)if type(before)~="table"then return false end
if guard.MINE_KEYS[key]then guard.mine[key]=before.mine end
guard.preFence[key]=before.pre
return true
end
function guard.repair_mine(key)if not guard.MINE_KEYS[key]then return false end
local wanted=guard.mine[key]
local row=gPlayerSyncTable[0]if row==nil then return false end
if aj(row[key],wanted)then return false end
if not X("m",key)then return false end
row[key]=R(wanted)guard.mineRepairs=guard.mineRepairs+1
guard.note(OF.lang.fill("@ in your own row",tostring(key)))return true
end
function guard.mine_report()return guard.mineRepairs
end
guard.forced=guard.forced or 0
function guard.force(row,key,value)if row==nil or type(key)~="string"then return false end
if value==""then value=nil end
if value~=value or type(value)=="table"then return false end
local ak=_set_sync_table_field
if type(ak)=="function"then
if not pcall(ak,row,key,value)then return false end
else
local store=rawget(row,"_table")if type(store)~="table"then return false end
if value==nil then store[key]=false else store[key]=nil end
row[key]=value
end
guard.forced=guard.forced+1
if OF.wireWatch and OF.note_sync~=nil then OF.note_sync(key,true,value)end
return true
end
function guard.pre_fence()if network_is_server()then return false end
return not(OF.net~=nil and OF.net.fenced==true)end
guard.preFence=guard.preFence or{}guard.reasserts=guard.reasserts or 0
local function ah(key)if guard.MINE_KEYS[key]then return guard.mine[key]end
local row=gPlayerSyncTable[0]return row~=nil and row[key]or nil
end
function guard.reassert(key)if guard.ROW_OWNER[key]~="mine"then return false end
local row=gPlayerSyncTable[0]if row==nil then return false end
if not guard.force(row,key,ah(key))then return false end
guard.reasserts=guard.reasserts+1
return true
end
function guard.reassert_prefence()
local ai=0
local row=gPlayerSyncTable[0]if row==nil then return 0 end
local keys={}for key in pairs(guard.preFence)do keys[#keys+1]=key end
table.sort(keys)for _,key in ipairs(keys)do
if guard.ROW_OWNER[key]=="mine"then
local value=guard.preFence[key].v
if guard.MINE_KEYS[key]then value=guard.mine[key]end
if guard.force(row,key,value)then ai=ai+1 end
end
end
guard.preFence={}guard.reasserts=guard.reasserts+ai
return ai
end
for _,key in ipairs({"ofIdle","ofInMenu","ofPicking","ofSteerYaw","ofScale","ofUnseen","ofTasPlay","ofCheats","ofCheats2","ofCheats3","ofCheats4","ofCheats5","ofForgeSize","ofClones","ofClonesGone","ofInvisible","ofForgeReach","ofForgeMoved","ofForgeLook","ofForgeTint","ofForgeTint2","ofFrBox","ofFxBln","ofHsFresh","ofHsFrozen","ofStill","ofBingoMarks","ofPresses","ofScore","ofGmTime","ofHpGrab","ofHpGrabAt","ofArmsHud","ofGunDrop","ofGunTake","ofSplits","ofRunTime","ofRunGot","ofSplitGot","ofBrHit","ofRunMine","ofRunPick","ofVoted","ofChar","ofNoRun","ofSpotsClaim","ofBankHeld","ofBonusTook","ofRcState","ofDhState","ofFkOn","ofFkMelt","ofFkLook","ofDown","ofGmDeaths","ofTrans","ofSqV","ofFrStack","ofFrBoom","ofNwOut","ofOrb","ofOrbFed","ofCoil","ofCoilHit","ofOrbBite","ofCoilCut","ofNwHit","ofPatch","ofPatchHit","ofTtCur","ofSbMe","ofTwMe","ofLink","ofAct","ofSgSwing","ofSgHit","ofSgLives","ofNbHp","ofNbGun","ofNbTake","ofGfBall","ofBb","ofBbClaim","ofLsBet","ofCkBet","ofMpHit","ofMpMole","ofGtVote","ofIrStar","ofTlMe","ofRollAim","ofGravity","ofBountyAt","ofBountyTo","ofBountySeq","ofCrownTo","ofCrownGave","ofHzLife","ofBalAt","ofBalFound","ofPhProp","ofPhLift","ofOitcKills","ofRktBlast","ofRktGrab","ofRktShot","ofRktDownBy","ofKoGrab","ofKoUse","ofKoShare","ofKoRev","ofCostume","ofHat","ofPet","ofPossess","ofEmote","ofHold","ofHeld","ofPerch","ofWorn","ofTcFx","ofDoorMine","ofTicks","ofFacing","ofCoinSpill","ofMhCard"})do
hook_on_sync_table_change(gPlayerSyncTable[0],key,0,function()guard.repair_mine(key)end)end
hook_on_sync_table_change(gPlayerSyncTable[0],"ofCrownDied",0,function()guard.repair_mine("ofCrownDied")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofMhDied",0,function()guard.repair_mine("ofMhDied")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofMyShape",0,function()guard.repair_mine("ofMyShape")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofPhoto",0,function()guard.repair_mine("ofPhoto")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofKoPct",0,function()guard.repair_mine("ofKoPct")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofKoKOs",0,function()guard.repair_mine("ofKoKOs")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofKoFall",0,function()guard.repair_mine("ofKoFall")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofGmBlastPress",0,function()guard.repair_mine("ofGmBlastPress")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofShotFar",0,function()guard.repair_mine("ofShotFar")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofCapeSpin",0,function()guard.repair_mine("ofCapeSpin")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofMvPick",0,function()guard.repair_mine("ofMvPick")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofSilverGot",0,function()guard.repair_mine("ofSilverGot")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofSbState",0,function()guard.repair_mine("ofSbState")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofSbGrab",0,function()guard.repair_mine("ofSbGrab")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofFbKick",0,function()guard.repair_mine("ofFbKick")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofVbHit",0,function()guard.repair_mine("ofVbHit")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofSsStat",0,function()guard.repair_mine("ofSsStat")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofSsDemo",0,function()guard.repair_mine("ofSsDemo")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofChPose",0,function()guard.repair_mine("ofChPose")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofChDecoy",0,function()guard.repair_mine("ofChDecoy")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofBallRide",0,function()guard.repair_mine("ofBallRide")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofPermadead",0,function()guard.repair_mine("ofPermadead")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofGlassRow",0,function()guard.repair_mine("ofGlassRow")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofGlassFell",0,function()guard.repair_mine("ofGlassFell")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofPanes",0,function()guard.repair_mine("ofPanes")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofGdPos",0,function()guard.repair_mine("ofGdPos")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofFcCp",0,function()guard.repair_mine("ofFcCp")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofCrys",0,function()guard.repair_mine("ofCrys")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofDfParry",0,function()guard.repair_mine("ofDfParry")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofDfHit",0,function()guard.repair_mine("ofDfHit")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofDfLives",0,function()guard.repair_mine("ofDfLives")end)hook_on_sync_table_change(gPlayerSyncTable[0],"ofPetName",0,function()guard.repair_mine("ofPetName")end)guard.rowRepairs=guard.rowRepairs or 0
function guard.repair_my_row(key)if not OF.util.is_host()then return false end
local entry
for _,aq in ipairs(guard.MY_ROW)do
if aq.key==key then entry=aq end
end
if entry==nil then return false end
local row=gPlayerSyncTable[0]if row==nil then return false end
if same(row[key],entry.wanted)then return false end
row[key]=entry.wanted
guard.rowRepairs=guard.rowRepairs+1
guard.note(OF.lang.fill("@ in the host's own row",tostring(key)))guard.tell(OF.lang.t("Somebody tried to mute or jail the host. Put back. /kick removes them."),"Somebody is aiming at the host",8)return true
end
function guard.row_report()return guard.rowRepairs
end
