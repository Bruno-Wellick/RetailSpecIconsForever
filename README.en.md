# RetailSpecIconsForever

<p align="center"><img src="https://raw.githubusercontent.com/Bruno-Wellick/RetailSpecIconsForever/main/distribution/logo-fantasy.png" alt="RetailSpecIconsForever logo: gold RSIF FOREVER emblem with turquoise arcane light" width="256" height="256"></p>

[Español](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/README.md) · **Author: Bruno Wellick** · **Version 0.2.1 — Beta**

**Original retail specialization icons for the corresponding talent branches in WoW Forever.** RetailSpecIconsForever changes presentation in confirmed contexts while preserving game names, identifiers, talents and behavior. It references original Blizzard resources available in the client, using retail **12.1.5.70783** as its artwork reference. It is not an alternative art pack and does not modify game files.

Designed for **WoW Forever/Camelot, interface 16001**, with no mandatory dependencies, external UI suite or minimap button. English and Spanish interfaces are included.

**Validation status:** source reviews, resource audits and automated tests are available. Visual rendering, actual combat behavior and the absence of taint still require testing inside WoW. This is a beta release; mocked tests do not establish native client compatibility.

## Quick start

1. Install the main ZIP and enable **RetailSpecIconsForever** in the addon list.
2. Enter the game and open talents or the spellbook. Supported surfaces update automatically when their UI is available.
3. Use **/rsif preview** to compare all 27 branches, or **/rsif** to adjust settings.

You do not need to choose your specialization manually, import a profile or select an icon provider. If existing preferences preserve originals and you now want all permitted replacements, use **Apply all** or **/rsif all**. This enables the addon and supported integrations and restores the 25 eligible branches; the two mandatory exceptions remain intact.

## Installation and downloads

### GitHub or manual installation

Download **RetailSpecIconsForever-0.2.1-forever.zip** from [GitHub Releases](https://github.com/Bruno-Wellick/RetailSpecIconsForever/releases). Use the attached addon archive, not GitHub's automatically generated “Source code” ZIP. The BG example is a separate optional download.

Close the game and extract the ZIP's folder into **_forever_/Interface/AddOns/**. The result must look like this:

    _forever_/
      Interface/
        AddOns/
          RetailSpecIconsForever/
            RetailSpecIconsForever.toc
            Core/
            Data/
            Integrations/
            UI/

Avoid double nesting, such as AddOns/RetailSpecIconsForever/RetailSpecIconsForever/. Enable the addon at character selection. If you updated files while the game was running, finish installation and use **/reload**.

### WowUp

In WowUp, select **your Forever installation**, then choose **Get Addons → Install from URL**. Enter the repository URL:

    https://github.com/Bruno-Wellick/RetailSpecIconsForever

Select the **Beta** channel if needed to receive release 0.2.1. The repository URL enables tracking of its releases; a direct ZIP URL does not provide equivalent update tracking. URL installation does not establish that the project appears in WowUp Hub search.

### CurseForge

The official API accepted the beta upload: **project 1843216, file 9939214**, for Forever 1.60.1. Approval and public project/download availability **have not yet been verified**. The author can check the [CurseForge Author Portal](https://authors.curseforge.com/); the [submission record](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/distribution/curseforge-submission.json) records the real identifiers.

Until a public download is confirmed, use GitHub or WowUp with the repository URL above. No assumed CurseForge slug or public download URL is provided here.

## What changes and what stays original

The mapping covers **all 27 branches of the nine classes present in Forever**:

- **25 branches** permit original retail artwork and are enabled by default.
- **9 native images visibly change**.
- **16 already match the retail artwork**: a correctly enabled replacement may look unchanged.
- **2 branches always preserve the icon belonging to the current host context**.

In this table, **†** marks native artwork that differs from its retail target. A third-party host's texture or crop may look different.

| Class | Use retail artwork | Preserve original |
|---|---|---|
| Warrior | Arms †, Fury, Protection | — |
| Paladin | Holy, Protection †, Retribution | — |
| Hunter | Beast Mastery †, Marksmanship †, Survival † | — |
| Rogue | Assassination †, Subtlety | Combat |
| Priest | Discipline †, Holy †, Shadow | — |
| Shaman | Elemental, Enhancement †, Restoration | — |
| Mage | Arcane, Fire, Frost | — |
| Warlock | Affliction, Demonology, Destruction | — |
| Druid | Balance, Restoration | Merged Feral Combat |

The [full technical mapping](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/equivalences.md) records each identity, decision, resource and source. Keys include the class: priest/paladin Holy, warrior/paladin Protection and the two Restoration branches remain distinct.

### Three important policy decisions

**Rogue Combat:** preserves its original presentation. It never becomes Outlaw because of a shared historical position or number.

**Druid Feral Combat:** Forever combines cat and bear in one branch. The addon preserves that identity and icon; it does not split it into Feral/Guardian or change it with form or group role.

**Hunter Survival:** uses original retail Survival artwork by default as an explicit visual choice for this project. This does not claim an unambiguous equivalence between Forever's hybrid design and modern Survival, or change its name or talents. Uncheck its retail option to preserve the host icon instead.

## Actual coverage

| Surface | Replacement target | Boundary |
|---|---|---|
| Blizzard player talents | Icons identifying talent branches | Individual talent nodes remain unchanged |
| Blizzard inspected talents | Branch headers in the talent inspection UI | Reuses information already supplied by Blizzard |
| Blizzard spellbook | Category tabs corresponding to verified branches | Spell buttons remain unchanged |
| Talents Forever / TalentsForeverBook | The selected plan's three branch headers | Requires compatible methods and branch data; popular lists, history and notifications are not covered |
| API consumers | Registered textures or text segments with a valid identity | The other addon must integrate voluntarily |

Other players' branches can also be represented **when the host already supplies a valid identity for that context**. The addon does not create a global inspection queue or infer a specialization from class, role, equipment, observed spells, form or talent-point majorities. A branch header can represent a branch without proving that a player chose it.

Class, role, portrait, form, ability, aura and item icons retain their purpose. Details!, BetterBlizzFrames and BetterBlizzPlates were investigated, but the reviewed versions do not have an adapter establishing the necessary branch provenance. Blizzard's damage meter also lacks sufficient public branch identity. Visual compatibility with those products, or with any future BG addon, is not advertised. See the [coverage matrix](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/coverage.md) for versions and reasons.

## Commands

Commands are identical in every language.

| Command | Action |
|---|---|
| **/rsif** | Open options, comparisons and compatibility |
| **/rsif all** | Enable globally, enable registered integrations and permit all 25 eligible branches |
| **/rsif preview** | Open the Original / Retail / Result comparison |
| **/rsif status** | Print client capabilities, integrations and fallback reasons |
| **/rsif debug** | Toggle additional diagnostics; initially off |
| **/rsif widget** | Read the widget under the pointer and up to six accessible direct regions |
| **/rsif on** | Enable globally while retaining branch and integration preferences |
| **/rsif off** | Disable globally |

**/reload** is WoW's interface reload command after installing or updating files; it does not reset RSIF preferences.

## Settings and practical examples

In **Options**, the global control enables or disables the addon. Under **Use retail specialization icons**, **checked means retail; unchecked means the host's original**. Combat and merged Feral remain unchecked and locked.

Examples:

- **Use every eligible retail icon:** click **Apply all** or run **/rsif all**. This resets your keep-original choices for those 25 branches.
- **Keep original Survival:** uncheck only Hunter → Survival. Beast Mastery, Marksmanship and other branches retain their current settings.
- **Keep Talents Forever original while using retail in Blizzard:** open **Compatibility** and disable only the TalentsForeverBook integration.
- **Pause without losing settings:** use **/rsif off**, then **/rsif on**. This is different from Apply all.

In **Comparison**, Original is the **native Blizzard reference**, Retail is the target where available, and Result respects settings and exceptions. This is not a snapshot of another addon's customized icon or a tool for discovering a player's specialization.

In **Compatibility**, inspect integration states, incidents and the distinction between a content-audited build and a build supported by current contracts. Entries for uncovered products do not represent installed adapters.

Language selection is automatic: **enUS/enGB use English, esES/esMX use Spanish**, with English fallback for other locales. Identities and resources do not depend on translated names.

## Updates, combat and preferences

A new patch number or TalentsForeverBook version alone does not disable the addon. Continued operation depends on the Forever project, interface 16001, required APIs, branch data and render points. Each resource must retain its native path and expected identifier. Actual changes to those contracts may require maintenance; automatic universal compatibility is not promised.

Resource identity checks on later patches **do not rehash image pixels from Lua** or constitute a visual audit. Unknown, restricted or incompatible information preserves the host presentation.

Update by replacing only this addon's folder, or through your chosen manager. Account-wide preferences are saved in **RetailSpecIconsForeverDB**. A legacy-preference migration runs once; later choices survive updates and reloads. Settings from a newer schema remain intact and use temporary read-only defaults.

Disabling releases associations and asks the host to redraw its **current state**. Requested redraws during combat wait until combat ends. An old image belonging to another unit is not restored. A later addon writer may win; RSIF does not fight it with continuous repaints. It does not store player histories or identities.

## FAQ and troubleshooting

**The addon does not appear in the list.** Check the selected Forever installation, folder name and RetailSpecIconsForever.toc inside it. Use the attached addon ZIP and avoid nested copies.

**It is enabled, but many images look the same.** This is expected for the 16 branches whose native artwork already matches retail. Check Arms, Beast Mastery, Marksmanship or Survival on a covered surface, and use /rsif preview.

**Only Survival changed, or many branches were disabled.** Check the options. Use /rsif all if you want to restore all permitted replacements. This explicitly changes RSIF preferences; /rsif on only enables globally.

**A portrait, ability or another addon's class icon stays unchanged.** Those are not specialization targets. Sharing an image with a specialization does not authorize replacing it.

**A meter, nameplate or BG addon shows no change.** Check the coverage matrix. Installing a product does not imply a verified adapter exists.

**An integration stopped working after an update.** Run /rsif status and read its reason. A method, branch model, resource or client restriction may have changed. Rejection of one integration should not disable the others.

**An icon changes back or conflicts with another style.** Check status, try disabling only the affected integration, and compare with a clean UI. Later writers are allowed to prevail.

**Disabling did not immediately change the icon during combat.** Leave combat and allow a current-state redraw. If it persists, reload the UI and check diagnostics.

For a useful report, include addon version, Forever version/build, exact surface, class/branch and reproduction steps, whether combat was active, relevant other addons, **/rsif status** output and any Lua error. A screenshot can help. Use [GitHub Issues](https://github.com/Bruno-Wellick/RetailSpecIconsForever/issues). **/rsif widget** provides a targeted reading of the element under the pointer without dumping the entire UI.

## API and BG example

Addon authors can voluntarily use the optional, versioned **RetailSpecIconsForeverAPI**, contract 1. It exposes capabilities, resolution of unambiguous Forever identities, registered texture application/release, text segments with explicit dimensions and configuration notifications. It does not replace global game APIs. Without RSIF, a consumer retains its normal icon.

The host owns the identity and its association with the current row or player. Every consumer receives the same exceptions. See the [API contracts and examples](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/API.md).

**RSIF_BGExample** is an optional executable example using its own neutral texture and Arms / Combat / unknown states. It demonstrates contextual replacement, rich text, recycling and fallback; it does not establish compatibility with a real BG product. Install its separate ZIP as a sibling folder rather than loading the nested examples copy, then open **/rsifbg**. [Example instructions](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/examples/RSIF_BGExample/README.md).

## Documentation and validation

- [Mappings and identities](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/equivalences.md).
- [Resources and provenance](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/resources.md).
- [Sources and licenses](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/sources.md).
- [Manual game checks](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/manual-testing.md).
- [Validation results and limits](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/validation.md).

The manual pass should cover a clean UI, every declared integration, /reload, opening/closing windows, inspection, context or plan changes, combat and leaving combat. Automated tests cover logic, mappings, resources, widget ownership, late loading and UI behavior in the four declared locales. They do not prove native rendering, FPS, placement or absence of taint. Detailed technical documentation is currently mainly in Spanish.

For development, from the repository root: **python3 tools/check.py --lua luajit** and **python3 tools/package.py**. A suitable Lua 5.1 interpreter is also supported.

## Uninstallation and license

Close the game and remove only **Interface/AddOns/RetailSpecIconsForever**. Remove **RSIF_BGExample** separately if installed. To clear preferences too, optionally remove RetailSpecIconsForever.lua and its .lua.bak from the account's SavedVariables folder. Removing preferences is not required for an update.

**Author: Bruno Wellick.** Original code and documentation are distributed under the [MIT license](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/LICENSE). World of Warcraft and its artwork belong to Blizzard Entertainment; specialization artwork is referenced from the client and is not redistributed. The logo is project branding, not a replacement for game icons.
