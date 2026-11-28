local function equal(actual, expected, label)
    if actual ~= expected then
        error(("%s: expected %s, got %s"):format(label, tostring(expected), tostring(actual)))
    end
end

local ns = {
    db = {
        columns = 5,
        boxWidth = 20,
        boxHeight = 20,
        spacing = 1,
        scale = 1,
        orientation = "HORIZONTAL",
        horizontalGrowth = "RIGHT",
        verticalGrowth = "DOWN",
    },
    Escape = {
        IsPlayerUnit = function(_, unit) return unit == "raid3" end,
    },
    Bindings = {
        FirstKeyForSpell = function(_, spellID) return spellID == 1044 and "BUTTON2" end,
    },
    Box = {
        SetMovementPrompt = function(box, active) box.prompt = active end,
    },
}

assert(loadfile("Features/Pets.lua"))("Salve", ns)
assert(loadfile("UI/Panel.lua"))("Salve", ns)

local solo = ns.Panel:Layout(1)
equal(solo.across, 1, "solo width")
equal(solo.down, 1, "solo height")
equal(solo.frameWidth, 20, "solo frame width")

local party = ns.Panel:Layout(5)
equal(party.across, 5, "party fills row")
equal(party.down, 1, "party row count")
equal(party.frameWidth, 104, "party frame width includes gaps")

local raid = ns.Panel:Layout(40)
equal(raid.across, 5, "raid respects columns")
equal(raid.down, 8, "raid wraps rows")
equal(raid.frameHeight, 167, "raid frame height includes gaps")

ns.db.orientation = "VERTICAL"
local vertical = ns.Panel:Layout(40)
equal(vertical.across, 8, "vertical raid grows across")
equal(vertical.down, 5, "vertical raid respects column length")

local function placed(index, layout)
    local point
    local box = {
        SetSize = function() end,
        ClearAllPoints = function() end,
        GetParent = function() return {} end,
        SetPoint = function(_, _, _, _, x, y) point = { x, y } end,
    }
    ns.Panel:PlaceBox(box, index, layout)
    return point[1], point[2]
end

ns.db.orientation = "HORIZONTAL"
ns.db.horizontalGrowth = "RIGHT"
local forward = ns.Panel:Layout(5)
local x1 = placed(1, forward)
local x5 = placed(5, forward)
equal(x1, 0, "left-to-right starts at left anchor")
equal(x5, 84, "left-to-right ends at right edge")

ns.db.horizontalGrowth = "LEFT"
local reverse = ns.Panel:Layout(5)
x1 = placed(1, reverse)
x5 = placed(5, reverse)
equal(x1, 84, "right-to-left starts at right anchor")
equal(x5, 0, "right-to-left ends at left edge")

ns.db.orientation = "VERTICAL"
ns.db.verticalGrowth = "UP"
local upward = ns.Panel:Layout(5)
local _, y1 = placed(1, upward)
local _, y5 = placed(5, upward)
equal(y1, -84, "bottom-to-top starts at bottom anchor")
equal(y5, 0, "bottom-to-top ends at top edge")

-- Both axes apply in both orientations: rows from the bottom left fill left
-- to right, and each new row goes above the last.
ns.db.orientation = "HORIZONTAL"
ns.db.horizontalGrowth = "RIGHT"
ns.db.verticalGrowth = "UP"
local bottomLeft = ns.Panel:Layout(12)
local bx1, by1 = placed(1, bottomLeft)
local bx5, by5 = placed(5, bottomLeft)
local bx6, by6 = placed(6, bottomLeft)
local bx11, by11 = placed(11, bottomLeft)
equal((bx1 + 0) .. "," .. (by1 + 0), "0,-42", "rows from bottom left start in the bottom row")
equal((bx5 + 0) .. "," .. (by5 + 0), "84,-42", "the first row fills left to right")
equal((bx6 + 0) .. "," .. (by6 + 0), "0,-21", "the second row goes above the first")
equal((bx11 + 0) .. "," .. (by11 + 0), "0,0", "the last row is at the top")
equal(ns.Panel:GrowthAnchor(), "BOTTOMLEFT", "bottom-left rows anchor at the bottom left")
ns.db.horizontalGrowth = "LEFT"
equal(ns.Panel:GrowthAnchor(), "BOTTOMRIGHT", "bottom-right rows anchor at the bottom right")
local bottomRight = ns.Panel:Layout(7)
local rx1, ry1 = placed(1, bottomRight)
local rx6, ry6 = placed(6, bottomRight)
equal((rx1 + 0) .. "," .. (ry1 + 0), "84,-21", "rows from bottom right start bottom right")
equal((rx6 + 0) .. "," .. (ry6 + 0), "84,0", "the next row starts above, on the right")
ns.db.orientation = "VERTICAL"
ns.db.verticalGrowth = "DOWN"
equal(ns.Panel:GrowthAnchor(), "TOPRIGHT", "columns from top right anchor at the top right")
local columnsRight = ns.Panel:Layout(7)
local cx1, cy1 = placed(1, columnsRight)
local cx6, cy6 = placed(6, columnsRight)
equal((cx1 + 0) .. "," .. (cy1 + 0), "21,0", "columns from top right start in the right column")
equal((cx6 + 0) .. "," .. (cy6 + 0), "0,0", "the next column goes to the left")

ns.db.orientation = "HORIZONTAL"
ns.db.horizontalGrowth = "LEFT"
ns.db.verticalGrowth = "DOWN"
local anchoredPoint
local anchored = {
    GetPoint = function() return "TOPLEFT", {}, "CENTER", 0, 0 end,
    GetLeft = function() return 10 end,
    GetRight = function() return 114 end,
    GetTop = function() return 200 end,
    GetBottom = function() return 180 end,
    ClearAllPoints = function() end,
    SetPoint = function(_, point, _, relativePoint, x, y)
        anchoredPoint = { point, relativePoint, x, y }
    end,
}
UIParent = {}
equal(ns.Panel:NormalizeGrowthAnchor(anchored), true,
    "reverse horizontal flow normalizes its anchor")
equal(ns.db.point[1], "TOPRIGHT", "right-to-left stores right edge anchor")
equal(ns.db.point[3], 114, "right edge coordinate is preserved")
equal(anchoredPoint[1], "TOPRIGHT", "frame is reanchored at right edge")

ns.db.horizontalGrowth = "RIGHT"
ns.db.verticalGrowth = "UP"
ns.Panel:SavePositionFromFrame(anchored)
equal(ns.db.point[1] .. "," .. ns.db.point[3] .. "," .. ns.db.point[4], "BOTTOMLEFT,10,180",
    "a bottom-left grid saves its bottom-left corner")
ns.db.verticalGrowth = "DOWN"

-- The player's frame can have a raid token. Gold movement guidance must not
-- silently disappear merely because that token is not literally "player".
ns.Panel.boxes = { { unit = "raid3" }, { unit = "party1" } }
ns.Panel:SetMovementPrompt({ id = 1044 }, true)
equal(ns.Panel.boxes[1].prompt, true, "raid-token player receives movement prompt")
equal(ns.Panel.boxes[2].prompt, nil, "other party member does not receive player prompt")

-- ── Sort order ──
local function entries()
    return {
        { index = 1, unit = "player", isPlayer = true, role = "DAMAGER", name = "Mira" },
        { index = 2, unit = "party1", role = "HEALER", name = "zed" },
        { index = 3, unit = "party2", role = "TANK", name = "Anya" },
        { index = 4, unit = "party3", role = nil, name = nil },
        { index = 5, unit = "party4", role = "DAMAGER", name = "bram" },
    }
end
local function order(list)
    local units = {}
    for i, entry in ipairs(list) do units[i] = entry.unit end
    return table.concat(units, " ")
end
local function sortWith(mode, roleOrder, reverse, selfPosition)
    ns.db.sortMode, ns.db.sortRoleOrder = mode, roleOrder
    ns.db.sortReverse, ns.db.sortSelf = reverse, selfPosition
    return order(ns.Panel:SortEntries(entries()))
end

equal(sortWith("GROUP", nil, false, "SORTED"), "player party1 party2 party3 party4",
    "group order is unchanged")
equal(sortWith("GROUP", nil, true, "SORTED"), "party4 party3 party2 party1 player",
    "reverse group order")
equal(sortWith("ROLE", "TANK,HEALER,DAMAGER", false, "SORTED"),
    "party2 party1 player party4 party3", "role order with ties in group order, no role last")
equal(sortWith("ROLE", "DAMAGER,HEALER,TANK", false, "SORTED"),
    "player party4 party1 party2 party3", "custom role order")
equal(sortWith("ROLE", "TANK,HEALER,DAMAGER", false, "FIRST"),
    "player party2 party1 party4 party3", "own cell pinned first")
equal(sortWith("ROLE", "TANK,HEALER,DAMAGER", true, "LAST"),
    "party3 party4 party1 party2 player", "reverse keeps own pinned cell last")
equal(sortWith("NAME", nil, false, "SORTED"), "party2 party4 player party1 party3",
    "names sort case-insensitively, unreadable names last")

-- The live path must not compare a secret name or role.
local secret = {}
function issecretvalue(value) return value == secret end
function UnitGroupRolesAssigned(unit)
    return ({ player = "NONE", party1 = secret, party2 = "TANK", party3 = "DAMAGER" })[unit]
end
function UnitName(unit)
    return ({ player = "Mira", party1 = secret, party2 = "Anya", party3 = "Cole" })[unit]
end
-- Retail 12 has only the namespaced spec lookup.
GetSpecialization = nil
C_SpecializationInfo = { GetSpecialization = function() return 2 end }
function GetSpecializationRole(spec) return spec == 2 and "HEALER" or "DAMAGER" end
ns.Escape.IsPlayerUnit = function(_, unit) return unit == "player" end
ns.db.sortMode, ns.db.sortRoleOrder, ns.db.sortReverse, ns.db.sortSelf =
    "ROLE", "TANK,HEALER,DAMAGER", false, "SORTED"
equal(table.concat(ns.Panel:SortUnits({ "player", "party1", "party2", "party3" }), " "),
    "party2 player party3 party1", "player falls back to spec role; secret role goes last")
ns.db.sortMode = "NAME"
equal(table.concat(ns.Panel:SortUnits({ "player", "party1", "party2", "party3" }), " "),
    "party2 party3 player party1", "secret name falls back to group order")
ns.db.sortMode = "GROUP"
local untouched = { "player", "party1" }
equal(ns.Panel:SortUnits(untouched), untouched, "default settings skip sorting entirely")

local existingPets = { pet = true, partypet4 = true }
UnitExists = function(unit) return existingPets[unit] == true end
local creatureTypes = { pet = 1, partypet4 = 11 }
UnitCreatureType = function(unit) return "토템", creatureTypes[unit] end
local updated
ns.Box.Restyle = function(box) updated = box.unit end
ns.Panel.boxes = { { unit = "player" }, { unit = "pet" } }
equal(ns.Panel:PetRosterChanged("partypet4"), false, "party totem does not create a cell")
creatureTypes.partypet4 = 1
equal(ns.Panel:PetRosterChanged("partypet4"), true, "new party pet requires a cell")
equal(ns.Panel:PetRosterChanged("pet"), false, "pet replacement can reuse existing cell")
equal(updated, "pet", "pet replacement refreshes the existing cell")
creatureTypes.pet = 11
updated = nil
equal(ns.Panel:PetRosterChanged("pet"), true, "totem replacing a pet must leave the grid")
equal(updated, nil, "totem is not restyled as a pet before removal")
creatureTypes.pet = 1
ns.db.sortMode = "NAME"
equal(ns.Panel:PetRosterChanged("pet"), true, "replacement can change name sort order")
existingPets.pet = nil
equal(ns.Panel:PetRosterChanged("pet"), true, "dismissed pet must leave the grid")

print("panel layout tests passed")
