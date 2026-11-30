# RetailSpecIconsForever

**Original retail specialization artwork for WoW Forever, by Bruno Wellick.**

RetailSpecIconsForever changes confirmed specialization and talent-branch icons using Blizzard's original retail artwork already available in the client. It changes presentation only: names, identifiers, talents, abilities and game behavior stay intact. No external UI suite is required.

## Supported surfaces

- Blizzard talent-branch headers, including the player's talents and inspected talents.
- Blizzard spellbook category tabs that identify a verified talent branch.
- Talents Forever / TalentsForeverBook planner headers when its supported rendering and branch-data contracts match.

There are **25 eligible branches out of 27**. Nine native images change; sixteen already match the retail resource. Rogue Combat always keeps its host icon and never becomes Outlaw. The combined cat/bear Feral branch also keeps its original presentation. Hunter Survival deliberately uses original retail Survival artwork as an explicit visual choice, without claiming that the two designs are mechanically equivalent.

The addon does not turn class, role, ability, aura, item, form or portrait images into specialization icons. Missing or uncertain identity keeps the host's current icon. No alternate icon pack, recreated game artwork or Blizzard artwork download is bundled.

## Options and compatibility

Use `/rsif` for global, integration and branch options; `/rsif preview` for original/retail/result comparisons; and `/rsif status` for compatibility and fallback reasons. English (`enUS`, `enGB`) and Spanish (`esES`, `esMX`) are supported, with English fallback for other locales.

Compatibility follows the native Forever/Camelot project, interface `16001`, resource identity and supported UI contracts. Compatible maintenance updates can keep working without an exact build-number allowlist. Changes to those contracts may still require an addon update; future compatibility is not guaranteed.

Other meters, frames, nameplates and battleground addons need a verified adapter or voluntary use of the documented API. This release does not claim universal third-party compatibility.

**Beta:** automated fixtures and source/resource audits are available, but visual rendering, combat behavior and taint checks remain pending inside WoW. See the bundled validation guide before relying on an integration in play.
