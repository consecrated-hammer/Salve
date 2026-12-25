local addonName, ns = ...

-- Self-only instructions for exceptional server-scripted dispels that have no
-- Blizzard dispel type. This is deliberately not a group-target detector or
-- cell highlight: it only tells the affected player to act for themself.
--
-- WoW doesn't let addons use the combat log, so this watches the player's own
-- auras. The client also hides most auras in combat and returns nothing for
-- them. The message then stays quiet, and Sound's native alert for the same
-- spell, which needs no reading, is the warning.

ns.SelfAlert = {}
local SelfAlert = ns.SelfAlert
local plain = ns.Sound.Plain

local frame = CreateFrame("Frame")
frame:SetScript("OnEvent", function() SelfAlert:Check() end)
SelfAlert.active = false
local announced = {} -- [spellID] = the aura instance already announced

local function show(message)
    -- Floating combat text is the preferred, low-noise delivery. UIErrorsFrame
    -- is retained only for UIs that do not expose the combat-text helper.
    if CombatText_AddMessage and CombatText_StandardScroll then
        pcall(CombatText_AddMessage, message, CombatText_StandardScroll,
            1, 0.22, 0.22, "crit")
        return
    end
    if UIErrorsFrame and UIErrorsFrame.AddMessage then
        pcall(UIErrorsFrame.AddMessage, UIErrorsFrame, message, 1, 0.22, 0.22)
    end
end

-- Missing and hidden both read as nothing, so ask which it is before
-- forgetting an aura that has already been announced.
local function isHidden(spellID)
    if not (C_Secrets and C_Secrets.ShouldSpellAuraBeSecret) then return false end
    local ok, hidden = pcall(C_Secrets.ShouldSpellAuraBeSecret, spellID)
    return not ok or plain(hidden) ~= false
end

function SelfAlert:Check()
    if not (ns.db and ns.db.selfDispelNotification) then return end
    if not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then return end
    for spellID, record in pairs(ns.Sound:ActiveSelfDispelAlerts()) do
        local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
        aura = ok and plain(aura) or nil
        if aura then
            local instance = plain(aura.auraInstanceID) or true
            if announced[spellID] ~= instance then
                announced[spellID] = instance
                show("|cffff3838" .. tostring(record.name or "DISPEL") .. " - DISPEL YOURSELF|r")
            end
        elseif announced[spellID] and not isHidden(spellID) then
            announced[spellID] = nil
        end
    end
end

-- Only listen in a scope with a reviewed self-only alert this character can
-- actually answer.
function SelfAlert:Update()
    local alerts = ns.Sound and ns.Sound.ActiveSelfDispelAlerts
        and ns.Sound:ActiveSelfDispelAlerts() or {}
    local shouldListen = ns.db and ns.db.selfDispelNotification and next(alerts) ~= nil or false
    if shouldListen == self.active then return end
    self.active = shouldListen
    announced = {}
    if shouldListen then
        frame:RegisterUnitEvent("UNIT_AURA", "player")
    else
        frame:UnregisterEvent("UNIT_AURA")
    end
end
