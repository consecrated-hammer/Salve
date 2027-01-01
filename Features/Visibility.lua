local addonName, ns = ...

-- ============================================================
-- When the panel is on screen
-- ============================================================
-- ☠ THIS CANNOT BE DONE WITH Show() AND Hide(). The panel holds secure action
--   buttons, so it is a protected frame, and showing or hiding a protected
--   frame during combat is a blocked action. Any Lua-driven "hide in combat"
--   would therefore fail at exactly the moment it was asked to work.
--
-- The supported route is a STATE DRIVER: we hand Blizzard a macro conditional
-- string and the secure environment evaluates it, including mid-combat. This is
-- the same mechanism action bars use to fade out of combat.
--
-- HammerCore's ShowWhen holds the conditions, the menu and the rules. Macro
-- conditionals follow along mid-fight; where you are, leading and flights are
-- read while the driver is built, so those catch up after combat.

ns.Visibility = {}
local Visibility = ns.Visibility
local ShowWhen = ns.HammerCore.ShowWhen

function Visibility:Rule()
    if ns.db.visibilityMode == "NEVER" then return "hide" end
    return ShowWhen.Driver(ns.db.visibility)
end

-- ☠ Registering a driver is itself a protected operation, so this is called
--   only from Panel:Rebuild, which is already gated on InCombatLockdown, and
--   Refresh below, which checks it first.
function Visibility:Apply(frame, hasBoxes)
    if not frame or InCombatLockdown() then return end
    -- Remembered so Refresh can swap the rule without a full rebuild.
    self.frame, self.hasBoxes = frame, hasBoxes

    UnregisterStateDriver(frame, "visibility")

    if not hasBoxes then
        -- Nothing to show. Hide outright rather than leaving a driver that
        -- would reveal an empty frame.
        frame:Hide()
        return
    end

    self.rule = self:Rule()
    RegisterStateDriver(frame, "visibility", self.rule)
end

-- Re-applies the rule when it has changed, or queues a rebuild that does.
-- ☠ Swapping the rule re-registers the state driver, which is protected. In
--   combat (a landing into a fight) it waits for RequestRebuild's
--   PLAYER_REGEN_ENABLED replay; a panel can't be shown from Lua mid-fight
--   any other way.
function Visibility:Refresh()
    if not self.frame or not self.hasBoxes or self.rule == self:Rule() then return end
    if InCombatLockdown() then
        ns.RequestRebuild()
        return
    end
    self:Apply(self.frame, self.hasBoxes)
end

ShowWhen.Watch(function() Visibility:Refresh() end)

-- ── Flights ───────────────────────────────────────────────────────────────
-- With Hide ticked for On a flight, the rule above hides the panel, its
-- handle and cooldown bar, and the on-screen movement text stays quiet too.
-- HammerCore's flight tracking (flights = { estimates = false } in Setup.lua)
-- also covers a reload mid-flight.

function Visibility:HiddenForFlight()
    local rules = ns.db and ns.db.visibility
    return ns.HammerCore.Flights:Flying() and rules ~= nil and rules.hide.flight == true
end

function Visibility:QuietForFlight()
    if self:HiddenForFlight() and ns.MovementAlert then ns.MovementAlert:Clear() end
end

ns.HammerCore.Flights:OnTakeoff(function() Visibility:QuietForFlight() end)
