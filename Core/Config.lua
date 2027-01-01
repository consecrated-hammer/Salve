local addonName, ns = ...

-- Every visual and behavioural choice lives here. Nothing in Salve is baked in;
-- if you find yourself wanting to ask the user a question, add a key instead.

-- Every permutation of the three roles, for the Role order setting.
ns.SORT_ROLE_ORDERS = {
    "TANK,HEALER,DAMAGER", "TANK,DAMAGER,HEALER",
    "HEALER,TANK,DAMAGER", "HEALER,DAMAGER,TANK",
    "DAMAGER,TANK,HEALER", "DAMAGER,HEALER,TANK",
}

ns.defaults = {
    -- Position & size. 20x20 is Decursive's MUF size, straight from its
    -- Dcr_DebuffsFrame.xml -- deliberately tiny, and names cannot fit at that
    -- size, which is why showNames starts off.
    -- ☠ There is deliberately no `locked` key. showHandle IS the lock state --
    --   two keys for one concept is how they drift apart. Use ns.IsLocked().
    scale         = 1.0,
    columns       = 5,
    boxWidth      = 20,
    boxHeight     = 20,
    spacing       = 1,
    point         = { "CENTER", "CENTER", 0, -140 },
    -- How many test cells the settings preview draws. Saved so each layout
    -- profile previews its own group size (5, 20 or 40).
    previewUnits  = 5,
    -- The floating live preview: open it with settings, and where it sits.
    previewWindowOpen = false,
    previewWindowOnTop = true,

    -- Appearance
    showNames     = false,
    showBorders   = true,
    -- Who you are pointing at and what each click does. On by default: the
    -- bindings are configurable, so without it there is nothing on screen that
    -- says what a box will cast.
    showTooltip   = true,
    -- Tooltip content is deliberately separate from the master toggle. It
    -- lets a player keep a compact action reminder without accepting the
    -- default Blizzard unit tooltip on every small cell.
    tooltipUnitInfo = false,
    tooltipActions = true,
    tooltipSpellDescriptions = false,
    tooltipAnchor = "RIGHT",
    -- Blizzard's own debuff tooltip from the cell's aura button. Salve never
    -- reads the aura; the engine draws it.
    tooltipDebuff = true,
    -- Blizzard draws this itself from private aura data. It is not an aura
    -- inspection by Salve, and defaults on for the familiar DF-style marker.
    showDispelTypeIcon = true,
    showCrowdControlSparkles = true,
    dispelTypeIconSize = 20,
    dispelTypeIconPosition = "BOTTOMLEFT",
    -- Which mouse button cures the debuff on a lit cell: L, R, sL, cR...
    showClickCue = false,
    clickCuePosition = "TOPRIGHT",
    clickCueSize = 14,
    -- A role or raid-marker icon in one corner. OFF | ROLE | MARKER | BOTH,
    -- where BOTH is the marker when there is one and the role otherwise.
    -- EDGE straddles the top or bottom border so it covers less of the cell.
    roleIcon = "BOTH",
    roleIconRoles = "TANKHEALER",   -- TANKHEALER | ALL
    roleIconPosition = "TOPRIGHT",
    roleIconPlacement = "EDGE",     -- INSIDE | EDGE | CORNER
    roleIconSize = 10,
    nameJustifyH  = "LEFT",
    nameJustifyV  = "MIDDLE",
    nameFontSize  = 11,
    cooldownJustifyH = "CENTER",
    cooldownJustifyV = "MIDDLE",
    cooldownFontSize = 14,
    -- BOX sweeps the whole cell (the original look). ICON draws the spell's
    -- icon on the cell, only while it recovers. AUTO picks ICON when names
    -- are visible, where a whole-cell sweep hides the text.
    cooldownStyle = "AUTO",     -- BOX | ICON | AUTO
    cooldownIconSize = 16,
    cooldownIconPosition = "RIGHT",
    -- Forbearance and similar on the member you just cast on, from your own
    -- casts. See Features/Lockouts.lua.
    lockoutIcons = false,
    lockoutIconSize = 14,
    lockoutIconPosition = "TOPLEFT",
    lockoutPlacement = "BAR",   -- BAR | CELL | BOTH
    showStacks    = true,   -- engine-driven; Blizzard hides it at one stack
    useClassColours = false,
    showWhenClean = true,
    hideIdleCells = false,
    cleanAlpha    = 0.25,
    -- Cells for group members out of dispel range fade to this. 1 turns it off.
    outOfRangeAlpha = 0.4,
    showHandle    = true,   -- the persistent drag grip, like Decursive's
    handlePosition = "TOPLEFT",  -- an edge or corner, or CORNER = the grid's start corner
    -- Right-clicking the drag handle opens the minimap button's menu or
    -- settings. The minimap button's own right-click is HammerCore's
    -- "Minimap right-click" (state.minimapRightClick).
    handleRightClick = "PROFILES",   -- PROFILES (the menu) | SETTINGS

    -- Behaviour
    -- Click bindings. Fresh/restored profiles use automatic defaults (left =
    -- primary dispel, plus right = a distinct secondary or enabled movement
    -- removal). bindingsCustom lets
    -- an intentionally empty edited list remain empty instead of springing
    -- back to defaults after the last row is cleared.
    bindings       = {},
    bindingsCustom = false,
    -- Optional timestamp-only history of clicks on armed Salve cells. The
    -- entries themselves live in SalveClickLog, separate from preferences.
    clickAuditEnabled = false,
    -- Counts of which unit facts (markers, roles, names...) the client hides,
    -- per situation, in SalveClickLog. See Features/Secrecy.lua.
    unitSecrecyLog = true,

    -- HORIZONTAL fills a row then wraps to the next; VERTICAL fills a column
    -- then wraps to the next. `columns` is the wrap point either way.
    orientation   = "HORIZONTAL",
    horizontalGrowth = "RIGHT",
    verticalGrowth   = "DOWN",

    -- Which member gets which cell. GROUP keeps the game's party or raid
    -- order. Sorting is applied only when the panel rebuilds out of combat.
    sortMode      = "GROUP",   -- GROUP | ROLE | NAME
    sortRoleOrder = "TANK,HEALER,DAMAGER",
    sortReverse   = false,
    sortSelf      = "SORTED",  -- SORTED | FIRST | LAST
    showOwnPet    = true,
    showPartyPets = true,

    -- One more cell after the group for your target or focus, shown only
    -- when it's a living friendly player. See Features/ExtraCell.lua.
    extraCell     = "TARGET",     -- OFF | TARGET | FOCUS
    extraCellSkipGroup = true, -- fade it out when that player is in your group
    -- Mouseover dispel keys (Blizzard Key Bindings > AddOns > Salve): what
    -- they cast on when nothing friendly is under the pointer.
    mouseoverFallback = "NONE",   -- NONE | TARGET | PLAYER
    -- Deprecated bothDispelsOrder values may remain in old saved data; unused.

    -- Attach the panel to another addon's group frames. LEFT and RIGHT line
    -- each cell up with its member's frame; TOP and BOTTOM keep Salve's grid
    -- together, filled in the host's order. The saved `point` is untouched while attached.
    attachTo      = "NONE",    -- NONE | DANDERS | ELLESMERE
    attachSide    = "RIGHT",   -- LEFT | RIGHT | TOP | BOTTOM
    attachGap     = 2,
    -- LEFT and RIGHT only: which edge of each member's frame a cell lines up
    -- with, then a nudge up (positive) or down (negative) in pixels.
    attachAlign   = "CENTER",  -- TOP | CENTER | BOTTOM
    attachOffsetY = 0,

    -- A strip of icons beside the grid for the spells bound on Actions. Off
    -- by default; existing layouts must not change until a player opts in.
    cooldownBar        = false,
    cooldownBarShowReady = false,
    cooldownBarSide    = "BOTTOM",  -- TOP | BOTTOM | LEFT | RIGHT
    cooldownBarOrientation = "HORIZONTAL",  -- HORIZONTAL | VERTICAL
    -- Cell height, cell spacing and the cell border setting instead of the
    -- bar's own size and spacing, so icons line up with the grid.
    cooldownBarMatchPanel = true,
    cooldownBarGap     = 4,
    cooldownBarIconSize = 24,
    cooldownBarSpacing = 2,
    cooldownBarHidden  = {},        -- [spellID] = true leaves a spell out

    -- NEVER turns the panel off and keeps the ticks. The ticks are HammerCore
    -- ShowWhen rules; see Features/Visibility.lua for why this is a state
    -- driver and not Show/Hide.
    visibilityMode = "ALWAYS",
    visibility     = { match = "ALL", show = {}, hide = { flight = true } },

    -- Dispel sounds use spell IDs for the current instance or outdoor map.
    -- `soundEnabled` remains as a migrated compatibility key. The two alert
    -- paths are independently useful: a player may want native dispel sounds
    -- without a warning for every verified snare.
    soundEnabled  = false,
    dispelSoundEnabled = false,
    learnedDispelSounds = true,
    movementSoundEnabled = false,
    movementAlertsEnabled = true,
    inferredSlowAlertsEnabled = false,
    movementTextNotification = true,
    movementTextOutput = "SCREEN",
    movementChatWindow = 0,
    selfDispelNotification = true,
    soundChannel  = "Master",
    soundFile     = nil,
    -- Percent, in steps of 10. Each step is a file in Media.
    dispelVolume  = 100,
    quieterInGroups = false,
    groupVolume   = 50,
    -- Seconds before the same debuff on the same player can sound again.
    dispelRepeatDelay = 2,

    -- Compatibility state for older code and diagnostics. Aura learning is a
    -- core feature now and is normalized on at every load rather than exposed
    -- as a preference.
    learnMode     = true,
    -- Automatic chat notices are preferences; recording stays always on.
    learningScopeMessages = true,
    learningDiscoveryMessages = true,

    -- Movement-impairment category. `escapes` is the set of your own spells
    -- you have opted in to. Learned discoveries deliberately live in the
    -- separate SalveLearnedDB saved-variable block, not in preferences.
    escapes         = {},
    -- Each bound movement action may draw its own coloured clock-hand edge.
    -- Colours and enabled state are stored by spell ID for every class.
    movementSweepSpellID = nil,
    movementSweepSpellIDs = {},
    movementSweepColours = {},

    -- Saved-variable migrations. Increment only when an old shape needs an
    -- explicit conversion; ordinary new defaults do not need a bump.
    schemaVersion = 11,

}

local function copyDefaults(dst, src)
    for k, v in pairs(src) do
        if k == "visibility" and type(dst[k]) == "table" then
            -- A cleared tick is a missing key: merging would tick it again.
        elseif type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            copyDefaults(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

function ns.DefaultCopy(key) return copyDefaults({}, ns.defaults[key]) end

-- Before 1.20.0 `visibility` was a flat set of ticks, any one of which showed
-- the panel, and hiding on flights was a separate shared setting. Turns both
-- into ShowWhen rules that behave the same.
local OLD_TICKS = {
    inCombat = { "inCombat" }, outOfCombat = { "outOfCombat" }, solo = { "solo" },
    -- The old party condition was also true in a raid.
    inParty = { "party", "raidGroup" }, inRaid = { "raidGroup" },
}
local function visibilityToRules(layout, hideOnFlights)
    local old = type(layout.visibility) == "table" and layout.visibility or {}
    if type(old.show) == "table" then
        if type(old.hide) ~= "table" then old.hide = {} end
        if old.match ~= "ANY" then old.match = "ALL" end
        return
    end
    local rules = { match = "ALL", show = {}, hide = { flight = hideOnFlights or nil } }
    for tick, keys in pairs(OLD_TICKS) do
        if old[tick] then
            rules.match = "ANY"
            for _, key in ipairs(keys) do rules.show[key] = true end
        end
    end
    layout.visibility = rules
end

local function migrateVisibility(db)
    local hideOnFlights = db.hideOnFlights ~= false
    visibilityToRules(db, hideOnFlights)
    local profiles = type(db.hcProfiles) == "table" and db.hcProfiles.list
    for _, layout in pairs(type(profiles) == "table" and profiles or {}) do
        -- A profile that doesn't hold visibility keeps following the shared one.
        if type(layout) == "table" and (layout.visibility ~= nil or layout.visibilityMode ~= nil) then
            visibilityToRules(layout, hideOnFlights)
        end
    end
    db.hideOnFlights = nil
end

local function resetIfWrongType(db, key, expected)
    if type(db[key]) ~= expected then
        -- Table defaults are templates, never shared live state. Sharing one
        -- here would let a damaged saved variable mutate fresh profiles later.
        db[key] = type(ns.defaults[key]) == "table"
            and copyDefaults({}, ns.defaults[key]) or ns.defaults[key]
    end
end

local function numberInRange(db, key, minimum, maximum, integer)
    local value = tonumber(db[key])
    -- Lua accepts "nan" as a number. It is unusable for layout arithmetic and
    -- min/max results vary by client, so treat it like any other bad input.
    if not value or value ~= value then value = ns.defaults[key] end
    value = math.max(minimum, math.min(maximum, value))
    db[key] = integer and math.floor(value + 0.5) or value
end

local function enumOrDefault(db, key, allowed)
    if not allowed[db[key]] then db[key] = ns.defaults[key] end
end

local function validPoint(point)
    local anchors = {
        TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true,
        RIGHT = true, BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true,
    }
    if type(point) ~= "table" then return false end
    local x, y = tonumber(point[3]), tonumber(point[4])
    return anchors[point[1]] and anchors[point[2]]
        and type(x) == "number" and x == x and type(y) == "number" and y == y
end

local function normalizePreferences(db)
    for _, key in ipairs({ "bindings", "visibility", "escapes", "movementSweepSpellIDs",
        "movementSweepColours", "cooldownBarHidden" }) do
        resetIfWrongType(db, key, "table")
    end
    for _, key in ipairs({ "showNames", "showBorders", "showTooltip", "tooltipUnitInfo", "tooltipActions",
        "tooltipSpellDescriptions", "tooltipDebuff", "showDispelTypeIcon", "showClickCue", "showStacks", "useClassColours",
        "showCrowdControlSparkles", "showWhenClean", "hideIdleCells", "showHandle", "bindingsCustom", "clickAuditEnabled", "unitSecrecyLog", "extraCellSkipGroup",
        "showOwnPet", "showPartyPets",
        "soundEnabled", "dispelSoundEnabled", "learnedDispelSounds", "quieterInGroups", "movementSoundEnabled", "movementTextNotification",
        "movementAlertsEnabled", "inferredSlowAlertsEnabled",
        "selfDispelNotification", "sortReverse", "cooldownBar", "cooldownBarShowReady",
        "cooldownBarMatchPanel", "lockoutIcons" }) do
        resetIfWrongType(db, key, "boolean")
    end
    for _, key in ipairs({ "scale", "cleanAlpha", "outOfRangeAlpha" }) do numberInRange(db, key, 0, key == "scale" and 3 or 1) end
    -- Leftovers from the 1.12 development probe, which saved its open state.
    db.probeHover, db.probeOpen = nil, nil
    numberInRange(db, "columns", 1, 40, true)
    numberInRange(db, "boxWidth", 8, 200, true)
    numberInRange(db, "boxHeight", 8, 200, true)
    numberInRange(db, "spacing", 0, 40, true)
    numberInRange(db, "previewUnits", 1, 40, true)
    numberInRange(db, "nameFontSize", 6, 48, true)
    numberInRange(db, "cooldownFontSize", 6, 48, true)
    numberInRange(db, "dispelTypeIconSize", 8, 64, true)
    numberInRange(db, "clickCueSize", 8, 32, true)
    numberInRange(db, "movementChatWindow", 0, 20, true)
    numberInRange(db, "cooldownIconSize", 8, 64, true)
    numberInRange(db, "lockoutIconSize", 8, 48, true)
    numberInRange(db, "roleIconSize", 6, 32, true)
    enumOrDefault(db, "roleIcon", { OFF = true, ROLE = true, MARKER = true, BOTH = true })
    enumOrDefault(db, "roleIconRoles", { TANKHEALER = true, ALL = true })
    enumOrDefault(db, "roleIconPosition", {
        TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true, BOTTOMRIGHT = true,
    })
    enumOrDefault(db, "roleIconPlacement", { INSIDE = true, EDGE = true, CORNER = true })
    enumOrDefault(db, "lockoutPlacement", { BAR = true, CELL = true, BOTH = true })
    enumOrDefault(db, "lockoutIconPosition", {
        LEFT = true, RIGHT = true, CENTER = true,
        TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true, BOTTOMRIGHT = true,
    })
    numberInRange(db, "cooldownBarGap", 0, 50, true)
    numberInRange(db, "cooldownBarIconSize", 12, 64, true)
    numberInRange(db, "cooldownBarSpacing", 0, 20, true)
    enumOrDefault(db, "cooldownStyle", { BOX = true, ICON = true, AUTO = true })
    enumOrDefault(db, "cooldownIconPosition", {
        LEFT = true, RIGHT = true, CENTER = true,
        TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true, BOTTOMRIGHT = true,
    })
    enumOrDefault(db, "cooldownBarSide", { TOP = true, BOTTOM = true, LEFT = true, RIGHT = true })
    enumOrDefault(db, "cooldownBarOrientation", { HORIZONTAL = true, VERTICAL = true })
    numberInRange(db, "attachGap", 0, 100, true)
    numberInRange(db, "attachOffsetY", -100, 100, true)
    enumOrDefault(db, "attachAlign", { TOP = true, CENTER = true, BOTTOM = true })
    enumOrDefault(db, "attachTo", { NONE = true, DANDERS = true, ELLESMERE = true })
    enumOrDefault(db, "attachSide", { LEFT = true, RIGHT = true, TOP = true, BOTTOM = true })
    enumOrDefault(db, "orientation", { HORIZONTAL = true, VERTICAL = true })
    enumOrDefault(db, "horizontalGrowth", { LEFT = true, RIGHT = true })
    enumOrDefault(db, "verticalGrowth", { UP = true, DOWN = true })
    enumOrDefault(db, "sortMode", { GROUP = true, ROLE = true, NAME = true })
    enumOrDefault(db, "sortSelf", { SORTED = true, FIRST = true, LAST = true })
    enumOrDefault(db, "extraCell", { OFF = true, TARGET = true, FOCUS = true })
    enumOrDefault(db, "mouseoverFallback", { NONE = true, TARGET = true, PLAYER = true })
    local roleOrders = {}
    for _, order in ipairs(ns.SORT_ROLE_ORDERS) do roleOrders[order] = true end
    enumOrDefault(db, "sortRoleOrder", roleOrders)
    enumOrDefault(db, "visibilityMode", { ALWAYS = true, NEVER = true })
    enumOrDefault(db, "tooltipAnchor", { LEFT = true, RIGHT = true, TOP = true, BOTTOM = true, CURSOR = true })
    enumOrDefault(db, "nameJustifyH", { LEFT = true, CENTER = true, RIGHT = true })
    enumOrDefault(db, "nameJustifyV", { TOP = true, MIDDLE = true, BOTTOM = true })
    enumOrDefault(db, "cooldownJustifyH", { LEFT = true, CENTER = true, RIGHT = true })
    enumOrDefault(db, "cooldownJustifyV", { TOP = true, MIDDLE = true, BOTTOM = true })
    enumOrDefault(db, "clickCuePosition", {
        TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true,
        BOTTOMRIGHT = true, CENTER = true,
    })
    enumOrDefault(db, "dispelTypeIconPosition", {
        TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true, BOTTOMRIGHT = true, CENTER = true,
    })
    enumOrDefault(db, "movementTextOutput", { SCREEN = true, CHAT = true, BOTH = true })
    enumOrDefault(db, "soundChannel", { Master = true, SFX = true, Music = true, Ambience = true, Dialog = true })
    -- Every edge and corner the Visibility page offers. This used to allow
    -- corners only, so Left, Top, Right and Bottom reset on every reload.
    enumOrDefault(db, "handlePosition", {
        LEFT = true, TOPLEFT = true, TOP = true, TOPRIGHT = true, RIGHT = true,
        BOTTOMRIGHT = true, BOTTOM = true, BOTTOMLEFT = true, CORNER = true,
    })
    enumOrDefault(db, "handleRightClick", { SETTINGS = true, PROFILES = true })
    numberInRange(db, "dispelVolume", 10, 100, true)
    numberInRange(db, "groupVolume", 10, 100, true)
    numberInRange(db, "dispelRepeatDelay", 0, 5, true)
    if db.soundFile ~= nil and type(db.soundFile) ~= "string" and type(db.soundFile) ~= "number" then
        db.soundFile = ns.defaults.soundFile
    end
    if not validPoint(db.point) then db.point = { unpack(ns.defaults.point) } end
end

function ns.InitConfig()
    -- SavedVariables are user-controlled persisted input. Recover from a
    -- partial write or third-party edit instead of failing ADDON_LOADED.
    SalveDB = type(SalveDB) == "table" and SalveDB or {}
    local oldSchema = tonumber(SalveDB.schemaVersion) or 1
    migrateVisibility(SalveDB)
    SalveDB = copyDefaults(SalveDB, ns.defaults)

    if oldSchema < 2 then
        -- The first sound implementation stored learned IDs directly in the
        -- table and enabled its global UNIT_AURA listener by default. Preserve
        -- those IDs as unscoped diagnostics, but never activate them: they have
        -- no instance or dispel-school provenance.
        local oldLearned = SalveDB.learned
        local migrated = {}
        local unscoped = { name = "Unscoped legacy discoveries", spells = {} }
        for spellID, name in pairs(type(oldLearned) == "table" and oldLearned or {}) do
            if type(spellID) == "number" and type(name) ~= "table" then
                unscoped.spells[spellID] = {
                    spellID = spellID,
                    name = type(name) == "string" and name or "?",
                    provenance = "legacy learn",
                }
            end
        end
        if next(unscoped.spells) then migrated[0] = unscoped end
        SalveDB.learned = migrated
        SalveDB.learnMode = false
        SalveDB.schemaVersion = 2
    end

    if oldSchema < 3 then
        -- Instance IDs are valid scopes for dungeons and raids, but outdoor
        -- content used numeric key 0 for every zone. Move existing buckets to
        -- explicit typed keys; legacy outdoor discoveries remain unscoped and
        -- inactive rather than being attributed to an invented map.
        local scoped = {}
        for key, bucket in pairs(type(SalveDB.learned) == "table" and SalveDB.learned or {}) do
            local scopeKey = key
            if type(key) == "number" then
                scopeKey = key > 0 and ("instance:" .. key) or "world:0"
            end
            if type(scopeKey) == "string" and type(bucket) == "table" then
                local target = scoped[scopeKey]
                if not target then
                    target = {
                        name = bucket.name,
                        scopeType = scopeKey:match("^([^:]+):"),
                        scopeID = tonumber(scopeKey:match(":(%d+)$")),
                        spells = {},
                    }
                    scoped[scopeKey] = target
                end
                for spellID, record in pairs(type(bucket.spells) == "table" and bucket.spells or {}) do
                    target.spells[spellID] = record
                end
            end
        end
        SalveDB.learned = scoped
        SalveDB.schemaVersion = 3
    end

    if oldSchema < 4 then
        SalveDB.schemaVersion = 4
    end

    if oldSchema < 5 then
        SalveDB.schemaVersion = 5
    end

    if oldSchema < 6 then
        SalveDB.bindingsCustom = type(SalveDB.bindings) == "table"
            and #SalveDB.bindings > 0
        SalveDB.schemaVersion = 6
    end

    if oldSchema < 7 then
        local enabled = SalveDB.soundEnabled == true
        SalveDB.dispelSoundEnabled = enabled
        SalveDB.movementSoundEnabled = enabled
        SalveDB.schemaVersion = 7
    end

    if oldSchema < 8 then
        SalveDB.schemaVersion = 8
    end

    if oldSchema < 9 then
        local legacy = SalveDB.movementSweepSpellID
        SalveDB.movementSweepSpellIDs = type(SalveDB.movementSweepSpellIDs) == "table"
            and SalveDB.movementSweepSpellIDs or {}
        if type(legacy) == "number" then SalveDB.movementSweepSpellIDs[legacy] = true end
        SalveDB.movementSweepSpellID = nil
        SalveDB.schemaVersion = 9
    end
    if oldSchema < 10 then
        -- Grid flow now uses both growth axes in both orientations (any start
        -- corner). Older builds read only one axis per orientation, so reset
        -- the unused one: every existing layout keeps exactly its old look.
        if SalveDB.orientation == "VERTICAL" then
            SalveDB.horizontalGrowth = "RIGHT"
        else
            SalveDB.verticalGrowth = "DOWN"
        end
        SalveDB.schemaVersion = 10
    end
    if oldSchema < 11 then
        -- 1.10.0 dev builds saved the handle's right-click as Open settings,
        -- the default back then. It's the profile menu now; the setting was
        -- never in a release, so nobody chose the old value on purpose.
        if SalveDB.handleRightClick == "SETTINGS" then SalveDB.handleRightClick = "PROFILES" end
        SalveDB.schemaVersion = 11
    end
    if oldSchema < 12 then
        -- 1.11.0: the minimap button uses HammerCore's menu and its
        -- "Minimap right-click" setting (Menu or Settings). Salve's old
        -- Profile menu and Drag handle choices both become Menu, HammerCore's
        -- default, whose first Salve item is the drag handle toggle.
        SalveDB.minimapRightClick = nil
        SalveDB.schemaVersion = 12
    end
    -- A profile from a newer build can otherwise retain a fictional future
    -- schema forever after a partial sync. This build owns schema 12.
    SalveDB.schemaVersion = 12

    -- Learning supplies the coverage that encounter-journal data cannot,
    -- especially for trash roots and snares. It is always active in 1.4.0;
    -- preserve the key only as an internal compatibility signal.
    SalveDB.learnMode = true
    normalizePreferences(SalveDB)

    -- Normalize on every load, not only at the schema boundary. A profile can
    -- reach schema 4 before an older synced Options file finishes writing its
    -- duplicate rows. Secure attributes can hold only one action per mouse
    -- chord, so duplicates are never meaningful and are safe to collapse.
    local deduped, seen = {}, {}
    for _, entry in ipairs(SalveDB.bindings) do
        local key = type(entry) == "table" and entry.key
        if type(entry) == "table" and (entry.role == "BOTH" or entry.spell == "BOTH") then
            -- Retire before deduplicating chords, so another custom action on
            -- that chord is preserved. An empty result must not restore defaults.
            ns.retiredCombinedGrid = true
            SalveDB.combinedDispelNoticePending = true
            SalveDB.bindingsCustom = true
        elseif type(entry) == "table" and type(key) == "string" and not seen[key] then
            deduped[#deduped + 1] = entry
            seen[key] = true
        end
    end
    SalveDB.bindings = deduped
    SalveDB.movementSweepColours = type(SalveDB.movementSweepColours) == "table"
        and SalveDB.movementSweepColours or {}
    SalveDB.movementSweepSpellIDs = type(SalveDB.movementSweepSpellIDs) == "table"
        and SalveDB.movementSweepSpellIDs or {}
    SalveDB.movementSweepSpellID = nil

    -- Keep discoveries separate from preferences so a helper can share the
    -- SalveLearnedDB block without exposing layout, bindings or minimap data.
    -- Move existing discoveries over losslessly on the first load after this
    -- change; a partially synced profile may already have both tables.
    SalveLearnedDB = type(SalveLearnedDB) == "table" and SalveLearnedDB or {}
    SalveLearnedDB.auras = type(SalveLearnedDB.auras) == "table" and SalveLearnedDB.auras or {}
    SalveLearnedDB.movement = type(SalveLearnedDB.movement) == "table" and SalveLearnedDB.movement or {}
    for scopeKey, bucket in pairs(type(SalveDB.learned) == "table" and SalveDB.learned or {}) do
        local target = SalveLearnedDB.auras[scopeKey]
        if type(target) ~= "table" then
            SalveLearnedDB.auras[scopeKey] = bucket
        elseif type(bucket.spells) == "table" then
            target.spells = type(target.spells) == "table" and target.spells or {}
            for spellID, record in pairs(bucket.spells) do
                if target.spells[spellID] == nil then target.spells[spellID] = record end
            end
        end
    end
    for spellID, name in pairs(type(SalveDB.learnedMovement) == "table" and SalveDB.learnedMovement or {}) do
        if SalveLearnedDB.movement[spellID] == nil then SalveLearnedDB.movement[spellID] = name end
    end
    SalveDB.learned = nil
    SalveDB.learnedMovement = nil
    SalveLearnedDB.schemaVersion = 1

    -- Click history is intentionally separate from both layout preferences
    -- and learned spells. It is diagnostic evidence, not aura metadata.
    if ns.ClickLog and ns.ClickLog.Init then ns.ClickLog:Init() end

    -- ☠ Learning PERSISTS across logout and /reload. It used to reset itself,
    --   on the theory that a forgotten listener was a hazard -- but in practice
    --   the traffic is light, and for movement-impairing effects learning is
    --   not a diagnostic at all: it is the primary source of data, because
    --   Blizzard's journal only describes boss abilities and dungeon snares
    --   come from trash. Resetting it meant the one category that depends on it
    --   never accumulated anything.

    ns.db = SalveDB
    ns.learned = SalveLearnedDB
    -- Layout profiles (HammerCore). On first run this seeds Party, Raid 20
    -- and Raid 40 from the current layout; on later loads it may load this
    -- character's own profile into the flat keys, so normalise once more.
    local profiles = ns.HammerCore and ns.HammerCore.Profiles
    if profiles and profiles.enabled then
        -- Older profiles already have the Visibility group and won't get
        -- new keys from Ready. Seed the missing key before any profile loads.
        local data = profiles:Data()
        if type(data.list) == "table" then
            for name, values in pairs(data.list) do
                if type(values) == "table" and values.hideIdleCells == nil then
                    values.hideIdleCells = ns.defaults.hideIdleCells
                    if name == data.loaded then
                        values.hideIdleCells = SalveDB.hideIdleCells
                    end
                end
            end
        end
        profiles:Ready()
        normalizePreferences(SalveDB)
    end
    return ns.db
end

-- Keys that change the panel's shape or its secure attributes need a full
-- rebuild; everything else is a restyle.
local GEOMETRY = {
    columns = true, boxWidth = true, boxHeight = true, spacing = true,
    scale = true, showNames = true, showStacks = true, orientation = true,
    horizontalGrowth = true, verticalGrowth = true,
    sortMode = true, sortRoleOrder = true, sortReverse = true, sortSelf = true,
    extraCell = true, mouseoverFallback = true,
    attachTo = true, attachSide = true, attachGap = true,
    attachAlign = true, attachOffsetY = true,
    bindings = true, escapes = true,
    showCrowdControlSparkles = true,
    showDispelTypeIcon = true,
    dispelTypeIconSize = true, dispelTypeIconPosition = true,
    showClickCue = true, clickCuePosition = true, clickCueSize = true,
    -- ☠ visibilityMode belongs here even though it changes no geometry: the
    --   state driver is only (re)registered from Panel:Rebuild, so treating it
    --   as a restyle left the old driver installed. Choosing Never did nothing
    --   until an unrelated roster event happened along.
    visibilityMode = true,
}

local COOLDOWNS = {
    cooldownStyle = true, cooldownIconSize = true, cooldownIconPosition = true,
    cooldownBar = true, cooldownBarShowReady = true, cooldownBarSide = true,
    cooldownBarGap = true, cooldownBarIconSize = true, cooldownBarSpacing = true,
    cooldownBarHidden = true, cooldownBarOrientation = true, cooldownBarMatchPanel = true,
    lockoutIcons = true, lockoutIconSize = true, lockoutIconPosition = true,
    lockoutPlacement = true,
}

function ns.Set(key, value)
    if ns.db[key] == value then return end
    ns.db[key] = value
    if key == "tooltipDebuff" then
        if ns.HammerCore and ns.HammerCore.Settings then
            ns.HammerCore.Settings:RequestReload("The debuff tooltip changes after a reload.")
        end
        return
    end
    if key == "outOfRangeAlpha" then
        if ns.Range then ns.Range:UpdateAll() end
        return
    end
    if key == "learningScopeMessages" or key == "learningDiscoveryMessages"
        or key == "unitSecrecyLog" then return end
    if key == "showOwnPet" or key == "showPartyPets" then
        if ns.Sound then ns.Sound:RequestRefresh() end
        ns.RequestRebuildSoon()
        return
    end
    if key == "extraCellSkipGroup" then
        if ns.ExtraCell then ns.ExtraCell:ApplyFade() end
        return
    end

    if key == "movementAlertsEnabled" or key == "inferredSlowAlertsEnabled" then
        if ns.MovementDetection then ns.MovementDetection:Reset() end
        if ns.Panel then ns.Panel:SetMovementPrompt(nil, false) end
        if ns.MovementAlert then ns.MovementAlert:Clear() end
        if value and ns.Print then
            ns.Print(key == "inferredSlowAlertsEnabled"
                and "Inferred slows are in beta and may not work correctly."
                or "Movement alerts are in beta and may not work correctly.")
        end
        return
    end

    if key == "soundEnabled" or key == "dispelSoundEnabled" or key == "learnedDispelSounds"
        or key == "movementSoundEnabled" or key == "soundChannel" or key == "soundFile"
        or key == "dispelVolume" or key == "quieterInGroups" or key == "groupVolume"
        or key == "dispelRepeatDelay" then
        if ns.Sound then ns.Sound:OnSettingChanged(key) end
        return
    end

    if key == "selfDispelNotification" then
        if ns.SelfAlert and ns.SelfAlert.Update then ns.SelfAlert:Update() end
        return
    end

    -- Debounced: settings arrive from sliders, which fire on every drag tick.
    -- Events (roster, spec) call ns.RequestRebuild directly and stay immediate.
    -- Cooldown icons and the bar are plain frames, so they update in place,
    -- in or out of combat.
    if COOLDOWNS[key] then
        if ns.Panel and ns.Panel.Restyle then ns.Panel:Restyle() end
        if ns.Cooldowns then ns.Cooldowns:Request() end
        if ns.Lockouts then ns.Lockouts:Refresh() end
        if ns.Preview and ns.Preview.active then ns.Preview:Refresh() end
        if ns.Preview and ns.Preview.RefreshSettingsPreview then ns.Preview:RefreshSettingsPreview() end
        return
    end

    if GEOMETRY[key] then
        ns.RequestRebuildSoon()
    elseif ns.Panel and ns.Panel.Restyle then
        ns.Panel:Restyle()
    end

    if (key == "showHandle" or key == "handlePosition") and ns.Handle then
        ns.Handle:Update()
    end
    if ns.Preview and ns.Preview.active then ns.Preview:Refresh() end
    -- The live preview window redraws straight away, rather than at its next
    -- sweep restart.  It does nothing while the window is closed.
    if ns.Preview and ns.Preview.RefreshSettingsPreview then ns.Preview:RefreshSettingsPreview() end
end
