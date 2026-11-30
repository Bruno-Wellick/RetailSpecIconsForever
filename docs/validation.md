# Validación de la entrega 0.2.1

Fecha: **30 de noviembre de 2026**. Cliente actual auditado: Forever **1.60.1.71139**, interfaz **16001**; TalentsForeverBook **0.38.34.20261129**. Arte de referencia: retail **12.1.5.70783**.

## Causa y corrección duradera

La versión anterior dependía de listas exactas de builds y versiones de TalentsForeverBook. Un nuevo número bloqueaba integraciones aunque conservaran las mismas APIs y datos. Las preferencias actuales estaban activadas y sin exclusiones: no era una recaída de las casillas.

La versión 0.2.0 comprueba el proyecto nativo Camelot/Forever, la interfaz 16001 y las funciones requeridas. Cada recurso ya autenticado debe conservar su ruta nativa y resolver al mismo FileDataID. El planificador debe mantener sus cuatro métodos y el modelo de nueve clases y 27 ramas. Los números de build/version dejan de autorizar o bloquear la presentación.

El diagnóstico distingue **build auditada por contenido** de **compatibilidad por contratos**. La segunda permite futuros parches compatibles, pero no afirma un nuevo hash de sus píxeles desde Lua. Un cambio real de APIs, interfaz, identidades o recursos puede requerir mantenimiento. No hay un servicio externo ni descargas automáticas de código.

## Resultados fuera del juego

| Comprobación | Resultado |
|---|---|
| Proyecto nativo y APIs | WOW_PROJECT_CAMELOT=18 y API global GetFileIDFromPath verificados en fuentes de 71139 |
| Recursos actuales | 34 lecturas completas; hashes y BLP 64×64 idénticos al arte autenticado |
| Rutas originales | 34 rutas abiertas por nombre y por ID; mismo FileDataID, contenido y CKey |
| Referencia retail | 25 CKey oficiales coinciden; no se redistribuye arte ni se descarga un cliente retail |
| Datos de ramas | Ocho DB2 primarios idénticos; las 27 ramas mantienen sus asociaciones |
| Código Blizzard | 22 archivos operativos con blobs idénticos a la auditoría anterior |
| Planificador actual | 9 clases/27 ramas y cuatro métodos confirmados; sin puerta por versión exacta |
| Núcleo real | 187 aserciones |
| Adaptadores | 65 aserciones |
| TOC y ciclo de vida, build 70938 | 207 aserciones |
| UI y diagnóstico esES/esMX/enUS/enGB | 877 aserciones |
| Ejemplo BG con API real | 221 aserciones |
| Contratos de cliente y recursos | 1867 aserciones |
| TOC y ciclo de vida, build 71139 | 207 aserciones |
| TOC y ciclo de vida, build futura simulada 71140 | 207 aserciones |

Total del runner: **3838 aserciones**, seis suites y tres escenarios completos de ciclo de vida, ejecutados con LuaJIT. Los límites de WoW se simulan explícitamente; se ejecutan los módulos de producción. No equivale a una prueba en el cliente ni a una medición de rendimiento.

La entrega 0.2.1 añade documentación de instalación y uso en inglés, autoría de Bruno Wellick y metadatos de distribución Forever. Se comprueban las mismas identidades, decisiones y recursos con nombres de clase localizados en los cuatro locales. La UI selecciona inglés automáticamente en enUS/enGB y como fallback, y español en esES/esMX. No cambia la política visual ni repite la migración de preferencias.

Los fixtures admiten una versión futura compatible y rechazan una versión conocida con contrato roto. Comprueban recursos ausentes, ruta/ID discordante, respuestas secretas o errores, clientes ajenos, preferencias conservadas, Combate/Feral, Supervivencia retail, filas recicladas, hooks únicos, combate y restauración vigente. Un recurso que no confirma su identidad conserva su original sin desactivar las otras ramas.

## Evidencia y reproducción

Los nuevos recibos son `evidence/audit-patch-71139.json` y `evidence/ui-patch-71139.json`. Registran fuentes fijadas, hashes y la comprobación local actual. Se conservan `resources-pre-71139.json` y `audit-pre-71139.json` para mantener los hashes y entradas históricas; los recibos anteriores no se reescriben para aparentar otra auditoría.

```sh
python3 tools/check.py --lua luajit
python3 tools/package.py
```

También se ejecutó `tools/verify_assets.py`: las 34 rutas, hashes y decodificaciones locales y los 25 CKey coincidieron, sin exportar imágenes ni modificar CASC. El test de evidencias comprueba coherencia y procedencia; por sí solo no repite la extracción.

## Instalación y pendientes

La instalación se reemplaza con copia de respaldo; se verifican todos los archivos contra el ZIP y se conserva SavedVariables. No se modifican otros addons, el cliente ni sus datos. Los ZIP tienen una sola raíz y sumas SHA256.

**Pendiente dentro de WoW:** comprobar la carga visual, interacción con skins, combate, valores secretos reales y taint. No se publica garantía de compatibilidad eterna ni resultados de rendimiento. Seguir la [guía manual](manual-testing.md) después de `/reload`.

La [matriz](coverage.md) sigue distinguiendo las superficies implementadas de las no cubiertas. Un parche compatible no convierte una imagen de clase, habilidad, forma o retrato en identidad de especialización.
