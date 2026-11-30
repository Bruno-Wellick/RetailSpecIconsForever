<p align="center"><img src="https://raw.githubusercontent.com/Bruno-Wellick/RetailSpecIconsForever/main/distribution/logo-fantasy.png" alt="RetailSpecIconsForever — RSIF FOREVER" width="240" height="240"></p>

# RetailSpecIconsForever 0.2.1 — Beta

**By / Por Bruno Wellick · WoW Forever 1.60.1 · Interface 16001**

[English guide](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/README.en.md) · [Guía en español](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/README.md) · [Report an issue / Comunicar un problema](https://github.com/Bruno-Wellick/RetailSpecIconsForever/issues)

## English

### What this addon does

RSIF uses original retail specialization artwork already available in Forever to replace icons in verified talent-branch contexts. It keeps names, talents and gameplay intact. English is automatic for enUS/enGB and fallback locales; Spanish is automatic for esES/esMX.

The mapping covers all **27 branches across nine classes**. **25** permit retail artwork: nine native images change and sixteen already use that artwork. **Rogue Combat stays Combat**, and the combined cat/bear **Feral Combat** branch keeps its host icon. Hunter Survival deliberately uses retail Survival artwork as a visual choice; this does not change its hybrid Forever design.

### Download and install

- **Main addon:** `RetailSpecIconsForever-0.2.1-forever.zip`. Extract its single folder into `_forever_/Interface/AddOns/`, then enable the addon in Forever.
- **WowUp:** select Forever → Get Addons → Install from URL → `https://github.com/Bruno-Wellick/RetailSpecIconsForever`. Select Beta if needed. This is repository-based installation, not confirmation of Hub search indexing.
- **Optional developer example:** `RSIF_BGExample-0.2.1.zip`. Install separately only to test the public API; it is unnecessary for normal use.
- `SHA256SUMS` records the release archive hashes; `release.json` supplies Forever metadata to compatible managers. `logo-fantasy.png` is separate project branding.

Use the attached addon ZIP rather than GitHub's automatic source archive. Keep the correct folder layout: `Interface/AddOns/RetailSpecIconsForever/RetailSpecIconsForever.toc`.

### First use and controls

Supported integrations start automatically. Open talents or the spellbook and look at the branch headers/category tabs. `/rsif` opens options; `/rsif preview` compares Original / Retail / Result; `/rsif status` explains compatibility and unchanged icons. `/rsif all` explicitly enables all registered integrations and the 25 permitted branches, replacing your keep-original choices for them. `/rsif off` and `/rsif on` pause/reactivate while retaining those choices. `/rsif debug` toggles diagnostics, initially off; `/rsif widget` reads the mouse-targeted widget within a bounded scope.

### Coverage and validation

Implemented adapters cover **Blizzard talent headers**, including inspected talents; **Blizzard spellbook branch tabs**; and compatible **TalentsForeverBook planner headers**. Other addons can voluntarily use the [public API](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/API.md). Class, role, spell, item, aura and form icons are not specialization evidence. Details!, the Blizzard meter, nameplates and arbitrary BG addons do not acquire automatic compatibility.

**Beta:** 3,838 automated assertions passed, alongside source/resource audits. Visual rendering, real combat restrictions and taint remain pending in WoW. [Coverage](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/coverage.md) · [Validation](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/validation.md). Compatible maintenance builds can continue through runtime contract checks; changed APIs, identities or resources may require an update.

CurseForge accepted project **1843216**, file **9939214**. Public availability and approval have not been independently confirmed. Original addon code/documentation use MIT; Blizzard artwork is referenced from the client rather than redistributed.

## Español

### Qué hace este addon

RSIF usa el arte original de especializaciones retail disponible en Forever para cambiar iconos que identifican ramas verificadas. Conserva nombres, talentos y jugabilidad. El idioma es automático: español en esES/esMX e inglés en enUS/enGB y como fallback.

El mapeo contiene las **27 ramas de las nueve clases**. **25** admiten retail: nueve imágenes nativas cambian y dieciséis ya usan ese arte. **Combate del pícaro conserva su icono**, y **Combate feral mixto** mantiene su presentación conjunta de gato/oso. Supervivencia utiliza expresamente el icono retail como elección visual, sin modificar su diseño híbrido de Forever.

### Descarga e instalación

- **Addon principal:** `RetailSpecIconsForever-0.2.1-forever.zip`. Extrae su única carpeta en `_forever_/Interface/AddOns/` y actívalo en la lista de addons.
- **WowUp:** selecciona Forever → Get Addons → Install from URL → `https://github.com/Bruno-Wellick/RetailSpecIconsForever`. Escoge Beta si es necesario. La instalación por URL permite seguir el repositorio; no confirma aparición en la búsqueda de Hub.
- **Ejemplo opcional para desarrolladores:** `RSIF_BGExample-0.2.1.zip`, instalado por separado para probar la API; no hace falta para el uso normal.
- `SHA256SUMS` recoge los hashes de los paquetes y `release.json` aporta metadatos de Forever a los gestores compatibles. `logo-fantasy.png` es el logo independiente del proyecto.

Descarga el ZIP adjunto del addon, no el archivo automático de código fuente. La ruta final debe ser `Interface/AddOns/RetailSpecIconsForever/RetailSpecIconsForever.toc`.

### Primer uso y comandos

Las integraciones compatibles se activan automáticamente. Abre talentos o el libro de hechizos y comprueba cabeceras/pestañas de ramas. `/rsif` abre opciones; `/rsif preview` compara Original / Retail / Resultado; `/rsif status` explica compatibilidad e iconos conservados. `/rsif all` activa expresamente todas las integraciones registradas y las 25 ramas permitidas, restableciendo tus elecciones de conservar originales para ellas. `/rsif off` y `/rsif on` permiten pausar/reactivar conservando esas elecciones. `/rsif debug` alterna el diagnóstico, inicialmente apagado; `/rsif widget` examina el widget bajo el puntero con alcance limitado.

### Cobertura y validación

Los adaptadores implementados cubren **cabeceras de talentos Blizzard**, incluidas las inspeccionadas; **pestañas de ramas del libro de hechizos Blizzard**; y **cabeceras del planificador TalentsForeverBook** cuando su contrato es compatible. Otros addons pueden usar voluntariamente la [API pública](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/API.md). Clase, rol, habilidad, objeto, aura o forma no acreditan una especialización. Details!, el medidor Blizzard, las nameplates y cualquier addon BG futuro no quedan cubiertos automáticamente.

**Beta:** se superaron 3.838 aserciones automatizadas y se revisaron fuentes/recursos. Quedan pendientes en WoW la presentación visual, las restricciones reales de combate y el taint. [Cobertura](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/coverage.md) · [Validación](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/validation.md). Los parches compatibles pueden continuar mediante contratos públicos; cambios reales de APIs, identidades o recursos pueden requerir mantenimiento.

CurseForge aceptó el proyecto **1843216**, archivo **9939214**. Aún no se han confirmado independientemente aprobación y disponibilidad pública. Código/documentación originales bajo MIT; el arte Blizzard se referencia desde el cliente, sin redistribuirlo.
