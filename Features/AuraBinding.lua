local addonName, ns = ...

-- ============================================================
-- The engine binding — the heart of Salve
-- ============================================================
-- Midnight makes aura data SECRET. Tainted Lua may store, pass and concatenate
-- a secret; it may NOT compare it, do arithmetic on it, take its length, index
-- it, or use it as a table key. Every one of those raises "execution tainted",
-- once per aura per frame, which is what makes a broken dispel addon unusable
-- rather than merely wrong.
--
-- The way out is not to guard every read. It is to never read at all. We hand
-- the engine a filter and some art; it decides what matches, when it is
-- visible, what colour it is and what the stack count says.
--
-- ============================================================
-- BUILD ORDER — DO NOT REORDER
-- ============================================================
--   CreateFrame("AuraContainer", nil, parent, "CustomAuraContainerTemplate")
--     -> SetAllPoints
--     -> Retail: SetUnit(unit) then AddAuraSlot(slotKey, filterString, options)
--     -> Camelot: AddAuraSlot(slotKey, filterString, options) then SetUnit(unit)
--     -> returnedButton:SetAllPoints(box)
--     -> SetEnabled(true)                                    <-- LAST, always
--
-- ☠ SetEnabled GATES AURA-EVENT REGISTRATION and must come last. Without it the
--   slot renders once and then goes permanently stale -- which looks exactly
--   like "the addon works until the first debuff falls off".
--
-- ☠ AddAuraSlot takes THREE arguments (key, filter, options), not one config
--   table. A table in the key position is rejected, the pcall swallows it, and
--   nothing ever lights up.
--
-- ☠ ADDONS NO LONGER CREATE AURA BUTTONS. The container creates and anchors its
--   own; we register a slot and Blizzard calls initializeFrame per button so we
--   can style it.
--
-- ☠ initializeFrame IS A PRE-SEAL WINDOW. Region creation and every button-level
--   write must happen inside it. Once it returns, the engine applies
--   DenyTaintedAccessWhenAurasAreSecret and later writes are refused precisely
--   when auras are secret -- i.e. in exactly the content this addon is for.
--
-- ☠ BUILD FRESH REGIONS AS CHILDREN OF THE BUTTON. You may not hand the engine
--   a texture that lives somewhere else and you may not SetParent an existing
--   scripted widget onto the button; forbidden-aspect inheritance blocks it.
--
-- ☠ NEVER CREATE OR ENABLE A CONTAINER IN COMBAT. That is a hard client error
--   pcall cannot catch. Callers gate on InCombatLockdown; this file re-checks.
--
-- ☠ NEVER Show()/Hide() a bound region afterwards. The engine owns Shown.
-- ☠ OnUpdate and animation drivers do NOT tick inside the button subtree
--   (onUpdateMode=disabled propagates). Host any driver outside it.

ns.Binding = {}
local Binding = ns.Binding

local SLOT_KEY = "salveDispel"

local function currentDispelTypes()
    local types = {}
    for _, spell in ipairs(ns.knownDispels or {}) do
        for dispelType in pairs(spell.cures or {}) do
            types[dispelType] = true
        end
    end
    return types
end

local function dispelTypeSignature()
    local parts = {}
    local types = currentDispelTypes()
    for _, dispelType in ipairs(ns.DISPEL_TYPES or {}) do
        if types[dispelType] then parts[#parts + 1] = dispelType end
    end
    return table.concat(parts, ",")
end


local function dispelTextureStyle()
    local current = Enum and Enum.CustomAuraButtonDispelTypeTextureStyle
    if current and current.PreserveAsset ~= nil then return current.PreserveAsset end
    local old = Enum and Enum.CustomAuraButtonBorderStyle
    if old and old.Color ~= nil then return old.Color end
    local shim = _G.AuraButtonBorderStyle
    if shim and shim.Color ~= nil then return shim.Color end
    return 3 -- current PreserveAsset value; last-resort for enum-less clients
end

local function dispelIconStyle()
    local current = Enum and Enum.CustomAuraButtonDispelTypeTextureStyle
    if current and current.Icon ~= nil then return current.Icon end
    return 2 -- Icon on current clients
end

local function dispelIconSize()
    local value = tonumber(ns.db and ns.db.dispelTypeIconSize) or 20
    return math.max(8, math.min(64, value))
end

local function dispelIconPosition()
    local position = ns.db and ns.db.dispelTypeIconPosition
    local valid = {
        TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true,
        BOTTOMRIGHT = true, CENTER = true,
    }
    return valid[position] and position or "BOTTOMLEFT"
end

local function clickCueSize()
    local value = tonumber(ns.db and ns.db.clickCueSize) or 14
    return math.max(8, math.min(32, value))
end

-- nil when click hints are off or this client can't draw them.
local function clickCueLetters()
    if not (ns.db and ns.db.showClickCue) then return nil end
    return ns.Bindings and ns.Bindings.CueLetters and ns.Bindings:CueLetters() or nil
end

local function clickCueSignature()
    local letters = clickCueLetters()
    if not letters then return "off" end
    local parts = { clickCueSize(), tostring(ns.db.clickCuePosition) }
    for _, dispelType in ipairs(ns.DISPEL_TYPES or {}) do
        parts[#parts + 1] = letters[dispelType] or ""
    end
    return table.concat(parts, ",")
end

-- ── Capability probe ───────────────────────────────────────────────────────
-- These interfaces are new in 12.1.0 and undocumented publicly. Probe once,
-- record what this client offers, and report it from /salve debug.

Binding.caps = nil
Binding.cooldowns = setmetatable({}, { __mode = "k" })
Binding.movementCooldowns = setmetatable({}, { __mode = "k" })
Binding.cooldownDebug = {
    castEvents = 0,
    readableCastIDs = 0,
    matchedDispelCasts = 0,
    refreshes = 0,
    lastCastID = nil,
    lastCastState = "none seen",
    lastRefreshReason = "none",
    lastDurationState = "not requested",
    lastApplied = 0,
    lastSucceeded = 0,
}

-- UNIT_SPELLCAST_SUCCEEDED payloads can become secret in combat. Comparing a
-- secret spell ID against a Lua number throws, so diagnose and fail closed
-- before Bindings:IsDispelSpell performs any equality checks.
function Binding:ObserveDispelCast(unit, spellID)
    local debug = self.cooldownDebug
    debug.castEvents = debug.castEvents + 1
    debug.lastCastID = nil

    if unit ~= "player" then
        debug.lastCastState = "ignored non-player unit"
        return false
    end
    if issecretvalue and issecretvalue(spellID) then
        debug.lastCastState = "spell ID was secret"
        return false
    end
    if type(spellID) ~= "number" then
        debug.lastCastState = "spell ID was not numeric"
        return false
    end

    debug.readableCastIDs = debug.readableCastIDs + 1
    debug.lastCastID = spellID
    if not ns.Bindings:IsDispelSpell(spellID) then
        debug.lastCastState = "readable non-dispel"
        return false
    end

    debug.matchedDispelCasts = debug.matchedDispelCasts + 1
    debug.lastCastState = "matched known dispel"
    return true
end

local function cooldownDuration(spellID)
    if not spellID then return nil end
    if not C_Spell or not C_Spell.GetSpellCooldownDuration then
        return nil, "C_Spell.GetSpellCooldownDuration is unavailable"
    end
    local ok, duration = pcall(C_Spell.GetSpellCooldownDuration, spellID)
    if not ok then return nil, tostring(duration) end
    return duration
end

Binding.CooldownDuration = cooldownDuration

local function applyCooldown(cooldown, duration)
    local ok, err
    if duration and cooldown.SetCooldownFromDurationObject then
        ok, err = pcall(cooldown.SetCooldownFromDurationObject, cooldown, duration)
    elseif cooldown.Clear then
        ok, err = pcall(cooldown.Clear, cooldown)
    else
        ok, err = false, "cooldown widget has no supported setter"
    end
    if not ok then Binding.lastCooldownFailure = tostring(err) end
    return ok
end

Binding.ApplyCooldown = applyCooldown

local SWEEP_COLOURS = {
    { r = 0.95, g = 0.66, b = 0.18, a = 0.78 },
    { r = 0.62, g = 0.35, b = 0.96, a = 0.78 },
    { r = 0.20, g = 0.72, b = 0.96, a = 0.78 },
    { r = 0.22, g = 0.84, b = 0.52, a = 0.78 },
}

function Binding:GetMovementSweepColour(spellID)
    local stored = ns.db and ns.db.movementSweepColours
    local colour = type(stored) == "table" and stored[spellID]
    if type(colour) == "table" then
        return tonumber(colour.r) or 1, tonumber(colour.g) or 1,
            tonumber(colour.b) or 1, tonumber(colour.a) or 0.78
    end
    local fallback = SWEEP_COLOURS[(tonumber(spellID) or 0) % #SWEEP_COLOURS + 1]
    return fallback.r, fallback.g, fallback.b, fallback.a
end

local function selectedSweepSpellIDs()
    if not ns.Escape then return {} end
    if ns.Escape.SweepSpellIDs then return ns.Escape:SweepSpellIDs() end
    local spellID = ns.Escape.SweepSpellID and ns.Escape:SweepSpellID()
        or ns.Escape:CooldownSpellID()
    return spellID and { spellID } or {}
end

local function applyMovementCooldown(cooldown, box, spellID, duration)
    local allowed = spellID and (not box or not ns.Escape or not ns.Escape.CanSweepForUnit
        or ns.Escape:CanSweepForUnit(spellID, box.unit))
    if not allowed then return applyCooldown(cooldown, nil) end
    local r, g, b, a = Binding:GetMovementSweepColour(spellID)
    -- On an icon the plain swipe reads best; the coloured edge is what tells
    -- concurrent sweeps apart on a whole cell.
    local onIcon = ns.Box and ns.Box.CooldownStyle and ns.Box.CooldownStyle() == "ICON"
    if cooldown.SetDrawSwipe then cooldown:SetDrawSwipe(onIcon) end
    if cooldown.SetDrawEdge then cooldown:SetDrawEdge(not onIcon) end
    if cooldown.SetEdgeColor then cooldown:SetEdgeColor(r, g, b, a) end
    return applyCooldown(cooldown, duration)
end

function Binding:RegisterCooldown(cooldown)
    if not cooldown then return end
    self.cooldowns[cooldown] = true
    local duration, err = cooldownDuration(ns.spellID)
    if err then self.lastCooldownFailure = err end
    applyCooldown(cooldown, duration)
end

function Binding:RegisterMovementCooldown(cooldown, box)
    if not cooldown then return end
    self.movementCooldowns[box or cooldown] = box or true
    self:RefreshMovementCooldowns("movement cooldown registered")
end

function Binding:RefreshCooldowns(reason)
    -- The duration object may contain secret values. Never inspect it: forward
    -- the object intact to Blizzard's cooldown widget, whose native setter is
    -- explicitly allowed to consume it in combat.
    self.lastCooldownFailure = nil
    local debug = self.cooldownDebug
    debug.refreshes = debug.refreshes + 1
    debug.lastRefreshReason = reason or "unspecified"
    local duration, err = cooldownDuration(ns.spellID)
    if err then self.lastCooldownFailure = err end
    debug.lastDurationState = err and ("error: " .. tostring(err))
        or (duration and "object returned" or "no object returned")
    local applied, succeeded = 0, 0
    for cooldown in pairs(self.cooldowns) do
        applied = applied + 1
        if applyCooldown(cooldown, duration) then succeeded = succeeded + 1 end
    end
    debug.lastApplied = applied
    debug.lastSucceeded = succeeded
end

function Binding:ObserveMovementCast(unit, spellID)
    if unit ~= "player" or (issecretvalue and issecretvalue(spellID)) then return nil end
    if ns.Escape and ns.Escape:IsEnabledSpell(spellID) then return spellID end
    return nil
end

function Binding:RefreshMovementCooldowns(reason, spellID)
    local selected = selectedSweepSpellIDs()
    local selectedSet = {}
    for _, id in ipairs(selected) do selectedSet[id] = true end
    if spellID and not selectedSet[spellID] then return end
    for key, registeredBox in pairs(self.movementCooldowns) do
        local box
        if registeredBox ~= true then box = registeredBox end
        local cooldowns = box and box.movementCooldowns or { key }
        for index, id in ipairs(selected) do
            local cooldown = cooldowns[index]
            if not cooldown and box and ns.Box and ns.Box.CreateMovementCooldown then
                cooldown = ns.Box.CreateMovementCooldown(box, index)
                cooldowns[index] = cooldown
            end
            if cooldown then
                local duration, err = cooldownDuration(id)
                if err then self.lastCooldownFailure = err end
                applyMovementCooldown(cooldown, box, id, duration)
            end
        end
        for index = #selected + 1, #cooldowns do
            applyCooldown(cooldowns[index], nil)
        end
    end
end

function Binding:CooldownDiagnosticLines()
    local debug = self.cooldownDebug
    return {
        "Cooldown casts: " .. tostring(debug.castEvents)
            .. " seen, " .. tostring(debug.readableCastIDs) .. " readable, "
            .. tostring(debug.matchedDispelCasts) .. " matched",
        "Last cooldown cast: " .. tostring(debug.lastCastState)
            .. (debug.lastCastID and (" (" .. tostring(debug.lastCastID) .. ")") or ""),
        "Cooldown refreshes: " .. tostring(debug.refreshes)
            .. " (last: " .. tostring(debug.lastRefreshReason) .. ")",
        "Last cooldown duration: " .. tostring(debug.lastDurationState)
            .. "; widgets " .. tostring(debug.lastSucceeded)
            .. "/" .. tostring(debug.lastApplied),
    }
end

-- Everything Attach's sequence actually depends on. A client missing any of
-- these cannot be driven by this file, and pretending otherwise would attach
-- "successfully" to a container with no unit or no event registration --
-- boxes that never light up and never report a failure.
local REQUIRED = { "AddAuraSlot", "SetUnit", "SetEnabled" }
local AURA_CONTAINER_ADDON = "Blizzard_AuraContainer"

-- Forever ships AuraContainer as a load-on-demand Blizzard addon.  Its own
-- consumers load that addon before creating the template; without it,
-- CreateFrame can fail or return a partial frame even though the API exists.
-- Retail already has it loaded in the normal UI path, so this is a no-op there.
local function ensureAuraContainerLoaded()
    local api = C_AddOns
    local isLoaded = api and api.IsAddOnLoaded or IsAddOnLoaded
    local load = api and api.LoadAddOn or LoadAddOn
    if type(load) ~= "function" then return end
    if type(isLoaded) == "function" then
        local ok, loaded = pcall(isLoaded, AURA_CONTAINER_ADDON)
        if ok and loaded then return end
    end
    pcall(load, AURA_CONTAINER_ADDON)
end

local function probe()
    if Binding.caps then return Binding.caps end

    -- ☠ NEVER CACHE A COMBAT-TIME PROBE. Creating a container in combat is a
    --   hard client error, so we cannot test then -- but recording that as
    --   "unsupported" would be a lie that outlives the fight. /salve debug typed
    --   mid-pull once disabled the addon for the rest of the session: every
    --   later rebuild read the cached false and refused to bind anything.
    if InCombatLockdown() then
        return { container = false, methods = {}, usable = false, deferred = true }
    end

    local caps = { container = false, methods = {}, usable = false }

    ensureAuraContainerLoaded()
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, UIParent,
        "CustomAuraContainerTemplate")
    if ok and c then
        caps.container = true
        for _, m in ipairs({
            "AddAuraSlot", "AddAuraGroup", "SetUnit",
            "SetEnabled", "UpdateAllAuras",
        }) do
            caps.methods[m] = type(c[m]) == "function"
        end
        pcall(c.SetParent, c, nil)

        caps.usable = true
        for _, m in ipairs(REQUIRED) do
            if not caps.methods[m] then caps.usable = false break end
        end
    end

    Binding.caps = caps
    return caps
end

Binding.Probe = probe

function Binding:Report()
    local caps = probe()
    ns.Print("engine binding report (revision " .. tostring(ns.REVISION or "legacy") .. ")")

    if caps.deferred then
        ns.Print("  |cffffd100can't probe in combat|r — the test needs to build a "
            .. "container, which is forbidden while locked down. Run this again "
            .. "once you're out of combat.")
        return
    end

    ns.Print("  AuraContainer frame type: "
        .. (caps.container and "|cff44ff44yes|r" or "|cffff4444NO|r"))
    for _, m in ipairs({ "SetUnit", "AddAuraSlot", "SetEnabled", "UpdateAllAuras" }) do
        ns.Print("  " .. m .. ": "
            .. (caps.methods[m] and "|cff44ff44yes|r" or "|cffff4444no|r"))
    end
    ns.Print("  usable: " .. (caps.usable and "|cff44ff44yes|r"
        or "|cffff4444NO — a required method is missing|r"))
    ns.Print("  buttons initialised: " .. tostring(self.boundCount or 0))
    if ns.PersonalDispel and ns.PersonalDispel.spells[1] then
        ns.Print("  personal dispel: " .. ns.PersonalDispel.spells[1].name .. " — "
            .. tostring(ns.PersonalDispel.status or "unknown"))
        if ns.PersonalDispel.failure then ns.Print("  personal cue failure: " .. ns.PersonalDispel.failure) end
    end
    -- Containers are never reclaimed by the client, so this only ever grows.
    -- It should track the number of boxes, not the number of roster changes;
    -- if it climbs during normal play, the retarget fast path has broken.
    ns.Print("  containers built: " .. tostring(self.containersBuilt or 0))
    local cooldownCount = 0
    for _ in pairs(self.cooldowns) do cooldownCount = cooldownCount + 1 end
    ns.Print("  cooldown widgets: " .. tostring(cooldownCount)
        .. " (primary spell " .. tostring(ns.spellID or "none") .. ")")
    for _, line in ipairs(self:CooldownDiagnosticLines()) do
        ns.Print("  " .. line:sub(1, 1):lower() .. line:sub(2))
    end
    if self.lastCooldownFailure then
        ns.Print("  |cffff4444cooldown failure:|r " .. self.lastCooldownFailure)
    end
    if self.lastFailure then
        ns.Print("  |cffff4444last attach failure:|r " .. self.lastFailure)
    end
    if self.crowdControlFailure then
        ns.Print("  |cffff4444crowd control glow:|r " .. self.crowdControlFailure)
    end
    -- ☠ Escape pipes in case the filter gains multiple tokens again. "|" opens
    --   a colour escape in WoW chat markup and can corrupt the diagnostic.
    ns.Print("  filter: " .. ns.DISPELLABLE_FILTER:gsub("|", "||"))
    ns.Print("  spell schools: " .. ns.CuresText(currentDispelTypes()))
    ns.Print("  movement cell warnings: disabled (safe fallback)")
    for _, entry in ipairs(ns.Bindings:List()) do
        local what = ns.Bindings:Describe(entry)
        ns.Print("  " .. ns.Bindings:Label(entry.key) .. ": " .. tostring(what))
    end
    local names = {}
    for _, s in ipairs(ns.knownDispels or {}) do
        names[#names + 1] = s.name .. " (" .. ns.CuresText(s.cures) .. ")"
    end
    ns.Print("  dispels known: " .. (#names > 0 and table.concat(names, ", ") or "none"))
end

Binding.boundCount = 0

-- ── The initializer ────────────────────────────────────────────────────────
-- Called by the engine, once per button it creates. Everything we will ever be
-- allowed to do to this button happens here.

local function initializeFrame(box)
    return function(b)
        -- The engine's buttons default to mouse-enabled, which would steal the
        -- clicks from the secure button underneath and make the box dead.
        -- "Show Blizzard debuff tooltip" keeps mouse motion on (clicks stay off) so
        -- Blizzard shows its own tooltip for the debuff. Salve can't read the
        -- aura in combat, but the engine can. Takes effect on new buttons,
        -- so changing it asks for a reload.
        local keepMotion = ns.db and ns.db.tooltipDebuff ~= false
        pcall(function()
            if b.SetMouseClickEnabled then b:SetMouseClickEnabled(false) end
            if b.SetMouseMotionEnabled then b:SetMouseMotionEnabled(keepMotion == true) end
        end)

        pcall(b.SetSize, b, box:GetWidth(), box:GetHeight())

        -- Lift our text above the engine's button, now that its level is known.
        -- Without this the opaque fill created below hides the unit name -- a
        -- child frame renders above every region of its parent, and the name
        -- lives on the box. See the note in UI/Box.lua.
        if box.textLayer then
            pcall(function()
                box.textLayer:SetFrameLevel(b:GetFrameLevel() + 5)
            end)
        end
        if box.dispelCooldown then
            -- The engine button is a child frame and therefore renders above
            -- regions on the box. Lift our independent cooldown above its
            -- opaque fill once the button's actual level is known.
            pcall(function()
                -- Above the name layer (+5): the countdown is short-lived and
                -- action-critical, so its outlined number wins the overlap.
                box.dispelCooldown:SetFrameLevel(b:GetFrameLevel() + 7)
            end)
        end
        if box.movementCooldowns then
            box.movementFrameLevel = b:GetFrameLevel() + 9
            for index, cooldown in ipairs(box.movementCooldowns) do
                pcall(function()
                    -- These sit above the native movement fill but draw only
                    -- their moving edges, one colour for each chosen action.
                    cooldown:SetFrameLevel(b:GetFrameLevel() + 9 + index)
                end)
            end
        elseif box.movementCooldown then
            box.movementFrameLevel = b:GetFrameLevel() + 9
            pcall(function() box.movementCooldown:SetFrameLevel(b:GetFrameLevel() + 10) end)
        end

        -- Fill: created HERE, as a child of the button. The engine tints it by
        -- dispel type and owns its visibility from AddDispelTypeTexture onward.
        if not b.salveFill then
            b.salveFill = b:CreateTexture(nil, "ARTWORK")
            b.salveFill:SetAllPoints(b)
            b.salveFill:SetColorTexture(1, 1, 1, 1)
        end

        -- This is a distinct, sizeable badge. Blizzard assigns its Magic,
        -- Curse, Disease or Poison asset privately; Salve only sets geometry
        -- while the aura button is being initialized.
        local showDispelTypeIcon = ns.db and ns.db.showDispelTypeIcon ~= false
        if showDispelTypeIcon then
            if not b.salveDispelTypeIcon then
                b.salveDispelTypeIcon = b:CreateTexture(nil, "OVERLAY")
            end
            b.salveDispelTypeIcon:ClearAllPoints()
            local position = dispelIconPosition()
            b.salveDispelTypeIcon:SetPoint(position, b, position, 0, 0)
            b.salveDispelTypeIcon:SetSize(dispelIconSize(), dispelIconSize())
        end

        if b.AddDispelTypeTexture then
            local ok, err = pcall(function()
                if b.ClearDispelTypeTextures then b:ClearDispelTypeTextures() end
                b:AddDispelTypeTexture(b.salveFill, {
                    style = dispelTextureStyle(),
                    showWhenHarmful = true,
                    showWhenHelpful = false,
                    -- The fill is colour-only. The separate, configurable
                    -- badge below is the sole dispel-type glyph.
                    showIcon = false,
                })
                if showDispelTypeIcon then
                    b:AddDispelTypeTexture(b.salveDispelTypeIcon, {
                        style = dispelIconStyle(),
                        showWhenHarmful = true,
                        showWhenHelpful = false,
                    })
                end
            end)
            if not ok then box.salveVisualBindFailure = tostring(err) end
        else
            box.salveVisualBindFailure = "aura button has no AddDispelTypeTexture method"
        end

        -- Stack count, likewise engine-written.
        -- ☠ Pass an EMPTY options table and never a formatter: a Lua formatter
        --   running on a secret count throws inside the engine's dirty pass,
        --   where it cannot be caught.
        if ns.db.showStacks and b.SetApplicationCount then
            if not b.salveStack then
                b.salveStack = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
                b.salveStack:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 0)
            end
            pcall(b.SetApplicationCount, b, b.salveStack, {})
        end

        -- Click hint. The engine picks the letter from the debuff's type, which
        -- is secret in combat, so every type needs an entry: one left out would
        -- draw Blizzard's own type symbol instead.
        local letters = clickCueLetters()
        if letters and b.SetDispelTypeText then
            local ok, err = pcall(function()
                local text = b.salveClickCue
                if not text then
                    text = b:CreateFontString(nil, "OVERLAY")
                    b.salveClickCue = text
                end
                Binding.StyleClickCue(text, b)
                local map = { None = "" }
                for _, dispelType in ipairs(ns.DISPEL_TYPES or {}) do
                    map[dispelType] = letters[dispelType] or ""
                end
                b:SetDispelTypeText(text, {
                    customDispelTextMap = map,
                    showWhenHarmful = true,
                    showWhenHelpful = false,
                })
            end)
            -- The hint is an extra. The cell still lights and clicks without it.
            if not ok then Binding.clickCueFailure = tostring(err) end
        end


        if not box.salveVisualBindFailure then
            Binding.boundCount = Binding.boundCount + 1
        end
    end
end

-- The engine shows and hides this whole button. Build the art once, before
-- the button is sealed, and let the previews use the same artwork.
function Binding.CreateCrowdControlGlow(frame, sparkle)
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local edge = frame:CreateTexture(nil, "OVERLAY")
        edge:SetColorTexture(1, 0.79, 0.15, 1)
        if side == "TOP" or side == "BOTTOM" then
            edge:SetPoint(side .. "LEFT", frame, side .. "LEFT")
            edge:SetPoint(side .. "RIGHT", frame, side .. "RIGHT")
            edge:SetHeight(2)
        else
            edge:SetPoint("TOP" .. side, frame, "TOP" .. side)
            edge:SetPoint("BOTTOM" .. side, frame, "BOTTOM" .. side)
            edge:SetWidth(2)
        end
    end

    if not sparkle then return end
    local stars = {}
    for i, corner in ipairs({ "TOPLEFT", "BOTTOMRIGHT", "TOPRIGHT", "BOTTOMLEFT" }) do
        local star = frame:CreateTexture(nil, "OVERLAY", nil, 1)
        stars[i] = star
        star:SetAtlas("AftLevelup-WhiteStarBurst")
        star:SetBlendMode("ADD")
        star:SetPoint("CENTER", frame, corner)
        star:SetSize(12, 12)
        local twinkle = star:CreateAnimationGroup()
        twinkle:SetLooping("REPEAT")
        local flash = twinkle:CreateAnimation("Alpha")
        flash:SetFromAlpha(0)
        flash:SetToAlpha(1)
        flash:SetDuration(0.16)
        flash:SetStartDelay((i - 1) * 0.4)
        local fade = twinkle:CreateAnimation("Alpha")
        fade:SetFromAlpha(1)
        fade:SetToAlpha(0)
        fade:SetDuration(0.24)
        fade:SetStartDelay((i - 1) * 0.4 + 0.16)
        fade:SetEndDelay((4 - i) * 0.4)
        twinkle:Play()
    end
    return stars
end

local function attachCrowdControl(container, box)
    local glow = container:AddAuraSlot("salveCrowdControl", ns.DISPELLABLE_FILTER .. "|CROWD_CONTROL", {
        initializeFrame = function(button)
            button:SetMouseClickEnabled(false)
            button:SetMouseMotionEnabled(false)
            button:SetSize(box:GetWidth(), box:GetHeight())
            Binding.CreateCrowdControlGlow(button, ns.db.showCrowdControlSparkles ~= false)
        end,
    })
    glow:SetAllPoints(box)
end

-- An L or R has most of its ink on the left of its own box, about 7% of its
-- height in the game's font, so centring the box leaves it looking off. The
-- engine picks the letter, so this only applies when they're all L or R.
local function centreNudge()
    for _, letter in pairs(clickCueLetters() or {}) do
        if letter ~= "" and letter ~= "L" and letter ~= "R" then return 0 end
    end
    return math.floor(clickCueSize() * 0.07 + 0.5)
end

-- Shared with the preview, so both draw the letter the same way.
function Binding.StyleClickCue(text, owner)
    local position = ns.db and ns.db.clickCuePosition or "TOPRIGHT"
    local x = position:find("LEFT") and 1 or position:find("RIGHT") and -1 or centreNudge()
    local y = position:find("TOP") and -1 or position:find("BOTTOM") and 1 or 0
    text:ClearAllPoints()
    text:SetPoint(position, owner, position, x, y)
    text:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", clickCueSize(), "OUTLINE")
    text:SetTextColor(1, 1, 1)
end

-- ── Attaching one box ──────────────────────────────────────────────────────

function Binding:Container(box)
    if box.auraContainer then return box.auraContainer end

    ensureAuraContainerLoaded()
    local ok, c = pcall(CreateFrame, "AuraContainer", nil, box,
        "CustomAuraContainerTemplate")
    if not ok or not c then return nil end

    c:SetAllPoints(box)
    box.auraContainer = c
    return c
end

function Binding:Attach(box, unit)
    local caps = probe()
    -- usable, not just `container`: a client with AddAuraSlot but no SetUnit or
    -- SetEnabled would otherwise attach and silently never light up.
    if not caps.usable then return false end
    -- Creating or enabling a container while combat-locked OR while an
    -- encounter remains active is a hard error, not a pcall. Blizzard may
    -- briefly report no combat lockdown between encounter phases while secret
    -- aura restrictions still reject a replacement container. Preserve an
    -- already-working attachment if a caller reaches us in that window.
    local unsafe = ns.StructuralChangesUnsafe and ns.StructuralChangesUnsafe()
        or (not ns.StructuralChangesUnsafe and InCombatLockdown())
    if unsafe then
        return box.auraContainer ~= nil and box.boundSig ~= nil
    end

    -- ── Slot identity ─────────────────────────────────────────────────────
    -- Everything BAKED INTO the slot at creation time, and nothing else.
    --
    -- ☠ THE UNIT IS DELIBERATELY NOT IN HERE. A unit change is a RETARGET --
    --   SetUnit works in place on a live container -- so rebuilding the slot
    --   for one would throw away a perfectly good frame tree on every roster
    --   change. That matters more than it looks: WoW frames have no destructor,
    --   so a discarded container and its engine-created children survive until
    --   /reload. A raid with people joining and leaving would allocate a new
    --   tree per change, forever.
    --
    -- ☠ THE BOX SIZE *IS* IN HERE. The engine button is sized inside
    --   initializeFrame and can never be resized afterwards (writes are refused
    --   once that window closes), so a width or height change genuinely does
    --   need a new slot. Leaving it out left resized boxes with an engine
    --   button still at the old dimensions.
    local sig = table.concat({
        tostring(ns.db.showStacks), ns.db.boxWidth, ns.db.boxHeight,
        tostring(ns.db.showDispelTypeIcon ~= false),
        tostring(ns.db.showCrowdControlSparkles ~= false),
        dispelIconSize(), dispelIconPosition(),
        dispelTypeSignature(),
        clickCueSignature(),
    }, "|")

    -- Fast path: same slot, possibly a different unit, possibly parked.
    if box.boundSig == sig and box.auraContainer then
        local c = box.auraContainer

        if box.boundUnit ~= unit and caps.methods.SetUnit then
            if not pcall(c.SetUnit, c, unit) then
                self:Detach(box)
                return false
            end
            box.boundUnit = unit
        end

        -- Coming back from a park. Re-enabling is what re-registers the
        -- container for aura events, so it is as load-bearing here as it is on
        -- the build path.
        if box.parked then
            if not pcall(c.SetEnabled, c, true) then
                self:Detach(box)
                return false
            end
            box.parked = nil
        end

        if caps.methods.UpdateAllAuras then pcall(c.UpdateAllAuras, c) end
        return true
    end

    -- ── Slot signature changed ────────────────────────────────────────────
    --
    -- A new slot needs a new container: AddAuraSlot appends, so re-registering
    -- on a live one would leave the old slot bound and accumulate another each
    -- time. But the client never destroys frames, so simply dropping the old
    -- container strands it and everything the engine built under it until
    -- /reload -- and a settings change touches EVERY box at once.
    --
    -- So retire it into a per-box cache keyed by its signature instead. Flipping
    -- box size back and forth, or toggling stack counts off and on, then reuses
    -- what is already there. The cost becomes one container per DISTINCT
    -- configuration a box has ever held, rather than one per change.
    box.containerCache = box.containerCache or {}

    -- Keep the currently working container as a transactional fallback. A
    -- replacement can be rejected transiently while aura secrecy is settling;
    -- destroying the old attachment first made one failed upgrade turn every
    -- cell permanently dark. The candidate becomes authoritative only after
    -- its slot is fully built, anchored and enabled.
    local fallbackContainer = box.auraContainer
    local fallbackSig = box.boundSig
    local fallbackUnit = box.boundUnit

    if box.auraContainer and box.boundSig then
        self:Park(box)
        box.containerCache[box.boundSig] = box.auraContainer
        box.auraContainer = nil
    end

    local function restoreFallback(failure)
        if box.auraContainer and box.auraContainer ~= fallbackContainer then
            self:Detach(box)
        end
        box.containerCache[sig] = nil

        if not fallbackContainer or not fallbackSig then
            self.lastFailure = failure
            return false
        end

        box.containerCache[fallbackSig] = nil
        box.auraContainer = fallbackContainer
        box.boundSig = fallbackSig
        box.boundUnit = nil
        box.parked = true

        local unitOK = not caps.methods.SetUnit
            or pcall(fallbackContainer.SetUnit, fallbackContainer, unit or fallbackUnit)
        local enabledOK = unitOK and (not caps.methods.SetEnabled
            or pcall(fallbackContainer.SetEnabled, fallbackContainer, true))
        if not enabledOK then
            self:Detach(box)
            self.lastFailure = failure
            return false
        end

        box.boundUnit = unit or fallbackUnit
        box.parked = nil
        if caps.methods.UpdateAllAuras then
            pcall(fallbackContainer.UpdateAllAuras, fallbackContainer)
        end
        self.lastFailure = tostring(failure) .. "; previous binding preserved"
        return true
    end

    local cached = box.containerCache[sig]
    if cached then
        box.auraContainer = cached
        box.parked = true
        box.boundSig = sig
        box.boundUnit = nil
        local unitOK = not caps.methods.SetUnit or pcall(cached.SetUnit, cached, unit)
        local enabledOK = unitOK and (not caps.methods.SetEnabled
            or pcall(cached.SetEnabled, cached, true))
        if not enabledOK then
            return restoreFallback("cached aura container could not be re-enabled")
        end
        box.containerCache[sig] = nil
        box.boundUnit = unit
        box.parked = nil
        if caps.methods.UpdateAllAuras then pcall(cached.UpdateAllAuras, cached) end
        return true
    end

    local c = self:Container(box)
    if not c then return restoreFallback("AuraContainer could not be created") end

    -- ☠ EVERY STEP BELOW IS CHECKED. Ignoring a pcall result here and caching
    --   boundSig anyway left a container with no unit, or never registered for
    --   aura events, that no later rebuild would ever retry -- one member
    --   permanently unlit, silently, with the fast path above hiding it. That is
    --   the exact shape a changed or partially-supported API would take.
    -- Retail's template needs the unit before the slot is declared. Camelot
    -- leaves UNIT_AURA unregistered in that order, so its explicitly selected
    -- TOC reverses only these two calls. The shared API surface cannot tell us
    -- which semantics it implements.
    if not ns.isCamelot and caps.methods.SetUnit and not pcall(c.SetUnit, c, unit) then
        return restoreFallback("AuraContainer rejected SetUnit")
    end

    box.salveVisualBindFailure = nil
    -- Keep this exactly to Blizzard's by-me filter, the same normal-dispel
    -- path used by Danders. Spell-ID filters are identity-gated and silently
    -- inert for harmful auras on friendly group frames.
    local slotOK, slot = pcall(c.AddAuraSlot, c, SLOT_KEY, ns.DISPELLABLE_FILTER, {
        initializeFrame = initializeFrame(box),
    })
    if not slotOK or not slot or box.salveVisualBindFailure then
        self.lastFailure = box.salveVisualBindFailure
            or (slotOK and "AddAuraSlot returned no button" or tostring(slot))
        return restoreFallback(self.lastFailure)
    end

    -- AddAuraSlot creates the button but does not place an overlay slot for the
    -- addon. Danders' working overlay path explicitly anchors the returned
    -- button to its owner frame. Merely sizing it in initializeFrame leaves its
    -- bound texture with no guaranteed position over Salve's visible box.
    if not slot.SetAllPoints or not pcall(slot.SetAllPoints, slot, box) then
        self.lastFailure = "AddAuraSlot button could not be anchored to its box"
        return restoreFallback(self.lastFailure)
    end

    -- A second slot can light up even if the normal slot picked a slow.
    -- A client rejecting the extra filter must still get the original prompt.
    local glowOK, glowError = pcall(attachCrowdControl, c, box)
    if not glowOK then self.crowdControlFailure = tostring(glowError) end

    -- Camelot evaluates event registration against the declared slot content,
    -- so bind only after the slot is complete. Retail already bound above.
    if ns.isCamelot and caps.methods.SetUnit and not pcall(c.SetUnit, c, unit) then
        return restoreFallback("AuraContainer rejected SetUnit")
    end

    -- Do not declare a movement slot. Its only selector is includeSpellIDs,
    -- which the client silently ignores for harmful auras on friendly frames.
    -- A broad HARMFUL fallback would make every bleed and ground effect look
    -- Freedom-removable. Until Blizzard permits a strict spell-ID match here,
    -- fail dark and retain the curated native movement sounds as the warning.
    self.lastMovementFailure = "movement cell warning disabled: spell-ID filtering is identity-gated"

    -- Enable after the slot and unit are ready so the engine starts from a
    -- complete binding.
    if caps.methods.SetEnabled and not pcall(c.SetEnabled, c, true) then
        return restoreFallback("AuraContainer rejected SetEnabled")
    end

    box.boundUnit = unit
    box.boundSig  = sig
    Binding.containersBuilt = (Binding.containersBuilt or 0) + 1

    if caps.methods.UpdateAllAuras then
        pcall(c.UpdateAllAuras, c)
    end

    return true
end

-- ── Parking ────────────────────────────────────────────────────────────────
--
-- What a box does when the group shrinks. NOT Detach.
--
-- ☠ WoW frames have no destructor. Dropping a container's last reference does
--   not reclaim it or its engine-created children until /reload. Leaving a raid
--   for a party would discard 35 frame trees; rejoining would build 35 more,
--   and every transition for the rest of the session adds another set.
--
-- So a surplus box keeps its container and slot and merely stops listening.
-- Coming back is then the retarget fast path above: SetUnit, re-enable, done.
function Binding:Park(box)
    local c = box.auraContainer
    if not c then return end

    pcall(function()
        if c.SetEnabled then c:SetEnabled(false) end
    end)

    box.parked    = true
    box.boundUnit = nil
end

-- Real teardown. Only for a container that failed to build correctly -- a
-- healthy one is parked, never detached.
function Binding:Detach(box)
    -- ☠ Not a Hide(): the engine owns Shown on everything it bound. Disabling
    --   and dropping the container is the only clean way to stop it.
    if box.auraContainer then
        pcall(function()
            if box.auraContainer.SetEnabled then box.auraContainer:SetEnabled(false) end
        end)
        box.auraContainer:SetParent(nil)
        box.auraContainer = nil
    end
    box.boundUnit = nil
    box.boundSig  = nil
    box.parked    = nil
end
