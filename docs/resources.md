# Recursos originales

## Resultado de la verificación

Se usan recursos nativos por **FileDataID y ruta canónica auditada**, sin descargar arte al iniciar el addon ni empaquetar copias de imágenes de Blizzard. Los 25 destinos están verificados en la instalación actual Forever `1.60.1.71139`, con referencias anteriores 71037 y 70938.

Se realizaron lecturas completas, comprobación de cabecera BLP2, decodificación de sus 64×64 píxeles e inspección visual. La asociación spec → imagen procede de `ChrSpecialization` retail `12.1.5.70783`, obtenido del CDN oficial Blizzard. Los MD5 de los 25 archivos BLP completos de Forever coinciden con los CKey de contenido del manifiesto retail: son los mismos bytes, no aproximaciones ni miniaturas web.

Se verificaron además nueve recursos nativos distintos para completar los 27 originales, incluidas las dos excepciones obligatorias. Total: 34 imágenes únicas. Algunas ramas comparten imagen; eso no autoriza a modificar habilidades que la usen.

La auditoría de 71139 leyó y decodificó las 34 imágenes, tanto por FileDataID como por nombre: los bytes de ambas rutas de acceso coinciden, sus SHA256 mantienen la referencia 70938 y los 25 CKey retail coinciden. Los nombres candidatos del listfile se contrastaron con el CASC; no se aceptaron por su nombre ni por compartir una imagen.

En parches posteriores compatibles, `GetFileIDFromPath(nativePath)` debe devolver públicamente el FileDataID esperado antes de aplicar el recurso. Un resultado ausente, restringido, diferente o un error conserva solo ese icono. Este cotejo de identidad no calcula hashes ni inspecciona píxeles desde Lua y no se presenta como una auditoría visual del parche futuro. La referencia artística sigue siendo la previamente verificada.

La revisión 0.1.1 incorpora Supervivencia retail, spec 255 / FileDataID 461113, por petición visual expresa. Se comprobó su BLP2 completo de 6660 bytes, 64×64 píxeles, y el CKey oficial `5e69ef7c14b3d41c707b453cfa94fef5`; SHA256 `9edb0b6287bb5217ff6b51501ece777059d51a6689f3c877519bd895751e7c84`. Su procedencia artística está verificada; ello no convierte el diseño híbrido de la rama Forever en una identidad retail inequívoca.

## Descriptores y recortes

Los recursos verificados son imágenes individuales de 64×64, con coordenadas completas `{0, 1, 0, 1}`. No son celdas de una hoja ni atlas. La presentación debe descartar el UV de una celda anterior al aplicar una imagen individual; el consumidor puede declarar un recorte intencional en `Apply`.

La capa interna de presentación admite descriptores de textura, atlas y UV, comprobados mediante fixtures. La API pública recibe una identidad y aplica exclusivamente su descriptor resuelto; no acepta un descriptor arbitrario del consumidor. El manifiesto actual no anuncia un atlas retail inexistente. El addon no comprueba la carga solo porque `SetTexture` haya aceptado el argumento. La vista de comparación en juego sigue siendo necesaria para comprobar el renderizado de cada cliente.

Los descriptores mantienen `provenance.foreverBuild=70938` como origen primario y `clientBuild` como build en ejecución. `verifiedClientBuild` solo se incluye para las builds con auditoría manual registrada —70938, 71037 y 71139—; `resourceCheck` vale `audited` o `runtime-identity`. Los hashes conservan su procedencia histórica. Una build no incluida puede usar el recurso si mantiene los contratos y supera el cotejo de ruta/ID; la lista de auditorías no bloquea la ejecución.

## Evidencia incluida

- `evidence/resources.json`: manifiesto de los 34 recursos, tamaño, SHA256, build y CKey retail cuando procede.
- `evidence/image-report.json` y `native-image-report.json`: longitud completa, formato, dimensiones y resultado de lectura.
- `evidence/retail-forever-content-comparison.json`: 25 comparaciones de contenido idéntico.
- `evidence/audit-manifest.json`: hashes de las tablas DB2 utilizadas y versiones de procedencia.
- `evidence/audit-patch-71037.json`: 34 imágenes, 25 CKey retail y ocho DB2 nativas comprobados de nuevo en 71037.
- `evidence/audit-pre-71037.json`: manifiesto de referencia anterior a admitir 71037.
- `evidence/audit-patch-71139.json`: 34 recursos abiertos por ruta y por ID, decodificados y comparados; 25 CKey retail y ocho DB2 nativas coincidentes.
- `evidence/resources-pre-71139.json` y `audit-pre-71139.json`: referencias anteriores a añadir las rutas canónicas y la política por contratos.

Los manifiestos contienen datos de auditoría. No incluyen imágenes del juego, DB2 completos, personajes, cuentas ni historiales de jugadores.

## Distribución

El código del addon no concede derechos sobre el arte de Blizzard. Referenciar imágenes ya presentes evita redistribuirlas o modificar CASC. No se incluyen packs Fabled ni ilustraciones generadas.

`examples/RSIF_BGExample/Media/neutral-fixture.tga` es un damero gris propio de prueba. Sirve únicamente para demostrar que una textura ajena a Blizzard también puede sustituirse con identidad válida; nunca se propone como icono de especialización.
