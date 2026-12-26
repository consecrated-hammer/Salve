local addonName, ns = ...

-- ============================================================
-- Click bindings
-- ============================================================
-- Which button casts which dispel. Any mouse button, with any combination of
-- Shift / Ctrl / Alt, so mouse 4 or shift-right are as ordinary as left click.
--
-- ☠ MOUSE BUTTONS ONLY, AND THAT IS NOT AN OVERSIGHT. A secure action button
--   takes its orders from attributes keyed by mouse button ("type1", "spell1",
--   "shift-type2"...). A KEYBOARD key cannot be routed to "whichever box the
--   cursor happens to be over" -- that needs a mouseover macro, which is a
--   different mechanism entirely and belongs to the unit under the pointer
--   rather than to this panel.
--
-- ☠ EVERY ATTRIBUTE WRITE IS OUT OF COMBAT. Callers gate on InCombatLockdown.

ns.Bindings = {}
local Bindings = ns.Bindings

-- Auto-resolution roles, so a binding survives a specialisation change: the
-- spell it casts is looked up fresh rather than frozen at the time you set it.
ns.ROLE_PRIMARY   = "PRIMARY"
ns.ROLE_SECONDARY = "SECONDARY"

ns.defaultBindings = {
    { key = "BUTTON1", role = ns.ROLE_PRIMARY },
}

function Bindings:Defaults()
    local list = ns.defaultBindings
    -- A secondary click is useful only when the specialisation genuinely has
    -- a different second dispel. Falling back to the primary spell produced
    -- two rows that both cast Cleanse and implied an ability choice that did
    -- not exist.
    if ns.secondaryName and ns.secondaryName ~= ns.spellName then
        return {
            list[1],
            { key = "BUTTON2", role = ns.ROLE_SECONDARY },
        }
    end
    -- With only one dispel, right-click becomes the first explicitly enabled
    -- movement removal. No candidate is armed until the player binds it.
    local enabled = ns.db and ns.db.escapes or {}
    for _, spell in ipairs(ns.knownEscapes or {}) do
        if enabled[spell.id] then
            return {
                list[1],
                { key = "BUTTON2", spell = spell.id },
            }
        end
    end
    return list
end

-- ── Key strings ────────────────────────────────────────────────────────────

local BUTTON_LABEL = {
    BUTTON1 = "Left click", BUTTON2 = "Right click", BUTTON3 = "Middle click",
    BUTTON4 = "Mouse 4",    BUTTON5 = "Mouse 5",
}

-- "SHIFT-BUTTON2" -> "Shift + Right click"
function Bindings:Label(key)
    if not key then return "unbound" end
    local mods, button = key:match("^(.-)(BUTTON%d+)$")
    if not button then return key end

    local parts = {}
    for _, m in ipairs({ "ALT", "CTRL", "SHIFT" }) do
        if mods:find(m) then
            parts[#parts + 1] = m:sub(1, 1) .. m:sub(2):lower()
        end
    end
    parts[#parts + 1] = BUTTON_LABEL[button] or button
    return table.concat(parts, " + ")
end

-- Builds the canonical key string from a captured mouse button plus whatever
-- modifiers were held. Order is fixed so two captures of the same combination
-- always produce the same string.
function Bindings:Capture(button)
    local n = button and button:match("^Button(%d+)$")
    if button == "LeftButton"   then n = "1" end
    if button == "RightButton"  then n = "2" end
    if button == "MiddleButton" then n = "3" end
    if not n then return nil end

    local prefix = ""
    if IsAltKeyDown()     then prefix = prefix .. "ALT-"   end
    if IsControlKeyDown() then prefix = prefix .. "CTRL-"  end
    if IsShiftKeyDown()   then prefix = prefix .. "SHIFT-" end

    return prefix .. "BUTTON" .. n
end

-- Splits a key string into the secure-attribute prefix and button number.
-- WoW expects modifiers lowercase and in alt-ctrl-shift order.
local function attributeParts(key)
    -- ☠ %d+, not %d. Gaming mice go well past button 9, and Capture happily
    --   records BUTTON10 -- a single-digit pattern then failed to match, so the
    --   binding saved, displayed, and never cast anything.
    local mods, button = key:match("^(.-)BUTTON(%d+)$")
    if not button then return nil end

    local prefix = ""
    if mods:find("ALT")   then prefix = prefix .. "alt-"   end
    if mods:find("CTRL")  then prefix = prefix .. "ctrl-"  end
    if mods:find("SHIFT") then prefix = prefix .. "shift-" end

    return prefix, button
end

-- ── Resolution ─────────────────────────────────────────────────────────────

local function knownSpell(spellID)
    for _, s in ipairs(ns.PersonalDispel and ns.PersonalDispel.spells or {}) do
        if s.id == spellID then return s, "PERSONAL" end
    end
    for _, s in ipairs(ns.knownDispels or {}) do
        if s.id == spellID then return s, "DISPEL" end
        for _, alias in ipairs(s.aliases or {}) do
            if alias == spellID then return s, "DISPEL" end
        end
    end
    for _, s in ipairs(ns.knownEscapes or {}) do
        if s.id == spellID then return s, "ESCAPE" end
    end
end

local function spellFor(entry)
    if entry.role == "BOTH" or entry.spell == "BOTH" then return nil end
    if entry.role == ns.ROLE_PRIMARY then
        return ns.spellName, ns.spellID, "DISPEL"
    elseif entry.role == ns.ROLE_SECONDARY then
        if ns.secondaryName then
            return ns.secondaryName, ns.secondaryID, "DISPEL"
        end
        return ns.spellName, ns.spellID, "DISPEL"
    elseif entry.spell then
        local spell, kind = knownSpell(entry.spell)
        if not spell then return nil end
        -- An escape checkbox controls both the movement overlay and whether its
        -- click action is armed. A stale saved binding must never silently cast
        -- a spell the player has explicitly disabled.
        if kind == "ESCAPE"
            and not (ns.db and ns.db.escapes and ns.db.escapes[spell.id]) then
            return nil
        end
        return spell.name, spell.id, kind
    end
end

-- Whether an entry does anything right now. One that does nothing doesn't
-- hold on to its chord.
local function armed(entry)
    return spellFor(entry) ~= nil
end

-- One id per individual spell action.
function Bindings:ActionID(entry)
    return self:SpellID(entry)
end

function Bindings:SpellID(entry)
    if entry.role == "BOTH" or entry.spell == "BOTH" then return nil end
    if entry.role == ns.ROLE_PRIMARY then return ns.spellID end
    if entry.role == ns.ROLE_SECONDARY then return ns.secondaryID or ns.spellID end
    local spell = knownSpell(entry.spell)
    return spell and spell.id or entry.spell
end

function Bindings:KeysForSpell(spellID)
    local keys = {}
    for _, entry in ipairs(self:List()) do
        if self:SpellID(entry) == spellID and entry.key then
            keys[#keys + 1] = entry.key
        end
    end
    return keys
end

function Bindings:FirstKeyForSpell(spellID)
    return self:KeysForSpell(spellID)[1]
end

-- One row in Options owns one action. Rebinding replaces every old chord for
-- that spell, which keeps the page truthful instead of hiding duplicate
-- bindings behind a single button.
-- replace: take the chord from whatever has it. Without it, a chord another
-- armed spell owns is refused (third return "conflict"), so nothing moves
-- without the player saying so.
function Bindings:SetSpellBinding(spellID, key, replace)
    if type(spellID) ~= "number" or not attributeParts(key or "") then
        return false, "invalid mouse binding"
    end

    local list = self:Materialise()
    for _, entry in ipairs(list) do
        if entry.key == key and self:ActionID(entry) ~= spellID then
            -- A disabled escape or stale spell entry deliberately resolves to
            -- no action. It must not reserve a mouse chord: otherwise a
            -- player cannot bind an enabled movement removal to (for example)
            -- right click while an old, disabled escape still owns that key.
            if armed(entry) and not replace then
                local what = self:Describe(entry)
                return false, self:Label(key) .. " is already assigned to " .. what, "conflict"
            end
        end
    end

    local kept = {}
    for _, entry in ipairs(list) do
        local replacesThisSpell = self:ActionID(entry) == spellID
        local takesChord = entry.key == key and (replace or not armed(entry))
        if not replacesThisSpell and not takesChord then kept[#kept + 1] = entry end
    end

    local replacement = { key = key, spell = spellID }
    if spellID == ns.spellID then
        replacement.spell = nil
        replacement.role = ns.ROLE_PRIMARY
    elseif spellID == ns.secondaryID then
        replacement.spell = nil
        replacement.role = ns.ROLE_SECONDARY
    end
    kept[#kept + 1] = replacement
    ns.db.bindings = kept
    ns.db.bindingsCustom = true
    return true
end

function Bindings:ClearSpellBinding(spellID)
    local found = false
    for _, entry in ipairs(self:List()) do
        if self:ActionID(entry) == spellID then
            found = true
            break
        end
    end
    -- Do not turn automatic defaults into a frozen custom list merely because
    -- an unrelated, currently unbound action was disabled in the options.
    if not found then return false end

    local kept = {}
    for _, entry in ipairs(self:Materialise()) do
        if self:ActionID(entry) ~= spellID then kept[#kept + 1] = entry end
    end
    ns.db.bindings = kept
    ns.db.bindingsCustom = true
    return true
end

function Bindings:List()
    local list = ns.db and ns.db.bindings
    if not (ns.db and ns.db.bindingsCustom) and (not list or #list == 0) then return self:Defaults() end
    local visible = {}
    for _, entry in ipairs(list or {}) do
        if entry.role ~= "BOTH" and entry.spell ~= "BOTH" then visible[#visible + 1] = entry end
    end
    return visible
end

-- Only this retired command is touched. Binding sets are cleaned when loaded;
-- no account/character-set switch is forced, and no replacement cure is chosen.
local RETIRED_MOUSEOVER = "CLICK SalveMouseoverBoth:LeftButton"
local BINDING_EDITORS = { "KeyBindingFrame", "KeyBindingsFrame", "SettingsPanel" }
local function editingBlizzardBindings(self)
    for _, name in ipairs(BINDING_EDITORS) do
        local panel = _G[name]
        if panel and panel.IsShown and panel:IsShown() then
            self.retirementEditorHooks = self.retirementEditorHooks or {}
            if panel.HookScript and not self.retirementEditorHooks[panel] then
                panel:HookScript("OnHide", function()
                    if not self.retireCombinedPending or self.retirementCloseQueued then return end
                    -- Cancel/Discard can restore bindings after Hide returns. Do
                    -- not let its UPDATE_BINDINGS event save the in-flight edit.
                    if C_Timer and C_Timer.After then
                        self.retirementCloseQueued = true
                        C_Timer.After(0, function()
                            self.retirementCloseQueued = nil
                            self:RetireCombined()
                        end)
                    end
                end)
                self.retirementEditorHooks[panel] = true
            end
            return true
        end
    end
    return false
end

function Bindings:RetireCombined()
    if not ns.db or self.retiringCombined then return false end
    if self.retirementCloseQueued then self.retireCombinedPending = true; return false end
    self.retiringCombined = true
    local ok, complete = pcall(function()
        if (InCombatLockdown and InCombatLockdown()) or editingBlizzardBindings(self) then
            self.retireCombinedPending = true
            return false
        end
        local removedGrid = ns.retiredCombinedGrid == true
        local kept = {}
        for _, entry in ipairs(ns.db.bindings or {}) do
            if type(entry) == "table" and (entry.role == "BOTH" or entry.spell == "BOTH") then removedGrid = true
            else kept[#kept + 1] = entry end
        end
        if removedGrid then
            ns.db.bindings, ns.db.bindingsCustom = kept, true
            ns.db.combinedDispelNoticePending = true
            self.retirementRebuildPending = true
        end
        ns.retiredCombinedGrid = nil
        local bindingSet = GetCurrentBindingSet and GetCurrentBindingSet() or 1
        self.retirementPendingSaves = self.retirementPendingSaves or {}
        local attempted = {}
        if GetBindingKey and SetBinding then
            while true do
                local progressed = false
                for _, key in ipairs({ GetBindingKey(RETIRED_MOUSEOVER) }) do
                    if not attempted[key] then
                        attempted[key] = true
                        -- Re-check ownership, and remember intent before calling
                        -- the engine: it may change the key and then raise an error.
                        if not GetBindingAction or GetBindingAction(key) == RETIRED_MOUSEOVER then
                            local alreadyPending = self.retirementPendingSaves[bindingSet]
                            self.retirementPendingSaves[bindingSet] = true
                            ns.db.combinedDispelNoticePending = true
                            if SetBinding(key) then progressed = true
                            elseif GetBindingAction and GetBindingAction(key) ~= RETIRED_MOUSEOVER then progressed = true
                            elseif not alreadyPending then self.retirementPendingSaves[bindingSet] = nil end
                        end
                    end
                end
                if not progressed then break end
            end
        end
        if self.retirementPendingSaves[bindingSet] and SaveBindings then
            local saved = SaveBindings(bindingSet)
            if saved == false then error("The game refused to save retired dispel bindings.", 0) end
            self.retirementPendingSaves[bindingSet] = nil
        end
        local remaining = GetBindingKey and GetBindingKey(RETIRED_MOUSEOVER) ~= nil or false
        self.retireCombinedPending = remaining or next(self.retirementPendingSaves) ~= nil
        -- Normally /reload removes this old frame. If it exists, leave it inert.
        local oldButton = _G.SalveMouseoverBoth
        if oldButton and self.retiredCombinedButton ~= oldButton then
            oldButton:SetAttribute("macrotext", nil)
            oldButton:SetAttribute("type", nil)
            self.retiredCombinedButton = oldButton
        end
        if not remaining and not self.retirementPendingSaves[bindingSet] and ns.db.combinedDispelNoticePending == true then
            if not self.combinedRemovalNotified and ns.Print then
                ns.Print("Combined dispel bindings were removed. Bind each dispel separately on Key Bindings.")
                self.combinedRemovalNotified = true
            end
            if self.combinedRemovalNotified then ns.db.combinedDispelNoticePending = nil end
        end
        if self.retirementRebuildPending and ns.RequestRebuild then
            ns.RequestRebuild()
            self.retirementRebuildPending = nil
        end
        return not self.retireCombinedPending
    end)
    self.retiringCombined = false -- release on every API or callback outcome
    if not ok then
        self.retireCombinedPending = true
        local message = "Salve combined dispel cleanup: " .. tostring(complete)
        if self.retirementLastError ~= message then
            self.retirementLastError = message
            local report = geterrorhandler and geterrorhandler()
            if report then pcall(report, message) end
        end
        return false, message
    end
    self.retirementLastError = nil
    return complete
end

-- Turns the shared defaults into the player's own editable copy. Call before
-- any edit.
--
-- ☠ COPY THE ENTRY TABLES, NOT JUST THE LIST. ns.defaultBindings is module
--   state shared by every character; editing a row in place would mutate it, and
--   since an empty list means "use the defaults", deleting your customisations
--   would then restore the mutated version rather than left-and-right click.
--   Written out here rather than relying on CopyTable's depth, which is a
--   Blizzard global whose behaviour is not ours to depend on.
function Bindings:Materialise()
    if ns.db.bindingsCustom then
        ns.db.bindings = ns.db.bindings or {}
        return ns.db.bindings
    end
    if ns.db.bindings and #ns.db.bindings > 0 then
        ns.db.bindingsCustom = true
        return ns.db.bindings
    end

    local copy = {}
    for i, entry in ipairs(self:Defaults()) do
        local e = {}
        for k, v in pairs(entry) do e[k] = v end
        copy[i] = e
    end

    ns.db.bindings = copy
    ns.db.bindingsCustom = true
    return copy
end

-- ── Click hints ────────────────────────────────────────────────────────────

local CUE_BUTTON = { ["1"] = "L", ["2"] = "R", ["3"] = "M" }

-- "SHIFT-BUTTON2" -> "sR"
function Bindings:ShortLabel(key)
    local mods, button = (key or ""):match("^(.-)BUTTON(%d+)$")
    if not button then return nil end
    return (mods:find("ALT") and "a" or "") .. (mods:find("CTRL") and "c" or "")
        .. (mods:find("SHIFT") and "s" or "") .. (CUE_BUTTON[button] or button)
end

-- Dispel type -> the click that cures it, with "" where no click does. Several
-- cures can share a type: primary first, then secondary, then any other, and
-- the plainest chord for that spell. Personal cures only work on your own cell,
-- so they never supply a letter.
function Bindings:CueLetters()
    local cures = {}
    for _, spell in ipairs(ns.knownDispels or {}) do cures[spell.id] = spell.cures end
    local letters, best = {}, {}
    for _, dispelType in ipairs(ns.DISPEL_TYPES or {}) do letters[dispelType] = "" end
    for _, entry in ipairs(self:List()) do
        local spell, spellID, kind
        if entry.action ~= "TARGET" and entry.action ~= "NONE" then
            spell, spellID, kind = spellFor(entry)
        end
        local label = spell and kind == "DISPEL" and self:ShortLabel(entry.key)
        if label then
            local rank = (spellID == ns.spellID and 0 or spellID == ns.secondaryID and 100 or 200) + #label
            for dispelType in pairs(cures[spellID] or {}) do
                if letters[dispelType] and rank < (best[dispelType] or math.huge) then
                    letters[dispelType], best[dispelType] = label, rank
                end
            end
        end
    end
    return letters
end

-- ── Applying ───────────────────────────────────────────────────────────────

function Bindings:Apply(box)
    -- ☠ Clear only what we previously wrote. Blanket-clearing every button and
    --   modifier combination would be 40 attribute pairs per box per rebuild --
    --   1600 in a full raid, for nothing.
    --
    -- ☠ RECORD THE FULL ATTRIBUTE NAMES, not a prefix-to-button map. Two
    --   bindings on different buttons share a prefix whenever neither uses a
    --   modifier -- which is exactly the default pair, left and right. Keying
    --   the record by prefix meant the second overwrote the first, so cleanup
    --   cleared button 2 twice and left button 1 installed: a binding you had
    --   deleted carried on casting.
    if box.appliedAttrs then
        for _, attr in ipairs(box.appliedAttrs) do
            box:SetAttribute(attr, nil)
        end
    end

    box.appliedAttrs = {}
    -- This map is only audit metadata. It mirrors the already-fixed secure
    -- actions so UI/Box can record a click without reading protected aura
    -- state or inspecting secure attributes during combat.
    box.clickAuditActions = {}

    local function set(attr, value)
        box:SetAttribute(attr, value)
        box.appliedAttrs[#box.appliedAttrs + 1] = attr
    end

    for _, entry in ipairs(self:List()) do
        local prefix, button = attributeParts(entry.key or "")
        if prefix and button then
            local typeAttr  = prefix .. "type" .. button
            local spellAttr = prefix .. "spell" .. button

            if entry.action == "TARGET" then
                set(typeAttr, "target")
                set(spellAttr, nil)
            elseif entry.action == "NONE" then
                set(typeAttr, nil)
                set(spellAttr, nil)
            else
                local spell, spellID, kind = spellFor(entry)
                if spell and (kind ~= "PERSONAL" or box.unit == "player") then
                    set(typeAttr, "spell")
                    -- A ranked spell goes in by ID; see ns.CastByID.
                    set(spellAttr, ns.CastByID and ns.CastByID(spellID) or spell)
                    if kind == "PERSONAL" then set(prefix .. "unit" .. button, "player") end
                    box.clickAuditActions[entry.key] = {
                        kind = kind,
                        spellID = spellID,
                        spellName = spell,
                    }
                end
            end
        end
    end
end

-- What a binding currently casts, for the options list.
function Bindings:Describe(entry, unit)
    if entry.action == "TARGET" then return "Target the unit", nil end
    if entry.action == "NONE"   then return "Do nothing", nil end

    local name, spellID, kind = spellFor(entry)
    if kind == "PERSONAL" and unit and not ns.PersonalDispel:IsPlayer(unit) then return nil end
    if not name then return "no dispel known", nil end

    local icon = spellID and C_Spell and C_Spell.GetSpellTexture
        and C_Spell.GetSpellTexture(spellID)

    local suffix = entry.role == ns.ROLE_PRIMARY and " (automatic)"
        or entry.role == ns.ROLE_SECONDARY and " (automatic)" or ""
    if kind == "PERSONAL" then suffix = " (self only)" end
    return name .. suffix, icon
end

-- True when spellID is one of this character's dispels. Used to decide whether
-- a cast should drive the cooldown sweep -- casting anything else must not,
-- or the swipe just tracks the global cooldown.
function Bindings:IsDispelSpell(spellID)
    if type(spellID) ~= "number" then return false end
    for _, s in ipairs(ns.knownDispels or {}) do
        if s.id == spellID then return true end
        for _, alias in ipairs(s.aliases or {}) do
            if alias == spellID then return true end
        end
    end
    return false
end
