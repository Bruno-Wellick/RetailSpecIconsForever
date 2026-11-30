# English
<p align="center"><img src="https://raw.githubusercontent.com/Bruno-Wellick/RetailSpecIconsForever/main/distribution/logo-fantasy.png" alt="RetailSpecIconsForever project logo: a gold RSIF FOREVER emblem with turquoise arcane light" width="240" height="240"></p>

# RetailSpecIconsForever

Original retail specialization artwork for WoW Forever. By Bruno Wellick.

0.2.1 Beta · WoW Forever 1.60.1 · Interface 16001

Descripción completa en español · Source and support

RetailSpecIconsForever, or RSIF, replaces confirmed specialization and talent-branch icons with Blizzard's original retail artwork, using resources already available in the Forever client. It changes presentation only: names, identifiers, talents, abilities and game behavior remain unchanged. No external UI suite is required.

This is contextual replacement. A class, role, ability, item, aura, portrait or druid form does not establish a specialization, even when it shares the same picture. Missing or uncertain identity keeps the host's current icon. The project logo is separate branding; it is not the artwork installed over your specialization icons.

## Where the icons change

Three adapters are implemented:

- Blizzard talents: the headers identifying talent branches, for your own character and inspected talents. Individual talent nodes are untouched.
- Blizzard spellbook: category tabs that identify a verified talent branch. General, professions, pets and individual spell buttons are untouched.
- Talents Forever / TalentsForeverBook: the planner's three branch headers when its rendering methods and nine-class branch model match the supported contract. Popular-build icons, history and notifications are outside this adapter.

These integrations activate when their UI becomes available, including delayed loading. No style-provider selection is needed. Their source contracts have been reviewed, including Forever build 71139 and TalentsForeverBook 0.38.34.20261129. All three remain pending validation inside the game; source review is not a gameplay test. See the coverage matrix.

## Installation

### Manual installation

1. Open this project's Files tab on CurseForge and download its Beta ZIP for Forever 1.60.1. Use the installable addon file.
2. Close WoW and extract the ZIP into your Forever installation's _forever_/Interface/AddOns/ directory.
3. Confirm this exact relative layout: _forever_/Interface/AddOns/RetailSpecIconsForever/RetailSpecIconsForever.toc. Avoid an extra nested addon folder.
4. Start Forever and enable RetailSpecIconsForever in the addon list.

### Addon managers

In the CurseForge app, select your Forever installation and install this project's Forever file when it is available. Enable Beta files where required; do not select a retail, Era or other game-version file.

WowUp can be used only if its CurseForge provider offers this project and third-party distribution is enabled. Choose the Forever 1.60.1 Beta file. Provider availability and search visibility have not been verified; otherwise use this project's CurseForge Files tab.

Submission of project 1843216, file 9939214, is confirmed; public availability and moderation approval have not been independently verified for this description. If the file is not yet visible, it remains pending publication.

## First use

1. Open /rsif. Under Use retail specialization icons, a checked branch uses retail artwork; an unchecked branch keeps its host icon. Combat and merged Feral are intentionally unchecked and locked.
2. Click Apply all, or run /rsif all, to enable the addon, its registered compatible integrations and all 25 permitted substitutions.
3. Open talents and the spellbook. Look at branch headers and category tabs, rather than expecting ability icons to change. Open the Talents Forever planner separately if you use it.
4. Run /rsif preview to compare Original / Retail / Result across all 27 branches. This is a resource comparison, not detection of another player's specialization.
5. Run /rsif status if an integration or icon stays unchanged. It reports client capabilities, integration state and fallback reasons.

After the initial preference migration, your choices survive /reload and subsequent updates. Apply all is an explicit reset of the supported retail choices; it does not override the two mandatory exceptions.

## All nine classes and 27 branches

Changed means the native Forever image differs from the selected retail artwork. Same art means an eligible branch already uses that resource natively. Original is a mandatory exception.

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

That is 25 eligible replacements: nine changed native images and sixteen already using the same artwork, plus two preserved branches. A supported consumer with its own artwork can still receive the retail descriptor for an eligible “Same art” branch.

- Combat never becomes Outlaw. A reused historical ID or tree position cannot override this rule.
- Feral Combat remains combined. Changing between cat and bear, or changing group role, never invents separate Feral/Guardian identities.
- Survival uses retail artwork by explicit visual policy. Forever's hybrid design does not establish an unequivocal identity match with modern retail Survival. This choice changes only its image and can be disabled in its branch option.

Class-qualified identities distinguish shared names such as priest/paladin Holy, warrior/paladin Protection and druid/shaman Restoration. Translated names are labels, not the resolver's only identification method. The full equivalence table documents native IDs and provenance.

## Commands and settings

| Command | Action |
|---|---|
| /rsif | Open options for global, integration and branch choices |
| /rsif all | Apply all permitted retail choices |
| /rsif preview | Compare original, retail and configured result |
| /rsif status | Show compatibility, capabilities and fallback causes |
| /rsif debug | Toggle additional diagnostics; initially off |
| /rsif widget | Inspect the mouse-targeted widget and a bounded set of accessible regions |
| /rsif on / /rsif off | Enable or disable globally |

English is selected for enUS, enGB and other fallback locales; Spanish is selected for esES and esMX. Preferences use RetailSpecIconsForeverDB. There is no mandatory minimap button or player-history database.

Disable individual integrations when another addon deliberately repaints the same icon. RSIF does not fight it with a permanent repaint loop. Disabling releases associations and requests the host's current presentation; redraw work can wait until combat ends when required.

## Compatibility and common questions

Will another patch disable everything? A new build number alone does not. RSIF checks native Forever/Camelot, interface 16001, required APIs, resource path-to-ID identity and each adapter's actual contract. Compatible maintenance updates can continue automatically. Changed APIs, branch identities or resources may still require maintenance. Future compatibility is not guaranteed.

Does a future patch get a new artwork audit automatically? No. Runtime path-to-ID checks establish resource identity, not a fresh hash of the image pixels. Status distinguishes recorded content audits from compatibility established through runtime contracts.

Why do some branches look unchanged? Sixteen already use the selected resource. Also check branch and integration settings, identity availability and /rsif status. Never infer a successful replacement from a class or ability icon.

Why do Details!, nameplates or a BG addon still show their own icons? Only the listed adapters and voluntary API consumers are covered. Details!, BetterBlizzFrames, BetterBlizzPlates and the Blizzard meter have no declared visual adapter here. Showing a plausible image does not prove a valid branch identity.

## Extension API and BG example

The optional versioned RetailSpecIconsForeverAPI lets consumers resolve a verified identity, apply or release a texture replacement, obtain a rich-text icon segment and subscribe to refreshes. Consumers retain their ordinary presentation if RSIF is absent. See the API contract.

The separate RSIF_BGExample demonstrates a consumer-owned neutral texture switching between known Arms, preserved Combat and unknown data. /rsifbg opens it after separate installation. It is an executable fixture, not compatibility with a real BG product, and is unnecessary for normal use.

## Updating, removal and support

Update through the CurseForge app or this project's Files tab, choosing the appropriate Forever Beta file and keeping your preferences. To remove the addon, close WoW and delete only its RetailSpecIconsForever folder. Remove RSIF_BGExample separately if installed. Saved preferences are optional to remove: delete only this addon's account SavedVariables files if you want a complete reset.

Report reproducible problems through GitHub Issues, including client build, addon versions, affected surface, class/branch, steps and expected versus actual behavior. Include useful status reasons, without account details or other players' histories.

## Artwork, license and validation

The retail reference is 12.1.5.70783. Audits checked 34 native resources, their paths and decoded images, with 25 matches against official retail content keys. Blizzard specialization artwork is referenced from the client, not redistributed. Original project code and the neutral example fixture use the MIT license; Blizzard retains its artwork rights. Project branding is documented separately in ARTWORK.md.

This remains a Beta. Automated fixtures and source/resource checks do not prove actual rendering, performance or absence of taint. Follow the manual testing guide and review the recorded validation results before treating an integration as validated in play.

———

# Español
<p align="center"><img src="https://raw.githubusercontent.com/Bruno-Wellick/RetailSpecIconsForever/main/distribution/logo-fantasy.png" alt="Logo del proyecto RetailSpecIconsForever: emblema dorado RSIF FOREVER con luz arcana turquesa" width="240" height="240"></p>

# RetailSpecIconsForever

Arte original de especializaciones retail para WoW Forever. Autor: Bruno Wellick.

0.2.1 Beta · WoW Forever 1.60.1 · Interfaz 16001

Full description in English · Código y soporte

RetailSpecIconsForever, o RSIF, sustituye iconos de especialización y ramas de talentos identificadas con el arte original de Blizzard de retail, usando recursos presentes en el cliente Forever. Solo cambia la presentación: mantiene nombres, identificadores, talentos, habilidades y comportamiento del juego. No exige una suite de interfaz externa.

La sustitución necesita contexto. Una clase, rol, habilidad, objeto, aura, retrato o forma de druida no acredita una especialización, aunque comparta imagen. Si falta información o la identidad es dudosa, conserva el icono vigente del anfitrión. El logo del proyecto es identidad visual independiente; no es el dibujo que se instala sobre tus especializaciones.

## Dónde cambia los iconos

Hay tres adaptadores implementados:

- Talentos de Blizzard: cabeceras que identifican ramas, tanto propias como inspeccionadas. Los nodos individuales de talentos permanecen intactos.
- Libro de hechizos de Blizzard: pestañas de categorías correspondientes a una rama verificada. No cambia General, profesiones, mascotas ni botones de habilidades.
- Talents Forever / TalentsForeverBook: las tres cabeceras del planificador cuando coinciden sus métodos de presentación y el modelo admitido de nueve clases. Este adaptador no cubre builds populares, historial ni avisos.

Se activan cuando aparece la interfaz correspondiente, incluidas las cargas tardías; no necesitas seleccionar un estilo externo. Se revisaron sus contratos de código, incluidos Forever 71139 y TalentsForeverBook 0.38.34.20261129. Los tres siguen pendientes de validación dentro del juego: revisar fuentes no equivale a probar jugando. Consulta la matriz de cobertura.

## Instalación

### Instalación manual

1. Abre la pestaña Files de este proyecto en CurseForge y descarga su ZIP Beta para Forever 1.60.1. Utiliza el archivo instalable del addon.
2. Cierra WoW y extrae el ZIP en _forever_/Interface/AddOns/ de tu instalación Forever.
3. Comprueba esta ruta relativa: _forever_/Interface/AddOns/RetailSpecIconsForever/RetailSpecIconsForever.toc. Evita una carpeta adicional anidada.
4. Inicia Forever y activa RetailSpecIconsForever en la lista de addons.

### Gestores de addons

En la aplicación de CurseForge, selecciona tu instalación de Forever e instala el archivo de este proyecto para Forever cuando esté disponible. Habilita los archivos Beta si es necesario; comprueba que no eliges uno para retail, Era u otra versión.

WowUp solo sirve si su proveedor CurseForge ofrece este proyecto y está habilitada la distribución mediante terceros. Elige el archivo Beta para Forever 1.60.1. No se verificaron disponibilidad del proveedor ni visibilidad en búsquedas; si no aparece, usa la pestaña Files de este proyecto en CurseForge.

Se confirmó el envío del proyecto 1843216, archivo 9939214; para esta descripción no se verificó independientemente su disponibilidad pública ni aprobación. Si todavía no ves el archivo, sigue pendiente de publicación.

## Primer uso

1. Abre /rsif. En Usar iconos retail por especialización, una casilla marcada usa retail; desmarcada conserva el icono del anfitrión. Combate y Feral mixto están desmarcados y bloqueados intencionadamente.
2. Pulsa Aplicar todas, o ejecuta /rsif all, para activar el addon, las integraciones compatibles registradas y las 25 sustituciones permitidas.
3. Abre talentos y el libro de hechizos. Mira las cabeceras y pestañas de ramas, sin esperar cambios en habilidades. Abre también el planificador Talents Forever si lo utilizas.
4. Ejecuta /rsif preview para comparar Original / Retail / Resultado en las 27 ramas. Es una comparación de recursos, no una detección de la especialización de otro jugador.
5. Usa /rsif status si una integración o imagen no cambia: muestra capacidades, estado de integraciones y motivos de conservación.

Tras la migración inicial, tus preferencias sobreviven a /reload y posteriores actualizaciones. Aplicar todas restablece expresamente las opciones retail admitidas, sin anular las dos excepciones obligatorias.

## Las nueve clases y 27 ramas

Cambia indica que la imagen nativa difiere del recurso retail seleccionado. Mismo arte identifica una rama elegible que ya lo usa de forma nativa. Original es una excepción obligatoria.

| Clase | Primera rama | Segunda rama | Tercera rama |
|---|---|---|---|
| Guerrero | Armas — Cambia | Furia — Mismo arte | Protección — Mismo arte |
| Paladín | Sagrado — Mismo arte | Protección — Cambia | Reprensión — Mismo arte |
| Cazador | Dominio de bestias — Cambia | Puntería — Cambia | Supervivencia — Cambia |
| Pícaro | Asesinato — Cambia | Combate — Original | Sutileza — Mismo arte |
| Sacerdote | Disciplina — Cambia | Sagrado — Cambia | Magia sombría (Sombras) — Mismo arte |
| Chamán | Combate elemental (Elemental) — Mismo arte | Mejora — Cambia | Recuperación (Restauración) — Mismo arte |
| Mago | Arcano — Mismo arte | Fuego — Mismo arte | Escarcha — Mismo arte |
| Brujo | Aflicción — Mismo arte | Demonología — Mismo arte | Destrucción — Mismo arte |
| Druida | Equilibrio — Mismo arte | Combate feral — Original | Recuperación (Restauración) — Mismo arte |

Son 25 sustituciones elegibles: nueve imágenes nativas cambian y dieciséis ya usan el mismo arte, más dos ramas conservadas. Los nombres antes de los paréntesis coinciden con las casillas del addon en español; los alias te ayudan a localizar ramas conocidas por otros nombres. Un consumidor compatible con imágenes propias también puede recibir el descriptor retail de una rama marcada como «Mismo arte».

- Combate nunca se convierte en Forajido. Reutilizar un ID histórico o una posición del árbol no anula esta regla.
- Combate feral sigue siendo una rama conjunta. Cambiar entre gato y oso, o cambiar el rol del grupo, no inventa identidades separadas Feral/Guardián.
- Supervivencia usa retail por una política visual explícita. Su diseño híbrido en Forever no acredita una equivalencia inequívoca con Supervivencia moderna. Solo cambia la imagen y puedes desactivar esa sustitución en sus opciones.

La clase forma parte de la identidad: distingue Sagrado de sacerdote/paladín, Protección de guerrero/paladín y Restauración de druida/chamán. Los nombres traducidos son etiquetas, no el único criterio para resolver una rama. La tabla completa documenta IDs nativos y procedencia.

## Comandos y opciones

| Comando | Acción |
|---|---|
| /rsif | Opciones globales, por integración y por rama |
| /rsif all | Aplicar todas las opciones retail permitidas |
| /rsif preview | Comparar original, retail y resultado configurado |
| /rsif status | Mostrar compatibilidad, capacidades y motivos de conservación |
| /rsif debug | Alternar diagnóstico adicional; empieza desactivado |
| /rsif widget | Examinar el widget bajo el ratón y un conjunto limitado de regiones accesibles |
| /rsif on / /rsif off | Activar o desactivar globalmente |

La interfaz usa español en esES y esMX, e inglés en enUS, enGB y como fallback para otros idiomas. Las preferencias se guardan en RetailSpecIconsForeverDB. No hay un botón de minimapa obligatorio ni una base de datos de historiales de jugadores.

Desactiva una integración si otro addon repinta deliberadamente el mismo icono. RSIF no compite mediante un bucle permanente. Al desactivar, libera asociaciones y solicita la presentación vigente del anfitrión; los redibujos pueden aplazarse hasta terminar el combate cuando corresponda.

## Compatibilidad y preguntas frecuentes

¿Otro parche desactivará todo? Un número nuevo de build no basta. RSIF comprueba el proyecto nativo Forever/Camelot, interfaz 16001, APIs necesarias, identidad ruta→ID del recurso y contrato de cada adaptador. Las actualizaciones compatibles pueden seguir funcionando. Un cambio de APIs, ramas o recursos puede necesitar mantenimiento; no se garantiza compatibilidad eterna.

¿Un parche futuro recibe otra auditoría gráfica automáticamente? No. Comprobar ruta→ID acredita identidad del recurso, no vuelve a calcular el hash de sus píxeles. El diagnóstico distingue las auditorías de contenido registradas de la compatibilidad comprobada por contratos.

¿Por qué algunas ramas parecen iguales? Dieciséis ya usan el recurso seleccionado. Revisa también opciones de rama e integración, disponibilidad de identidad y /rsif status. Un icono de clase o habilidad no demuestra que la sustitución funcione.

¿Por qué Details!, las placas o un addon BG conservan sus iconos? Solo se cubren los adaptadores enumerados y consumidores voluntarios de la API. Details!, BetterBlizzFrames, BetterBlizzPlates y el medidor Blizzard no tienen un adaptador visual declarado aquí. Una imagen plausible no acredita la rama correcta.

## API de extensión y ejemplo BG

La API opcional y versionada RetailSpecIconsForeverAPI permite resolver identidades verificadas, aplicar o liberar sustituciones, obtener segmentos de texto con iconos y suscribirse a refrescos. Si RSIF no está disponible, el consumidor mantiene su presentación normal. Consulta el contrato de la API.

El RSIF_BGExample separado demuestra una textura neutral del consumidor que alterna entre Armas, Combate conservado y datos desconocidos. Tras instalarlo por separado, /rsifbg abre su ventana. Es una prueba ejecutable, no compatibilidad con un producto BG real, y no hace falta para usar el addon normalmente.

## Actualización, desinstalación y soporte

Actualiza mediante la aplicación de CurseForge o la pestaña Files de este proyecto, eligiendo el archivo Beta correcto de Forever y conservando tus preferencias. Para desinstalar, cierra WoW y elimina únicamente su carpeta RetailSpecIconsForever. Quita RSIF_BGExample por separado si lo instalaste. Borrar las preferencias es opcional: elimina solo los archivos SavedVariables de este addon si quieres reiniciarlo completamente.

Comunica problemas reproducibles en GitHub Issues, indicando build, versiones de addons, superficie afectada, clase/rama, pasos y resultado esperado frente al observado. Incluye los motivos útiles del diagnóstico, sin datos de cuenta ni historiales de otros jugadores.

## Arte, licencia y validación

La referencia retail es 12.1.5.70783. Las auditorías comprobaron 34 recursos nativos, sus rutas e imágenes decodificadas, con 25 coincidencias frente a claves oficiales de contenido retail. El arte de especializaciones se referencia desde el cliente, sin redistribuirlo. El código original y la fixture neutral usan licencia MIT; Blizzard conserva los derechos de su arte. La identidad visual del proyecto se documenta por separado en ARTWORK.md.

La entrega sigue siendo Beta. Los fixtures automatizados y la revisión de fuentes/recursos no demuestran renderizado real, rendimiento ni ausencia de taint. Sigue la guía manual y revisa los resultados registrados antes de considerar una integración validada jugando.
