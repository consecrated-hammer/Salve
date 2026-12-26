local addonName, ns = ...

-- ============================================================
-- What to CAST. Not what to detect.
-- ============================================================
-- Detection is Blizzard's per-character dispellable classification. This file
-- works out which spell belongs on the secure button and which schools it can
-- cover.
--
-- ☠ THE CANDIDATE FILTER IS BROADER THAN ANY SINGLE SPELL. It covers everything the
--   character can remove across EVERY dispel they know. A Preservation Evoker
--   with Cauterizing Flame gets Curse and Disease boxes lit, and Naturalize
--   cannot touch either. Picking one spell and hoping meant the panel promised
--   dispels the button could not deliver -- lit boxes that fizzle.
--
-- So we resolve a PRIMARY (the broadest single dispel known) and, when the
-- class has a second spell covering schools the primary misses, a SECONDARY
-- bound to right click. Between them they cover everything the filter can
-- light, and the box's colour tells you which button you want.

local SPELLS = {
    PALADIN = {
        { id = 4987,   Magic = true, Poison = true, Disease = true },  -- Cleanse
        { id = 213644,               Poison = true, Disease = true },  -- Cleanse Toxins
    },
    PRIEST = {
        -- Improved Purify is a hidden passive, so it must be checked
        -- separately from the active spellbook entry for Purify.
        { id = 527,    Magic = true, upgrades = {
            { id = 390632, Disease = true },                          -- Improved Purify
        } },                                                           -- Purify
        { id = 213634,                              Disease = true },  -- Purify Disease
    },
    DRUID = {
        { id = 88423,  Magic = true, upgrades = {
            { id = 392378, Poison = true, Curse = true },              -- Improved Nature's Cure
        } },                                                           -- Nature's Cure
        -- WoW Forever teaches this early as its own spell. Keep it beside the
        -- modern replacement rather than assuming the Mainline action ID
        -- exists in the Camelot spellbook.
        { id = 8946,                 Poison = true },                  -- Cure Poison (Forever)
        { id = 2782,                 Poison = true, Curse = true },    -- Remove Corruption
    },
    SHAMAN = {
        { id = 77130,  Magic = true, upgrades = {
            { id = 383016,                Curse = true },              -- Improved Purify Spirit
        } },                                                           -- Purify Spirit
        { id = 51886,                               Curse = true },    -- Cleanse Spirit
    },
    MONK = {
        { id = 115450, Magic = true, upgrades = {
            { id = 388874, Poison = true, Disease = true },            -- Improved Detox
        } },                                                           -- Detox (Mistweaver)
        { id = 218164,               Poison = true, Disease = true },  -- Detox
    },
    EVOKER = {
        { id = 360823, Magic = true, Poison = true },                  -- Naturalize
        { id = 365585,               Poison = true },                  -- Expunge
        -- ☠ Cauterizing Flame is the reason this file resolves two spells.
        --   It is available alongside Naturalize, covers schools Naturalize
        --   cannot, and the engine filter counts it. `limited` keeps it OFF
        --   left click: it is on a long cooldown, so making it the primary --
        --   which raw coverage counting would -- means routine Poison cleansing
        --   spends it and then fails, while Naturalize sits unused on the other
        --   button.
        { id = 374251, Poison = true, Curse = true, Disease = true, limited = true },
    },
    MAGE = {
        { id = 475,                                 Curse = true },    -- Remove Curse
    },
    WARLOCK = {
        -- Singe Magic can be the Imp form of Command Demon, or the temporary
        -- follow-up to Demonology's Grimoire: Imp Lord.  Neither appears as a
        -- permanent spellbook entry. Do not promise Magic dispels until the
        -- client reports the live override that can actually be cast.
        -- It also has a 15-second cooldown and removes one effect, so never
        -- choose it ahead of a repeatable dispel should Warlock gain one.
        { id = 212623, Magic = true, limited = true,
            available = function()
                if not (C_Spell and C_Spell.GetOverrideSpell) then return false end
                return C_Spell.GetOverrideSpell(119898) == 212623
                    or C_Spell.GetOverrideSpell(1276452) == 212623
            end },                                                       -- Singe Magic (Imp / Imp Lord)
    },
}

-- Forever is a legacy-style game with a Mainline-shaped addon API. Keep its
-- catalogue separate from Retail: shared spell IDs can have different names,
-- ranks, or schools, and importing an old cure into Retail would arm a secure
-- button that the current character cannot actually cast.
--
-- `ids` is an ascending rank family. The resolver selects the highest
-- positively known member, and ns.CastByID hands that ID to the secure buttons.
local CAMELOT_SPELLS = {
    PALADIN = {
        { id = 1152, Poison = true, Disease = true },                  -- Purify, level 8
        { id = 4987, Magic = true, Poison = true, Disease = true },    -- Cleanse, level 42
    },
    PRIEST = {
        { id = 528, Disease = true },                                  -- Cure Disease, level 14
        { id = 552, Disease = true, priority = 2 },                    -- Abolish Disease, level 32
        { id = 527, ids = { 527, 988 }, Magic = true },                -- Dispel Magic ranks
    },
    DRUID = {
        { id = 8946, Poison = true },                                  -- Cure Poison, level 14
        { id = 2782, Curse = true },                                   -- Remove Curse, level 24
        { id = 2893, Poison = true, priority = 2 },                    -- Abolish Poison, level 26
    },
    SHAMAN = {
        { id = 526, Poison = true },                                   -- Cure Poison, level 16
        { id = 2870, Disease = true },                                 -- Cure Disease, level 22
    },
    MAGE = {
        { id = 475, Curse = true },                                    -- Remove Curse
    },
}

ns.spellID      = nil   -- primary, on left click
ns.spellName    = nil
ns.primaryCures = {}

ns.secondaryID    = nil -- covers what the primary cannot, on right click
ns.secondaryName  = nil
ns.secondaryCures = {}

local function known(spellID)
    if IsPlayerSpell and IsPlayerSpell(spellID) then return true end
    if IsSpellKnown and IsSpellKnown(spellID) then return true end
    return false
end

-- IsPlayerSpell / IsSpellKnown can include abilities exposed for another
-- specialization. That is useful for passive talent checks below, but it is
-- unsafe for a secure click-to-cast button. Retail's player spellbook marks
-- those entries as isOffSpec, so build a current-spec castable set when that
-- API is available and retain the legacy check only for older clients.
local function activeSpellbook()
    if not (C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines
        and C_SpellBook.GetSpellBookSkillLineInfo and C_SpellBook.GetSpellBookItemInfo
        and Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) then
        return nil
    end

    local ok, lineCount = pcall(C_SpellBook.GetNumSpellBookSkillLines)
    if not ok or type(lineCount) ~= "number" then return nil end

    local spells, observed = {}, {}
    local spellType = Enum.SpellBookItemType and Enum.SpellBookItemType.Spell
    for lineIndex = 1, math.min(lineCount, 128) do
        local lineOK, lineInfo = pcall(C_SpellBook.GetSpellBookSkillLineInfo, lineIndex)
        local offset = lineOK and lineInfo and tonumber(lineInfo.itemIndexOffset)
        local count = lineOK and lineInfo and tonumber(lineInfo.numSpellBookItems)
        if offset and count and count > 0 then
            for itemOffset = 1, math.min(count, 1024) do
                local itemOK, item = pcall(C_SpellBook.GetSpellBookItemInfo,
                    offset + itemOffset, Enum.SpellBookSpellBank.Player)
                local isSpell = itemOK and type(item) == "table"
                    and (spellType == nil and type(item.spellID) == "number"
                        or item.itemType == spellType)
                if isSpell and item.isOffSpec ~= true and type(item.spellID) == "number" then
                    spells[item.spellID] = true
                    observed[#observed + 1] = item.spellID
                end
            end
        end
    end
    return spells, observed
end

local function nameOf(spellID)
    if C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(spellID)
        return info and info.name
    end
end

local function coverage(entry)
    local set, n = {}, 0
    for _, t in ipairs(ns.DISPEL_TYPES) do
        if entry[t] then set[t] = true n = n + 1 end
    end
    for _, upgrade in ipairs(entry.upgrades or {}) do
        if known(upgrade.id) then
            for _, t in ipairs(ns.DISPEL_TYPES) do
                if upgrade[t] and not set[t] then set[t] = true n = n + 1 end
            end
        end
    end
    return set, n
end

local function entryIDs(entry)
    return entry.ids or { entry.id }
end

-- Return the exact learned rank/action ID. It drives diagnostics and cooldown
-- matching, and for ranked Forever spells the cast itself (ns.CastByID).
local function availableID(entry, castable)
    if entry.available then return entry.available() and entry.id or nil end
    local found
    for _, spellID in ipairs(entryIDs(entry)) do
        if castable and castable[spellID] then found = spellID end
    end
    if found then return found end
    if not castable then
        for _, spellID in ipairs(entryIDs(entry)) do
            if known(spellID) then found = spellID end
        end
        return found
    end
    -- Forever's Mainline-shaped spellbook can enumerate only part of a legacy
    -- class book. Its Camelot TOC is the explicit client boundary: merge a
    -- legacy positive only there, while Retail retains its strict active-spec
    -- spellbook filter and never arms an off-spec secure action.
    if ns.isCamelot then
        for _, spellID in ipairs(entryIDs(entry)) do
            if known(spellID) then found = spellID end
        end
    end
    return found
end

local function idsText(entry)
    local ids = {}
    for _, spellID in ipairs(entryIDs(entry)) do ids[#ids + 1] = tostring(spellID) end
    return table.concat(ids, ", ")
end

local function sameCures(a, b)
    for _, t in ipairs(ns.DISPEL_TYPES) do
        if not not a.cures[t] ~= not not b.cures[t] then return false end
    end
    return true
end

local function betterPrimary(candidate, current)
    if not current or candidate.count > current.count then return true end
    -- A cure-vs-abolish preference is meaningful only within the same school.
    -- It must never make Poison win over an otherwise equivalent Curse cure.
    return candidate.count == current.count and sameCures(candidate, current)
        and candidate.priority > current.priority
end

-- Copy-ready evidence for a missing Forever ability report. This is deliberately
-- read-only: it lets us add a verified catalogue entry without allowing an
-- arbitrary spell name/ID to become a secure group-frame action.
function ns.BuildForeverDispelReport()
    if not ns.isCamelot then
        return "Salve Forever spell report\nThis report is available in the WoW Forever build only."
    end

    local _, class = UnitClass("player")
    local list = CAMELOT_SPELLS[class] or {}
    local castable, observed = activeSpellbook()
    local lines = {
        "Salve Forever spell report",
        "Class: " .. tostring(class or "unknown"),
        "Curated direct-target cures:",
    }
    if #list == 0 then
        lines[#lines + 1] = "  none for this class"
    end
    for _, entry in ipairs(list) do
        local spellID = availableID(entry, castable)
        local name = nameOf(spellID or entry.id) or ("Spell " .. tostring(entry.id))
        lines[#lines + 1] = "  " .. (spellID and "known" or "missing") .. ": "
            .. name .. " [" .. idsText(entry) .. "] — " .. ns.CuresText(coverage(entry))
    end
    lines[#lines + 1] = "Spellbook entries observed: " .. tostring(observed and #observed or 0)
    if observed and #observed > 0 then
        for _, spellID in ipairs(observed) do
            lines[#lines + 1] = "  " .. tostring(spellID) .. ": "
                .. tostring(nameOf(spellID) or "unknown")
        end
    else
        lines[#lines + 1] = "  unavailable or incomplete in this client API"
    end
    lines[#lines + 1] = "Note: Salve does not bind manually entered spell IDs. Pet, self-only, and area actions require separate verified support."
    return table.concat(lines, "\n")
end

-- Returns true when either selection changed, so callers know to rebuild.
function ns.UpdateDispelSpell()
    local _, class = UnitClass("player")
    local list = (ns.isCamelot and CAMELOT_SPELLS or SPELLS)[class]

    local oldPrimary, oldSecondary = ns.spellID, ns.secondaryID
    local oldSignature = ns.dispelSignature

    ns.spellID, ns.spellName, ns.primaryCures      = nil, nil, {}
    ns.secondaryID, ns.secondaryName, ns.secondaryCures = nil, nil, {}

    if not list then
        ns.knownDispels, ns.dispelSignature = {}, ""
        return oldPrimary ~= nil or oldSecondary ~= nil or oldSignature ~= ""
    end

    -- Everything the character actually has. Exposed so the options panel can
    -- offer the real list rather than a guess.
    local castable = activeSpellbook()
    local available = {}
    ns.knownDispels = available
    for _, entry in ipairs(list) do
        local spellID = availableID(entry, castable)
        if spellID then
            local name = nameOf(spellID)
            if name then
                local set, n = coverage(entry)
                available[#available + 1] = {
                    id = spellID, name = name, cures = set, count = n,
                    priority = entry.priority or 0,
                    aliases = entryIDs(entry),
                    limited = entry.limited,
                }
            end
        end
    end

    local signature = {}
    for _, s in ipairs(available) do
        signature[#signature + 1] = tostring(s.id) .. ":" .. ns.CuresText(s.cures)
    end
    ns.dispelSignature = table.concat(signature, "|")

    -- Primary: the broadest REPEATABLE dispel.
    --
    -- ☠ Coverage alone is the wrong measure. A cooldown-limited spell can cover
    --   more schools than the spammable one and still be the wrong thing to put
    --   on the button you press every few seconds -- you spend it on a routine
    --   debuff and then have nothing when the school it uniquely covers lands.
    --   Repeatability first, then coverage.
    local best
    for _, s in ipairs(available) do
        if not s.limited and betterPrimary(s, best) then best = s end
    end

    -- Only fall back to a cooldown spell if it is genuinely all there is.
    if not best then
        for _, s in ipairs(available) do
            if betterPrimary(s, best) then best = s end
        end
    end

    if not best then
        return oldPrimary ~= nil or oldSecondary ~= nil or oldSignature ~= ns.dispelSignature
    end

    ns.spellID, ns.spellName, ns.primaryCures = best.id, best.name, best.cures

    -- Secondary: whichever known spell adds the most schools the primary
    -- misses. Nil for every class whose one dispel already covers its range,
    -- which is most of them.
    local bestExtra, bestGain = nil, 0
    for _, s in ipairs(available) do
        if s.id ~= best.id then
            local gain = 0
            for t in pairs(s.cures) do
                if not best.cures[t] then gain = gain + 1 end
            end
            if gain > bestGain then bestExtra, bestGain = s, gain end
        end
    end

    if bestExtra then
        ns.secondaryID    = bestExtra.id
        ns.secondaryName  = bestExtra.name
        ns.secondaryCures = bestExtra.cures
    end

    return ns.spellID ~= oldPrimary or ns.secondaryID ~= oldSecondary
        or oldSignature ~= ns.dispelSignature
end

-- Forever spells with ranks share one name, and a name alone can pick the
-- wrong rank outside English. Cells cast those by ID. Everything else keeps
-- its name, which also follows Retail's spell overrides.
local function ranked(spellID)
    if not ns.isCamelot then return false end
    for _, spell in ipairs(ns.knownDispels or {}) do
        if spell.id == spellID then return #(spell.aliases or {}) > 1 end
    end
    return false
end

function ns.CastByID(spellID)
    return ranked(spellID) and spellID or nil
end

-- Macros can't cast by ID, so they get "Name(Rank 2)" in the client's own
-- words. The rank text loads on demand: until it arrives this is the bare
-- name, and SPELL_TEXT_UPDATE brings the macro up to date.
function ns.MacroSpellName(spellID, name)
    if not (name and ranked(spellID)) then return name end
    if not (C_Spell and C_Spell.GetSpellSubtext) then return name end
    local ok, rank = pcall(C_Spell.GetSpellSubtext, spellID)
    if ok and type(rank) == "string" and rank ~= "" then return name .. "(" .. rank .. ")" end
    if C_Spell.RequestLoadSpellData then pcall(C_Spell.RequestLoadSpellData, spellID) end
    return name
end

function ns.CanDispel()
    return ns.spellName ~= nil
end

-- "Magic, Poison" for the options panel and the probe.
function ns.CuresText(cures)
    local parts = {}
    for _, t in ipairs(ns.DISPEL_TYPES) do
        if cures and cures[t] then parts[#parts + 1] = t end
    end
    if #parts == 0 then return "nothing" end
    return table.concat(parts, ", ")
end
