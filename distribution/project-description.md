<p align="center"><img src="https://raw.githubusercontent.com/Bruno-Wellick/RetailSpecIconsForever/main/distribution/logo-fantasy.png" alt="RetailSpecIconsForever project logo: a gold RSIF FOREVER emblem with turquoise arcane light" width="240" height="240"></p>

# RetailSpecIconsForever

**Original retail specialization artwork for WoW Forever. By Bruno Wellick.**

**0.2.1 Beta · WoW Forever 1.60.1 · Interface 16001**

[Descripción completa en español](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/distribution/project-description.es.md) · [Source and support](https://github.com/Bruno-Wellick/RetailSpecIconsForever)

RetailSpecIconsForever, or RSIF, replaces confirmed specialization and talent-branch icons with **Blizzard's original retail artwork**, using resources already available in the Forever client. It changes presentation only: names, identifiers, talents, abilities and game behavior remain unchanged. No external UI suite is required.

This is contextual replacement. A class, role, ability, item, aura, portrait or druid form does not establish a specialization, even when it shares the same picture. Missing or uncertain identity keeps the host's current icon. The project logo is separate branding; it is not the artwork installed over your specialization icons.

## Where the icons change

Three adapters are implemented:

- **Blizzard talents:** the headers identifying talent branches, for your own character and inspected talents. Individual talent nodes are untouched.
- **Blizzard spellbook:** category tabs that identify a verified talent branch. General, professions, pets and individual spell buttons are untouched.
- **Talents Forever / TalentsForeverBook:** the planner's three branch headers when its rendering methods and nine-class branch model match the supported contract. Popular-build icons, history and notifications are outside this adapter.

These integrations activate when their UI becomes available, including delayed loading. No style-provider selection is needed. Their source contracts have been reviewed, including Forever build **71139** and TalentsForeverBook **0.38.34.20261129**. **All three remain pending validation inside the game**; source review is not a gameplay test. See the [coverage matrix](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/coverage.md).

## Installation

### Manual installation

1. Open this project's **Files** tab on CurseForge and download its **Beta** ZIP for **Forever 1.60.1**. Use the installable addon file.
2. Close WoW and extract the ZIP into your Forever installation's `_forever_/Interface/AddOns/` directory.
3. Confirm this exact relative layout: `_forever_/Interface/AddOns/RetailSpecIconsForever/RetailSpecIconsForever.toc`. Avoid an extra nested addon folder.
4. Start Forever and enable RetailSpecIconsForever in the addon list.

### Addon managers

In the **CurseForge app**, select your **Forever** installation and install this project's Forever file when it is available. Enable **Beta** files where required; do not select a retail, Era or other game-version file.

**WowUp** can be used only if its CurseForge provider offers this project and third-party distribution is enabled. Choose the **Forever 1.60.1 Beta** file. Provider availability and search visibility have not been verified; otherwise use this project's CurseForge **Files** tab.

Submission of project **1843216**, file **9939214**, is confirmed; public availability and moderation approval have not been independently verified for this description. If the file is not yet visible, it remains pending publication.

## First use

1. Open `/rsif`. Under **Use retail specialization icons**, a checked branch uses retail artwork; an unchecked branch keeps its host icon. Combat and merged Feral are intentionally unchecked and locked.
2. Click **Apply all**, or run `/rsif all`, to enable the addon, its registered compatible integrations and all 25 permitted substitutions.
3. Open talents and the spellbook. Look at branch headers and category tabs, rather than expecting ability icons to change. Open the Talents Forever planner separately if you use it.
4. Run `/rsif preview` to compare **Original / Retail / Result** across all 27 branches. This is a resource comparison, not detection of another player's specialization.
5. Run `/rsif status` if an integration or icon stays unchanged. It reports client capabilities, integration state and fallback reasons.

After the initial preference migration, your choices survive `/reload` and subsequent updates. **Apply all** is an explicit reset of the supported retail choices; it does not override the two mandatory exceptions.

## All nine classes and 27 branches

**Changed** means the native Forever image differs from the selected retail artwork. **Same art** means an eligible branch already uses that resource natively. **Original** is a mandatory exception.

| Class | First branch | Second branch | Third branch |
|---|---|---|---|
| Warrior | Arms — Changed | Fury — Same art | Protection — Same art |
| Paladin | Holy — Same art | Protection — Changed | Retribution — Same art |
| Hunter | Beast Mastery — Changed | Marksmanship — Changed | Survival — Changed |
| Rogue | Assassination — Changed | Combat — Original | Subtlety — Same art |
| Priest | Discipline — Changed | Holy — Changed | Shadow — Same art |
| Shaman | Elemental — Same art | Enhancement — Changed | Restoration — Same art |
| Mage | Arcane — Same art | Fire — Same art | Frost — Same art |
| Warlock | Affliction — Same art | Demonology — Same art | Destruction — Same art |
| Druid | Balance — Same art | Feral Combat — Original | Restoration — Same art |

That is **25 eligible replacements: nine changed native images and sixteen already using the same artwork**, plus two preserved branches. A supported consumer with its own artwork can still receive the retail descriptor for an eligible “Same art” branch.

- **Combat never becomes Outlaw.** A reused historical ID or tree position cannot override this rule.
- **Feral Combat remains combined.** Changing between cat and bear, or changing group role, never invents separate Feral/Guardian identities.
- **Survival uses retail artwork by explicit visual policy.** Forever's hybrid design does not establish an unequivocal identity match with modern retail Survival. This choice changes only its image and can be disabled in its branch option.

Class-qualified identities distinguish shared names such as priest/paladin Holy, warrior/paladin Protection and druid/shaman Restoration. Translated names are labels, not the resolver's only identification method. The [full equivalence table](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/equivalences.md) documents native IDs and provenance.

## Commands and settings

| Command | Action |
|---|---|
| `/rsif` | Open options for global, integration and branch choices |
| `/rsif all` | Apply all permitted retail choices |
| `/rsif preview` | Compare original, retail and configured result |
| `/rsif status` | Show compatibility, capabilities and fallback causes |
| `/rsif debug` | Toggle additional diagnostics; initially off |
| `/rsif widget` | Inspect the mouse-targeted widget and a bounded set of accessible regions |
| `/rsif on` / `/rsif off` | Enable or disable globally |

English is selected for `enUS`, `enGB` and other fallback locales; Spanish is selected for `esES` and `esMX`. Preferences use `RetailSpecIconsForeverDB`. There is no mandatory minimap button or player-history database.

Disable individual integrations when another addon deliberately repaints the same icon. RSIF does not fight it with a permanent repaint loop. Disabling releases associations and requests the host's current presentation; redraw work can wait until combat ends when required.

## Compatibility and common questions

**Will another patch disable everything?** A new build number alone does not. RSIF checks native Forever/Camelot, interface 16001, required APIs, resource path-to-ID identity and each adapter's actual contract. Compatible maintenance updates can continue automatically. Changed APIs, branch identities or resources may still require maintenance. Future compatibility is not guaranteed.

**Does a future patch get a new artwork audit automatically?** No. Runtime path-to-ID checks establish resource identity, not a fresh hash of the image pixels. Status distinguishes recorded content audits from compatibility established through runtime contracts.

**Why do some branches look unchanged?** Sixteen already use the selected resource. Also check branch and integration settings, identity availability and `/rsif status`. Never infer a successful replacement from a class or ability icon.

**Why do Details!, nameplates or a BG addon still show their own icons?** Only the listed adapters and voluntary API consumers are covered. Details!, BetterBlizzFrames, BetterBlizzPlates and the Blizzard meter have no declared visual adapter here. Showing a plausible image does not prove a valid branch identity.

## Extension API and BG example

The optional versioned `RetailSpecIconsForeverAPI` lets consumers resolve a verified identity, apply or release a texture replacement, obtain a rich-text icon segment and subscribe to refreshes. Consumers retain their ordinary presentation if RSIF is absent. See the [API contract](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/API.md).

The separate [RSIF_BGExample](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/examples/RSIF_BGExample/README.md) demonstrates a consumer-owned neutral texture switching between known Arms, preserved Combat and unknown data. `/rsifbg` opens it after separate installation. It is an executable fixture, not compatibility with a real BG product, and is unnecessary for normal use.

## Updating, removal and support

Update through the CurseForge app or this project's **Files** tab, choosing the appropriate Forever Beta file and keeping your preferences. To remove the addon, close WoW and delete only its `RetailSpecIconsForever` folder. Remove `RSIF_BGExample` separately if installed. Saved preferences are optional to remove: delete only this addon's account SavedVariables files if you want a complete reset.

Report reproducible problems through [GitHub Issues](https://github.com/Bruno-Wellick/RetailSpecIconsForever/issues), including client build, addon versions, affected surface, class/branch, steps and expected versus actual behavior. Include useful status reasons, without account details or other players' histories.

## Artwork, license and validation

The retail reference is **12.1.5.70783**. Audits checked 34 native resources, their paths and decoded images, with 25 matches against official retail content keys. Blizzard specialization artwork is referenced from the client, not redistributed. Original project code and the neutral example fixture use the [MIT license](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/LICENSE); Blizzard retains its artwork rights. Project branding is documented separately in [ARTWORK.md](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/distribution/ARTWORK.md).

This remains a **Beta**. Automated fixtures and source/resource checks do not prove actual rendering, performance or absence of taint. Follow the [manual testing guide](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/manual-testing.md) and review the [recorded validation results](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/validation.md) before treating an integration as validated in play.
