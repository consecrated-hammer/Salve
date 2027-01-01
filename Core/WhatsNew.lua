local addonName, ns = ...

-- Highlights for HammerCore's What's new window, newest first. Every
-- CurseForge release gets an entry, fixes included (Kevin, 2026-11-09);
-- HammerCore's tools/whatsnew_check.py fails the release without one. Keep
-- the lines short and player-facing; details stay in CHANGELOG.md. A `page`
-- adds a button that opens that settings page.
ns.WHATS_NEW = {
    { version = "1.20.0", date = "2027-01-02", items = {
        { title = "Show and hide anywhere", text = "Show or hide Salve in dungeons, raids, Mythic+, housing and plenty more, all from one list under Visibility.", kind = "new", page = "Visibility", client = "retail" },
        { title = "Show and hide anywhere", text = "Show or hide Salve in dungeons, raids, battlegrounds, inns and plenty more, all from one list under Visibility.", kind = "new", page = "Visibility", client = "forever" },
        { title = "Older dungeons", text = "Salve knows 19 more debuffs from nine older dungeons, from Atal'Dazar to Brackenhide Hollow.", kind = "improved", client = "retail" },
        { title = "Theme gallery", text = "Pick your theme from pictures on the new Themes page, or have a random one from just one group.", kind = "improved" },
        { title = "General tweaks", text = "A few crowded spots in the settings have more room.", kind = "improved" },
    } },
    { version = "1.19.0", date = "2027-01-01", items = {
        { title = "A little sparkle for Fear", text = "Cells glitter when you can dispel crowd control, so a Fear stands out from a slow.", kind = "new", page = "Salve", tab = "Cells" },
    } },
    { version = "1.18.1", date = "2026-12-31", items = {
        { title = "Everyone in line", text = "Attached above or below DandersFrames or EllesmereUI, Salve's cells follow the same order as those frames.", kind = "fix", page = "Position" },
        { title = "General tweaks", text = "More little scenes in the settings window themes.", kind = "improved" },
    } },
    { version = "1.18.0", date = "2026-12-31", items = {
        { title = "A salve for sore eyes", text = "Salve's settings come in twelve themes, from leafy Ivy to gnomish Cog. Pick one from Theme at the bottom of the window, or go Random for a new look every time. Your raid cells look the same as ever.", kind = "new" },
        { title = "Home colours", text = "Your window starts in your race's own theme, such as Moonwell for night elves or Zephyr for Skyborne. Any theme you pick replaces it.", client = "forever", kind = "new" },
        { title = "Fashionably late for Winter Veil", text = "Settings dress up in snow until 2 January, then your own theme comes back by itself. Bah humbug? Turn off Seasonal themes on Visibility.", kind = "new", page = "Visibility" },
    } },
    { version = "1.17.1", date = "2026-12-28", items = {
        { title = "Front and centre", text = "A centred click hint now looks centred on its cell.", kind = "fix", page = "Salve", tab = "Cells" },
    } },
    { version = "1.17.0", date = "2026-12-26", items = {
        { title = "Inside voice", text = "Dispel volume under Alerts turns the dispel sound down in 10% steps, without touching the rest of your game. Quieter in groups can lower it further in parties and raids.", page = "Alerts" },
        { title = "Which button was it again?", text = "Show click hint puts a small L or R on a lit cell, so you know which click cures it.", page = "Salve", tab = "Cells" },
        { title = "A longer guest list", text = "Dispel sounds cover about 1,070 more debuffs, taken from the game's own data.", client = "forever", page = "Alerts" },
        { title = "Once is enough", text = "The same debuff on the same player waits 2 seconds before it sounds again. Repeat delay changes that.", kind = "improved", page = "Alerts" },
        { title = "Test means test", text = "Clicking near a Test button no longer flips the setting behind it.", kind = "fix", page = "Alerts" },
    } },
    { version = "1.16.4", date = "2026-12-25", items = {
        { title = "No more blocked actions", text = "The self-dispel message watches your own debuffs instead of asking for the combat log, which WoW doesn't let addons have. If WoW hides a debuff in combat, your dispel sound still covers you.", kind = "fix", page = "Alerts" },
    } },
    { version = "1.16.3", date = "2026-12-23", items = {
        { title = "Out of date? Dispelled", text = "Salve is ready for Retail 12.1.7, so WoW stops calling it out of date. One debuff you did not have to click.", client = "retail", kind = "improved" },
    } },
    { version = "1.16.2", date = "2026-12-13", items = {
        { title = "Clicks that count", text = "Fixed an issue where clicking a highlighted cell could do nothing. Your bound dispel now casts on mouse release.", kind = "fix" },
    } },
    { version = "1.16.1", date = "2026-12-10", items = {
        { title = "Idle cells, properly invisible", text = "Hide idle cells clears the dark background. Idle backgrounds respect your opacity and on/off settings again.", kind = "fix", page = "Visibility" },
    } },
    { version = "1.16.0", date = "2026-12-10", items = {
        { title = "A quieter grid", text = "Turn on Hide idle cells under Visibility to see active cues without the usual cell decoration.", page = "Visibility" },
    } },
    { version = "1.15.2", date = "2026-12-03", items = {
        { title = "Heard that one before", text = "When dispel sounds are on, Salve also alerts for debuffs it has learned in the current zone or instance. You can turn off Include learned debuffs under Alerts.",
            kind = "improved", page = "Alerts" },
        { title = "Have curse, will travel", text = "20 built-in debuffs can now trigger sounds anywhere on WoW Forever when you know a matching cure.",
            page = "Alerts" },
    } },
    { version = "1.15.1", date = "2026-11-29", items = {
        { title = "Totems are off pet duty", text = "Shaman totems no longer get their own box or trigger pet dispel alerts. Your actual pets still get looked after (you're feeding them, right? Right??)",
            kind = "fix", page = "Salve", tab = "Members" },
    } },
    { version = "1.15.0", date = "2026-11-27", items = {
        { title = "Even the tank with paws", text = "Your pet and party pets can get a dispel cell and alerts outside raids. Find both switches under Panel > Members. Thanks, SKUD!",
            page = "Salve", tab = "Members" },
    } },
    { version = "1.14.2", date = "2026-11-15", items = {
        { text = "“Why is this settings input box not inputtable?” Excellent question. You can now type values beside settings sliders.", kind = "improved" },
    } },
    { version = "1.14.1", date = "2026-11-13", items = {
        { text = "Raid markers now appear correctly on party cells.", kind = "fix", page = "Salve", tab = "Names and icons" },
    } },
    { version = "1.14.0", date = "2026-11-13", items = {
        { title = "Clearer settings", text = "Related controls share tabs, search finds hidden options, and a larger profile icon shows which settings belong to this profile.", page = "Salve" },
        { title = "One cure per binding", text = "The unreliable combined dispel is removed. Bind Cure Poison and Remove Curse separately; existing individual bindings stay.", page = "Key Bindings" },
        { title = "Preview docking", text = "Drag the live preview near a settings edge to attach it, or away to let it float. Preview and real panel positions stay separate.", page = "Visibility" },
        { title = "Welcome to Salve", text = "A clearer welcome window includes the Salve icon. Each page reset asks before changing its own settings.", page = "Salve" },
    } },
    { version = "1.13.0", date = "2026-11-12", items = {
        { title = "Mouseover dispels", text = "Bind a key to cleanse a friendly mouseover. Forever also has a combined key for both dispels.", page = "Key Bindings" },
        { title = "Extra target cell", text = "A friendly target outside your group gets a cell beside the grid. Choose Target, Focus or Off on Panel > Members.", page = "Salve", tab = "Members" },
        { title = "Role and marker icons", text = "Cells can show a raid marker, with the role when no marker is set. Configure them on Panel > Names and icons.", page = "Salve", tab = "Names and icons" },
    } },
    { version = "1.12.0", date = "2026-11-11", items = {
        { title = "Debuff tooltips", text = "Hover a lit cell to see what the debuff is, straight from Blizzard. Switch it off on Tooltips.",
            page = "Tooltips" },
        { title = "Out of range fading", text = "Cells fade when someone's out of dispel range, so you don't waste a click. Change how faded a cell is on the Panel page, under Cells.",
            page = "Salve", tab = "Cells" },
    } },
    { version = "1.11.0", date = "2026-11-10", items = {
        { title = "Hide on flights", text = "The panel and movement text hide on a flight path and come back when you land. Switch it off on Visibility.",
            page = "Visibility" },
        { title = "Find a setting", text = "Type in the search box at the top of settings to jump straight to any setting." },
        { title = "One right-click menu", text = "The minimap button and drag handle open the same menu: settings, Profiles, the drag handle toggle and your profiles. Minimap right-click on Visibility can open settings instead.",
            kind = "improved", page = "Visibility" },
    } },
    { version = "1.10.1", date = "2026-11-10", items = {
        { title = "Simpler profiles", text = "A profile saves your whole layout. No more picking which bits count. Sections marked Saved per profile follow the profile you're on; shared settings apply across profiles.",
            kind = "improved", page = "Profiles" },
        { title = "Right-click options moved", text = "Minimap right-click is on Visibility. Drag handle right-click is on Position.",
            kind = "improved", page = "Visibility" },
        { title = "Poison first", text = "When you're rooted and poisoned, the rooted badge stays a small corner marker so the poison is what you see. The live preview shows both on your own cell when Rooted and Dispellable debuff are on.",
            kind = "improved", page = "Salve" },
        { title = "Show on screen too", text = "The live preview's At panel position switch has a clearer name.",
            kind = "improved", page = "Salve" },
    } },
    { version = "1.10.0", items = {
        { title = "Profiles", text = "Keep a separate position and grid layout for Party, Raid 20 and Raid 40. Switch from the Panel page, the minimap or drag handle right-click menu, or /salve profile.",
            page = "Profiles" },
        { title = "Auto-switch", text = "Salve can change profile, or ask you first, when your group or instance changes. It's off until you turn it on, and the rules are yours to edit.",
            page = "Profiles" },
        { title = "Start corner", text = "Grow the grid from any corner. Bottom left keeps new rows above your action bars instead of on top of them.",
            page = "Salve" },
        { title = "A fresh coat of paint", text = "Settings got a new look: tabs, two columns, switches, and this What's new page with every release since 1.0.0. And knobs. So many knobs. All the knobs and all the widgets, polished and lined up for twiddling.",
            kind = "improved" },
        { title = "Live preview", text = "Show live preview opens your panel in its own window, at actual size. Drag it anywhere, keep it open while you change settings, and switch on sample states like a dispellable debuff, your dispel on cooldown, a root or a lockout.",
            kind = "improved", page = "Salve" },
        { title = "Key bindings", text = "Pick a spell from your spellbook, click a mouse button, done. Bound spells sit in one tidy list.",
            kind = "improved", page = "Key Bindings" },
        { title = "Support links", text = "CurseForge, Discord and Buy me a coffee sit at the bottom of the settings window. Hide them on Visibility.",
            kind = "improved", page = "Visibility" },
        { text = "Handle positions other than the four corners no longer reset to Top left on every reload.",
            kind = "fix" },
    } },
    { version = "1.9.0", date = "2026-11-08", items = {
        { title = "Movement alerts", text = "When you're rooted or snared, your cell shows a small badge with the spell that frees you, such as Blessing of Freedom, instead of turning orange. Dispels and Freedom share the cell. Still in beta.",
            page = "Alerts" },
    } },
    { version = "1.8.2", date = "2026-11-01", items = {
        { title = "Lockouts", client = "forever", text = "Forbearance now lasts its full minute and follows every spell that causes it.",
            page = "Cooldowns" },
    } },
    { version = "1.8.0", date = "2026-11-01", items = {
        { title = "Cooldown icons", text = "With names on, your dispel's cooldown now shows as a small spell icon on each cell instead of sweeping the whole cell. Change it with Sweep style.",
            page = "Cooldowns" },
        { title = "Cooldown bar", text = "Icons beside the grid for the spells bound on Key Bindings, shown while they're on cooldown. Off by default.",
            page = "Cooldowns" },
        { title = "Lockouts", text = "See Forbearance on the cooldown bar, with the name of whoever you just cast Blessing of Protection on, so you don't waste a click. Off by default.",
            page = "Cooldowns" },
        { title = "What's new", text = "This window, shown once after an update that adds something worth knowing, with news from any other Consecrated Hammer addons you use. Reopen it with /salve whatsnew or from About, or turn it off on Visibility.",
            page = "Visibility" },
    } },
    { version = "1.7.0", date = "2026-10-31", items = {
        { title = "Sorting", text = "Order cells by role or name, and pin your own cell first or last.",
            page = "Salve", tab = "Members" },
        { title = "Attach", text = "Line Salve up with DandersFrames or EllesmereUI group frames.",
            page = "Position" },
    } },
    -- History: highlights written after the fact for releases from before
    -- What's new existed. Listed under Earlier releases on the What's new page.
    { version = "1.6.5", date = "2026-10-27", history = true, items = {
        { title = "Movement (beta)", text = "Root, snare and slow alerts got their own page, with one switch to turn them all off.",
            page = "Alerts" },
    } },
    { version = "1.6.4", date = "2026-10-18", history = true, items = {
        { text = "Learning chat messages can be muted without stopping learning.", page = "Alerts" },
        { client = "forever", text = "Orc Shatter Curse works as a personal dispel on your own cell.", page = "Key Bindings" },
    } },
    { version = "1.6.3", date = "2026-10-14", history = true, items = {
        "Support for Retail 12.1.5.",
    } },
    { version = "1.6.0", date = "2026-09-26", history = true, items = {
        "A lore quiz: the quest marker on the About page, or /salve quiz. Five questions, one smug verdict.",
        "The same core commands and settings layout as every Consecrated Hammer addon.",
    } },
    { version = "1.5.0", date = "2026-08-27", history = true, items = {
        { text = "Roots and snares got their own alert sound and colour, and a sweep shows when your Freedom-style spell is on cooldown.",
            page = "Alerts" },
    } },
    { version = "1.4.0", date = "2026-08-22", history = true, items = {
        "/salve debug copy builds a report you can paste into a bug report.",
        { text = "Alert sounds for newly catalogued dispellable debuffs when they land on your group.", page = "Alerts" },
    } },
    { version = "1.3.0", date = "2026-08-17", history = true, items = {
        { text = "Roots and snares (alpha): cells get an outline for movement-impairing effects, and you pick which of your spells remove them.",
            page = "Key Bindings" },
    } },
    { version = "1.2.0", date = "2026-08-17", history = true, items = {
        { text = "Hover tooltips on every cell: who it is and what each mouse button casts.", page = "Tooltips" },
    } },
    { version = "1.1.0", date = "2026-08-16", history = true, items = {
        { text = "Alert sounds for all eight Season 2 Mythic+ dungeons.", page = "Alerts" },
    } },
    { version = "1.0.0", date = "2026-08-16", history = true, items = {
        "First stable release: one box per group member that lights up when you can dispel them, with cooldown sweeps and alert sounds.",
    } },
}
