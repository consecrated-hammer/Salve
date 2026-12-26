local function equal(actual, expected, label)
    if actual ~= expected then
        error(("%s: expected %s, got %s"):format(label, tostring(expected), tostring(actual)))
    end
end

local ns = {
    DISPEL_TYPES = { "Magic", "Curse", "Disease", "Poison" },
    DISPELLABLE_FILTER = "HARMFUL",
    db = {
        soundEnabled = false,
        dispelSoundEnabled = false,
        movementSoundEnabled = false,
        soundChannel = "Master",
        soundFile = nil,
        learnMode = true,
    },
    learned = { auras = {}, movement = {} },
    knownDispels = {
        { cures = { Magic = true } },
    },
}
local messages = {}
local canDispel = true
function ns.CanDispel() return canDispel end
function ns.Print(text) messages[#messages + 1] = text end
function ns.CuresText() return "test" end

issecretvalue = function() return false end
local encounterActive = false
InCombatLockdown = function() return false end
function ns.StructuralChangesUnsafe()
    return InCombatLockdown() or encounterActive
end
local currentInstanceName, currentInstanceID = "Test Instance", 2993
local currentInstanceType
local currentMapID, currentMapName = 42, "Duskwood"
GetInstanceInfo = function()
    return currentInstanceName, currentInstanceType, nil, nil, nil, nil, nil, currentInstanceID
end
C_Map = {
    GetBestMapForUnit = function() return currentMapID end,
    GetMapInfo = function() return { name = currentMapName } end,
}
IsInRaid = function() return false end
IsInGroup = function() return true end
GetNumSubgroupMembers = function() return 2 end
GetNumGroupMembers = function() return 3 end
local playedSound = {}
PlaySoundFile = function(file, channel)
    playedSound[#playedSound + 1] = { file = file, channel = channel }
    return true
end
Enum = { UnitAuraSoundTrigger = { Added = 0 } }
local createdFrames, refreshTimer = {}, nil
CreateFrame = function()
    local frame = { event = nil, unit = nil, script = nil }
    function frame:SetScript(_, callback) self.script = callback end
    function frame:RegisterUnitEvent(event, unit)
        self.event, self.unit = event, unit
    end
    function frame:UnregisterEvent(event)
        if self.event == event then self.event, self.unit = nil, nil end
    end
    createdFrames[#createdFrames + 1] = frame
    return frame
end
_G.SalveEventFrame = { UnregisterEvent = function() end }
C_Timer = {
    NewTimer = function(_, callback)
        refreshTimer = callback
        return { Cancel = function() end, callback = callback }
    end,
}

local added, removed, nextHandle = {}, {}, 0
-- What the client holds right now: handle -> registration.
local live = {}
local function liveCount(spellID)
    local count = 0
    for _, info in pairs(live) do
        if not spellID or info.spellID == spellID then count = count + 1 end
    end
    return count
end
C_UnitAuras = {
    AddAuraSound = function(_, info)
        nextHandle = nextHandle + 1
        added[#added + 1] = {
            unit = info.unitToken,
            spellID = info.spellID,
            soundFileID = info.soundFileID,
            soundFileName = info.soundFileName,
            channel = info.outputChannel,
            throttle = info.throttleSeconds,
        }
        for _, held in pairs(live) do
            if held.unit == info.unitToken and held.spellID == info.spellID then
                error("registered twice: " .. info.spellID .. " on " .. info.unitToken)
            end
        end
        live[nextHandle] = added[#added]
        return nextHandle
    end,
    RemoveAuraSound = function(handle)
        removed[#removed + 1] = handle
        assert(live[handle], "removed a handle the client does not hold")
        live[handle] = nil
    end,
}

-- Long lists carry on over later frames.
local function runTimers()
    while refreshTimer do
        local step = refreshTimer
        refreshTimer = nil
        step()
    end
end
local function finishRefresh()
    refreshTimer = nil
    ns.Sound:RequestRefresh()
    runTimers()
end

assert(loadfile("Features/Pets.lua"))("Salve", ns)
local chunk = assert(loadfile("Features/Sound.lua"))
chunk("Salve", ns)

ns.Sound:RegisterData("Salve", {
    [2993] = {
        name = "Test Instance",
        debuffs = {
            { spellID = 1001, dispelType = "Magic", verified = true },
            { spellID = 1002, dispelType = "Disease", verified = true },
            { spellID = 1003, dispelType = "Poison", verified = false },
            { spellID = 1004, dispelType = "Magic", verified = false },
        },
    },
    ["map:42"] = {
        name = "Duskwood",
        debuffs = {
            { spellID = 2002, dispelType = "Disease", verified = true },
        },
    },
})
ns.Sound:ActivateCurrentInstance()
equal(ns.Sound.activeModule, "Built-in catalogue", "current data is built into Salve")
local curatedRecords = ns.Sound:ActiveCuratedRecords()
equal(#curatedRecords, 1, "only verified current-instance spells can drive the cell overlay")
equal(curatedRecords[1].spellID, 1001, "overlay list excludes schools the character cannot cure")
equal(ns.Sound.registered, 0, "sound disabled registers no alerts")
equal(ns.Sound:PlayMovementWarning(), false,
    "movement warning respects the shared alert-sound toggle")
equal(#createdFrames, 3, "always-on learning creates one listener per party unit")

ns.db.dispelSoundEnabled = true
ns.db.movementSoundEnabled = true
ns.Sound:ActivateCurrentInstance()
equal(ns.Sound:PlayMovementWarning(), true,
    "movement warning plays through the selected alert path")
equal(playedSound[#playedSound].file, 3151600,
    "movement warning uses Blizzard's Entangling Roots end-state sound")
equal(playedSound[#playedSound].channel, "Master",
    "movement warning uses the configured output channel")
equal(ns.Sound:TestMovement(true), true,
    "movement sound test uses the movement-warning alert path")
equal(#ns.Sound:ActiveRecords(), 1, "records filtered by cure type and verification")
equal(ns.Sound.registered, 3, "one spell registered for current party tokens")
equal(added[1].unit, "player", "party includes player")
equal(added[2].unit, "party1", "party includes first member")
equal(added[3].unit, "party2", "party includes second member")
equal(added[1].soundFileName, "Interface\\AddOns\\Salve\\Media\\DispelAlert.ogg",
    "default native sound uses Salve's bundled filename payload")

ns.db.movementSoundEnabled = false
equal(ns.Sound:PlayMovementWarning(), false,
    "snare-removal sound can be disabled independently")
equal(ns.Sound.registered, 3,
    "disabling snare-removal sound keeps dispel registrations active")
ns.db.movementSoundEnabled = true

ns.Sound:UpdateLearnRegistration()
equal(#createdFrames, 3, "learning creates one listener per party unit")
equal(createdFrames[1].unit, "player", "first listener scopes player")
equal(createdFrames[2].unit, "party1", "second listener scopes party member")
equal(createdFrames[3].unit, "party2", "third listener scopes party member")

ns.knownDispels = { { cures = { Disease = true } } }
ns.Sound:OnDispelChanged()
equal(#removed, 3, "old registrations removed on dispel change")
equal(ns.Sound.registered, 3, "new cure school registered")
equal(added[#added].spellID, 1002, "disease record selected")

IsInRaid = function() return true end
GetNumGroupMembers = function() return 5 end
ns.Sound:OnRosterChanged()
equal(ns.Sound.registered, 5, "raid uses one token per member")
equal(#createdFrames, 5, "learning expands to one listener per raid unit")
for index = 1, 5 do
    equal(createdFrames[index].unit, "raid" .. index, "raid learning listener " .. index)
end
for index = #added - 4, #added do
    if added[index].unit == "player" then error("raid registrations duplicated the player alias") end
end

ns.db.dispelSoundEnabled = false
ns.Sound:OnSettingChanged("dispelSoundEnabled")
equal(ns.Sound.registered, 0, "disabling sound clears registrations")
equal(ns.Sound:PlayMovementWarning(), true,
    "disabling dispel sound keeps snare-removal sound active")
ns.Sound:SetLearning(false, true)
equal(ns.db.learnMode, true, "compatibility call cannot disable learning")
equal(ns.Sound.activeModule, "Built-in catalogue",
    "learning keeps built-in data active when sound is disabled")
for index = 1, 5 do
    equal(createdFrames[index].event, "UNIT_AURA",
        "always-on learning listener " .. index)
end

ns.Sound.lastFailure = "old transient failure"
ns.db.dispelSoundEnabled = true
ns.Sound:RequestRefresh()
equal(ns.Sound.lastFailure, nil, "successful refresh clears stale failure")

local addedBeforeEncounter = #added
local removedBeforeEncounter = #removed
ns.Sound:RequestRefresh()
equal(#added, addedBeforeEncounter, "a refresh with nothing new registers nothing")
equal(#removed, removedBeforeEncounter, "a refresh with nothing new removes nothing")
encounterActive = true
ns.db.soundChannel = "SFX"
ns.Sound:RequestRefresh()
equal(#added, addedBeforeEncounter,
    "active encounter defers new aura-sound registrations")
equal(#removed, removedBeforeEncounter,
    "active encounter preserves working aura-sound registrations")
encounterActive = false
ns.Sound:FlushPending()
equal(#removed, removedBeforeEncounter + 5, "queued sound refresh runs once the encounter ends")
equal(added[#added].channel, "SFX", "the deferred refresh applies the new channel")
ns.db.soundChannel = "Master"
ns.Sound:RequestRefresh()
equal(ns.Sound.lastFailure, nil,
    "deferred sound refresh does not report a transient rejection")

-- Dispel volume picks a bundled file, for the native alerts and the test alike.
do
    local before = #added
    refreshTimer = nil
    ns.db.dispelVolume = 40
    ns.Sound:OnSettingChanged("dispelVolume")
    ns.db.dispelVolume = 30
    ns.Sound:OnSettingChanged("dispelVolume")
    equal(#added, before, "dragging the volume waits before re-registering")
    encounterActive = true
    refreshTimer()
    equal(#added, before, "a volume change waits for the encounter to end")
    encounterActive = false
    ns.Sound:FlushPending()
    equal(added[#added].soundFileName, "Interface\\AddOns\\Salve\\Media\\DispelAlert-30.ogg",
        "native alerts use the chosen volume")
    for volume = 10, 100, 10 do
        ns.db.dispelVolume = volume
        ns.Sound:Test(true)
        local name = playedSound[#playedSound].file:match("([^\\]+)$")
        local file = io.open("Media/" .. name, "rb")
        equal(file ~= nil, true, "Media ships " .. name)
        file:close()
    end
    equal(playedSound[#playedSound].file, "Interface\\AddOns\\Salve\\Media\\DispelAlert.ogg",
        "full volume keeps the original sound")
    ns.Sound:PlayMovementWarning()
    equal(playedSound[#playedSound].file, 3151600, "dispel volume leaves the movement sound alone")
    ns.db.dispelVolume = 100
end

-- A roster change only touches the tokens that came or went.
do
    ns.Sound:RequestRefresh()
    local addedBefore, removedBefore = #added, #removed
    GetNumGroupMembers = function() return 6 end
    ns.Sound:OnRosterChanged()
    equal(#added - addedBefore, 1, "a new raid member adds one registration")
    equal(added[#added].unit, "raid6", "for that member only")
    equal(#removed, removedBefore, "and leaves the others alone")
    GetNumGroupMembers = function() return 5 end
    ns.Sound:OnRosterChanged()
    equal(#removed - removedBefore, 1, "someone leaving removes only theirs")
    equal(ns.Sound.registered, 5, "the rest stay registered")
    equal(liveCount(), 5, "the client agrees")
end

-- Repeat delay.
do
    ns.db.dispelRepeatDelay = 2
    ns.Sound:RequestRefresh()
    equal(added[#added].throttle, 2, "the repeat delay reaches the client")
    ns.db.dispelRepeatDelay = 9
    ns.Sound:RequestRefresh()
    equal(added[#added].throttle, 5, "never past the client's 5 second limit")
    ns.db.dispelRepeatDelay = 0
    ns.Sound:RequestRefresh()
    equal(added[#added].throttle, nil, "0 leaves the throttle out")
    equal(liveCount(), 5, "changing it never doubles an alert")
end

-- Quieter in groups.
do
    local function file() return added[#added].soundFileName:match("([^\\]+)$") end
    ns.db.quieterInGroups, ns.db.groupVolume, ns.db.dispelVolume = true, 40, 80
    ns.Sound:OnSettingChanged("quieterInGroups")
    equal(file(), "DispelAlert-40.ogg", "a raid uses the group volume")
    ns.db.dispelVolume = 20
    ns.Sound:RequestRefresh()
    equal(file(), "DispelAlert-20.ogg", "group volume never makes it louder")
    ns.db.dispelVolume = 80
    local wasRaid, wasGroup = IsInRaid, IsInGroup
    IsInRaid, IsInGroup = function() return false end, function() return false end
    ns.Sound:OnRosterChanged()
    equal(file(), "DispelAlert-80.ogg", "leaving the group restores the full volume")
    equal(liveCount(), 1, "solo keeps one registration")
    IsInGroup = function() return true end
    ns.Sound:OnRosterChanged()
    equal(file(), "DispelAlert-40.ogg", "a party counts as a group")
    for _, info in pairs(live) do
        equal(info.soundFileName:match("([^\\]+)$"), "DispelAlert-40.ogg", "for everyone in it")
    end
    ns.Sound:Test(true)
    equal(playedSound[#playedSound].file:match("([^\\]+)$"), "DispelAlert-80.ogg",
        "Test beside Dispel volume plays that volume, even in a group")
    ns.Sound:Test(true, true)
    equal(playedSound[#playedSound].file:match("([^\\]+)$"), "DispelAlert-40.ogg",
        "Test beside Group volume plays the group volume")
    IsInRaid, IsInGroup = wasRaid, wasGroup
    ns.db.quieterInGroups, ns.db.dispelVolume = false, 100
    ns.Sound:OnRosterChanged()
end

ns.Sound:OnSettingChanged("soundChannel")
equal(ns.Sound.activeModule, "Built-in catalogue",
    "channel change keeps the built-in catalogue selected")

-- Outdoor learning is map-scoped and cannot remain enabled after leaving.
ns.db.dispelSoundEnabled = false
currentInstanceName, currentInstanceID = "World", 0
ns.Sound:SetLearning(true, true)
equal(ns.Sound.activeScopeKey, "map:42", "outdoor learning uses map ID")
equal(ns.Sound.activeModule, "Built-in catalogue", "map-scoped catalogue activates outdoors")
local mapRecords = ns.Sound:ActiveCuratedRecords()
equal(#mapRecords, 1, "outdoor catalogue selects only the active map")
equal(mapRecords[1].spellID, 2002, "outdoor catalogue selects the map spell ID")
equal(ns.db.learnMode, true, "learning active in original outdoor map")
local auraReads = 0
C_UnitAuras.GetAuraDataByIndex = function(_, index)
    auraReads = auraReads + 1
    if index == 1 then
        return { spellId = 2001, name = "Spider Venom", dispelName = "Disease" }
    end
end
InCombatLockdown = function() return true end
UnitAffectingCombat = function() return true end
ns.Sound:Learn("raid1")
equal(auraReads, 0, "learning never reads secret combat auras")
equal(ns.Sound.pendingLearnUnits.raid1, "map:42", "combat learning defers the unit in its current scope")

InCombatLockdown = function() return false end
UnitAffectingCombat = function() return false end
ns.Sound:FlushPendingLearning()
equal(auraReads, 2, "deferred unit is scanned after combat")
equal(next(ns.Sound.pendingLearnUnits), nil, "deferred learning queue drains")
ns.Sound:Learn("raid1")
equal(ns.learned.auras["map:42"].spells[2001].name, "Spider Venom",
    "outdoor discovery stored in map bucket")

C_UnitAuras.GetAuraDataByIndex = function()
    error("secret aura")
end
ns.Sound:Learn("raid1")
equal(ns.Sound.pendingLearnUnits.raid1, "map:42", "unexpected secret lookup is contained")
ns.Sound:SetLearning(false, true)
equal(ns.Sound.pendingLearnUnits.raid1, "map:42",
    "compatibility call cannot discard deferred learning")

currentMapID, currentMapName = 43, "Westfall"
ns.Sound:ActivateCurrentInstance()
equal(ns.db.learnMode, true, "learning keeps running across a scope change")
equal(ns.Sound.learningScopeKey, ns.Sound.activeScopeKey, "learning re-scoped to the new zone")
C_UnitAuras.GetAuraDataByIndex = function() error("old scoped scan should be discarded") end
ns.Sound:FlushPendingLearning()
equal(next(ns.Sound.pendingLearnUnits), nil, "deferred scan from another zone does not carry over")
-- The listener STAYS registered across a scope change. Dropping it was the
-- mechanism behind the old self-disabling behaviour; learning now follows you
-- from zone to zone, which is the point for movement-impairing effects.
for index = 1, 5 do
    equal(createdFrames[index].event, "UNIT_AURA",
        "scope change keeps listener " .. index .. " registered")
end

-- Learned sounds default on for existing saves, even without built-in data.
ns.learned.auras["map:43"] = { spells = {
    [900001] = { spellID = 900001, dispelType = "Disease" },
    [900002] = { spellID = 900002, dispelType = "Curse" },
} }
ns.db.dispelSoundEnabled = true
ns.Sound:RequestRefresh()
equal(#ns.Sound:ActiveSoundRecords(), 1, "learned alerts default on and require a known cure")
equal(ns.Sound.registered, 5, "learned-only record registers for current units")
equal(added[#added].spellID, 900001, "learned spell ID is passed to the native API")
equal(#ns.Sound:ActiveCuratedRecords(), 0, "learned spells do not enter the curated cell overlay")
ns.db.learnedDispelSounds = false
ns.Sound:OnSettingChanged("learnedDispelSounds")
equal(#ns.Sound:ActiveRecords(), 1, "opting out keeps learned observations")
equal(ns.Sound.registered, 0, "opting out removes learned registrations")
ns.db.learnedDispelSounds = true
ns.Sound:OnSettingChanged("learnedDispelSounds")
equal(ns.Sound.registered, 5, "re-enabling learned alerts restores registrations")

currentMapID = 42
ns.Sound:ActivateCurrentInstance()
equal(ns.Sound.registered, 10, "current map's learned spell joins the built-in alert")
ns.learned.auras["map:42"].spells[2002] = { spellID = 2002, dispelType = "Disease" }
ns.Sound:RequestRefresh()
equal(ns.Sound.registered, 10, "a duplicate learned observation never double-registers a built-in alert")
ns.db.learnedDispelSounds = false
ns.Sound:OnSettingChanged("learnedDispelSounds")
equal(ns.Sound.registered, 5, "opting out preserves the built-in alert")
ns.db.learnedDispelSounds = true
C_UnitAuras.GetAuraDataByIndex = function(_, index)
    if index == 1 then return { spellId = 900003, name = "New aura", dispelName = "Disease" } end
end
ns.Sound:Learn("raid1")
equal(ns.Sound.registered, 5, "learning does not immediately play the sound")
assert(refreshTimer, "new matching observation schedules native registration")
refreshTimer()
equal(ns.Sound.registered, 15, "safe refresh includes the new observation on future applications")
ns.Sound:ClearLearned()
equal(ns.Sound.registered, 5, "clearing learned data leaves the curated sound registered")

currentMapID = nil
ns.learned.auras["world:0"] = { spells = { { spellID = 900004, dispelType = "Disease" } } }
ns.Sound:ActivateCurrentInstance()
equal(ns.Sound.registered, 0, "unscoped observations do not alert throughout the outdoor world")
currentInstanceName, currentInstanceID, currentInstanceType = "Curated outdoor area", 2993, "none"
ns.Sound:ActivateCurrentInstance()
equal(ns.Sound.activeScopeKey, "instance:2993", "curated engine-map scope remains available outdoors")
equal(ns.Sound.registered, 5, "outdoor curated engine-map ID still alerts")

currentInstanceName, currentInstanceID, currentInstanceType = "Kalimdor", 1, "none"
currentMapID = 46
ns.learned.auras["instance:1"] = { spells = { { spellID = 900005, dispelType = "Disease" } } }
ns.Sound:ActivateCurrentInstance()
equal(ns.Sound.activeScopeKey, "map:46", "outdoors use the UI map rather than the continent ID")
equal(ns.Sound.registered, 0, "old continent-wide observations do not register")
equal(ns.Sound:ActivateCurrentInstance(true), false, "minor zone changes do not rebuild the same scope")
InCombatLockdown = function() return true end
ns.Sound:Learn("raid1")
currentMapID = 47
ns.Sound:ActivateCurrentInstance(true)
ns.Sound:Learn("raid2")
InCombatLockdown = function() return false end
local beforePendingReads = 0
C_UnitAuras.GetAuraDataByIndex = function(unit)
    equal(unit, "raid2", "only the observation queued after changing maps is read")
    beforePendingReads = beforePendingReads + 1
end
ns.Sound:FlushPendingLearning()
equal(ns.Sound.pendingLearnUnits.raid1, "map:46", "deferred reads wait for the deferred scope change")
equal(ns.Sound:FlushPending(), true, "deferred scope change requests zone state refresh")
ns.Sound:FlushPendingLearning()
equal(ns.Sound.activeScopeKey, "map:47", "minor zone changes can select a different map")
equal(next(ns.Sound.pendingLearnUnits), nil, "old map reads are dropped after the new map activates")
equal(beforePendingReads, 1, "new-scope observation is read after applying the new map")
currentInstanceName, currentInstanceID, currentInstanceType = "World", 0, nil

Salve = ns
ns.isCamelot = true
assert(loadfile("Catalog/Curated.lua"))()
ns.db.learnedDispelSounds = false
ns.Sound.activeScopeKey = "map:1431"
ns.knownDispels = { { cures = { Curse = true } } }
local shipped = { Curse = 0, all = 0 }
for _, record in ipairs(ns.Sound.sources.Salve["global:0"].debuffs) do
    shipped.all = shipped.all + 1
    shipped[record.dispelType] = (shipped[record.dispelType] or 0) + 1
end
equal(shipped.all > 1000, true, "Forever ships the wide sound list")
equal(#ns.Sound:ActiveSoundRecords(), shipped.Curse,
    "Forever gets one sound per matching curse ID with learned alerts off")
equal(#ns.Sound:ActiveCuratedRecords(), 1, "only the scoped curse is available to the cell overlay")
-- Clear out what loading the catalogue registered, then start from nothing.
ns.db.dispelSoundEnabled = false
finishRefresh()
equal(liveCount(), 0, "switching off removes every frame's worth")
ns.db.dispelSoundEnabled = true
local beforeDuskwood = #added
refreshTimer = nil
ns.Sound:RequestRefresh()
equal(#added - beforeDuskwood <= 400, true, "a long list is spread over several frames")
equal(ns.Sound:KnownCurated("global:0", added[beforeDuskwood + 1].spellID), true, "reviewed IDs go first")
assert(refreshTimer, "the rest is scheduled")
encounterActive = true
local partial = #added
refreshTimer()
equal(#added, partial, "a fight starting part-way stops the work")
equal(liveCount(), ns.Sound.registered, "what is registered stays registered")
encounterActive = false
refreshTimer = nil
ns.Sound:FlushPending()
runTimers()
equal(ns.Sound.registered, shipped.Curse * 5, "built-in Forever curses register once per current raid unit")
equal(ns.Sound.registered, ns.Sound.expected, "nothing is left over")
equal(#added - beforeDuskwood, shipped.Curse * 5, "resuming repeats nothing")
local curseOfBlood = 0
for i = beforeDuskwood + 1, #added do
    if added[i].spellID == 8282 then curseOfBlood = curseOfBlood + 1 end
end
equal(curseOfBlood, 5, "the global and scoped Curse of Blood entries never double-register")
ns.Sound.activeScopeKey = "map:1437"
equal(#ns.Sound:ActiveCuratedRecords(), 5, "Wetlands keeps the local Eye variants and Curse of Weakness")
ns.Sound.activeScopeKey = "map:1432"
equal(#ns.Sound:ActiveCuratedRecords(), 0, "no disease cure means no Tetanus alert")
ns.Sound.activeScopeKey = "instance:999999"
local globalCurses = ns.Sound:ActiveSoundRecords()
equal(#globalCurses, shipped.Curse, "global curses are available in an unrelated instance")
local stalvan = 0
for _, record in ipairs(globalCurses) do if record.spellID == 3105 then stalvan = stalvan + 1 end end
equal(stalvan, 1, "Curse of Stalvan does not require a known map")
equal(#ns.Sound:ActiveCuratedRecords(), 0, "global IDs do not enter the overlay catalogue")
C_UnitAuras.GetAuraDataByIndex = function(_, index)
    if index == 1 then return { spellId = 3105, name = "Curse of Stalvan", dispelName = "Curse" } end
end
ns.Sound:Learn("raid1")
equal(ns.learned.auras["instance:999999"], nil, "global built-in IDs are not learned again in another scope")
local unconfirmed
for _, record in ipairs(globalCurses) do
    if record.gameData then unconfirmed = record.spellID break end
end
C_UnitAuras.GetAuraDataByIndex = function(_, index)
    if index == 1 then return { spellId = unconfirmed, name = "Seen at last", dispelName = "Curse" } end
end
ns.Sound:Learn("raid1")
equal(ns.learned.auras["instance:999999"].spells[unconfirmed].name, "Seen at last",
    "meeting a game-data ID in play is still recorded")
ns.learned.auras["instance:999999"] = nil
ns.knownDispels = { { cures = { Curse = true, Poison = true, Disease = true, Magic = true } } }
equal(#ns.Sound:ActiveSoundRecords(), shipped.all, "all observed IDs are available with all cure schools")
ns.Sound.activeScopeKey = "world:0"
equal(#ns.Sound:ActiveSoundRecords(), shipped.all, "Forever-wide IDs do not need a resolved current map")
ns.isCamelot = false
assert(loadfile("Catalog/Curated.lua"))()
equal(ns.Sound.sources.Salve["map:1431"], nil, "Forever outdoor scopes are unavailable on Retail")
equal(#ns.Sound:ActiveSoundRecords(), 0, "Forever-wide sounds are unavailable on Retail")
ns.db.learnedDispelSounds = true
ns.knownDispels = { { cures = { Magic = true, Disease = true, Curse = true, Poison = true } } }
local bundledRecords = 0
for scopeKey in pairs(ns.Sound.sources.Salve) do
    ns.Sound.activeScopeKey = scopeKey
    local records = ns.Sound:ActiveCuratedRecords()
    bundledRecords = bundledRecords + #records
    equal(#ns.Sound:ActiveSoundRecords(), #records, "the bundled catalogue remains a sound candidate")
    ns.Sound:RequestRefresh()
    finishRefresh()
    equal(ns.Sound.registered, #records * 5, "native sounds registered for all five raid units")
end
equal(bundledRecords > 0, true, "actual bundled dispel sounds are not silently disabled")

-- Current-catalogue additions must reach native registration only in their
-- own instance and for a matching cure school, including the two new delves.
local additions = {
    { scope = "instance:2521", spellID = 373693, school = "Magic" },
    { scope = "instance:3004", spellID = 1306906, school = "Poison" },
    { scope = "instance:3004", spellID = 1286922, school = "Magic" },
    { scope = "instance:3004", spellID = 1287434, school = "Magic" },
    { scope = "instance:3004", spellID = 1287083, school = "Poison" },
    { scope = "instance:3004", spellID = 1305833, school = "Magic" },
    { scope = "instance:2805", spellID = 1253834, school = "Curse" },
    { scope = "instance:2805", spellID = 1215803, school = "Curse" },
    { scope = "instance:2526", spellID = 374350, school = "Magic" },
    { scope = "instance:2966", spellID = 1256358, school = "Magic" },
    { scope = "instance:2966", spellID = 1256526, school = "Curse" },
    { scope = "instance:3079", spellID = 1293824, school = "Magic" },
}
for _, addition in ipairs(additions) do
    ns.Sound.activeScopeKey = addition.scope
    ns.knownDispels = { { cures = { [addition.school] = true } } }
    local firstAdded = #added + 1
    ns.Sound:RequestRefresh()
    local registrations = 0
    for index = firstAdded, #added do
        if added[index].spellID == addition.spellID then
            registrations = registrations + 1
        end
    end
    equal(registrations, 5, "added aura registered on all five raid units: " .. addition.spellID)

    -- None of these additions is a Disease effect.
    ns.knownDispels = { { cures = { Disease = true } } }
    local firstExcluded = #added + 1
    ns.Sound:RequestRefresh()
    local excludedRegistrations = 0
    for index = firstExcluded, #added do
        if added[index].spellID == addition.spellID then
            excludedRegistrations = excludedRegistrations + 1
        end
    end
    equal(excludedRegistrations, 0,
        "added aura has no native registration without matching cure: " .. addition.spellID)
    ns.knownDispels = { { cures = { [addition.school] = true } } }
    ns.Sound.activeScopeKey = "instance:999999"
    ns.Sound:RequestRefresh()
    equal(ns.Sound.registered, 0, "added aura does not leak into another instance")
end
ns.knownDispels = {}
ns.Sound:OnDispelChanged()
equal(ns.Sound.registered, 0, "no known cure means no automatic dispel sound")


ns.db.learningScopeMessages = false
ns.db.learningDiscoveryMessages = true
messages = {}
currentMapID, currentMapName = 44, "Silent zone"
ns.Sound:ActivateCurrentInstance()
equal(#messages, 0, "muted scope changes do not print")
equal(ns.Sound.learningScopeKey, "map:44", "muted scope changes still update learning")
ns.db.learningScopeMessages = true
ns.db.learningDiscoveryMessages = false
currentMapID, currentMapName = 45, "Next zone"
ns.Sound:ActivateCurrentInstance()
equal(#messages, 1, "scope messages can be enabled independently")
ns.knownDispels = { { cures = { Disease = true } } }
local nextID = 765432
C_UnitAuras.GetAuraDataByIndex = function(_, index)
    if index == 1 then return { spellId = nextID, name = "Quiet aura", dispelName = "Disease" } end
end
local count = #messages
ns.Sound:Learn("raid1")
equal(#messages, count, "muted aura discovery does not print")
equal(ns.learned.auras["map:45"].spells[nextID].name, "Quiet aura", "muted aura is still recorded")
ns.db.learningDiscoveryMessages = true
nextID = nextID + 1
ns.Sound:Learn("raid1")
equal(#messages, count + 1, "re-enabled aura discovery prints")
messages = {}
ns.db.learningDiscoveryMessages = false
ns.Sound:DumpLearned()
equal(#messages > 0, true, "muting automatic notices leaves manual catalogue output available")

ns.db.movementSoundEnabled = true
ns.db.movementAlertsEnabled = false
local soundCount = #playedSound
equal(ns.Sound:PlayMovementWarning(), false, "master switch suppresses movement sound independently of its sound toggle")
equal(#playedSound, soundCount, "disabled movement warning never calls playback")
ns.Sound.activeScopeKey = "instance:2521"
ns.knownDispels = { { cures = { Magic = true } } }
ns.Sound:RequestRefresh()
equal(ns.Sound.registered > 0, true, "movement master switch leaves ordinary dispel registration active")

local pets = { pet = true, partypet4 = true }
local grouped, raid = false, false
UnitExists = function(unit) return pets[unit] end
IsInGroup = function() return grouped end
IsInRaid = function() return raid end
GetNumSubgroupMembers = function() return 4 end
ns.db.showOwnPet, ns.db.showPartyPets = true, true
local function roster()
    ns.Sound:RequestRefresh()
    local units, seen = {}, {}
    for _, info in pairs(live) do seen[info.unit] = true end
    for _, unit in ipairs({
        "player", "raid1", "raid2", "raid3", "raid4", "raid5",
        "party1", "party2", "party3", "party4", "pet", "partypet4",
    }) do
        if seen[unit] then units[#units + 1] = unit; seen[unit] = nil end
    end
    equal(next(seen), nil, "no unexpected units")
    return table.concat(units, ",")
end
equal(roster(), "player,pet", "solo includes only own pet")
grouped = true
equal(roster(), "player,party1,party2,party3,party4,pet,partypet4", "party includes existing pets")
local secretType = {}
UnitCreatureType = function(unit) return "토템", unit == "pet" and 11 or secretType end
local previousIsSecret = issecretvalue
issecretvalue = function(value) return value == secretType or (previousIsSecret and previousIsSecret(value)) end
equal(roster(), "player,party1,party2,party3,party4,partypet4", "totems get no sounds and secret types keep pet coverage")
UnitCreatureType = function(unit) return "토템", unit == "partypet4" and 11 or 1 end
equal(roster(), "player,party1,party2,party3,party4,pet", "party totems get no sounds")
UnitCreatureType, issecretvalue = nil, previousIsSecret
ns.Sound:UpdateLearnRegistration()
equal(ns.Sound.learnUnits.pet, nil, "own pet aura sounds do not enroll pet in learning")
equal(ns.Sound.learnUnits.partypet4, nil, "party pet aura sounds do not enroll pet in learning")
canDispel = false
equal(roster(), "player,party1,party2,party3,party4", "no pet sounds without a group dispel")
canDispel = true
ns.db.showOwnPet = false
equal(roster(), "player,party1,party2,party3,party4,partypet4", "own pet toggle is independent")
ns.db.showPartyPets, ns.db.showOwnPet = false, true
equal(roster(), "player,party1,party2,party3,party4,pet", "party pet toggle is independent")
ns.db.showPartyPets = true
pets.pet = nil
equal(roster(), "player,party1,party2,party3,party4,partypet4", "dismissed pet drops out")
raid = true
pets.pet = true
equal(roster(), "raid1,raid2,raid3,raid4,raid5", "raid ignores all pet settings")

print("sound tests passed")
