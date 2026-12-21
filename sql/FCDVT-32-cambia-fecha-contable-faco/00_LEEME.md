# FCDVT-32 · Cambiar fecha contable previo al envío (Falabella Colombia)

Gemelo de `../FCDVT-27-cambia-fecha-contable-chi/` (Chile). Permite corregir, en **Envío Contable (`Form159`)**, la fecha de los registros de Falabella Colombia (`FACO`) **antes de enviarlos a SAP**, en **todas las operaciones**, **solo en POR ENVIAR** (desde el 14-12-2026, D-11; antes también CON ERROR EN SAP):

- **POR ENVIAR**: el registro todavía no está en SAP. La fecha corregida se guarda en una tabla nueva y el exe la aplica al enviar.
- ~~**CON ERROR EN SAP**: el registro ya está en `SAP_ENVIADOS_FACO`. Se actualiza ahí y después el botón **Enviar** lo reenvía~~. **Revocado el 14-12-2026 (D-11)**: en CON ERROR EN SAP la pantalla funciona como en producción (en Colombia no aparece "Actualiza Fecha" y la 22 sigue bloqueada).

Qué fecha cambia:

| Operación | Modal "Actualiza Fecha" | Columnas de la grilla | Columnas de la base |
|---|---|---|---|
| 22 Recaudaciones (`RC.`), POR ENVIAR | **Fecha Contable** + **Fecha Envio** (independientes) | "Fech Con." y "Fech Envio." | `N_IDPAREO` (`yyyymmdd`) y `D_FECHA_CONTABLE` |
| Las demás (`COMPENSA`) | solo **Fecha Contable** | "Fech Con." | `D_FECHA_CONTABLE` |
| ~~Cualquiera, CON ERROR EN SAP~~ | no aplica desde el 14-12-2026 (D-11): como producción | - | - |

La **fecha de venta** ("Fech Ven.", col 9, `D_FECHA_VENTA`) **no se edita** en ningún caso. La fecha contable corregida no puede quedar igual a la fecha de venta de las filas seleccionadas (regla del Jira; la valida el exe antes de grabar).

No toca `PKG_FACO_F8_INT_SAP`: se crea un package nuevo, versionado en este repositorio.

## Por qué una tabla nueva

En POR ENVIAR, `PKG_FACO_F8_INT_SAP.PRC_INS_SEL_DOC_CONTAB7` arma la grilla en `VTA_ENVIOCONTAB_FACO`. Esa tabla es temporal: `FNC_BORRA_BUSQUEDA` la vacía al terminar la búsqueda. Además, en la operación 22 la fecha se calcula como `SYSDATE` en cada búsqueda y `A_ID_GUID` es `sys_guid()`. La clave estable es `A_NUMERO_PAQUETE` (`REC-…` / `COM-…`). Por eso la corrección se guarda en `VTA_FACOCAMBIO_FECHA_CONTABLE` y `Form159` la aplica al enviar (`FNC_GET_FECHA_CONTABLE` para `D_FECHA_CONTABLE` y `FNC_GET_FECHA_IDPAREO` para `N_IDPAREO`).

La tabla es propia de FACO (no se reutiliza `VTA_CAMBIO_FECHA_CONTABLE` de Chile) para seguir el patrón de tablas por país y evitar que choquen números de paquete entre los dos países. El package se llama `PKG_F8_CAMBIA_FEC_CONT_FACO` porque `PKG_F8_CAMBIA_FECHA_CONTABLE_FACO` pasa de 30 caracteres (límite de Oracle 10.2).

## Qué hay en esta carpeta

| Archivo | Qué hace |
|---|---|
| `00_prechecks.sql` | Solo lectura: `SAP_ENVIADOS_FACO` y `VTA_ENVIOCONTAB_FACO`, columnas usadas, operaciones y estados, largo del paquete. |
| `01_tabla_faco_cambio_fecha_contable.sql` | Crea `VTA_FACOCAMBIO_FECHA_CONTABLE`: override por paquete con `D_FECHA_CONTABLE` (col 10) y `D_FECHA_IDPAREO` (col 4 de la 22), las dos con NULL permitido. |
| `01b_alter_fecha_idpareo.sql` | 11-12-2026: para una base con la versión del 09-12 (columna `D_FECHA_VENTA`). Agrega `D_FECHA_IDPAREO` y, en los paquetes `REC-` (22) ya corregidos, le copia `D_FECHA_CONTABLE` (en las versiones anteriores esa corrección cambiaba las dos fechas; 14-12-2026); borra las correcciones de solo fecha de venta y quita `D_FECHA_VENTA`. Repetible. |
| `02_pkg_f8_cambia_fec_cont_faco_spec.sql` | Spec de `PKG_F8_CAMBIA_FEC_CONT_FACO`. |
| `03_pkg_f8_cambia_fec_cont_faco_body.sql` | Body: `prc_cambia_fecha_contable` y `fnc_get_fecha_contable` (02-12, CON ERROR EN SAP); `prc_cambia_fechas` y `fnc_get_fecha_idpareo` (11-12, POR ENVIAR: fecha contable y/o N_IDPAREO; ORA-20002 si las dos vienen NULL). |
| `04_grants_sinonimos.sql` | `GRANT EXECUTE` (como dueño) y **sinónimo privado** (como DBA) para el usuario del exe. Se ejecuta aparte; valores en los bloques `-- EDITAR`. |
| `05_pruebas.sql` | Solo lectura: package `VALID`, overrides (las dos columnas), paquetes ya enviados con la fecha nueva y candidatos CON ERROR EN SAP. |
| `INSTALAR.sql` | Instala `01` → `02` → `03` (el `04` va aparte). |
| `ACTUALIZAR_20261211.sql` | Para una base con la versión del 09-12-2026 ya instalada (test): `01b` → `02` → `03`. |
| `99_rollback.sql` | Rollback por partes (quitar sinónimo y grant, dropear package, dropear tabla; parte 4 remite a `ACTUALIZAR_20261211.sql`). |

## Cómo ejecutarlo

Conectado como el dueño de las tablas `VTA_*`:

1. `00_prechecks.sql` (solo lectura). En Q5 no debe aparecer nada.
2. `INSTALAR.sql`, o `01` → `02` → `03` en orden. Si la versión del 09-12-2026 ya estaba instalada, `ACTUALIZAR_20261211.sql`.
3. `04_grants_sinonimos.sql` aparte: bloque A como dueño (grant) y bloque B como DBA (sinónimo), con el usuario de `[CONNECT]` en `v_usuario` (en test: `UINTRANETTS`). El exe llama al package sin prefijo de esquema: **sin el sinónimo falla con PLS-00201** aunque tenga el grant (revisión del 02-12-2026).
4. `05_pruebas.sql` (solo lectura), para confirmar `VALID` y revisar las pruebas.

Este script es independiente de `../FCDVT-27-cambia-fecha-contable-chi/`: se pueden instalar en cualquier orden. El exe nuevo necesita los dos paquetes instalados (en Chile usa `PKG_F8_CAMBIA_FECHA_CONTABLE`, en Colombia `PKG_F8_CAMBIA_FEC_CONT_FACO`).

## Contexto

Detalle del requerimiento, decisiones y qué probar: `docs/README_FCDVT-32.md`. Paso a producción: `docs/Cambios/README.md` §2.8.

## Fecha de envío (11-12-2026)

En Colombia, en **POR ENVIAR** y en la operación **22 (Recaudaciones)**, "Actualiza Fecha" muestra dos calendarios independientes:

- **Fecha Contable** → col 4 "Fech Con." (`N_IDPAREO`, `yyyymmdd`). Solo dentro del mes actual.
- **Fecha Envio** → col 10 "Fech Envio." (`D_FECHA_CONTABLE`). Hasta hoy, sin límite de mes.

Se puede cambiar una sola de las dos. En las demás operaciones hay un solo calendario (Fecha Contable → col 10) y en CON ERROR EN SAP la pantalla funciona como en producción (14-12-2026, D-11).

- La corrección se guarda por paquete con `prc_cambia_fechas(paquete, contable, idpareo)`, que recibe las fechas en `yyyymmdd` o NULL y conserva la que ya estaba guardada (`NVL`). Al enviar, `Form159` lee `fnc_get_fecha_contable` (col 10) y, en `RC.`, `fnc_get_fecha_idpareo` (col 4).
- La fecha de venta ya no se corrige. `01b_alter_fecha_idpareo.sql` borra las correcciones de solo venta guardadas en test con el diseño del 09-12-2026 (la tabla no las puede aplicar) y quita la columna `D_FECHA_VENTA`.
- `05_pruebas.sql` Q3/Q4 muestran y comparan las dos columnas.

## Desde el 14-12-2026

El exe usa este package **solo en POR ENVIAR**. En CON ERROR EN SAP la pantalla vuelve a funcionar como en producción, así que la rama `CON ERROR EN SAP` de `prc_cambia_fecha_contable` ya no se llama. Se deja instalada (no molesta) para no reinstalar en test. En Colombia tampoco se llama la rama `POR ENVIAR` de `prc_cambia_fecha_contable`: la reemplazó `prc_cambia_fechas` (11-12-2026).
