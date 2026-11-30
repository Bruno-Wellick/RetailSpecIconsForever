# RSIF BG Example

Consumidor mínimo y ejecutable de la API v1. **No es compatibilidad con un addon BG real.** No inspecciona jugadores ni crea una base de datos de specs.

Instala el ZIP separado `RSIF_BGExample-0.2.1.zip`, o copia esta carpeta como hermana del addon principal: `Interface/AddOns/RSIF_BGExample/RSIF_BGExample.toc`. Su copia anidada dentro de `RetailSpecIconsForever/examples` no se carga por sí sola. Funciona sin el addon principal.

- `/rsifbg`: abrir/cerrar la ventana.
- `/rsifbg next` o **Siguiente / Next**: reciclar la misma fila entre Armas, Combate y spec desconocida.
- `/rsifbg detach`: desconectar la API y volver a la presentación propia.
- `/rsifbg attach`: conectar de nuevo, sin duplicar el registro ni la suscripción.

Armas usa la identidad verificada `forever/WARRIOR/tree1117/group11650`. La textura neutral propia `Media/neutral-fixture.tga` cambia a la imagen retail aunque no pertenezca a Blizzard. Combate y ausencia de datos mantienen el damero. Ese recurso neutral es una fixture original de pruebas bajo MIT, **no una ilustración de especialización ni una aproximación al arte retail**.

El renderer dibuja primero el estado vigente del anfitrión y después llama Apply. El token numérico cambia al reciclar. Al liberar, su redibujo no reutiliza una captura antigua. El segmento de texto se obtiene con dimensiones y desplazamientos explícitos; prefijo, escapes, color y enlace permanecen iguales. Si la integración está desactivada o Resolve conserva, el texto mantiene su segmento original.

Se comprueban ambas órdenes de carga con la API real y mocks del cliente en `tests/bg_example.lua`. La carga, el aspecto y las restricciones reales dentro de WoW siguen pendientes. El contrato está en `RetailSpecIconsForever/docs/API.md`, en el addon principal.
