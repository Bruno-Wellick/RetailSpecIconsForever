# Fuentes y procedimiento de auditoría

## Versiones fijadas

| Fuente | Versión / evidencia | Uso |
|---|---|---|
| Instalación local Forever actual | `.build.info`: `wowf`, `1.60.1.71139`, comprobado el 30-11-2026 | Producto y build actual; lectura sin modificar instalación |
| [Gethe, Forever 71139](https://github.com/Gethe/wow-ui-source/tree/d9c22e32cb240afb82bb2ecefbb78ef935333f59) | SHA `d9c22e32cb240afb82bb2ecefbb78ef935333f59`, commit `1.60.1 (71139)` | Contratos de UI, proyecto nativo y función global de identidad de recursos |
| [Gethe, Forever 71037](https://github.com/Gethe/wow-ui-source/tree/734f065329cff4992835b01a84f210a297db91b6) | SHA `734f065329cff4992835b01a84f210a297db91b6`, commit `1.60.1 (71037)` | Revalidación de 22 archivos de UI/API, con blobs idénticos a 70938 |
| [Gethe, Forever 70938](https://github.com/Gethe/wow-ui-source/tree/bebcb6bf309cf41b41bd74f8ca651e6a105b2676) | SHA `bebcb6bf309cf41b41bd74f8ca651e6a105b2676`, commit `1.60.1 (70938)` | Fuente primaria del mapeo y referencia de los contratos Blizzard |
| [Gethe, retail](https://github.com/Gethe/wow-ui-source/tree/297d7aaaa736f346b3e036f38ee088eaf7f8c07f) | SHA `297d7aaaa736f346b3e036f38ee088eaf7f8c07f`, `12.1.5 (70783)` | Referencia de UI, sin asumir compatibilidad con Forever |
| CDN oficial Blizzard | Producto `wow`, versiones `12.1.5.70783`, build key `bc493ecb2898766c0f8947a99b4b3d65` | `ChrSpecialization` y claves de contenido retail |
| [CascLib](https://github.com/ladislav-zezula/CascLib/tree/6b889ec8f421cbc9baccec296c582362ab917887) | SHA `6b889ec8f421cbc9baccec296c582362ab917887`, MIT | Herramienta temporal de lectura offline/CDN; no dependencia del addon |
| [WoWDBDefs](https://github.com/wowdev/WoWDBDefs) | Esquemas consultados el 13-11-2026, layouts abajo | Interpretación de DB2 WDC5 |
| [wow-listfile](https://github.com/wowdev/wow-listfile) | `parts/misc.csv` inicial; `parts/interface.csv` fijado al commit `a6ff73a2ebf67d149fd00f7d1cf59ab2bf6d7e78` para las rutas | Candidatos contrastados por ID, nombre y bytes en CASC; hashes del listfile en `audit-patch-71139.json` |
| Talents Forever actual y anteriores | `0.38.34.20261129`, `0.38.31.20261122` y `0.38.25.20261112` | Contratos públicos y 27 ramas contrastados; la compatibilidad comprueba modelo y métodos, no el texto de versión |
| Details! en la auditoría inicial | `#Details.20261109.15410.172` | Auditoría previa de identidad y renderizado; no se anuncia un adaptador ni una reauditoría de su versión actual |

## Datos primarios

| Tabla | FileDataID | Layout | Qué demuestra |
|---|---:|---|---|
| TraitNodeGroupDisplayInfo, Forever | 7935808 | `75AEB7FD` | 27 asociaciones grupo → SkillLine → árbol |
| SkillLine, Forever | 1240935 | `6763217C` | Nombres e iconos originales de las 27 ramas |
| ChrSpecialization, retail | 1343390 | `DAB4CA4B` | Clase, specID e icono de las especializaciones retail |

Los hashes exactos están en `evidence/audit-manifest.json`; los campos utilizados, en `schema-evidence.json`. Algunos archivos muestran un nombre de esquema de una build anterior porque sus bytes no cambiaron; se leyeron del storage activo indicado, no de una instalación histórica supuesta.

Procedimiento: compilar CascLib MIT fuera del proyecto; abrir CASC local en lectura; leer las tablas y los 34 archivos por FileDataID; contrastar layouts con WoWDBDefs; decodificar BLP2 con Pillow e inspeccionar; consultar `ChrSpecialization` oficial retail y comparar su manifiesto de CKey con el MD5 de los 25 recursos de destino. Nunca se usó la aceptación de `SetTexture` como prueba de existencia.

El 22-11-2026 se repitió la lectura en 71037; los informes `evidence/audit-patch-71037.json` y `ui-patch-71037.json` conservan esa revisión. El 30-11-2026 se comprobó el almacenamiento activo **71139** sin red: coinciden los 34 SHA256 de imágenes, los 25 CKey retail y las ocho DB2 nativas. Las 34 rutas canónicas también se abrieron por nombre, comprobando ID y bytes iguales a la lectura por FileDataID. `audit-patch-71139.json` registra ese trabajo; `ui-patch-71139.json` registra los contratos actuales de Blizzard y Talents Forever. `resources-pre-71139.json` y `audit-pre-71139.json` conservan las referencias anteriores.

En 0.2.0 las builds auditadas son metadatos de evidencia, no una lista de permisos. Un parche futuro compatible puede funcionar mediante las comprobaciones públicas de proyecto, interfaz, APIs, modelo e identidad ruta/ID. Esas comprobaciones no vuelven a calcular hashes ni prueban píxeles desde Lua; el diagnóstico distingue compatibilidad por contratos de auditoría manual. No se garantiza continuidad ante cambios reales de contratos o recursos.

Para repetir la comprobación local de los archivos sin exportarlos: `python3 tools/verify_assets.py --storage "/ruta/World of Warcraft" --casclib /ruta/libcasc.so`. Requiere CascLib fijado arriba y Pillow únicamente como herramientas de auditoría, no para usar el addon. Comprueba build, lecturas completas, SHA256, decodificación en memoria, dimensiones y los 25 CKey registrados. La inspección visual y el cotejo del manifiesto retail inicial se documentan aparte; el script no simula una nueva descarga retail.

La auditoría CDN requirió manifiestos e índices temporales; esos datos no se incluyen ni son necesarios en el juego. No se ha modificado el cliente, CASC, otros addons ni SavedVariables. La carpeta `_retail_` encontrada no contenía una instalación retail completa, por eso se utilizó el CDN oficial.

## Puntos de UI contrastados

Las rutas siguientes son relativas a `Interface/AddOns/` de los commits Forever fijados; los contratos utilizados se revisaron hasta 71139:

- `Blizzard_PlayerSpells/Camelot/ClassTalents/Blizzard_ClassTalentsFrame.lua`: `RefreshTreeHeaders`, `ClassTalentTreeHeaderMixin:Setup`; `displayInfo` contiene la identidad de grupo y el icono de cabecera. La misma UI puede mostrar talentos inspeccionados.
- `Blizzard_APIDocumentationGenerated/SharedTraitsDocumentation.lua`: estructura de los datos de grupo. `SpecializationInfoDocumentation.lua` documenta las APIs, sin equiparar specID de clase completa con ramas.
- `Blizzard_DeprecatedSpecialization/Deprecated_Specialization_Vanilla.lua`: `GetTalentTabInfo` es un fallback condicionado por CVar; no es una base obligatoria del addon.
- `Blizzard_PlayerSpells/Camelot/ClassTalents/Blizzard_ClassTalentUtil.lua`: los specID `1482`, `1484`–`1491` representan clases completas, no las tres ramas individuales.
- `Blizzard_ProjectConstants/Camelot/ProjectConstants.lua`: define `WOW_PROJECT_CAMELOT=18` y `WOW_PROJECT_ID`; el selector del `.toc` es `camelot`.
- `Blizzard_APIDocumentationGenerated/ClientDocumentation.lua`: función **global** `GetFileIDFromPath(filePath) -> fileID`. Se exige un retorno público igual al ID del recurso auditado. No se inventa una función homónima de `C_Texture` ni se usa `GetTextureFileID` como prueba de píxeles cargados.

Los puntos adicionales y sus límites se detallan en [coverage.md](coverage.md).

## Contexto histórico oficial

- [Vista previa de pícaro para Legion](https://worldofwarcraft.blizzard.com/news/19955666/legion-class-preview-series-rogue): contexto del cambio Combate/Forajido.
- [Vista previa de cazador para Legion](https://worldofwarcraft.blizzard.com/en-gb/news/19911277/legion-class-preview-series-hunter): contexto del cambio de Supervivencia.
- [Feral y Guardián](https://worldofwarcraft.blizzard.com/en-us/news/7045643): contexto de la separación de ramas.

Son referencias históricas; los intentos de abrir las tres páginas devolvieron HTTP 403 en esta auditoría. No se presentan como contenido verificado mediante esa descarga ni acreditan por sí solas el diseño de Forever. Las excepciones se apoyan además en sus ramas actuales y en la política conservadora solicitada.

## Código y restricciones de terceros

Se consulta código de UI/addons para identificar contratos; no se copia código de terceros al núcleo ni al ejemplo BG. CascLib se utilizó bajo MIT como herramienta de auditoría y no se distribuye con el addon. Las condiciones del arte de Blizzard son independientes de la licencia del código de este proyecto.

No se proporciona una integración con BattleGroundEnemiesFixed. El ejemplo BG es un consumidor independiente de la API pública; no deriva de otro producto.
