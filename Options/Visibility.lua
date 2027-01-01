local addonName, ns = ...
local HC = ns.HammerCore
local O = ns.Options

-- Panel show rules followed by HammerCore's minimap, update and window options.
HC.Settings:AddVisibility()
HC.Pages.visibility.profileScope = false

HC.spec.visibility = function(panel, y)
    local db = ns.db

    _, y = O.ScopeLegend(panel, y)
    _, y = O.Header(panel, "Panel", y)
    y = O.ProfileScope(panel, y)
    _, y = O.ShowWhen(panel, "When to show",
        "Always, Never, or only when the ticks you choose match.", y, {
            rules = function() return ns.db.visibility end,
            changed = function()
                ns.Visibility:QuietForFlight()
                ns.RequestRebuildSoon(0.05)
            end,
            never = function(value)
                if value ~= nil then ns.db.visibilityMode = value and "NEVER" or "ALWAYS" end
                return ns.db.visibilityMode == "NEVER"
            end,
        }, 264)
    _, y = O.Check(panel, "Hide idle cells",
        "Show only active cues. Backgrounds, borders, names and role or raid icons stay hidden on every cell, even when a debuff shows. Hidden cells still take clicks in and out of combat and show tooltips if enabled. When to show still controls when Salve appears.", y,
        function() return db.hideIdleCells end,
        function(value) ns.Set("hideIdleCells", value) end)
    y = O.ProfileScope(panel, y, true)
    _, y = O.PageReset(panel, y + 12, function()
        db.visibilityMode = ns.defaults.visibilityMode
        db.visibility = ns.DefaultCopy("visibility")
        ns.Set("hideIdleCells", ns.defaults.hideIdleCells)
        ns.RequestRebuildSoon(0.05)
    end, "Reset panel visibility")
    O.SetScope(panel, "shared") -- HammerCore's minimap, update and window rows follow.
    return y
end
