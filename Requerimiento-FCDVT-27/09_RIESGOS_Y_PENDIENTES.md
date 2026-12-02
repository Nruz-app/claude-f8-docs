# FCDVT-27 — Riesgos y pendientes

## 1. Hallazgos de la revisión (02-12-2026)

| # | Hallazgo | Severidad | Resultado |
|---|---|---|---|
| H-1 | Regresión: el cambio del 01-12 quitó el camino de producción para operaciones no `COMPENSA` en CON ERROR EN SAP | Alta | **Corregido** (restaurado) |
| H-2 | `04_grants_sinonimos.sql` sin sinónimo del usuario del exe → PLS-00201 en test | Alta | **Corregido** |
| H-3 | `obtenerFechaContable` oculta el error y envía la fecha original | Media | No se corrige (D-09) |
| H-4 | El contador suma aunque `cambiarFechaContableNueva` falle | Baja | No se corrige (D-09) |
| H-5 | En POR ENVIAR, operación no `COMPENSA`: el botón se ve pero no hace nada ni avisa | Baja | No se corrige; documentado |
| H-6 | El `UPDATE` de CON ERROR no valida `SQL%ROWCOUNT` (Colombia sí) | Baja | No se corrige; documentado |

## 2. Hallazgo sobre la recaudación (02-12-2026)

En Chile, `PRC_LOGCAB_F8` manda a SAP `D_FECHA_CONTABLE` también para `REC.` (la rama que usaría `N_IDPAREO` es inalcanzable, `02` §4). El camino de producción restaurado para operaciones no `COMPENSA` graba la fecha en `N_IDPAREO`, así que **no cambia la fecha contable que recibe SAP** para la recaudación. Es el comportamiento que ya tenía producción y la recaudación está fuera del alcance de HU-08 (solo compensaciones). **Pendiente de negocio:** si Chile necesita corregir la fecha de la recaudación, hay que cambiar `D_FECHA_CONTABLE` (y no solo `N_IDPAREO`), como se hizo en Colombia.

## 3. Riesgos

1. Override invisible al re-buscar y tabla que no se limpia sola (purga manual con Q7 de `05_pruebas.sql`).
2. Corrección por paquete: no se pueden dar fechas distintas a filas del mismo paquete.
3. Sin transacción: cada fila se confirma sola.

## 4. Pendientes

| # | Pendiente | Responsable |
|---|---|---|
| 1 | Instalar en test `INSTALAR.sql` + `04` (con sinónimo) | Usuario |
| 2 | Subir `Gversion`, compilar, probar (`08`) | Usuario |
| 3 | HU-08.3 período cerrado y HU-08.4 auditoría: definir con negocio | Usuario / negocio |
| 4 | Decidir si la recaudación de Chile debe corregirse (§2) | Negocio |
