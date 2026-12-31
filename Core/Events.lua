local addonName, ns = ...

-- ============================================================
-- Event routing
-- ============================================================
-- Salve's visible dispel state never reacts to UNIT_AURA: the engine drives
-- every lit box directly. Dedicated per-unit listeners observe only readable
-- metadata for the always-on, location-scoped learning catalogue. The
-- cooldown path
-- only forwards the dispel's opaque Duration object into Blizzard cooldown
-- widgets; it never reads an aura or branches on secret combat state.
--
-- UNIT_AURA uses dedicated per-unit listener frames owned by ns.Sound.

local frame = CreateFrame("Frame", "SalveEventFrame")

local pendingPetRechecks = {}
local function refreshPetRoster(owner, pet)
    local _, typePending = ns.IsPetRosterUnit(pet)
    if typePending then
        if pendingPetRechecks[owner] then return false end
        pendingPetRechecks[owner] = true
        -- The pet token can arrive before the creature type. Give the client
        -- a tick before using it for cells or sounds, then keep pet coverage
        -- if the type is still unavailable.
        C_Timer.After(0, function()
            pendingPetRechecks[owner] = nil
            if ns.MonitoredPetUnit(owner) ~= pet then return end
            local _, stillPending = ns.IsPetRosterUnit(pet)
            ns.Sound:RequestRefresh()
            if ns.Panel:PetRosterChanged(pet) or stillPending then ns.RequestRebuild() end
        end)
        return false
    end
    ns.Sound:RequestRefresh()
    return ns.Panel:PetRosterChanged(pet)
end

local function alertPlayerMovement(movement, isVerifiedMovement)
    if ns.db and ns.db.movementAlertsEnabled == false then return end
    if movement and movement.kind == "BLOCKED" then
        if ns.Panel then ns.Panel:SetMovementPrompt(nil, false) end
        if ns.MovementAlert and ns.MovementAlert.Clear then ns.MovementAlert:Clear() end
        return
    end
    local detector = ns.MovementDetection
    local blocked = detector and detector.ControlBlockReason and detector:ControlBlockReason()
    if blocked or (movement and movement.kind == "CLEAR") then
        if ns.Panel then ns.Panel:SetMovementPrompt(nil, false) end
        if blocked then
            detector.controlBlocked, detector.alerted = true, false
            detector.lastStatus = blocked
            if ns.MovementAlert and ns.MovementAlert.Clear then ns.MovementAlert:Clear() end
        end
        return
    end
    -- Only the speed detector emits kind SLOW. A matching movement ability
    -- does not prove an inferred speed drop is curable, so it is opt-in.
    local inferred = movement and movement.kind == "SLOW" and not isVerifiedMovement
    if inferred and not (ns.db and ns.db.inferredSlowAlertsEnabled) then return end
    local spell = ns.Escape:MovementAlertSpell("player", movement)
    local actionable = isVerifiedMovement and spell and movement
        and (movement.kind == "SLOW" or movement.locType == "ROOT"
            or movement.locType == "SNARE")
    -- Inferred slows stay silent even when the player opts into their cue.
    if actionable then
        ns.Sound:PlayMovementWarning()
    end
    if spell and ns.MovementAlert then
        ns.MovementAlert:Notify("player", movement, spell)
    end
    -- An explicit movement alert already describes the current impairment.
    -- Do not replace it with the speed heuristic's generic SLOWED message.
    if spell and detector and movement and movement.locType then detector.alerted = true end
    -- A speed drop is only an inference: terrain, transfers and client-side
    -- movement-state changes can produce one without a removable impairment.
    -- The player-cell movement badge needs the explicit loss-of-control signal or
    -- the player's Include inferred slows opt-in. The cue only points at the
    -- existing secure mouse binding; it never rewrites a click.
    if (actionable or (inferred and spell)) and ns.Panel then
        ns.Panel:SetMovementPrompt(spell, true)
    end
end

local movementRecheckPending = false
local pendingMovementKeys, recheckAllMovement = {}, false
local function movementKey(movement)
    -- Missing IDs cannot identify the same transient effect on a later tick.
    if type(movement.spellID) ~= "number" then return nil end
    return tostring(movement.spellID) .. ":" .. tostring(movement.locType)
end
local function scheduleMovementRecheck(addedMovement)
    if ns.db and ns.db.movementAlertsEnabled == false then return end
    if addedMovement then
        local key = movementKey(addedMovement)
        if not key then return end
        pendingMovementKeys[key] = true
    else
        recheckAllMovement = true
    end
    if movementRecheckPending then return end
    movementRecheckPending = true
    -- Coalesce synchronous additions so a root and simultaneous fear/stun are
    -- evaluated together, and discard roots that expired before this tick.
    C_Timer.After(0, function()
        movementRecheckPending = false
        local keys, all = pendingMovementKeys, recheckAllMovement
        pendingMovementKeys, recheckAllMovement = {}, false
        if ns.db and ns.db.movementAlertsEnabled == false then return end
        local api = C_LossOfControl
        if not (api and api.GetActiveLossOfControlDataCount) then return end
        local ok, count = pcall(api.GetActiveLossOfControlDataCount)
        if not ok or (issecretvalue and issecretvalue(count)) or type(count) ~= "number"
            or count ~= count or count < 0 or count > 64 then return end
        local chosen, verified
        for index = 1, count do
            local _, isVerified, movement = ns.Escape:CaptureLossOfControl("player", index)
            if movement and (all or keys[movementKey(movement)]) and (not chosen or isVerified) then
                chosen, verified = movement, isVerified
            end
        end
        if chosen then alertPlayerMovement(chosen, verified) end
    end)
end

-- Long enough for the loss-of-control list and run speed to reflect a
-- successful removal; short enough that the badge doesn't linger.
local MOVEMENT_REMOVAL_SETTLE = 0.3

local function movementControlActive()
    local api = C_LossOfControl
    if not (api and api.GetActiveLossOfControlDataCount) then return false end
    local ok, count = pcall(api.GetActiveLossOfControlDataCount)
    if not ok or (issecretvalue and issecretvalue(count)) or type(count) ~= "number"
        or count ~= count or count < 0 or count > 64 then return false end
    for index = 1, count do
        local _, _, movement = ns.Escape:CaptureLossOfControl("player", index)
        if movement then return true end
    end
    return false
end

-- After a movement spell: clear the badge only once nothing says the player
-- is still impaired. A remaining slow keeps the detector alerted, so speed
-- recovery clears the badge later through the normal CLEAR path.
local function clearIfMovementRemoved()
    if movementControlActive() then return end
    local detector = ns.MovementDetection
    if detector and detector.StillSlowed and detector:StillSlowed() then return end
    if detector then detector:AcknowledgeRemoval() end
    if ns.Panel then ns.Panel:SetMovementPrompt(nil, false) end
end

local function refreshZoneState()
    if ns.MovementDetection then ns.MovementDetection:Reset() end
    if ns.Panel then ns.Panel:SetMovementPrompt(nil, false) end
    if ns.SelfAlert and ns.SelfAlert.Update then ns.SelfAlert:Update() end
    if ns.Options.RefreshTroubleshooting then ns.Options.RefreshTroubleshooting() end
    ns.RequestRebuild()
    if ns.Attach then ns.Attach:RosterChanged() end
end

frame:SetScript("OnEvent", function(_, event, arg1, arg2, arg3, arg4)
    if event == "ADDON_LOADED" then
        if arg1 ~= addonName then return end
        ns.InitConfig()
        -- HammerCore adopts the old startup, minimap and settings-position
        -- keys, prints the login line and creates the minimap button.
        ns.HammerCore:Start()
        if ns.Bindings and ns.Bindings.RetireCombined then ns.Bindings:RetireCombined() end
        frame:UnregisterEvent("ADDON_LOADED")

    elseif event == "PLAYER_LOGIN" then
        if ns.Bindings and ns.Bindings.RetireCombined then ns.Bindings:RetireCombined() end
        ns.UpdateDispelSpell()
        if ns.PersonalDispel then ns.PersonalDispel:Update() end
        ns.Escape:Update()
        if ns.Options.RefreshDispel then ns.Options.RefreshDispel() end
        ns.Panel:Create()
        if ns.Range then ns.Range:Start() end
        -- Broker first: it is a no-op without LibStub, and it never affects the
        -- minimap button, which Salve always owns. See UI/Broker.lua.
        ns.Broker:Create()
        ns.RequestRebuild()

    elseif event == "PLAYER_LEAVING_WORLD" then
        -- Dungeon exits can report a zero/transfer movement speed before the
        -- destination's PLAYER_ENTERING_WORLD event. Reset before that sample
        -- is ever compared against the old zone's reference speed.
        if ns.MovementDetection then ns.MovementDetection:Reset() end
        if ns.Panel then ns.Panel:SetMovementPrompt(nil, false) end

    elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA"
        or event == "ZONE_CHANGED" or event == "ZONE_CHANGED_INDOORS" then
        local minorZoneChange = event == "ZONE_CHANGED" or event == "ZONE_CHANGED_INDOORS"
        if not ns.Sound:ActivateCurrentInstance(minorZoneChange) and minorZoneChange then return end
        refreshZoneState()

    elseif event == "GROUP_ROSTER_UPDATE" then
        ns.Sound:OnRosterChanged()
        if ns.Options.RefreshTroubleshooting then ns.Options.RefreshTroubleshooting() end
        ns.RequestRebuild()
        -- A deferred rebuild leaves each box on its old token, but tokens shift
        -- when someone leaves. Names are safe to refresh in combat, so at least
        -- show who each box now targets.
        if ns.StructuralChangesUnsafe and ns.StructuralChangesUnsafe() and ns.Panel then
            ns.Panel:Restyle()
        end
        if ns.Attach then ns.Attach:RosterChanged() end

    elseif event == "PLAYER_ROLES_ASSIGNED" then
        -- Salve's role sort depends on roles, and so may the host's order.
        if ns.db and ns.db.sortMode == "ROLE" then ns.RequestRebuild() end
        if ns.Attach then ns.Attach:HostChanged() end
        if ns.Panel and ns.Panel.RefreshRoleBadges then ns.Panel:RefreshRoleBadges() end

    elseif event == "SPELL_TEXT_UPDATE" then
        if ns.Mouseover and ns.Mouseover.SpellTextLoaded then ns.Mouseover:SpellTextLoaded(arg1) end

    elseif event == "RAID_TARGET_UPDATE" then
        if ns.Panel and ns.Panel.RefreshRoleBadges then ns.Panel:RefreshRoleBadges() end

    elseif event == "PLAYER_SPECIALIZATION_CHANGED" or event == "SPELLS_CHANGED" or event == "UNIT_PET" then
        if event == "UNIT_PET" and arg1 ~= "player" then
            local pet = ns.MonitoredPetUnit(arg1)
            if pet and refreshPetRoster(arg1, pet) then ns.RequestRebuild() end
            return
        end
        -- An Imp can grant Singe Magic even when its cell is disabled.
        -- Discover the current spells before deciding which pet to monitor.
        local dispelChanged = ns.UpdateDispelSpell()
        local personalChanged = ns.PersonalDispel and ns.PersonalDispel:Update()
        local escapeChanged = ns.Escape:Update()
        if dispelChanged or escapeChanged or personalChanged then
            if ns.Options.RefreshDispel then ns.Options.RefreshDispel() end
        end
        local pet = event == "UNIT_PET" and ns.MonitoredPetUnit(arg1)
        local petRosterChanged = pet and refreshPetRoster(arg1, pet)
        if not pet and dispelChanged then
            ns.Sound:OnDispelChanged()
        end
        if petRosterChanged or dispelChanged or escapeChanged or personalChanged then
            if ns.Options.RefreshTroubleshooting then ns.Options.RefreshTroubleshooting() end
            ns.RequestRebuild()
        end
        if ns.SelfAlert and ns.SelfAlert.Update then ns.SelfAlert:Update() end
        -- Your own role icon follows your spec.
        if event == "PLAYER_SPECIALIZATION_CHANGED" and ns.Panel and ns.Panel.RefreshRoleBadges then
            ns.Panel:RefreshRoleBadges()
        end
        -- A host sorting by role or class can reorder its frames.
        if event == "PLAYER_SPECIALIZATION_CHANGED" and ns.Attach then ns.Attach:HostChanged() end

    elseif event == "UNIT_SPELLCAST_SENT" then
        if ns.Lockouts then ns.Lockouts:NoteSent(arg1, arg2, arg3, arg4) end

    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if ns.Lockouts then ns.Lockouts:NoteCast(arg1, arg2, arg3) end
        -- Only a successful player dispel should start the sweep. Refreshing on
        -- SPELL_UPDATE_COOLDOWN makes every ordinary cast paint the GCD over
        -- the boxes. Do not refresh synchronously here either: Retail can fire
        -- UNIT_SPELLCAST_SUCCEEDED before the dispel's own cooldown has replaced
        -- the GCD-shaped duration object. One event-loop tick lets Blizzard
        -- commit the real Cleanse/Purify/etc. cooldown first.
        local movementSpellID = ns.Binding:ObserveMovementCast(arg1, arg3)
        if movementSpellID then
            -- Pressing Freedom doesn't prove the impairment is gone (it may
            -- be immune, or a second root may still be up). Keep the badge
            -- until the loss-of-control list and run speed both say so.
            C_Timer.After(MOVEMENT_REMOVAL_SETTLE, clearIfMovementRemoved)
            C_Timer.After(0, function()
                ns.Binding:RefreshMovementCooldowns("deferred player movement removal",
                    movementSpellID)
                if ns.Cooldowns then ns.Cooldowns:RequestCast(movementSpellID) end
            end)
        elseif ns.Binding:ObserveDispelCast(arg1, arg3) then
            local castID = arg3
            C_Timer.After(0, function()
                ns.Binding:RefreshCooldowns("deferred player dispel")
                if ns.Cooldowns then ns.Cooldowns:RequestCast(castID) end
            end)
        end

    elseif event == "LOSS_OF_CONTROL_ADDED" then
        -- Unlike aura data, the loss-of-control API supplies the ROOT/SNARE
        -- classification and spell ID. This captures movement effects during a
        -- pull without any manual command.
        local unit, effectIndex = arg1, arg2
        -- Older clients sent only an index and exposed player-only data.
        if type(unit) == "number" and effectIndex == nil then
            effectIndex, unit = unit, "player"
        end
        if unit ~= "player" then return end
        local _, _, movement = ns.Escape:CaptureLossOfControl(unit, effectIndex)
        -- Clear stale prompts immediately when control is lost, but wait one
        -- tick before issuing a new action instruction.
        alertPlayerMovement(nil, false)
        if movement then scheduleMovementRecheck(movement) end

    elseif event == "PLAYER_REGEN_DISABLED" then
        if ns.MovementAlert and ns.MovementAlert.StopPreview then ns.MovementAlert:StopPreview() end
        -- Test cells are intentionally non-secure, but a preview must never
        -- cover the real clickable panel once combat begins.
        if ns.Preview then ns.Preview:Stop() end

    elseif event == "ENCOUNTER_END" then
        -- IsEncounterInProgress can remain true until the event finishes.
        -- Retry on the next tick; if ordinary combat lockdown is still active,
        -- RequestRebuild leaves the work queued for PLAYER_REGEN_ENABLED.
        C_Timer.After(0, function()
            if ns.Sound:FlushPending() then refreshZoneState() end
            ns.Sound:FlushPendingLearning()
            ns.FlushPending()
            -- Hosts re-lay out after combat too; measure again once they have.
            if ns.Attach then ns.Attach:HostChanged() end
        end)

    elseif event == "UPDATE_BINDINGS" then
        if ns.Bindings and ns.Bindings.RetireCombined then ns.Bindings:RetireCombined() end

    elseif event == "PLAYER_REGEN_ENABLED" then
        -- ☠ Release a drag that crossed into combat FIRST. Until this runs the
        --   panel is still following the cursor, and a rebuild would anchor
        --   boxes against a frame that is still moving.
        if ns.pendingDragStop then ns.Handle:Release() end
        if ns.Bindings and ns.Bindings.RetireCombined then ns.Bindings:RetireCombined() end
        if ns.Sound:FlushPending() then refreshZoneState() end
        ns.Sound:FlushPendingLearning()
        ns.FlushPending()
        -- A reset requested mid-fight was deferred rather than erroring.
        if ns.deferredPosition then ns.Panel:ApplyPosition() end
        if ns.Mouseover and ns.Mouseover.FlushPending then ns.Mouseover:FlushPending() end
        if ns.Attach then ns.Attach:HostChanged() end
    end
end)

frame:SetScript("OnUpdate", function(_, elapsed)
    local detector = ns.MovementDetection
    local movement = detector and detector:Sample(elapsed)
    if movement and movement.kind == "RECHECK" then
        scheduleMovementRecheck()
    elseif movement then
        alertPlayerMovement(movement, false)
    end
end)

for _, e in ipairs({
    "ADDON_LOADED",
    "PLAYER_LOGIN",
    "UPDATE_BINDINGS",
    "PLAYER_LEAVING_WORLD",
    "PLAYER_ENTERING_WORLD",
    "ZONE_CHANGED_NEW_AREA",
    "ZONE_CHANGED",
    "ZONE_CHANGED_INDOORS",
    "GROUP_ROSTER_UPDATE",
    "PLAYER_SPECIALIZATION_CHANGED",
    "SPELLS_CHANGED",
    -- Deliberately not SPELL_UPDATE_COOLDOWN: it fires on every GCD. The
    -- player-only UNIT_SPELLCAST_SUCCEEDED registration below is the gate.
    "LOSS_OF_CONTROL_ADDED",
    "ENCOUNTER_END",
    "PLAYER_REGEN_DISABLED",
    "PLAYER_REGEN_ENABLED",
}) do
    frame:RegisterEvent(e)
end
-- Not every client is guaranteed to know this event; registering an unknown
-- one is an error. Without it, roles still apply on the next roster change.
pcall(frame.RegisterEvent, frame, "PLAYER_ROLES_ASSIGNED")
-- Raid markers, for the role and marker icon.
pcall(frame.RegisterEvent, frame, "RAID_TARGET_UPDATE")
-- Spell ranks load on demand; the mouseover macros name them.
if ns.isCamelot then pcall(frame.RegisterEvent, frame, "SPELL_TEXT_UPDATE") end

-- Filter at registration so group members' casts never enter Lua. The handler
-- then narrows this further to Salve's known dispel spell IDs.
if frame.RegisterUnitEvent then
    frame:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    -- Lockouts only: the target name of a cast made outside Salve's cells.
    frame:RegisterUnitEvent("UNIT_SPELLCAST_SENT", "player")
else
    frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
    frame:RegisterEvent("UNIT_SPELLCAST_SENT")
end
-- UNIT_PET provides the owner token. Filter in the handler so every party
-- slot is covered without relying on the unit-event argument limit.
frame:RegisterEvent("UNIT_PET")
