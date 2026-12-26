local addonName, ns = ...

-- ============================================================
-- Aura sounds
-- ============================================================
-- C_UnitAuras.AddAuraSound is the only native route that works for private
-- auras. It accepts a unit token and one spell ID -- never an aura filter -- so
-- Salve selects typed catalogue and learned spell IDs for the current instance
-- or outdoor map, plus selected Forever-wide sounds. See data/modules.json.

ns.Sound = {}
local Sound = ns.Sound

-- Use an addon-relative filename for both PlaySoundFile and native aura sounds.
-- Blizzard's old virtual Sound\\Interface path is rejected by the Midnight
-- client, while numeric FileDataIDs were accepted without producing native
-- aura audio. This original Salve tone ships with the addon under its GPL.
local DEFAULT_SOUND = "Interface\\AddOns\\Salve\\Media\\DispelAlert.ogg"
-- WoW has no volume argument for addon or native aura sounds, so each 10% step
-- is its own file. 100% is the original, which already peaks at full scale.
local VOLUME_SOUND = "Interface\\AddOns\\Salve\\Media\\DispelAlert-%d.ogg"

local function quieterNow()
    return ns.db and ns.db.quieterInGroups == true
        and ((IsInRaid and IsInRaid()) or (IsInGroup and IsInGroup())) or false
end

-- quieter: use the group volume, which never makes an alert louder.
local function dispelSoundFile(quieter)
    local db = ns.db
    if db and db.soundFile then return db.soundFile end
    local volume = db and tonumber(db.dispelVolume) or 100
    if quieter then volume = math.min(volume, tonumber(db and db.groupVolume) or 50) end
    volume = math.floor(volume / 10 + 0.5) * 10
    if volume >= 100 then return DEFAULT_SOUND end
    return VOLUME_SOUND:format(math.max(10, volume))
end
-- A movement impairment needs to be unmistakable from the ordinary dispel
-- alert. This is Blizzard's Entangling Roots end-state sound, available as a
-- Retail FileDataID and intentionally not affected by the dispel-tone setting.
local MOVEMENT_WARNING_SOUND = 3151600

local VALID_DISPEL = {}
for _, dispelType in ipairs(ns.DISPEL_TYPES) do VALID_DISPEL[dispelType] = true end

Sound.sources = {}
-- unit token -> spell ID -> handle, and the settings each was made with. Two
-- flat tables: a raid can hold tens of thousands of these.
Sound.handles = {}
Sound.signatures = {}
Sound.registered = 0
Sound.expected = 0
Sound.activeInstanceID = 0
Sound.activeInstanceName = "World"
Sound.activeScopeKey = "world:0"
Sound.activeScopeName = "Outdoor world"
Sound.activeModule = nil
Sound.lastFailure = nil
Sound.learnFrames = {}
Sound.learningScopeKey = nil
Sound.pendingLearnUnits = {}

local refreshPending = false
local activationPending = false
local applyTimer
local batch, batchTimer

-- Forever's list is about a thousand IDs, which a full raid multiplies by 40.
-- Work beyond this many calls carries on over the next frames.
local CALLS_PER_FRAME = 400

local function registrationUnsafe()
    if ns.StructuralChangesUnsafe then return ns.StructuralChangesUnsafe() end
    return InCombatLockdown and InCombatLockdown() or false
end

local function plain(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return value
end
Sound.Plain = plain

local function currentInstance()
    if not GetInstanceInfo then return "World", 0 end
    local name, instanceType, _, _, _, _, _, instanceID = GetInstanceInfo()
    instanceID = tonumber(instanceID) or 0
    -- Outdoors, use the UI map unless the catalogue explicitly covers this
    -- engine map ID, as it can for outdoor Retail content.
    local catalogue = Sound.sources.Salve
    if instanceType == "none" and not (catalogue and catalogue["instance:" .. instanceID]) then
        instanceID = 0
    end
    return name or "World", instanceID
end

local function currentScope(instanceName, instanceID)
    if instanceID > 0 then
        return "instance:" .. instanceID, instanceName, "instance", instanceID
    end

    local mapID = C_Map and C_Map.GetBestMapForUnit
        and tonumber(plain(C_Map.GetBestMapForUnit("player")))
    local mapInfo = mapID and C_Map.GetMapInfo and C_Map.GetMapInfo(mapID)
    if mapID then
        return "map:" .. mapID,
            (mapInfo and mapInfo.name) or ("Outdoor map " .. mapID),
            "map", mapID
    end
    return "world:0", "Unscoped outdoor world", "world", 0
end

-- Only real group tokens are registered. In a raid the player already owns one
-- of raid1..N, so adding the "player" alias as well would risk a double sound.
function Sound:CurrentUnitTokens()
    local units = {}
    if IsInRaid and IsInRaid() then
        local n = GetNumGroupMembers and GetNumGroupMembers() or 0
        for i = 1, n do units[#units + 1] = "raid" .. i end
    elseif IsInGroup and IsInGroup() then
        units[1] = "player"
        local n = GetNumSubgroupMembers and GetNumSubgroupMembers() or 0
        for i = 1, n do units[#units + 1] = "party" .. i end
    else
        units[1] = "player"
    end
    return units
end

function Sound:CurrentCures()
    local cures = {}
    for _, spell in ipairs(ns.knownDispels or {}) do
        for dispelType in pairs(spell.cures or {}) do cures[dispelType] = true end
    end
    return cures
end

-- Public API called by Catalog/Curated.lua at file scope.
function Sound:RegisterData(source, scopes)
    if type(source) ~= "string" or type(scopes) ~= "table" then return false end

    local normalized = {}
    for key, scope in pairs(scopes) do
        local scopeType, scopeID
        if type(key) == "string" then
            scopeType, scopeID = key:match("^(%a+):(%d+)$")
            if scopeType ~= "instance" and scopeType ~= "map"
                and not (ns.isCamelot and key == "global:0") then scopeType = nil end
        end
        -- Compatibility for pre-map generated catalogues and focused tests.
        if not scopeType and tonumber(key) then scopeType, scopeID = "instance", tonumber(key) end
        scopeID = tonumber(scopeID)
        if scopeType and scopeID and type(scope) == "table" then
            local entry = {
                name = scope.name, season = scope.season, coverage = scope.coverage,
                debuffs = {}, ids = {},
            }
            local seen = entry.ids
            for _, record in ipairs(scope.debuffs or {}) do
                local spellID = type(record) == "table" and tonumber(record.spellID)
                local dispelType = type(record) == "table" and record.dispelType
                if spellID and VALID_DISPEL[dispelType] and record.verified == true
                    and not seen[spellID] then
                    seen[spellID] = true
                    entry.debuffs[#entry.debuffs + 1] = record
                end
            end
            -- IDs taken from the client's spell data rather than seen in play.
            -- Sounds only: the global scope never reaches the cell overlay.
            if scopeType == "global" and type(scope.gameData) == "table" then
                for _, dispelType in ipairs(ns.DISPEL_TYPES) do
                    for _, spellID in ipairs(scope.gameData[dispelType] or {}) do
                        if not seen[spellID] then
                            -- Not `true`: these are unconfirmed, so meeting
                            -- one in play is still worth learning.
                            seen[spellID] = "gameData"
                            entry.debuffs[#entry.debuffs + 1] = {
                                spellID = spellID, dispelType = dispelType,
                                verified = true, gameData = true,
                            }
                        end
                    end
                end
            end
            normalized[scopeType .. ":" .. scopeID] = entry
        end
    end

    self.sources[source] = normalized
    self:PruneLearned(self.activeScopeKey)
    if self.activeScopeKey then self:RequestRefresh() end
    return true
end

function Sound:KnownCurated(scopeKey, spellID)
    if type(scopeKey) == "number" then scopeKey = "instance:" .. scopeKey end
    local scope = self.sources.Salve and self.sources.Salve[scopeKey]
    return scope ~= nil and scope.ids[spellID] == true
end

function Sound:PruneLearned(scopeKey)
    if type(scopeKey) ~= "string" then return end
    local bucket = ns.learned and ns.learned.auras
        and ns.learned.auras[scopeKey]
    if not bucket or type(bucket.spells) ~= "table" then return end
    for spellID in pairs(bucket.spells) do
        if self:KnownCurated(scopeKey, spellID) then bucket.spells[spellID] = nil end
    end
end

-- ── Active-instance selection and registration ────────────────────────────

function Sound:NeedsData()
    return ns.db ~= nil
end

local function dispelSoundEnabled()
    if not ns.db then return false end
    if ns.db.dispelSoundEnabled ~= nil then return ns.db.dispelSoundEnabled end
    return ns.db.soundEnabled == true
end

local function movementSoundEnabled()
    if not ns.db then return false end
    if ns.db.movementSoundEnabled ~= nil then return ns.db.movementSoundEnabled end
    return ns.db.soundEnabled == true
end

function Sound:ActivateCurrentInstance(onlyIfChanged)
    if onlyIfChanged then
        local name, id = currentInstance()
        if currentScope(name, id) == self.activeScopeKey then return false end
    end
    if registrationUnsafe() then
        activationPending = true
        return
    end
    activationPending = false

    local instanceName, instanceID = currentInstance()
    local scopeKey, scopeName, scopeType, scopeID = currentScope(instanceName, instanceID)
    self.activeInstanceName, self.activeInstanceID = instanceName, instanceID
    self.activeScopeKey, self.activeScopeName, self.activeScopeType, self.activeScopeID =
        scopeKey, scopeName, scopeType, scopeID

    -- ☠ Changing zone RE-SCOPES learning; it never switches it off. Doing so
    --   defeated the whole point for movement data, which only
    --   accumulates by running dungeons.
    if self.learningScopeKey ~= self.activeScopeKey then
        local oldScope = self.learningScopeKey
        self.learningScopeKey = self.activeScopeKey
        if oldScope and self.activeScopeName and ns.db.learningScopeMessages ~= false then
            ns.Print("learning now scoped to " .. self.activeScopeName)
        end
    end
    self.activeModule = self.sources.Salve and self.sources.Salve[self.activeScopeKey]
        and "Built-in catalogue" or nil
    self.lastFailure = nil

    self:PruneLearned(self.activeScopeKey)
    self:Refresh()
    self:UpdateLearnRegistration()
    return true
end

-- The cell overlay is deliberately stricter than sounds and learning: it may
-- only make a clickable promise for a reviewed catalogue entry in the current
-- instance.  A learned record is useful evidence for a later review, but it
-- is not evidence that the selected spell can remove the aura.
function Sound:ActiveCuratedRecords(includeGlobalSounds)
    local cures = self:CurrentCures()
    local seen, records = {}, {}

    local function add(record)
        if type(record) ~= "table" then return end
        local spellID = tonumber(record.spellID)
        if spellID and record.verified == true and cures[record.dispelType] and not seen[spellID] then
            seen[spellID] = true
            records[#records + 1] = record
        end
    end

    local scopes = self.sources.Salve
    local scope = scopes and scopes[self.activeScopeKey]
    if scope then
        for _, record in ipairs(scope.debuffs) do add(record) end
    end
    local global = includeGlobalSounds and scopes and scopes["global:0"]
    if global then
        for _, record in ipairs(global.debuffs) do add(record) end
    end

    table.sort(records, function(a, b) return a.spellID < b.spellID end)
    return records
end

local function learnedSoundsEnabled()
    return ns.db and ns.db.learnedDispelSounds ~= false
end

function Sound:ActiveSoundRecords()
    -- Observations without a map or instance cannot be scoped to a location.
    if learnedSoundsEnabled() and self.activeScopeKey ~= "world:0" then
        return self:ActiveRecords(true)
    end
    return self:ActiveCuratedRecords(true)
end

-- A tiny subset of curated dispels may be server-scripted, so Blizzard gives
-- them no normal dispel icon even though a player's Cleanse can remove them.
-- These records can request a self-only combat-text instruction. This returns
-- only effects this character has a matching cure for in the active scope.
function Sound:ActiveSelfDispelAlerts()
    local cures, alerts = self:CurrentCures(), {}
    local scopes = self.sources.Salve
    local scope = scopes and scopes[self.activeScopeKey]
    if not scope then return alerts end
    for _, record in ipairs(scope.debuffs) do
        if record.selfAlert == true and cures[record.dispelType] then
            alerts[record.spellID] = record
        end
    end
    return alerts
end

function Sound:ActiveRecords(includeGlobalSounds)
    local records = self:ActiveCuratedRecords(includeGlobalSounds)
    local seen = {}
    for _, record in ipairs(records) do seen[record.spellID] = true end

    local cures = self:CurrentCures()
    local function add(record)
        if type(record) ~= "table" then return end
        local spellID = tonumber(record.spellID)
        if spellID and spellID > 0 and spellID % 1 == 0 and cures[record.dispelType]
            and not seen[spellID] and not self:KnownCurated(self.activeScopeKey, spellID) then
            seen[spellID] = true
            records[#records + 1] = type(record.spellID) == "number" and record
                or { spellID = spellID, dispelType = record.dispelType, name = record.name }
        end
    end

    local bucket = ns.learned and ns.learned.auras and ns.learned.auras[self.activeScopeKey]
    if type(bucket) == "table" and type(bucket.spells) == "table" then
        for _, record in pairs(bucket.spells) do add(record) end
    end

    table.sort(records, function(a, b) return a.spellID < b.spellID end)
    return records
end

local function soundArg()
    local file = dispelSoundFile(quieterNow())
    if type(file) == "number" then return "soundFileID", file end
    return "soundFileName", file
end

-- ── Registration ───────────────────────────────────────────────────────────
--
-- A registration follows its unit token, whoever holds it, so a roster change
-- only adds or removes tokens. Rebuilding everything would repeat tens of
-- thousands of calls each time someone joins a raid.

local function removeHandle(work, unit, spellID)
    local held = Sound.handles[unit]
    local handle = held and held[spellID]
    if not handle then return true end
    if not pcall(work.remove, handle) then
        work.unremoved = work.unremoved + 1
        Sound.lastFailure = tostring(work.unremoved)
            .. " aura-sound registrations could not be removed"
        return false
    end
    held[spellID] = nil
    Sound.signatures[unit][spellID] = nil
    if not next(held) then Sound.handles[unit], Sound.signatures[unit] = nil, nil end
    Sound.registered = Sound.registered - 1
    return true
end

local function addHandle(work, unit, spellID)
    local held = Sound.handles[unit]
    local entry = held and held[spellID]
    if entry and Sound.signatures[unit][spellID] == work.signature then return false end
    -- Swap the old settings out first, so one debuff never sounds twice.
    if entry and not removeHandle(work, unit, spellID) then return true end

    local info = {
        unitToken = unit,
        spellID = spellID,
        outputChannel = work.channel,
        throttleSeconds = work.throttle,
    }
    info[work.argKey] = work.argVal
    local ok, handle
    if work.trigger then
        ok, handle = pcall(work.add, work.trigger, info)
    else
        ok, handle = pcall(work.add, info)
    end
    if ok and handle then
        held = Sound.handles[unit]
        if not held then
            held = {}
            Sound.handles[unit], Sound.signatures[unit] = held, {}
        end
        held[spellID] = handle
        Sound.signatures[unit][spellID] = work.signature
        Sound.registered = Sound.registered + 1
    elseif not Sound.lastFailure then
        Sound.lastFailure = "registration rejected for spell "
            .. tostring(spellID) .. " on " .. unit
    end
    return true
end

local function stopBatch()
    if batchTimer then batchTimer:Cancel() end
    batch, batchTimer = nil, nil
end

-- One frame's worth: removals first, then additions, the reviewed and learned
-- IDs ahead of the long Forever list.
local function runBatch()
    batchTimer = nil
    local work = batch
    if not work then return end
    if registrationUnsafe() then
        -- Combat started part-way. What is registered keeps working, and the
        -- next safe refresh picks up the difference.
        stopBatch()
        refreshPending = true
        return
    end

    local calls = 0
    while work.removeIndex <= #work.removals do
        if calls >= CALLS_PER_FRAME then break end
        local item = work.removals[work.removeIndex]
        work.removeIndex = work.removeIndex + 1
        removeHandle(work, item[1], item[2])
        calls = calls + 1
    end
    while work.removeIndex > #work.removals and work.recordIndex <= #work.records do
        if calls >= CALLS_PER_FRAME then break end
        if addHandle(work, work.units[work.unitIndex], work.records[work.recordIndex].spellID) then
            calls = calls + 1
        end
        work.unitIndex = work.unitIndex + 1
        if work.unitIndex > #work.units then
            work.unitIndex, work.recordIndex = 1, work.recordIndex + 1
        end
    end

    if work.removeIndex > #work.removals and work.recordIndex > #work.records then
        stopBatch()
    else
        batchTimer = C_Timer.NewTimer(0, runBatch)
    end
end

function Sound:Refresh()
    -- The built-in catalogue registers itself while the addon is still loading.
    if not ns.db then return end
    if registrationUnsafe() then
        refreshPending = true
        return
    end
    refreshPending = false
    stopBatch()
    -- Each refresh is a fresh attempt. Do not keep showing an error from an
    -- earlier transient failure after registrations recover.
    self.lastFailure = nil
    self.expected = 0

    local api = C_UnitAuras or {}
    local work = {
        add = api.AddAuraSound or api.AddAuraAppliedSound,
        remove = api.RemoveAuraSound or api.RemoveAuraAppliedSound,
        units = {}, records = {}, removals = {},
        removeIndex = 1, recordIndex = 1, unitIndex = 1, unremoved = 0,
    }

    if dispelSoundEnabled() then
        if not work.add then
            self.lastFailure = "the client has no supported aura-sound API"
        elseif api.AddAuraSound then
            work.trigger = Enum and Enum.UnitAuraSoundTrigger and Enum.UnitAuraSoundTrigger.Added
            if work.trigger == nil then
                self.lastFailure = "UnitAuraSoundTrigger.Added is unavailable"
            end
            -- Only the current API takes a throttle, from 0 to 5 seconds.
            local delay = tonumber(ns.db.dispelRepeatDelay) or 0
            if delay > 0 then work.throttle = math.min(5, delay) end
        end
        if not self.lastFailure then
            -- Native aura sounds are registered by spell ID only. Unlike the
            -- cell overlay, that API accepts no RAID_PLAYER_DISPELLABLE
            -- predicate. Use the scope/cure-matched list of known IDs.
            local gameData = {}
            for _, record in ipairs(self:ActiveSoundRecords()) do
                local list = record.gameData and gameData or work.records
                list[#list + 1] = record
            end
            for _, record in ipairs(gameData) do work.records[#work.records + 1] = record end
            work.units = self:CurrentUnitTokens()
            ns.AppendMonitoredPets(work.units)
        end
    end
    self.expected = #work.records * #work.units
    if self.expected == 0 then work.records = {} end

    work.argKey, work.argVal = soundArg()
    work.channel = ns.db.soundChannel or "Master"
    work.signature = table.concat({
        tostring(work.argVal), work.channel, tostring(work.throttle or 0),
    }, "|")

    local wantedUnits, wantedSpells = {}, {}
    for _, unit in ipairs(work.units) do wantedUnits[unit] = true end
    for _, record in ipairs(work.records) do wantedSpells[record.spellID] = true end
    for unit, held in pairs(self.handles) do
        for spellID in pairs(held) do
            if not (wantedUnits[unit] and wantedSpells[spellID]) then
                work.removals[#work.removals + 1] = { unit, spellID }
            end
        end
    end
    if not work.remove and next(self.handles) then
        self.lastFailure = "the client has no aura-sound removal API"
        return
    end

    batch = work
    runBatch()
end

function Sound:RequestRefresh()
    if registrationUnsafe() then
        refreshPending = true
    else
        self:Refresh()
    end
end

function Sound:ScheduleRefresh()
    if applyTimer then return end
    applyTimer = C_Timer.NewTimer(2, function()
        applyTimer = nil
        Sound:RequestRefresh()
    end)
end

function Sound:FlushPending()
    if activationPending then
        local previousScope = self.activeScopeKey
        self:ActivateCurrentInstance()
        return self.activeScopeKey ~= previousScope
    elseif refreshPending then
        self:Refresh()
    end
end

function Sound:FlushPendingLearning()
    if activationPending then return end
    local pending = self.pendingLearnUnits
    self.pendingLearnUnits = {}
    for unit, scopeKey in pairs(pending) do
        if scopeKey == false or scopeKey == self.activeScopeKey then self:Learn(unit) end
    end
end

function Sound:OnRosterChanged()
    self:RequestRefresh()
    -- Run this last so a listener-registration error is not immediately
    -- cleared by an otherwise successful sound refresh.
    self:UpdateLearnRegistration()
end

function Sound:OnDispelChanged()
    self:RequestRefresh()
end

function Sound:OnSettingChanged(key)
    if key == "soundEnabled" or key == "dispelSoundEnabled" then
        -- Enabling may need to load the current instance module; disabling
        -- must make it inactive and remove all registrations.
        self:ActivateCurrentInstance()
    elseif key == "dispelVolume" or key == "groupVolume" or key == "dispelRepeatDelay" then
        -- Dragging fires once per step; rebuild the registrations once.
        self:ScheduleRefresh()
    elseif key ~= "movementSoundEnabled" then
        -- Learned opt-out, channel and file changes only rebuild registrations.
        self:RequestRefresh()
    end
end

-- groupVolume: play it as it sounds in a group with Quieter in groups on.
function Sound:Test(quietSuccess, groupVolume)
    local file = dispelSoundFile(groupVolume == true)
    local channel = (ns.db and ns.db.soundChannel) or "Master"
    local ok, willPlay, handle = pcall(PlaySoundFile, file, channel)
    if ok and willPlay then
        if not quietSuccess then ns.Print("test sound accepted on " .. channel) end
        return true, handle
    end
    ns.Print("|cffff4444test sound was rejected|r on " .. channel
        .. " (file " .. tostring(file) .. ")")
    return false
end

-- Roots and snares cannot use C_UnitAuras.AddAuraSound: unlike dispels they
-- have no per-instance curated sound registration. LOSS_OF_CONTROL_ADDED is
-- the authoritative event. A reviewed effect, or one covered by an enabled
-- universal answer such as Blessing of Freedom, can use this alert path.
function Sound:PlayMovementWarning()
    if ns.db and ns.db.movementAlertsEnabled == false then return false end
    if not movementSoundEnabled() then return false end
    local channel = ns.db.soundChannel or "Master"
    local ok, willPlay, handle = pcall(PlaySoundFile, MOVEMENT_WARNING_SOUND, channel)
    if ok and willPlay then return true, handle end
    self.lastMovementSoundFailure = tostring(willPlay or "PlaySoundFile rejected the alert")
    return false
end

function Sound:TestMovement(quietSuccess)
    local ok, handle = self:PlayMovementWarning()
    if ok then
        if not quietSuccess then
            ns.Print("snare-removal sound accepted on " .. ((ns.db and ns.db.soundChannel) or "Master"))
        end
        return true, handle
    end
    if not quietSuccess then
        ns.Print("snare-removal sound could not play: "
            .. tostring(self.lastMovementSoundFailure or "sound alerts are disabled"))
    end
    return false
end

-- ── Always-on learning ────────────────────────────────────────────────────

function Sound:UpdateLearnRegistration()
    -- Stop using the main event frame for aura traffic. A dedicated frame per
    -- unit avoids RegisterUnitEvent's fixed unit-argument limit in full raids.
    local mainFrame = _G.SalveEventFrame
    if mainFrame then mainFrame:UnregisterEvent("UNIT_AURA") end
    for _, listener in ipairs(self.learnFrames) do
        listener:UnregisterEvent("UNIT_AURA")
    end
    self.learnUnits = {}
    local units = self:CurrentUnitTokens()
    for index, unit in ipairs(units) do
        self.learnUnits[unit] = true
        local listener = self.learnFrames[index]
        if not listener then
            listener = CreateFrame("Frame")
            listener:SetScript("OnEvent", function(_, event, eventUnit)
                if event == "UNIT_AURA" then Sound:Learn(eventUnit) end
            end)
            self.learnFrames[index] = listener
        end
        local ok = pcall(listener.RegisterUnitEvent, listener, "UNIT_AURA", unit)
        if not ok then
            self.learnUnits[unit] = nil
            self.lastFailure = "could not scope UNIT_AURA learning to " .. unit
        end
    end
end

function Sound:SetLearning(_, quiet)
    -- Compatibility entry point for old slash commands and callers. Learning
    -- is no longer a preference and cannot be switched off.
    ns.db.learnMode = true
    self.activeInstanceName, self.activeInstanceID = currentInstance()
    self.activeScopeKey, self.activeScopeName, self.activeScopeType, self.activeScopeID =
        currentScope(self.activeInstanceName, self.activeInstanceID)
    self.learningScopeKey = self.activeScopeKey
    self:ActivateCurrentInstance()
    if quiet then return end
    ns.Print("aura learning is always on for " .. self.activeScopeName)
end

function Sound:Learn(unit)
    if not (ns.db and self.learnUnits and self.learnUnits[unit]) then return end
    if not C_UnitAuras or not C_UnitAuras.GetAuraDataByIndex then return end
    if activationPending then
        -- Read this unit once the new location is active, without using the old scope.
        self.pendingLearnUnits[unit] = false
        return
    end

    -- Midnight makes aura lookups secret while the observed unit is in combat.
    -- Calling the getter at all in that state raises a taint error before an
    -- addon can inspect or reject the returned value. Treat that as a normal
    -- deferred observation and retry after PLAYER_REGEN_ENABLED instead.
    if (InCombatLockdown and InCombatLockdown())
        or (UnitAffectingCombat and UnitAffectingCombat(unit)) then
        self.pendingLearnUnits[unit] = self.activeScopeKey
        return
    end

    local cures = self:CurrentCures()
    for index = 1, 40 do
        -- The combat checks cover the known restriction. Keep the API call
        -- protected too: a future secret-value rule or unusual unit state must
        -- never turn learning into a user-visible Lua error.
        local ok, result = pcall(C_UnitAuras.GetAuraDataByIndex,
            unit, index, ns.DISPELLABLE_FILTER)
        if not ok then
            self.pendingLearnUnits[unit] = self.activeScopeKey
            return
        end
        local aura = plain(result)
        if not aura then break end

        local spellID = plain(aura.spellId)
        local name = plain(aura.name)
        local dispelType = plain(aura.dispelName)
        if type(spellID) == "number" and VALID_DISPEL[dispelType] and cures[dispelType]
            and not self:KnownCurated(self.activeScopeKey, spellID)
            and not self:KnownCurated("global:0", spellID) then
            local learned = ns.learned.auras
            local bucket = learned[self.activeScopeKey]
            if type(bucket) ~= "table" or type(bucket.spells) ~= "table" then
                bucket = {
                    name = self.activeScopeName,
                    scopeType = self.activeScopeType,
                    scopeID = self.activeScopeID,
                    spells = {},
                }
                learned[self.activeScopeKey] = bucket
            end
            if not bucket.spells[spellID] then
                bucket.spells[spellID] = {
                    spellID = spellID,
                    dispelType = dispelType,
                    name = type(name) == "string" and name or "?",
                    provenance = "in-game learn",
                }
                if ns.db.learningDiscoveryMessages ~= false then
                    ns.Print(("learned |cffffd100%d|r  %s (%s) in %s"):format(
                        spellID, tostring(name or "?"), dispelType, self.activeScopeName))
                end
                if dispelSoundEnabled() and learnedSoundsEnabled() and self.activeScopeKey ~= "world:0" then
                    self:ScheduleRefresh()
                end
            end
        end
    end
end

function Sound:DumpLearned()
    local scopeKeys = {}
    for scopeKey, bucket in pairs((ns.learned and ns.learned.auras) or {}) do
        if type(scopeKey) == "string" and type(bucket) == "table"
            and type(bucket.spells) == "table" and next(bucket.spells) then
            scopeKeys[#scopeKeys + 1] = scopeKey
        end
    end
    table.sort(scopeKeys)

    if #scopeKeys == 0 then
        ns.Print("nothing learned yet — keep playing content with readable auras")
        return
    end

    for _, scopeKey in ipairs(scopeKeys) do
        local bucket = ns.learned.auras[scopeKey]
        ns.Print(("learned in %s (%s):"):format(bucket.name or "unknown location", scopeKey))
        local spellIDs = {}
        for spellID in pairs(bucket.spells) do spellIDs[#spellIDs + 1] = spellID end
        table.sort(spellIDs)
        for _, spellID in ipairs(spellIDs) do
            local record = bucket.spells[spellID]
            print(("    %d, -- %s (%s)"):format(
                spellID, tostring(record.name or "?"), tostring(record.dispelType or "?")))
        end
    end
end

function Sound:ClearLearned()
    ns.learned.auras = {}
    self:RequestRefresh()
    ns.Print("learned spell IDs cleared")
end

-- ── Diagnostics ───────────────────────────────────────────────────────────

function Sound:StatusText()
    local loader
    if not self:NeedsData() then
        loader = "no active data"
    else
        loader = self.activeModule or "no matching built-in data"
    end
    local records = self:ActiveRecords(true)
    return ("%s (%s)\n%s\n%d catalogue + learned IDs; %d sound-candidate IDs; %d/%d registrations active"):format(
        self.activeScopeName or "World", self.activeScopeKey or "world:0",
        loader, #records, #self:ActiveSoundRecords(), self.registered, self.expected)
end

function Sound:Report()
    ns.Print("sound report")
    ns.Print("  dispel sound: " .. (dispelSoundEnabled() and "yes" or "no"))
    ns.Print("  include learned debuffs: " .. (learnedSoundsEnabled() and "yes" or "no"))
    ns.Print("  snare-removal sound: " .. (movementSoundEnabled() and "yes" or "no"))
    ns.Print("  learning: always on")
    ns.Print("  instance: " .. tostring(self.activeInstanceName) .. " ("
        .. tostring(self.activeInstanceID) .. ")")
    ns.Print("  learning scope: " .. tostring(self.activeScopeName) .. " ("
        .. tostring(self.activeScopeKey) .. ")")
    local moduleStatus = self.activeModule or "none"
    if not self:NeedsData() then moduleStatus = "no active data" end
    ns.Print("  catalogue: " .. moduleStatus)
    ns.Print("  cures: " .. ns.CuresText(self:CurrentCures()))
    ns.Print("  catalogue + learned IDs: " .. tostring(#self:ActiveRecords(true)))
    ns.Print("  sound-candidate IDs: " .. tostring(#self:ActiveSoundRecords()))
    ns.Print("  registrations: " .. tostring(self.registered) .. "/" .. tostring(self.expected))
    local argKey, argVal = soundArg()
    ns.Print("  payload: " .. argKey .. " = " .. tostring(argVal))
    if self.lastFailure then ns.Print("  |cffff4444last failure:|r " .. self.lastFailure) end
end
