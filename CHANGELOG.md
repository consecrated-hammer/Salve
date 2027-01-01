# Changelog

All notable changes to Salve are recorded here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and Salve uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.20.0] - 2027-01-02

- **Show and hide anywhere.** Show or hide Salve in dungeons, raids, Mythic+, housing and plenty more, all from one list under **Visibility > When to show**.
- **Older dungeons.** Salve knows 19 more debuffs from nine older dungeons, from Atal'Dazar to Brackenhide Hollow.
- **Theme gallery.** Pick your theme from pictures on the new Themes page, or have a random one from just one group.
- **General tweaks.** A few crowded spots in the settings have more room.

## [1.19.0] - 2027-01-01

- **A little sparkle for Fear.** Cells glitter when you can dispel crowd control, so a Fear stands out from a slow. Switch it off with **Crowd control sparkles** on **Cells**.

## [1.18.1] - 2026-12-31

- **Everyone in line.** Attached above or below DandersFrames or EllesmereUI, Salve's cells follow the same order as those frames.
- General tweaks. More little scenes in the settings window themes.

## [1.18.0] - 2026-12-31

- **A salve for sore eyes.** Salve's settings come in twelve themes: Ivy, Moonwell, Stable, Forge, Crypt, Tusk, Castle, Cog, Voodoo, Totem, Zephyr, and Plain for the minimalists. Switch whenever you like from **Theme** at the bottom of the window, or pick **Random** for a new look every time you open it. Your raid cells look the same as ever.
- **Home colours.** On WoW Forever, your window starts in your race's own theme, such as Moonwell for night elves or Zephyr for Skyborne. Any theme you pick replaces it.
- **Fashionably late for Winter Veil.** Settings dress up in snow until 2 January, then your own theme comes back by itself. Bah humbug? Turn off **Seasonal themes** on Visibility.
- **Signs of life.** Candles flicker, coals spark and leaves sway a little. In some themes something builds up at the foot of the menu, and you can click it to hurry it along. **Theme effects** on Visibility calms them down.
- **Visitors welcome.** Something small from your theme turns up beside **More addons** when there's one you haven't seen there yet.

## [1.17.1] - 2026-12-28

### Fixed

- **Front and centre.** A centred click hint now looks centred. The letter L keeps most of itself on the left, so it gets a gentle shove.

## [1.17.0] - 2026-12-26

### Added

- **Inside voice.** **Alerts > Dispel volume** turns the dispel sound down in 10% steps, without touching the rest of your game. It starts at 100%, so nothing changes until you move it. It has its own **Test** button.
- **Library voice.** **Alerts > Quieter in groups** uses a lower volume in parties and raids. Off by default. A single alert is quieter too.
- **Which button was it again?** **Panel > Cells > Show click hint** puts a small L or R on a lit cell, so you know which click cures it. Off by default, with its own size and position.
- **A longer guest list.** On WoW Forever, dispel sounds now cover about 1,070 more debuffs, taken from the game's own data.
- **More addons** in settings lists the rest of the family, and Salve can mention when a newer version is out.

### Changed

- **Once is enough.** The same debuff on the same player waits 2 seconds before it can sound again. Change it with **Alerts > Repeat delay**, or set it to 0 for every single one.

### Fixed

- **Test means test.** Clicking just above or below a **Test** button no longer flips the setting behind it.
- **Rank and file.** On WoW Forever, spells with ranks are cast by their exact rank. This should help Dispel Magic on clients that aren't in English.

## [1.16.4] - 2026-12-25

### Fixed

- **No more blocked actions.** The self-dispel message no longer asks WoW for the combat log, which addons aren't allowed to have. It watches your own debuffs instead. WoW can still hide those in combat, and your dispel sound covers you when it does.

## [1.16.3] - 2026-12-23

### Changed

- **Out of date? Dispelled.** Salve is ready for Retail 12.1.7, so WoW stops calling it out of date. One debuff you did not have to click.

## [1.16.2] - 2026-12-13

### Fixed

- **Clicks that count.** Clicking a highlighted cell casts its bound dispel when you release the mouse button. This fixes clicks that Salve could see but WoW skipped on Retail and Forever.

## [1.16.1] - 2026-12-10

### Fixed

- **Idle cells, properly invisible.** **Hide idle cells** clears the dark background, and idle backgrounds respect your opacity and on/off settings again.

## [1.16.0] - 2026-12-10

### Added

- **A quieter grid.** Turn on **Visibility > Hide idle cells** to keep active cues visible while hiding backgrounds, borders, names and role or raid icons.

## [1.15.2] - 2026-12-03

### Changed

- **Heard that one before.** When dispel sounds are on, Salve also alerts for debuffs it has learned in the current zone or instance. You can turn off **Include learned debuffs** under Alerts.

### Added

- **Have curse, will travel.** 20 built-in debuffs can now trigger sounds anywhere on WoW Forever when you know a matching cure.

## [1.15.1] - 2026-11-29

### Fixed

- **Totems are off pet duty.** Shaman totems no longer get their own box or trigger pet dispel alerts. Your actual pets still get looked after (you're feeding them, right? Right??)

## [1.15.0] - 2026-11-27

### Added

- Even the tank with paws gets a dispel cell. Salve now watches your pet and party pets outside raids, including dispel sounds when enabled. Find both switches under Panel > Members. Thanks to SKUD for the suggestion and prototype.

## [1.15.0-beta] - 2026-11-26

### Added

- Even the tank with paws gets a dispel cell. Salve now watches your pet and party pets outside raids, including dispel sounds when enabled. Find both switches under Panel > Members. Thanks to SKUD for the suggestion and prototype.

## [1.14.2] - 2026-11-15

- “Why is this settings input box not inputtable?” Excellent question. You can now type values beside settings sliders.

## [1.14.1] - 2026-11-13

### Fixed

- Raid markers now appear correctly on party cells.

## [1.14.0] - 2026-11-13

### Changed

- Show the Salve icon beside a clearer welcome heading.

- Drag the live preview near settings to snap it alongside; drag away to detach. The free preview position and real panel position stay separate.

- Remove combined dispel actions from cell clicks and mouseover keys. Bind each cure separately. Existing individual bindings stay; old combined bindings are cleared without assigning their keys to another spell.
- Mark profile-owned settings with the shared profile icon and one legend per tab. Unmarked settings stay shared; existing storage and reset scopes are unchanged.
- Group position and visibility controls by profile scope. Hide empty movement-spell groups and put mouseover choices below the binding pool.
- Confirm each page reset before applying it, with consistent labels and an explicit handle, panel-position and attachment reset scope.
- Use clearer alert tooltips, player names and movement-spell headings; find cell cooldown settings on On cells.
- Group settings into Panel, Key Bindings, Cooldowns, Alerts, Tooltips, Position, Visibility and Profiles. Related settings have tabs and independent resets.
- Find every settings row through search, including controls hidden by a parent switch. Results name the tab and highlight the switch that reveals hidden controls.
- Hide settings that have no effect until their parent option is enabled. Keep existing saved values and profiles.
- Offer layout and sound setup on a fresh install.

## [1.13.0] - 2026-11-12

### Added

- New profiles enable the extra Target cell and default role icons to
  Marker, else role. Existing saved choices are preserved.

- The Forever combined dispel also has a mouseover key binding, using the
  same spell order and mouseover fallback as the other dispel keys.

- **Both dispels on one click (Forever).** Got two dispels that cure different
  things, like a Forever druid's Remove Curse and Cure Poison? Bind "Remove
  Curse or Cure Poison" (or whatever your pair is) on the Key Bindings page
  and one click casts whichever one the player actually needs. The game
  tries one, and when there's nothing for it to remove, casts the other in
  the same click, so it works in combat and follows raid reshuffles like
  any other click. Someone carrying both gets one per click. "Both dispels:
  try first" picks which goes first.
- **Role and marker icons.** Cells can show a little role icon, the raid
  marker someone's wearing, or the marker when there is one and the role
  otherwise. Markers come from the game, so it doesn't matter whether
  CheckMark, the tank or your raid lead put them there. By default it sits
  on the top border of the top-right corner, half in and half out, so it
  stays out of the way of the debuff colour. "Role icon" on the Panel page,
  under Cells, picks what shows, which roles, the corner, the placement and
  the size. New profiles show the marker, or the role when no marker is set.
- **Extra cell for your target or focus.** Click a friendly player outside
  your group and they get a cell in the next spot on your grid, lighting up
  like everyone else's when they've got something you can remove. Clicking
  it cleanses them, in combat too. It hides itself for enemies, the dead and
  (by default) your own group. If the game ever refuses to update it after a
  target change, it goes blank rather than show the last person's debuff.
  "Extra cell" on the Panel page, under Layout. Enabled as Target for new profiles.
- **Mouseover dispel keys.** On the Key Bindings page, under Mouseover
  keys, give your dispel a key (or a mouse side button), hover anyone
  friendly (a raid frame from any addon, a nameplate or the player
  themselves) and press it to cleanse them, in combat too. Your second
  dispel gets its own. "Mouseover fallback" can make the key use your
  target or yourself when nothing's under the mouse. The keys also show
  under Options > Keybindings > AddOns > Salve.
- **Hidden unit details log.** Salve quietly counts which unit details the
  game hides from addons (raid markers, roles, names and so on) in dungeons,
  keys, raids and boss fights, so we know what new features can rely on.
  `/salve secrecy` shows the counts and the debug report includes them. It
  stores counts only, never who. "Record hidden unit details" on
  Troubleshooting turns it off.

## [1.12.0] - 2026-11-11

### Added

- **Debuff tooltips.** Hover a lit cell and Blizzard's own tooltip tells you
  what the debuff is, stacks and time left included. Salve's tooltip still
  shows alongside it. Blizzard won't let addons read debuffs in combat, so
  this is the game's tooltip rather than ours, and it sits just above the
  cell. "Show Blizzard debuff tooltip" on the Tooltips page turns it off (after a
  reload). Thanks to ratvanguard for the idea.
- **Out of range fading.** Cells fade when a group member is out of your
  dispel's range, so you don't try to cleanse someone who's three rooms
  away. Your own cell never fades. "Out of range opacity" on the Panel page,
  under Cells, sets how faded; 100% turns it off. Also ratvanguard's idea.
- **Probe.** "Open probe" on Troubleshooting opens a little window that
  snapshots what the game lets Salve see about range and debuffs, in combat
  too, and copies it all for a bug report. It does nothing until you open it.

### Changed

- Six more debuffs Salve now knows about, all caught in the wild by its own
  learning: Poison Spit, Poison Bolt, Rabid Bite, Envenomed Net, Toxic Whirl
  and Heartsting, across Vaults of Atal'Utek, Eversong Woods, the Coiled Isle,
  the Labyrinth of Kindo'jan and the Unbinding of Kith'ix.

## [1.11.0] - 2026-11-10

### Added

- **Hide on flights.** Salve gets out of the way on a flight path: the
  panel, its handle and cooldown bar, and the on-screen movement text all
  hide at takeoff and come back when you land. Nobody needs a dispel grid
  over the scenery. It's on by default; switch it off on Visibility. If you
  land in the middle of a fight, the panel turns up the moment combat ends,
  since the game won't let addons show it sooner.
- **Find a setting.** A search box at the top of settings finds any setting
  and takes you straight to it.

### Changed

- **One menu for both right-clicks.** The minimap button now opens the same
  menu as every Consecrated Hammer addon: Salve settings, Profiles, the drag
  handle toggle, then your profiles. The drag handle opens the same menu,
  right where you clicked.
- **Minimap right-click** is now Menu or Settings. If you'd picked Drag
  handle, you'll find **Hide drag handle** at the top of Salve's part of the
  menu, one extra click away, and `/salve lock` still works.

## [1.10.1] - 2026-11-10

### Changed

- **Simpler profiles.** A profile now saves your whole layout: position, grid
  and size, unit names, sorting, cooldown bar, when Salve shows and attach.
  The switches for picking which bits count are gone (thanks for the nudge,
  you know who you are). Anything you'd left shared starts out the same in
  every profile, so nothing moves until you change it.
- The top of each settings page just says which profile you're on.
- **Minimap right-click** and **Handle right-click** moved to Visibility,
  next to the buttons they belong to. Profiles has a link that takes you
  straight there.
- The live preview's **At panel position** is now **Show on screen too**.
- **Poison first.** The rooted badge is never more than half a cell, so on
  small cells a poison (or any dispellable debuff) on you stays readable under
  it. With **Rooted** and **Dispellable debuff** both on, the live preview
  poisons your own cell too, so you can see both together. Double trouble,
  safely.
- **Reload UI** is gone from the bottom of settings. Nothing in Salve needs
  one. If something ever does, the button turns up when it's needed.

## [1.10.0] - 2026-11-09

### Added

- **A fresh coat of paint.** Settings have a new look: a cleaner header,
  tabs on Panel and Profiles (the preview stays put), two columns
  throughout, proper toggle switches and a Window scale slider so it fits
  your screen. Knobs! Widgets! So many knobs and widgets. All the knobs
  and all the widgets, polished, re-seated and lined up in neat rows, plus a
  few brand-new knobs nobody asked for but everybody will twiddle. If it can
  be adjusted, there's now a knob for it. Possibly two. Reload UI lives in the footer now, next to links to the
  CurseForge page, Discord and Buy me a coffee (hide those on Visibility if
  they're not your thing). Clicking one of those links now shows the whole
  address, with a little icon so you know where it's taking you.
- **Live preview window.** The preview moved out of the Panel page into its
  own window: **Show live preview** at the top of any page that changes how
  the grid looks. It draws your panel at actual size, cooldown bar and drag
  handle included, stays open while you hop between pages, and only shrinks
  if your layout wouldn't fit on screen (it'll tell you). Turn on **Open
  with settings** in the window to have it pop up every time, and **Keep in
  front** (on by default) keeps it above the settings window. Under **Preview options**,
  mix and match sample states: a dispellable debuff, your dispel on
  cooldown, movement sweeps, being rooted and a lockout such as Forbearance,
  on the cells and the cooldown bar. If one can't show (say lockouts are
  off), the window tells you why.
- **Key bindings, the easy way.** Actions is now **Key Bindings**: click a
  spell on the right, click the mouse button you want, done. Everything
  you've bound is listed on the left, with an x to remove it. Picked a click
  that's already taken? Hit **Replace** and it moves over, no unbinding
  dance required. Movement sweep
  colours moved to the Movement page.

- **Layout profiles.** Keep a different position and grid for different
  group sizes. You start with **Party**, **Raid 20** and **Raid 40**, all
  copies of your current layout, so nothing moves after the update. Pick a
  profile from the top of the Panel page, the minimap button's right-click
  menu or `/salve profile <name>`, and manage them on the new **Profiles**
  page. You choose which settings belong to profiles; position and grid are
  in by default, and names, sorting, the cooldown bar, visibility and attach
  can join them. Every settings page wears a little tag by its title saying
  which profile is active and whether that page saves to it, so you're never
  left guessing.
- **Auto-switch.** Salve can change profile when your group or instance
  changes, either straight away or after asking ("Switch to the Raid 40
  profile?"). It's off by default. The rules, what triggers a check, what
  happens when you say no and how long a profile you pick yourself sticks
  are all settings. A rule can cover several groups and places at once, say
  party *or* raid, in a dungeon *or* a raid. Switches never happen mid-fight; they wait for combat to
  end.
- **Start corner.** The grid can now grow from any corner, for rows and
  columns alike. Choose **Bottom left** and new rows stack upwards, politely
  stepping around your action bars.
- **Handle position: Start corner** keeps the drag handle on the grid's
  fixed corner, so it doesn't wander off as rows are added.
- **What's new page.** Every release's highlights now live in settings, under
  REFERENCE, going all the way back to 1.0.0, one card per release. A yellow
  "!" beside it means there's something you haven't read yet, and opening the
  page hands it in, quest turn-in sound and all. **Mark unread What's new**
  and **Turn-in sound** on Visibility turn those off.
- **Quick switch settings.** Minimap right-click opens the profile menu
  (which can still show or hide the drag handle) or toggles the handle as
  before. Right-clicking the drag handle opens the same menu, with a link to
  Salve's settings (or set it back to opening settings directly).

### Changed

- **Reset per tab.** Panel's Layout, Cells and Text tabs each have their own
  reset button, which only touches that tab. Fixing your fonts no longer
  costs you your grid.
- **Grid direction** is now two settings, **Fill** and **Start corner**.
  Your existing layout looks exactly the same.

### Fixed

- **Handle position** Left, Top centre, Right and Bottom centre no longer
  jump back to Top left after a reload.

## [1.9.0] - 2026-11-08

### Changed

- **Movement alerts got a makeover.** When you're rooted or snared, your cell
  no longer turns into a big orange traffic cone. You get a small badge in a
  spare corner instead, showing the icon of the spell that frees you, such as
  Blessing of Freedom.
- **Dispels and Freedom now share the cell.** If you have a dispellable debuff
  and a root at the same time, you'll see both. Each mouse binding still casts
  its own spell, so nothing gets swapped behind your back.
- **The badge waits for the root to actually go.** Pressing Freedom doesn't
  hide it straight away. If the root sticks (an immunity, or a second root
  piling on), the badge stays until you can really move again.

Movement alerts are still **in beta**, so let me know if the badge hangs around
longer than the root does.

## [1.8.2] - 2026-11-01

### Fixed

- **Show lockout debuffs** on WoW Forever now times Forbearance at 1 minute
  instead of 30 seconds. It also follows every rank of Blessing of Protection
  and Divine Shield, plus Divine Protection and Templar's Bulwark, and no
  longer starts from Lay on Hands. Sacred Duty's reduction isn't read, so the
  icon can stay up to 10 seconds longer than the debuff.

## [1.8.0] - 2026-11-01

### Added

- A **Cooldowns** settings page. The cooldown bar and lockouts are off by
  default.
- **Sweep style** on the cells: **Auto** (the default), **Whole cell** or
  **Icon**. Icon shows each spell's icon on the cell only while it's on
  cooldown, with its sweep and countdown, so names stay readable. Movement
  sweeps such as Freedom get their own icon beside it. Auto uses Icon when
  names are on and the whole-cell sweep when they're off, so cells without
  names look as before. **Icon size** and **Icon position** set where they
  sit.
- A **cooldown bar** beside the grid for the spells bound on Actions, such as
  Cleanse, Freedom and Blessing of Protection. Each spell shows only while
  it's on cooldown, or dimmed when ready with **Show when ready**. Pick its
  side, gap, icon size and spacing, run it horizontally (the default) or
  vertically, and switch individual spells off. **Match Salve panel**, on by
  default, uses the cell height, cell spacing and box borders so icons line up
  with the cells.
  It moves with Salve, including when attached.
- **Show lockout debuffs** shows Forbearance, with its timer, after you cast
  Blessing of Protection, Blessing of Spellwarding or Lay on Hands on someone,
  or Divine Shield on yourself. **Show on** puts it on the cooldown bar with
  the member's name (the default, and the bar appears for it even with the
  spells off), on their cell, or both. It only shows while it lasts. It
  follows your own casts, from a Salve cell or anywhere else, so another
  paladin's Forbearance isn't shown. Off by default.
- `/salve cooldowns` shows how the cooldown icons read each spell. It works
  in combat, which is where it matters.
- A **What's new** window after updates, listing new features with one button
  per settings page. News from your other Consecrated Hammer addons shares the
  same window. It never opens on a fresh install or in combat.
  Turn it off with **Show what's new after updates** on Visibility, and reopen
  it with `/salve whatsnew` or the About page.

### Changed

- Updated the bundled HammerCore library, which adds the What's new window,
  quiz questions grouped by category and a minimap click fix.

## [1.7.0] - 2026-10-31

### Added

- A **Sorting** settings page. **Sort by** keeps the game's group order
  (the default), or sorts by role or by name. **Role order** picks any order of
  tank, healer and DPS, with members who have no role last. **Your cell** pins
  your own box first or last, and **Reverse order** flips the rest. The preview
  follows the same settings.
- Boxes re-sort when roles change, while in Role mode.
- An **Attach** settings page. **Attach to** DandersFrames or EllesmereUI group
  frames, whichever are loaded. **Left** and **Right** line each cell up with
  its member's frame at the host's spacing, in the host's order, with raid
  groups kept in their own columns or rows. **Top** and **Bottom** keep Salve's
  grid together above or below the host. **Gap** sets the distance, and for
  Left and Right, **Align** (top, centre or bottom of each frame) and
  **Up / down** fine-tune where the cells sit. Salve moves when the host's
  frames move, and uses its saved position whenever the host's frames aren't
  on screen.

### Fixed

- When someone joins or leaves mid-fight, box names now update straight away.
  The boxes themselves still wait until combat ends to rebuild.

## [1.6.5] - 2026-10-27

### Added

- A **Movement (beta)** settings page for root, snare and slow alerts. The
  movement sound, movement text, destination and preview controls moved there
  from Alerts, with a link to Actions for binding movement spells.
- **Enable movement alerts (beta)** turns off all automatic movement text,
  sounds and the orange player-cell cue. Movement-spell bindings and dispel
  alerts keep working. It stays on by default, so existing behaviour doesn't
  change until you switch it off.
- **Include inferred slows (beta)**, off by default. When on, a sharp drop in
  your run speed shows movement text and lights your box orange, pointing at
  your existing movement-spell mouse binding. Inferred slows stay silent.
  Enabling either beta option prints a warning that it may not work correctly.
- Dispel sound coverage for Living Bomb in Ruby Life Pools and Venomfang,
  Icebound Flames, Essence Rend, Tempest and Congealing Bolt in The Venomous
  Abyss.
- Coverage for both Curse of Darkness effects in Windrunner Spire and Energy
  Bomb in Algeth'ar Academy.
- Instance-scoped sound data for Devouring Essence and Curse of Hesitation in
  Torment's Rise, and Void Toxin in Venomfall Deeps.

These 12 entries use reviewed current boss-addon dispel metadata. Sounds still
require the matching cure school and the relevant instance, with dispel sound
alerts enabled. Actual playback of the added entries remains to be checked in
game.

### Changed

- Inferred speed drops no longer show movement text unless **Include inferred
  slows (beta)** is on. Reported roots and snares are unaffected.

## [1.6.4] - 2026-10-18

### Added

- Separate Alerts options for learning scope-change and newly learned-spell chat
  messages, including captured roots and snares. Muting messages keeps learning
  active. Existing message behaviour is retained until the options are changed.

- Orc Shatter Curse as an optional personal dispel on WoW Forever build 70425
  or later. Bind it on Actions to arm only your own cell, leaving ordinary
  class dispels unchanged. A small R cue uses the native Curse filter and
  disappears while its cooldown is active or unreadable. It adds no sound
  alerts. Actual Forever cue behaviour and Bane classification still need a
  client check.

## [1.6.3] - 2026-10-14

### Changed

- Support Retail 12.1.5 (interface `120105`).

## [1.6.2] - 2026-10-11

### Changed

- Group Panel settings by purpose, with one grid-direction selector and one
  position selector each for names and cooldown numbers. Keep existing saved
  preferences, including idle opacity when backgrounds are switched off.
- Move cell tooltip control and reset ownership to the Tooltips page.
- Collapse name, icon and idle-background details when their feature is off;
  clarify layout presets, panel scale and background class colours.

### Fixed

- Suppress movement-removal prompts, sounds and gold cues while the player is
  feared, stunned, silenced or otherwise unable to control their character.
  Clear an existing on-screen prompt and allow a continuing slow to alert once
  control returns. Incapacitated speed no longer establishes the normal baseline.
- Preview dispel-type icons, including size and position, in both preview
  panels. Preview stack counts also work with one unit.
- Limit the Width slider to the supported 200 pixels so reload keeps its value.
- Reset the movement-sweep preview with Reset Panel, and fit the settings
  preview using the selected panel scale.

## [1.6.1] - 2026-10-10

### Added

- **Show box borders** on the Panel page, enabled by default. Turn it off
  alongside **Show units with nothing to dispel** to hide idle plates and
  outlines. The preview uses the same setting.

## [1.6.0] - 2026-09-26

### Added

- A lore quiz: the quest "!" on the About page, or `/salve quiz`, asks five
  questions suited to your client, class and race. **Share result** posts
  the verdict to yourself, Say or Party in one click; it is unavailable in
  combat and during keys, PvP matches and encounters.
- New commands: `about`, `startup`, `minimap`, `reset position`,
  `reset settings` and `toggle`.

### Changed

- Salve now uses HammerCore, the settings, command and chat foundation shared
  by every Consecrated Hammer addon. The login message reads
  `Salve v1.6.0 loaded - type /salve for settings, /salve help for commands`, chat uses
  a gold name prefix, and `/salve help` lists every command.
- Salve's settings window became the shared template, so it looks the same.
  Visibility keeps Display and Position, then Other with the minimap button
  and startup message; handle position is now a dropdown.
- Commands, Troubleshooting and About are the shared pages. About keeps the
  practitioner's notes and "Apply Salve" as a pressable Salve icon.
  `/salve debug` opens the copyable report; **Run diagnostics** on
  Troubleshooting prints the engine and sound report.
- Your minimap, startup-message and settings-window choices carry over.

### Removed

- `/salve options`, `config`, `opt`, `probe`, `handle`, `reset`, `spells`,
  `learn` and `debug copy`; use the bare command, `unlock`, `reset position`,
  `forever` and `debug`.

### Fixed

- Clicking the tick in a dropdown menu now chooses it.

## [1.5.26] - 2026-09-26

### Added

- Curated WoW Forever direct-target dispels: Paladin Purify and Cleanse;
  Priest Cure Disease, Abolish Disease and ranked Dispel Magic; Druid Cure
  Poison, Remove Curse and Abolish Poison; Shaman Cure Poison and Cure Disease;
  and Mage Remove Curse.
- A copy-ready Forever spell report (`/salve forever`) for reporting missing
  spells without allowing arbitrary spell IDs to be bound to group frames.

### Fixed

- Keep Forever spell families separate from Retail, retain existing bindings
  across rank upgrades, and correct Druid Remove Curse to cover Curse only.

## [1.5.25] - 2026-09-25

### Fixed

- Restore Retail AuraContainer binding by assigning the unit before declaring
  the aura slot, while retaining Camelot's required slot-before-unit order.
- Recognise WoW Forever Druid Cure Poison and safely merge legacy spellbook
  results only for the Camelot build when its modern spellbook is incomplete.

## [1.5.24] - 2026-09-25

### Fixed

- Restore pre-dev1 catalogue-based dispel sounds; remove the empty approval
  gate introduced in dev1. Coverage remains scope- and cure-school-based, not
  identical to the cell's live dispellability check.
- Apply the gold movement cue's verified-effect and enabled-remedy checks to
  automatic movement sounds; inferred speed drops no longer play them.
- Distinguish catalogue/learned spell counts from sound-candidate counts in diagnostics.
- Clear the personal movement cue whenever its bound removal is cast, including
  when the player occupies a raid token rather than the literal `player` token.
- Repair malformed saved settings at load time instead of allowing a partial
  sync or edited SavedVariables file to break the panel or settings window.
- Make local staging atomic and runtime-only; it no longer copies hidden files,
  release material or development sources into the installed addon folder.
- Make tag releases run the complete Lua 5.1 and maintenance-tool test suites
  before packaging, and make CI discover every regression test automatically.
- Load Blizzard's AuraContainer before creating Salve's panel and declare its
  aura slots before binding the unit, so WoW Forever registers `UNIT_AURA` and
  can populate the panel.

## [1.5.23] - 2026-09-19

### Fixed

- Let minimap-button collectors such as MinimapButtonBag retain Salve's icon
  in their collapsed menu after a settings refresh.

## [1.5.22] - 2026-09-19

### Fixed

- Recognise Demonology's **Grimoire: Imp Lord** Singe Magic override while the
  Imp Lord cooldown is active, alongside the regular Imp Command Demon path.
- Ignore unstable player speed reports while entering or leaving a world, so
  zone and dungeon transitions cannot trigger a false movement-removal alert.
- Reserve the gold player-cell movement cue for verified roots and snares;
  inferred speed changes no longer light it.
- Restrict automatic dispel sounds to explicitly verified built-in records.

## [1.5.21] - 2026-09-18

### Changed

- Present the Camelot flavour as WoW Forever without beta or testing language.

## [1.5.20] - 2026-09-18

### Changed

- Identify the Camelot TOC as WoW Forever beta and declare the `camelot` load game type.

## [1.5.19] - 2026-09-18

### Fixed

- Publish one package that CurseForge classifies for both Retail and WoW Forever.

## [1.5.18] - 2026-09-18

### Fixed

- Publish distinct Retail and WoW Forever packages with release metadata kept in sync.

## [1.5.17] - 2026-09-18

### Added

- Provisional WoW Forever support through the client-safe Camelot package.

## [1.5.16] - 2026-09-13

### Changed

- The movement chat-tab setting is now a standard dropdown, shown only when
  movement text includes chat output.
- Movement-text previews now honour the selected destination: on-screen,
  selected chat tab, or both.

### Fixed

- Preview wording now matches live alerts: “YOU ARE ROOTED”.
- Dynamic chat-tab dropdown options now use Salve's standard dark menu styling.

## [1.5.15] - 2026-09-13

### Added

- Player-only speed drops now provide a fallback movement-impairment signal
  when Blizzard emits no root/snare event. Ability capabilities, detection and
  alert presentation are separate; only selected actions that explicitly
  remove movement impairment can answer the generic slow alert.
- The player cell now highlights the configured movement-removal action while
  the player is slowed. The cue remains visible while stationary and clears
  when the readable ground-speed value recovers.

### Fixed

- Movement-speed detection keeps a stable normal reference through temporary
  speed boosts, detects a zero ground-speed impairment, and uses the same
  player-cell action cue for reported roots and snares.

## [1.5.14] - 2026-09-13

### Changed

- Player movement diagnostics now retain the readable loss-of-control category,
  spell ID and display text observed at the moment an effect is applied. This
  makes persistent hazards such as Gulf of Memory's Webs diagnosable after the
  transient Blizzard API entry has expired, without adding a location rule.

## [1.5.13] - 2026-09-13

### Changed

- Movement detection and notifications now cover only the player, using the
  player loss-of-control API. Party movement notifications have been removed.
- Personal Freedom text can appear on screen, in local chat, or both. On-screen
  notifications have a draggable preview in Alerts and remember their position.
- Diagnostics report the last player movement detection and text submission.
- Local movement messages can target a chosen chat tab, with fallback to the
  default chat window if the selected tab is closed.

## [1.5.12] - 2026-09-12

### Added

- Warlock Imp support through **Singe Magic**, a friendly Magic dispel that
  removes one effect. Salve enables it only while the Imp's Command Demon
  action is active and refreshes when the Warlock changes demon.

## [1.5.11] - 2026-09-08

### Added

- Map-scoped built-in catalogue activation for outdoor positive observations.
  Alerts now select records by the exact current map as well as by instance.
- Curated positive dispel observations for The Shadow Enclave, The Grudge Pit,
  The Venomous Abyss, Eversong Woods, Zul'Aman and The Coiled Isle.
- Optional combat text for a player or party member affected by a ROOT/SNARE
  that an enabled Blessing of Freedom can answer.

### Fixed

- Blessing of Freedom alerts no longer require a movement spell ID to be in the
  reviewed catalogue. Blizzard's ROOT/SNARE loss-of-control classification is
  sufficient for Freedom's documented universal movement-impaired removal.

## [1.5.10] - 2026-09-04

### Added

- Voidstorm coverage for Seeping Stomp as a verified Blessing of Freedom
  warning.
- A curated alert for Xal'atath's Bargain: Devour. Its native sound alerts
  eligible group members, and an optional self-only floating instruction says
  when you need to dispel yourself.

### Changed

- Alert settings now include **Show self-dispel combat text**, enabled by
  default for reviewed scripted dispels that Blizzard does not give a normal
  dispel-type icon.

## [1.5.9] - 2026-08-30

### Fixed

- Disabling the dispel-type badge now also suppresses Blizzard's implicit glyph,
  so the panel icon toggle is reliable.
- Unified the tooltip anchor selector with Salve's shared, clamped dropdown.

## [1.5.8] - 2026-08-30

### Added

- Configurable cell tooltips, including optional Blizzard unit details, Salve
  actions, spell descriptions, and a selectable tooltip anchor.
- A Blizzard-driven dispel-type badge for Salve cells, enabled by default, with
  panel controls for its size and position.

### Changed

- Fresh profiles keep Blizzard's default unit tooltip off, leaving Salve's
  compact action tooltip as the default hover experience.

## [1.5.7] - 2026-08-29

### Changed

- Folded the Midnight Season 1 and Season 2 sound catalogues into Salve itself.
  The AddOns list now has one Salve entry; runtime registration still selects
  only the current instance's curated spell IDs.

### Fixed

- Disabled cell-based movement warnings when the client cannot safely apply
  their spell-ID filter to friendly units. This prevents non-removable bleeds
  and ground effects from appearing as Blessing of Freedom targets; verified
  movement alerts continue through the dedicated sound path.

## [1.5.6] - 2026-08-29

### Added

- A two-column **Actions** page for rebinding spells, with direct spell
  tooltips, detected dispel schools, self-only movement actions and clear
  movement-area guidance.
- Talent-gated movement actions: Mage barriers appear with Energized Barriers,
  and Wind Rush Totem appears with Shaman's Jet Stream as an area effect.
- Per-action movement sweep colours. Multiple enabled actions can draw their
  own coloured clock-hand cooldown edges concurrently.

### Fixed

- Movement sweep checkboxes now toggle and persist correctly.
- The minimap button follows the minimap edge correctly at non-default scales.
- Settings tooltip labels no longer error when a dynamic label is shown.

### Changed

- Reorganised Commands and About for clearer reference material, including
  in-game `/salve help` at login when startup text is enabled.

## [1.5.5] - 2026-08-29

### Added

- An off-by-default **cell-click audit** in Troubleshooting. It records an
  armed Salve-cell click's timestamp, unit token, binding and selected action
  in a capped, separate SavedVariables block, with a compact JSON export.

### Changed

- Widened copyable diagnostic windows and removed Salve's explicit Raid
  category so it uses Blizzard's default AddOns grouping.

## [1.5.4] - 2026-08-28

### Added

- A redesigned task-based settings window with an in-settings live panel
  preview, presets, modern controls and dedicated Alerts page.
- Separate dispel and snare-removal alert toggles, each with its own test
  control.

### Changed

- Reorganised panel, dispel, visibility, reference and diagnostic settings for
  clearer grouping and consistent visual styling.
- Movement-removal alerts now require an explicitly verified answer before
  appearing on the panel.

## [1.5.3] - 2026-08-28

### Fixed

- The minimap button now follows the minimap's current size instead of using a
  fixed orbit radius, so it stays outside the edge at non-default UI scales.

## [1.5.2] - 2026-08-27

### Changed

- Moved **Copy learned spells** to the top of the **Learned Spells** page, so
  it remains available before the potentially long learned catalogue.

## [1.5.1] - 2026-08-27

### Fixed

- **Learned Spells** now shows and copies Salve's own learned catalogue: the
  readable dispellable auras and Blizzard-reported roots or snares it has
  positively observed. It no longer exports the character's unrelated
  spellbook. The visible list is grouped by location, with **Copy learned
  spells** directly beneath it.

## [1.5.0] - 2026-08-27

### Added

- Movement-impairment alerts now use Blizzard's dedicated Entangling Roots
  end-state sound, with separate test controls for dispel and movement alerts.
- Added a configurable movement-alert colour, so roots and snares that have an
  enabled answer are visually distinct from Blizzard's normal dispel schools.
- Added an edge-only cooldown sweep for the selected movement removal. Casting
  an enabled spell such as Blessing of Freedom now shows that it is unavailable
  without obscuring a simultaneous dispel alert or its cooldown text.
- Added a **Learned Spells** settings page. **Copy learned spells** opens a
  Ctrl+C-ready local export of the current Retail spellbook, including names,
  IDs, spellbook sections and supplied passive/off-spec markers.

### Changed

- Expanded active-specialisation detection for dispels and their passive talent
  upgrades. Salve no longer offers an off-spec action or a school extension
  that the current build cannot actually cast.
- Reworked movement-removal guidance and bindings: personal removals light only
  the player's own cell; ally-targeted removals can answer any group member.
  The Dispels page now labels this directly and displays Blizzard's normal
  dispel colours alongside the independent movement-alert colour.

## [1.4.2] - 2026-08-23

### Fixed

- An old disabled or no-longer-known snare-removal action can no longer reserve
  a mouse chord. Binding an enabled movement removal now replaces that inert
  row instead of reporting `no dispel known` as a binding conflict.

## [1.4.1] - 2026-08-23

### Fixed

- Deferred aura-container rebuilds until the active encounter has fully ended.
  Learning a new movement effect during a pull can no longer retire working
  dispel bindings in a brief unlocked phase and leave the panel unlit for the
  rest of the encounter.
- Native aura-sound registrations now observe the same encounter boundary, so
  an intermediate combat-unlocked phase cannot clear working alerts and replace
  them with transient registration failures.

## [1.4.0] - 2026-08-22

### Added

- `/salve debug copy` opens a selectable diagnostics report with cooldown-cast,
  duration-object and widget-application evidence.
- Added newly discovered, verified dispellable spells to the Season 2
  load-on-demand catalogue. With alerts enabled, the configured sound can now
  trigger when one of these auras is first applied to a current group member in
  its matching location; stack increases and removals do not trigger it.

### Changed

- Moved Salve's six settings pages into a position-persistent movable window;
  Blizzard's AddOns list retains a small Salve launcher page. Appearance and
  Visibility now use compact sections, a five-player live-preview toolbar and
  dependent controls that disappear when they do not apply. Clear-cell class
  colours now live with the other inactive-unit settings, and Overall scale is
  now the more explicit UI scale.
- Added Blizzard-style Fill and Frames grow from dropdowns. Row layouts can
  grow from the left or right, while column layouts can grow from the top or
  bottom; the selected edge remains fixed as the roster grows.
- Show Salve now uses Blizzard's native dropdown and menu styling, including its
  standard dropdown indicator, while retaining combinable visibility rules.
- Aura learning is now always active. Salve records only readable, location-
  scoped group aura metadata in its separate learned-data block; private auras
  remain inaccessible. The former setting and on/off commands have been removed
  from the normal interface.
- Reworked the Dispels page so every detected dispel and experimental
  snare removal has its mouse binding on the same row. Snare-removal actions can
  now be bound directly to Salve cells; personal actions light only the player's
  cell, while party-wide actions can light and cast on any group member.
- Replaced the miniature Settings preview with a full-size test panel at
  Salve's actual saved screen position. Group size, clear or dispellable state,
  cooldown state and appearance controls update it immediately through the same
  box styling and layout code as the live panel. The dispellable state lights a
  realistic one or two group members rather than the whole roster. It closes
  with the settings window and automatically gets out of the way when combat
  starts, but remains visible while navigating between settings pages.

### Fixed

- Fixed equal-count talent replacements, such as Blink changing to Shimmer,
  refreshing the available actions and secure bindings immediately.
- Disabling an unbound experimental snare removal no longer freezes the
  automatic dispel bindings into a custom profile.
- Fixed the Dispels page initially omitting root/snare escape spells until the
  player visited another Settings page. Its sections now reflow from the actual
  detected dispels, escapes and bindings instead of reserving blank rows.
- Restored the real dispel cooldown sweep removed in 1.3.2 without bringing
  back global-cooldown noise. Only a successful, readable player dispel arms a
  refresh, deferred one event-loop tick so Blizzard supplies the spell's own
  duration object. Live validation showed Cleanse Toxins' eight-second cooldown
  while ordinary casts remained ignored.

## [1.3.2] - 2026-08-17

### Added

- Promoted five live captures from Vaults of Atal'Utek into the Season 2
  catalogue: four dispellable effects and the Snared movement impairment.

### Fixed

- `/salve version` reports the installed version and revision instead of
  opening Options. Removed the remaining spell-cast cooldown refresh path so
  non-dispel global cooldowns cannot sweep Salve cells.

## [1.3.1] - 2026-08-17

### Fixed

- Aura logging now clearly states that it remains enabled until turned off,
  rather than incorrectly describing the old session-only behaviour. The
  settings UI, slash-command feedback and documentation explain that it records
  readable group aura metadata, cannot learn private auras, and is optional to
  keep normal operation free of aura-event listeners.
- With learning enabled, roots and snares reported by Blizzard's
  loss-of-control feed are captured automatically for group members. The manual
  `/salve snared` command has been removed; it was not usable while healing a
  Mythic+ pull.

## [1.3.0] - 2026-08-17

### Added

- **Roots and snares (alpha).** These carry no dispel school, so Salve's normal
  filter never saw them. A second engine-driven overlay now outlines a cell when
  a captured movement-impairing effect is on it, drawn as a border so a cell
  that is also dispellable still shows its dispel colour underneath.
- Per-class escape list on the Dispels page. Nothing is enabled until you tick
  it: several candidates are mobility rather than a true removal, and some are
  talent-gated, so which ones count is your call rather than Salve's.
- Party-wide escapes (Blessing of Freedom, Tiger's Lust, Master's Call) light
  anyone's cell. Personal ones (Blink, Wraith Walk, shapeshift and the rest)
  light only your own, because you cannot Blink someone else out of a root.
- `/salve snared` captures whatever is impairing you right now, and
  `/salve snares` lists what has been captured.

### Changed

- Learning no longer switches itself off on zone change, reload or logout. It
  re-scopes instead. Traffic is light in practice, and for movement-impairing
  effects learning is the primary data source rather than a diagnostic.

### Known limitations

- The curated movement list is nearly empty by design. Blizzard's journal
  describes only boss abilities, and dungeon roots and snares come almost
  entirely from trash, so a database join across the whole Season 1 and
  Season 2 pool yields three spells. `/salve snared` is how this fills in.

## [1.2.0] - 2026-08-17

### Added

- Hover tooltip on every cell, naming the unit and listing what each bound
  mouse button will cast on them. Built from your live bindings, so it follows
  custom assignments and specialisation changes. On by default, with a toggle
  on the Salve page.

### Changed

- The cooldown swipe now shows only the dispel's own cooldown. It previously
  refreshed on `SPELL_UPDATE_COOLDOWN`, which fires on every global cooldown,
  so cells swept for a second and a half whatever you cast and the swipe
  carried no information.

### Fixed

- Release notes now conform to Keep a Changelog, so CurseForge sections each
  release instead of rendering the whole history as one block. Only the
  released version's notes are published.

## [1.1.0] - 2026-08-16

### Added

- Expanded alert-sound coverage to all eight Midnight Season 2 Mythic+
  dungeons using current Mythic Dungeon Tools dispel metadata, Blizzard DB2
  spell categories and four live learning captures.
- Added 52 catalogue records, bringing the Season 2 Mythic+ pool to 62
  source-backed spell IDs.

### Changed

- Updated instance 2993 to its live in-game name, Altar of Rezan.

## [1.0.0] - 2026-08-16

First stable release.

### Added

- Load-on-demand Midnight Season 1 and Season 2 sound catalogues. Only data for
  the current dungeon or raid loads, and only spell schools the character can
  remove are registered.
- Blizzard-driven Cleanse cooldown sweeps and countdown text on every cell.
- Scrollable Salve, Visibility, Dispels, Troubleshooting, Commands and About
  pages with short tooltips and per-page reset actions.
- A pinned 1–40 player preview for layout, clear/dispellable state, cooldown,
  names, stack counts, class colours, sizing and text placement.
- Configurable name and cooldown text size/alignment, clear-cell class colours,
  and eight drag-handle anchors.
- Temporary location-scoped aura logging for catalogue diagnostics. It turns
  itself off on zone change, reload and logout.
- Copyable diagnostics, `/salve debug`, optional startup message, CurseForge
  metadata, release screenshots and a complete in-game command reference.

### Changed

- Detection now uses Blizzard's broad harmful-aura candidate filter narrowed to
  the dispel schools the current character can remove. This catches manually
  curable dungeon and legacy effects omitted by the raid-only flag.
- Alert sound defaults off and uses the bundled GPL-compatible Decursive alert.
- Learning mode is opt-in and session-only instead of always listening.
- Clean cells use Blizzard artwork and persistent borders rather than flat,
  merging boxes.
- `/salve probe` remains as a compatibility alias for `/salve debug`.

### Fixed

- Secret or unreadable legacy auras no longer produce learning-mode Lua errors.
- Duplicate automatic click bindings are collapsed and removed visibility
  conditions are cleared from existing profiles.
- Cooldown widgets render outside Blizzard's sealed aura-button subtree.
- Sound and learning modules remain dormant when both features are disabled.
- Options pages stay within the settings frame and refresh reliably after
  changes, resets and specialisation swaps.

## [0.1.0] - 2026-08-15

Beta release.

### Added

**The panel**

- One box per group member, coloured by debuff type, click to cleanse.
- Left click dispels. Where a specialisation has a second dispel covering other
  schools, it is bound to right click automatically.
- Stack counts, rendered by the game engine.
- Drag handle beside the panel, and a minimap button.

**Supported specialisations**

- Paladin, Priest, Druid, Shaman, Monk, Evoker and Mage. The dispel is detected
  from your current specialisation and follows it when you change.

**Options**

- Settings panel in **Options → AddOns → Salve**, across Layout, Appearance and
  Dispel pages.
- Panel size, columns, spacing, scale and position.
- Unit names, stack counts, and how clean members are shown.
- Where the panel appears: solo, party, raid.

**Other**

- LibDataBroker launcher, registered only when another addon has already loaded
  LibStub. Salve embeds no libraries and depends on none.
- `/salve probe` engine diagnostics.
- Optional native aura alert sound, off by default. Load-on-demand Midnight
  Season 1 and Season 2 modules register only the current instance's verified
  IDs and only schools the current character can remove.
- Opt-in, group-scoped `/salve learn` diagnostics for readable catalogue gaps.

[1.4.1]: https://github.com/consecrated-hammer/Salve/releases/tag/v1.4.1
[1.5.2]: https://github.com/consecrated-hammer/Salve/releases/tag/v1.5.2
[1.5.1]: https://github.com/consecrated-hammer/Salve/releases/tag/v1.5.1
[1.5.0]: https://github.com/consecrated-hammer/Salve/releases/tag/v1.5.0
[1.4.0]: https://github.com/consecrated-hammer/Salve/releases/tag/v1.4.0
[1.3.2]: https://github.com/consecrated-hammer/Salve/releases/tag/v1.3.2
[1.3.1]: https://github.com/consecrated-hammer/Salve/releases/tag/v1.3.1
[1.3.0]: https://github.com/consecrated-hammer/Salve/releases/tag/v1.3.0
[1.2.0]: https://github.com/consecrated-hammer/Salve/releases/tag/v1.2.0
[1.1.0]: https://github.com/consecrated-hammer/Salve/releases/tag/v1.1.0
[1.0.0]: https://github.com/consecrated-hammer/Salve/releases/tag/v1.0.0
[0.1.0]: https://github.com/consecrated-hammer/Salve/releases/tag/v0.1.0
