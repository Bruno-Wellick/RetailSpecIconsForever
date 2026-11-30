# RetailSpecIconsForever

<p align="center"><img src="https://raw.githubusercontent.com/Bruno-Wellick/RetailSpecIconsForever/main/distribution/logo-fantasy.png" alt="Logo de RetailSpecIconsForever: emblema dorado RSIF FOREVER con luz arcana turquesa" width="256" height="256"></p>

[English](README.en.md) · **Autor: Bruno Wellick**

Addon visual para **WoW Forever/Camelot, interfaz 16001**, sin dependencias obligatorias. Usa el **arte original de especializaciones retail 12.1.5.70783**, comprobado en el cliente. La compatibilidad se determina por el proyecto nativo, sus APIs y los datos de las ramas, sin una lista cerrada de números de parche. No incluye ilustraciones alternativas ni modifica archivos del juego.

**Estado:** implementación y pruebas automatizadas completadas; comprobación visual y taint **pendientes dentro de WoW**. No se ha ejecutado el juego para validar este addon.

La entrega **0.2.1** incluye documentación en inglés, comprobaciones de UI en enUS/enGB/esES/esMX y autoría **Bruno Wellick**. El idioma se selecciona automáticamente; las equivalencias no dependen de nombres traducidos.

## Instalación

Descarga el ZIP desde las [publicaciones de GitHub](https://github.com/Bruno-Wellick/RetailSpecIconsForever/releases). La entrega 0.2.1 es una beta: las comprobaciones dentro de WoW siguen pendientes.

1. Cierra el juego y extrae `RetailSpecIconsForever-0.2.1-forever.zip` en `_forever_/Interface/AddOns/`.
2. Debe quedar `Interface/AddOns/RetailSpecIconsForever/RetailSpecIconsForever.toc`, sin una carpeta doble.
3. Actívalo en la lista de addons. Todas las superficies compatibles declaradas se activan automáticamente cuando su interfaz está disponible; no hay que escoger una spec ni un estilo.

En **WowUp**, selecciona tu instalación de Forever y usa **Get Addons → Install from URL** con `https://github.com/Bruno-Wellick/RetailSpecIconsForever`. Selecciona el canal **Beta** si fuese necesario. Usa la URL del repositorio para recibir actualizaciones. La instalación por URL no implica que aparezca en la búsqueda de WowUp Hub.

La versión **0.2.0** elimina el bloqueo por número exacto de build y versión de TalentsForeverBook. Los parches compatibles siguen funcionando automáticamente: cada recurso debe conservar su ruta e identificador original, y el planificador debe mantener sus métodos y modelo de ramas. Se han comprobado nuevamente la build **71139** y TalentsForeverBook **0.38.34.20261129**. Las preferencias actuales se conservan.

La versión 0.1.2 corrigió preferencias antiguas que podían conservar los iconos de casi todas las ramas y dejar visible únicamente la nueva Supervivencia retail. Al actualizar desde versiones anteriores, una migración aplica las 25 sustituciones autorizadas **una sola vez**, incluidas Bestias y Puntería. Combate y Feral mixto siguen conservando su original. Después de esa migración puedes desactivar cualquier sustitución y tu elección se conserva en los siguientes `/reload`.

El ZIP principal contiene una única carpeta raíz. Retail, Classic Era y clientes con otra interfaz o APIs incompatibles conservan los originales. Los cambios reales de APIs, identidad o recursos pueden requerir una actualización; no se garantiza compatibilidad eterna. Un número de parche nuevo, por sí solo, ya no desactiva el addon.

## Qué cambia

- Encabezados de ramas en los talentos Blizzard propios e inspeccionados.
- Pestañas de ramas del libro de hechizos Blizzard.
- Encabezados de TalentsForeverBook cuando su contrato público y sus 27 ramas coinciden, aunque cambie su número de versión.
- Texturas y texto de consumidores que utilicen voluntariamente la API documentada.

En la presentación nativa, nueve ramas cambian de imagen: Armas, Bestias, Puntería, **Supervivencia**, Asesinato, Disciplina, Sagrado de sacerdote, Protección de paladín y Mejora. Otras dieciséis equivalencias ya tienen ese recurso retail; el aspecto de un anfitrión puede diferir.

**Supervivencia usa automáticamente el arte original de retail por petición expresa del usuario**, aunque su diseño híbrido en Forever no acredita continuidad inequívoca con la spec moderna. Esta es una decisión visual explícita: no cambia su nombre, identidad ni talentos. Puede conservarse su icono del anfitrión desmarcando su opción de usar retail.

**Combate del pícaro y Combate feral mixto conservan siempre el icono de su contexto.** Combate nunca se convierte en Forajido. No se calculan especializaciones por forma, rol, equipo, hechizos ni mayoría de puntos. Los nodos de talentos, habilidades, auras, objetos, retratos e iconos de clase no se convierten en specs.

Details!, BetterBlizzFrames y BetterBlizzPlates están auditados, pero sus versiones instaladas no ofrecen una procedencia suficiente de rama para esta política. El medidor Blizzard tampoco expone esa identidad públicamente. Sus iconos se conservan; **no se anuncia compatibilidad visual con ellos**. Consulta la [matriz completa](docs/coverage.md).

## Uso y configuración

| Comando | Acción |
|---|---|
| `/rsif` | Opciones globales, por integración y por rama |
| `/rsif preview` | Comparación original / retail / resultado de las 27 ramas |
| `/rsif status` | Build, capacidades, cobertura, mapeo y motivos de fallback |
| `/rsif debug` | Alternar diagnóstico; inicialmente desactivado, sin spam periódico |
| `/rsif widget` | Leer el widget bajo el ratón y hasta seis regiones directas accesibles |
| `/rsif on` / `/rsif off` | Activar o desactivar globalmente |

En `/rsif`, las casillas de **Usar iconos retail por especialización** tienen sentido positivo: marcada usa retail; desmarcada conserva el original del anfitrión. Combate y Feral mixto están desmarcados y bloqueados. **Aplicar todas** reactiva el addon, sus integraciones compatibles y las 25 sustituciones permitidas, sin tener que marcar cada rama por separado.

La interfaz usa español en `esES` y `esMX`; otros locales reciben inglés. El diagnóstico distingue una build auditada por contenido de una build compatible por contratos. En futuros parches, la comprobación ruta→identificador no recalcula los píxeles desde Lua ni se anuncia como una auditoría visual. El comparador muestra originales **nativos** y el resultado actual. Supervivencia incluye el motivo de la petición; las dos excepciones obligatorias conservan el original.

Al desactivar se liberan las asociaciones y se pide al anfitrión que dibuje su estado vigente. Durante combate, los redibujos solicitados por RSIF se aplazan hasta salir; los callbacks desactivados dejan de actuar inmediatamente. No hay restauración de fotografías antiguas de otros jugadores. Un escritor posterior puede ganar; el diagnóstico muestra una sobrescritura comprobable y la integración puede desactivarse. No hay bucles para combatir otros addons.

Preferencias: `RetailSpecIconsForeverDB`, esquema 1. La revisión de activación se guarda para no repetir la migración en cada carga; **Aplicar todas** permite solicitarla de nuevo expresamente. Internamente, las claves `preserve` mantienen su significado anterior: `true` conserva original; `false` o una clave ausente permiten retail. Campos conocidos inválidos reciben defaults; campos desconocidos se conservan. Un esquema posterior queda intacto y se usa configuración temporal de solo lectura, con **Aplicar todas** deshabilitado. No se guardan historiales ni identidades de jugadores.

## Documentación y pruebas

- [Equivalencias completas y excepciones](docs/equivalences.md).
- [Recursos originales y comprobación](docs/resources.md).
- [Cobertura por superficie y versión](docs/coverage.md).
- [API pública y contrato de extensión](docs/API.md).
- [Fuentes, versiones y licencias](docs/sources.md).
- [Guía de pruebas en juego](docs/manual-testing.md).
- [Resultados y límites de validación](docs/validation.md).

El ejemplo opcional de BG es un consumidor independiente con una textura neutral propia: [instrucciones](examples/RSIF_BGExample/README.md). No es compatibilidad con un producto real. El ZIP separado del ejemplo permite instalarlo junto al principal; no se carga desde su copia anidada en `examples`.

Para desarrollo, ejecuta `python3 tools/check.py --lua /ruta/a/lua5.1` (también admite LuaJIT) y `python3 tools/package.py`. Los fixtures verifican contratos y lógica; no prueban el renderizador, rendimiento, restricciones reales ni ausencia de taint de WoW.

## Desinstalación

Cierra el juego y elimina exclusivamente `Interface/AddOns/RetailSpecIconsForever`. Si instalaste el ejemplo, elimina también `RSIF_BGExample`. Opcionalmente borra los archivos `RetailSpecIconsForever.lua` y `.lua.bak` de la carpeta de SavedVariables de la cuenta. No borres otras preferencias ni modifiques otros addons. El código original se distribuye bajo MIT; el arte de Blizzard se referencia desde el cliente y no se redistribuye.
