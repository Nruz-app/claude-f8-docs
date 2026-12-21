# FCDVT-1: formato del archivo de carga masiva de cierres Z (Falabella Chile)

Plantilla: [`plantilla_carga_Z_CHI.csv`](plantilla_carga_Z_CHI.csv). Índice: [`00_LEEME.md`](00_LEEME.md).

**Alcance:** ingreso (`TIPO_CARGA = INGRESAR`) y modificación (`MODIFICAR`) de cierres **Z** de
**Falabella Chile** (`Flg_Pais$ = "CHI"`, tablas sin prefijo). No hay Y.

## 1. Reglas del archivo

| Regla | Valor |
|---|---|
| Tipo | Texto CSV |
| Separador | `;` (el de Excel en español al "Guardar como CSV (delimitado por comas)") |
| Codificación | ANSI / Windows-1252, contenido solo ASCII |
| Fin de línea | CRLF |
| Encabezado | Obligatorio en la línea 1, con los nombres exactos de §2. Se compara sin distinguir mayúsculas |
| Filas | Una fila por Z. Las filas en blanco se ignoran |
| Fecha | `dd-mm-yyyy`, anterior a hoy |
| Hora | `HH:MM` (24 h) |
| Montos | Enteros, sin separador de miles; negativos con `-`. **INGRESAR:** vacío = 0. **MODIFICAR:** vacío = no cambia |
| Columnas | Las 101, siempre, en el orden de §2 |

## 2. Columnas

### 2.1 Identificación (columnas 1 a 9)

| # | Columna | Obligatoria (INGRESAR) | Uso al grabar |
|---|---|---|---|
| 1 | `FECHA` | Sí | `vta_fecha`, `vta_fecha_venta`, `rec_fechaproceso`, `ter_fecha` |
| 2 | `LOCAL` | Sí | `vta_local`, `ter_local` |
| 3 | `TERMINAL` | Sí | `vta_terminal`, `ter_terminal` |
| 4 | `HORA` | Sí | `vta_hora` (HHMM) |
| 5 | `SECUENCIA` | Sí | `vta_secuencia_srx` |
| 6 | `NUM_BOLETA` | Sí | `vta_bolfinal` (y `vta_cantbol`) |
| 7 | `VENDEDOR` | Sí | `vta_vendedor` (máx. 10 dígitos) |
| 8 | `CONT_REPOSICION` | Sí | `vta_crepo_inicial` / `vta_crepo_final` |
| 9 | `TIPO_CARGA` | Sí | `INGRESAR` (reemplaza la Z) o `MODIFICAR` (cambia solo montos informados) |

> En `MODIFICAR`, las columnas 4-8 (identificación) se ignoran aunque vengan con valor: se conservan
> de la Z existente. La Z se localiza por `FECHA + LOCAL + TERMINAL`.

### 2.2 Montos (columnas 10 a 101)

Encabezado técnico (orden `vta_paint_z.vta_order_z` de CHI, solo `pop_up = 0`):

```
VTA_MONTOBOL;VTA_MONTONCR;VTA_MONTOFAC;VTA_MONTONDB;REC_MTOTALGUIA;REC_MEFECTIVOPOS;REC_MCHKDIA;
REC_MCHKFECHA;REC_MTRANSBANK;REC_MAEXPRESS;REC_MSODIMAC;REC_MCMR;REC_MCHKFALA;REC_MTREGALO;
REC_MTOTCONVENIO;REC_MGIFTGEXT;REC_MTOTFACXCOB;REC_MTDE;REC_MTICKETRESTAURANT;REC_MTICKETEDENRED;
REC_MTICKETSODEXO;REC_MGUIACANJEPUNTOS;REC_MDOTACIONES;REC_MRETIROS;REC_MATESORAMIENTO;REC_MABONOCMR;
REC_MTOTSIF;REC_MPAGOGIFTCORP;REC_MTOTPAGOBANCO;REC_MRECAUDACION;REC_MAVANCECMR;
REC_MTRANSFERENCIA;REC_MREVERSATRANS;REC_MRETIROTRANS;REC_MTRANSFERENCIAINT;REC_MREVERSATRANSINT;
REC_MRETIROTRANSINT;REC_MATRFEFEC;REC_MATRFCHK;REC_MATRFCMR;REC_MATRFCRE;REC_MATRFDEB;REC_MTOTALREVTRF;
REC_MREVATRFEFEC;REC_MREVATRFCMR;REC_MREVATRFCHK;REC_MREVABONOTDE;REC_MABONOTDE;
REC_MTRASPASOTDE;REC_MSELLOSVRD;REC_MEMPRELACION;REC_MENTRADAS;REC_MMOVISTAR;REC_MENTEL;REC_MCLARO;
REC_MBLUETEL;REC_MWPLANNER;REC_MDEVTDENOVIOS;REC_MPATENTES;REC_MSERVICIOS;REC_MDONACIONESVUELTO;
REC_MREVEMPRELACION;REC_MREVENTRADAS;REC_MREVWPLANNER;REC_MREVDEVTDENOV;REC_MREVELITDENOV;
REC_MREVPATENTES;REC_MREVSERVICIOS;REC_MREVDONACVUELTO;REC_MCANJEPUNTOS;REC_MREVCANJEPUNTOS;
REC_MCANJEPUNTOSPESOS;REC_MREVCANJEPUNTOSPESOS;REC_MRECTERCERO;REC_RECTERCEROLINIO;REC_ECOM;
REC_DEVRECTERCEROLINIO;REC_MRECTERCEROCONNECT;REC_MTICKETREGNOV;REC_MREVTICKETREGNOV;REC_MQUICKPAYCMR;
REC_MQUICKPAYBCO;REC_MTOTALPESO;REC_FPAY;REC_APP;REC_JVALDEZ;REC_FAZZIL;REC_RAPPI;REC_PEDIDOSYA;
REC_SODEXO;REC_UBEREATS;REC_CORNERSHOP
```

Los conceptos cuyo destino empieza con `VTA_` van a `VTA_LIBVTA`; el resto a `VTA_ZZZ`. Los 9
"totales" (`pop_up = 3`: `VTA_TOTALVTA`, `REC_MEFECTIVO`, `REC_MTARJ`, `REC_MTOTATRF`,
`REC_MRECAUDACIONES`, `REC_MTELEFONIA`, `REC_MRECARGATEL`, `REC_MRECARGATV`, `REC_MREVRECAUDACION`)
**no** se piden: los calcula la carga o el trigger `TRG_VTA_ZZZ_I`.

## 3. Cuadratura (rechazo por descuadre)

La carga calcula la diferencia con las 7 fórmulas de `vta_validadorzzz` (como `FuncMontoValidaZZZ`
de `Módulo1.bas`):

```
diferencia = x7 - x6 - x5 - x4 - x3 - x2 - x1
  x1 (venta)          = BOLETAS + N.CREDITO + FACTURA + N.DEBITO
  x2 (recaudación)    = PAGO CMR + PAGO FACTURAS + AVANCE CMR
  x3 (recaudación)    = EMPRESAS RELAC. + ENTRADAS + TELEFONÍA + … + sus reversas
  x4 (otras op.)      = DOTACIONES + ATESORAMIENTO
  x5 (envío dinero)   = ENVÍO/RETIRO/REV. DINERO NAC. e INT.
  x6 (activación gift)= ACTIV. GIFT + sus reversas
  x7 (formas de pago) = EFECTIVO P.O.S + CHEQUES + TARJETAS + … + APP/DELIVERY
```

Un grupo cuya diferencia ≠ 0 queda `ERROR` y **no** se graba (DEC-023).

## 4. Ejemplo

`plantilla_carga_Z_CHI.csv` trae el encabezado de 101 columnas y 1 fila de ejemplo con montos en 0
(una Z "cuadrada": diferencia 0, lista para grabar). Cambiar `FECHA` por una anterior a hoy y
`LOCAL`/`TERMINAL` por un terminal vigente (ver `00_prechecks.sql`).

## 5. Validaciones de la carga (por fila)

1. Número de campos = 101 y encabezado idéntico al de §2 (se tolera un `;` final).
2. `FECHA` válida y anterior a hoy; `HORA` `HH:MM`; enteros.
3. Local/terminal vigente a la `FECHA` (`VTA_TERMINALES`).
4. Z duplicada en el archivo (mismo `FECHA+LOCAL+TERMINAL`) → rechazo.
5. `TIPO_CARGA` = `INGRESAR` o `MODIFICAR`.
6. Cuadratura (§3) → rechazo de la fila descuadrada.

En Cargar se revalida, además, que la Z no esté cerrada (`VTA_TERMSTAT.ter_estado` 1/2) y, para
MODIFICAR, que la Z exista.
