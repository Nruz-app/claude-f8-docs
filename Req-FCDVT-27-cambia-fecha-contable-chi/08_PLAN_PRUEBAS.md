# FCDVT-27 — Plan de pruebas

Prerrequisitos en test: `docs/sql/FCDVT-27-cambia-fecha-contable-chi/INSTALAR.sql` + `04` (grant y sinónimo); exe compilado; usuario de Chile con perfil 9 o -14 y otro sin esos perfiles.

| ID | Subtarea | Pasos | Esperado |
|---|---|---|---|
| P-01 | HU-08.2 | Perfil 9, POR ENVIAR y CON ERROR | Botón visible |
| P-02 | HU-08.2 | Perfil sin permiso | Botón oculto |
| P-03 | HU-08.1 | Op. 8 (DI), POR ENVIAR, marcar filas, fecha nueva | "Se actualizaron N"; col 10 con la fecha; `05_pruebas` Q4 con los paquetes |
| P-04 | HU-08.1 | Enviar P-03 | `SAP_ENVIADOS_FR.d_fecha_contable` = fecha nueva |
| P-05 | HU-08.1 | Paquete con varias filas | Todas las filas enviadas toman la fecha |
| P-06 | — | Actualizar, volver a Buscar, Enviar | Grilla con `sysdate`, pero se envía la fecha corregida |
| P-07 | — | `COMPENSA` CON ERROR EN SAP + Actualiza Fecha + Enviar | Fecha nueva y reenvío |
| P-08 | Revisión | Op. 9830 (REC.) CON ERROR EN SAP + Actualiza Fecha | Llama a `PRC_UPDATE_F8_FECHA_CONTABLE` (`N_IDPAREO`), como en producción |
| P-09 | Borde | Op. 22 POR ENVIAR + Actualiza Fecha | No hace nada (límite conocido) |
| P-10 | CA-5 | POR ENVIAR, abrir Actualiza Fecha | El calendario solo permite días del mes en curso; propone ayer (o el día 1 si hoy es día 1) |
| P-11 | CA-5 | Marcar una compensación POR ENVIAR y elegir su "Fech Ven." | Aviso "no puede ser igual a la fecha de venta" con el paquete; no se actualiza ninguna fila |
| P-12 | CA-5 | Igual que P-11 pero con una fecha distinta de todas las "Fech Ven." marcadas | Se actualiza como en P-03 |
| P-13 | CA-5 | CON ERROR EN SAP (COMPENSA y no COMPENSA): elegir la fecha de venta o una del mes anterior | **Sin restricción**: el calendario no tiene límites (ayer por defecto) y actualiza como siempre |
| R-01 | Regresión | Colombia (FCDVT-32), Tottus, Perú | Ver `Req-FCDVT-32-cambia-fecha-contable-faco/08_PLAN_PRUEBAS.md` |
