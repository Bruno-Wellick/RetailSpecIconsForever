<p align="center"><img src="https://raw.githubusercontent.com/Bruno-Wellick/RetailSpecIconsForever/main/distribution/logo-fantasy.png" alt="Logo del proyecto RetailSpecIconsForever: emblema dorado RSIF FOREVER con luz arcana turquesa" width="240" height="240"></p>

# RetailSpecIconsForever

**Arte original de especializaciones retail para WoW Forever. Autor: Bruno Wellick.**

**0.2.1 Beta · WoW Forever 1.60.1 · Interfaz 16001**

[Full description in English](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/distribution/project-description.md) · [Código y soporte](https://github.com/Bruno-Wellick/RetailSpecIconsForever)

RetailSpecIconsForever, o RSIF, sustituye iconos de especialización y ramas de talentos identificadas con **el arte original de Blizzard de retail**, usando recursos presentes en el cliente Forever. Solo cambia la presentación: mantiene nombres, identificadores, talentos, habilidades y comportamiento del juego. No exige una suite de interfaz externa.

La sustitución necesita contexto. Una clase, rol, habilidad, objeto, aura, retrato o forma de druida no acredita una especialización, aunque comparta imagen. Si falta información o la identidad es dudosa, conserva el icono vigente del anfitrión. El logo del proyecto es identidad visual independiente; no es el dibujo que se instala sobre tus especializaciones.

## Dónde cambia los iconos

Hay tres adaptadores implementados:

- **Talentos de Blizzard:** cabeceras que identifican ramas, tanto propias como inspeccionadas. Los nodos individuales de talentos permanecen intactos.
- **Libro de hechizos de Blizzard:** pestañas de categorías correspondientes a una rama verificada. No cambia General, profesiones, mascotas ni botones de habilidades.
- **Talents Forever / TalentsForeverBook:** las tres cabeceras del planificador cuando coinciden sus métodos de presentación y el modelo admitido de nueve clases. Este adaptador no cubre builds populares, historial ni avisos.

Se activan cuando aparece la interfaz correspondiente, incluidas las cargas tardías; no necesitas seleccionar un estilo externo. Se revisaron sus contratos de código, incluidos Forever **71139** y TalentsForeverBook **0.38.34.20261129**. **Los tres siguen pendientes de validación dentro del juego**: revisar fuentes no equivale a probar jugando. Consulta la [matriz de cobertura](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/coverage.md).

## Instalación

### Instalación manual

1. Abre la pestaña **Files** de este proyecto en CurseForge y descarga su ZIP **Beta** para **Forever 1.60.1**. Utiliza el archivo instalable del addon.
2. Cierra WoW y extrae el ZIP en `_forever_/Interface/AddOns/` de tu instalación Forever.
3. Comprueba esta ruta relativa: `_forever_/Interface/AddOns/RetailSpecIconsForever/RetailSpecIconsForever.toc`. Evita una carpeta adicional anidada.
4. Inicia Forever y activa RetailSpecIconsForever en la lista de addons.

### Gestores de addons

En la **aplicación de CurseForge**, selecciona tu instalación de **Forever** e instala el archivo de este proyecto para Forever cuando esté disponible. Habilita los archivos **Beta** si es necesario; comprueba que no eliges uno para retail, Era u otra versión.

**WowUp** solo sirve si su proveedor CurseForge ofrece este proyecto y está habilitada la distribución mediante terceros. Elige el archivo **Beta para Forever 1.60.1**. No se verificaron disponibilidad del proveedor ni visibilidad en búsquedas; si no aparece, usa la pestaña **Files** de este proyecto en CurseForge.

Se confirmó el envío del proyecto **1843216**, archivo **9939214**; para esta descripción no se verificó independientemente su disponibilidad pública ni aprobación. Si todavía no ves el archivo, sigue pendiente de publicación.

## Primer uso

1. Abre `/rsif`. En **Usar iconos retail por especialización**, una casilla marcada usa retail; desmarcada conserva el icono del anfitrión. Combate y Feral mixto están desmarcados y bloqueados intencionadamente.
2. Pulsa **Aplicar todas**, o ejecuta `/rsif all`, para activar el addon, las integraciones compatibles registradas y las 25 sustituciones permitidas.
3. Abre talentos y el libro de hechizos. Mira las cabeceras y pestañas de ramas, sin esperar cambios en habilidades. Abre también el planificador Talents Forever si lo utilizas.
4. Ejecuta `/rsif preview` para comparar **Original / Retail / Resultado** en las 27 ramas. Es una comparación de recursos, no una detección de la especialización de otro jugador.
5. Usa `/rsif status` si una integración o imagen no cambia: muestra capacidades, estado de integraciones y motivos de conservación.

Tras la migración inicial, tus preferencias sobreviven a `/reload` y posteriores actualizaciones. **Aplicar todas** restablece expresamente las opciones retail admitidas, sin anular las dos excepciones obligatorias.

## Las nueve clases y 27 ramas

**Cambia** indica que la imagen nativa difiere del recurso retail seleccionado. **Mismo arte** identifica una rama elegible que ya lo usa de forma nativa. **Original** es una excepción obligatoria.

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

Son **25 sustituciones elegibles: nueve imágenes nativas cambian y dieciséis ya usan el mismo arte**, más dos ramas conservadas. Los nombres antes de los paréntesis coinciden con las casillas del addon en español; los alias te ayudan a localizar ramas conocidas por otros nombres. Un consumidor compatible con imágenes propias también puede recibir el descriptor retail de una rama marcada como «Mismo arte».

- **Combate nunca se convierte en Forajido.** Reutilizar un ID histórico o una posición del árbol no anula esta regla.
- **Combate feral sigue siendo una rama conjunta.** Cambiar entre gato y oso, o cambiar el rol del grupo, no inventa identidades separadas Feral/Guardián.
- **Supervivencia usa retail por una política visual explícita.** Su diseño híbrido en Forever no acredita una equivalencia inequívoca con Supervivencia moderna. Solo cambia la imagen y puedes desactivar esa sustitución en sus opciones.

La clase forma parte de la identidad: distingue Sagrado de sacerdote/paladín, Protección de guerrero/paladín y Restauración de druida/chamán. Los nombres traducidos son etiquetas, no el único criterio para resolver una rama. La [tabla completa](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/equivalences.md) documenta IDs nativos y procedencia.

## Comandos y opciones

| Comando | Acción |
|---|---|
| `/rsif` | Opciones globales, por integración y por rama |
| `/rsif all` | Aplicar todas las opciones retail permitidas |
| `/rsif preview` | Comparar original, retail y resultado configurado |
| `/rsif status` | Mostrar compatibilidad, capacidades y motivos de conservación |
| `/rsif debug` | Alternar diagnóstico adicional; empieza desactivado |
| `/rsif widget` | Examinar el widget bajo el ratón y un conjunto limitado de regiones accesibles |
| `/rsif on` / `/rsif off` | Activar o desactivar globalmente |

La interfaz usa español en `esES` y `esMX`, e inglés en `enUS`, `enGB` y como fallback para otros idiomas. Las preferencias se guardan en `RetailSpecIconsForeverDB`. No hay un botón de minimapa obligatorio ni una base de datos de historiales de jugadores.

Desactiva una integración si otro addon repinta deliberadamente el mismo icono. RSIF no compite mediante un bucle permanente. Al desactivar, libera asociaciones y solicita la presentación vigente del anfitrión; los redibujos pueden aplazarse hasta terminar el combate cuando corresponda.

## Compatibilidad y preguntas frecuentes

**¿Otro parche desactivará todo?** Un número nuevo de build no basta. RSIF comprueba el proyecto nativo Forever/Camelot, interfaz 16001, APIs necesarias, identidad ruta→ID del recurso y contrato de cada adaptador. Las actualizaciones compatibles pueden seguir funcionando. Un cambio de APIs, ramas o recursos puede necesitar mantenimiento; no se garantiza compatibilidad eterna.

**¿Un parche futuro recibe otra auditoría gráfica automáticamente?** No. Comprobar ruta→ID acredita identidad del recurso, no vuelve a calcular el hash de sus píxeles. El diagnóstico distingue las auditorías de contenido registradas de la compatibilidad comprobada por contratos.

**¿Por qué algunas ramas parecen iguales?** Dieciséis ya usan el recurso seleccionado. Revisa también opciones de rama e integración, disponibilidad de identidad y `/rsif status`. Un icono de clase o habilidad no demuestra que la sustitución funcione.

**¿Por qué Details!, las placas o un addon BG conservan sus iconos?** Solo se cubren los adaptadores enumerados y consumidores voluntarios de la API. Details!, BetterBlizzFrames, BetterBlizzPlates y el medidor Blizzard no tienen un adaptador visual declarado aquí. Una imagen plausible no acredita la rama correcta.

## API de extensión y ejemplo BG

La API opcional y versionada `RetailSpecIconsForeverAPI` permite resolver identidades verificadas, aplicar o liberar sustituciones, obtener segmentos de texto con iconos y suscribirse a refrescos. Si RSIF no está disponible, el consumidor mantiene su presentación normal. Consulta el [contrato de la API](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/API.md).

El [RSIF_BGExample](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/examples/RSIF_BGExample/README.md) separado demuestra una textura neutral del consumidor que alterna entre Armas, Combate conservado y datos desconocidos. Tras instalarlo por separado, `/rsifbg` abre su ventana. Es una prueba ejecutable, no compatibilidad con un producto BG real, y no hace falta para usar el addon normalmente.

## Actualización, desinstalación y soporte

Actualiza mediante la aplicación de CurseForge o la pestaña **Files** de este proyecto, eligiendo el archivo Beta correcto de Forever y conservando tus preferencias. Para desinstalar, cierra WoW y elimina únicamente su carpeta `RetailSpecIconsForever`. Quita `RSIF_BGExample` por separado si lo instalaste. Borrar las preferencias es opcional: elimina solo los archivos SavedVariables de este addon si quieres reiniciarlo completamente.

Comunica problemas reproducibles en [GitHub Issues](https://github.com/Bruno-Wellick/RetailSpecIconsForever/issues), indicando build, versiones de addons, superficie afectada, clase/rama, pasos y resultado esperado frente al observado. Incluye los motivos útiles del diagnóstico, sin datos de cuenta ni historiales de otros jugadores.

## Arte, licencia y validación

La referencia retail es **12.1.5.70783**. Las auditorías comprobaron 34 recursos nativos, sus rutas e imágenes decodificadas, con 25 coincidencias frente a claves oficiales de contenido retail. El arte de especializaciones se referencia desde el cliente, sin redistribuirlo. El código original y la fixture neutral usan [licencia MIT](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/LICENSE); Blizzard conserva los derechos de su arte. La identidad visual del proyecto se documenta por separado en [ARTWORK.md](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/distribution/ARTWORK.md).

La entrega sigue siendo **Beta**. Los fixtures automatizados y la revisión de fuentes/recursos no demuestran renderizado real, rendimiento ni ausencia de taint. Sigue la [guía manual](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/manual-testing.md) y revisa los [resultados registrados](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/validation.md) antes de considerar una integración validada jugando.
