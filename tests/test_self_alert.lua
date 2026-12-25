local function equal(actual, expected, label)
    if actual ~= expected then
        error(("%s: expected %s, got %s"):format(label, tostring(expected), tostring(actual)))
    end
end

local DEVOUR = 1272896
local emitted, registered, handler = {}, {}, nil
local SECRET = {}
issecretvalue = function(value) return value == SECRET end
CreateFrame = function()
    return {
        SetScript = function(_, _, callback) handler = callback end,
        RegisterEvent = function(_, event) error("unfiltered registration of " .. event) end,
        RegisterUnitEvent = function(_, event, unit) registered[event] = unit end,
        UnregisterEvent = function(_, event) registered[event] = nil end,
    }
end
UIErrorsFrame = { AddMessage = function(_, message) emitted[#emitted + 1] = message end }

local aura, hidden = nil, false
C_UnitAuras = { GetPlayerAuraBySpellID = function(spellID)
    equal(spellID, DEVOUR, "only the reviewed debuff is looked up")
    -- The client returns nothing at all for an aura it hides.
    if hidden then return end
    return aura
end }
C_Secrets = { ShouldSpellAuraBeSecret = function() return hidden end }

local alerts = { [DEVOUR] = { name = "Xal'atath's Bargain: Devour" } }
local ns = {
    db = { selfDispelNotification = true },
    Sound = {
        Plain = function(value) if issecretvalue(value) then return nil end return value end,
        ActiveSelfDispelAlerts = function() return alerts end,
    },
}
assert(loadfile("Features/SelfAlert.lua"))("Salve", ns)
local function fire() handler(nil, "UNIT_AURA", "player") end

ns.SelfAlert:Update()
equal(registered.UNIT_AURA, "player", "listens to the player's own auras only")
equal(registered.COMBAT_LOG_EVENT_UNFILTERED, nil, "never asks for the combat log, which addons can't have")

fire()
equal(#emitted, 0, "no debuff, no message")
aura = { auraInstanceID = 7 }
fire()
equal(#emitted, 1, "the debuff landing shows one message")
equal(emitted[1], "|cffff3838Xal'atath's Bargain: Devour - DISPEL YOURSELF|r", "the message names the debuff")
fire()
equal(#emitted, 1, "other aura changes don't repeat it")
hidden = true
fire()
hidden = false
fire()
equal(#emitted, 1, "the client hiding the same debuff for a while doesn't repeat it")
aura = nil
fire()
aura = { auraInstanceID = 9 }
fire()
equal(#emitted, 2, "a fresh debuff shows a new message")

aura = nil
fire()
hidden, aura = true, { auraInstanceID = 11 }
fire()
equal(#emitted, 2, "a hidden debuff shows nothing and raises no error")
hidden, aura = false, SECRET
fire()
equal(#emitted, 2, "a secret result is never read")

aura = { auraInstanceID = 12 }
ns.db.selfDispelNotification = false
fire()
equal(#emitted, 2, "the setting switches it off")
ns.SelfAlert:Update()
equal(registered.UNIT_AURA, nil, "switched off, nothing is registered")

ns.db.selfDispelNotification = true
alerts = {}
ns.SelfAlert:Update()
equal(registered.UNIT_AURA, nil, "nothing is registered where no such debuff exists")

print("self-dispel alert tests passed")
