# Equivalencias verificadas

Fuente primaria Forever: `1.60.1.70938`, revalidada en 71037 y en la instalación actual `1.60.1.71139`. Referencia retail: CDN oficial Blizzard `12.1.5.70783`. Mapeo: `forever-contract-retail70783-v4`, addon 0.2.1. No se asignan identidades por nombre traducido ni por coincidencia de imagen.

## Identidad y decisiones

Cada clave es `clase:nativeKey`. `groupID`, `treeID` y `skillLineID` proceden de `TraitNodeGroupDisplayInfo` y `SkillLine` extraídos del CASC activo. `orderIndex` es un campo de presentación DB2, comienza en cero y no es un índice de especialización de una API. Los `specID` de clase completa de Forever tampoco equivalen a las 27 ramas.

Hay 24 equivalencias por continuidad de identidad y una sustitución visual explícita de Supervivencia solicitada por el usuario: nueve ramas cambian el icono nativo y dieciséis ya coinciden. Las 25 sustituciones se activan automáticamente en las superficies compatibles, salvo que se desactiven en las opciones. Cuando otro anfitrión usa una textura propia, también puede sustituirse si proporciona la identidad válida. Las dos excepciones obligatorias conservan la presentación vigente de ese anfitrión, sin forzar una imagen de Blizzard.

La revisión 0.1.2 aplica una migración única de las preferencias antiguas que bloqueaban sustituciones autorizadas. **Aplicar todas** vuelve a habilitar las 25; desmarcar una casilla de **Usar iconos retail por especialización** conserva su icono original a partir de ese momento. La migración no se repite en cada carga ni cambia la tabla de recursos o las dos excepciones obligatorias.

La revisión 0.2.0 conserva las 27 identidades y sus decisiones, comprobadas de nuevo mediante ocho DB2 nativas y 34 recursos idénticos en 71139. La compatibilidad depende de proyecto Forever, interfaz y contratos, no de una build exacta. Cada recurso requiere que su ruta canónica resuelva al ID esperado. Las referencias de auditoría no autorizan identidades desconocidas ni implican un rehash en parches futuros. Una preferencia con `retailDefaultsRevision=1` no se reinicia al actualizar.

| Clase / clave nativa | Etiqueta Forever / retail | Árbol | Grupo | SkillLine | Original FDID | Retail specID / FDID | Decisión |
|---|---|---:|---:|---:|---:|---|---|
| `WARRIOR:arms` | Armas / Arms | 1117 | 11650 | 26 | 132292 | 71 / 132355 | Sustituir |
| `WARRIOR:fury` | Furia / Fury | 1117 | 11657 | 256 | 132347 | 72 / 132347 | Equivalente; nativo ya coincide |
| `WARRIOR:protection` | Protección / Protection | 1117 | 11670 | 257 | 132341 | 73 / 132341 | Equivalente; nativo ya coincide |
| `PALADIN:holy` | Sagrado / Holy | 1100 | 11486 | 594 | 135920 | 65 / 135920 | Equivalente; nativo ya coincide |
| `PALADIN:protection` | Protección / Protection | 1100 | 11541 | 267 | 135893 | 66 / 236264 | Sustituir |
| `PALADIN:retribution` | Reprensión / Retribution | 1100 | 11559 | 184 | 135873 | 70 / 135873 | Equivalente; nativo ya coincide |
| `HUNTER:beast_mastery` | Dominio de bestias / Beast Mastery | 1091 | 11372 | 50 | 132164 | 253 / 461112 | Sustituir |
| `HUNTER:marksmanship` | Puntería / Marksmanship | 1091 | 11371 | 163 | 132222 | 254 / 236179 | Sustituir |
| `HUNTER:survival` | Supervivencia / Survival | 1091 | 11370 | 51 | 132215 | 255 / 461113 | Sustituir por petición visual explícita |
| `ROGUE:assassination` | Asesinato / Assassination | 1111 | 11580 | 253 | 132292 | 259 / 236270 | Sustituir |
| `ROGUE:combat` | Combate / Combat | 1111 | 11573 | 38 | 132090 | — | Conservar contexto |
| `ROGUE:subtlety` | Sutileza / Subtlety | 1111 | 11572 | 39 | 132320 | 261 / 132320 | Equivalente; nativo ya coincide |
| `PRIEST:discipline` | Disciplina / Discipline | 1114 | 11608 | 613 | 135987 | 256 / 135940 | Sustituir |
| `PRIEST:holy` | Sagrado / Holy | 1114 | 11615 | 56 | 135920 | 257 / 237542 | Sustituir |
| `PRIEST:shadow` | Magia sombría / Shadow | 1114 | 11622 | 78 | 136207 | 258 / 136207 | Equivalente; nativo ya coincide |
| `SHAMAN:elemental` | Combate elemental / Elemental | 1082 | 11326 | 375 | 136048 | 262 / 136048 | Equivalente; nativo ya coincide |
| `SHAMAN:enhancement` | Mejora / Enhancement | 1082 | 11363 | 373 | 136051 | 263 / 237581 | Sustituir |
| `SHAMAN:restoration` | Recuperación / Restoration | 1082 | 11362 | 374 | 136052 | 264 / 136052 | Equivalente; nativo ya coincide |
| `MAGE:arcane` | Arcano / Arcane | 1112 | 11582 | 237 | 135932 | 62 / 135932 | Equivalente; nativo ya coincide |
| `MAGE:fire` | Fuego / Fire | 1112 | 11594 | 8 | 135810 | 63 / 135810 | Equivalente; nativo ya coincide |
| `MAGE:frost` | Escarcha / Frost | 1112 | 11601 | 6 | 135846 | 64 / 135846 | Equivalente; nativo ya coincide |
| `WARLOCK:affliction` | Aflicción / Affliction | 1116 | 11629 | 355 | 136145 | 265 / 136145 | Equivalente; nativo ya coincide |
| `WARLOCK:demonology` | Demonología / Demonology | 1116 | 11636 | 354 | 136172 | 266 / 136172 | Equivalente; nativo ya coincide |
| `WARLOCK:destruction` | Destrucción / Destruction | 1116 | 11637 | 593 | 136186 | 267 / 136186 | Equivalente; nativo ya coincide |
| `DRUID:balance` | Equilibrio / Balance | 1089 | 11328 | 574 | 136096 | 102 / 136096 | Equivalente; nativo ya coincide |
| `DRUID:feral_combat` | Combate feral / Feral Combat | 1089 | 11347 | 134 | 132276 | — | Conservar contexto |
| `DRUID:restoration` | Recuperación / Restoration | 1089 | 11340 | 573 | 136041 | 105 / 136041 | Equivalente; nativo ya coincide |

## Excepciones explícitas

- **Pícaro Combate:** se conserva siempre. No se transforma en Forajido por compartir posición histórica o un número; la excepción prevalece sobre adaptadores y proveedores.
- **Druida Combate feral:** la rama contiene talentos para gato y oso, con energía y rabia. No se divide en Feral/Guardián ni cambia por forma o rol. Se conserva.

**Cazador Supervivencia, decisión visual solicitada:** Forever conserva una rama con maná, trampas, ataques cuerpo a cuerpo y referencias a daño con mano izquierda. Esta mezcla no acredita una equivalencia inequívoca con la identidad moderna de retail. Desde 0.1.1 se aplica igualmente su arte retail por petición expresa del usuario, con motivo `user-requested-retail-survival-art`; no se registra como continuidad de identidad. Puede conservarse el original desmarcando la opción de usar retail para esta rama.

La identidad de las otras 24 ramas sigue siendo reconocible pese a cambios mecánicos. No se añaden Caballero de la Muerte, Monje, Cazador de Demonios, Evocador, especializaciones de mascotas ni categorías de builds de terceros como si fueran ramas nativas.

## Procedencia y límites

`docs/evidence/equivalences.json` conserva la tabla legible por herramientas, las versiones y el motivo por fila. `native-headers.json`, `native-skilllines.json` y `retail-specializations.json` permiten revisar cada enlace de datos. Los recursos y su verificación están documentados en [resources.md](resources.md).

Se consultó inicialmente Talents Forever `0.38.25.20261112`, con datos `1.60.1.70755`, y se revalidaron las 27 ramas y contratos públicos en `0.38.31.20261122` y `0.38.34.20261129`. El adaptador comprueba el modelo vigente, sin lista de versiones permitidas. Las claves e imágenes se contrastaron con DB2 de 70938 y bytes idénticos de 71037 y 71139. Las etiquetas españolas no participan en la resolución. Los informes actuales son `evidence/audit-patch-71139.json` y `evidence/ui-patch-71139.json`.

Combate/Forajido, Supervivencia y la separación Feral/Guardián tienen contexto histórico en las fuentes oficiales enlazadas en [sources.md](sources.md). La política conservadora no depende de que esas páginas históricas puedan cargarse durante la instalación.
