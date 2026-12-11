# FCDVT-32 — Plan de pruebas

Prerrequisitos en test: `docs/sql/FCDVT-32/INSTALAR.sql` + `04` (grant y sinónimo de `UINTRANETTS`); exe compilado con `Form159.frm` actual; usuario de Colombia con perfil 9 o -14 y otro sin esos perfiles. Antes de empezar, correr `11_SELECTS_VERIFICACION.sql` para elegir datos.

## 1. Casos por subtarea

| ID | Subtarea | Pasos | Resultado esperado |
|---|---|---|---|
| P-01 | HU-09.1 | Perfil 9, estado POR ENVIAR | Se ve "Actualiza Fecha" |
| P-02 | HU-09.1 | Perfil sin permiso, POR ENVIAR y CON ERROR | No se ve el botón |
| P-03 | HU-09.1 | Estado ENVIADO A SAP / CON EXITO EN SAP | No se ve el botón |
| P-04 | HU-09.2 | Op. 22, POR ENVIAR, marcar 2 filas, cambiar solo la Fecha Contable a un día del mes actual distinto de su "Fech Ven." (desde el 09-12 no se puede elegir el mes anterior) | Aviso "Se actualizaron 2"; col 4 con la fecha nueva y col 10 intacta; `05_pruebas` Q4 `OK = S` para `N_IDPAREO` |
| P-05 | HU-09.2 | Enviar las filas de P-04 | En `SAP_ENVIADOS_FACO`: `N_IDPAREO` con la fecha nueva y `D_FECHA_CONTABLE` sin tocar (`05_pruebas` Q4 `OK = S`) |
| P-06 | HU-09.2 | Op. 8 (DI) u otra compensación, POR ENVIAR | Solo cambia col 10; tras Enviar, `D_FECHA_CONTABLE` nueva y `N_IDPAREO` = 0 |
| P-07 | HU-09.2 | Marcar filas, no actualizar, Enviar | Se envían con la fecha original (sin override) |
| P-08 | HU-09.3 | Op. 22, CON ERROR EN SAP | Se pueden marcar filas y Enviar está habilitado |
| P-09 | HU-09.3 | P-08 + Actualiza Fecha | `SAP_ENVIADOS_FACO` con la fecha nueva (las dos columnas); re-búsqueda |
| P-10 | HU-09.3 | P-09 + Enviar | El registro pasa a `POR ENVIAR A SAP` con la fecha nueva |
| P-11 | HU-09.3 | Compensación CON ERROR EN SAP + Actualiza Fecha + Enviar | Igual que P-09/P-10, solo `D_FECHA_CONTABLE` |
| P-12 | Borde | Actualizar en CON ERROR una fila que otro usuario ya reenvió | ORA-20001 en `frmLogOraError`; no se cuenta |
| P-13 | Borde | Actualizar en POR ENVIAR, volver a Buscar, Enviar sin actualizar de nuevo | La grilla muestra la fecha original, pero se envía la corregida |
| P-14 | Borde | Sin sinónimo (o sin package) | Error de Oracle al actualizar; al enviar, aviso por fila y envío con la fecha de la grilla |
| P-15 | CA-4 | POR ENVIAR, abrir Actualiza Fecha | El calendario de la fecha contable solo permite días del mes en curso; el de la fecha de envío de la 22, hasta hoy |
| P-16 | CA-4 | Op. 22 POR ENVIAR, elegir como Fecha Contable la "Fech Ven." de una fila marcada | Aviso con el paquete; no se actualiza ninguna fila |
| P-17 | CA-4 | CON ERROR EN SAP (22 y compensación): elegir la fecha de venta o una del mes anterior | **Sin restricción**: el calendario no tiene límites (ayer por defecto) y actualiza y re-busca como siempre |
| P-18 | HU-09.2 | Op. 22 POR ENVIAR, cambiar solo la Fecha Envío (ayer u hoy) | Aviso; col 10 con la fecha nueva y col 4 intacta; al Enviar, `D_FECHA_CONTABLE` nueva y `N_IDPAREO` sin tocar |
| P-19 | HU-09.2 | Op. 22 POR ENVIAR, cambiar las dos fechas | Col 4 y col 10 con la fecha nueva; al Enviar, las dos columnas (`05_pruebas` Q4 `OK = S`) |
| P-20 | CA-4 | Abrir Actualiza Fecha sin marcar ninguna casilla | Aviso "Marque al menos una fecha" |

## 2. Regresión

| ID | País | Qué verificar |
|---|---|---|
| R-01 | Chile | Casos de FCDVT-27 (COMPENSA en POR ENVIAR y CON ERROR) y no `COMPENSA` en CON ERROR (camino restaurado) |
| R-02 | Perú (PER, FAOR, …) | La 22 en CON ERROR sigue bloqueada (no se marca, Enviar desactivado); el botón no aparece |
| R-03 | Tottus (SFCL) | Sin cambios: el botón no aparece |
| R-04 | Colombia | Envío normal sin tocar "Actualiza Fecha" en todas las operaciones |

## 3. Evidencia

Guardar capturas de la grilla antes y después, y la salida de `05_pruebas.sql` Q3/Q4/Q5. Si se hace en una sesión de pruebas, dejar la carpeta en `docs/sql/FCDVT-32/pruebas/` y una fila en el historial de `docs/README_FCDVT-32.md`.
