# FCDVT-1 — HU-02 Ingreso masivo de cierres de caja F8 — Falabella Chile

Documentación de análisis y diseño para que **otro agente (Claude Code) implemente** el requerimiento:
scripts SQL en `sql/FCDVT-1-carga-masiva-z-chi/` y cambios VB6 en `FTEPROD/`.

> **Estado de estos documentos:** escritos el 23-11-2026 leyendo el fuente VB6 en disco y los
> adjuntos del ticket. **No se creó ni modificó ningún objeto de base de datos ni archivo `.frm/.bas/.vbp`.**
> **No se ejecutó ninguna consulta**: el agente no tiene conexión a la base (sin VPN, `sqlplus` fuera del
> PATH) y por regla del proyecto no ejecuta DDL/DML. Los datos duros que faltan se obtienen con
> `11_SELECTS_VERIFICACION.sql` (solo lectura, lo corre el usuario).

> **v2 (15-12-2026): `VTA_PAINT_Z` CHI de test ≠ producción.** La implementación (`../sql/FCDVT-1-carga-masiva-z-chi/`) se
> rehízo con el `VTA_PAINT_Z` CHI de **producción** (`vta_paint_z_PROD_CHI_2026-12-15.csv`, en esta
> carpeta). Ver §5 (historial y decisiones) y `../sql/FCDVT-1-carga-masiva-z-chi/00_LEEME.md`.

---

## 1. Qué pide el ticket

`FCDVT-1.doc` (export Jira, creado 07-10-2026, actualizado 16-11-2026, *Ready for Dev*, 8 story points,
sprint FCDVT Sprint 3, informador `ext_lcalderonn`, asignado `ext_nruz`):

- **Padre:** `FSCC-13183` [SCCFIN] Mejoras Legado F8 y Control de Ventas.
- **Historia:** cargar y corregir **en forma masiva** los cierres Z desde un archivo, sin digitarlos uno a uno.
- **Alcance por negocio (BPMN y DF):** HU-02 **Falabella Chile: solo Z**; HU-03 Tottus Chile: Z e Y;
  HU-04 Falabella Colombia: Z e Y. **Este ticket es solo Falabella Chile (solo Z).**
- **Subtareas** (todas “Tareas por hacer” al 16-11): FCDVT-2 (02.1 validar estructura), FCDVT-3 (02.2
  validar cada cierre), FCDVT-4 (02.3 ingresar masivo), FCDVT-5 (02.4 modificar masivo), FCDVT-6
  (02.5 cuadratura, **tachada** en el `.doc`), FCDVT-7 (02.6 reporte de errores), FCDVT-8 (02.7 log de
  cargas), FCDVT-9 (02.8 identificar cierres de la carga masiva).
- **Pantallas involucradas en el ticket:** Form7, Form26, **Form19** (ingreso de cierres de terminal),
  Form78, Form33, y **Form171** (Carga Masiva de Compensaciones) como **patrón de referencia**.
- **Tablas listadas:** `VTA_LIBVTA`, `VTA_ZZZ`, `VTA_ESTATUS`, `VTA_TERMSTAT`, `VTA_PAINT_Z`
  (mapeo de conceptos), `VTA_LOG_ING_ZLV` (log existente de ingreso de Z).
- **Actor:** analista de Control de Venta o Tesorería de Falabella Chile.
- **Marca de auditoría:** los cierres cargados quedan identificados con el usuario **`C_MASIVA`**.

### Adjuntos del ticket (en esta carpeta)

| Archivo | Qué aporta |
|---|---|
| `FCDVT-1.doc` | Export HTML de Jira: historia, criterios de aceptación, subtareas, tablas |
| `DF-SCC-vf_24.03.2025 Ingreso Cierre de caja F8 (3) (1).xlsx` | Documento funcional (DF): antecedentes, criterios, y la **propuesta de plantilla por negocio** (lista de conceptos de Falabella Chile) |
| `DF-SCC-vf_24.03.2025 Ingreso Cierre de caja F8.numbers` | Mismo DF en formato Numbers (no legible sin iWork) |
| `Mapa BPMN – Carga masiva de cierres (2).html` | Mapa interactivo: AS-IS y TO-BE de HU-02/03/04, tabla comparativa y **decisiones pendientes** |
| `image-20261013-190854.png` | Imagen del ticket: división de la historia padre en HU-02/03/04 |
| `Form174.png` | Captura de `Form174` (pantalla de carga masiva Y/Z de FCDVT-14), referencia visual |

---

## 2. Documentos de esta carpeta y en qué orden leerlos

| # | Archivo | Para qué |
|---|---|---|
| 1 | `01_ALCANCE_Y_REGLAS_NEGOCIO.md` | Qué entra y qué no, criterios de aceptación, reglas de negocio y las decisiones que hay que confirmar |
| 2 | `02_ESTADO_ACTUAL_CODIGO.md` | **AS-IS verificado línea por línea**: cómo graba hoy una Z el ingreso manual (`Form19`) y qué se puede reutilizar de `Form174/175` (FCDVT-14) |
| 3 | `03_MAPA_PAIS_PREFIJO_Y_PERFILES.md` | `Flg_Pais$`/`PAIS$`, prefijo de tablas, Chile = `CHI` sin prefijo, `Form87` y el perfil con que se prueba |
| 4 | `04_DISENO_FUNCIONAL_PANTALLA.md` | Pantalla propuesta, flujo Buscar/Cargar/Log, plantilla CSV/XLSX, columnas y mensajes |
| 5 | `05_DISENO_TECNICO_BD.md` | Modelo de tablas, packages, firmas, transacción y reglas de grabado, columna por columna |
| 6 | `06_PLAN_SCRIPTS_SQL.md` | Lista ordenada de scripts que hay que escribir, con precondiciones y convenciones |
| 7 | `07_PLAN_FORMULARIOS_VB6.md` | Archivos a tocar/crear, marcas, respaldos, `.vbp`, `.frx`, `Cambios\`, manifiestos, `Gversion` |
| 8 | `08_PLAN_PRUEBAS.md` | Casos por subtarea, datos de prueba, regresión y criterios de aceptación |
| 9 | `09_RIESGOS_Y_PENDIENTES.md` | Decisiones abiertas, riesgos técnicos y cosas que **no** se deben tocar |
| 10 | `10_HANDOFF_CLAUDE_CODE.md` | Traspaso: reglas del repo, orden de trabajo, checklist de aceptación |
| 11 | `11_SELECTS_VERIFICACION.sql` | Consultas **de solo lectura** para confirmar los datos que faltan (no instala nada) |

Regla de lectura: **`02` y `03` son hechos verificados**; todo lo que en `04`/`05` está marcado
`PROPUESTA` es diseño a confirmar con el usuario antes de escribir código.

---

## 3. Resumen ejecutivo del análisis

1. **Chile es `CHI` sin prefijo de tablas.** Todas las tablas de Falabella Chile se usan sin prefijo
   (`VTA_LIBVTA`, `VTA_ZZZ`, `VTA_TERMSTAT`, `VTA_ESTATUS`, `VTA_TERMINALES`, `VTA_TEC_SEC`), y
   `VTA_PAINT_Z` se filtra por `vta_localiz = 'CHI'`. Ver `03`.
2. **El ingreso manual de una Z ya está resuelto en `Form19`** y la carga masiva debe replicarlo:
   DELETE de la Z anterior → INSERT `LIBVTA` (F8/99) → INSERT `ZZZ` (una columna por concepto de
   `VTA_PAINT_Z`) → INSERT `TERMSTAT` (-1) → `UPDATE ZZZ.rec_mdiferenciaz` + `UPDATE ESTATUS.vta_strecauda`.
   Ningún paso usa transacción. Ver `02`.
3. **Ya existe una implementación muy cercana**: `Form174` + `Form175` + `PKG_F8_CARGA_MASIVA_YZ` /
   `PKG_F8_GRABA_MASIVA_YZ` (FCDVT-14, FACO) y sus gemelos `_SFCL` (FCDVT-10). El patrón
   Buscar → validar en base → Cargar → log está probado y **sus tablas ya contemplan a Chile sin prefijo**
   (`PrefijoCargaYZ()` devuelve `""` para `CHI`, y `Form175` ya lee `VTA_CARGA_YZ_LOG`).
4. **La diferencia principal con FACO/SFCL**: Chile **no tiene Y**, no genera `TERMSTATY` y
   **no bloquea por descuadre** en el ingreso manual (solo guarda la diferencia). El ticket, en cambio,
   pide **rechazar** la fila descuadrada (DEC-023 del BPMN). Ver `01` §5.
5. **Dos huecos que la carga masiva no puede dejar abiertos** y que el diseño propone cerrar:
   - el `DELETE` de `Form19` **no borra la fila de `ZZZ`** del cierre reemplazado (basura acumulada);
   - el ingreso manual **no deja rastro del usuario** salvo `TERMSTAT.ter_cerradopor` (que solo se crea si
     falta la fila del día).

---

## 4. Lo que **no** hace este paquete de documentos

- No crea ni altera objetos Oracle (tablas, secuencias, packages, menús, grants).
- No modifica `Form19`, `Form174`, `MDIForm1` ni ningún `.frm/.bas/.vbp`.
- No regenera manifiestos ni copia nada a `Cambios\` (eso se hace cuando exista el cambio real).
- No reemplaza la revisión de negocio: las decisiones de `09_RIESGOS_Y_PENDIENTES.md` §2 las tiene que
  confirmar el usuario antes de que Claude Code escriba los scripts.

---

## 5. Historial y decisiones de la implementación

| Fecha | Qué |
|---|---|
| 23-11-2026 | v1 de los scripts (`../sql/FCDVT-1-carga-masiva-z-chi/`): CSV de 101 columnas (9 + 92 conceptos) armado con el `VTA_PAINT_Z` CHI de **test** |
| 24-11 a 01-12-2026 | Sesiones de prueba en test con la v1 (`prueba_2026_11_23`, `prueba_2026_11_24`, `prueba_2026_12_01`) |
| 15-12-2026 | **v2**: el usuario entrega el `VTA_PAINT_Z` CHI de producción (`vta_paint_z_PROD_CHI_2026-12-15.csv`) y el error 13 de `Form19` en test. La v1 queda en `../sql/FCDVT-1-carga-masiva-z-chi/anterior_2026-12-15/` |
| 16-12-2026 | El usuario ejecuta en test `00_homologa_paint_z.sql` y entrega las columnas de `VTA_ZZZ` de test y producción (`VTA_ZZZ_columnas_TEST_PROD_2026-12-16.txt`). **v2.1 enfocada en producción** (§5.3). Lo anterior queda en `../sql/FCDVT-1-carga-masiva-z-chi/anterior_2026-12-16/` |
| 16-12-2026 | `02_tablas_carga_z.sql` con `create` directos (v2.2). Sesión de prueba `../sql/FCDVT-1-carga-masiva-z-chi/prueba_2026_12_16/` para test: **solo INGRESAR** (decisión del usuario: el flujo normal es borrar y volver a cargar; MODIFICAR no se prueba), con los 84 conceptos de producción distintos de 0, reemplazo y comparación columna por columna. Sin ejecutar |
| 17-12-2026 | Sesión `../sql/FCDVT-1-carga-masiva-z-chi/prueba_2026_12_17/`: repite la del 16-12 (v2.1, solo INGRESAR y reemplazo) con fecha de datos **16-12-2026**, local 9001; mismos montos y esperados. Sin ejecutar |

### 5.1 Diagnóstico del 15-12-2026

- **Test ≠ producción.** Producción: 100 filas (84 conceptos editables, 9 totales, 7 títulos). Test: 108
  filas (92 editables). Solo en producción: `REC_MTOTEMPRESA`, `REC_MTOTMISCELANEO`, `REC_PAGOKIOSCO`, `REC_REVPAGOKIOSCO`. Solo en test:
  `REC_MTICKETRESTAURANT`, `REC_MPAGOGIFTCORP`, `REC_MTOTPAGOBANCO`, `REC_MTOTALREVTRF`, `REC_APP`, `REC_JVALDEZ`, `REC_FAZZIL`, `REC_RAPPI`, `REC_PEDIDOSYA`, `REC_SODEXO`, `REC_UBEREATS`, `REC_CORNERSHOP`, `REC_MRECARGATEL`, `REC_MRECARGATV`. `REC_MTICKETRESTAURANT` y
  `REC_MTOTALREVTRF` son totales en producción y editables en test. Los grupos de `vta_validadorzzz`
  y los órdenes también difieren.
- **Error 13 de `Form19` en test** ("No coinciden los tipos", Ingreso de Cierres de Terminal): `Form19`
  usa números de fila fijos de la grilla (`GrabarTerceraZZZ`: `CDbl(Grid1.TextMatrix(58,1)) +
  CDbl(Grid1.TextMatrix(96,1))` y 59 + 97; `Grid1_KeyPress`: totales de las filas 7, 13, 24, 43, 49, 62,
  65 y 75). Con el `VTA_PAINT_Z` de test la fila 59 es un título vacío y `CDbl("")` falla. Con el de
  producción todas calzan: el exe no cambia, se corrige la tabla de test.
- El `00_homologa_paint_z.sql` de la v1 partía de una premisa equivocada: "REV PAGO KIOSCO" y "ECOMPAY"
  **sí** existen en producción (órdenes 58 y 52).
- Fallas propias de la v1 (independientes de la tabla): `vta_totalvta` sin N.DEBITO ni GUIAS; los
  totales de Form19 no se grababan en `VTA_ZZZ` (con `REC_MTOTATRF`/`REC_MTOTALREVTRF` nulos el trigger
  deja `REC_MGIFTPERCORP` nulo); `vta_recaudacion` no seguía la regla de Form19; MODIFICAR en Buscar
  exigía la identificación, convertía los vacíos en 0 y cuadraba solo la fila.

### 5.2 Decisiones del usuario (15-12-2026)

1. **Test igual a producción**: `VTA_PAINT_Z` CHI de test se reemplaza por el de producción
   (`00_homologa_paint_z.sql`, con respaldo `VTA_PAINT_Z_CHI_BK1215`); el flujo FCDVT-1 se alinea a
   producción (v2). `VTA_DENOM` no viene en el export: se conserva el de test para el mismo concepto.
2. **Recaudación como Form19**: `vta_recaudacion` = PAGO KIOSCO + TICKET REGALO NOVIOS y
   `vta_revrecauda` = REV PAGO KIOSCO + REV T. REGALO NOVIOS.
3. **DET de test con ALTER** (`07_migra_det_92a84.sql`: +4 / −12 columnas), sin perder las cargas de prueba.

Además (para replicar Form19): `vta_totalvta` = BOLETAS + N.CREDITO + FACTURA + N.DEBITO + GUIAS; la
carga graba los totales de Form19 en `VTA_ZZZ`; MODIFICAR no exige la identificación, deja sin cambio
los montos vacíos y se cuadra en Cargar (`ORA-20013`).

### 5.3 v2.1 (16-12-2026): `VTA_ZZZ` de test ≠ producción

- En el txt, los nombres de producción vienen cortados en 2 caracteres (`C_TECHKEY` = `REC_TECHKEY`).
- Producción: 110 columnas. Test: 119 (igual al clon `docs/ddl/test_2026-10-26`). **A test no le falta
  ninguna columna de producción** (desa tampoco); le sobran 9: `REC_MPAGOGIFTCORP`, `REC_JVALDEZ`, `REC_FAZZIL`, `REC_RAPPI`, `REC_PEDIDOSYA`, `REC_SODEXO`, `REC_UBEREATS`, `REC_CORNERSHOP`, `REC_APP`. El orden de las columnas
  difiere; no afecta porque `Form19.arma_query_rec` y los packages insertan con lista de columnas.
- La carga v2 usa 95 columnas de `VTA_ZZZ` (80 conceptos, 9 totales, techkey, fecha, diferencia,
  `rec_mprepclaro`, y `rec_mefectivo`/`rec_mgiftpercorp` del trigger): **todas existen en producción**. La v1
  usaba `REC_APP`, `REC_JVALDEZ`, etc. y en producción no habría compilado (`ORA-00904`).
- `00_homologa_zzz.sql` (v1) decía que `REC_APP` existía en producción: **falso**; se reescribió.

**Decisión del usuario (16-12-2026):** el flujo y los packages se enfocan **siempre en producción**;
producción **no se crea ni se edita**; si producción tiene una columna que test no tiene, se entrega el
script para crearla **solo en test** (`00_homologa_zzz.sql`); las columnas que sobran en test son error
de ambiente y **se ignoran**.

**Cambios v2.1:** `04c` solo con columnas de producción y montos con `nvl(…, 0)` (una columna `NOT NULL`
con default igual rechaza un `null` explícito); `00_homologa_zzz.sql` reescrito (agrega las de producción
que falten, no borra nada); `00_prechecks.sql` §13 a §15 para correr en producción antes de instalar
(columnas que usa la carga en `VTA_ZZZ`, `VTA_LIBVTA`, `VTA_TERMSTAT`, `VTA_ESTATUS` y `VTA_TERMINALES`;
`NOT NULL` sin default que la carga no llena; columnas de `VTA_ZZZ` que no están en producción);
`TRASPASO_TEST_FCDVT-1_v2.sql` con el paso `00_homologa_zzz.sql`.

### 5.4 Pendiente

- Ejecutar en test `../sql/FCDVT-1-carga-masiva-z-chi/traspaso_test/TRASPASO_TEST_FCDVT-1_v2.sql` y probar Form19 (sin
  error 13) y Form174 (s01 a s10). Ver `../sql/FCDVT-1-carga-masiva-z-chi/traspaso_test/LEEME.md`.
- Sesión `../sql/FCDVT-1-carga-masiva-z-chi/prueba_2026_12_16/` (v2.1, 84 columnas de producción) y su repetición con
  datos del 16-12-2026 `../sql/FCDVT-1-carga-masiva-z-chi/prueba_2026_12_17/`: bloques A, B y C de
  `verifica_sesion.sql` con todas las comparaciones en 0 filas, y Form19 mostrando la Z cargada.
- Producción (solo lectura): `00_prechecks.sql` §11 a §15 en 0 filas antes de `INSTALAR.sql`. Solo
  hay inventario de producción de `VTA_PAINT_Z` y `VTA_ZZZ`; `VTA_LIBVTA`, `VTA_TERMSTAT`,
  `VTA_ESTATUS` y `VTA_TERMINALES` los revisa §13/§14 en el momento.
