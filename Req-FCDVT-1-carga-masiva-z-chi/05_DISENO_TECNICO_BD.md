# FCDVT-1 — Diseño técnico de base de datos (PROPUESTA)

Patrón de referencia (copiar/adaptar, **no** modificar): `sql/FCDVT-14-carga-masiva-yz-faco/` (package multipaís FACO,
`02`…`04c`) y `sql/FCDVT-10-carga-masiva-yz-sfcl/` (variante SFCL). Todo lo marcado **PROPUESTA** es a confirmar. Los hechos
verificados del AS-IS están en `02_ESTADO_ACTUAL_CODIGO.md`.

**Convención clave (Chile):** `Flg_Pais$ = "CHI"` → **prefijo de tablas vacío** (`VTA_LIBVTA`,
`VTA_ZZZ`, `VTA_TERMSTAT`, `VTA_ESTATUS`, `VTA_TERMINALES`, `VTA_TEC_SEC`). `VTA_PAINT_Z` se filtra
por `vta_localiz='CHI'`. No existe `VTA_CHI*` ni `VTA_TERMSTATY` (Chile no tiene Y). Ver `03`.

---

## 1. Objetos nuevos (propuesta de nombres)

| Objeto | Tipo | Nota |
|---|---|---|
| `VTA_CARGA_Z_DET` | tabla | una fila por línea del CSV, ya separada y tipada |
| `VTA_CARGA_Z_RES` | tabla | resumen por fecha/local/terminal (grilla) |
| `VTA_CARGA_Z_LOG` | tabla | log por carga (INICIO, errores por línea/campo, RESUMEN, GRABADO, FIN, ERROR) |
| `SEQ_VTA_CARGA_Z` | secuencia | número de carga |
| `SEQ_VTA_CARGA_Z_LOG` | secuencia | `log_id` |
| `PKG_F8_CARGA_MASIVA_Z` | package | etapa Buscar (`prc_inicia`, `prc_inserta_linea`, `prc_procesa`) |
| `PKG_F8_GRABA_MASIVA_Z` | package | etapa Cargar (`prc_graba`) |
| permiso **462** | menú | `VTA_MENU` + `VTA_RELPERMEN` (Chile, sin prefijo) |

**PROPUESTA de nombres:** `VTA_CARGA_Z_*` y `PKG_F8_*_Z` (Chile es "solo Z", distinto de "YZ").
Alternativa: reutilizar `VTA_CARGA_YZ_*` (prefijo vacío) y agregar rama CHI a los packages YZ — menos
archivos pero mezcla "solo Z" dentro de un package pensado para Z+Y. Se recomienda la propuesta (separa
Chile, consistente con que FCDVT-10 creó `_SFCL` aparte en vez de ensanchar el package FACO).

> Los nombres de tabla **sin prefijo** para Chile son correctos y **no chocan** con FACO/SFCL
> (`VTA_FACOCARGA_YZ_*`, `VTA_SFCLCARGA_YZ_*`), porque el prefijo es parte del nombre.

---

## 2. Tablas `VTA_CARGA_Z_*`

Espejo de `sql/FCDVT-14-carga-masiva-yz-faco/02_tablas_carga_yz.sql`, quitando todo lo de Y. El patrón `{P}`/`EDITAR` se
mantiene (aunque para Chile `v_prefijo = ''`), por consistencia con el resto del proyecto.

### 2.1 `VTA_CARGA_Z_DET`

```
det_carga     number       not null,
det_linea     number       not null,
det_texto     varchar2(4000),
det_fecha     date,
det_local     number,
det_terminal  number,
det_hora      varchar2(5),
det_secuencia number,
det_num_boleta number,
det_vendedor  number,
det_cont_repo number,
det_tipo_carga varchar2(20),
-- <conceptos de Chile: una columna por vta_cmp_asoc con pop_up=0, en el orden vta_order_z>,
det_total     number,          -- v2: BOLETAS + N.CREDITO + FACTURA + N.DEBITO + GUIAS (vta_totalvta)
det_estado    varchar2(10) not null,
det_fechahora date default sysdate not null,
constraint PK_VTA_CARGA_Z_DET primary key (det_carga, det_linea)
```

Diferencias vs `VTA_<P>CARGA_YZ_DET`: **sin** `det_nro_y` ni `det_tipo`; **con** `det_tipo_carga`
(`INGRESAR`/`MODIFICAR`). Las columnas de concepto son las de `VTA_PAINT_Z` CHI (Q1), no las de FACO.

### 2.2 `VTA_CARGA_Z_RES`

```
res_carga     number       not null,
res_fecha     date         not null,
res_local     number       not null,
res_terminal  number       not null,
res_cant_z    number       not null,      -- 1 o 0 (error si <> 1)
res_total_z   number,                     -- det_total de la Z
res_lin_error number       not null,
res_estado    varchar2(20) not null,      -- PENDIENTE / ERROR / CARGADO / GRABADO
res_mensaje   varchar2(1000),
res_usuario   varchar2(50),
res_fechahora date default sysdate not null,
constraint PK_VTA_CARGA_Z_RES primary key (res_carga, res_fecha, res_local, res_terminal)
```

Diferencias: **sin** `res_cant_y` ni `res_total_y`.

### 2.3 `VTA_CARGA_Z_LOG`

Idéntica a `VTA_<P>CARGA_YZ_LOG` (mismas columnas: `log_id, log_carga, log_linea, log_etapa,
log_campo, log_valor, log_motivo, log_usuario, log_fechahora`). Etapas: `INICIO, LECTURA, VALIDACION,
RESUMEN, GRABADO, FIN, ERROR`.

### 2.4 Secuencias

`SEQ_VTA_CARGA_Z` y `SEQ_VTA_CARGA_Z_LOG` (start 1, increment 1, nocache, nocycle).

---

## 3. `PKG_F8_CARGA_MASIVA_Z` (Buscar)

Espejo de `sql/FCDVT-14-carga-masiva-yz-faco/03_pkg_carga_masiva_yz_spec.sql` y `04_..._body.sql`, adaptado:

- `pr_config(p_flg_pais)`: lista blanca **solo `CHI`**; `g_cfg.prefijo := ''`. Otro país → ORA-20001.
- `c_encabezado constant varchar2(4000)`: identificación (9 col) + conceptos CHI. **Ojo:** FCDVT-10
  aprendió que el encabezado SFCL de 74 columnas reventaba ORA-06502 con `varchar2(1000)`; declarar
  `varchar2(4000)` directamente (ver `sql/FCDVT-10-carga-masiva-yz-sfcl/03_...spec.sql:42-46`).
- `fn_r`, `prc_log`, `fn_usuario`, `fn_ncampos`, `fn_campo`, `fn_nombre`, `fn_entero`, `fn_fecha`,
  `fn_hora`: **idénticos** a los de FCDVT-14 (`04_...body.sql:119-287`).
- `fn_encabezado(p_flg_pais)`: devuelve `c_encabezado` (para Exportar Excel), como el de SFCL
  (`sql/FCDVT-10-carga-masiva-yz-sfcl/03_...spec.sql:67`). Útil aunque el encabezado sea una constante.

### 3.1 Firmas (spec)

```sql
create or replace package PKG_F8_CARGA_MASIVA_Z as
  c_pais      constant varchar2(10) := 'CHI';
  c_estado_ok constant varchar2(20) := 'CARGADO';
  function  fn_encabezado (p_flg_pais in varchar2) return varchar2;
  procedure prc_inicia (p_flg_pais in varchar2, p_archivo in varchar2,
                         p_usuario in varchar2, o_carga out number);
  procedure prc_inserta_linea (p_flg_pais in varchar2, p_carga in number,
                               p_linea in number, p_texto in varchar2);
  procedure prc_procesa (p_flg_pais in varchar2, p_carga in number,
                         o_grupos_ok out number, o_grupos_error out number,
                         o_lin_error out number);
end PKG_F8_CARGA_MASIVA_Z;
```

(Chile no necesita las firmas de compatibilidad sin país que tiene FCDVT-14, porque el exe nuevo nace
ya con la firma multipaís.)

### 3.2 `prc_inserta_linea` — validaciones de LECTURA (por línea)

Iguales a `04_...body.sql:303-469`, con estos cambios:

- **Sin** `NRO_Y` ni `TIPO`. Identificación = `FECHA, LOCAL, TERMINAL, HORA, SECUENCIA, NUM_BOLETA,
  VENDEDOR, CONT_REPOSICION`.
- `TIPO_CARGA` acepta `INGRESAR` **y** `MODIFICAR` (D-01). Para `MODIFICAR`, las columnas de
  identificación (HORA/SECUENCIA/NUM_BOLETA/VENDEDOR/CONT_REPOSICION) **no** son obligatorias.
- Mantener los controles del 04-11 de FCDVT-14: `VENDEDOR` ≤ 10 dígitos (`vta_vendedor NUMBER(10)`) y
  montos ≤ 12 dígitos (`NUMBER(15,2)`).
- Montos: enteros, vacío = 0 (para `INGRESAR`) o "no informado" (para `MODIFICAR`; ver §7).
- `det_total = BOLETAS + N.CREDITO + FACTURA` (columnas de `VTA_LIBVTA`).

### 3.3 `prc_procesa` — validaciones contra la base + resumen

Igual a `04_...body.sql:471-690`, con:

1. **VALIDACION 1** — local/terminal vigentes a la `FECHA` de la fila (misma consulta que
   `Form19.Oklt`, sobre `VTA_TERMINALES`).
2. **VALIDACION 2 (Chile)** — fila repetida: mismo `FECHA+LOCAL+TERMINAL` más de una vez en el archivo
   (en FCDVT-14 es `NRO_Y` repetido; aquí es la Z duplicada). Se rechaza la segunda y siguientes.
   Para MODIFICAR también aplica (una sola fila por terminal-día).
3. **RESUMEN** — un grupo por `FECHA/LOCAL/TERMINAL`:
   - `ERROR` si hay filas con error, si no hay **exactamente 1 Z**, o si la Z **descuadra** (§5).
   - En otro caso, `CARGADO`.

> En Chile no existe la validación "sin Y" ni "total Z = suma de Y": son solo-Z.

---

## 4. `PKG_F8_GRABA_MASIVA_Z` (Cargar)

Espejo de `sql/FCDVT-14-carga-masiva-yz-faco/04b_...spec.sql` y `04c_...body.sql`, adaptado a solo Z y con MODIFICAR:

```sql
create or replace package PKG_F8_GRABA_MASIVA_Z as
  c_estado_grabado constant varchar2(20) := 'GRABADO';
  procedure prc_graba (p_flg_pais in varchar2, p_carga in number, p_usuario in varchar2,
                       o_grupos_ok out number, o_grupos_error out number);
end PKG_F8_GRABA_MASIVA_Z;
```

### 4.1 `prc_graba` — esqueleto (copiar `04c_...body.sql:389-485`)

- Leer los grupos `CARGADO` de `VTA_CARGA_Z_RES` (bulk collect), commit por grupo.
- Por grupo: "tomarlo" con un `UPDATE ... WHERE res_estado = CARGADO` (bloquea y evita doble grabado),
  llamar `pr_graba_grupo`, marcar `GRABADO` o `ERROR`, commit/rollback.
- El usuario de la marca es `C_MASIVA` (ver §8), no `LOGINUSER`.

### 4.2 `pr_graba_grupo` — reglas de negocio

**Revalidación (antes de grabar):**

1. La Z no está cerrada: `VTA_TERMSTAT.ter_estado` distinto de 1 y 2 (`Form19.Est_TermStat`).
   (No hay `TERMSTATY` en Chile.)

**INGRESAR** (la Z no existía, o se reemplaza — decisión como Form19):

2. Reemplazo como `Form19.GrabarSegundaZZZ` **+ borrado de `ZZZ`** (que Form19 deja huérfana; hallazgo
   de `02` §1.7): `DELETE VTA_ZZZ` por `rec_techkey in (select vta_techkey from VTA_LIBVTA where
   fecha_venta+local+terminal and vta_tiporeg='F8')`; luego `DELETE VTA_LIBVTA` por `vta_tiporeg='F8'`
   del terminal-día. (Chile **no** borra Y ni TERMSTATY.)
3. Insertar `VTA_LIBVTA` (rama Chile de `Form19.GrabarTerceraZZZ`, §6.1).
4. Insertar `VTA_ZZZ` (rama Chile de `Form19.GrabarCuartoZZZ`, §6.2).
5. `VTA_TERMSTAT` −1 solo si no existe, con nota `'CARGA MASIVA DE CIERRE Z - CARGA <n>'` y
   `ter_cerradopor = 'C_MASIVA'`.
6. Cuadratura (§5) y `VTA_ESTATUS.vta_strecauda` (§6.3).

**MODIFICAR** (la Z ya existe; D-05 — solo montos):

2. Localizar la Z por `FECHA+LOCAL+TERMINAL` (`vta_tiporeg='F8'`, `vta_secuencia=99`). Si no existe →
   error (`ORA-2001x`, "la Z no existe; no se puede MODIFICAR", D-06).
3. **No** borrar ni reinsertar: `UPDATE VTA_LIBVTA` de las columnas de concepto que vienen en el
   archivo (`vta_montobol`, `vta_montofac`, `vta_montoncr`, `vta_totalvta`, y las `VTA_*` que se
   informen); `UPDATE VTA_ZZZ` de las columnas de monto informadas (por `rec_techkey`).
4. Recalcular `vta_recaudacion`/`vta_revrecauda`, `rec_mtotrecauda`/`rec_mtotrevrecauda`, cuadratura y
   `vta_strecauda` como en INGRESAR.

> **PROPUESTA sobre "vacío = no cambia" en MODIFICAR:** el DET de MODIFICAR debe distinguir "no viene"
> de "viene 0". Opciones: (a) columna `det_*_nulo` por monto; (b) en `prc_inserta_linea`, para MODIFICAR
> guardar `NULL` cuando el campo viene vacío y montos solo cuando vienen; y `pr_graba_grupo` arma el
> UPDATE dinámico solo con las columnas no nulas. Es la parte más delicada del diseño; se detalla en
> `09_RIESGOS_Y_PENDIENTES.md`.

---

## 5. Cuadratura de Chile (rechazo por descuadre)

> **Implementado (v2 (15-12-2026)):** las 7 fórmulas son las del `VTA_PAINT_Z` CHI de **producción** (todas
> con signo `+`), fijas en `fn_diferencia_det` (Buscar) y `fn_diferencia_z` (Cargar), sin
> `REC_MDIFERENCIAZ` (es el resultado). Grupos en `../sql/FCDVT-1-carga-masiva-z-chi/FORMATO_CARGA_Z_CHI.md` §3.
> MODIFICAR se cuadra solo en Cargar (`ORA-20013`).

Chile no valida "suma de Y"; valida la **diferencia interna del Z** con las fórmulas de
`VTA_PAINT_Z`. AS-IS en `Módulo1.bas:4105` (`FuncMontoValidaZZZ`): 7 fórmulas `FuncValidaZZZ(1..7)`
sobre `LIBVTA`+`ZZZ`, resultado `x7 − x6 − x5 − x4 − x3 − x2 − x1` (`:4152`), guardado en
`ZZZ.rec_mdiferenciaz` (el valor anterior pasa a `rec_mprepclaro`, `Form19.frm:1454`).

**PROPUESTA:** reproducir las 7 fórmulas **en base** (dentro del package, o en una función
`fn_diferencia_z`) usando `vta_validadorzzz`/`vta_signo` de `VTA_PAINT_Z` CHI:

- **Buscar** (`prc_procesa`): si `fn_diferencia_z(grupo) <> 0` → grupo `ERROR` ("Z descuadrada por
  `<monto>`"). Tolerancia cero (D-11).
- **Cargar** (`pr_graba_grupo`): revalida la cuadratura y no graba el grupo si descuadra (DEC-023).
  Si cuadra, graba y escribe `rec_mdiferenciaz = 0` (y `rec_mprepclaro =` valor anterior).

**Riesgo a confirmar (D-11/ver `09`):** `FuncMontoValidaZZZ` en VB6 devuelve `"0"` si Oracle falla
(`Módulo1.bas:4153`). La versión en base debe **no** tragarse el error silenciosamente; si no puede
calcular, marca el grupo ERROR.

> Las fórmulas exactas (qué conceptos suma cada `vta_validadorzzz`) salen de `VTA_PAINT_Z` CHI
> (Q1/Q10 de `11_SELECTS_VERIFICACION.sql`). Hasta confirmar la lista de CHI, el patrón es el mismo que
> `Form19` usa hoy: 7 grupos `vta_validadorzzz` con su `vta_signo`.

---

## 6. Reglas de grabado columna a columna (Chile)

> **Implementado (v2 (15-12-2026)), distinto de la propuesta de abajo en:**
> - `vta_totalvta` = BOLETAS + N.CREDITO + FACTURA + N.DEBITO + GUIAS (fila 7 de Form19);
> - `vta_recaudacion` = `REC_PAGOKIOSCO` + `REC_MTICKETREGNOV` y `vta_revrecauda` = `REC_REVPAGOKIOSCO`
>   + `REC_MREVTICKETREGNOV` (decisión del usuario: igual que `Form19`, filas 58 + 96 y 59 + 97 del
>   `VTA_PAINT_Z` de producción);
> - `VTA_ZZZ` recibe los 80 conceptos `REC_*` y los totales de Form19: `REC_MTARJ`,
>   `REC_MTICKETRESTAURANT`, `REC_MTOTATRF`, `REC_MTOTALREVTRF`, `REC_MTELEFONIA`,
>   `REC_MRECAUDACIONES` = `REC_MTOTRECAUDA` y `REC_MREVRECAUDACION` = `REC_MTOTREVRECAUDA`
>   (`REC_MEFECTIVO` y `REC_MGIFTPERCORP` los calcula el trigger `TRG_VTA_ZZZ_I`).

Replican `Form19` (AS-IS en `02` §1.8-1.11). Los índices de grilla (58, 96, 97…) **no** se usan: se
calculan por `vta_cmp_asoc`/`vta_pop_up`.

### 6.1 `VTA_LIBVTA` (rama Chile de `GrabarTerceraZZZ`, `Form19.frm:553-642`)

| Columna | Valor |
|---|---|
| `vta_fecha`, `vta_fecha_venta` | fecha de la fila |
| `vta_local`, `vta_terminal` | de la fila |
| `vta_tiporeg`, `vta_secuencia` | `'F8'`, `99` |
| `vta_montobol`, `vta_montofac`, `vta_montoncr` | montos de los conceptos `VTA_MONTOBOL/VTA_MONTOFAC/VTA_MONTONCR` |
| `vta_totalvta` | total de venta (`det_total`) |
| `vta_numbol/vta_numfac/vta_numncr/vta_monbol_iva/…` | `0` |
| `vta_bolinicial`, `vta_bolfinal`, `vta_cantbol` | `boli` (de la Z anterior, 0 si no había), `NUM_BOLETA`, `bolfinal − boli + 1` |
| `vta_nrollo`, `vta_crepo_inicial`, `vta_crepo_final` | de la Z anterior (0 si no) / `CONT_REPOSICION` / `CONT_REPOSICION` |
| `vta_estado`, `vta_tipof8` | `'A'`, `'N'` |
| `vta_secuencia_srx`, `vta_hora` | `SECUENCIA`; `HORA` como HHMM |
| `vta_vendedor`, `vta_techkey` | `VENDEDOR`; `VTA_TEC_SEC.nextval` |
| `vta_mmontobolper/vta_mmontotkruc/vta_mmontondb/vta_mnetotkt` | `0` / `0` / `vta_montondb` (concepto `VTA_MMONTONDB`) / `0` |
| `vta_recaudacion`, `vta_revrecauda` | **Chile**: recaudaciones grupo 1 + grupo 2 (por `vta_cmp_asoc`, no `Grid1(58)/Grid1(96)`) |
| `VTA_MONTOGUIA` | concepto `VTA_MONTOGUIA` (solo Chile) |
| `vta_traspasado_por` | **PROPUESTA**: `'C_MASIVA'` (D-03) |

### 6.2 `VTA_ZZZ` (rama Chile de `GrabarCuartoZZZ`/`arma_query_rec`, `Form19.frm:1498-1557`)

- `rec_techkey`, `rec_fechaproceso`.
- Una columna por concepto con `pop_up` 0 o 3; si `vta_cmp_asoc` empieza con `VTA_` va a `VTA_LIBVTA`,
  si no, a `VTA_ZZZ`.
- **Duplicados de Chile**: `rec_mrecaudaciones → rec_mtotrecauda` y `rec_mrevrecaudacion →
  rec_mtotrevrecauda` (`Form19.frm:1511-1519`, `:1536-1541`). **PROPUESTA:** calcularlos en la carga,
  no pedirlos en el archivo.
- `REC_NVERSION` se graba sin `CDbl` (texto) (`Form19.frm:1531`) — replicar literal.

### 6.3 `VTA_TERMSTAT`, cuadratura y `VTA_ESTATUS`

- `VTA_TERMSTAT` −1 si no existe, nota `'CARGA MASIVA DE CIERRE Z - CARGA <n>'`, `ter_cerradopor =
  'C_MASIVA'` (reemplaza `'INGRESO MANUAL DE CIERRE'`/usuario de `Form19.frm:387-393`).
- Cuadratura: `UPDATE VTA_ZZZ SET rec_mprepclaro = rec_mdiferenciaz, rec_mdiferenciaz = <diferencia>`
  (`Form19.frm:1454`).
- `VTA_ESTATUS`: reproducir `VerificaCuadraturaREC` (`Form19.frm:1293`): comparar recaudación del Z
  con la del Libro de Ventas del local-día y `UPDATE vta_strecauda` (1 cuadra / 0 no). Usa el índice
  Chile `IND_VTA_LIBVTA_ALT_05` (`:1327`). Si no hay fila → `"NO"` (no se actualiza).

---

## 7. Decisión técnica de MODIFICAR (detalle de D-05)

| Alternativa | Cómo | Pros / contras |
|---|---|---|
| **A. UPDATE parcial** (recomendada) | Mantener el techkey; `UPDATE` de las columnas de monto informadas; recalcular totales/cuadratura | Respeta D-05 ("sin volver a cargar el cierre"); conserva el vínculo histórico del techkey |
| B. Reemplazo (delete+insert) | Igual que INGRESAR, con techkey nuevo | Simple, pero es "reemplazo", no "modificar": pierde el techkey y contradice el criterio 2 del ticket |

**PROPUESTA: A.** El DET de MODIFICAR guarda `NULL` en las columnas de monto no informadas (en vez de
0), y `pr_graba_grupo` arma el `UPDATE` dinámico solo con las columnas no nulas. La identificación
(HORA/SECUENCIA/NUM_BOLETA/VENDEDOR/CONT_REPOSICION) se conserva de la Z existente; si viene en el
archivo en una fila MODIFICAR, se ignora (D-05).

---

## 8. Marca `C_MASIVA` (D-03) y permiso 462 (D-12)

- **D-03:** grabar `'C_MASIVA'` en `VTA_TERMSTAT.ter_cerradopor` (columna existe) **y** en
  `VTA_LIBVTA.vta_traspasado_por` (`VARCHAR2(10)`, hoy vacía), para que el Informe por Conceptos de
  Compensación pueda filtrar. `VTA_TERMSTATY` no existe en Chile.
- **D-12:** permiso **462**. Script de menú espejo de `sql/FCDVT-14-carga-masiva-yz-faco/01_menu_ingreso_masivo_y.sql`, pero
  en tablas de Chile (`VTA_MENU`, `VTA_RELPERMEN` **sin** prefijo), con `mnu_codigo = 462` y descripción
  "Ingreso masivo de cierres Z". Los perfiles CHI que deben verlo salen de Q6 (perfiles con permiso 15).
- **La fila del menú solo se instala junto con el exe nuevo** (el exe anterior cae en el `Else` de
  `SubBuscarOpcionMenu` y revienta: ver `03` §7 y `07`).

---

## 9. Grants y sinónimos

Si el exe se conecta con un usuario distinto del dueño, espejo de `sql/FCDVT-14-carga-masiva-yz-faco/05_grants_sinonimos.sql`
(execute de los dos packages, select de las 3 tablas `VTA_CARGA_Z_*` y sinónimos). Para Chile las tablas
no llevan prefijo; bloques `EDITAR` con prefijo vacío, usuario y dueño.
