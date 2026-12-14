# FCDVT-27 · Cambiar fecha contable previo al envío (Falabella Chile)

Permite corregir la fecha contable de las compensaciones (`COMPENSA`) de Falabella Chile **antes de enviarlas a SAP**, en dos estados:

- **POR ENVIAR** (nuevo): el registro aún no está en SAP, así que se guarda la fecha corregida en una tabla nueva y el exe la aplica al enviar.
- **CON ERROR EN SAP** (ya existía): el registro ya está en `SAP_ENVIADOS_FR`; se actualiza su `D_FECHA_CONTABLE` directamente.

El requerimiento **no toca `PKG_FR_F8_INT_SAP`**: en su lugar se crea un package nuevo, versionado en este repo.

## Por qué no se reutiliza `PKG_FR_F8_INT_SAP.PRC_UPDATE_F8_FECHA_CONTABLE`

Ese procedimiento (del equipo SAP, no versionado aquí) actualiza `sap_enviados_fr` y **solo sirve para "CON ERROR EN SAP"**. Para "POR ENVIAR" no sirve, porque:

- La fecha contable de "POR ENVIAR" se calcula como `sysdate` en cada búsqueda (`PRC_INS_SEL_DOC_CONTAB7`); no hay fuente persistente que actualizar.
- El `a_id_guid` de "POR ENVIAR" es `sys_guid()` (cambia en cada búsqueda); la clave estable es `a_numero_paquete`.
- La tabla `vta_envioContab_fr` es temporal (se borra al terminar la búsqueda con `borrarBusqueda`), así que no sirve para persistir el cambio.

Por eso se guarda el override en `VTA_CAMBIO_FECHA_CONTABLE` (clave `a_numero_paquete`) y `Form159` lo aplica al enviar (`FNC_GET_FECHA_CONTABLE`).

## Qué hay en esta carpeta

| Archivo | Qué hace |
|---|---|
| `00_prechecks.sql` | Solo lectura: verifica `SAP_ENVIADOS_FR`/`VTA_ENVIOCONTAB_FR`, sus columnas y la operación `COMPENSA` antes de instalar. |
| `01_tabla_cambio_fecha_contable.sql` | Crea `VTA_CAMBIO_FECHA_CONTABLE` (override de fecha por paquete). |
| `02_pkg_f8_cambia_fecha_contable_spec.sql` | Spec del package `PKG_F8_CAMBIA_FECHA_CONTABLE`. |
| `03_pkg_f8_cambia_fecha_contable_body.sql` | Body: `prc_cambia_fecha_contable` y `fnc_get_fecha_contable`. |
| `04_grants_sinonimos.sql` | `GRANT EXECUTE` (como dueño) y **sinónimo privado** (como DBA) para el usuario del exe. Se ejecuta aparte; valores en los bloques `-- EDITAR`. |
| `05_pruebas.sql` | Solo lectura: verifica que el package compile y muestra los overrides y candidatos. |
| `INSTALAR.sql` | Instala `01` → `02` → `03` (el `04` va aparte). |
| `99_rollback.sql` | Rollback por partes (quitar sinónimo y grant, dropear package, dropear tabla). |

## Cómo ejecutarlo

Conectado como el dueño de las tablas `VTA_*` (test/desarrollo/producción):

1. `00_prechecks.sql` (solo lectura).
2. `INSTALAR.sql` (o `01` → `02` → `03` en orden).
3. `04_grants_sinonimos.sql` aparte: bloque A como dueño (grant) y bloque B como DBA (sinónimo), con el usuario de `[CONNECT]` en `v_usuario` (en test: `UINTRANETTS`). El exe llama al package sin prefijo de esquema: **sin el sinónimo falla con PLS-00201** aunque tenga el grant (revisión del 02-12-2026).
4. `05_pruebas.sql` (solo lectura) para confirmar `VALID` y revisar overrides.

## Qué revisar

- **Q1/Q2**: `SAP_ENVIADOS_FR` con sus columnas (`A_ID_GUID`, `A_NUMERO_PAQUETE`, `A_OPERACION`, `A_ESTADO`, `D_FECHA_CONTABLE`).
- **Q4**: que existan compensaciones `COMPENSA` en `SAP_ENVIADOS_FR`.
- **05_pruebas Q1/Q2**: `PKG_F8_CAMBIA_FECHA_CONTABLE` `VALID` y sin errores de compilación.

## Contexto

Detalle del requerimiento, decisiones y qué probar: `docs/README_FCDVT-27.md`. Replicación a producción: `docs/Cambios/README.md` §2.8.

## Desde el 14-12-2026

El exe usa este package **solo en POR ENVIAR**. En CON ERROR EN SAP la pantalla vuelve a funcionar como en producción, así que la rama `CON ERROR EN SAP` de `prc_cambia_fecha_contable` ya no se llama. Se deja instalada (no molesta) para no reinstalar en test.
