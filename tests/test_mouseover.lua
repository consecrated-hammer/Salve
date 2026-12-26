-- Mouseover dispel keys: the macro each hidden button holds.
local wow = dofile("tests/hammercore/wow.lua")
wow.Install()

local function equal(actual, expected, label)
    if actual ~= expected then
        error(("%s: expected %s, got %s"):format(label, tostring(expected), tostring(actual)))
    end
end

local locked = false
InCombatLockdown = function() return locked end
local ns = { db = { mouseoverFallback = "NONE" }, CanDispel = function() return true end,
    spellName = "Cleanse", secondaryName = "Cleanse Toxins" }
assert(loadfile("Features/Mouseover.lua"))("Salve", ns)
local M = ns.Mouseover
local primary, secondary = _G.SalveMouseoverPrimary, _G.SalveMouseoverSecondary

equal(primary:GetAttribute("type"), "macro", "macro button")
equal(primary:GetAttribute("useOnKeyDown"), true, "fires once on key down")
M:Update()
equal(primary:GetAttribute("macrotext"), "/cast [@mouseover,help,nodead] Cleanse", "primary macro")
equal(secondary:GetAttribute("macrotext"), "/cast [@mouseover,help,nodead] Cleanse Toxins", "secondary macro")

ns.db.mouseoverFallback = "TARGET"
M:Update()
equal(primary:GetAttribute("macrotext"), "/cast [@mouseover,help,nodead][@target,help,nodead] Cleanse", "target fallback")
ns.db.mouseoverFallback = "PLAYER"
M:Update()
equal(primary:GetAttribute("macrotext"), "/cast [@mouseover,help,nodead][@player] Cleanse", "self fallback")

ns.secondaryName = "Cleanse"
M:Update()
equal(secondary:GetAttribute("macrotext"), nil, "no second key when there's one dispel")

locked = true
ns.spellName = "Purify"
equal(M:Update(), false, "never rewritten in combat")
equal(primary:GetAttribute("macrotext"), "/cast [@mouseover,help,nodead][@player] Cleanse", "keeps the old macro")
locked = false

ns.CanDispel = function() return false end
M:Update()
equal(primary:GetAttribute("macrotext"), nil, "nothing to cast without a dispel")

-- Only the individual commands are offered, on both clients.
for _, forever in ipairs({ false, true }) do
    ns.isCamelot = forever
    ns.CanDispel = function() return true end
    ns.spellName, ns.secondaryName = "Cure Poison", "Remove Curse"
    ns.db.mouseoverFallback = "TARGET"
    InCombatLockdown = function() return false end
    M:Update()
    equal(primary:GetAttribute("macrotext"), "/cast [@mouseover,help,nodead][@target,help,nodead] Cure Poison", "individual poison key")
    equal(secondary:GetAttribute("macrotext"), "/cast [@mouseover,help,nodead][@target,help,nodead] Remove Curse", "individual curse key")
    equal(M.BINDINGS.BOTH, nil, "combined command not offered")
    equal(M.BUTTONS.BOTH, nil, "combined secure button not offered")
    equal(_G.SalveMouseoverBoth, nil, "no new combined secure button created")
    equal(M:BoundKey("BOTH"), nil, "retired command lookup harmless")
    equal(#M:DiagnosticLines(), 2, "diagnostics only describe individual dispels")
end

-- Ranked Forever spells are named with their rank once the client has it.
do
    ns.isCamelot, ns.db.mouseoverFallback = true, "NONE"
    ns.DISPEL_TYPES = { "Magic", "Curse", "Disease", "Poison" }
    -- Loading Dispel.lua clears the detected spells, so set them after it.
    assert(loadfile("Features/Dispel.lua"))("Salve", ns)
    ns.spellID, ns.spellName, ns.secondaryID, ns.secondaryName = 988, "Magiebannung", nil, nil
    ns.knownDispels = { { id = 988, name = "Magiebannung", cures = { Magic = true }, aliases = { 527, 988 } } }
    local subtext, requested = "", nil
    C_Spell = {
        GetSpellSubtext = function(id) return id == 988 and subtext or "" end,
        RequestLoadSpellData = function(id) requested = id end,
    }
    M:Update()
    equal(primary:GetAttribute("macrotext"), "/cast [@mouseover,help,nodead] Magiebannung", "bare name until the rank loads")
    equal(requested, 988, "the rank text is asked for")
    subtext = "Rang 2"
    M:SpellTextLoaded(12345)
    equal(primary:GetAttribute("macrotext"), "/cast [@mouseover,help,nodead] Magiebannung", "another spell's text changes nothing")
    locked = true
    InCombatLockdown = function() return locked end
    M:SpellTextLoaded(988)
    equal(primary:GetAttribute("macrotext"), "/cast [@mouseover,help,nodead] Magiebannung", "never rewritten in combat")
    locked = false
    M:FlushPending()
    equal(primary:GetAttribute("macrotext"), "/cast [@mouseover,help,nodead] Magiebannung(Rang 2)", "then the exact rank")
    equal(ns.CastByID(988), 988, "cells cast a ranked spell by ID")
    ns.isCamelot = false
    equal(ns.CastByID(988), nil, "Retail keeps casting by name")
    M:Update()
    equal(primary:GetAttribute("macrotext"), "/cast [@mouseover,help,nodead] Magiebannung", "and its macros keep the name")
end
print("mouseover tests passed")
