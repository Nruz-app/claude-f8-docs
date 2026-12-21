# Revisión: columna faltante en la carga y la exportación de cierres Z · Falabella Chile

- **Tickets:** FCDVT-1 (carga masiva Z: `Form174`, rama CHI, botón Z ▸ `INGZMA`) y FCDVT-285
  (exportación Z: `Form176`, botón Z ▸ `EXPZ`)
- **Fecha:** 10-12-2026 · xintec-nruz
- **Estado:** análisis offline hecho; el 10-12-2026 se confirmó que el encabezado coincide con la homologación del negocio y se corrigió la plantilla de Exportar Excel de `Form174` (H5, §6.0). **Pendiente de validar con la base** que lo instalado sea igual al script
- **Para quién:** una IA o una persona **con acceso de lectura a la base**. Este documento se lee solo:
  trae el contexto, lo que ya se sabe, las preguntas, las consultas y el formato de la respuesta.

## 1. El problema

El usuario de negocio dice que **le falta una columna** al CSV de carga masiva de cierres Z de
Falabella Chile y, por lo tanto, también al CSV de exportación (que se hace para poder recargarlo).
No dice cuál. Hay que identificarla, confirmarla con la base y decir qué habría que cambiar.

## 2. Lo que ya se sabe (sin base)

1. **Carga y exportación tienen exactamente las mismas 101 columnas.** Las dos salen de
   `PKG_F8_CARGA_MASIVA_Z.c_encabezado` (`docs/sql/FCDVT-1-carga-masiva-z-chi/03_pkg_carga_masiva_z_spec.sql:30`):
   9 de identificación (`FECHA;LOCAL;TERMINAL;HORA;SECUENCIA;NUM_BOLETA;VENDEDOR;CONT_REPOSICION;TIPO_CARGA`)
   y 92 montos. La exportación (`PKG_F8_EXPORTA_MASIVA_Z.fn_encabezado`) devuelve esa misma constante.
   Comparado contra un CSV exportado de verdad (`docs/sql/FCDVT-1-carga-masiva-z-chi/prueba_2026_12_01/carga_Z_compensa_30112026_30112026.csv`):
   0 diferencias. **Si falta una columna, falta en los dos.**
2. **Las 92 columnas de monto son los conceptos editables de la pantalla Z** (`VTA_PAINT_Z`,
   `vta_localiz = 'CHI'`, `pop_up = 0`), en el orden de `vta_order_z`. No se piden:
   - los 9 totales (`pop_up = 3`: `VTA_TOTALVTA`, `REC_MEFECTIVO`, `REC_MTARJ`, `REC_MTOTATRF`,
     `REC_MRECAUDACIONES`, `REC_MTELEFONIA`, `REC_MRECARGATEL`, `REC_MRECARGATV`, `REC_MREVRECAUDACION`),
     porque los calcula la carga o el trigger `TRG_VTA_ZZZ_I`;
   - los títulos (`pop_up = 1`) y `REC_MDIFERENCIAZ` "VALIDACION ZZZ" (`pop_up = 1`, solo lectura en `Form19`).
3. **Mapeo completo** columna por columna (CSV ↔ nombre del concepto ↔ tabla ↔ grupo de cuadratura
   ↔ nombre en la plantilla del negocio): `MAPEO_COLUMNAS_CARGA_EXPORTA_Z_CHI.xlsx` (esta carpeta).
   Para armarlo se usó `VTA_PAINT_Z` de **test**, ya homologada (`docs/sql/FCDVT-1-carga-masiva-z-chi/pruebas_cargar/paint_z_chi.csv`).
4. **La plantilla del negocio** (DF `docs/Req-FCDVT-1-carga-masiva-z-chi/DF-SCC-vf_24.03.2025 … (3) (1).xlsx`,
   hoja `F8-LV-CMP-TES`, fila 42 = ingreso y fila 59 = update de "Falabella Chile") trae dos conceptos
   que **no tienen columna** en el CSV:
   - **`ECOMPAY`** (después de `REVERSA ACTIVATION`);
   - **`REV PAGO KIOSCO`** (después de `PAGO KIOSCO`).
   El resto de lo que trae el DF sin columna son totales, títulos o un bloque RECAUDACION/REVERSAS que el DF repite dos veces.
5. **Esos dos conceptos se quitaron a propósito en FCDVT-1.** En test, `VTA_PAINT_Z` CHI tenía:
   - orden 35 `REV PAGO KIOSCO` → `rec_mtotmiscelaneo`;
   - orden 54 `ECOMPAY` → `REC_MTOTMISCELANEO`;
   - y desplazados con duplicado de `vta_cmp_asoc`: orden 37 `PAGO.CHEQUE FALABELLA.` y orden 56 `REVERSA ABONO TDE`.

   El duplicado daba `ORA-00957` al crear `VTA_CARGA_Z_DET`. `docs/sql/FCDVT-1-carga-masiva-z-chi/00_homologa_paint_z.sql`
   dejó los órdenes 35 y 54 como en **producción** y borró el 37 y el 56. Pero de producción **solo se
   tuvo un export de 2 filas** (`docs/Req-FCDVT-1-carga-masiva-z-chi/vta_paint_z-2026-11-23.sql`, órdenes 35 y 54).
   **No se sabe si producción tiene `REV PAGO KIOSCO` o `ECOMPAY` en otro orden.**
6. **Hallazgo nuevo del clon** (`docs/ddl/test_2026-10-26/columnas.tsv`): `VTA_ZZZ` tiene, además de
   `REC_MTOTMISCELANEO`, dos columnas **`REC_PAGOKIOSCO`** y **`REC_REVPAGOKIOSCO`** (`NUMBER(15,2)`,
   default 0), tanto en desa como en test. No las usa ningún fuente del exe (`FTEPROD`), ningún trigger
   ni ningún package del clon. Hoy `PAGO KIOSCO` de la pantalla se graba en **`REC_MTOTPAGOBANCO`**.
   `REC_ECOM` ya está en el CSV (columna 85, "REC. TERCERO ECOMPAY").
7. `Form19` (ingreso manual de Z) arma la pantalla leyendo `VTA_PAINT_Z` y graba cada concepto en su
   `vta_cmp_asoc` (`FTEPROD/Form19.frm:1630-1700`). **Lo que no está en `VTA_PAINT_Z` tampoco se puede
   ingresar a mano**, así que la carga masiva y la pantalla son coherentes entre sí.

## 3. Hipótesis

| # | Hipótesis | Cómo se confirma |
|---|---|---|
| H1 | La columna que falta es **REV PAGO KIOSCO** (y/o **ECOMPAY**). En producción existe en `VTA_PAINT_Z` CHI, y la homologación de test se la llevó | R1/R2 en producción: aparece una fila con esa glosa |
| H2 | Producción las graba en **`REC_REVPAGOKIOSCO`** (y `PAGO KIOSCO` en `REC_PAGOKIOSCO`), columnas nuevas que el clon tiene pero el exe no usa | R1/R2 (`vta_cmp_asoc`) + R5 (montos ≠ 0) + R6 (quién las llena) |
| H3 | No falta nada en `VTA_PAINT_Z`: el negocio compara contra la plantilla del DF (más antigua), que trae ECOMPAY/REV PAGO KIOSCO que la pantalla Z de producción ya no tiene | R1 en producción **igual** a test (92 editables) y R5 sin montos |
| H4 | La columna que falta es otra (no se cruzó por la glosa) | R7a con filas ≠ 0, o diferencia entre R1 de producción y `paint_z_chi.csv` |
| H5 | No falta ninguna columna: la plantilla de **Exportar Excel** de `Form174` confunde, porque en Chile se arma con la lógica de FACO (comentarios corridos 2 columnas, instrucciones y ejemplo con `TIPO`/`NRO_Y`) | Comparar el encabezado con la homologación del negocio y revisar `Command2_Click` (hecho el 10-12-2026, §6) |

## 4. Preguntas para la base

| P | Pregunta | Consulta |
|---|---|---|
| P1 | ¿`VTA_PAINT_Z` CHI de **producción** es igual a la de test (110 filas, 92 con `pop_up = 0`)? ¿Qué filas cambian? | R1, R1b |
| P2 | ¿Existe en algún ambiente o país un concepto `PAGO KIOSCO` / `REV PAGO KIOSCO` / `ECOMPAY`? ¿Con qué `vta_cmp_asoc`? ¿Hay `vta_cmp_asoc` duplicados? | R2, R3 |
| P3 | ¿Existen `REC_PAGOKIOSCO`, `REC_REVPAGOKIOSCO` y `REC_MTOTMISCELANEO` en `VTA_ZZZ` de producción? ¿Desde cuándo? | R4, R9 |
| P4 | ¿Las Z de Chile traen montos ≠ 0 en esas columnas? (Si sí, un proceso de la interfaz las llena y la carga masiva no las puede informar) | R5, R5b |
| P5 | ¿Qué código PL/SQL (trigger, package, vista) lee o escribe esas columnas? ¿Entran en algún total (`rec_mrecaudaciones`, etc.)? | R6 |
| P6 | ¿El encabezado instalado coincide con los `pop_up = 0` de `VTA_PAINT_Z` y con el de la exportación? ¿Qué columnas tiene `VTA_CARGA_Z_DET`? | R7a, R7b, R10 |
| P7 | Si se agrega el concepto, ¿en qué grupo de cuadratura (`vta_validadorzzz` 1..7) y con qué signo entra? | R8 |

Consultas: **`consultas_columna_faltante_Z_CHI.sql`** (esta carpeta). Son solo `SELECT`, sin prefijo de esquema y compatibles con Oracle 10.2.

## 5. Reglas para quien revise

- **Solo lectura.** No ejecutar `INSERT`/`UPDATE`/`DELETE`/DDL en ningún ambiente. Si hay que cambiar
  algo, se propone como script en `docs/sql/FCDVT-1-carga-masiva-z-chi/` (o en una carpeta nueva por ticket) y lo ejecuta el
  usuario. Convenciones en `docs/sql/CLAUDE.md`.
- En este proyecto, la herramienta de consulta es `docs/ddl/Q.java` (acepta solo `SELECT`/`WITH`, read-only,
  termina con rollback):
  `java -cp <ojdbc.jar> docs/ddl/Q.java "select ..."`, con `ORA_URL`, `ORA_USER` y `ORA_PASS` en variables de
  entorno. Test requiere la VPN. **No escribir credenciales en archivos ni en este documento.**
- Tablas de Chile **sin prefijo** (`VTA_ZZZ`, `VTA_LIBVTA`). `VTA_PAINT_Z` se filtra con `vta_localiz = 'CHI'`.
- **No tocar producción.** Si no hay acceso a producción, pedirle al usuario el resultado de R1 y R4 de producción.
- No "arreglar" `Form19.frm` ni los packages de FACO/SFCL (`PKG_F8_*_YZ*`).

## 6. Resultado (completar)

### 6.0 Revisión offline del 10-12-2026 (sin base)

- **Estructura: no falta ninguna columna.** El encabezado de `c_encabezado` (101 columnas) se comparó
  con un script contra `docs/Req-FCDVT-285-exporta-z-chi/Homologacion_Pantalla_Z_vs_Excel_Carga_CHI.xlsx`
  (pantalla Z vs Excel, hecha por el negocio): las 9 columnas de identificación y los 92 conceptos
  están, en la misma posición; 0 faltantes, 0 sobrantes, 0 duplicados. Las dos diferencias de orden
  con la pantalla (AVANCE CMR / PAGO.CHEQUE FALABELLA y ABONO TDE / REVERSA ABONO TDE) son solo de
  orden y la homologación ya las marca "Sí calza".
- **H5 confirmada en el exe.** La plantilla de **Exportar Excel** de `Form174` en Chile se armaba
  con la lógica de FACO:
  - comentarios de encabezado de FACO, corridos 2 columnas (`HORA` decía "N° de cierre de Y",
    `VTA_MONTOBOL` decía "TIPO", `VTA_MONTOFAC` decía "BOLETAS"…) y vacíos de la 57 a la 101;
  - `HORA` (D) con validación de entero (Excel rechazaba "18:05") y el formato de texto en E (`SECUENCIA`);
  - hoja Instrucciones y ejemplo con `NRO_Y` y `TIPO`, que en Chile no existen. Al compararla con la
    hoja Carga, parecía que "faltaban" columnas.

  Corregido el 10-12-2026 en `FTEPROD/Form174.frm` (solo la rama CHI; respaldo
  `Form174.frm.bak_FCDVT-285`; `docs/Cambios/README.md` §2.4).
- **TRANSBANK aparece tres veces en la pantalla, y las tres tienen columna** (revisado contra
  `docs/sql/FCDVT-1-carga-masiva-z-chi/prueba_2026_12_01/carga_masiva_Z_CHI_30-11-2026.csv` y
  `carga_Z_compensa_30112026_30112026.csv`, los dos con el mismo encabezado de 101 columnas). El CSV usa
  el nombre técnico (`vta_cmp_asoc`), no la glosa; por eso, al buscar "TRANSBANK", solo aparece la primera:

  | Pantalla | Columna del CSV | N.º en el CSV (Excel) |
  |---|---|---|
  | FORMAS DE PAGO > TRANSBANK | `REC_MTRANSBANK` | 18 (R) |
  | ACT. GIFT CARD > TRANSBANK | `REC_MATRFCRE` | 50 (AX) |
  | REVERSA ACTIVACION > TRANSBANK | `REC_MREVATRFCHK` | 55 (BC) |
- **La pantalla Z de TEST muestra ECOMPAY** (captura del usuario del 10-12-2026, `Form19`, Chile),
  entre "REVERSA ACTIVACION > TRANSBANK" y "ABONO TDE". Ese concepto no está ni en la homologación
  ni en el CSV: `00_homologa_paint_z.sql` lo había sacado de test (orden 54, `REC_MTOTMISCELANEO`)
  porque en el export de producción el orden 54 es REVERSA ABONO TDE. O la homologación no quedó
  aplicada en test, o se volvió a agregar el concepto. Hay que correr **R1/R1b y R7a en test** (fila
  ECOMPAY: orden, `vta_cmp_asoc`, `pop_up`, `validadorzzz`; duplicados) y **R1 en producción** para decidir:
  - (a) si producción **no** tiene ECOMPAY: volver a aplicar `00_homologa_paint_z.sql` en test (la carga queda bien);
  - (b) si producción **sí** lo tiene: es la columna que falta (H1) y se agrega según el §7.
- **Sigue pendiente** confirmar en la base que lo **instalado** es igual al script (R7a/R7b) y, si
  el negocio insiste con un concepto concreto (p. ej. REV PAGO KIOSCO o ECOMPAY), seguir con H1/H2.

> Pegar el resultado de cada consulta (o un resumen si es largo) y marcar la hipótesis confirmada.

| Consulta | Ambiente | Resultado |
|---|---|---|
| R1 / R1b | test | |
| R1 / R1b | producción | |
| R2 / R3 | | |
| R4 / R9 | | |
| R5 / R5b | | |
| R6 | | |
| R7a / R7b / R10 | test | |
| R8 | | |

**Conclusión:** H_ confirmada. Columna(s) faltante(s): `________` → `vta_cmp_asoc` `________`, grupo
de cuadratura `__`, signo `_`, orden `__`.

## 7. Qué habría que cambiar si se confirma (para dimensionar, no ejecutar)

1. **`VTA_PAINT_Z` CHI** en test/desa: agregar o recuperar la fila igual que producción (script nuevo
   en `docs/sql/FCDVT-1-carga-masiva-z-chi/`, con su rollback; **producción no se toca**). Revisar que no quede un
   `vta_cmp_asoc` duplicado (R3) y, en ese caso, ajustar `00_homologa_paint_z.sql`.
2. **`PKG_F8_CARGA_MASIVA_Z.c_encabezado`** (spec `03`): insertar la columna en la posición de su
   `vta_order_z`. La exportación la toma sola (`PKG_F8_EXPORTA_MASIVA_Z` arma el SELECT desde el
   encabezado), solo hay que recompilarla.
3. **`VTA_CARGA_Z_DET`** (`02_tablas_carga_z.sql`): una columna nueva por concepto (`ALTER TABLE … ADD`).
4. **Cuadratura** (`04_pkg_carga_masiva_z_body.sql`, las 7 fórmulas) y **grabado**
   (`04c_pkg_f8_graba_masiva_z_body.sql`, INSERT/UPDATE en `VTA_ZZZ`), si el concepto entra en un grupo
   o va a una columna nueva.
5. **Documentación y pruebas**: `FORMATO_CARGA_Z_CHI.md`, `plantilla_carga_Z_CHI.csv`, los CSV de
   `pruebas_cargar/` y `prueba_2026_12_01/` (pasan de 101 a 102 columnas), `05_pruebas.sql` de FCDVT-285
   (espera 101 columnas), el Excel de mapeo de esta carpeta y `README_FCDVT-285.md`/`README_FCDVT-1.md`.
6. **Exe**: `Form174` (`EncabezadoBase`, `FTEPROD/Form174.frm:843-860`, rama CHI en `EncabezadoCsvY`)
   y `Form176` (`FTEPROD/Form176.frm:586-605`) leen el encabezado desde la base con `fn_encabezado`,
   así que **no deberían cambiar**. Revisar igual que no validen 101 campos fijos en otro lugar.

## 8. Archivos de referencia

| Archivo | Qué es |
|---|---|
| `MAPEO_COLUMNAS_CARGA_EXPORTA_Z_CHI.xlsx` | Mapeo de las 101 columnas, faltantes y encabezados lado a lado |
| `consultas_columna_faltante_Z_CHI.sql` | Consultas R1–R10 de solo lectura |
| `genera_mapeo_z_chi.py` | Regenera el Excel: `python -I docs/Req-FCDVT-285-exporta-z-chi/genera_mapeo_z_chi.py docs docs/Req-FCDVT-285-exporta-z-chi/MAPEO_COLUMNAS_CARGA_EXPORTA_Z_CHI.xlsx` (openpyxl). Si `VTA_PAINT_Z` de producción difiere, actualizar antes `paint_z_chi.csv` con R1 |
| `docs/sql/FCDVT-1-carga-masiva-z-chi/FORMATO_CARGA_Z_CHI.md` | Formato oficial del CSV de carga |
| `docs/sql/FCDVT-1-carga-masiva-z-chi/03_pkg_carga_masiva_z_spec.sql` | `c_encabezado` (101 columnas) |
| `docs/sql/FCDVT-1-carga-masiva-z-chi/00_homologa_paint_z.sql` | Homologación que quitó REV PAGO KIOSCO y ECOMPAY de test |
| `docs/Req-FCDVT-1-carga-masiva-z-chi/vta_paint_z-2026-11-23.sql` | Export de producción (solo 2 filas) |
| `docs/sql/FCDVT-1-carga-masiva-z-chi/pruebas_cargar/paint_z_chi.csv` | `VTA_PAINT_Z` CHI de test, ya homologada |
| `docs/sql/FCDVT-285-exporta-z-chi/03_pkg_f8_exporta_masiva_z_body.sql` | Exportación: arma las columnas desde el encabezado |
| `docs/Req-FCDVT-1-carga-masiva-z-chi/DF-SCC-vf_24.03.2025 Ingreso Cierre de caja F8 (3) (1).xlsx` | Plantilla del negocio |
| `docs/Req-FCDVT-1-carga-masiva-z-chi/11_SELECTS_VERIFICACION.sql` | Consultas originales de FCDVT-1 (Q1, Q10) |
| `docs/ddl/test_2026-10-26/columnas.tsv` | Columnas de `VTA_ZZZ` en el clon (foto del 26-10-2026) |
