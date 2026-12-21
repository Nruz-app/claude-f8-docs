# FCDVT-1: archivos de prueba de Cargar (Form174) — Falabella Chile (CHI)

CSV listos para **Buscar** y **Cargar** en `Form174` ("Ingreso Z Masivo", submenú `INGZMA` del botón Z),
el equivalente para Chile de `sql/FCDVT-10-carga-masiva-yz-sfcl/pruebas_cargar/`.

- **Formato (v2, 15-12-2026):** el de `../FORMATO_CARGA_Z_CHI.md`: **93 columnas** (9 de identificación +
  84 conceptos del `VTA_PAINT_Z` CHI de producción), separador `;`, ASCII y CRLF. Sin `NRO_Y` ni `TIPO`
  (Chile es solo Z). Los montos de cada caso son los mismos de la v1 (101 columnas, en
  `../anterior_2026-12-15/pruebas_cargar/`); solo cambió el formato.
- **Encabezado:** fijo = `PKG_F8_CARGA_MASIVA_Z.c_encabezado` (idéntico a `encabezado.txt`).
  `paint_z_chi.csv` es el `VTA_PAINT_Z` CHI de **producción** (100 filas, `FILA` = `vta_order_z`); de ahí
  salen las glosas y los grupos de la cuadratura.
- **Datos:** local **9001**, fecha **21-11-2026** (sin Z previas en test; cualquier terminal está libre).
  Terminales: T1, T2, T10, T12, T19, T20, T21, T40, T100, T501.
- **Cuadratura:** las 7 fórmulas de `vta_validadorzzz` (`diferencia = x7 − x6 − x5 − x4 − x3 − x2 − x1`).
  Una Z "cuadrada" usa `VTA_MONTOBOL = REC_MEFECTIVOPOS` (mismo monto → diferencia 0).
- **MODIFICAR está habilitado** (a diferencia de FACO/SFCL): cambia solo los montos informados.

## Antes de empezar

1. `../traspaso_test/TRASPASO_TEST_FCDVT-1_v2.sql` ejecutado en test (o `INSTALAR.sql` en una base
   nueva): `PKG_F8_CARGA_MASIVA_Z` y `PKG_F8_GRABA_MASIVA_Z` en **VALID** y `VTA_PAINT_Z` CHI = producción.
2. Exe compilado con `Form174`, `Form175` y `MDIForm1` de FCDVT-1 (permiso 462).
3. `01_menu_ingreso_masivo_z.sql` ejecutado y un usuario de Chile con el permiso 462.
4. Entrar a F8 con el usuario de Chile (local 9001) y la fecha del archivo.

Cómo se prueba: botón **Z** ▸ "Ingreso Z Masivo" ▸ **Buscar** con el CSV ▸ revisar la grilla
(Local, Terminal, Fecha, Monto Total Z, Estado) ▸ **Cargar** ▸ revisar la grilla y el mensaje. Un clic
en una fila abre `Form175` con el log del grupo.

## Resumen

| Orden | Archivo | Terminal | Requiere | Resultado esperado |
|---|---|---|---|---|
| 1 | `s01_ok.csv` | T1 | — | 1 grupo GRABADO |
| 2 | `s02_dos_terminales.csv` | T2 y T10 | — | 2 grupos GRABADOS |
| 3 | `s03_mixto.csv` | T12, T19, T20, T100 | — | Buscar: 1 CARGADO y 3 ERROR; Cargar: 1 GRABADO |
| 4 | `s04_reemplazo_v1.csv` | T21 | — | 1 GRABADO |
| 5 | `s05_reemplazo_v2.csv` | T21 | `s04` | 1 GRABADO, reemplaza lo de `s04` |
| 6 | `s06_modificar.csv` | T1 | `s01` | Buscar: CARGADO "MODIFICAR: la cuadratura se valida al Cargar"; Cargar: 1 GRABADO (890.000 → 950.000) |
| 7 | `s07_modificar_inexistente.csv` | T501 | — | 1 grupo ERROR ("La Z no existe; no se puede MODIFICAR") |
| 8 | `s08_descuadre.csv` | T40 | — | 1 grupo ERROR ("Z descuadrada: diferencia -1000") |
| 9 | `s09_errores.csv` | T20, T19, T12 | — | 3 filas ERROR (FECHA inválida, TIPO_CARGA inválido, monto no numérico) |
| 10 | `s10_terminal_cerrado.sql` + `s02` | T2 | `s02` | Buscar CARGADO; Cargar ERROR (Z cerrada) |

`s05` va después de `s04`, `s06` después de `s01` y `s10` después de `s02`. El resto en cualquier orden
(los casos de error no graban nada).

## Casos

### s01_ok.csv — un terminal-día correcto (T1)
Una Z cuadrada: `VTA_MONTOBOL = REC_MEFECTIVOPOS = 890.000`.
- **Buscar:** `CARGADO`, mensaje "Z cuadrada".
- **Cargar:** `GRABADO`, "Grabado: Z".
- **En la base:** 1 `F8`/99 en `VTA_LIBVTA`, 1 `VTA_ZZZ`, `VTA_TERMSTAT` en −1 con `C_MASIVA`.

### s02_dos_terminales.csv — dos terminales (T2 y T10)
Dos Z cuadradas (890.000 y 1.250.000). **Cargar:** 2 grupos GRABADOS.

### s03_mixto.csv — un caso por resultado
| Grupo | Caso | Buscar | Cargar |
|---|---|---|---|
| T12 | correcto, 500.000 | CARGADO | GRABADO |
| T19 | descuadre: `VTA_MONTOBOL` 741.000, `REC_MEFECTIVOPOS` 740.000 | ERROR "Z descuadrada: diferencia -1000" | No se toca |
| T20 | `VENDEDOR` 12345678901 (11 dígitos) | ERROR "1 fila(s) con error"; log: VENDEDOR "Maximo 10 digitos" | No se toca |
| T100 | Z duplicada (2 filas Z mismo terminal-día) | ERROR "1 fila(s) con error"; log: "Z duplicada" | No se toca |

### s04 / s05 — reemplazo (T21)
`s04` carga la Z 1.750.000; `s05` la reemplaza por 1.860.000.
- **Cargar s05 después de s04:** "Grabado: Z". En la base se borra la Z anterior y se inserta la nueva.

### s06_modificar.csv — MODIFICAR (T1, requiere s01)
`TIPO_CARGA = MODIFICAR`, identificación vacía, `VTA_MONTOBOL = REC_MEFECTIVOPOS = 950.000`.
- **Buscar:** `CARGADO`, "MODIFICAR: la cuadratura se valida al Cargar" (v2; con la v1 la fila quedaba
  en ERROR porque exigía la identificación).
- **Cargar:** "Modificado: Z (solo montos informados)". La Z de T1 pasa de 890.000 a 950.000; la
  identificación (hora, secuencia, boleta, vendedor, contador) se conserva.

### s07_modificar_inexistente.csv — MODIFICAR una Z que no existe (T501)
- **Cargar:** ERROR "No se grabo: La Z no existe; no se puede MODIFICAR".

### s08_descuadre.csv — descuadre (T40)
`VTA_MONTOBOL = 400.000`, `REC_MEFECTIVOPOS = 399.000` → diferencia −1.000.
- **Buscar:** ERROR "Z descuadrada: diferencia -1000". No se graba (DEC-023).

### s09_errores.csv — errores de formato
Tres filas que no forman grupo (o quedan ERROR): `FECHA` 31-02-2026 (inexistente), `TIPO_CARGA`
`BORRAR` (inválido) y `VTA_MONTOBOL = 12a00` (no numérico). Detalle en `VTA_CARGA_Z_LOG`.

### s10_terminal_cerrado.sql — Z cerrada (T2, requiere s02)
DML a mano, por partes (`v_parte`):
1. `v_parte = 1` cierra T2 (`VTA_TERMSTAT.ter_estado = 1`).
2. **Buscar** `s02_dos_terminales.csv`: CARGADO (Buscar no revisa el cierre).
3. **Cargar**: ERROR "No se grabo: La Z del terminal esta cerrada (termstat estado 1 o 2)".
4. `v_parte = 2` reabre T2 (`ter_estado = -1`).

## Verificar en la base

`../06_pruebas.sql` (solo lectura; completar el número de carga, la fecha `21-11-2026` y el local `9001`
en el bloque `EDITAR`; §8 y §9 revisan los totales de ZZZ y la recaudación). Para el detalle de una
carga, `Form175` (clic en la fila de la grilla).

## Limpieza

`../98_limpia_prueba.sql` con el número de carga que informó Cargar: primero `v_ejecutar = 'N'` (cuenta)
y después `'Y'` (borra y commit). Deshace los grupos GRABADO y los deja en CARGADO. Empezar por la
última carga; antes de limpiar, reabrir el terminal que cerró `s10` (parte 2).

## Regenerar (local / fecha / montos)

`arma_csv.py` arma los nueve CSV con el encabezado real de `VTA_PAINT_Z` y valida que cada grupo cuadre
(diferencia = 0) salvo los casos de descuadre. Uso:

```
py arma_csv.py
py arma_csv.py --local 9001 --fecha 21-11-2026
```

Si se cambia el local o la fecha, antes confirmar que los terminales estén libres (`../00_prechecks.sql`
sección 9). Si Chile agrega un concepto en producción, hay que sumarlo a `02`, `03`, `04` y `04c`, actualizar
`paint_z_chi.csv` y `encabezado.txt` y volver a correr el generador: Buscar compara el encabezado completo.

## Archivos

| Archivo | Qué es |
|---|---|
| `encabezado.txt` | Encabezado de 93 columnas (= `c_encabezado`) |
| `paint_z_chi.csv` | `VTA_PAINT_Z` CHI de producción en orden `vta_order_z` (100 filas) |
| `s01_ok.csv` | Un terminal-día correcto |
| `s02_dos_terminales.csv` | Dos terminal-día correctos |
| `s03_mixto.csv` | Un grupo correcto y tres con error esperado |
| `s04_reemplazo_v1.csv` | Primera carga de un terminal-día |
| `s05_reemplazo_v2.csv` | Reemplazo de `s04` |
| `s06_modificar.csv` | MODIFICAR montos de la Z de `s01` |
| `s07_modificar_inexistente.csv` | MODIFICAR una Z inexistente (rechazado) |
| `s08_descuadre.csv` | Z descuadrada (rechazado) |
| `s09_errores.csv` | Errores de formato (FECHA, TIPO_CARGA, monto) |
| `s10_terminal_cerrado.sql` | Cierra y reabre un terminal para probar el rechazo de Cargar |
| `arma_csv.py` | Generador y validador de los nueve CSV |
