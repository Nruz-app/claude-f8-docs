# FCDVT-1 — Estado actual del código (AS-IS verificado)

Todo lo de este documento se leyó en el fuente vivo:
`C:\FALABELLA\F8\FTEPROD\Form19.frm`, `Módulo1.bas`, `Modulo2.bas`, `Form19_2.frm`,
`Form174.frm`, `Form175.frm`. Los números de línea son de **ese** árbol (el `FTEPROD\FTEPROD\`
duplicado no se debe usar).

---

## 1. Ingreso manual de una Z — `Form19.frm`

Pantalla de “Ingreso de Cierres de Terminal”. Es el **equivalente funcional** que la carga masiva tiene
que reproducir. Secuencia real:

### 1.1 `Command1_Click` (:820) — botón Aceptar

```
Oklt = 0                          -> "Relacion Local /Terminal no existe"     (:822)
Est_TermStat(...) = False         -> terminal cerrado, sale                    (:827)
Grid0(4,1) = ""                   -> "Debe Indicar Hora"                      (:833)
Grid0(5,1) = ""                   -> "Debe Indicar Secuencia"                 (:837)
Grid0(6,1) = ""                   -> "Debe Indicar N° de Boleta"              (:841)
Grid0(7,1) = ""                   -> "Debe Indicar Vendedor"                  (:845)
Grid0(8,1) = ""                   -> "Debe Indicar Contador de Reposicion"    (:849)
MsgBox "¿Esta seguro de Incorporar el Nuevo cierre…"                  (:854-857)
  PAIS$ = "SOUY" -> GrabaZZZSouy | "SOAR" -> GrabaZZZSoar | resto -> GrabaZZZ (:860-866)
```

`Grid0` es la identificación del cierre: fila 2 = local, 3 = terminal, 4 = hora (`hh:mm`),
5 = secuencia, 6 = N° boleta, 7 = vendedor, 8 = contador de reposición.

> Detalle conocido: `vcierrey` se declara **solo localmente** en `Command1_Click` (`:821`), así que dentro
> de `GrabaZZZ`/`GrabaYprima` es una variable implícita vacía. Por eso
> `Func_Eliminar_TermStatY(..., vcierrey)` (`:395`) no filtra por `ter_cierrey`. Afecta solo a
> FACO/SFCL/HTPE (Chile no llama esa función), pero **no “arreglar” sin pedido** (AGENTS.md).

### 1.2 `Oklt` (:268) — existe el terminal

- Chile y la mayoría: `vta_<pfx>terminales` con `ter_local` y `ter_terminal`, y
  `(ter_fechabaja >= fecha or ter_fechabaja is null)`.
- Excepción MAPE/MPAM/SPOR: `vta_<pfx>relvendedor`.

### 1.3 `Est_TermStat` (`Modulo2.bas:1347`)

`select ter_estado from vta_<pfx>termstat where ter_fecha / ter_terminal / ter_local`.
Si `ter_estado` es `1` o `2` → mensaje “se encuentra cerrado para el día … No puede realizar esta
operación.” y **no se graba**. `-1` (creado por ingreso manual) **sí** permite volver a grabar.
Si no hay fila del día, `estado` queda vacío y **se permite** la operación.

### 1.4 `GrabaZZZ` (:371) — la grabación

```
LeeZactual(boli, nrollo, repini, recuada, revrecauda)        :380
qbol = Grid0(6,1) - boli + 1                                  :381
tk   = GrabarPrimeraZZZ(...)                                  :382   (VTA_TEC_SEC.nextval)
GrabarSegundaZZZ                                              :384   (DELETE LIBVTA)
GrabarTerceraZZZ(boli, nrollo, qbol, tk, recuada, revrecuada)  :385   (INSERT LIBVTA)
GrabarCuartoZZZ(tk)                                           :386   (INSERT ZZZ)
  si Chile: FuncExisteEst_TermStatY(...) = False ->
            Grabar_termstat(local, terminal, fecha, -1, "INGRESO MANUAL DE CIERRE", LOGINUSER)  :387-393
  cuadratura Chile: GB_validador_grabar = FuncMontoValidaZZZ(...)
                    GrabarValidadorZZZ(tk, GB_validador_grabar)   (NO bloquea)               :399-402
  MsgBox "Exito en la grabación del Z"                                                        :421
```

Cada paso es un `INSERT/DELETE` directo sobre `ADODB.Recordset` **sin transacción**: si falla el paso 4,
la `LIBVTA` ya quedó grabada y la `ZZZ` no.

### 1.5 `LeeZactual` (:299) — lo que “arrastra” la Z

```
select decode(vta_bolinicial,null,0,vta_bolinicial),
       decode(vta_nrollo,null,0,vta_nrollo),
       decode(vta_crepo_inicial,null,0,vta_crepo_inicial)
       [, nvl(vta_recaudacion,0), nvl(vta_revrecauda,0)]   -- solo "" / CHI / CMCL
from   vta_<pfx>libvta
where  vta_tiporeg = 'F8' and vta_fecha_venta = :fecha
and    vta_local = :local and vta_terminal = :terminal and vta_secuencia = 99
```

**Solo busca la Z del mismo día** (la que se va a reemplazar). Si el terminal no tiene Z ese día,
`boli = nrollo = repini = 0` y `vta_cantbol = bolfinal + 1`. No busca el último Z histórico.

### 1.6 `GrabarPrimeraZZZ` (:344) — techkey

Chile (`""`, `CHI`, `PER`, `SOPE`, `SPOR`, `MAPE`, `MPAM`) usa **`VTA_TEC_SEC.nextval`**;
el resto, `SEQ_VTA_<pfx>TEC` (`:353`).

### 1.7 `GrabarSegundaZZZ` (:788) — borra la Z anterior

```
delete vta_<pfx>libvta
where  vta_fecha_venta = :fecha
and    vta_tiporeg in ('F8' [, 'Y' si el prefijo no es ""])   :799-804
and    vta_local = :local and vta_terminal = :terminal
```

**No borra la fila de `ZZZ`** del cierre reemplazado → queda huérfana (hallazgo a corregir en la carga).

### 1.8 `GrabarTerceraZZZ` (:479) — INSERT `LIBVTA`

Rama Chile (segunda mitad del `If Flg_Pais$ = "FACO" Or Flg_Pais$ = "KFCL"`, `:553-642`):

| Columna | Valor |
|---|---|
| `vta_fecha`, `vta_fecha_venta` | fecha del cierre |
| `vta_local`, `vta_terminal` | de la pantalla |
| `vta_tiporeg`, `vta_secuencia` | `'F8'`, `99` |
| `vta_montobol`, `vta_montofac`, `vta_montoncr` | montos de `Grid1` (boleta/factura/N.Crédito) — conceptos `VTA_MONTOBOL`, `VTA_MONTOFAC`, `VTA_MONTONCR` |
| `vta_totalvta` | total de venta |
| `vta_numbol`, `vta_numfac`, `vta_numncr`, `vta_monbol_iva`, … | `0` |
| `vta_bolinicial`, `vta_bolfinal`, `vta_cantbol` | `boli`, N° boleta, `qbol` |
| `vta_nrollo`, `vta_crepo_inicial`, `vta_crepo_final` | `nrollo`, contador reposición (doble) |
| `vta_estado`, `vta_tipof8` | `'A'`, `'N'` |
| `vta_secuencia_srx`, `vta_hora` | secuencia; hora `hhmm` (concatenación `Mid(4,1,2)+Mid(4,4,2)`, `:484`) |
| `vta_vendedor`, `vta_techkey` | vendedor; `tk` |
| `vta_mmontobolper`, `vta_mmontotkruc`, `vta_mmontondb`, `vta_mnetotkt` | montos fijos / `0` / `vta_montondb` |
| `vta_recaudacion`, `vta_revrecauda` | **Chile**: `Grid1(58)+Grid1(96)` y `Grid1(59)+Grid1(97)` (`:628-632`) |
| `VTA_MONTOGUIA` | **Chile**: `Grid1(6)` (`:637-639`) |
| `vta_traspasado_por` | **no se graba** (queda vacía) |

Al final, para Chile (`:650-654`): `VerificaCuadraturaREC(fecha, local)`; si devuelve `"NO"` la función
devuelve `False` (no se muestra el “Éxito”), pero **el INSERT ya se hizo**.

### 1.9 `GrabarCuartoZZZ` (:1423) → `arma_query_rec` (:1498) — INSERT `ZZZ`

Construye el `INSERT` recorriendo `Grid1` (una fila por concepto de `VTA_PAINT_Z`):

- Cabecera: `rec_techkey`, `rec_fechaproceso`.
- Solo filas con `vta_pop_up` **0 o 3**.
- Si `vta_cmp_asoc` **no** empieza con `VTA_` → columna de `ZZZ` con el monto; si empieza con `VTA_` →
  se graba en `LIBVTA` (no en `ZZZ`).
- Chile agrega un **duplicado**: `REC_MRECAUDACIONES` → también `rec_mtotrecauda`, y
  `REC_MREVRECAUDACION` → también `rec_mtotrevrecauda` (`:1511-1519`, `:1536-1541`).
- `REC_NVERSION` se graba sin `CDbl` (texto) (`:1531`).

### 1.10 `GrabarValidadorZZZ` (:1454) — cuadratura (no bloquea)

```
update vta_<pfx>zzz z
set    z.rec_mprepclaro = z.rec_mdiferenciaz,
       z.rec_mdiferenciaz = :montovalidador
where  z.rec_techkey = :tk
```

El monto sale de `FuncMontoValidaZZZ` (`Módulo1.bas:4105`): 7 fórmulas `FuncValidaZZZ(1..7)` sobre
`LIBVTA`+`ZZZ`, y el resultado es **`x7 − x6 − x5 − x4 − x3 − x2 − x1`** (`:4152`). Si hay error de
Oracle devuelve `"0"` (se pierde la diferencia en silencio).

### 1.11 `VerificaCuadraturaREC` (:1293) — estado de recaudación del local

```
select fechaventa, vta_local,
       case ( sum(F8/99 → vta_recaudacion) - sum(LV → vta_recaudacion)
            + sum(F8/99 → vta_revrecauda) - sum(LV → vta_revrecauda) )
         when 0 then 1 else 0 end
from   vta_<pfx>libvta t, vta_<pfx>locales l
where  t.vta_fecha_venta = :fecha and t.vta_local = l.vta_cod_local and t.vta_local = :local
group by vta_fecha_venta, vta_local
```
Usa el hint `/*+ index(t IND_VTA_<pfx>LIBVTA_ALT_05) */` (`:1327`) y luego
`update vta_<pfx>estatus set vta_strecauda = :estado where vta_stfecha = :fecha and vta_stlocal = :local`
(`:1371`). Si el `select` no trae filas → `"NO"`.

> **Ojo:** el nombre de la columna y del índice son Chile-específicos
> (`IND_VTA_LIBVTA_ALT_05`), y la función asume que existen `vta_locales` y `vta_estatus`. En Chile sí.

### 1.12 `SubDefineDetalleMonto` (:1616) — la grilla de conceptos

```
select z.vtaglosa_z, z.vta_cmp_asoc, decode(z.VTA_POP_UP,null,0,z.VTA_POP_UP) as pop_up
from   vta_paint_z z
where  z.vta_localiz = '" & IIf(Trim(Flg_Pais$)="", "CHI", Flg_Pais$) & "'    :1634
order by z.vta_order_z
```
Para SOAR/SOUY filtra por `PAIS$`. Precarga cada monto con `FuncValorDelCampo` (`:1695`), que suma
`LIBVTA`+`ZZZ` del terminal-día (`vta_tiporeg` F8 o Y) y `vta_estado='A'`.

**Conclusión para el diseño:** la lista de columnas de la plantilla de Chile **es** la lista de
`VTA_PAINT_Z` con `vta_localiz='CHI'` ordenada por `vta_order_z`; no es la lista del DF (ver `09` §1).

---

## 2. `Form19_2` — el otro ingreso de Z (variante ZLV)

`Form19_2.frm` es la variante que se abre desde el submenú `ZLV` del botón Z (hoy visible solo para
MAPE/MPAM/SPOR). Usa `Type_Ingreso_Z` (`'F8'` o `'F8L'`) en el `DELETE` (`:620-625`) y **escribe un
log**: `INSERT INTO VTA_LOG_ING_ZLV` con `vta_fecha_venta, vta_tiporeg, vta_local, vta_terminal,
vta_secuencia, vta_vendedor, VTA_FECHAMOD, VTA_MODIFICADOPOR, VTA_ACCION, VTA_NUMDOC, VTA_LOCALIZ`
(`:628-644`).

Es la única referencia de log de Z que existe para Chile → decisión **D-08/D-09** en
`01_ALCANCE_Y_REGLAS_NEGOCIO.md` §5: la propuesta es **no** reutilizarla.

---

## 3. Lo reutilizable de FCDVT-14 (`Form174`/`Form175`) — y por qué

`Form174` “Ingreso de Cierres de Terminal Y Masivo” ya resuelve Buscar/validar/Cargar/log y **su código
ya está preparado para Chile**:

| Pieza | Línea | Qué hace | Sirve para Chile |
|---|---|---|---|
| `Command1_Click` (Buscar) | `:217` | pide el CSV y llama `CargaGrillaCsv` | Sí |
| `CargaGrillaCsv` | `:727` | lee el archivo, `prc_inicia` → `prc_inserta_linea` por línea → `prc_procesa` → `LlenaGrillaResumen` | Sí (cambiando el package) |
| `LlenaGrillaResumen` | `:970` | lee `VTA_<pfx>CARGA_YZ_RES` y pinta por estado | Sí |
| `Command4_Click` (Cargar) | `:1047` | `PKG_F8_GRABA_MASIVA_YZ.prc_graba`, commit por grupo | Sí (cambiando el package) |
| `Grid1_Click` | `:1029` | abre `Form175.MuestraLog(carga, fecha, local, terminal, estado, mensaje)` | Sí |
| `PrefijoCargaYZ` | `:871` | `UCase(IIf(Flg_Pais$ = "CHI", "", Flg_Pais$))` | **Sí, tal cual** |
| `PaqueteCargaYZ` / `PaqueteGrabaYZ` | `:877`, `:886` | eligen package por país (`_SFCL` o el de FACO) | Sí (agregando rama `CHI`) |
| `EncabezadoCsvY` | `:261` | encabezado fijo de 56 columnas de FACO | **No** (Chile necesita el dinámico) |
| `EncabezadoBase` | `:895` | `select <pkg>.fn_encabezado(pais) from dual` — encabezado desde la base | **Sí**, es el patrón de SFCL |
| `GlosaPaintZ` | `:917` | glosa de `VTA_PAINT_Z` para una columna | Sí |
| `Command2_Click` (Exportar Excel) | `:334` | plantilla `.xlsx` con hojas Carga / Instrucciones / Listas | Sí, adaptando conceptos |
| `Form175.MuestraLog` | `Form175:156` | log del grupo desde `VTA_<pfx>CARGA_YZ_LOG` + `_DET` | **Sí, sin cambios** (ya usa `PrefijoCargaYZ()`, `:257`) |

Lo que **no** sirve tal cual:

- `Form174` es **Y/Z**: su encabezado tiene `NRO_Y` y `TIPO` (`Y`/`Z`), la grilla muestra `res_cant_y`,
  `res_total_y`, y el aviso de Cargar habla de Y. Chile solo tiene Z.
- El package de FACO tiene las 45 columnas de concepto de FACO; las de Chile son otras.

**Recomendación:** pantalla nueva para Chile (`Form177`, propuesta) copiando la arquitectura de
`Form174`, reutilizando `Form175` como log, y packages nuevos (ver `04` y `07`). Alternativa
(más barata pero más riesgosa): ramas `CHI` dentro de `Form174`.

---

## 4. Diferencias de `Form19` entre Chile y los países con Y (para no copiar reglas ajenas)

| Regla | Chile | SFCL / FACO / HTPE |
|---|---|---|
| `DELETE` de Y al grabar Z | No | Sí (`:802`) |
| `Func_Eliminar_TermStatY` | No se llama | Sí (`:394-397`, con el bug de `vcierrey`) |
| Descuadre bloquea | **No** | SFCL sí (`:404-409`, mensaje “Z descuadrada”) |
| Y1 automática | No | SFCL sí (`GrabaYprima`, `:414-419`) |
| `vta_recaudacion` / `vta_revrecauda` en `LIBVTA` | Sí | No |
| `VTA_MONTOGUIA` | Sí | Solo SFCL |
| `rec_mtotrecauda` / `rec_mtotrevrecauda` en `ZZZ` | Sí | No |
| Secuencia | `VTA_TEC_SEC` | `SEQ_VTA_<pfx>TEC` |
| `VTA_ESTATUS.vta_strecauda` | Sí | No |
