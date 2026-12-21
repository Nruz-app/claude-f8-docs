# FCDVT-1 — Diseño funcional de la pantalla (PROPUESTA)

Todo lo marcado **PROPUESTA** es diseño a confirmar con el usuario antes de escribir código. Los
hechos verificados están en `02_ESTADO_ACTUAL_CODIGO.md` (AS-IS) y `03_MAPA_PAIS_PREFIJO_Y_PERFILES.md`.

Referencia de implementación: `FTEPROD\Form174.frm` (carga masiva Y/Z de FCDVT-14, patrón probado) y
`FTEPROD\Form175.frm` (log por grupo, se reutiliza tal cual o con una rama CHI).

---

## 1. Alcance de la pantalla

Cargar y corregir **en forma masiva** los cierres **Z** de **Falabella Chile** (`Flg_Pais$ = "CHI"`,
tablas sin prefijo). No hay Y (Chile no genera cierres parciales): se quita todo lo relativo a Y.

- **INGRESAR**: crear la Z de un terminal-día que no la tiene.
- **MODIFICAR**: corregir solo los montos de una Z ya grabada, sin tocar su identificación (D-05).
- **Rechazo por descuadre**: una fila cuyo Z no cuadra (diferencia de cuadratura ≠ 0) se **rechaza
  sola** y el resto se graba (DEC-023, criterio 3 del ticket).
- **Log** de cada carga y **marca** `C_MASIVA` en los cierres cargados (FCDVT-8 y FCDVT-9).

---

## 2. Decisión de arquitectura: pantalla nueva vs rama en Form174

| Opción | Qué implica | Recomendación |
|---|---|---|
| **A. `Form177` nueva** (copia de Form174, adaptada a solo Z) | Un `.frm` nuevo + `.frx` copiado de `Form174.frx`; `Form175` con una rama CHI para el log | **Recomendada** (Chile es "solo Z", no "YZ"; no ensucia Form174/175 de FACO/SFCL) |
| B. Ramas `CHI` dentro de `Form174`/`Form175` | Menos archivos, pero mezcla lógica Y/Z con la de solo Z en la misma pantalla | Más barata, más riesgosa (cada cambio hay que re-validar FACO/SFCL) |

**PROPUESTA: Opción A.** Pantalla `Form177` "Ingreso masivo de cierres Z", paquete nuevo
`PKG_F8_CARGA_MASIVA_Z` (Buscar) + `PKG_F8_GRABA_MASIVA_Z` (Cargar), tablas `VTA_CARGA_Z_*`.

> Nota sobre `Form175`: hoy `Form175.MuestraLog(carga, fecha, local, terminal, estado, mensaje)` lee
> `VTA_<prefijo>CARGA_YZ_LOG` (`Form175.frm:257`, con el mismo `PrefijoCargaYZ()`). Con la Opción A,
> `Form175` necesita una rama CHI que lea `VTA_CARGA_Z_LOG` (o un parámetro de nombre de tabla). Es un
> cambio chico y aislado; se detalla en `07_PLAN_FORMULARIOS_VB6.md`.

---

## 3. Controles de la pantalla (idénticos a Form174, con ajustes)

Copiar de `Form174.frm` (objetos: `MSFLXGRD.OCX` y `COMDLG32.OCX`) y ajustar:

| Control | Form174 (hoy) | Form177 (Chile) |
|---|---|---|
| `Caption` del form | " Ingreso de Cierres de Terminal Y Masivo" | " Ingreso masivo de cierres Z" |
| `NombreArchivo` (TextBox) | ruta del CSV | igual |
| `Command1` (Buscar) | selecciona CSV y llama `CargaGrillaCsv` | igual, pero contra `PKG_F8_CARGA_MASIVA_Z` |
| `Command4` (Cargar) | `PKG_F8_GRABA_MASIVA_YZ.prc_graba` | `PKG_F8_GRABA_MASIVA_Z.prc_graba` |
| `Command2` (Exportar Excel) | plantilla `.xlsx` de 56 col | plantilla `.xlsx` de Chile (ver §5) |
| `Command3` (Salir) | `Unload Me` | igual |
| `Grid1` (MSFlexGrid) | 8 columnas (Local, Terminal, Fecha, Cant.Y, MontoY, MontoZ, Estado, Motivo) | **6 columnas** (Local, Terminal, Fecha, Monto Z, Estado, Motivo) — sin Cant.Y ni MontoY |
| `lblLoad` | "Cargando Espere por Favor ..." | igual |
| `CmDlog` (CommonDialog) | `.csv` / `.xlsx` | igual |

Variables privadas: `mArchivoCsv As String`, `mCarga As Double` (igual que `Form174.frm:204-205`).

---

## 4. Flujo de la pantalla

### 4.1 Buscar (`Command1_Click` → `CargaGrillaCsv`)

Mismo flujo que `Form174.frm:727` (`CargaGrillaCsv`):

1. Diálogo de archivo (solo `.csv`).
2. Lee el archivo completo (errores de archivo antes de tocar la base).
3. `PKG_F8_CARGA_MASIVA_Z.prc_inicia(Flg_Pais$, ruta, LOGINUSER, o_carga)` → `mCarga`.
4. Por cada línea: `PKG_F8_CARGA_MASIVA_Z.prc_inserta_linea(Flg_Pais$, mCarga, nº, texto)`.
5. `PKG_F8_CARGA_MASIVA_Z.prc_procesa(Flg_Pais$, mCarga, o_ok, o_err, o_linerr)` → valida contra la
   base y arma el resumen.
6. `LlenaGrillaResumen(mCarga)` lee `VTA_CARGA_Z_RES` y pinta por estado.
7. `Command4.Enabled = (Val(vOk) > 0)` (solo si hay grupos CARGADO).

**Estados de la grilla** (columna Estado), análogos a FCDVT-14 (`Form174.frm:999-1013`):

| Estado | Color | Significado |
|---|---|---|
| `PENDIENTE` | amarillo (`&H80FFFF`) | recién creado; si queda así, el proceso se cayó (ver log, etapa ERROR) |
| `ERROR` | rojo (`&HFF`) | fila con error o Z descuadrada; motivo en `res_mensaje` (clic en la fila) |
| `CARGADO` | sin color | 1 Z, sin errores y cuadrada (lista para Cargar) |
| `GRABADO` | verde (`&HA4E8CB`) | Cargar ya lo grabó |

### 4.2 Cargar (`Command4_Click`)

Mismo flujo que `Form174.frm:1047`:

1. Cuenta los grupos `CARGADO` de la grilla; si no hay, avisa y deshabilita Cargar.
2. Aviso de confirmación (texto adaptado a "solo Z" y a MODIFICAR, ver §4.4).
3. `PKG_F8_GRABA_MASIVA_Z.prc_graba(Flg_Pais$, mCarga, LOGINUSER, o_ok, o_err)` → graba cada grupo
   `CARGADO` en una transacción y lo deja en `GRABADO` o `ERROR`.
4. Refresca la grilla (`LlenaGrillaResumen`).

### 4.3 Log (clic en la fila de la grilla)

`Grid1_Click` abre `Form175.MuestraLog(...)` (o su rama CHI) con el detalle por línea/campo de
`VTA_CARGA_Z_LOG`. Igual que `Form174.frm:1029-1040`.

### 4.4 Exportar Excel (`Command2_Click`)

Genera la plantilla `.xlsx` (hojas `Carga`, `Instrucciones`, `Listas`), igual que
`Form174.frm:334`. Ajustes para Chile:

- `TIPO_CARGA` = `INGRESAR` o `MODIFICAR` (lista de 2 valores; ver D-01).
- Sin `NRO_Y`, sin `TIPO` Y/Z.
- Encabezado: identificación (9 columnas) + conceptos de Chile (ver §5).
- Textos de instrucciones adaptados (cuadratura por diferencia de la Z, no por suma de Y).
- Mensaje del aviso de Cargar adaptado:
  - `INGRESAR`: "Si el terminal ya tiene la Z ese día, se REEMPLAZA por la del archivo."
  - `MODIFICAR`: "Solo cambian los montos informados; la identificación se conserva."

---

## 5. Plantilla CSV (Chile, solo Z)

Mismo esquema que `sql/FCDVT-14-carga-masiva-yz-faco/FORMATO_CARGA_Y_FACO.md`, adaptado.

### 5.1 Reglas del archivo

| Regla | Valor |
|---|---|
| Tipo | Texto CSV, separador `;` (el de Excel en español al "Guardar como CSV") |
| Codificación | ANSI / Windows-1252, contenido solo ASCII |
| Fin de línea | CRLF |
| Encabezado | Obligatorio en la línea 1 (se compara sin distinguir mayúsculas; se tolera un `;` final) |
| Filas | Una fila por Z. Las filas en blanco (o solo `;`) se ignoran |
| Fecha | `dd-mm-yyyy`, anterior a hoy |
| Hora | `HH:MM` (24 h) |
| Montos | Enteros, sin separador de miles; negativos con `-`. `INGRESAR`: vacío = 0. `MODIFICAR`: vacío = **no cambia** |
| Columnas | Todas, siempre, en el orden de la §5.2 |

### 5.2 Encabezado y columnas

Encabezado fijo = **identificación (9 columnas)** + **conceptos de Chile** (lista de `vta_cmp_asoc`
de `VTA_PAINT_Z` con `vta_localiz='CHI'` y `pop_up=0`, ordenada por `vta_order_z`).

```
FECHA;LOCAL;TERMINAL;HORA;SECUENCIA;NUM_BOLETA;VENDEDOR;CONT_REPOSICION;TIPO_CARGA;<conceptos...>
```

| # | Columna | Obligatoria | INGRESAR | MODIFICAR | Destino al grabar |
|---|---|---|---|---|---|
| 1 | `FECHA` | Sí | Sí | Sí (ubica la Z) | `vta_fecha`, `vta_fecha_venta`, `rec_fechaproceso`, `ter_fecha` |
| 2 | `LOCAL` | Sí | Sí | Sí (ubica la Z) | `vta_local`, `ter_local` |
| 3 | `TERMINAL` | Sí | Sí | Sí (ubica la Z) | `vta_terminal`, `ter_terminal` |
| 4 | `HORA` | Sí | Sí | **No** (se conserva) | `vta_hora` (HHMM) |
| 5 | `SECUENCIA` | Sí | Sí | **No** (se conserva) | `vta_secuencia_srx` |
| 6 | `NUM_BOLETA` | Sí | Sí | **No** (se conserva) | `vta_bolfinal` (y `vta_cantbol`) |
| 7 | `VENDEDOR` | Sí | Sí | **No** (se conserva) | `vta_vendedor` |
| 8 | `CONT_REPOSICION` | Sí | Sí | **No** (se conserva) | `vta_crepo_inicial` / `vta_crepo_final` |
| 9 | `TIPO_CARGA` | Sí | `INGRESAR` | `MODIFICAR` | — |
| 10+ | `<vta_cmp_asoc>…` | No (vacío = 0 / no cambia) | monto | monto (solo si viene) | `VTA_LIBVTA` o `VTA_ZZZ` según el concepto |

> **PROPUESTA de la regla de MODIFICAR (D-05):** en MODIFICAR, las columnas 4-8 (identificación) se
> ignoran aunque vengan con valor; la Z se localiza por FECHA+LOCAL+TERMINAL y solo se actualizan los
> montos de las columnas que traen valor. El `vta_cmp_asoc` que empieza con `VTA_` va a `VTA_LIBVTA`;
> el resto a `VTA_ZZZ`. Ver `05_DISENO_TECNICO_BD.md` §7.

> **v2 (15-12-2026):** la lista quedó fija con los 84 conceptos del `VTA_PAINT_Z` CHI de **producción**
> (93 columnas; detalle en `../sql/FCDVT-1-carga-masiva-z-chi/FORMATO_CARGA_Z_CHI.md`). La de test (92) no sirve.

**La lista de conceptos de Chile NO está en el repo** (solo están las de FACO y SFCL). Se obtiene con
`11_SELECTS_VERIFICACION.sql` (Q1). Como referencia de formato, el análogo SFCL está en
`sql/FCDVT-10-carga-masiva-yz-sfcl/pruebas_cargar/paint_z_sfcl.csv` (columnas `FILA;VTA_CMP_ASOC;VTA_POP_UP;VTA_VALIDADORZZZ;VTA_SIGNO;VTAGLOSA_Z`).

### 5.3 Columnas que **no** van en el archivo

> **Implementado (v2 (15-12-2026)):** `VTA_TOTALVTA` suma también N.DEBITO y GUIAS; `vta_recaudacion` /
> `vta_revrecauda` siguen la regla de `Form19` (PAGO KIOSCO + TICKET REGALO NOVIOS / REV PAGO KIOSCO +
> REV T. REGALO NOVIOS, decisión del usuario); la carga graba en `VTA_ZZZ` los 9 totales de Form19
> (incluidos `REC_MTICKETRESTAURANT` y `REC_MTOTALREVTRF`, que en producción son totales). Detalle en
> `../sql/FCDVT-1-carga-masiva-z-chi/FORMATO_CARGA_Z_CHI.md` §2.3.

- `VTA_TOTALVTA` (TOTALES): la calcula la carga (BOLETAS + N.CREDITO + FACTURA, como `Form19`).
- `REC_MTOTRECAUDA` / `REC_MTOTREVRECAUDA`: en Chile `Form19` las **duplica** en `ZZZ` desde
  `rec_mrecaudaciones`/`rec_mrecauaciones_grupo_2` (`Form19.frm:1511-1519`). **PROPUESTA:** no pedirlas
  en el archivo; la carga las calcula (ver `05` §6).
- Títulos y separadores (`pop_up` 1/2): no son columnas de monto.
- `vta_recaudacion` / `vta_revrecauda` (de `LIBVTA`): en Chile son `Grid1(58)+Grid1(96)` y
  `Grid1(59)+Grid1(97)` (`Form19.frm:628-629`). **PROPUESTA:** la carga las calcula por concepto
  (`vta_pop_up=3` / `vta_cmp_asoc`), **no** por número de fila de grilla (ver `01` §3 nota).

### 5.4 Cuadratura (rechazo por descuadre)

Chile **no tiene Y**, así que la regla "total Z = suma de Y" de FCDVT-14/10 **no aplica**. La
cuadratura de Chile es la del `Form19`: las 7 fórmulas de `vta_validadorzzz`/`vta_signo`
(`Módulo1.bas:4105` `FuncMontoValidaZZZ`), cuyo resultado es la **diferencia** guardada en
`ZZZ.rec_mdiferenciaz`.

**PROPUESTA (DEC-023 + D-11):** en Buscar, el grupo se marca `ERROR` si la diferencia calculada ≠ 0
(tolerancia cero). El cálculo se hace en base (no en VB6) con los grupos `vta_validadorzzz`/`vta_signo`
de `VTA_PAINT_Z` CHI. Detalle en `05_DISENO_TECNICO_BD.md` §5.

---

## 6. Mensajes de la pantalla

| Momento | Mensaje (propuesta) |
|---|---|
| Archivo sin encabezado válido | "El archivo no tiene el encabezado de la plantilla de carga masiva de Z. Use la plantilla que genera Exportar Excel." |
| Resumen vacío | "Carga N° X: el archivo no generó ningún resumen. Revise el encabezado. Detalle en VTA_CARGA_Z_LOG." |
| Resumen con resultados | "Carga N° X — Grupos cargados: n · Grupos con error: n · Líneas con error: n. Clic en una fila para ver el log." |
| Cargar sin grupos CARGADO | "La carga N° X no tiene grupos CARGADO para grabar." |
| Confirmación de Cargar (INGRESAR) | "Se grabarán n cierre(s) Z de la carga N° X. Si un terminal ya tiene la Z ese día, se REEMPLAZA. Los grupos con error no se graban. ¿Continuar?" |
| Confirmación de Cargar (MODIFICAR) | "Se modificarán n cierre(s) Z. Solo cambian los montos informados. ¿Continuar?" |

---

## 7. Referencias de código a copiar/adaptar (Form174 → Form177)

| Pieza de Form174 | Línea | Ajuste para Form177 |
|---|---|---|
| `Form_Load` | `:207` | igual |
| `Command1_Click` (Buscar) | `:217` | título "…de cierres Z"; `CargaGrillaCsv` contra `PKG_F8_CARGA_MASIVA_Z` |
| `EncabezadoCsvY` | `:261` | reemplazar por `EncabezadoCsvZ()` con el encabezado de Chile |
| `Command2_Click` (Exportar Excel) | `:334` | 9 col de identif + conceptos CHI; lista `TIPO_CARGA` = INGRESAR/MODIFICAR |
| `GlosaColumnaCsv` | `:562` | glosas de Chile (Q1) |
| `LimpiaGrilla` | `:694` | 6 columnas (sin Cant.Y ni MontoY) |
| `CargaGrillaCsv` | `:727` | `PaqueteCargaZ()` → `PKG_F8_CARGA_MASIVA_Z`; quitar `TIPO`/`NRO_Y` |
| `LlenaGrillaResumen` | `:970` | leer `VTA_CARGA_Z_RES`; 6 columnas |
| `Grid1_Click` | `:1029` | `Form175.MuestraLog` (rama CHI) |
| `Command4_Click` (Cargar) | `:1047` | `PaqueteGrabaZ()` → `PKG_F8_GRABA_MASIVA_Z` |
| `PrefijoCargaYZ` / `PaqueteCargaYZ` / `PaqueteGrabaYZ` / `EncabezadoBase` / `GlosaPaintZ` / `ColumnaExcel` / `EjemploSFCL` | `:871`…`:966` | reemplazar por versiones CHI (prefijo vacío, package Z) |
