# RetailSpecIconsForever

<p align="center"><img src="https://raw.githubusercontent.com/Bruno-Wellick/RetailSpecIconsForever/main/distribution/logo-fantasy.png" alt="RetailSpecIconsForever logo: gold RSIF FOREVER emblem with turquoise arcane light" width="256" height="256"></p>

[Español](README.md) · **Author: Bruno Wellick**

Original retail specialization artwork for **WoW Forever/Camelot, interface 16001**. The addon changes icons in confirmed talent-branch contexts while keeping game names, identities, talents and behavior intact. It references Blizzard's original artwork already available in the client; it does not install an alternative art pack or modify game archives.

**Validation status:** source review and automated tests are available. Visual rendering, combat restrictions and taint still require testing inside WoW. English UI behavior is covered by `enUS` and `enGB` fixtures; these are not in-game test results.

## Installation

Download the main ZIP from [GitHub Releases](https://github.com/Bruno-Wellick/RetailSpecIconsForever/releases). Version 0.2.1 is a beta; in-game validation remains pending.

1. Download the main `RetailSpecIconsForever` release ZIP and close the game.
2. Extract its single `RetailSpecIconsForever` folder into `_forever_/Interface/AddOns/`.
3. Confirm that `Interface/AddOns/RetailSpecIconsForever/RetailSpecIconsForever.toc` exists, without an extra nested folder.
4. Enable the addon in the character selection addon list, then enter the game.

In **WowUp**, select the Forever installation and use **Get Addons → Install from URL** with `https://github.com/Bruno-Wellick/RetailSpecIconsForever`. Select the **Beta** channel if needed. Use the repository URL to receive updates. URL installation does not establish WowUp Hub search indexing.

Supported integrations activate automatically when their UI is available. You do not need to select a specialization, choose an icon style or run a command to activate them. No external UI suite or minimap button is required.

Compatibility checks the native Forever project, interface and required APIs rather than an exact patch number. Each resource must resolve to its expected native identifier. TalentsForeverBook must retain its public render methods and verified nine-class/27-branch model. Compatible maintenance updates therefore remain enabled automatically; changes to these contracts can still require an addon update.

Retail, Classic Era and other incompatible clients are not supported. Missing, restricted or uncertain information preserves the host's icon.

## What it covers

| Surface | Coverage |
|---|---|
| Blizzard talents | Own and inspected talent-branch headers |
| Blizzard spellbook | Talent-branch category tabs |
| TalentsForeverBook | Branch headers when its data and rendering contracts match |
| Other addons | Optional integration through the documented API |

The mapping contains all **27 Forever branches**. **25** use the permitted original retail artwork by default. Some native icons already use exactly that artwork, so an enabled replacement may look unchanged.

- **Rogue Combat stays original.** It never becomes Outlaw.
- **Merged Druid Feral Combat stays original.** Cat form, bear form and group role do not split the branch into Feral or Guardian.
- **Hunter Survival uses original retail Survival artwork by default as an explicit visual override.** This does not claim that Forever's hybrid design has the same identity as modern retail Survival, or change its gameplay. Its retail icon can be disabled independently.

Spell icons, auras, items, individual talent nodes, class icons, roles and portraits are not converted into specialization icons. The addon does not infer a player's specialization from equipment, spells, forms or talent-point majorities, and does not run a global inspection service.

The reviewed versions of Details!, BetterBlizzFrames and BetterBlizzPlates do not establish sufficient branch provenance for this policy. Blizzard's damage meter also lacks the required public branch identity. Their icons are preserved; visual compatibility with those products is not advertised. See the [coverage matrix](docs/coverage.md) for precise limitations.

## Language and controls

The UI selects **English automatically for `enUS` and `enGB`**, Spanish for `esES` and `esMX`, and English fallback for other locales. Native identities and mappings are independent of translated names. Commands are the same in every language.

| Command | Action |
|---|---|
| `/rsif` | Global, integration and branch options |
| `/rsif all` | Enable all supported integrations and all 25 permitted retail replacements |
| `/rsif preview` | Original / Retail / Result comparison for all 27 branches |
| `/rsif status` | Client capabilities, integrations, mapping and fallback reasons |
| `/rsif debug` | Toggle additional diagnostics; off by default |
| `/rsif widget` | Inspect only the widget under the pointer and up to six accessible direct regions |
| `/rsif on` / `/rsif off` | Enable or disable globally |

In **Use retail specialization icons**, a checked box uses retail artwork; an unchecked box preserves the host icon. Combat and merged Feral remain unchecked and locked. **Apply all** performs the same action as `/rsif all`; ordinary global reactivation preserves your later per-branch and per-integration choices.

Preferences survive `/reload`. A one-time upgrade migration repairs legacy preservation settings that could leave only Survival enabled. Later choices are retained until you explicitly use **Apply all** again.

Disabling an integration releases its associations and requests the host's current presentation. Requested redraws wait until combat ends when necessary. Later icon writers are allowed to win; status can report a conflict, and the affected integration can be disabled. There is no permanent UI search loop or player-history log.

## Extensions and testing

Other addon authors can use the small, optional [public API](docs/API.md) to resolve known identities, apply or release registered textures, generate rich-text icons and receive configuration changes. A consumer without this API continues to display its normal icon. This does not provide automatic compatibility with every future addon.

The separate [BG example](examples/RSIF_BGExample/README.md) demonstrates an executable integration with its own neutral texture. It is an example, not support for a real BG product. Install its separate ZIP only if you want to test it; the copy nested under `examples/` is not loaded by WoW.

Further technical documentation: [mappings and exceptions](docs/equivalences.md), [resources](docs/resources.md), [sources and licenses](docs/sources.md), [manual game checks](docs/manual-testing.md) and [validation results](docs/validation.md). These detailed documents are currently in Spanish. Contract checks on later patches do not rehash image pixels or establish the absence of taint.

## Uninstallation and license

Close the game and remove only `Interface/AddOns/RetailSpecIconsForever`. Remove `RSIF_BGExample` separately if installed. To reset preferences as well, optionally remove `RetailSpecIconsForever.lua` and its `.lua.bak` from the account's SavedVariables folder. Leave other addons and settings intact.

Addon code and documentation are distributed under the [MIT license](LICENSE). World of Warcraft and its artwork belong to Blizzard Entertainment; Blizzard artwork is referenced from the client and is not redistributed in this package.
