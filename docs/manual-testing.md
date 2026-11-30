# Validación en el cliente

## Evidencia y pendientes

Comprobado fuera de WoW: referencias 70938, 71037 y actual 71139; 27 identidades nativas, 34 recursos decodificados, 25 comparaciones de contenido retail y ocho DB2 nativas coincidentes. En 71139 se contrastaron además las 34 rutas canónicas con sus IDs y bytes. Las pruebas automáticas ejercitan parches futuros simulados y el rechazo de contratos o recursos incompatibles; los resultados están en el informe de validación.

**Pendiente en todos los casos:** ejecutar WoW Forever, observar cada integración, validar combate y comprobar taint. No se ha medido rendimiento en juego. Registrar build, versión de cada addon, resultado, pasos y errores sin guardar historiales de jugadores.

## UI limpia

1. Con el juego cerrado, instalar únicamente la carpeta `RetailSpecIconsForever` dentro de `Interface/AddOns`. No copiar la carpeta exterior del repositorio ni instalar el ejemplo dentro de otra carpeta del addon.
2. Activar el addon y abrir `/rsif status`. En la instalación actual, confirmar Forever `1.60.1.71139`, interfaz `16001`, mapeo `forever-contract-retail70783-v4` y auditoría manual registrada. La compatibilidad exige el proyecto nativo Forever y sus contratos; no se bloquea por un número de parche nuevo.
3. Abrir `/rsif preview`: revisar las 27 filas original / retail / resultado. Armas, Bestias, Puntería, Supervivencia, Asesinato, Disciplina, Sagrado de sacerdote, Protección de paladín y Mejora deben mostrar el cambio. Otras dieciséis equivalencias ya coinciden; las dos excepciones obligatorias conservan el original y explican por qué. Supervivencia debe mostrar FileDataID retail 461113 y el motivo de la petición expresa, con su casilla de usar retail disponible y marcada inicialmente.
4. Abrir/cerrar talentos varias veces y usar `/reload`. Confirmar nombres, puntos, nodos de habilidades, posiciones, tamaños, transparencias, colores y bordes. Ningún nodo de habilidad debe sustituirse.
5. Abrir el libro de hechizos. Revisar categorías de ramas y comprobar que General, mascotas, profesiones, hechizos y habilidades no cambian.
6. Desactivar y activar globalmente cinco veces. Repetir por integración y por especialización. La UI debe volver a su estado vigente, sin imágenes antiguas, errores ni aumento de hooks instalados.
7. Instalar con preferencias nuevas: habilitar el addon, abrir primero talentos y después el libro; las sustituciones deben aparecer sin seleccionar un estilo ni activar cada superficie. Repetir tras `/reload` y al abrir por primera vez una UI cargada bajo demanda. Las preferencias explícitas de desactivación deben seguir respetándose.
8. Repetir `/reload` con talentos y libro cerrados, abrirlos después y comprobar Bestias, Puntería y Supervivencia. Al desactivar una rama y volver a cargar, la opción debe mantenerse; un parche nuevo no reinicia preferencias con `retailDefaultsRevision=1`.

## Después de un parche futuro

- Si conserva proyecto Forever, interfaz 16001 y contratos públicos, comprobar que el addon sigue funcionando sin editar versiones ni reinstalarlo. El estado debe indicar compatibilidad por contratos y ausencia de auditoría manual para esa build; no debe afirmar un rehash de sus imágenes.
- Comprobar la comparación visual de las 27 ramas. Si una ruta ya no identifica el recurso esperado, ese icono debe conservar el original y las demás ramas compatibles seguir funcionando. No modificar CASC ni otros addons para simular el fallo; los fixtures cubren ese caso.
- Si cambian las APIs, el modelo o la interfaz, el componente afectado debe conservar la presentación y explicar el motivo. La compatibilidad automática no sustituye mantenimiento ante cambios reales de contrato.

## Preferencias anteriores y botón Aplicar todas

1. Con preferencias anteriores a la migración de 0.1.2, comprobar que se habilitan las 25 sustituciones una sola vez, incluidas Bestias, Puntería y Supervivencia, sin modificar Combate ni Feral mixto. Si la migración ya se guardó, 0.2.0 debe respetar las elecciones posteriores.
2. En `/rsif`, comprobar el significado positivo de las casillas: **marcada usa retail; desmarcada conserva original**. Las dos excepciones obligatorias deben estar desmarcadas y bloqueadas.
3. Desmarcar Bestias, comprobar su icono original y ejecutar `/reload`. Debe seguir desmarcada: la migración no se repite. Marcarla para volver al arte retail.
4. Desactivar varias ramas y una integración compatible; pulsar **Aplicar todas**. El addon y las integraciones compatibles deben reactivarse, las 25 casillas permitidas quedar marcadas y el comparador actualizarse. No deben habilitarse integraciones declaradas no cubiertas.
5. Desactivar globalmente y pulsar **Aplicar todas** para recuperarlo. Si la configuración pertenece a un esquema posterior, comprobar que el botón está deshabilitado y no modifica SavedVariables.

## Identidad, grupos e inspección

- Probar dos clases que compartan nombre: Sagrado sacerdote/paladín, Protección guerrero/paladín y Recuperación chamán/druida.
- Inspeccionar manualmente a un jugador y después a otro de distinta clase; cerrar y reabrir talentos. La cabecera debe seguir la información del anfitrión, nunca la fila o el jugador anterior.
- Cambiar grupo, entrar/salir de grupo y cambiar talentos o grupo activo de talentos. Los iconos deben actualizarse cuando lo haga la UI del anfitrión.
- Probar un personaje sin datos suficientes y un cliente de otro idioma. El idioma no debe alterar las equivalencias y la ausencia de identidad debe conservar el icono.
- Con Combate y Combate feral, comprobar original. En druida, cambiar gato/oso o rol del grupo no debe asignar Feral/Guardián artificialmente.
- Con Supervivencia, comprobar el arte retail en talentos propios, inspección y las categorías de rama del libro que existan. Desmarcar su opción de usar retail, comprobar el icono vigente del anfitrión y marcarla para volver a retail; los nombres, puntos y habilidades permanecen iguales.

## Combate y final de combate

Entrar en combate con cada ventana permitida por Blizzard. Abrir/cerrar las que el cliente permita y cambiar grupo cuando sea posible. Observar el final de combate y repetir el refresco. Si una acción está protegida o sus datos están restringidos, debe conservarse la presentación y diferirse el trabajo permitido; no se debe inferir la identidad ni manipular secretos.

Activar errores Lua o una herramienta de errores ya instalada para registrar fallos. Revisar taint mediante las herramientas admitidas por el cliente. La ausencia de errores en mocks o en una sesión breve no demuestra ausencia de taint.

## Integración Talents Forever

1. En 71139, instalar/activar la versión actual revisada `0.38.34.20261129`. Probar ambas órdenes de carga y `/reload` con su ventana cerrada y abierta. Las versiones anteriores revisadas son `0.38.31.20261122` y `0.38.25.20261112`; el adaptador no utiliza sus números como permisos.
2. Abrir el planificador, cambiar entre las nueve clases y reconstruir las ramas. Revisar sus tres cabeceras: la identidad debe corresponder al plan seleccionado, sin depender de la clase del personaje.
3. Verificar recorte, transparencia y dimensiones del anfitrión. Los iconos de habilidades de los árboles deben permanecer intactos.
4. Desactivar solo `talentsforeverbook`: sus cabeceras vuelven al dibujo actual del plan. Blizzard y el resto del addon siguen funcionando.
5. Cuando se actualice Talents Forever, comprobar que un modelo compatible sigue funcionando sin añadir su versión a una lista. Si faltan métodos o cambian las nueve clases / 27 ramas, debe conservar la presentación y mostrar la causa, aunque el número de versión sea conocido.
6. Seleccionar cazador y comprobar que Supervivencia cambia automáticamente al arte retail por la misma política que Blizzard; no modificar ningún nodo individual de talentos.

## Ejemplo BG opcional

Copiar `examples/RSIF_BGExample` como carpeta hermana en `Interface/AddOns/RSIF_BGExample` y activarla. Esto es una fixture, no un addon BG real.

- Ejecutar `/rsifbg`: la textura anfitriona gris debe cambiar a Armas retail; el segmento de texto cambia, conservando prefijo, `||`, color, enlace, dimensiones y desplazamientos.
- Pulsar **Siguiente / Next**: Combate conserva el damero propio del anfitrión, luego la fila desconocida también. Volver a Armas y comprobar que ninguna fila hereda el icono anterior.
- Usar `/rsifbg detach` y `/rsifbg attach` repetidamente; comprobar que no se duplican registros ni suscripciones.
- Desactivar globalmente, por rama y mediante la integración `bg_example`; tanto textura como texto vuelven al estado normal del ejemplo.
- Desactivar/desinstalar RSIF y recargar: el ejemplo sigue mostrando su textura y texto habituales sin errores.
- Cargar el consumidor antes de RSIF en una prueba controlada: `ADDON_LOADED` debe permitir conectarlo después. No cambiar `.toc` de otros addons para hacer la prueba.

## Diagnóstico y conflictos

`/rsif`, `/rsif status`, `/rsif preview` y `/rsif debug` permiten revisar opciones, recursos y motivos. El debug comienza desactivado; terminar la prueba desactivándolo. Usar el diagnóstico dirigido al widget seleccionado solamente con información pública y cuando el cliente permita consultarla. No solicitar volcados de toda la UI ni datos de jugadores.

Si otro addon vuelve a escribir el mismo icono, registrar el contexto y desactivar esa integración desde las opciones; no añadir un bucle `OnUpdate` para competir. Anotar la combinación de versiones y probar cada integración declarada por separado antes de combinarlas.
