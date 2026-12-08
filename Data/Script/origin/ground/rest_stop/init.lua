require 'origin.common'

local rest_stop = {}

-- tables for this map's junctions
rest_stop.junction = {}

-- south junction
rest_stop.junction.south =
{
  dungeons = {},
  groundmaps = {{Flag=true,Zone='guildmaster_island',ID=1,Entry=3},
  {Flag=SV.forest_camp.ExpositionComplete,Zone='guildmaster_island',ID=3,Entry=2},
  {Flag=SV.cliff_camp.ExpositionComplete,Zone='guildmaster_island',ID=4,Entry=2},
  {Flag=SV.canyon_camp.ExpositionComplete,Zone='guildmaster_island',ID=5,Entry=2}}
}

-- north junction
rest_stop.junction.north =
{
  dungeons = { 'thunderstruck_pass', 'veiled_ridge', 'snowbound_path', 'treacherous_mountain', 'hope_road', 'cave_of_whispers' },
  --also dungeon 21: royal halls, is accessible by ???
  --also dungeon 22: cave of solace, is accessible by having 8 key items
  groundmaps ={{Flag=SV.final_stop.ExpositionComplete,Zone='guildmaster_island',ID=7,Entry=0},
  {Flag=SV.guildmaster_summit.GameComplete,Zone='guildmaster_island',ID=8,Entry=0}}
}

--------------------------------------------------
-- Map Callbacks
--------------------------------------------------
function rest_stop.Init(map)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  PrintInfo("=>> Init_rest_stop")

  COMMON.RespawnAllies()
  
  rest_stop.old_date = os.time()
end

function rest_stop.Enter(map)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine

  SV.checkpoint = 
  {
    Zone    = 'guildmaster_island', Segment  = -1,
    Map  = 6, Entry  = 1
  }
  
  if SV.supply_corps.Status <= 13 then
    GROUND:Hide("Tent_1")
    GROUND:Hide("Campfire")
  end
  
  --when arriving the first time, play this cutscene
  if SV.rest_stop.BossPhase == 0 then
    rest_stop.BeginExposition(false)
  elseif SV.rest_stop.BossPhase == 1 then
    rest_stop.BeginExposition(true)
  elseif SV.rest_stop.BossPhase == 3 then
    rest_stop.Steelix_Success()
	SV.rest_stop.BossPhase = 4
    SV.rest_stop.ExpositionComplete = true
  else
    rest_stop.SetupNpcs()
    GAME:FadeIn(20)
  end
end

function rest_stop.Update(map, time)
  
  if SV.rest_stop.ExpositionComplete and SV.secret.Wish == false then
    local cur_date = os.time()
    local date_diff = os.difftime(cur_date, SV.session_start)
    if date_diff > 604800 then
      rest_stop.SpecialEvent()
    end
  end
end

--------------------------------------------------
-- Map Begin Functions
--------------------------------------------------

function rest_stop.SetupNpcs()
  
  
  if SV.team_rivals.Status == 4 then
    GROUND:Unhide("Rival_1")
    GROUND:Unhide("Rival_2")
  elseif SV.team_rivals.Status == 5 then
    GROUND:Unhide("Rival_1")
    local rival1 = CH('Rival_1')
    GROUND:TeleportTo(rival1, 232, 328, Direction.Left)
    local questname = "QuestRival2"
    local quest = SV.missions.Missions[questname]
    if quest ~= nil and quest.Complete == COMMON.MISSION_COMPLETE then
      GROUND:Unhide("Rival_2")
    end
  elseif SV.team_rivals.Status == 6 then
    GROUND:Unhide("Rival_1")
    GROUND:Unhide("Rival_2")
  elseif SV.team_rivals.Status == 8 then
    -- TODO cycling
  end


  if SV.team_dark.Status == 1 then
    GROUND:Unhide("NPC_GangOut")
	local questname = "QuestIce"
    local quest = SV.missions.Missions[questname]
	if quest ~= nil and quest.Complete == COMMON.MISSION_COMPLETE then
	  GROUND:Unhide("NPC_GangIn")
	end
  elseif SV.team_dark.Status == 2 then
    GROUND:Unhide("NPC_GangOut")
	GROUND:Unhide("NPC_GangIn")
  elseif SV.team_dark.Status == 3 then
    -- absent; they're laying low
  elseif SV.team_dark.Status == 4 then
    -- TODO cycling
  end


  if SV.team_dragon.Status == 3 then
    GROUND:Unhide("NPC_Dragon_2")
    GROUND:Unhide("NPC_Dragon_3")
	
	local questname = "QuestDragon"
    local quest = SV.missions.Missions[questname]
	if quest ~= nil and quest.Complete == COMMON.MISSION_COMPLETE then
	  GROUND:Unhide("NPC_Dragon_1")
	end
  elseif SV.team_dragon.Status == 4 then
    GROUND:Unhide("NPC_Dragon_1")
    GROUND:Unhide("NPC_Dragon_2")
    GROUND:Unhide("NPC_Dragon_3")
    GROUND:Unhide("NPC_Protege")
    GROUND:Unhide("NPC_Protege_Tutor")
  elseif SV.team_dragon.Status == 6 then
    GROUND:Unhide("NPC_Dragon_1")
    GROUND:Unhide("NPC_Dragon_2")
    GROUND:Unhide("NPC_Dragon_3")
    GROUND:Unhide("NPC_Protege_Tutor")
	
	local protegeTutor = CH('NPC_Protege_Tutor')
	local protegeTutorData = RogueEssence.Dungeon.CharData()
	protegeTutorData.BaseForm = RogueEssence.Dungeon.MonsterID("flygon", 0, "normal", Gender.Male)
	protegeTutor.Data = protegeTutorData
  elseif SV.team_dragon.Status == 8 then
    GROUND:Unhide("NPC_Protege")
	if SV.team_dragon.Cycle == 3 then
      GROUND:Unhide("NPC_Dragon_1")
      GROUND:Unhide("NPC_Dragon_2")
      GROUND:Unhide("NPC_Dragon_3")
	end
  end
  
  if SV.team_firecracker.Status == 2 then
    GROUND:Unhide("NPC_Seer")
	GROUND:Unhide("NPC_Conjurer")
  elseif SV.team_firecracker.Status == 5 and SV.team_firecracker.Cycle == 4 then
    GROUND:Unhide("NPC_Seer")
	GROUND:Unhide("NPC_Conjurer")
	
	local conjurer = CH('NPC_Conjurer')
	local conjurerData = RogueEssence.Dungeon.CharData()
	conjurerData.BaseForm = RogueEssence.Dungeon.MonsterID("typhlosion", 1, "normal", Gender.Male)
	conjurer.Data = conjurerData
  end
  
  if SV.supply_corps.Status >= 15 then
	local carry = CH('NPC_Carry')
	local carryData = RogueEssence.Dungeon.CharData()
	carryData.BaseForm = RogueEssence.Dungeon.MonsterID("machoke", 1, "normal", Gender.Male)
	carry.Data = carryData
  end
  
  if SV.supply_corps.Status < 10 then
    --pass
  elseif SV.supply_corps.Status <= 11 then
    GROUND:Unhide("NPC_Storehouse")
  elseif SV.supply_corps.Status <= 15 then
    GROUND:Unhide("NPC_Storehouse")
    GROUND:Unhide("NPC_Carry")
    GROUND:Unhide("NPC_Deliver")
	if SV.supply_corps.Status <= 13 or SV.supply_corps.Status == 15 then
	  local carry = CH('NPC_Carry')
	  local deliver = CH('NPC_Deliver')
	  GROUND:TeleportTo(carry, 304, 248, Direction.UpRight)
	  GROUND:TeleportTo(deliver, 320, 264, Direction.UpRight)
	end
  elseif SV.supply_corps.Status >= 20 then
    --cycle appearances
	if SV.supply_corps.ManagerCycle == 0 or SV.supply_corps.ManagerCycle == 6 then
	
	else
	  if SV.supply_corps.CarryCycle == 4 then
	    GROUND:Unhide("NPC_Carry")
	  end
	  if SV.supply_corps.DeliverCycle == 4 then
	    GROUND:Unhide("NPC_Deliver")
	  end
	  if SV.supply_corps.ManagerCycle == 4 then
	    GROUND:Unhide("NPC_Storehouse")
	  end
	end
  end
  
  if SV.rest_stop.DaysSinceBoss >= 3 and not SV.rest_stop.BossSolved then

    GROUND:Unhide("Boss_1")
    GROUND:Unhide("Boss_2")
    GROUND:Unhide("Boss_3")
    GROUND:Unhide("Boss_4")
    GROUND:Unhide("Boss_5")
    GROUND:Unhide("Boss_6")
  elseif SV.rest_stop.BossSolved then
    GROUND:Unhide("Boss_1")
    GROUND:Unhide("Boss_2")
    GROUND:Unhide("Boss_3")
    GROUND:Unhide("Boss_4")
  end
  
end

function rest_stop.BeginExposition(shortened)
  
  UI:WaitShowTitle(GAME:GetCurrentGround().Name:ToLocal(), 20)
  GAME:WaitFrames(30)
  UI:WaitHideTitle(20)
  
  --camerawork
  GAME:MoveCamera(228, 300, 1, false)
  GAME:FadeIn(20)
  
  
  --walk in
  local player = CH('PLAYER')
  rest_stop.Concurrent_Sequence(player)
  
  --bosses appear
  GROUND:Unhide("Boss_1")
  GROUND:Unhide("Boss_2")
  GROUND:Unhide("Boss_3")
  GROUND:Unhide("Boss_4")
  GROUND:Unhide("Boss_5")
  GROUND:Unhide("Boss_6")
  
  SOUND:PlayBGM("Threat.ogg", false)
  
  --bosses talk
  UI:ResetSpeaker()
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Boss_Line_001']))
  if shortened then
    UI:WaitShowDialogue("Return version")
  end
  
  --battle!
  SV.rest_stop.BossPhase = 1
  COMMON.BossTransition()
  GAME:EnterDungeon('guildmaster_island', 0, 6, 0, RogueEssence.Data.GameProgress.DungeonStakes.Progress, true, true)
end


function rest_stop.Concurrent_Sequence(chara)
  local turnTime = 4
  GROUND:MoveToPosition(chara, 220, 292, false, 2)
  GROUND:CharAnimateTurnTo(chara, Direction.Left, turnTime)
  GAME:WaitFrames(20)
  GROUND:CharAnimateTurn(chara, Direction.Right, turnTime, false)
  GAME:WaitFrames(20)
  GROUND:CharAnimateTurn(chara, Direction.Left, turnTime, true)
  GAME:WaitFrames(20)
  GROUND:CharAnimateTurn(chara, Direction.Right, turnTime, false)
  GAME:WaitFrames(20)
  GROUND:CharAnimateTurnTo(chara, Direction.Up, turnTime)
end

function rest_stop.Steelix_Success()
  
  
  GROUND:Unhide("Boss_1")
  GROUND:Unhide("Boss_2")
  GROUND:Unhide("Boss_3")
  GROUND:Unhide("Boss_4")
  GROUND:Unhide("Boss_5")
  GROUND:Unhide("Boss_6")
  
  GAME:FadeIn(20)
  
  UI:ResetSpeaker()
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Boss_Line_Success_001']))
  
  GROUND:Hide("Boss_1")
  GROUND:Hide("Boss_2")
  GROUND:Hide("Boss_3")
  GROUND:Hide("Boss_4")
  GROUND:Hide("Boss_5")
  GROUND:Hide("Boss_6")
  
  GAME:UnlockDungeon('thunderstruck_pass')
  GAME:UnlockDungeon('veiled_ridge')
end

--------------------------------------------------
-- Objects Callbacks
--------------------------------------------------


function rest_stop.Rival_1_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  
  local enemy = CH('Rival_2')
  local player = CH('PLAYER')

  if SV.team_rivals.Status == 4 then
  
    UI:SetSpeaker(chara)--set the dialogue box's speaker to the character
    UI:SetSpeakerEmotion("Determined")
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Rival_1_Line_001'], enemy:GetDisplayName()))
    
    SV.team_rivals.SpokenTo = true
  
  elseif SV.team_rivals.Status == 5 then
  
    local questname = "QuestRival2"
    local quest = SV.missions.Missions[questname]
    
    local zone_summary = _DATA.DataIndices[RogueEssence.Data.DataManager.DataType.Zone]:Get("thunderstruck_pass")
    
    if quest == nil then
      UI:SetSpeaker(chara)
      GROUND:CharTurnToChar(chara,player)
      UI:SetSpeakerEmotion("Worried")
      UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Rival_1_Help_Line_001'], enemy:GetDisplayName(), zone_summary:GetColoredName()))
    
      COMMON.CreateMission(questname,
      { Complete = COMMON.MISSION_INCOMPLETE, Type = COMMON.SIDEQUEST_TYPE_RESCUE,
          DestZone = "thunderstruck_pass", DestSegment = 0, DestFloor = 8,
          FloorUnknown = false,
          TargetSpecies = RogueEssence.Dungeon.MonsterID("zangoose", 0, "normal", Gender.Female),
          ClientSpecies = RogueEssence.Dungeon.MonsterID("seviper", 0, "normal", Gender.Female) }
      )
    elseif quest.Complete == COMMON.MISSION_INCOMPLETE then
      UI:SetSpeaker(chara)
      GROUND:CharTurnToChar(chara,player)
      UI:SetSpeakerEmotion("Pain")
      UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Rival_1_Help_Line_002'], enemy:GetDisplayName(), zone_summary:GetColoredName()))
    else
      UI:SetSpeaker(chara)
      GROUND:CharTurnToChar(chara,player)
      UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Rival_1_Complete_Line_001'], enemy:GetDisplayName()))

      local receive_item = RogueEssence.Dungeon.InvItem("xcl_element_poison_silk")
      COMMON.GiftItem(player, receive_item)
    
      COMMON.CompleteMission("QuestRival2")
    
      SV.team_rivals.Status = 6
    end
  
  elseif SV.team_rivals.Status == 6 then
    UI:SetSpeaker(chara)
    GROUND:CharTurnToChar(chara,player)
    UI:SetSpeakerEmotion("Determined")
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Rival_1_Complete_Line_002'], enemy:GetDisplayName()))
  end
  
  
end
  
function rest_stop.Rival_2_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  
  local enemy = CH('Rival_1')
  local player = CH('PLAYER')

  if SV.team_rivals.Status == 4 then
  
    UI:SetSpeaker(chara)--set the dialogue box's speaker to the character
    UI:SetSpeakerEmotion("Determined")
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Rival_2_Line_001'], enemy:GetDisplayName()))
    
    SV.team_rivals.SpokenTo = true
  
  elseif SV.team_rivals.Status == 5 or SV.team_rivals.Status == 6 then
  
    UI:SetSpeaker(chara)
    GROUND:CharTurnToChar(chara,player)
    UI:SetSpeakerEmotion("Pain")
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Rival_2_Help_Line_001'], enemy:GetDisplayName()))
    
  end
  
  
end


function rest_stop.NPC_Dragon_1_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  rest_stop.DragonTalk()
end
  
function rest_stop.NPC_Dragon_2_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  rest_stop.DragonTalk()
end
  
function rest_stop.NPC_Dragon_3_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  rest_stop.DragonTalk()
end
  
function rest_stop.NPC_Protege_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  rest_stop.DragonTalk()
end
  
function rest_stop.NPC_Protege_Tutor_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  rest_stop.DragonTalk()
end

function rest_stop.DragonTalk()
  local dragon1 = CH('NPC_Dragon_1')
  local dragon2 = CH('NPC_Dragon_2')
  local dragon3 = CH('NPC_Dragon_3')
  local protege = CH('NPC_Protege')
  local protegeTutor = CH('NPC_Protege_Tutor')
  
  if SV.team_dragon.Status == 3 then
    local questname = "QuestDragon"
    local quest = SV.missions.Missions[questname]
	
    if quest == nil then
      UI:SetSpeaker(dragon3)
      UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Dragon_Line_001']))
	  
	  COMMON.CreateMission(questname,
	{ Complete = COMMON.MISSION_INCOMPLETE, Type = COMMON.SIDEQUEST_TYPE_RESCUE,
      DestZone = "snowbound_path", DestSegment = 0, DestFloor = 14,
      FloorUnknown = false,
      TargetSpecies = RogueEssence.Dungeon.MonsterID("charizard", 0, "normal", Gender.Male),
      ClientSpecies = RogueEssence.Dungeon.MonsterID("aerodactyl", 0, "normal", Gender.Male) }
	)
    elseif quest.Complete == COMMON.MISSION_INCOMPLETE then
      UI:SetSpeaker(dragon3)
      UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Dragon_Line_002']))
    else
      rest_stop.Dragon_Complete()
    end
  
  elseif SV.team_dragon.Status == 4 then
      UI:SetSpeaker(dragon1)
      UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Dragon_Rescue_Line_002']))
  elseif SV.team_dragon.Status == 6 then
    if SV.team_dragon.SpokenTo == false then
      UI:SetSpeaker(dragon1)
      UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Dragon_Line_003']))
	else
      UI:SetSpeaker(dragon1)
      UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Dragon_Line_004']))
	end
  elseif SV.team_dragon.Status == 8 then
    UI:SetSpeaker(dragon1)
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Dragon_Line_005']))
  end
  
  SV.team_dragon.SpokenTo = true
end

function rest_stop.Dragon_Complete()
  local dragon1 = CH('NPC_Dragon_1')
  local dragon2 = CH('NPC_Dragon_2')
  local dragon3 = CH('NPC_Dragon_3')
  local protege = CH('NPC_Protege')
  local protegeTutor = CH('NPC_Protege_Tutor')
  local player = CH('PLAYER')
  
  GROUND:Unhide("NPC_Protege")
  GROUND:Unhide("NPC_Protege_Tutor")
  
  UI:SetSpeaker(dragon1)
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Dragon_Rescue_Line_001']))
  
  local receive_item = RogueEssence.Dungeon.InvItem("xcl_element_dragon_silk")
  COMMON.GiftItem(player, receive_item)
  
  COMMON.CompleteMission("QuestDragon")
  
  SV.team_dragon.Status = 4
end


function rest_stop.NPC_Seer_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  GROUND:CharTurnToChar(chara,CH('PLAYER'))--make the chara turn to the player
  UI:SetSpeaker(chara)--set the dialogue box's speaker to the character
  
  if SV.team_firecracker.Status ~= 5 then
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Seer_Line_001']))
	SV.team_firecracker.SpokenTo = true
  else
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Seer_Line_002']))
  end
end

function rest_stop.NPC_Conjurer_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  GROUND:CharTurnToChar(chara,CH('PLAYER'))--make the chara turn to the player
  UI:SetSpeaker(chara)--set the dialogue box's speaker to the character
  
  if SV.team_firecracker.Status ~= 5 then
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Conjurer_Line_001']))
	SV.team_firecracker.SpokenTo = true
  else
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Conjurer_Line_002']))
  end
end

function rest_stop.Supply_Start(questname)

  local player = CH('PLAYER')
  local carry = CH('NPC_Carry')
  local deliver = CH('NPC_Deliver')
  local storehouse = CH('NPC_Storehouse')
  
  local zone_summary = _DATA.DataIndices[RogueEssence.Data.DataManager.DataType.Zone]:Get("copper_quarry")
  
  local outlaw_summary = _DATA.DataIndices[RogueEssence.Data.DataManager.DataType.Monster]:Get("weavile")
  local other_outlaw_team_name = "[color=#FFA5FF]" .. RogueEssence.StringKey("TEAM_FOREST"):ToLocal() .. "[color]"
  local outlaw_team_name = "[color=#FFA5FF]" .. RogueEssence.StringKey("TEAM_MOUNTAIN"):ToLocal() .. "[color]"
  
  --Another robbery!?[br]Did the Forest Clan return?
  --
  --They did this to send a message.[br]Said if we went any further through these caves, there would be bad news for us.
  --No.[pause=0] We're not backing down.[br] The explorers need their camps![pause=0] I'm putting the word out for this criminal!
  
  --I've got a bounty to take down that Weavile in {0}!
  
  UI:SetSpeaker(storehouse)
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Storehouse_Help_001'], other_outlaw_team_name))
  
  UI:SetSpeaker(deliver)
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Storehouse_Help_002'], outlaw_summary:GetColoredName(), outlaw_team_name))
  
  UI:SetSpeaker(carry)
  UI:SetSpeakerEmotion("Worried")
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Storehouse_Help_003']))
  
  UI:SetSpeaker(storehouse)
  GROUND:CharSetEmote(storehouse, "angry", 4)
  UI:SetSpeakerEmotion("Angry")
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Storehouse_Help_004']))
  
  
  --add the quest
  COMMON.CreateMission(questname,
{ Complete = COMMON.MISSION_INCOMPLETE, Type = COMMON.SIDEQUEST_TYPE_OUTLAW,
  DestZone = "copper_quarry", DestSegment = 0, DestFloor = 4,
  FloorUnknown = true,
  ClientSpecies = storehouse.CurrentForm,
  TargetSpecies = RogueEssence.Dungeon.MonsterID("weavile", 0, "normal", Gender.Female) }
  )
  
end

function rest_stop.Supply_Complete(questname)
  local player = CH('PLAYER')
  local carry = CH('NPC_Carry')
  local deliver = CH('NPC_Deliver')
  local storehouse = CH('NPC_Storehouse')
  
  GROUND:CharTurnToChar(storehouse,CH('PLAYER'))
  UI:SetSpeaker(storehouse)
  --
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Storehouse_Complete_001'], GAME:GetTeamName()))
  --give reward
  local receive_item = RogueEssence.Dungeon.InvItem("berry_liechi")
  COMMON.GiftItem(player, receive_item)
  receive_item = RogueEssence.Dungeon.InvItem("berry_ganlon")
  COMMON.GiftItem(player, receive_item)
  receive_item = RogueEssence.Dungeon.InvItem("berry_petaya")
  COMMON.GiftItem(player, receive_item)
  receive_item = RogueEssence.Dungeon.InvItem("berry_apicot")
  COMMON.GiftItem(player, receive_item)
  receive_item = RogueEssence.Dungeon.InvItem("berry_salac")
  COMMON.GiftItem(player, receive_item)
  receive_item = RogueEssence.Dungeon.InvItem("berry_starf")
  COMMON.GiftItem(player, receive_item)
  --complete mission and move to done
  COMMON.CompleteMission(questname)
  SV.supply_corps.Status = 13
end

function rest_stop.NPC_Storehouse_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  
  local player = CH('PLAYER')
  UI:SetSpeaker(chara)
  
  if SV.supply_corps.Status <= 10 then
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Storehouse_Line_001']))
  elseif SV.supply_corps.Status == 11 then
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Storehouse_Line_001']))
  elseif SV.supply_corps.Status == 12 then
    local questname = "OutlawMountain1"
    local quest = SV.missions.Missions[questname]
    if quest == nil then
      rest_stop.Supply_Start(questname)
    elseif quest.Complete == COMMON.MISSION_INCOMPLETE then
	  GROUND:CharTurnToChar(chara,CH('PLAYER'))
	  local zone_summary = _DATA.DataIndices[RogueEssence.Data.DataManager.DataType.Zone]:Get("copper_quarry")
	  
	  local outlaw_summary = _DATA.DataIndices[RogueEssence.Data.DataManager.DataType.Monster]:Get("weavile")
	
      UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Storehouse_Line_002'], outlaw_summary:GetColoredName(), zone_summary:GetColoredName()))
    else
	  rest_stop.Supply_Complete(questname)
    end
  elseif SV.supply_corps.Status == 13 then
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Storehouse_Line_003']))
  elseif SV.supply_corps.Status == 14 then
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Storehouse_Line_004']))
  elseif SV.supply_corps.Status == 15 then
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Storehouse_Line_005']))
  elseif SV.supply_corps.Status == 20 then
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Storehouse_Line_Route']))
  end
end



function rest_stop.NPC_Carry_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  
  UI:SetSpeaker(chara)
  
  if SV.supply_corps.Status == 12 then
    local questname = "OutlawMountain1"
    local quest = SV.missions.Missions[questname]
    if quest == nil then
      rest_stop.Supply_Start(questname)
    elseif quest.Complete == COMMON.MISSION_INCOMPLETE then
	  GROUND:CharTurnToChar(chara,CH('PLAYER'))
      UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Carry_Line_002']))
    else
      rest_stop.Supply_Complete(questname)
    end
  elseif SV.supply_corps.Status == 13 then
    GROUND:CharTurnToChar(chara,CH('PLAYER'))
	local outlaw_team_name = "[color=#FFA5FF]" .. RogueEssence.StringKey("TEAM_MOUNTAIN"):ToLocal() .. "[color]"
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Carry_Line_003'], outlaw_team_name))
  elseif SV.supply_corps.Status == 14 then
    GROUND:CharTurnToChar(chara,CH('PLAYER'))
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Carry_Line_004']))
  elseif SV.supply_corps.Status == 15 then
	local zone_summary = _DATA.DataIndices[RogueEssence.Data.DataManager.DataType.Zone]:Get("snowbound_path")
    GROUND:CharTurnToChar(chara,CH('PLAYER'))
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Carry_Line_005'], zone_summary:GetColoredName()))
  elseif SV.supply_corps.Status == 20 then
    GROUND:CharTurnToChar(chara,CH('PLAYER'))
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Carry_Line_Route']))
  end
  
end

function rest_stop.NPC_Deliver_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  
  UI:SetSpeaker(chara)
  
  if SV.supply_corps.Status == 12 then
    local questname = "OutlawMountain1"
    local quest = SV.missions.Missions[questname]
    if quest == nil then
      rest_stop.Supply_Start(questname)
    elseif quest.Complete == COMMON.MISSION_INCOMPLETE then
	  GROUND:CharTurnToChar(chara,CH('PLAYER'))
	  local outlaw_team_name = "[color=#FFA5FF]" .. RogueEssence.StringKey("TEAM_MOUNTAIN"):ToLocal() .. "[color]"
      UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Deliver_Line_001'], outlaw_team_name))
    else
      rest_stop.Supply_Complete(questname)
    end
  elseif SV.supply_corps.Status == 13 then
    GROUND:CharTurnToChar(chara,CH('PLAYER'))
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Deliver_Line_002']))
  elseif SV.supply_corps.Status == 14 then
    GROUND:CharTurnToChar(chara,CH('PLAYER'))
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Deliver_Line_003']))
  elseif SV.supply_corps.Status == 15 then
    GROUND:CharTurnToChar(chara,CH('PLAYER'))
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Deliver_Line_004']))
  elseif SV.supply_corps.Status == 20 then
    GROUND:CharTurnToChar(chara,CH('PLAYER'))
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Deliver_Line_Route']))
  end
end


function rest_stop.Boss_1_Action(chara, activator)
  if SV.rest_stop.BossSolved then
    
  else
    rest_stop.Rock_Boss(chara, activator)
  end
end

function rest_stop.Boss_2_Action(chara, activator)
  if SV.rest_stop.BossSolved then
    
  else
    rest_stop.Rock_Boss(chara, activator)
  end
end

function rest_stop.Rock_Boss(chara, activator)
  
  local questname = "QuestRock"
  local quest = SV.missions.Missions[questname]
	
  
  if quest == nil then
    UI:SetSpeaker(chara)
    GROUND:CharTurnToChar(chara,CH('PLAYER'))
	UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Rock_Boss_Line_001']))
	
	COMMON.CreateMission(questname,
	{ Complete = COMMON.MISSION_INCOMPLETE, Type = COMMON.SIDEQUEST_TYPE_RESCUE,
      DestZone = "veiled_ridge", DestSegment = 0, DestFloor = 10,
      FloorUnknown = false,
      TargetSpecies = RogueEssence.Dungeon.MonsterID("exploud", 0, "normal", Gender.Male),
      ClientSpecies = RogueEssence.Dungeon.MonsterID("aggron", 0, "normal", Gender.Male) }
	)
  elseif quest.Complete == COMMON.MISSION_INCOMPLETE then
    UI:SetSpeaker(chara)
    GROUND:CharTurnToChar(chara,CH('PLAYER'))
	UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Rock_Boss_Line_002']))
  else
    rest_stop.Rock_Complete()
  end
end

function rest_stop.Boss_3_Action(chara, activator)
  if SV.rest_stop.BossSolved then
    
  else
    rest_stop.Screech_Rabble(chara, activator)
  end
end

function rest_stop.Boss_4_Action(chara, activator)
  if SV.rest_stop.BossSolved then
    
  else
    rest_stop.Screech_Rabble(chara, activator)
  end
end

function rest_stop.Screech_Rabble(chara, activator)

  local questname = "QuestRock"
  local quest = SV.missions.Missions[questname]
  
  if quest ~= nil and quest.Complete == COMMON.MISSION_COMPLETE then
    rest_stop.Rock_Complete()
  else
    UI:SetSpeaker(chara)
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Screech_Rabble_Line_001']))
  end
end



function rest_stop.Boss_5_Action(chara, activator)
  rest_stop.Loud_Rabble(chara, activator)
end

function rest_stop.Boss_6_Action(chara, activator)
  rest_stop.Loud_Rabble(chara, activator)
end

function rest_stop.Loud_Rabble(chara, activator)

  local questname = "QuestRock"
  local quest = SV.missions.Missions[questname]
  
  if quest ~= nil and quest.Complete == COMMON.MISSION_COMPLETE then
    rest_stop.Rock_Complete()
  else
    UI:SetSpeaker(chara)
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Loud_Rabble_Line_001']))
  end
end


function rest_stop.Rock_Complete()
  local player = CH('PLAYER')
  local rock1 = CH('Boss_1')
  local loud1 = CH('Boss_5')
  local loud2 = CH('Boss_6')
  local loud_boss = CH('Boss_Loud')
  
  UI:SetSpeaker(loud1)
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Loud_Boss_Line_001']))
  
  GROUND:Unhide("Boss_Loud")
  
  GAME:WaitFrames(60)
  
  UI:SetSpeaker(loud_boss)
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Loud_Boss_Line_002']))
  
  UI:SetSpeaker(loud1)
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Loud_Boss_Line_003']))
  
  GROUND:Hide("Boss_5")
  GROUND:Hide("Boss_6")
  GROUND:Hide("Boss_Loud")
  
  GAME:WaitFrames(60)
  
  UI:SetSpeaker(rock1)
  UI:SetSpeakerEmotion("Stunned")
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Loud_Boss_Line_004']))
  
  UI:SetSpeakerEmotion("Normal")
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Rock_Boss_Reward']))
  
  
  local receive_item = RogueEssence.Dungeon.InvItem("xcl_element_rock_silk")
  COMMON.GiftItem(player, receive_item)
  
  
  COMMON.CompleteMission("QuestRock")
  
  SV.rest_stop.BossSolved = true
end


function rest_stop.NPC_GangIn_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  
  -- complete the mission
  if SV.team_dark.Status == 1 then
    
	rest_stop.Ice_Complete()
  else

	UI:SetSpeaker(chara)
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['GangIn_Line_001']))
  end
end

function rest_stop.NPC_GangOut_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  
  if SV.team_dark.Status == 1 then
  
  local questname = "QuestIce"
  local quest = SV.missions.Missions[questname]
  
  if quest == nil then
    UI:SetSpeaker(chara)
    GROUND:CharTurnToChar(chara,CH('PLAYER'))
	UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['GangOut_Line_001']))
	
	COMMON.CreateMission(questname,
	{ Complete = COMMON.MISSION_INCOMPLETE, Type = COMMON.SIDEQUEST_TYPE_RESCUE,
      DestZone = "treacherous_mountain", DestSegment = 0, DestFloor = 9,
      FloorUnknown = false,
      TargetSpecies = RogueEssence.Dungeon.MonsterID("sneasel", 1, "normal", Gender.Male),
      ClientSpecies = RogueEssence.Dungeon.MonsterID("sneasel", 0, "normal", Gender.Male)
	}
	)
  else if quest.Complete == COMMON.MISSION_INCOMPLETE then
      UI:SetSpeaker(chara)
      GROUND:CharTurnToChar(chara,CH('PLAYER'))
	  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['GangOut_Line_002']))
    else
      rest_stop.Ice_Complete()
    end
  end
  
  elseif SV.team_dark.Status == 2 then
    
	UI:SetSpeaker(chara)
    UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['GangOut_Line_003']))
  end
  
end


function rest_stop.Ice_Complete()
  local gang_in = CH('NPC_GangIn')
  local gang_out = CH('NPC_GangOut')
  local player = CH('PLAYER')
  
  UI:SetSpeaker(gang_out)
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['GangOut_Done_Line_001']))
  UI:SetSpeaker(gang_in)
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['GangIn_Done_Line_001']))
  
  GAME:WaitFrames(60)
  
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['GangIn_Done_Line_002']))
  
  UI:SetSpeaker(gang_out)
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['GangOut_Done_Line_002']))
  
  -- turn to player
  UI:SetSpeaker(gang_out)
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['GangOut_Done_Line_003']))
  
  local receive_item = RogueEssence.Dungeon.InvItem("xcl_element_ice_silk")
  COMMON.GiftItem(player, receive_item)
  
  
  COMMON.CompleteMission("QuestIce")
  
  SV.team_dark.Status = 2
end

function rest_stop.North_Exit_Touch(obj, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  COMMON.ShowDestinationMenu(rest_stop.junction.north.dungeons, rest_stop.junction.north.groundmaps)
end

function rest_stop.South_Exit_Touch(obj, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  COMMON.ShowDestinationMenu(rest_stop.junction.south.dungeons, rest_stop.junction.south.groundmaps)
end

function rest_stop.Assembly_Action(obj, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  UI:ResetSpeaker()
  COMMON.ShowTeamAssemblyMenu(obj, COMMON.RespawnAllies)
end

function rest_stop.Storage_Action(obj, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  COMMON:ShowTeamStorageMenu()
end




function rest_stop.Teammate1_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  COMMON.GroundInteract(activator, chara)
end

function rest_stop.Teammate2_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  COMMON.GroundInteract(activator, chara)
end

function rest_stop.Teammate3_Action(chara, activator)
  DEBUG.EnableDbgCoro() --Enable debugging this coroutine
  COMMON.GroundInteract(activator, chara)
end


function rest_stop.SpecialEvent()
  local player = CH('PLAYER')
  local current_ground = GAME:GetCurrentGround()
  GAME:FadeOut(true, 20)
  GAME:CutsceneMode(true)
  local base_form = RogueEssence.Dungeon.MonsterID("jirachi", 0, "normal", Gender.Genderless)
  local temp_char = RogueEssence.Ground.GroundChar(base_form, RogueElements.Loc(220,200), Direction.Down, "Special")
  current_ground:AddTempChar(temp_char)
  GROUND:TeleportTo(player, temp_char.MapLoc.X, temp_char.MapLoc.Y + 48, Direction.Up)
  GAME:WaitFrames(20)
  GAME:FadeIn(60)
  
  SOUND:PlayBattleSE("EVT_Emote_Exclaim_2")
  GROUND:CharSetEmote(player, "exclaim", 1)
  
  GAME:WaitFrames(20)
  
  UI:SetSpeaker(temp_char)
  
  UI:WaitShowDialogue(STRINGS:Format(STRINGS.MapStrings['Special_Event_001']))
  
  local recruit = _DATA.Save.ActiveTeam:CreatePlayer(_DATA.Save.Rand, base_form, 10, "", 0)
  local talk_evt = RogueEssence.Dungeon.BattleScriptEvent("AllyInteract")
  recruit.ActionEvents:Add(talk_evt)
  COMMON.JoinTeamWithFanfare(recruit, false)
  
  GAME:FadeOut(false, 30)
  current_ground:RemoveTempChar(temp_char)
  GAME:CutsceneMode(false)
  GAME:FadeIn(30)
  
  SV.secret.Wish = true
end

return rest_stop
