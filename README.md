# RetailSpecIconsForever

<p align="center"><img src="https://raw.githubusercontent.com/Bruno-Wellick/RetailSpecIconsForever/main/distribution/logo-fantasy.png" alt="Logo de RetailSpecIconsForever: emblema dorado RSIF FOREVER con luz arcana turquesa" width="256" height="256"></p>

[English](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/README.en.md) · **Autor: Bruno Wellick** · **Versión 0.2.1 — Beta**

**Los iconos originales de especialización de retail, en las ramas equivalentes de WoW Forever.** RetailSpecIconsForever cambia la presentación de contextos identificados sin cambiar nombres, identificadores, talentos ni comportamiento del juego. Utiliza recursos originales de Blizzard disponibles en el cliente, con referencia retail **12.1.5.70783**. No es un pack de estilo alternativo ni modifica archivos del juego.

Está dirigido a **WoW Forever/Camelot, interfaz 16001**. No requiere una suite de UI, dependencias obligatorias ni un botón de minimapa. Funciona con interfaz española o inglesa.

**Estado de validación:** hay revisión de fuentes, auditorías de recursos y pruebas automatizadas. La comprobación visual, el comportamiento real en combate y la ausencia de taint siguen pendientes dentro de WoW. La entrega se distribuye como beta; una prueba con mocks no acredita compatibilidad real en el cliente.

## Inicio rápido

1. Instala el ZIP principal y activa **RetailSpecIconsForever** en la lista de addons.
2. Entra al juego y abre los talentos o el libro de hechizos. Las superficies compatibles se actualizan automáticamente cuando están disponibles.
3. Usa **/rsif preview** para comparar las 27 ramas, o **/rsif** para ajustar las opciones.

No tienes que seleccionar manualmente tu especialización, importar un perfil ni escoger un proveedor de iconos. Si ya tenías preferencias que conservaban originales y ahora quieres todas las sustituciones permitidas, usa **Aplicar todas** o **/rsif all**. Esa acción reactiva el addon y sus integraciones compatibles y restablece las 25 ramas admitidas; no elimina las dos excepciones obligatorias.

## Instalación y descargas

### GitHub o instalación manual

Descarga **RetailSpecIconsForever-0.2.1-forever.zip** desde [GitHub Releases](https://github.com/Bruno-Wellick/RetailSpecIconsForever/releases). Usa el archivo adjunto del addon, no el ZIP automático «Source code» de GitHub. El ejemplo BG es una descarga opcional independiente.

Con el juego cerrado, extrae la carpeta del ZIP en **_forever_/Interface/AddOns/**. La estructura debe quedar así:

    _forever_/
      Interface/
        AddOns/
          RetailSpecIconsForever/
            RetailSpecIconsForever.toc
            Core/
            Data/
            Integrations/
            UI/

Evita una carpeta doble, como AddOns/RetailSpecIconsForever/RetailSpecIconsForever/. Activa el addon en la selección de personajes. Si actualizaste archivos con el juego abierto, termina la instalación y ejecuta **/reload**.

### WowUp

En WowUp, selecciona **tu instalación de Forever** y abre **Get Addons → Install from URL**. Introduce la URL del repositorio:

    https://github.com/Bruno-Wellick/RetailSpecIconsForever

Selecciona el canal **Beta** si fuese necesario para recibir la publicación 0.2.1. La URL del repositorio permite seguir sus publicaciones; una URL directa de un ZIP no equivale a ese seguimiento. Instalar por URL no significa que el proyecto esté indexado en la búsqueda de WowUp Hub.

### CurseForge

La API oficial aceptó la subida de la beta: **proyecto 1843216, archivo 9939214**, para Forever 1.60.1. La aprobación y la disponibilidad pública del proyecto o de la descarga **todavía no se han verificado**. El autor puede comprobarlas en el [Author Portal de CurseForge](https://authors.curseforge.com/); el [registro de publicación](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/distribution/curseforge-submission.json) conserva los identificadores reales.

Hasta confirmar una descarga pública, utiliza GitHub o WowUp mediante la URL anterior. No se publica aquí un slug ni un enlace de descarga de CurseForge supuesto.

## Qué cambia y qué conserva

El mapeo abarca **las 27 ramas de las nueve clases presentes en Forever**:

- **25 ramas** permiten el recurso original de retail y se activan por defecto.
- **9 imágenes nativas cambian visiblemente**.
- **16 ya coinciden con el arte retail**: pueden estar correctamente activadas sin que veas un dibujo diferente.
- **2 ramas conservan siempre el icono del contexto anfitrión**.

En la tabla, **†** indica una imagen nativa distinta al destino retail. La textura o el recorte de otro addon pueden tener un aspecto diferente.

| Clase | Usan arte retail | Conservan original |
|---|---|---|
| Guerrero | Armas †, Furia, Protección | — |
| Paladín | Sagrado, Protección †, Reprensión | — |
| Cazador | Dominio de bestias / Bestias †, Puntería †, Supervivencia † | — |
| Pícaro | Asesinato †, Sutileza | Combate |
| Sacerdote | Disciplina †, Sagrado †, Magia sombría / Sombra | — |
| Chamán | Combate elemental / Elemental, Mejora †, Recuperación / Restauración | — |
| Mago | Arcano, Fuego, Escarcha | — |
| Brujo | Aflicción, Demonología, Destrucción | — |
| Druida | Equilibrio, Recuperación / Restauración | Combate feral mixto |

La [tabla técnica completa](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/equivalences.md) documenta cada identidad, decisión, recurso y procedencia. Las claves incluyen la clase: Sagrado de sacerdote y paladín, Protección de guerrero y paladín y las dos Restauraciones no se confunden.

### Las tres decisiones importantes

**Pícaro Combate:** conserva su presentación original. Nunca se transforma en Forajido por compartir una posición histórica o un número.

**Druida Combate feral:** Forever reúne gato y oso en una rama. El addon conserva esa identidad y su icono; no lo divide en Feral/Guardián ni lo cambia al cambiar de forma o de rol.

**Cazador Supervivencia:** usa por defecto el arte original de Supervivencia retail por una decisión visual explícita del proyecto. Esto no afirma una equivalencia inequívoca entre el diseño híbrido de Forever y la especialización moderna, ni cambia su nombre o sus talentos. Puedes conservar su icono del anfitrión desmarcando su opción de usar retail.

## Cobertura real

| Superficie | Qué se sustituye | Límite |
|---|---|---|
| Talentos Blizzard propios | Iconos que identifican las ramas | No modifica los nodos individuales |
| Talentos Blizzard inspeccionados | Cabeceras de ramas de la UI de inspección de talentos | Reutiliza la información que ya proporciona Blizzard |
| Libro de hechizos Blizzard | Pestañas de categorías correspondientes a ramas verificadas | No cambia los botones de habilidades |
| Talents Forever / TalentsForeverBook | Las tres cabeceras del plan seleccionado | Exige métodos y modelo de ramas compatibles; no cubre sus listas populares, historial o avisos |
| Consumidores de la API | Texturas o segmentos de texto registrados con identidad válida | El otro addon debe integrarse voluntariamente |

También puede representar ramas de otros jugadores **cuando el anfitrión ya ofrece una identidad válida para ese contexto**. No crea una cola global de inspecciones ni deduce una spec por clase, rol, equipo, hechizos observados, forma o mayoría de puntos. Una cabecera de rama puede representar la rama sin demostrar que el jugador la haya elegido.

Los iconos de clase, rol, retrato, forma, habilidad, aura u objeto conservan su función. Details!, BetterBlizzFrames y BetterBlizzPlates fueron investigados, pero no tienen un adaptador que acredite la procedencia de rama necesaria en las versiones revisadas. El medidor Blizzard tampoco ofrece esa identidad pública suficiente. No se anuncia compatibilidad visual con ellos ni con cualquier futuro addon de BG. Consulta versiones y motivos en la [matriz de cobertura](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/coverage.md).

## Comandos

Los comandos son iguales en todos los idiomas.

| Comando | Uso |
|---|---|
| **/rsif** | Abrir opciones, comparación y compatibilidad |
| **/rsif all** | Activar globalmente, habilitar integraciones registradas y permitir las 25 ramas admitidas |
| **/rsif preview** | Abrir la comparación Original / Retail / Resultado |
| **/rsif status** | Mostrar cliente, capacidades, integraciones y motivos de fallback |
| **/rsif debug** | Alternar diagnóstico adicional; desactivado inicialmente |
| **/rsif widget** | Leer el widget bajo el puntero y hasta seis regiones directas accesibles |
| **/rsif on** | Activar globalmente conservando las preferencias por rama e integración |
| **/rsif off** | Desactivar globalmente |

**/reload** es el comando del juego para recargar la interfaz después de instalar o actualizar archivos; no restablece las preferencias de RSIF.

## Opciones y ejemplos de uso

En **Opciones**, el control global activa o desactiva el addon. Las casillas de **Usar iconos retail por especialización** tienen sentido positivo: **marcada = retail; desmarcada = original del anfitrión**. Combate y Feral mixto permanecen desmarcados y bloqueados.

Ejemplos:

- **Quieres todos los iconos admitidos:** pulsa **Aplicar todas** o ejecuta **/rsif all**. Ten en cuenta que restablece tus elecciones de conservar originales para esas 25 ramas.
- **Prefieres Supervivencia original:** desmarca únicamente Cazador → Supervivencia. Bestias, Puntería y las demás ramas siguen con sus opciones actuales.
- **Quieres Talents Forever original pero Blizzard con retail:** abre **Compatibilidad** y desactiva solo la integración de TalentsForeverBook.
- **Quieres una pausa sin perder ajustes:** usa **/rsif off** y después **/rsif on**. Esto no equivale a Aplicar todas.

En **Comparación**, Original es la referencia **nativa de Blizzard**, Retail es el destino cuando existe y Resultado respeta las opciones y excepciones. No es una captura del icono personalizado de otro addon ni una herramienta para averiguar la spec de un jugador.

En **Compatibilidad** puedes consultar el estado de cada integración, las incidencias y la diferencia entre una build auditada por contenido y otra compatible por contratos. Los estados de productos no cubiertos no representan adaptadores instalados.

El idioma se selecciona automáticamente: **esES/esMX en español, enUS/enGB en inglés**, con fallback inglés para otros locales. Las identidades y los recursos no dependen de nombres traducidos.

## Actualizaciones, combate y preferencias

Un número de parche nuevo o una versión nueva de TalentsForeverBook, por sí solos, no desactivan el addon. La continuidad depende del proyecto Forever, interfaz 16001, APIs necesarias, datos de las ramas y puntos de presentación. Cada recurso debe mantener su ruta nativa e identificador esperado. Una modificación real de esos contratos puede requerir mantenimiento; no se promete compatibilidad automática universal.

La verificación de identidad de un recurso en futuros parches **no recalcula sus píxeles desde Lua** ni se presenta como una auditoría visual. Ante información desconocida, restringida o incompatible se conserva la presentación del anfitrión.

Actualiza reemplazando solo la carpeta de este addon, o mediante el gestor elegido. Las opciones se guardan por cuenta en **RetailSpecIconsForeverDB**. Una migración de preferencias antiguas se aplica una sola vez; tus elecciones posteriores sobreviven a actualizaciones y recargas. Una configuración de esquema posterior se conserva intacta y se utiliza temporalmente en modo de solo lectura.

Al desactivar se liberan las asociaciones y se solicita al anfitrión que dibuje su **estado vigente**. Los redibujos solicitados durante combate se aplazan hasta salir. No se restaura una imagen antigua perteneciente a otra unidad. Si otro addon escribe después, puede ganar; RSIF no lo combate con repintados continuos. No guarda historiales ni identidades de jugadores.

## Preguntas frecuentes y solución de problemas

**No aparece en la lista de addons.** Comprueba la instalación de Forever seleccionada, el nombre de la carpeta y la presencia de RetailSpecIconsForever.toc en su interior. Usa el ZIP adjunto del addon y evita carpetas dobles.

**Está activado, pero muchas imágenes parecen iguales.** Es normal en las 16 ramas cuyo icono nativo ya coincide con retail. Comprueba Armas, Bestias, Puntería o Supervivencia en una superficie cubierta, y consulta /rsif preview.

**Solo cambió Supervivencia, o había muchas ramas desactivadas.** Revisa las casillas. Si quieres restablecer todas las sustituciones permitidas, usa /rsif all. Esto modifica tus preferencias de RSIF expresamente; /rsif on solo activa globalmente.

**No cambia el retrato, una habilidad o un icono de clase de otro addon.** Esos elementos no son objetivos de spec. Una apariencia compartida con una especialización no basta para sustituirla.

**No veo cambios en un medidor, nameplate o addon de BG.** Comprueba la matriz de cobertura. Tenerlo instalado no implica que exista un adaptador.

**Una integración dejó de funcionar tras actualizarse.** Ejecuta /rsif status y consulta su causa. Puede haber cambiado un método, el modelo de ramas, un recurso o una restricción del cliente. El rechazo de una integración no debe desactivar las demás.

**Un icono vuelve a cambiar o se solapa con otro estilo.** Revisa el estado, prueba desactivar solo la integración afectada y compara con una UI limpia. Un escritor posterior puede prevalecer.

**Acabo de desactivar y sigue igual durante combate.** Sal de combate y deja que se redibuje el estado actual. Si continúa, recarga la interfaz y consulta el diagnóstico.

Para un informe útil, incluye versión del addon, versión/build de Forever, superficie exacta, clase/rama y pasos para reproducirlo, si ocurría en combate, otros addons relevantes, salida de **/rsif status** y el error Lua si existe. Puedes adjuntar una captura. Usa [GitHub Issues](https://github.com/Bruno-Wellick/RetailSpecIconsForever/issues); **/rsif widget** ofrece una lectura dirigida del elemento bajo el puntero, sin volcar toda la UI.

## API y ejemplo de BG

Los autores pueden integrar voluntariamente la API opcional y versionada **RetailSpecIconsForeverAPI**, contrato 1. Permite consultar capacidades, resolver identidades inequívocas de Forever, aplicar o liberar texturas registradas, generar segmentos de texto con dimensiones explícitas y recibir cambios de configuración. No modifica APIs globales del juego. Sin RSIF, el consumidor conserva su icono habitual.

La identidad y la asociación a una fila o jugador son responsabilidad del anfitrión. Las mismas excepciones se aplican a todos los consumidores. Véanse [contratos y ejemplos de la API](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/API.md).

**RSIF_BGExample** es un ejemplo ejecutable opcional con una textura neutral propia y estados Armas / Combate / desconocido. Demuestra sustitución contextual, texto enriquecido, reciclaje y fallback sin anunciar compatibilidad con un producto real. Instala su ZIP separado como carpeta hermana, no desde la copia anidada de examples, y abre **/rsifbg**. [Instrucciones del ejemplo](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/examples/RSIF_BGExample/README.md).

## Documentación y validación

- [Equivalencias e identidades](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/equivalences.md).
- [Recursos y procedencia](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/resources.md).
- [Fuentes y licencias](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/sources.md).
- [Pruebas manuales en juego](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/manual-testing.md).
- [Resultados y límites de validación](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/docs/validation.md).

La comprobación manual debe incluir UI limpia, cada integración declarada, /reload, abrir y cerrar ventanas, inspección, cambios de contexto o plan y combate/final de combate. Las pruebas automatizadas cubren lógica, equivalencias, recursos, propiedad de widgets, cargas tardías y UI en los cuatro locales declarados. No prueban el renderizador real, FPS, colocación ni ausencia de taint.

Para desarrollo, desde la raíz: **python3 tools/check.py --lua luajit** y **python3 tools/package.py**. También se admite un intérprete Lua 5.1 apropiado.

## Desinstalación y licencia

Cierra el juego y elimina únicamente **Interface/AddOns/RetailSpecIconsForever**. Si instalaste el ejemplo, elimina también **RSIF_BGExample**. Para borrar asimismo las preferencias, elimina opcionalmente RetailSpecIconsForever.lua y su .lua.bak de la carpeta SavedVariables de la cuenta. No es necesario borrar preferencias para actualizar.

**Autor: Bruno Wellick.** El código y la documentación originales se distribuyen bajo [licencia MIT](https://github.com/Bruno-Wellick/RetailSpecIconsForever/blob/main/LICENSE). World of Warcraft y sus imágenes pertenecen a Blizzard Entertainment; el arte de especializaciones se referencia desde el cliente y no se redistribuye. El logo es identidad gráfica del proyecto, no un sustituto de los iconos del juego.
