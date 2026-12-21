# FCDVT-1: formato del archivo de carga masiva de cierres Z (Falabella Chile)

Plantilla: [`plantilla_carga_Z_CHI.csv`](plantilla_carga_Z_CHI.csv). Índice: [`00_LEEME.md`](00_LEEME.md).

**Alcance:** ingreso (`TIPO_CARGA = INGRESAR`) y modificación (`MODIFICAR`) de cierres **Z** de
**Falabella Chile** (`Flg_Pais$ = "CHI"`, tablas sin prefijo). No hay Y.

> **v2 (15-12-2026): 93 columnas** (9 de identificación + 84 conceptos), tomadas del `VTA_PAINT_Z` CHI
> de **producción** (`../../Req-FCDVT-1-carga-masiva-z-chi/vta_paint_z_PROD_CHI_2026-12-15.csv`). La v1 (101 columnas,
> 92 conceptos del `VTA_PAINT_Z` de test) está en `anterior_2026-12-15/FORMATO_CARGA_Z_CHI.md`; un CSV
> de 101 columnas se rechaza en Buscar ("El encabezado no es el de la plantilla").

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
| Columnas | Las 93, siempre, en el orden de §2 |

## 2. Columnas

### 2.1 Identificación (columnas 1 a 9)

| # | Columna | INGRESAR | MODIFICAR | Uso al grabar |
|---|---|---|---|---|
| 1 | `FECHA` | Obligatoria | Obligatoria (ubica la Z) | `vta_fecha`, `vta_fecha_venta`, `rec_fechaproceso`, `ter_fecha` |
| 2 | `LOCAL` | Obligatoria | Obligatoria (ubica la Z) | `vta_local`, `ter_local` |
| 3 | `TERMINAL` | Obligatoria | Obligatoria (ubica la Z) | `vta_terminal`, `ter_terminal` |
| 4 | `HORA` | Obligatoria | Se ignora | `vta_hora` (HHMM) |
| 5 | `SECUENCIA` | Obligatoria | Se ignora | `vta_secuencia_srx` |
| 6 | `NUM_BOLETA` | Obligatoria | Se ignora | `vta_bolfinal` (y `vta_cantbol`) |
| 7 | `VENDEDOR` | Obligatoria | Se ignora | `vta_vendedor` (máx. 10 dígitos) |
| 8 | `CONT_REPOSICION` | Obligatoria | Se ignora | `vta_crepo_inicial` / `vta_crepo_final` |
| 9 | `TIPO_CARGA` | `INGRESAR` (reemplaza la Z) | `MODIFICAR` (cambia solo los montos informados) | — |

> En `MODIFICAR`, las columnas 4 a 8 se ignoran aunque vengan con valor (pueden ir vacías, v2): se
> conservan las de la Z existente. La Z se localiza por `FECHA + LOCAL + TERMINAL`.

### 2.2 Montos (columnas 10 a 93)

Encabezado técnico (`vta_cmp_asoc` de `VTA_PAINT_Z` CHI de producción con `pop_up = 0`, en orden
`vta_order_z`; es `PKG_F8_CARGA_MASIVA_Z.c_encabezado` sin las 9 de identificación):

```
VTA_MONTOBOL;VTA_MONTONCR;VTA_MONTOFAC;VTA_MONTONDB;REC_MTOTALGUIA;REC_MEFECTIVOPOS;REC_MCHKDIA;
REC_MCHKFECHA;REC_MTRANSBANK;REC_MAEXPRESS;REC_MSODIMAC;REC_MCMR;REC_MRECTERCERO;REC_MTREGALO;
REC_MTOTCONVENIO;REC_MGIFTGEXT;REC_MTOTFACXCOB;REC_MTDE;REC_MTICKETEDENRED;REC_MTICKETSODEXO;
REC_MGUIACANJEPUNTOS;REC_MDOTACIONES;REC_MRETIROS;REC_MATESORAMIENTO;REC_MABONOCMR;REC_MTOTSIF;
REC_MTOTEMPRESA;REC_MAVANCECMR;REC_MRECAUDACION;REC_MTRANSFERENCIA;REC_MREVERSATRANS;
REC_MRETIROTRANS;REC_MTRANSFERENCIAINT;REC_MREVERSATRANSINT;REC_MRETIROTRANSINT;REC_MATRFEFEC;
REC_MATRFCHK;REC_MATRFCMR;REC_MATRFCRE;REC_MATRFDEB;REC_MREVATRFEFEC;REC_MREVATRFCMR;
REC_MREVATRFCHK;REC_MTOTMISCELANEO;REC_MABONOTDE;REC_MREVABONOTDE;REC_MTRASPASOTDE;REC_PAGOKIOSCO;
REC_REVPAGOKIOSCO;REC_MSELLOSVRD;REC_MEMPRELACION;REC_MENTRADAS;REC_MMOVISTAR;REC_MENTEL;REC_MCLARO;
REC_MBLUETEL;REC_MWPLANNER;REC_MDEVTDENOVIOS;REC_MPATENTES;REC_MSERVICIOS;REC_MDONACIONESVUELTO;
REC_MREVEMPRELACION;REC_MREVENTRADAS;REC_MREVWPLANNER;REC_MREVDEVTDENOV;REC_MREVELITDENOV;
REC_MREVPATENTES;REC_MREVSERVICIOS;REC_MREVDONACVUELTO;REC_MCANJEPUNTOS;REC_MREVCANJEPUNTOS;
REC_MCANJEPUNTOSPESOS;REC_MREVCANJEPUNTOSPESOS;REC_RECTERCEROLINIO;REC_ECOM;REC_DEVRECTERCEROLINIO;
REC_MRECTERCEROCONNECT;REC_MCHKFALA;REC_MQUICKPAYCMR;REC_MQUICKPAYBCO;REC_MTICKETREGNOV;
REC_MREVTICKETREGNOV;REC_MTOTALPESO;REC_FPAY
```

| # | Columna | Glosa en Form19 | Grupo de cuadratura (§3) | Destino |
|---|---|---|---|---|
| 10 | `VTA_MONTOBOL` | BOLETAS | 1 | `VTA_LIBVTA` |
| 11 | `VTA_MONTONCR` | N.CREDITO | 1 | `VTA_LIBVTA` |
| 12 | `VTA_MONTOFAC` | FACTURA | 1 | `VTA_LIBVTA` |
| 13 | `VTA_MONTONDB` | N.DEBITO | 1 | `VTA_LIBVTA` |
| 14 | `REC_MTOTALGUIA` | GUIAS FACTURABLES | 1 | `VTA_ZZZ` |
| 15 | `REC_MEFECTIVOPOS` | EFECTIVO P.O.S | 7 | `VTA_ZZZ` |
| 16 | `REC_MCHKDIA` | CHEQUES AL DIA | 7 | `VTA_ZZZ` |
| 17 | `REC_MCHKFECHA` | CHEQUES A FECHA | 7 | `VTA_ZZZ` |
| 18 | `REC_MTRANSBANK` | TRANSBANK | 7 | `VTA_ZZZ` |
| 19 | `REC_MAEXPRESS` | 3CSI | 7 | `VTA_ZZZ` |
| 20 | `REC_MSODIMAC` | DEBITO | 7 | `VTA_ZZZ` |
| 21 | `REC_MCMR` | CMR | 7 | `VTA_ZZZ` |
| 22 | `REC_MRECTERCERO` | REC. TERCERO | 7 | `VTA_ZZZ` |
| 23 | `REC_MTREGALO` | GIFT CARD | 7 | `VTA_ZZZ` |
| 24 | `REC_MTOTCONVENIO` | GIFT CARD EMPRESA | 7 | `VTA_ZZZ` |
| 25 | `REC_MGIFTGEXT` | GIFT CARD EXT. | 7 | `VTA_ZZZ` |
| 26 | `REC_MTOTFACXCOB` | FACTURAS X COBRAR | 7 | `VTA_ZZZ` |
| 27 | `REC_MTDE` | TDE | 7 | `VTA_ZZZ` |
| 28 | `REC_MTICKETEDENRED` | EDENRED | 7 | `VTA_ZZZ` |
| 29 | `REC_MTICKETSODEXO` | SODEXO | 7 | `VTA_ZZZ` |
| 30 | `REC_MGUIACANJEPUNTOS` | GUIAS CANJE PUNTOS | 7 | `VTA_ZZZ` |
| 31 | `REC_MDOTACIONES` | DOTACIONES | 4 | `VTA_ZZZ` |
| 32 | `REC_MRETIROS` | RETIROS | — | `VTA_ZZZ` |
| 33 | `REC_MATESORAMIENTO` | ATESORAMIENTO | 4 | `VTA_ZZZ` |
| 34 | `REC_MABONOCMR` | PAGO CMR | 2 | `VTA_ZZZ` |
| 35 | `REC_MTOTSIF` | PAGO FACTURAS | 2 | `VTA_ZZZ` |
| 36 | `REC_MTOTEMPRESA` | PAGO GIFT CORP | 2 | `VTA_ZZZ` |
| 37 | `REC_MAVANCECMR` | AVANCE CMR | 2 | `VTA_ZZZ` |
| 38 | `REC_MRECAUDACION` | PAGO.CHEQUE FALABELLA. | — | `VTA_ZZZ` |
| 39 | `REC_MTRANSFERENCIA` | ENVIO DINERO NAC. WU. | 5 | `VTA_ZZZ` |
| 40 | `REC_MREVERSATRANS` | REV.ENV.DINERO NAC. WU. | 5 | `VTA_ZZZ` |
| 41 | `REC_MRETIROTRANS` | RETIRO DINERO NAC. WU. | 5 | `VTA_ZZZ` |
| 42 | `REC_MTRANSFERENCIAINT` | ENVIO DINERO INT.WU. | 5 | `VTA_ZZZ` |
| 43 | `REC_MREVERSATRANSINT` | REV.ENV.DINERO INT.WU. | 5 | `VTA_ZZZ` |
| 44 | `REC_MRETIROTRANSINT` | RETIRO DINERO INT.WU. | 5 | `VTA_ZZZ` |
| 45 | `REC_MATRFEFEC` | EFECTIVO | 6 | `VTA_ZZZ` |
| 46 | `REC_MATRFCHK` | CHEQUE | 6 | `VTA_ZZZ` |
| 47 | `REC_MATRFCMR` | CMR | 6 | `VTA_ZZZ` |
| 48 | `REC_MATRFCRE` | TRANSBANK | 6 | `VTA_ZZZ` |
| 49 | `REC_MATRFDEB` | DEBITO | 6 | `VTA_ZZZ` |
| 50 | `REC_MREVATRFEFEC` | EFECTIVO | 6 | `VTA_ZZZ` |
| 51 | `REC_MREVATRFCMR` | CMR | 6 | `VTA_ZZZ` |
| 52 | `REC_MREVATRFCHK` | TRANSBANK | 6 | `VTA_ZZZ` |
| 53 | `REC_MTOTMISCELANEO` | ECOMPAY | 6 | `VTA_ZZZ` |
| 54 | `REC_MABONOTDE` | ABONO TDE | — | `VTA_ZZZ` |
| 55 | `REC_MREVABONOTDE` | REVERSA ABONO TDE | — | `VTA_ZZZ` |
| 56 | `REC_MTRASPASOTDE` | TRASPASO TDE | — | `VTA_ZZZ` |
| 57 | `REC_PAGOKIOSCO` | PAGO KIOSCO | 2 | `VTA_ZZZ` |
| 58 | `REC_REVPAGOKIOSCO` | REV PAGO KIOSCO | 3 | `VTA_ZZZ` |
| 59 | `REC_MSELLOSVRD` | SELLOS VERDES | — | `VTA_ZZZ` |
| 60 | `REC_MEMPRELACION` | EMPRESAS RELACIONADAS | 3 | `VTA_ZZZ` |
| 61 | `REC_MENTRADAS` | ENTRADAS | 3 | `VTA_ZZZ` |
| 62 | `REC_MMOVISTAR` | MOVISTAR | 3 | `VTA_ZZZ` |
| 63 | `REC_MENTEL` | ENTEL | 3 | `VTA_ZZZ` |
| 64 | `REC_MCLARO` | CLARO | 3 | `VTA_ZZZ` |
| 65 | `REC_MBLUETEL` | BLUETEL | 3 | `VTA_ZZZ` |
| 66 | `REC_MWPLANNER` | NOVIOS W.PLANNER | 3 | `VTA_ZZZ` |
| 67 | `REC_MDEVTDENOVIOS` | DEV. TDE NOVIOS | 3 | `VTA_ZZZ` |
| 68 | `REC_MPATENTES` | PATENTES | 3 | `VTA_ZZZ` |
| 69 | `REC_MSERVICIOS` | SERVICIOS | 3 | `VTA_ZZZ` |
| 70 | `REC_MDONACIONESVUELTO` | DONACIONES POR VUELTO | 3 | `VTA_ZZZ` |
| 71 | `REC_MREVEMPRELACION` | EMPRESA RELACIONADAS | 3 | `VTA_ZZZ` |
| 72 | `REC_MREVENTRADAS` | ENTRADAS | 3 | `VTA_ZZZ` |
| 73 | `REC_MREVWPLANNER` | NOVIOS W.PLANNER | 3 | `VTA_ZZZ` |
| 74 | `REC_MREVDEVTDENOV` | DEV. TDE NOVIOS | 3 | `VTA_ZZZ` |
| 75 | `REC_MREVELITDENOV` | ELIM. TDE NOVIOS | 3 | `VTA_ZZZ` |
| 76 | `REC_MREVPATENTES` | PATENTES | 3 | `VTA_ZZZ` |
| 77 | `REC_MREVSERVICIOS` | SERVICIOS | 3 | `VTA_ZZZ` |
| 78 | `REC_MREVDONACVUELTO` | DONACIONES POR VUELTO | 3 | `VTA_ZZZ` |
| 79 | `REC_MCANJEPUNTOS` | CANJE DE PUNTOS | — | `VTA_ZZZ` |
| 80 | `REC_MREVCANJEPUNTOS` | REVERSA CANJE PUNTOS | — | `VTA_ZZZ` |
| 81 | `REC_MCANJEPUNTOSPESOS` | CAJ. PUNTOS MAS $$$ | — | `VTA_ZZZ` |
| 82 | `REC_MREVCANJEPUNTOSPESOS` | REV. PUNTOS  MAS $$$ | — | `VTA_ZZZ` |
| 83 | `REC_RECTERCEROLINIO` | REC. TERCERO LINIO | 7 | `VTA_ZZZ` |
| 84 | `REC_ECOM` | REC. TERCERO ECOMPAY | 7 | `VTA_ZZZ` |
| 85 | `REC_DEVRECTERCEROLINIO` | DEV. TERCERO LINIO | 7 | `VTA_ZZZ` |
| 86 | `REC_MRECTERCEROCONNECT` | REC. TERCERO CONNECT | 7 | `VTA_ZZZ` |
| 87 | `REC_MCHKFALA` | CHEQUES FALABELLA | — | `VTA_ZZZ` |
| 88 | `REC_MQUICKPAYCMR` | QUICKPAYCMR | 7 | `VTA_ZZZ` |
| 89 | `REC_MQUICKPAYBCO` | QUICKPAYDEBITO | 7 | `VTA_ZZZ` |
| 90 | `REC_MTICKETREGNOV` | TICKET REGALO NOVIOS | 3 | `VTA_ZZZ` |
| 91 | `REC_MREVTICKETREGNOV` | REV T. REGALO NOVIOS | 3 | `VTA_ZZZ` |
| 92 | `REC_MTOTALPESO` | AJUSTE LEY 20956 | — | `VTA_ZZZ` |
| 93 | `REC_FPAY` | FPAY | 7 | `VTA_ZZZ` |

Los conceptos con grupo "—" (`vta_validadorzzz = 0`) se graban, pero no entran en la cuadratura
(RETIROS, PAGO.CHEQUE FALABELLA., ABONO TDE, REVERSA ABONO TDE, TRASPASO TDE, SELLOS VERDES, CANJE DE PUNTOS, REVERSA CANJE PUNTOS, CAJ. PUNTOS MAS $$$, REV. PUNTOS  MAS $$$, CHEQUES FALABELLA, AJUSTE LEY 20956).

### 2.3 Lo que **no** va en el archivo

Los 9 "totales" de Form19 (`pop_up = 3`) no se piden: los calcula la carga igual que Form19 o el trigger.

| Total | Cálculo |
|---|---|
| `VTA_TOTALVTA` (TOTALES, `VTA_LIBVTA`) | BOLETAS + N.CREDITO + FACTURA + N.DEBITO + GUIAS FACTURABLES |
| `REC_MTARJ` | TRANSBANK + 3CSI |
| `REC_MTICKETRESTAURANT` | EDENRED + SODEXO |
| `REC_MTOTATRF` | EFECTIVO + CHEQUE + CMR + TRANSBANK + DEBITO |
| `REC_MTOTALREVTRF` | EFECTIVO + CMR + TRANSBANK |
| `REC_MTELEFONIA` | MOVISTAR + ENTEL + CLARO + BLUETEL |
| `REC_MRECAUDACIONES` | EMPRESAS RELACIONADAS + ENTRADAS + MOVISTAR + ENTEL + CLARO + BLUETEL + NOVIOS W.PLANNER + DEV. TDE NOVIOS + PATENTES + SERVICIOS + DONACIONES POR VUELTO |
| `REC_MTOTRECAUDA` | EMPRESAS RELACIONADAS + ENTRADAS + MOVISTAR + ENTEL + CLARO + BLUETEL + NOVIOS W.PLANNER + DEV. TDE NOVIOS + PATENTES + SERVICIOS + DONACIONES POR VUELTO |
| `REC_MREVRECAUDACION` | EMPRESA RELACIONADAS + ENTRADAS + NOVIOS W.PLANNER + DEV. TDE NOVIOS + ELIM. TDE NOVIOS + PATENTES + SERVICIOS + DONACIONES POR VUELTO |
| `REC_MTOTREVRECAUDA` | EMPRESA RELACIONADAS + ENTRADAS + NOVIOS W.PLANNER + DEV. TDE NOVIOS + ELIM. TDE NOVIOS + PATENTES + SERVICIOS + DONACIONES POR VUELTO |
| `REC_MEFECTIVO` (EFECTIVO) | Trigger `TRG_VTA_ZZZ_I`: EFECTIVO P.O.S − DOTACIONES − ATESORAMIENTO |

Además, en `VTA_LIBVTA`: `vta_recaudacion` = PAGO KIOSCO + TICKET REGALO NOVIOS y
`vta_revrecauda` = REV PAGO KIOSCO + REV T. REGALO NOVIOS (filas 58 + 96 y 59 + 97 de la grilla
de Form19, `GrabarTerceraZZZ`). `REC_MDIFERENCIAZ` (VALIDACION ZZZ) es el resultado de la cuadratura.

## 3. Cuadratura (rechazo por descuadre)

La carga calcula la diferencia con las 7 fórmulas de `vta_validadorzzz` (como `FuncMontoValidaZZZ`
de `Módulo1.bas`; en producción todos los signos son `+`):

```
diferencia = x7 - x6 - x5 - x4 - x3 - x2 - x1
  x1 (venta) = BOLETAS, N.CREDITO, FACTURA, N.DEBITO, GUIAS FACTURABLES
  x2 (recaudación (pagos)) = PAGO CMR, PAGO FACTURAS, PAGO GIFT CORP, AVANCE CMR, PAGO KIOSCO
  x3 (recaudación de terceros y reversas) = REV PAGO KIOSCO, EMPRESAS RELACIONADAS, ENTRADAS, MOVISTAR, ENTEL, CLARO, BLUETEL, NOVIOS W.PLANNER, DEV. TDE NOVIOS, PATENTES, SERVICIOS, DONACIONES POR VUELTO, EMPRESA RELACIONADAS, ENTRADAS, NOVIOS W.PLANNER, DEV. TDE NOVIOS, ELIM. TDE NOVIOS, PATENTES, SERVICIOS, DONACIONES POR VUELTO, TICKET REGALO NOVIOS, REV T. REGALO NOVIOS
  x4 (otras operaciones) = DOTACIONES, ATESORAMIENTO
  x5 (envío de dinero) = ENVIO DINERO NAC. WU., REV.ENV.DINERO NAC. WU., RETIRO DINERO NAC. WU., ENVIO DINERO INT.WU., REV.ENV.DINERO INT.WU., RETIRO DINERO INT.WU.
  x6 (activación gift / ECOMPAY) = EFECTIVO, CHEQUE, CMR, TRANSBANK, DEBITO, EFECTIVO, CMR, TRANSBANK, ECOMPAY
  x7 (formas de pago) = EFECTIVO P.O.S, CHEQUES AL DIA, CHEQUES A FECHA, TRANSBANK, 3CSI, DEBITO, CMR, REC. TERCERO, GIFT CARD, GIFT CARD EMPRESA, GIFT CARD EXT., FACTURAS X COBRAR, TDE, EDENRED, SODEXO, GUIAS CANJE PUNTOS, REC. TERCERO LINIO, REC. TERCERO ECOMPAY, DEV. TERCERO LINIO, REC. TERCERO CONNECT, QUICKPAYCMR, QUICKPAYDEBITO, FPAY
```

- **INGRESAR:** se cuadra en **Buscar**. Un grupo con diferencia ≠ 0 queda `ERROR` y **no** se graba
  (DEC-023). Cargar vuelve a calcularla sobre lo grabado.
- **MODIFICAR (v2):** Buscar no cuadra la fila (trae solo los montos que cambian; mensaje "MODIFICAR:
  la cuadratura se valida al Cargar"). **Cargar** aplica los cambios y rechaza la Z si queda
  descuadrada (`ORA-20013`), sin grabar nada.

## 4. Ejemplo

`plantilla_carga_Z_CHI.csv` trae el encabezado de 93 columnas y 1 fila de ejemplo con montos en 0
(una Z "cuadrada": diferencia 0, lista para grabar). Cambiar `FECHA` por una anterior a hoy y
`LOCAL`/`TERMINAL` por un terminal vigente (ver `00_prechecks.sql`).

## 5. Validaciones de la carga (por fila)

1. Número de campos = 93 y encabezado idéntico al de §2 (se tolera un `;` final).
2. `TIPO_CARGA` = `INGRESAR` o `MODIFICAR`.
3. `FECHA` válida y anterior a hoy; `LOCAL` y `TERMINAL` enteros. En `INGRESAR`, además, `HORA` `HH:MM`
   y `SECUENCIA`, `NUM_BOLETA`, `VENDEDOR` y `CONT_REPOSICION` enteros.
4. Montos enteros de hasta 12 dígitos.
5. Local/terminal vigente a la `FECHA` (`VTA_TERMINALES`).
6. Z duplicada en el archivo (mismo `FECHA + LOCAL + TERMINAL`) → rechazo.
7. Cuadratura (§3) → rechazo de la fila descuadrada (`INGRESAR`).

En Cargar se revalida, además, que la Z no esté cerrada (`VTA_TERMSTAT.ter_estado` 1/2) y, para
MODIFICAR, que la Z exista y que quede cuadrada.
