# Salve

**Decursive-style dispelling, one click per party member.**<br>_One click to cleanse them all, and in the options bind them._

[![Retail](https://img.shields.io/badge/retail-supported-4c9a7a?style=flat-square)](https://www.curseforge.com/wow/addons/salve) [![WoW Forever](https://img.shields.io/badge/wow%20forever-supported-4c9a7a?style=flat-square)](https://www.curseforge.com/wow/addons/salve) [![Release](https://img.shields.io/github/v/release/consecrated-hammer/Salve?style=flat-square&color=4c9a7a&label=release)](https://github.com/consecrated-hammer/Salve/releases) [![License](https://img.shields.io/badge/license-GPL--3.0-4c9a7a?style=flat-square)](https://github.com/consecrated-hammer/Salve/blob/main/LICENSE.txt)

[![Discord](https://img.shields.io/badge/discord-join-5865F2?style=flat-square&logo=discord&logoColor=white)](https://discord.gg/z3xKxRygDc) [![GitHub](https://img.shields.io/badge/github-source-6e7681?style=flat-square&logo=github&logoColor=white)](https://github.com/consecrated-hammer/Salve) [![Buy Me a Coffee](https://img.shields.io/badge/buy%20me%20a%20coffee-support-FFDD00?style=flat-square&logo=buymeacoffee&logoColor=black)](https://buymeacoffee.com/consecratedhammer)

Questions, bugs or ideas? Come say hi on the [Consecrated Hammer Discord](https://discord.gg/z3xKxRygDc). Bug reports go in `#bug-reports`, or you can open a [GitHub issue](https://github.com/consecrated-hammer/Salve/issues).

---

Salve gives you one box per group member. When someone picks up a debuff you can remove, their box lights up with that debuff type's colour and icon, and you click it to cleanse them. As a long-time Decursive user, I wanted to keep that simple rhythm: see the colour, click the box, cleanse the party.

## What it does

- **One box per group member**, in a small grid you can size and place anywhere.
- **It lights up straight away.** A box shows the dispel type's colour and icon (Magic, Curse, Poison or Disease) the moment that member catches something _you_ can remove, and dims when they're clean. Stack counts are drawn by the game itself.
- **A little sparkle for Fear.** A cell glitters when you can dispel crowd control, so a Fear stands out from a slow. Prefer it plain? Turn off **Crowd control sparkles** in the preview or under **Panel > Cells** to keep just the gold outline.
- **One click to cleanse.** Left click uses your primary dispel. If your spec has a second dispel covering other schools, it goes on right click automatically. Every detected action can be rebound.
- **Every dispelling class:** Paladin, Priest, Druid, Shaman, Monk, Evoker, Mage and Warlock. Your spells are picked up automatically when you change spec or, for Warlocks, when your demon changes.
- **Movement removal for you.** Bind a spell like Blessing of Freedom on the Key Bindings page and your own box shows that spell's icon as a small badge when Blizzard reports a root or snare on you, with optional on-screen or chat text. These movement alerts are in beta and live on the **Movement (beta)** page.
- **Optional sound alerts** for known and learned dispellable debuffs, with their own volume control.

## Getting started

Install, then type `/salve` for settings.

The panel starts in the centre of your screen with a small gold grip above it. Drag the grip to move it (the boxes themselves are buttons, so the panel can't be dragged directly). Use `/salve lock`, or right-click the minimap button and pick **Hide drag handle**, to hide the grip once you're happy with it.

## Commands

| Command | What it does |
| --- | --- |
| `/salve` | Open settings |
| `/salve toggle` | Show or hide the panel |
| `/salve lock` / `unlock` | Hide or show the drag grip |
| `/salve reset position` | Put the panel back in the centre |
| `/salve profile` / `profile <name>` | List layout profiles, or switch to one |
| `/salve forever` | Copy a WoW Forever cure and spellbook report, handy for bug reports |
| `/salve whatsnew` | Show what's new in recent releases |
| `/salve whatsnew reset` | Bring back the What's new popup and "!" (for testing) |
| `/salve cooldowns` | Show how the cooldown icons read each spell; works in combat |
| `/salve snares` | List the root and snare spell IDs Salve has captured |
| `/salve learned` / `learned clear` | Show or clear the learned spell catalogue |

Every Consecrated Hammer addon also has `help`, `version`, `about`, `debug`, `startup`, `minimap`, `reset settings` and `quiz`.

## Detected actions

The **Key Bindings** page only lists spells your character knows. Empty movement groups stay hidden; mouseover choices follow the spell pool. Click a spell on the right, then the mouse button you want, and it joins the bound list on the left; the x beside it removes it. Movement actions stay off until you bind them. "Free the group" is a ground-placed spell, so drop it where the affected players can reach it.

| Class | Dispels | Free an ally | Free the group | Free yourself |
| --- | --- | --- | --- | --- |
| Paladin | Cleanse: Magic, Poison, Disease; Cleanse Toxins: Poison, Disease | Blessing of Freedom; Blessing of Protection | None | Divine Shield |
| Priest | Purify: Magic, plus Disease with Improved Purify; Purify Disease: Disease | None | None | None |
| Druid | Nature's Cure: Magic, plus Poison/Curse with Improved Nature's Cure; Remove Corruption: Poison, Curse | None | None | Travel Form; Cat Form |
| Shaman | Purify Spirit: Magic, plus Curse with Improved Purify Spirit; Cleanse Spirit: Curse | None | Wind Rush Totem (Jet Stream only) | Spirit Walk; Ghost Wolf |
| Monk | Detox (Mistweaver): Magic, plus Poison/Disease with Improved Detox; Detox: Poison, Disease | Tiger's Lust | None | None |
| Evoker | Naturalize: Magic, Poison; Expunge: Poison; Cauterizing Flame: Poison, Curse, Disease | None | None | Hover |
| Mage | Remove Curse: Curse | None | None | Blink; Shimmer; Ice Block; barriers with Energized Barriers (snares only) |
| Hunter | None | Master's Call | None | None |
| Death Knight | None | None | None | Wraith Walk; Death's Advance |
| Demon Hunter | None | None | None | Fel Rush; Vengeful Retreat |
| Rogue | None | None | None | Shadowstep; Sprint |
| Warrior | None | None | None | Heroic Leap |
| Warlock | Singe Magic (via your Imp) | None | None | Demonic Circle: Teleport |

Talent-gated actions only show up when you know both the spell and the talent that enables it. Jet Stream and Energized Barriers remove snares, not roots.

On WoW Forever, Salve uses that client's own dispels instead: Paladin Purify and Cleanse, Priest Cure Disease, Abolish Disease and Dispel Magic, Druid Cure Poison, Abolish Poison and Remove Curse, Shaman Cure Poison and Cure Disease, and Mage Remove Curse. If one of yours is missing, `/salve forever` copies a report you can paste into `#bug-reports`.

Orcs on WoW Forever can also bind **Shatter Curse** under
**Personal dispels**. It starts unbound and works only on your own cell.
A small **R** cue marks a Curse while the racial is ready; it stays hidden
when readiness is unavailable. Ordinary class dispels keep their bindings.
This action adds no sound alerts. More detail is in the [personal-dispel notes](https://github.com/consecrated-hammer/Salve/blob/main/docs/forever-personal-dispels.md).

## Settings worth knowing

A small profile icon marks settings saved in the current layout profile. Each affected tab has one legend; unmarked settings are shared across profiles.

**Theme**, at the bottom of the settings window, has twelve looks to choose from, or **Random**. On WoW Forever it starts matched to your race.

The settings pages are **Panel** (Layout, Cells, Names and icons, Members), **Key Bindings**, **Cooldowns** (On cells, Bar, Lockouts), **Alerts**, **Tooltips**, **Position**, **Visibility** and **Profiles**, then **Learned Spells**, **What's new**, **Commands**, **Troubleshooting** and **About**. Search includes settings hidden by a parent switch; selecting one highlights the switch that reveals it.

- **Preview.** The Panel page can show a full-size test panel at the panel's saved position, with controls for group size, clear or dispellable boxes and cooldowns, so you can set it up without waiting for someone to get cursed. It closes with the settings window or when combat starts.
- **Panel controls.** **Fill** picks rows or columns and **Start corner** picks where the first cell goes. Names and cooldown numbers each have one position selector. Name, icon and idle-background details appear when enabled; switching backgrounds off remembers their opacity. Tooltips have their own page and reset. Lit cells also show Blizzard's own debuff tooltip, since addons can't read debuffs in combat; **Show Blizzard debuff tooltip** turns it off.
- **Out of range fading.** Cells fade for group members out of your dispel's range. **Out of range opacity** on the Cells tab sets how faded, and 100% turns it off. Your own cell never fades.
- **Live preview.** **Show live preview** at the top of Panel, Cooldowns, Alerts and Position opens the panel in its own window, at actual size, with the cooldown bar and drag handle. Drag it near a settings edge to snap it alongside, or drag away to detach. Visibility > Settings window has **Snap preview to settings**. Its free position is saved separately from the real panel. It stays open while you change pages and closes with settings (or turn on **Open with settings** in the window). **Keep in front**, on by default, keeps it above the settings window; turn it off and whichever you click comes to the front. It only shrinks if your layout wouldn't fit on screen, and says so. **Show on screen too** also shows the test panel where Salve sits, which is the one to use when attached Left or Right to another addon's frames. Under **Show**, sample states mix freely: **Dispellable debuff** (colour, type icon at its size and position, two stacks), **Dispel on cooldown**, **Movement sweep**, **Rooted** (the badge on your own cell) and **Lockout** (on a cell, the bar or both, per Show on). The dispel starts ready so the debuff reads clearly. If a ticked state can't show, for example lockouts are off or nothing bound causes one, the note under the controls says why.
- **Right-click menus.** Right-clicking the minimap button opens a small menu: **Salve settings**, **Profiles**, **Hide drag handle** (or **Show drag handle**), then your profiles with the active one ticked. **Minimap right-click** on Visibility switches it to opening settings instead. **Handle right-click** gives the drag handle the same menu, or settings.
- **Visibility > When to show** is one list of when Salve is up: Always, Never, or a Show and a Hide tick for combat, group, place, mounts and target. Hide always wins. Flights are ticked to hide by default, which takes the panel, its handle and cooldown bar, and the on-screen movement text away until you land. Combat, group, target, mounted and vehicle ticks follow along mid-fight. Places, leading and flights catch up as soon as combat ends, because the game won't let addons show the panel mid-fight.
- **Visibility > Hide idle cells** hides cell backgrounds, outlines, names and role or raid icons on every cell. Debuff and other active cues still show. Hidden cells still take clicks in and out of combat and show tooltips if enabled. Turn it off to restore your usual appearance. **When to show** still controls whether the panel is present. The drag handle and cooldown bar keep their own settings.
- **Show unit names** is off by default because names don't fit in the default 20 × 20 boxes. Turn it on and widen the boxes to about 95 if you'd like names.
- **Start corner** grows the grid from any corner, for rows or columns. That corner stays put as the group changes, so **Bottom left** adds new rows above the first one rather than down into your action bars, and lining Salve up with your unit frames stays easy.
- **Profiles** keeps separate layouts for different group sizes. You start with Party, Raid 20 and Raid 40, each holding its own position and grid (cells per row, spacing, cell size, scale and start corner). You can tick unit names, sorting, the cooldown bar, visibility or attach into profiles too, and add, copy, rename or delete profiles on the **Profiles** page. Switch from the Profile dropdown at the top of the Panel page, right-clicking the minimap button or the drag handle, or `/salve profile <name>`. **Auto-switch** is off until you pick **Switch automatically** or **Ask first**. It then follows rules you can edit (group type, size, instance type), checking when you join or leave a group, enter an instance or the group size changes. A switch always waits until combat ends.
- **Sorting** has its own page. It keeps the game's group order by default. You can sort by role, in any tank, healer and DPS order, or by name, pin your own box first or last, and reverse the rest. Sorting only happens out of combat, because the game won't let addons move protected boxes during a fight. If the group changes mid-fight, names update but the order waits until combat ends, so a box can briefly be in the "wrong" place. Members with no role, or whose name the game keeps private, go last in their group order.
- **Attach** lines Salve up with DandersFrames or EllesmereUI group frames. Left or Right puts each cell beside its member's frame, at the same spacing and in the host's order, with raid groups kept apart. Top or Bottom keeps Salve's grid together above or below the host's frames, filled in the host's order. Salve moves when those frames move, even mid-fight. Re-aligning after a mid-fight reshuffle waits until combat ends, and Salve uses its saved position whenever the host's frames aren't on screen. The drag handle is hidden while attached.
- **Cooldowns** holds the cooldown display. **Sweep style: Icon** moves the cooldown sweep off the whole cell onto a small spell icon that only shows while the spell is on cooldown. **Auto**, the default, does that when names are visible and uses the whole-cell sweep when names are off or suppressed by **Hide idle cells**. The **cooldown bar** puts icons for the spells bound on Key Bindings beside the grid, showing each one while it's on cooldown, or dimmed when ready if you turn on **Show when ready**. Salve still never reads cooldown times; it asks the game whether a spell is on cooldown, and where the game won't say mid-fight, it lets the game fade the icon itself. If neither works, the icon stays visible rather than hide a cooldown you need to know about. **Show lockout debuffs** shows Forbearance on the cooldown bar, with the name of whoever you just cast Blessing of Protection (or similar) on, or on their cell if you prefer. The game won't let addons read that debuff on other players, so Salve times it from your own casts and can't see another paladin's.
- **Show click hint**, on Panel > Cells and off by default, puts the click that cures the debuff on a lit cell: L, R or M, or a number for side buttons, with a small a, c or s first for Alt, Ctrl or Shift. The game picks the letter from the debuff's type, so Salve never reads it. Personal cures that only work on you don't get a letter.
- **Show cell borders** controls the outlines around all boxes, including the preview. For a quieter panel, use **Visibility > Hide idle cells**. Use `/salve lock` to hide the drag handle too.
- **Pets.** When you know a group dispel, Salve monitors your active pet in solo play and active pets in your party. Use **Panel > Members > Pets** to turn off your own pet or party pets separately. Both switches are on by default and apply across layout profiles. Pet cells and catalogue dispel sounds are available outside raids. Summons and dismissals that change the panel wait for combat or the encounter to end when the roster is locked.
- **Alert sounds** are off by default. Turn on **Play dispel alert sound** under **Alerts** to hear built-in and learned debuffs that match the cures you know. Some built-in sounds apply anywhere on WoW Forever. Personal learned alerts stay in the zone or instance where Salve saw the debuff and can play on later applications. Turn off **Include learned debuffs** to hear only built-in alerts. Roots and snares on you use a separate sound. **Dispel volume** turns the dispel sound down in 10% steps, and **Quieter in groups** uses a lower **Group volume** in parties and raids, including for a single alert. **Repeat delay** stops the same debuff on the same player sounding again for 2 seconds by default; different debuffs and players still sound. Every sound has a test button. On WoW Forever the built-in list also includes about 1,070 debuffs taken from the game's own data. Under **Chat messages**, you can mute learning messages while Salve continues to record spells.
- **Movement alerts (beta)** on Alerts holds the automatic root and snare alerts. Turn off **Enable movement alerts** to stop all movement text, sounds and the movement badge while keeping your movement-spell bindings and dispel alerts. **Also alert on sudden slows** is off by default. When it's on, a sharp drop in your run speed also shows movement text and the movement badge, pointing at the mouse button you bound for Freedom or similar. Salve can't tell whether an inferred slow is removable, so it may not work correctly, and it never plays a sound. Bindings stay on the Key Bindings page; each bound movement spell's sweep colour and **Show sweep** switch are under **Cooldowns > On cells > Movement sweeps**.
- **Learned spells.** Salve records the readable dispellable debuffs and reported roots and snares it sees, grouped by location, which helps improve the built-in list. **Copy learned spells** on the Learned Spells page gets it ready to paste, and `/salve learned clear` empties it.

## Limits

These aren't oversights. Midnight made debuff details private to addons, so Salve hands the game a filter for _harmful auras this character can remove_ and the game decides which boxes light up, and with which colour and icon. That keeps Salve working, but it means:

- **It can't prioritise or hide individual debuffs.** That needs debuff details that addons can't use for this any more.
- **Dispel colours and icons can't be changed.** The game owns them, and they follow your colourblind settings. The cooldown sweep colour for each movement action can be set on **Cooldowns > On cells**.
- **Sound alerts only cover Salve's built-in list and the debuffs it has learned.** They can miss a debuff the box still lights up for, and they can't play for private auras.
- **Movement alerts are for you only.** Roots and snares on other players aren't reported.

## Screenshots

![All clear](https://media.forgecdn.net/attachments/1889/940/screenshot-2026-08-22-151235-png.png)

All clear.

![Time to click](https://media.forgecdn.net/attachments/1889/941/screenshot-2026-08-22-151216-png.png)

You really should be clicking that.

![On cooldown](https://media.forgecdn.net/attachments/1889/939/screenshot-2026-08-22-151247-png.png)

Waiting for that cooldown.

## Licence

GPL v3, see [LICENSE.txt](https://github.com/consecrated-hammer/Salve/blob/main/LICENSE.txt). The alert sound `Sounds/AfflictionAlert.ogg` comes from Decursive by Archarodim and is used under GPL v3.

## Mouseover keys and extra cells

On Key Bindings, bind each dispel separately, either to a cell click or to a
mouseover key. Combined dispel actions are no longer offered: the two-spell
macro did not reliably choose the needed cure. Old combined cell bindings and
keys are removed; their chords stay unassigned until you choose a spell.
Individual dispels keep their existing bindings.

Panel > Members controls the extra Target or Focus cell for friendly players
outside your group. New profiles enable Target. Panel > Names and icons controls
role and raid-marker badges; new profiles show the marker, or the role when
there is no marker. Existing saved choices are preserved.

## Adding settings

Use `ns.Options.Section` and `ns.Options.Flow` or `ns.Options.Tab` so controls share their page's search index and hidden sections close up. Give every control a unique label within its page or tab. Standard HammerCore controls register themselves; custom buttons and lists must call `O.RegisterRow(parent, control, label)`. Add useful search terms to the control hint. A hidden section must set `hcParentRow` to the registered control that reveals it.

Run `lua5.1 tests/test_settings_search.lua` and the full addon suite after adding settings. The search test checks both clients for missing registrations, duplicate labels, search matches and hidden-control routing. Extend its custom-control expectations when adding controls outside the standard row widgets.
