local function equal(actual, expected, label)
    if actual ~= expected then
        error(("%s: expected %s, got %s"):format(label, tostring(expected), tostring(actual)))
    end
end

local soundRefreshes = 0
local changedKey
local selfAlertRefreshes = 0
local ns = {
    Sound = {
        OnSettingChanged = function(_, key)
            soundRefreshes = soundRefreshes + 1
            changedKey = key
        end,
    },
    SelfAlert = {
        Update = function() selfAlertRefreshes = selfAlertRefreshes + 1 end,
    },
}
ns.RequestRebuildSoon = function() end

SalveDB = {
    learnMode = true,
    learned = { [12345] = "Old discovery" },
    learnedMovement = { [23456] = "Old Root" },
}
SalveLearnedDB = nil

local chunk = assert(loadfile("Core/Config.lua"))
chunk("Salve", ns)
ns.InitConfig()

equal(ns.db.schemaVersion, 12, "schema migrated")
equal(ns.db.learnMode, true, "learning normalized on")
equal(ns.db.soundEnabled, false, "alert sound defaults off")
equal(ns.db.dispelSoundEnabled, false, "dispel alert sound defaults off")
equal(ns.db.movementSoundEnabled, false, "snare-removal sound defaults off")
equal(ns.db.movementTextNotification, true, "Freedom movement text defaults on")
equal(ns.db.selfDispelNotification, true, "self-dispel combat text defaults on")
equal(type(ns.db.movementSweepSpellIDs), "table", "movement sweep selections default to a table")
equal(type(ns.db.movementSweepColours), "table", "movement sweep colours default to a table")
-- Startup message, minimap and settings position now live in HammerCore.
equal(ns.db.showStartupMessage, nil, "startup message is not a Salve default")
equal(ns.db.useClassColours, false, "class-coloured clear cells default off")
equal(ns.db.showBorders, true, "box borders default on for existing profiles")
equal(ns.db.showOwnPet, true, "own pet defaults on for existing settings")
equal(ns.db.showPartyPets, true, "party pets default on for existing settings")
local petSoundRefreshes, petRebuilds = 0, 0
local originalRebuildSoon = ns.RequestRebuildSoon
ns.Sound.RequestRefresh = function() petSoundRefreshes = petSoundRefreshes + 1 end
ns.RequestRebuildSoon = function() petRebuilds = petRebuilds + 1 end
ns.Set("showOwnPet", false)
ns.Set("showPartyPets", false)
ns.Set("showPartyPets", false)
equal(petSoundRefreshes, 2, "toggle changes refresh the sound roster")
equal(petRebuilds, 2, "toggle changes request a panel rebuild")
ns.InitConfig()
equal(ns.db.showOwnPet, false, "saved own pet opt-out survives reload")
equal(ns.db.showPartyPets, false, "saved party pet opt-out survives reload")
ns.Sound.RequestRefresh, ns.RequestRebuildSoon = nil, originalRebuildSoon

ns.Set("showBorders", false)
ns.Set("showCrowdControlSparkles", false)
ns.InitConfig()
equal(ns.db.showBorders, false, "hidden borders survive config reload")
equal(ns.db.showCrowdControlSparkles, false, "sparkle opt-out survives config reload")
equal(ns.db.tooltipUnitInfo, false, "default Blizzard unit tooltip defaults off")
equal(ns.db.showDispelTypeIcon, true, "native dispel-type icon defaults on")
equal(ns.db.dispelTypeIconSize, 20, "native dispel-type icon defaults to 20 pixels")
equal(ns.db.dispelTypeIconPosition, "BOTTOMLEFT", "native dispel-type icon defaults bottom left")
equal(ns.db.nameJustifyH, "LEFT", "unit names default left")
equal(ns.db.nameJustifyV, "MIDDLE", "unit names default middle")
equal(ns.db.nameFontSize, 11, "unit name text size default")
equal(ns.db.cooldownJustifyH, "CENTER", "cooldown text defaults centred")
equal(ns.db.cooldownJustifyV, "MIDDLE", "cooldown text defaults middle")
equal(ns.db.cooldownFontSize, 14, "cooldown text size default")
equal(ns.db.handlePosition, "TOPLEFT", "drag handle defaults above cell one")
equal(ns.db.sortMode, "GROUP", "cells default to the game's group order")
equal(ns.db.sortRoleOrder, "TANK,HEALER,DAMAGER", "role sort defaults tank, healer, DPS")
equal(ns.db.sortReverse, false, "reverse sort defaults off")
equal(ns.db.sortSelf, "SORTED", "own cell is sorted with everyone by default")
ns.db.sortMode, ns.db.sortRoleOrder, ns.db.sortSelf = "CLASS", "TANK,TANK,DAMAGER", 3
ns.db.sortReverse = "yes"
ns.InitConfig()
equal(ns.db.sortMode, "GROUP", "unknown sort mode falls back to group order")
equal(ns.db.sortRoleOrder, "TANK,HEALER,DAMAGER", "invalid role order falls back")
equal(ns.db.sortSelf, "SORTED", "invalid own-cell position falls back")
equal(ns.db.sortReverse, false, "non-boolean reverse falls back")
ns.db.sortRoleOrder = "HEALER,DAMAGER,TANK"
ns.InitConfig()
equal(ns.db.sortRoleOrder, "HEALER,DAMAGER,TANK", "a valid custom role order survives reload")
equal(ns.db.attachAlign, "CENTER", "attached cells default to centred")
equal(ns.db.attachOffsetY, 0, "attached cells default to no nudge")
ns.db.attachAlign, ns.db.attachOffsetY = "MIDDLE", 500
ns.InitConfig()
equal(ns.db.attachAlign, "CENTER", "unknown alignment falls back")
equal(ns.db.attachOffsetY, 100, "nudge is clamped")
equal(ns.db.horizontalGrowth, "RIGHT", "horizontal flow defaults left to right")
equal(ns.db.verticalGrowth, "DOWN", "vertical flow defaults top to bottom")
equal(ns.db.settingsPoint, nil, "settings position is not a Salve default")
equal(ns.learned.auras["world:0"].spells[12345].name, "Old discovery", "legacy ID preserved")
equal(ns.learned.auras["world:0"].spells[12345].dispelType, nil, "unsafe legacy type not invented")
equal(ns.db.learned, nil, "discoveries removed from preferences")
equal(ns.learned.movement[23456], "Old Root", "movement discovery migrated")
equal(ns.db.learnedMovement, nil, "movement discoveries removed from preferences")

ns.Set("soundEnabled", true)
equal(soundRefreshes, 1, "sound setting refreshes native registrations")
equal(changedKey, "soundEnabled", "sound setting identifies changed key")

ns.Set("selfDispelNotification", false)
equal(selfAlertRefreshes, 1, "self-dispel setting updates only its aura listener")

SalveDB = {
    schemaVersion = 3,
    learnMode = true,
    learned = {},
    visibility = { mounted = true, notMounted = true, inCombat = true },
    bindings = {
        { key = "BUTTON1", role = "PRIMARY" },
        { key = "BUTTON1", role = "PRIMARY" },
        { key = "BUTTON1", role = "PRIMARY" },
    },
}
SalveLearnedDB = nil
ns.InitConfig()
-- Learning PERSISTS now. For movement-impairing effects it is the primary
-- data source, not a diagnostic, so resetting it meant that category never
-- accumulated anything.
equal(ns.db.learnMode, true, "learning survives UI reload")
equal(ns.db.schemaVersion, 12, "duplicate-binding migration applied")
equal(#ns.db.bindings, 1, "duplicate mouse bindings collapsed")
equal(ns.db.bindingsCustom, true, "legacy explicit bindings remain custom")
equal(ns.db.visibility.show.mounted, nil, "removed mounted condition cleared")
equal(ns.db.visibility.show.notMounted, nil, "removed not-mounted condition cleared")
equal(ns.db.visibility.show.inCombat, true, "remaining visibility condition preserved")

-- The old ticks and Hide on flights become shared rules, in every profile.
local beforeRules = SalveDB
SalveDB = { schemaVersion = 12, hideOnFlights = false, visibility = { inParty = true, solo = true },
    hcProfiles = { list = {
        Party = { visibilityMode = "NEVER", visibility = { inRaid = true } },
        Plain = { columns = 5 },
        New = { visibility = { match = "ALL", show = { mounted = true }, hide = { flight = true } } },
    } } }
ns.InitConfig()
do
    local rules, list = ns.db.visibility, SalveDB.hcProfiles.list
    equal(rules.match, "ANY", "any old tick was enough")
    equal(rules.show.party and rules.show.raidGroup and rules.show.solo, true, "the old party tick covers raids too")
    equal(rules.hide.flight, nil, "Hide on flights off carries over")
    equal(SalveDB.hideOnFlights, nil, "the old switch is retired")
    equal(list.Party.visibility.show.raidGroup, true, "a profile's ticks carry over")
    equal(list.Party.visibility.hide.flight, nil, "and its flights follow the old switch")
    equal(list.Party.visibilityMode, "NEVER", "a profile's Never is kept")
    equal(list.Plain.visibility, nil, "a profile without visibility still follows the shared one")
    equal(list.New.visibility.show.mounted and list.New.visibility.hide.flight, true, "new rules are left alone")
    ns.InitConfig()
    equal(ns.db.visibility.hide.flight, nil, "an unticked flight stays unticked after a reload")
    equal(ns.db.visibility.show.party, true, "and the ticks survive it")
end

-- Every old combination gives the same answer in the same situation.
do
    ns.HammerCore = { UI = {}, Theme = {}, spec = { flights = true }, Flights = {
        flying = false, Flying = function(self) return self.flying end } }
    assert(loadfile("Libs/HammerCore/ShowWhen.lua"))("Salve", ns)
    local SW = ns.HammerCore.ShowWhen
    local function evaluate(driver, state)
        for clause in (driver .. ";"):gmatch("%s*(.-)%s*;") do
            local options, result = clause:match("^(.-)%s*(%a+)$")
            local applies = options == ""
            for option in options:gmatch("%[(.-)%]") do
                local all = true
                for condition in (option .. ","):gmatch("(.-),") do
                    if condition ~= "" and not assert(state[condition], "unknown condition " .. condition)() then all = false end
                end
                applies = applies or all
            end
            if applies then return result end
        end
        return "none"
    end
    local keys = { "inCombat", "outOfCombat", "solo", "inParty", "inRaid" }
    local compared = 0
    for mask = 0, 31 do
        for _, hideOnFlights in ipairs({ true, false }) do
            local old, any = {}, false
            for index, key in ipairs(keys) do
                if math.floor(mask / 2 ^ (index - 1)) % 2 == 1 then old[key], any = true, true end
            end
            local saved = {}
            for key in pairs(old) do saved[key] = true end
            SalveDB = { schemaVersion = 12, visibility = saved, hideOnFlights = hideOnFlights }
            ns.InitConfig()
            for _, combat in ipairs({ true, false }) do
                for _, group in ipairs({ "solo", "party", "raid" }) do
                    for _, flying in ipairs({ true, false }) do
                        ns.HammerCore.Flights.flying = flying
                        local function is(value) return function() return value end end
                        local state = { combat = is(combat), nocombat = is(not combat),
                            group = is(group ~= "solo"), nogroup = is(group == "solo"),
                            ["group:party"] = is(group ~= "solo"), ["nogroup:party"] = is(group == "solo"),
                            ["group:raid"] = is(group == "raid"), ["nogroup:raid"] = is(group ~= "raid") }
                        local before = not any or old.inCombat and combat or old.outOfCombat and not combat
                            or old.solo and group == "solo" or old.inParty and group ~= "solo" or old.inRaid and group == "raid"
                        if flying and hideOnFlights then before = false end
                        equal(evaluate(SW.Driver(ns.db.visibility), state), before and "show" or "hide",
                            ("old ticks %d, flights %s, combat %s, %s, flying %s"):format(mask,
                                tostring(hideOnFlights), tostring(combat), group, tostring(flying)))
                        compared = compared + 1
                    end
                end
            end
        end
    end
    equal(compared, 768, "every old combination compared")
    ns.HammerCore = nil
end

SalveDB = beforeRules
ns.InitConfig()

SalveDB.bindings[2] = { key = "BUTTON1", role = "PRIMARY" }
ns.InitConfig()
equal(#ns.db.bindings, 1, "current-schema duplicate bindings also collapse")

SalveDB.learnMode = false
ns.InitConfig()
equal(ns.db.learnMode, true, "existing profiles cannot retain disabled learning")

SalveDB = { schemaVersion = 6, soundEnabled = true }
SalveLearnedDB = nil
ns.InitConfig()
equal(ns.db.dispelSoundEnabled, true, "legacy sound setting enables dispel sound")
equal(ns.db.movementSoundEnabled, true, "legacy sound setting enables snare-removal sound")

SalveDB = { schemaVersion = 8, movementSweepSpellID = 1044 }
SalveLearnedDB = nil
ns.InitConfig()
equal(ns.db.movementSweepSpellIDs[1044], true,
    "legacy single sweep selection migrates into the multi-sweep set")
equal(ns.db.movementSweepSpellID, nil, "legacy single sweep selection is cleared")

-- Schema 10: both growth axes now apply in both orientations, so the axis an
-- older build ignored is reset and every existing layout looks the same.
SalveDB = { schemaVersion = 9, orientation = "HORIZONTAL", horizontalGrowth = "LEFT", verticalGrowth = "UP" }
SalveLearnedDB = nil
ns.InitConfig()
equal(ns.db.verticalGrowth, "DOWN", "rows lose the vertical axis they never used")
equal(ns.db.horizontalGrowth, "LEFT", "rows keep their direction")
SalveDB = { schemaVersion = 9, orientation = "VERTICAL", horizontalGrowth = "LEFT", verticalGrowth = "UP" }
SalveLearnedDB = nil
ns.InitConfig()
equal(ns.db.horizontalGrowth, "RIGHT", "columns lose the horizontal axis they never used")
equal(ns.db.verticalGrowth, "UP", "columns keep their direction")
SalveDB.verticalGrowth, SalveDB.horizontalGrowth = "UP", "LEFT"
ns.InitConfig()
equal(ns.db.horizontalGrowth, "LEFT", "the migration runs once")

-- Every handle position the Visibility page offers survives a reload.
for _, position in ipairs({ "LEFT", "TOP", "RIGHT", "BOTTOM", "CORNER", "BOTTOMRIGHT" }) do
    SalveDB = { handlePosition = position }
    SalveLearnedDB = nil
    ns.InitConfig()
    equal(ns.db.handlePosition, position, "handle position " .. position .. " is kept")
end
SalveDB = { schemaVersion = 10, handleRightClick = "SETTINGS" }
SalveLearnedDB = nil
ns.InitConfig()
equal(ns.db.handleRightClick, "PROFILES", "dev builds' saved Open settings moves to the profile menu")
SalveDB = { schemaVersion = 11, handleRightClick = "SETTINGS" }
SalveLearnedDB = nil
ns.InitConfig()
equal(ns.db.handleRightClick, "SETTINGS", "a choice made after the move is kept")

SalveDB = { previewUnits = 99, minimapRightClick = "SIDEWAYS", handleRightClick = 3 }
SalveLearnedDB = nil
ns.InitConfig()
equal(ns.db.previewUnits, 40, "preview units are clamped")
equal(ns.db.minimapRightClick, nil, "Salve's old minimap right-click is retired")
equal(ns.db.visibility.hide.flight, true, "flights hide Salve by default")
for _, choice in ipairs({ "PROFILES", "HANDLE" }) do
    SalveDB = { schemaVersion = 11, minimapRightClick = choice }
    SalveLearnedDB = nil
    ns.InitConfig()
    equal(ns.db.minimapRightClick, nil, choice .. " moves to HammerCore's Menu")
end
SalveDB = { hideOnFlights = "yes" }
SalveLearnedDB = nil
ns.InitConfig()
equal(ns.db.visibility.hide.flight, true, "a broken Hide on flights value counts as on")
equal(ns.db.handleRightClick, "PROFILES", "handle right-click defaults to the profile menu")

-- SavedVariables are persisted input, not trusted Lua. A bad or partly
-- written profile must recover to independent sane values on the next load.
SalveDB = {
    schemaVersion = "future",
    bindings = "broken",
    visibility = false,
    escapes = 17,
    movementSweepSpellIDs = "broken",
    movementSweepColours = "broken",
    scale = "nan",
    columns = 0,
    point = { "CENTER" },
    settingsPoint = "broken",
    handlePosition = "MIDDLE",
    soundFile = {},
    tooltipAnchor = "DIAGONAL",
    showBorders = "broken",
    soundChannel = "Unknown",
    dispelVolume = 500,
}
SalveLearnedDB = nil
ns.InitConfig()
equal(ns.db.schemaVersion, 12, "invalid schema is normalized")
equal(type(ns.db.bindings), "table", "invalid bindings are repaired")
equal(ns.db.visibility.match, "ALL", "invalid visibility is repaired")
equal(type(ns.db.escapes), "table", "invalid escapes are repaired")
equal(ns.db.scale, 1, "invalid scale is repaired")
equal(ns.db.columns, 1, "columns are clamped to a safe minimum")
equal(ns.db.point[1], "CENTER", "invalid panel point is repaired")
equal(ns.db.settingsPoint, "broken", "HammerCore, not Salve, repairs the settings position")
equal(ns.db.tooltipAnchor, "RIGHT", "invalid tooltip anchor is repaired")
equal(ns.db.showBorders, true, "invalid border setting is repaired")
equal(ns.db.soundChannel, "Master", "invalid sound channel is repaired")
equal(ns.db.dispelVolume, 100, "dispel volume is clamped")
equal(ns.db.handlePosition, "TOPLEFT", "invalid handle position is repaired")
equal(ns.db.soundFile, nil, "invalid sound file is repaired")
ns.db.bindings.injected = true
ns.InitConfig()
equal(ns.defaults.bindings.injected, nil, "repaired table defaults are not shared")


SalveDB.learningScopeMessages, SalveDB.learningDiscoveryMessages = false, false
SalveDB.learnedDispelSounds = false
ns.InitConfig()
equal(ns.db.learningScopeMessages, false, "muted scope notices survive reload")
equal(ns.db.learningDiscoveryMessages, false, "muted discovery notices survive reload")
equal(ns.db.learnedDispelSounds, false, "learned sound opt-out survives reload")
equal(ns.db.learnMode, true, "muted notices never disable learning")

ns.Set("movementAlertsEnabled", false)
ns.InitConfig()
equal(ns.db.movementAlertsEnabled, false, "disabled movement alerts survive reload")
local cleared, resets, warnings = 0, 0, 0
ns.MovementDetection = { Reset = function() resets = resets + 1 end }
ns.Panel = { SetMovementPrompt = function(_, spell, active)
    equal(spell, nil, "master switch clears the selected prompt")
    equal(active, false, "master switch clears the active prompt")
    cleared = cleared + 1
end }
ns.MovementAlert = { Clear = function() cleared = cleared + 1 end }
ns.Print = function(message)
    equal(message, "Movement alerts are in beta and may not work correctly.", "enabling explains beta status")
    warnings = warnings + 1
end
ns.Set("movementAlertsEnabled", true)
equal(warnings, 1, "enabling warns once")
ns.Set("movementAlertsEnabled", false)
equal(warnings, 1, "disabling does not print a beta warning")
equal(resets, 2, "each toggle resets stale speed state")
equal(cleared, 4, "each toggle clears prompts and text")
equal(ns.db.inferredSlowAlertsEnabled, false, "inferred slows default to opted out")
ns.Print = function(message)
    equal(message, "Inferred slows are in beta and may not work correctly.", "inferred opt-in explains beta status")
    warnings = warnings + 1
end
ns.Set("inferredSlowAlertsEnabled", true)
equal(warnings, 2, "opting into inferred slows warns once")
equal(resets, 3, "inferred opt-in resets stale speed state")
equal(cleared, 6, "inferred opt-in clears prompts and text")
ns.InitConfig()
equal(ns.db.inferredSlowAlertsEnabled, true, "inferred opt-in survives reload")
ns.db.inferredSlowAlertsEnabled = "yes"
ns.InitConfig()
equal(ns.db.inferredSlowAlertsEnabled, false, "malformed inferred opt-in resets to its default")

-- The bar is opt-in, and bad saved values fall back.
equal(ns.db.cooldownStyle, "AUTO", "Auto sweep style is the default")
equal(ns.db.cooldownBarMatchPanel, true, "the bar matches the panel by default")
equal(ns.db.cooldownBar, false, "cooldown bar defaults off")
equal(type(ns.db.cooldownBarHidden), "table", "bar spell toggles default to a table")
ns.db.cooldownStyle, ns.db.cooldownBarSide = "SPIN", "MIDDLE"
ns.db.cooldownIconSize, ns.db.cooldownBarGap = 500, -3
ns.db.cooldownBar, ns.db.cooldownBarHidden = "yes", "none"
ns.db.cooldownIconPosition = "TOP"
ns.InitConfig()
equal(ns.db.cooldownStyle, "AUTO", "unknown sweep style resets")
equal(ns.db.cooldownBarSide, "BOTTOM", "unknown bar side resets")
equal(ns.db.cooldownIconSize, 64, "icon size clamps")
equal(ns.db.cooldownBarGap, 0, "bar gap clamps")
equal(ns.db.cooldownBar, false, "malformed bar switch resets")
equal(type(ns.db.cooldownBarHidden), "table", "malformed bar toggles reset")
equal(ns.db.cooldownIconPosition, "RIGHT", "unknown icon position resets")
local restyles, requests = 0, 0
ns.Panel = { Restyle = function() restyles = restyles + 1 end }
ns.Cooldowns = { Request = function() requests = requests + 1 end }
ns.Set("cooldownBar", true)
equal(requests, 1, "bar setting updates the cooldown icons")
equal(restyles, 1, "bar setting restyles rather than rebuilding")
ns.Panel, ns.Cooldowns = nil, nil

-- 1.12 defaults and the development probe's leftovers.
SalveDB = { probeLog = { "x" }, probeOpen = true, probeHover = true, outOfRangeAlpha = 7 }
ns.InitConfig()
equal(ns.db.tooltipDebuff, true, "debuff tooltip defaults on")
equal(ns.db.outOfRangeAlpha, 1, "out of range opacity is clamped")
equal(ns.db.probeHover, nil, "probe hover removed")
equal(ns.db.probeOpen, nil, "probe never reopens itself")

-- Retire combined entries before dedup so a custom action on that chord survives.
local target = { key = "BUTTON1", action = "TARGET" }
local individual = { key = "SHIFT-BUTTON2", role = "SECONDARY" }
SalveDB = { schemaVersion = 12, bindingsCustom = false, bothDispelsOrder = "SECONDARY", bindings = {
    { key = "BUTTON1", role = "BOTH" }, target, individual,
} }
ns.InitConfig()
equal(#ns.db.bindings, 2, "only combined entry removed on load")
equal(ns.db.bindings[1].action, "TARGET", "unrelated action on same chord survives")
equal(ns.db.bindings[2].role, "SECONDARY", "individual cure survives")
equal(ns.db.bindingsCustom, true, "retired combined choices remain custom")
equal(ns.retiredCombinedGrid, true, "notice queued for runtime cleanup")
equal(ns.db.bothDispelsOrder, "SECONDARY", "harmless deprecated preference retained")
SalveDB = { schemaVersion = 12, bindings = { { key = "BUTTON1", role = "BOTH" } } }
ns.InitConfig()
equal(#ns.db.bindings, 0, "combined-only list emptied")
equal(ns.db.bindingsCustom, true, "empty list will not restore defaults")
-- Pending notice survives another reload before out-of-combat delivery.
equal(ns.db.combinedDispelNoticePending, true, "notice handoff is durable")
ns.retiredCombinedGrid = nil -- a fresh Lua session has no ephemeral flag
ns.InitConfig()
equal(ns.db.combinedDispelNoticePending, true, "second load retains undelivered notice")
local notices, saves, locked = 0, 0, true
ns.Print = function() notices = notices + 1 end
GetBindingKey = function() return nil end
GetCurrentBindingSet = function() return 1 end
SaveBindings = function() saves = saves + 1 end
InCombatLockdown = function() return locked end
assert(loadfile("Features/Bindings.lua"))("Salve", ns)
equal(ns.Bindings:RetireCombined(), false, "in-combat reload defers delivery")
ns.retiredCombinedGrid = nil
ns.InitConfig()
equal(ns.db.combinedDispelNoticePending, true, "repeated in-combat reload preserves pending notice")
locked = false
equal(ns.Bindings:RetireCombined(), true, "safe retry delivers durable notice")
equal(notices, 1, "one notice after repeated reloads")
equal(ns.db.combinedDispelNoticePending, nil, "delivered flag removed")
ns.Bindings:RetireCombined()
equal(notices, 1, "no-op does not notify")
equal(saves, 0, "grid-only notice does not save game bindings")
SalveDB = { schemaVersion = 12 }
ns.InitConfig()
assert(loadfile("Features/Bindings.lua"))("Salve", ns)
ns.Bindings:RetireCombined()
equal(ns.db.combinedDispelNoticePending, nil, "clean users acquire no pending notice")
equal(notices, 1, "clean session has no spurious notification")
print("config tests passed")
