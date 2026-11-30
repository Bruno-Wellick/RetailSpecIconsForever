# Cobertura real

## Estado de la entrega

Build actual auditada: **Forever 1.60.1.71139, interfaz 16001**; las referencias anteriores son 70938 y 71037. Los tres adaptadores operativos de 0.2.0 están **implementados, pendientes de prueba en juego**. La compatibilidad se decide por proyecto nativo y contratos públicos, sin lista cerrada de builds o versiones. Ningún mock demuestra carga real del cliente, ausencia de taint o rendimiento dentro de WoW.

Los iconos de clase, rol, forma, habilidad, aura, objeto y retrato conservan su contexto. No hay un barrido global de texturas ni inspecciones automáticas de jugadores.

Todas las superficies compatibles se activan al habilitar el addon y disponer de su UI. Un parche futuro que mantenga proyecto Forever, interfaz 16001, APIs y contratos puede seguir funcionando sin actualizar RSIF; el diagnóstico lo distingue de una build auditada manualmente. Cada recurso exige además que su ruta nativa auditada resuelva al FileDataID esperado. No se ignoran secretos ni identidades dudosas. Supervivencia mantiene la petición visual expresa; Combate y Feral mixto conservan original. Las preferencias existentes no se reinician.

## Blizzard

| Superficie / versión | Identidad comprobada | Punto de presentación | Estado y alcance |
|---|---|---|---|
| Talentos propios; fuentes 70938 / 71037 / 71139 | `displayInfo.treeID/groupID/skillLineID`, contrastados con las 27 ramas | Cabeceras de `ClassTalentTreeHeaderMixin:Setup`, refrescadas por `RefreshTreeHeaders` | Implementado, pendiente de prueba en juego; parches posteriores sujetos al mismo contrato |
| Talentos inspeccionados; fuentes 70938 / 71037 / 71139 | Misma cabecera de la UI de talentos en modo inspección; información que ya obtiene Blizzard | Mismo adaptador `blizzard-talents` | Implementado, pendiente de prueba en juego; no crea una cola de inspecciones |
| Libro de hechizos; fuentes 70938 / 71037 / 71139 | `SkillLineID` nativo → `C_SpellBook.GetSkillLineIndexByID` → categoría presente | `CreateCategoryMixins`, iconos de las pestañas de `CategoryTabSystem` | Implementado, pendiente de prueba en juego; solo categorías que equivalen a una rama verificada |
| Nodos individuales de talentos y botones de hechizos | Representan habilidades, no la rama | No intervenidos | No aplicable, aunque compartan dibujo con una spec |
| Categoría General, mascotas, profesiones y transfiguración del libro | No identifican una rama de jugador | No intervenidas | No aplicable |
| Ventana de inspección: retrato/equipo/PvP | No acredita una rama por el retrato o equipo | No intervenidos | No aplicable a esos iconos; los talentos inspeccionados sí usan el adaptador anterior |
| Tooltips y menús que muestran clase, rol o grupos de talentos primario/secundario | Esos datos no son una de las 27 ramas | No intervenidos | No aplicable a esos indicadores; no se inventan iconos de rama donde no existe un objetivo comprobado |
| Listados de grupo y nameplates con clase/rol/retrato | No hay identidad inequívoca de rama en esos indicadores | No intervenidos | No aplicable a esos iconos |
| Medidor integrado Blizzard / información de especialización restringida | La textura o `specIconID` por sí solos no proporcionan una identidad pública de rama suficiente | Sin adaptador | No cubierto; no se procesan valores secretos ni se cambia una imagen por su ID |
| Marcador PvP/BG de Blizzard, 70938 | `PVPCellClassMixin:Populate` utiliza atlas de clase; la spec del tooltip es texto | No intervenido | No aplicable a ese icono de clase. No se encontró otro icono público de rama en los paneles auditados |

`blizzard-talents` y `blizzard-spellbook` funcionan de forma automática cuando sus módulos están disponibles. Las cargas tardías se detectan mediante eventos; no hay que escoger un estilo externo.

## Addons de terceros

| Addon / versión auditada | Superficie y fuente de identidad | Estado y limitación |
|---|---|---|
| Talents Forever; fuente actual `0.38.34.20261129`, referencias `0.38.31.20261122` y `0.38.25.20261112` | Cuatro métodos públicos y modelo de nueve clases / 27 ramas: árbol, orden y nombre interno inglés contrastados; no se exige versión exacta | Implementado, pendiente de prueba en juego. Adaptador `talentsforeverbook`; `UI.TreeHot`, `UI.Refresh`, `UI.Show`, `UI.RebuildTrees`. Recorte `0.07–0.93`. Una versión futura con ese contrato puede funcionar; una versión conocida con contrato roto se rechaza. No cubre builds populares, historial ni avisos |
| Details! `#Details.20261109.15410.172` | Filas, tooltips y resultados mezclan datos del actor, hechizos y cachés; algunos caminos convierten `specIconID` a una spec | No cubierto: no se ha acreditado una identidad de rama con procedencia suficiente, especialmente para filas históricas. Tener una tabla de iconos retail no demuestra la spec de cada actor |
| BetterBlizzPlates `2.2.3g` | Algunas consultas de spec de arena; no se verificó que sus IDs distinguieran las 27 ramas de Forever | No cubierto: no se transforma una indicación de clase o un ID de otro cliente en una rama |
| BetterBlizzFrames `2.2.1b` | Conversión de nombres localizados y caché por GUID; no se acreditó una invalidación completa por talentos ni IDs de las ramas | No cubierto con ese motivo; marcos de clase/rol permanecen iguales |
| MiniAuras `5.44.0` | Iconos de hechizos/CC en juego; los iconos de spec encontrados corresponden a selección de opciones | No aplicable a los iconos de habilidades; no hay adaptador para opciones sin proveedor público verificado |
| Capping `12.1.7` | Temporizadores de BG | No aplicable: no se verificó un icono de rama como objetivo |
| MiniCC | Puente de control de masas | No aplicable a iconos de habilidades/CC; no declara compatibilidad de specs |
| SkillCapped `2.3.7c` | Configuración y presets; sin punto de renderizado de rama verificado para este fin | No cubierto; un preset no constituye un proveedor de iconos |
| ElvUI / EllesmereUI | No están instalados en el entorno auditado | No cubierto: no se ha construido ni probado un adaptador para una versión concreta |
| BattleGroundEnemiesFixed | Sin integración implementada | No cubierto. El ejemplo BG demuestra únicamente la API pública y no es un adaptador de este producto |

La revisión 0.2.0 vuelve a comprobar Blizzard y Talents Forever. Las demás filas conservan la auditoría previa y sus versiones declaradas; no se anuncian como revalidadas para versiones nuevas de esos addons.

Un contrato incompatible deja inactivo únicamente el adaptador afectado; un recurso sin identidad comprobable conserva solo ese icono. La pantalla de compatibilidad muestra las causas. Las opciones permiten desactivar cada integración ante conflictos. No se garantiza continuidad si cambian realmente las APIs, el protocolo, las identidades o los recursos, ni se promete compatibilidad automática con cualquier addon.

## Consumidores futuros y ejemplo BG

La API v1 cubre consumidores que proporcionen una identidad válida de Forever y un punto de renderizado propio: textura individual, descriptor atlas/UV admitido por la presentación o segmento de texto identificado. El consumidor registra la integración, dibuja primero su estado normal y vuelve a dibujarlo al recibir un refresco.

`RSIF_BGExample` es un **ejemplo ejecutable opcional**, no un adaptador de un producto BG real. Usa una textura de damero propia, una rama Armas conocida y una fila reciclada que pasa a Combate y a identidad desconocida. Demuestra fallback sin API, desregistro, carga tardía y sustitución de un recurso no perteneciente a Blizzard. Se instala por separado; el ejemplo anidado no se carga desde el `.toc` principal.

Un addon futuro con caché privada, atlas propio sin proveedor, renderizado local inaccesible o identidad ambigua necesita un adaptador específico. La coincidencia de su textura con una spec no basta y esta entrega no promete compatibilidad automática universal.
