# FCDVT-37 · Vendedor/Cajero de Tottus Chile a SAP agrupado por día y local

Scripts de base de FCDVT-37 (HU-10): en Envío Contable (`Form159`), la operación **1-Vendedor/Cajero** de Tottus Chile (`SFCL`) pasa de un paquete por **fecha + local + cajero** (`COM-VC-<fecha>-<local>-<rut>`) a uno por **fecha de venta y local** (`COM-VC-<fecha>-<local>`), como Falabella Chile. SAP recibe un documento por grupo y el texto del asiento ya no lleva el cajero. Índice del requerimiento: `docs/README_FCDVT-37.md`.

Sin prefijo de esquema: se ejecutan conectado como el dueño de las tablas `VTA_*`. Compatibles con Oracle 10.2. **El exe no cambia.**

## Archivos y orden

| Paso | Archivo | Qué hace | Cuándo |
|---|---|---|---|
| 00 | `00_prechecks.sql` | Solo lectura. **Q1: veredicto sobre si el body de `PKG_F8_INT_SAP` del ambiente es igual al del clon.** Q1c: firma de `PRC_INS_SEL_DOC_CONTAB7`. Q2: paquetes VC de `SAP_ENVIADOS2` por formato (por cajero o por día y local) y estado. Q3: días y locales enviados a medias. Q4: filas y monto de POR ENVIAR hoy y con FCDVT-37. Q5: `VEN_FECHA` con hora. Q3 y Q4 llevan un bloque `-- EDITAR` con el rango de fechas | En cada ambiente, antes de instalar |
| 00b | `00b_respaldo_body.sql` | Solo lectura. Escribe con SQL*Plus el body vigente en `respaldo_PKG_F8_INT_SAP_body.sql`, que es el rollback real del ambiente | Antes de instalar |
| 01 | `01_pkg_f8_int_sap_body.sql` | Body completo de `PKG_F8_INT_SAP` (clon de desa) con el cambio en `PRC_INS_SEL_DOC_CONTAB7`, operación 1, POR ENVIAR | `INSTALAR.sql`, solo si Q1 = IGUAL |
| 01 (alternativa) | `01_parche_contab7_vc.diff` | Los mismos cambios como diff (3 hunks, 4 bloques entre `-- INI` / `-- FIN xintec-nruz 16-12-2026 FCDVT-37`, con la línea anterior comentada como `-- antes:`). Los números de línea son los de `user_source` (el editor de la base). Sirve para aplicarlos **a mano** sobre el body del ambiente cuando Q1 da DISTINTO (en producción, lo más probable) | En lugar del `01` |
| — | `INSTALAR.sql` | `@01`, `show errors` y verificación (`user_objects` VALID, `user_errors` vacío, 8 líneas con la marca) | |
| 10 | `10_pruebas.sql` | Solo lectura. P1: paquetes que debe mostrar POR ENVIAR. P2: cuadratura por día y local (movimientos = enviado por cajero + enviado agrupado + pendiente), con veredicto. P3: últimos envíos agrupados. P4: XML de cabecera y detalle que arma el package para un GUID (bloque `-- EDITAR`) | Después de buscar y enviar con el exe |
| 99 | `99_rollback.sql` | Parte 0: lista los días y locales que ya salieron agrupados (no hay que reenviarlos después del rollback). Parte 1: body anterior (`anterior/` si el ambiente era igual al clon, o el respaldo del `00b`) | Si hay que volver atrás |
| — | `prueba_datos/` (`FCDVT-37_Datos_Prueba.xlsx`, `generar_excel_fcdvt37.py`, `LEEME.md`) | Libro Excel con datos ficticios (41 movimientos, 12 paquetes en `SAP_ENVIADOS2`, 14 escenarios E01 a E14) y resultados esperados P1, P2, Q2, Q3, Q4, P3 y P4 en tablas con filtros. No se carga en la base. Regenerar con `py -3 generar_excel_fcdvt37.py` | Para probar/entender el cambio; no es un script de base |
| — | `anterior/PKG_F8_INT_SAP_body_desa_2026-10-26.sql` | Body del clon sin el cambio. Es la base del diff y sirve de rollback **solo** en un ambiente igual al clon. No se ejecuta al instalar | |

## Qué cambia en el package

Solo la rama `ID_OPERACION = 1` / `ESTADO = 'POR ENVIAR'` de `PRC_INS_SEL_DOC_CONTAB7` (la función que llama `Form159.cargarTabla` para `SFCL`). Toma como modelo `PKG_FR_F8_INT_SAP` (Falabella Chile):

1. **Número de paquete:** `'COM-VC-'||TO_CHAR(d.ven_fecha,'YYYYMMDD')||'-'||d.ven_local`, sin `||'-'||d.ven_rut`.
2. **Descripción**, que SAP recibe como `TextoPosicion` (`PRC_LOGDET_F8`): `COMPENSACION-VC-<fecha>-<local>`, sin el cajero (HU-10.2).
3. **Transición:** `AND NOT EXISTS (select 1 from sap_enviados2 s where s.a_numero_paquete = 'COM-VC-…-'||d.ven_rut)`. Un movimiento que ya salió en un paquete por cajero no entra en el grupo, y así no se manda dos veces a SAP. Un día enviado a medias sale con un paquete que trae solo lo pendiente (Q3). Si `ven_rut` es nulo, la expresión da el mismo texto que generaba el paquete viejo. Usa el índice `IDX_SAP_ENVIADOS2 (A_NUMERO_PAQUETE, A_ID_GUID)`.
4. **Agrupación:** `group by d.ven_local, d.ven_fecha having sum(d.ven_monto) <> 0`.

No cambian:

- el anti-join por número de paquete contra `SAP_ENVIADOS2`;
- sociedad `080`, moneda `CLP`, fecha contable (`FECHA_HASTA`) y BP (`OBTIENE_RUTBP(local, 1)`);
- los estados EN PROCESO, ENVIADO, CON ERROR y CON ÉXITO, que leen el paquete grabado;
- la spec;
- `PRC_INS_SEL_DOC_CONTAB6`, que no llama nadie;
- el envío (`PRC_INS_SAP_ENVIADOS`, `PRC_LOGCAB_F8` y `PRC_LOGDET_F8` leen `SAP_ENVIADOS2` por GUID: un paquete agrupado genera un documento con un solo ítem por la suma).

La consulta dinámica de VC con el `INSERT` mide unos 1.900 caracteres; `QRY` es `VARCHAR2(4000)`.

## Body de producción

El clon solo tiene el body de **desa** (test no trae bodies y producción no está en el clon). Antes de instalar el `01` en un ambiente:

- Q1 de `00_prechecks.sql` compara la cantidad de líneas (3551), el largo (157289 a 157293 caracteres) y 6 líneas de referencia de `PRC_INS_SEL_DOC_CONTAB7`.
- **IGUAL** → `INSTALAR.sql`.
- **DISTINTO** → no usar el `01`. Respaldar el body con `00b_respaldo_body.sql` (o con "Save source" en Toad/DBeaver), aplicarle a mano los 4 bloques del `.diff` en la rama `ID_OPERACION = 1` / `POR ENVIAR` de `PRC_INS_SEL_DOC_CONTAB7` (Q1b muestra dónde están en ese ambiente) y compilar.
- En los dos casos, **guardar el body vigente antes de instalar**: es el rollback real de ese ambiente.

## Riesgos y hallazgos (no los resuelve este cambio)

- **Movimientos que llegan después del envío.** Si el paquete del día y local ya se envió y después se carga o se modifica un VC de ese día y local, el movimiento no vuelve a salir en POR ENVIAR, porque el número de paquete ya existe. Hoy, un cajero nuevo generaba su propio paquete. Falabella Chile, y Carta Aviso y DI de Tottus, se comportan igual. P2 de `10_pruebas.sql` lo marca como `CAMBIOS DESPUES`.
- **Reenvío CON ERROR EN SAP de Tottus** (se dejó documentado por decisión del usuario, 16-12-2026). `Form159.cambiarEstado` cae en la rama general y llama a `PKG_FR_F8_INT_SAP.PRC_UPDATE_F8`, que actualiza `sap_enviados_fr` (Falabella Chile), no `SAP_ENVIADOS2`: el reenvío de Tottus no hace nada. Pasa igual en producción (`docs/Cambios/PROD/Form159.frm`). El procedimiento propio de Tottus, `PKG_F8_INT_SAP.PRC_UPDATE_F8`, borra el envío fallido para que el paquete vuelva a POR ENVIAR con el grupo completo. Los paquetes por cajero CON ERROR que ya existan quedan como están, y sus movimientos no entran en el grupo.
- **Rollback.** Con el body anterior, los días ya enviados agrupados vuelven a aparecer por cajero en POR ENVIAR. Por eso `99_rollback.sql` parte 0 los lista antes de volver atrás.

## Estado

| Fecha | Hito |
|---|---|
| 16-12-2026 | Scripts escritos. **Sin ejecutar** en ningún ambiente |
| 18-12-2026 | Agregada la carpeta `prueba_datos/` con el Excel de datos de prueba y resultados esperados (`FCDVT-37_Datos_Prueba.xlsx`, 14 escenarios, 41 movimientos, 12 paquetes en `SAP_ENVIADOS2`) y su generador `generar_excel_fcdvt37.py`. No cambian los scripts SQL ni los pasos de instalación |
