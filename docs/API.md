# API pública 1

`RetailSpecIconsForeverAPI` es un global opcional. La versión de contrato (`api.version == 1`) es independiente de la versión del addon (`0.2.1`). Todas las llamadas usan **punto**, no dos puntos. No hay dependencia obligatoria; sin API el consumidor dibuja su icono habitual.

## Identidad y resolución

```lua
local identity = {
    sourceClient = "forever", classToken = "WARRIOR",
    kind = "traitGroup", treeID = 1117, id = 11650,
}
local api = RetailSpecIconsForeverAPI
local result = api and api.Resolve(identity)
```

La versión 1 admite exclusivamente `sourceClient="forever"` con clase token inglesa, y tres formas inequívocas:

| `kind` | `id` | Ejemplo |
|---|---|---|
| `traitGroup` | `groupID`, acompañado de `treeID` | Guerrero, árbol 1117, grupo 11650 = Armas |
| `skillLine` | ID nativo de rama | Guerrero, 26 = Armas |
| `nativeKey` | Clave estable de la tabla documentada | Guerrero, `"arms"` |

Una rama conocida no equivale a haber identificado la spec de un jugador: el consumidor debe proporcionar esa asociación con certeza y para **su contexto vigente**. Los encabezados de árboles pueden representar una rama aunque ningún jugador la haya elegido. No pasar un `specID` retail como ID de Forever. Por ejemplo, `skillLineID=253` es Asesinato del pícaro, mientras `specID=253` retail pertenece a Bestias del cazador. Índices, nombres traducidos, IDs generales de clase, mascota, rol o imágenes no son identidades aceptadas.

`Resolve(identity)` siempre devuelve una nueva tabla:

```lua
{ decision="replace", reason="identity-continuity", key="WARRIOR:arms",
  icon={kind="texture", fileDataID=132355,
        path="Interface\\Icons\\Ability_Warrior_SavageBlow.blp", uv={0,1,0,1}, width=64, height=64,
        provenance={foreverBuild=70938, clientBuild=71139, verifiedClientBuild=71139,
                    resourceCheck="audited", retailBuild=70783, sha256="...",
                    retailCKey="...", source="Blizzard CASC"}} }
-- o {decision="keep", reason="...", key=...} sin icono sustituto
```

Las excepciones explícitas prevalecen sobre configuración y adaptadores. La ausencia de datos, una clase/rama desconocida, identidad restringida, origen no admitido o recurso sin verificar devuelve `keep`. No es una instrucción de vaciar la textura. El consumidor conserva el original. Los argumentos y las tablas del consumidor no se modifican; modificar los resultados no cambia los datos internos.

`foreverBuild` conserva la procedencia primaria 70938; `clientBuild` identifica siempre la build en ejecución. `verifiedClientBuild` solo aparece cuando esa build cuenta con auditoría manual registrada, y `resourceCheck` distingue `"audited"` de `"runtime-identity"`. En un parche futuro compatible, `clientBuild` puede ser 71140 mientras `verifiedClientBuild` está ausente y `resourceCheck="runtime-identity"`. Los hashes describen el recurso de referencia auditado; no son un rehash de los píxeles desde Lua.

La ruta `path` es nativa y auditada. Antes de resolver el descriptor se exige que la función global `GetFileIDFromPath(path)` devuelva públicamente el mismo FileDataID. Un resultado ausente, restringido, distinto o un error conserva el original solo para ese recurso, sin desactivar las demás ramas. Este cotejo verifica identidad de recurso; no sustituye la comprobación visual en juego.

Desde 0.1.1, `HUNTER:survival` devuelve `replace` con `reason="user-requested-retail-survival-art"`, spec retail 255 y FileDataID 461113, por petición visual expresa. No acredita continuidad de diseño entre clientes ni permite deducir la spec del jugador. Las identidades válidas son árbol 1091/grupo 11370, SkillLine 51 o clave `survival`, siempre con clase `HUNTER`. Combate del pícaro y Combate feral mixto siguen devolviendo `keep`. Todos los consumidores reciben la misma política mediante el resolver.

## Capacidades

`GetCapabilities()` devuelve una copia con `apiVersion`, versión del addon, `ready`, `supported`, `audited`, `sourceClient`, build, versión del mapeo, clases de identidad y capacidades de presentación. `ready` indica que SavedVariables ya se cargaron. El mapeo actual es `forever-contract-retail70783-v4`.

`supported` comprueba el proyecto nativo `WOW_PROJECT_ID == WOW_PROJECT_CAMELOT` (18), interfaz 16001, metadatos públicos con formato válido y las funciones requeridas: guardas de secretos, hooks y `GetFileIDFromPath` global. Cada adaptador valida además sus contratos de UI. No exige una build ni una versión exacta: un parche compatible puede funcionar sin actualizar RSIF. `audited` informa de una auditoría manual registrada —70938, 71037 o 71139— y no actúa como permiso de ejecución. `presentation.atlas` indica soporte de transporte, no una nueva equivalencia o recurso autenticado.

## Integraciones, texturas y propiedad

```lua
local api = RetailSpecIconsForeverAPI
local handle, binding
local token = 1
local function RenderCurrentRow()
    -- Siempre dibujar primero el estado ACTUAL del anfitrión.
    MyRow.Icon:SetTexture(myNormalIcon)
    MyRow.Icon:SetTexCoord(unpack(myNormalUV))
    if handle then
        binding = api.Apply(handle, MyRow.Icon, currentVerifiedIdentity, {
            token=token, crop={0.07,0.93,0.07,0.93},
        })
    end
end
if api and api.version == 1 then
    handle = api.RegisterIntegration("MyBG.specs", {
        label="MyBG", refresh=RenderCurrentRow,
    })
end
RenderCurrentRow()
```

- `RegisterIntegration(id, {label, refresh})` devuelve un handle opaco o `nil, reason`. El ID debe ser único, tener 1–80 caracteres alfanuméricos, `_`, `.` o `-`. `refresh` es obligatorio y debe consultar el estado actual; no debe reenviar una identidad histórica capturada. La asociación aparece en las opciones de RSIF.
- `Apply(handle, texture, identity, {token, crop})` registra/aplica esa asociación y devuelve un binding opaco o `nil, reason`. El consumidor debe dibujar su presentación habitual **antes de cada Apply**. No reemplaza métodos ni establece observadores globales. El consumidor sigue siendo propietario del contexto.
- `token` identifica la generación del propietario de la fila/widget; cambiarlo al reciclarla o cambiar sus datos. Se admiten cadenas, números y tablas públicas opacas; se recomienda un contador y evitar referencias a widgets dentro de tablas-token. No modificar handles ni bindings.
- `crop`, opcional, son cuatro coordenadas normalizadas dentro de la imagen/celda: `{left,right,top,bottom}`. Se compone con las UV del descriptor. No pasar las UV absolutas de una celda del sheet anterior como si fueran un recorte de la imagen nueva. La implementación también maneja descriptores internos con ocho coordenadas y atlas, sin redimensionar el widget.
- `Release(binding, expectedToken)` abandona la asociación y pide redibujar el estado vigente, suprimiendo su reaplicación a esa textura durante ese redibujo. Un binding o token anterior devuelve `nil, "stale-binding"` o `"stale-context"` sin alterar al propietario nuevo. Para una exclusión persistente, el consumidor debe dejar de llamar Apply para esa fila.
- `UnregisterIntegration(handle)` libera las asociaciones, deja los hooks de RSIF inertes y pide un redibujo nativo. No modifica funciones originales ni hooks de otros autores.

Una integración desactivada devuelve `integration-disabled`. Textura, padre o coordenadas inaccesibles, valores secretos, cliente incompatible y recurso ausente o con identidad no comprobable producen fallback. Un error de presentación desactiva esa integración y solicita reparación nativa, sin afectar las demás. Los callbacks de redibujo solicitados por RSIF se aplazan durante combate; al salir se consulta nuevamente el estado vigente.

El recurso y las UV son lo único que cambia RSIF. El anfitrión mantiene tamaño, posición, máscara, bordes, color, alpha, eventos y comportamiento. No existe captura/restauración de una textura antigua. Un escritor posterior gana hasta que el anfitrión vuelva a dibujar legítimamente; el diagnóstico puede informar la sobrescritura, sin intentar repintar en bucle.

## Texto enriquecido

```lua
local originalSegment = myHostIconMarkup
local segment = api and api.GetMarkup(currentVerifiedIdentity, {
    width=18, height=18, offsetX=1, offsetY=-1,
}) or originalSegment
myFontString:SetText(prefix .. segment .. suffix)
```

`GetMarkup(identity, layout)` devuelve únicamente el segmento `|T...|t`/`|A:...|a`, o `nil, reason`. Anchura/altura son enteros explícitos de 1–512 píxeles; desplazamientos son enteros de −512 a 512, opcionales con valor cero. Usa los helpers nativos comprobados. No añade colores ni modifica texto existente, escapes, enlaces o mensajes de chat. El consumidor conserva exactamente los bytes de `prefix` y `suffix`. El recorte de ocho coordenadas no se representa en markup y devuelve `unsupported-markup-crop`.

El consumidor debe respetar también su opción por integración: generar el segmento solo cuando la integración esté habilitada/aplicada, como hace el ejemplo BG mediante su binding. La función pura `GetMarkup` no conoce por sí sola qué integración la llama.

## Cambios, cargas tardías y errores

`Subscribe(callback)` devuelve una función de cancelación o `nil, "invalid-callback"`. Recibe `(reason, mappingVersion)` con `ready` o `configuration`; el consumidor redibuja con su estado actual. Llamar a la cancelación al desmontar. La versión de mapeo está también en capacidades; futuras revisiones del contrato pueden emitir cambios de mapeo. No se comparte historial de jugadores.

La revisión 0.1.2 mantiene el contrato API 1 y el mapeo v2. Su migración de preferencias reactiva una sola vez las 25 sustituciones autorizadas; el botón **Aplicar todas** permite repetir esa decisión y notifica `configuration` a los suscriptores. Las elecciones posteriores de desactivar ramas se conservan al recargar. La UI usa casillas positivas, pero las claves internas `preserve` siguen siendo negativas; los consumidores deben consultar el resolver y respetar la integración en lugar de interpretar directamente SavedVariables. Ni el botón ni la migración convierten Combate o Feral mixto en otra spec.

La revisión 0.2.0 conserva API 1 y usa contratos públicos para mantener compatibilidad entre parches. No repite la migración cuando `retailDefaultsRevision=1` ya está guardado. Las preferencias por rama, integración y activación global siguen vigentes. Un cambio de build no autoriza a ignorar esas opciones.

Conectar al recibir `ADDON_LOADED` si el API aún no existe; comprobar también al cargar el consumidor. No registrar varias veces el mismo ID ni varias suscripciones por cada refresh. Un `OptionalDeps: RetailSpecIconsForever` simplifica el orden, sin convertirlo en dependencia obligatoria.

Los errores operativos son `nil, reason`; las decisiones de resolución son tablas `keep/replace`. No se usa un post-hook para alterar retornos de APIs. No pasar valores secretos ni intentar liberarlos mediante conversión, logging, cachés o inferencias. Los callbacks que lanzan errores se registran como `callback-error`, sin publicar su contenido.

## Extensión futura

El [ejemplo BG ejecutable](../examples/RSIF_BGExample/README.md) carga y prueba exactamente este contrato, con un archivo propio que no pertenece a Blizzard. Un futuro consumidor que conozca la identidad y controle su textura o segmento de texto puede utilizarlo directamente. Addons con atlas privado, caché, render local inaccesible o identidad insuficiente necesitarán un adaptador propio o una interfaz del autor. No se promete integración automática con productos futuros.

La continuidad entre parches depende de que sigan existiendo los contratos y recursos utilizados. Una modificación real de interfaz, identidad o protocolo puede necesitar mantenimiento; no hay servicio de actualización ni proceso de fondo.
