local function equal(actual, expected, label)
    if actual ~= expected then
        error(("%s: expected %s, got %s"):format(label, tostring(expected), tostring(actual)))
    end
end

local ns = {
    db = {
        showStacks = false, boxWidth = 20, boxHeight = 20,
        showDispelTypeIcon = true, dispelTypeIconSize = 20,
        dispelTypeIconPosition = "BOTTOMLEFT",
    },
    DISPELLABLE_FILTER = "HARMFUL|RAID_PLAYER_DISPELLABLE",
    DISPEL_TYPES = { "Magic", "Curse", "Disease", "Poison" },
    spellID = 4987,
    Bindings = {
        List = function() return {} end,
        Describe = function() return "test" end,
        Label = function() return "test" end,
        IsDispelSpell = function(_, spellID) return spellID == 4987 end,
    },
    knownDispels = {
        { cures = { Magic = true, Disease = true } },
        { cures = { Poison = true } },
    },
    Escape = {
        Active = function() return true end,
        HasAllyEscape = function() return false end,
        AllSpellIDs = function() return { 45678 } end,
        CooldownSpellID = function() return 1044 end,
        SweepSpellIDs = function() return { 1044 } end,
        IsEnabledSpell = function(_, spellID) return spellID == 1044 end,
    },
    CuresText = function() return "none" end,
    Print = function() end,
}

UIParent = {}
InCombatLockdown = function() return false end
local encounterActive = false
IsEncounterInProgress = function() return encounterActive end
Enum = {
    CustomAuraButtonDispelTypeTextureStyle = { Icon = 2, PreserveAsset = 3 },
}

local rejectDispel = true
local capturedOptions
local capturedDispelOptions = {}
local capturedFilter
local capturedSlotOptions
local capturedSlots = {}
local anchoredTo = {}
local cooldownDurationObject = {}
local appliedDuration
local movementCooldownDurationObject = {}
local appliedMovementDuration
local movementDispelTextureBinds = 0
local createdTextures = {}
local rejectCrowdControl = false
local auraContainerLoads = 0
local auraContainerLoaded = false
local latestContainerCalls = {}
local cueText, cueOptions, rejectCue

C_AddOns = {
    IsAddOnLoaded = function(addon) return addon == "Blizzard_AuraContainer" and auraContainerLoaded end,
    LoadAddOn = function(addon)
        if addon == "Blizzard_AuraContainer" then
            auraContainerLoaded = true
            auraContainerLoads = auraContainerLoads + 1
        end
    end,
}

C_Spell = {
    GetSpellCooldownDuration = function(spellID)
        if spellID == 4987 then return cooldownDurationObject end
        if spellID == 1044 then return movementCooldownDurationObject end
        error("unexpected cooldown spell " .. tostring(spellID))
    end,
}

local function texture()
    local value = {
        SetAllPoints = function() end,
        ClearAllPoints = function() end,
        SetPoint = function(self, point, _, anchor, x, y) self.point, self.anchor, self.x, self.y = point, anchor, x, y end,
        SetSize = function(self, width, height) self.width, self.height = width, height end,
        SetHeight = function() end,
        SetWidth = function() end,
        SetColorTexture = function() end,
        SetAtlas = function(self, atlas) self.atlas = atlas end,
        SetBlendMode = function() end,
        SetTexture = function() end,
        SetVertexColor = function() end,
        SetAlpha = function(self, alpha) self.alpha = alpha end,
        CreateAnimationGroup = function(self)
            local group = { target = self }
            function group:SetLooping(mode) self.looping = mode end
            function group:CreateAnimation()
                local anim = { delay = 0, tail = 0 }
                for _, name in ipairs({ "SetFromAlpha", "SetToAlpha", "SetScaleFrom", "SetScaleTo", "SetOrder" }) do
                    anim[name] = function() end
                end
                function anim:SetDuration(value) self.duration = value end
                function anim:SetStartDelay(value) self.delay = value end
                function anim:SetEndDelay(value) assert(value >= 0); self.tail = value end
                return anim
            end
            function group:Play() self.playing = true end
            return group
        end,
    }
    createdTextures[#createdTextures + 1] = value
    return value
end

local function auraButton(slotKey)
    return {
        SetAllPoints = function(_, owner) anchoredTo[slotKey] = owner end,
        SetMouseClickEnabled = function(self, enabled) self.clicks = enabled end,
        SetMouseMotionEnabled = function(self, enabled) self.motion = enabled end,
        SetSize = function() end,
        AddAuraShownAnimation = function(self, group)
            self.shown = self.shown or {}
            self.shown[#self.shown + 1] = group
        end,
        GetFrameLevel = function() return 1 end,
        CreateTexture = function(self)
            self.layers = (self.layers or 0) + 1
            local art = texture()
            if slotKey == "salveDispel" then self.badge = art end
            return art
        end,
        CreateFontString = function()
            cueText = {
                ClearAllPoints = function() end, SetTextColor = function() end,
                SetPoint = function(self, point, _, _, x, y) self.point, self.x, self.y = point, x, y end,
                SetFont = function(self, _, size) self.size = size end,
            }
            return cueText
        end,
        SetDispelTypeText = function(_, text, options)
            if rejectCue then error("text rejected") end
            equal(text, cueText, "the engine drives Salve's own text")
            cueOptions = options
        end,
        ClearDispelTypeTextures = function() end,
        AddDispelTypeTexture = function(_, _, options)
            if slotKey == "salveMovement" then
                movementDispelTextureBinds = movementDispelTextureBinds + 1
            end
            if rejectDispel then error("options rejected") end
            if options then
                capturedOptions = options
                capturedDispelOptions[#capturedDispelOptions + 1] = options
            end
        end,
    }
end

CreateFrame = function(frameType)
    local container = {}
    local calls = {}
    latestContainerCalls = calls
    calls[#calls + 1] = "create:" .. tostring(frameType)
    function container:SetAllPoints() end
    function container:SetParent() end
    function container:SetUnit() calls[#calls + 1] = "unit" end
    function container:SetEnabled() calls[#calls + 1] = "enabled" end
    function container:UpdateAllAuras() end
    function container:AddAuraGroup() end
    function container:AddAuraSlot(slotKey, filter, options)
        if slotKey == "salveCrowdControl" and rejectCrowdControl then error("unsupported filter") end
        calls[#calls + 1] = "slot"
        capturedFilter = filter
        capturedSlotOptions = options
        capturedSlots[slotKey] = { filter = filter, options = options }
        local button = auraButton(slotKey)
        capturedSlots[slotKey].button = button
        options.initializeFrame(button)
        return button
    end
    return container
end

assert(loadfile("UI/Sparkle.lua"))("Salve", ns)
local chunk = assert(loadfile("Features/AuraBinding.lua"))
chunk("Salve", ns)

local function box()
    return {
        GetWidth = function() return 20 end,
        GetHeight = function() return 20 end,
    }
end

local rejected = box()
equal(ns.Binding:Attach(rejected, "player"), false,
    "failed dispel carrier rejects attachment")
if not ns.Binding.lastFailure:find("options rejected", 1, true) then
    error("carrier failure was not retained for diagnostics")
end

rejectDispel = false
local accepted = box()
equal(ns.Binding:Attach(accepted, "player"), true,
    "valid dispel carrier attaches")
equal(auraContainerLoads, 1, "the load-on-demand AuraContainer addon is loaded before probing")
local slotIndex, unitIndex
for index, call in ipairs(latestContainerCalls) do
    if call == "slot" then slotIndex = index end
    if call == "unit" then unitIndex = index end
end
equal(unitIndex < slotIndex, true, "Retail binds the unit before declaring its aura slot")
equal(anchoredTo.salveDispel, accepted, "returned dispel slot is anchored over its Salve box")
equal(capturedSlots.salveDispel.filter, "HARMFUL|RAID_PLAYER_DISPELLABLE",
    "dispel slot requires Blizzard's per-character dispellable classification")
equal(capturedSlots.salveDispel.options.candidateFilters, nil,
    "normal dispel slot relies on Blizzard's by-me classification")
local function checkCrowdControl(owner)
    local slot = assert(capturedSlots.salveCrowdControl, "missing crowd control slot")
    equal(slot.filter, ns.DISPELLABLE_FILTER .. "|CROWD_CONTROL", "only dispellable crowd control")
    equal(slot.options.candidateFilters, nil, "no spell identity filters")
    equal(anchoredTo.salveCrowdControl, owner, "glow follows the cell")
    equal(slot.button.clicks, false, "glow passes clicks through")
    equal(slot.button.motion, false, "glow leaves the normal tooltip accessible")
    -- Every animation is handed to the game, which plays it as the debuff lands.
    local corners, loops, glitter = {}, 0, 0
    for _, group in ipairs(slot.button.shown) do
        equal(group.playing, nil, "nothing runs on an idle cell")
        equal(group.target.alpha, 0, "art stays hidden until its turn")
        if group.looping == "REPEAT" then
            loops = loops + 1
            if group.target.anchor ~= "TOPLEFT" or group.target.x == nil then
                corners[group.target.anchor] = true
            else
                glitter = glitter + 1
            end
        end
    end
    equal(loops, 16, "corners and glitter keep going")
    equal(glitter, 12, "glitter covers the cell")
    equal(slot.button.layers, 4 + 1 + 4 + 16, "edges, flash, burst and sparkles")
    for _, corner in ipairs({ "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }) do
        equal(corners[corner], true, "sparkle at " .. corner)
    end
end
checkCrowdControl(accepted)
local oldGlow = capturedSlots.salveCrowdControl
local oldContainer = accepted.auraContainer
equal(ns.Binding:Attach(accepted, "party1"), true, "retarget succeeds")
equal(capturedSlots.salveCrowdControl, oldGlow, "retarget reuses the glow slot")
ns.db.showCrowdControlSparkles = false
equal(ns.Binding:Attach(accepted, "party1"), true, "sparkles can be disabled on an existing cell")
equal(capturedSlots.salveCrowdControl.button.layers, 4, "only the gold outline remains")
equal(capturedSlots.salveCrowdControl.button.shown, nil, "no animation without sparkles")
equal(anchoredTo.salveDispel, accepted, "ordinary dispels stay attached")
ns.db.showCrowdControlSparkles = true
equal(ns.Binding:Attach(accepted, "party1"), true, "sparkles can be restored")
equal(accepted.auraContainer, oldContainer, "restoring sparkles reuses the original container")
equal(capturedOptions.style, 2,
    "native dispel-type badge uses Blizzard's Icon renderer")
equal(capturedDispelOptions[#capturedDispelOptions - 1].showIcon, false,
    "colour fill never draws Blizzard's default dispel glyph")
equal(capturedSlots.salveDispel.button.badge.width, 20,
    "native dispel badge is created at its configured size")
equal(capturedSlots.salveDispel.button.badge.point, "BOTTOMLEFT",
    "native dispel badge is created at its configured position")
equal(capturedSlots.salveMovement, nil,
    "movement slot fails dark because spell-ID filtering is identity-gated")
equal(movementDispelTextureBinds, 0,
    "movement warning uses generic child art, not dispel-type-gated textures")

ns.isCamelot = true
ns.Binding.caps = nil
local camelot = box()
equal(ns.Binding:Attach(camelot, "player"), true,
    "Camelot dispel carrier attaches")
slotIndex, unitIndex = nil, nil
for index, call in ipairs(latestContainerCalls) do
    if call == "slot" then slotIndex = index end
    if call == "unit" then unitIndex = index end
end
equal(slotIndex < unitIndex, true, "Camelot declares the aura slot before binding its unit")
checkCrowdControl(camelot)
rejectCrowdControl = true
local fallback = box()
equal(ns.Binding:Attach(fallback, "player"), true, "unsupported CC leaves the normal dispel active")
equal(anchoredTo.salveDispel, fallback, "normal slot still anchored")
rejectCrowdControl = false
ns.isCamelot = nil

UnitIsUnit = function(left, right) return left == "raid2" and right == "player" end
local raidSelf = box()
equal(ns.Binding:Attach(raidSelf, "raid2"), true,
    "raid player cell attaches")
equal(capturedSlots.salveMovement, nil,
    "personal movement cell also fails dark without a safe spell-ID filter")
local cooldown = {
    SetCooldownFromDurationObject = function(_, duration)
        appliedDuration = duration
    end,
}
ns.Binding:RegisterCooldown(cooldown)
equal(appliedDuration, cooldownDurationObject,
    "opaque primary dispel duration forwarded to Blizzard cooldown")

local movementCooldown = {
    SetCooldownFromDurationObject = function(_, duration)
        appliedMovementDuration = duration
    end,
}
ns.Binding:RegisterMovementCooldown(movementCooldown)
equal(appliedMovementDuration, movementCooldownDurationObject,
    "movement removal duration forwarded to border-sweep cooldown")

local refreshedDuration, refreshedMovementDuration = {}, {}
C_Spell.GetSpellCooldownDuration = function(spellID)
    if spellID == 4987 then return refreshedDuration end
    if spellID == 1044 then return refreshedMovementDuration end
    error("unexpected refreshed cooldown spell " .. tostring(spellID))
end
equal(ns.Binding:ObserveDispelCast("player", 12345), false,
    "ordinary cast is not treated as a dispel")
equal(ns.Binding:ObserveDispelCast("player", 4987), true,
    "known player dispel is recognized")
ns.Binding:RefreshCooldowns("test dispel")
equal(appliedDuration, refreshedDuration,
    "cooldown event refreshes existing native cooldown widgets")
equal(ns.Binding.cooldownDebug.matchedDispelCasts, 1,
    "matched dispel is retained for diagnostics")
equal(ns.Binding.cooldownDebug.lastDurationState, "object returned",
    "duration-object result is retained for diagnostics")
equal(ns.Binding.cooldownDebug.lastSucceeded, 1,
    "successful widget application is retained for diagnostics")
equal(ns.Binding:ObserveMovementCast("player", 1044), 1044,
    "enabled movement removal is recognized")
equal(ns.Binding:ObserveMovementCast("player", 12345), nil,
    "ordinary cast is not treated as a movement removal")
ns.Binding:RefreshMovementCooldowns("test movement", 1044)
equal(appliedMovementDuration, refreshedMovementDuration,
    "movement cast refreshes border-sweep cooldown widgets")
equal(capturedOptions.style, 2, "native Icon style remains selected")
equal(capturedOptions.showWhenHarmful, true, "harmful dispels shown")
equal(capturedOptions.showWhenHelpful, false, "helpful effects excluded")

ns.db.showDispelTypeIcon = false
local withoutIcon = box()
equal(ns.Binding:Attach(withoutIcon, "player"), true,
    "icon can be disabled without changing the dispel filter")
equal(capturedOptions.style, 3,
    "disabled icon restores Salve's preserve-asset cell fill")
equal(capturedOptions.showIcon, false,
    "disabled icon leaves no implicit Blizzard glyph on the colour fill")

-- Click hints: every type is named, so Blizzard's own symbols never show.
do
    local letters = { Magic = "L", Curse = "", Disease = "L", Poison = "R" }
    ns.Bindings.CueLetters = function() return letters end
    equal(cueOptions, nil, "hints are off by default")
    ns.db.showClickCue, ns.db.clickCueSize, ns.db.clickCuePosition = true, 12, "CENTER"
    local cell = box()
    equal(ns.Binding:Attach(cell, "player"), true, "hinted cell attaches")
    equal(cueOptions.customDispelTextMap.Magic, "L", "left cure")
    equal(cueOptions.customDispelTextMap.Poison, "R", "right cure")
    equal(cueOptions.customDispelTextMap.Curse, "", "uncured type is blank, not missing")
    equal(cueOptions.customDispelTextMap.None, "", "untyped is blank, not missing")
    equal(cueOptions.showWhenHelpful, false, "never on buffs")
    equal(cueText.size, 12, "hint size")
    equal(cueText.point, "CENTER", "hint position")
    -- An L's upright is on the left of its box, so dead centre looks off.
    equal(cueText.x, 1, "a centred L or R is nudged to look centred"); equal(cueText.y, 0, "sideways only")
    local function nudge(size, position, left)
        ns.db.clickCueSize, ns.db.clickCuePosition, letters.Magic = size, position, left
        ns.Binding.StyleClickCue(cueText, cell)
        return cueText.x
    end
    equal(nudge(28, "CENTER", "L"), 2, "further for a bigger one")
    equal(nudge(12, "CENTER", "M"), 0, "an M is even already")
    equal(nudge(12, "CENTER", "aL"), 0, "and so is a longer hint")
    equal(nudge(12, "TOPLEFT", "L"), 1, "corners keep their margin"); equal(nudge(12, "TOPRIGHT", "L"), -1, "on both sides")
    nudge(12, "CENTER", "L")
    local before = cell.boundSig
    letters = { Magic = "R", Curse = "", Disease = "R", Poison = "L" }
    ns.Binding:Attach(cell, "player")
    equal(cell.boundSig ~= before, true, "changing the clicks redraws the hints")
    equal(cueOptions.customDispelTextMap.Magic, "R", "with the new letter")
    rejectCue = true
    equal(ns.Binding:Attach(box(), "player"), true, "a refused hint never costs the cell")
    rejectCue, ns.db.showClickCue = nil, false
end

ns.StructuralChangesUnsafe = function()
    return InCombatLockdown() or IsEncounterInProgress()
end
local originalContainer = accepted.auraContainer
local originalSignature = accepted.boundSig
ns.db.boxWidth = 24
rejectDispel = true
equal(ns.Binding:Attach(accepted, "player"), true,
    "rejected replacement preserves the working aura attachment")
equal(accepted.auraContainer, originalContainer,
    "failed replacement restores the original container")
equal(accepted.boundSig, originalSignature,
    "failed replacement restores the original signature")
if not ns.Binding.lastFailure:find("previous binding preserved", 1, true) then
    error("preserved fallback is not retained in diagnostics")
end

encounterActive = true
equal(ns.Binding:Attach(accepted, "player"), true,
    "active encounter preserves an existing healthy attachment")
equal(accepted.boundSig ~= nil, true,
    "deferred signature change does not detach the working container")

print("aura binding tests passed")
