# FCDVT-32 · Cambiar fecha contable previo al envío (Falabella Colombia)

Gemelo de `../FCDVT-27/` (Chile). Permite corregir, en **Envío Contable (`Form159`)**, la fecha de los registros de Falabella Colombia (`FACO`) **antes de enviarlos a SAP**, en **todas las operaciones** y en dos estados:

- **POR ENVIAR**: el registro todavía no está en SAP. La fecha corregida se guarda en una tabla nueva y el exe la aplica al enviar.
- **CON ERROR EN SAP**: el registro ya está en `SAP_ENVIADOS_FACO`. Se actualiza ahí y después el botón **Enviar** lo reenvía (`PKG_FACO_F8_INT_SAP.PRC_UPDATE_F8` lo deja en `POR ENVIAR A SAP`).

Qué fecha cambia:

| Operación | Columnas de la grilla | Columnas de la base |
|---|---|---|
| 22 Recaudaciones (`RC.`) | "Fech Con." y "Fech Envío" | `N_IDPAREO` (`yyyymmdd`) y `D_FECHA_CONTABLE` |
| Las demás (`COMPENSA`) | "Fech Con." | `D_FECHA_CONTABLE` |

No toca `PKG_FACO_F8_INT_SAP`: se crea un package nuevo, versionado en este repositorio.

## Por qué una tabla nueva

En POR ENVIAR, `PKG_FACO_F8_INT_SAP.PRC_INS_SEL_DOC_CONTAB7` arma la grilla en `VTA_ENVIOCONTAB_FACO`. Esa tabla es temporal: `FNC_BORRA_BUSQUEDA` la vacía al terminar la búsqueda. Además, en la operación 22 la fecha se calcula como `SYSDATE` en cada búsqueda y `A_ID_GUID` es `sys_guid()`. La clave estable es `A_NUMERO_PAQUETE` (`REC-…` / `COM-…`). Por eso la corrección se guarda en `VTA_FACOCAMBIO_FECHA_CONTABLE` y `Form159` la aplica al enviar (`FNC_GET_FECHA_CONTABLE`).

La tabla es propia de FACO (no se reutiliza `VTA_CAMBIO_FECHA_CONTABLE` de Chile) para seguir el patrón de tablas por país y evitar que choquen números de paquete entre los dos países. El package se llama `PKG_F8_CAMBIA_FEC_CONT_FACO` porque `PKG_F8_CAMBIA_FECHA_CONTABLE_FACO` pasa de 30 caracteres (límite de Oracle 10.2).

## Qué hay en esta carpeta

| Archivo | Qué hace |
|---|---|
| `00_prechecks.sql` | Solo lectura: `SAP_ENVIADOS_FACO` y `VTA_ENVIOCONTAB_FACO`, columnas usadas, operaciones y estados, largo del paquete. |
| `01_tabla_faco_cambio_fecha_contable.sql` | Crea `VTA_FACOCAMBIO_FECHA_CONTABLE` (override de fecha por paquete). |
| `01b_alter_fecha_venta.sql` | 09-12-2026: agrega `D_FECHA_VENTA` y deja `D_FECHA_CONTABLE` aceptando NULL (Colombia corrige también la fecha de venta). Se puede repetir. |
| `02_pkg_f8_cambia_fec_cont_faco_spec.sql` | Spec de `PKG_F8_CAMBIA_FEC_CONT_FACO`. |
| `03_pkg_f8_cambia_fec_cont_faco_body.sql` | Body: `prc_cambia_fecha_contable` y `fnc_get_fecha_contable` (02-12); `prc_cambia_fechas` y `fnc_get_fecha_venta` (09-12, fecha de venta; `prc_cambia_fechas` rechaza con ORA-20003 que la contable y la venta guardadas queden iguales). |
| `04_grants_sinonimos.sql` | `GRANT EXECUTE` (como dueño) y **sinónimo privado** (como DBA) para el usuario del exe. Se ejecuta aparte; valores en los bloques `-- EDITAR`. |
| `05_pruebas.sql` | Solo lectura: package `VALID`, overrides, paquetes ya enviados con la fecha nueva y candidatos CON ERROR EN SAP. |
| `INSTALAR.sql` | Instala `01` → `01b` → `02` → `03` (el `04` va aparte). |
| `ACTUALIZAR_FECHA_VENTA.sql` | Para una base con la versión del 02-12 ya instalada (test): `01b` → `02` → `03`. |
| `99_rollback.sql` | Rollback por partes (quitar sinónimo y grant, dropear package, dropear tabla; parte 4, opcional: quitar solo la fecha de venta). |
| `version_20261202/` | Spec y body del package del 02-12-2026 (sin fecha de venta), solo para la parte 4 del rollback. |

## Cómo ejecutarlo

Conectado como el dueño de las tablas `VTA_*`:

1. `00_prechecks.sql` (solo lectura). En Q5 no debe aparecer nada.
2. `INSTALAR.sql`, o `01` → `01b` → `02` → `03` en orden (sin el `01b` el body queda INVALID: ORA-00904 `D_FECHA_VENTA`). Si la versión del 02-12 ya estaba instalada, `ACTUALIZAR_FECHA_VENTA.sql`.
3. `04_grants_sinonimos.sql` aparte: bloque A como dueño (grant) y bloque B como DBA (sinónimo), con el usuario de `[CONNECT]` en `v_usuario` (en test: `UINTRANETTS`). El exe llama al package sin prefijo de esquema: **sin el sinónimo falla con PLS-00201** aunque tenga el grant (revisión del 02-12-2026).
4. `05_pruebas.sql` (solo lectura), para confirmar `VALID` y revisar las pruebas.

Este script es independiente de `../FCDVT-27/`: se pueden instalar en cualquier orden. El exe nuevo necesita los dos paquetes instalados (en Chile usa `PKG_F8_CAMBIA_FECHA_CONTABLE`, en Colombia `PKG_F8_CAMBIA_FEC_CONT_FACO`).

## Contexto

Detalle del requerimiento, decisiones y qué probar: `docs/README_FCDVT-32.md`. Paso a producción: `docs/Cambios/README.md` §2.8.

## Fecha de venta (09-12-2026)

En Colombia, en **POR ENVIAR**, "Actualiza Fecha" permite corregir también **"Fech Ven."** (`D_FECHA_VENTA`). La corrección se guarda por paquete en la columna nueva `D_FECHA_VENTA` (NULL = no se corrige) con `prc_cambia_fechas(paquete, contable, venta)`, que recibe las fechas en `yyyymmdd` o NULL y conserva la que ya estaba guardada (`NVL`). Al enviar, `Form159` la lee con `fnc_get_fecha_venta` y la manda a `PRC_INS_SAP_ENVIADOS`. `prc_cambia_fecha_contable` y `fnc_get_fecha_contable` siguen igual (CON ERROR EN SAP).

- Si la versión del 02-12 ya está instalada (test): ejecutar **`ACTUALIZAR_FECHA_VENTA.sql`**. Los grants y el sinónimo del `04` no cambian.
- Instalación desde cero: `INSTALAR.sql` (ya incluye el `01b`).
- `05_pruebas.sql` Q3/Q4 muestran y comparan también la fecha de venta. Rollback de solo esta parte: `99_rollback.sql` parte 4.
