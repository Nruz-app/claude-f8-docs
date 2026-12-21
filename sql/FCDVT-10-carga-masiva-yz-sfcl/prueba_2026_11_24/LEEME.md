# FCDVT-10: sesión de prueba — Tottus Chile (SFCL), 3 locales

Carga masiva de cierres **Y/Z** de Tottus Chile, **3 locales** (116, 117, 118), **misma fecha 21-11-2026**.

- **Archivo:** `carga_masiva_YZ_SFCL_21-11-2026.csv` — 36 filas (3 locales × 6 terminales × Z + Y): una Z y
  una Y (`NRO_Y` 1) por terminal, cuadradas (`VTA_MONTOBOL = REC_MEFECTIVO`, mismo monto; Z = suma de las Y).
- **Formato:** 74 columnas (11 de identificación + 63 conceptos), `;`, ASCII, CRLF. Encabezado =
  `PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado`.

## Locales y fecha

| Local | Fecha | Terminales |
|---|---|---|
| 116 (HUECHURABA) | 21-11-2026 | 1, 2, 3, 4, 5, 6 |
| 117 | 21-11-2026 | 1, 2, 3, 4, 5, 6 |
| 118 | 21-11-2026 | 1, 2, 3, 4, 5, 6 |

## Montos por terminal (iguales en los 3 locales)

| Terminal | Monto (BOLETAS = EFECTIVO) |
|---|---|
| 1 | 2.670.800 |
| 2 | 860.000 |
| 3 | 2.675.000 |
| 4 | 2.342.000 |
| 5 | 1.000.000 |
| 6 | 1.500.800 |

## Cómo probar

1. `INSTALAR.sql` y `01_menu_ingreso_masivo_y_sfcl.sql` ejecutados; exe nuevo compilado (permiso 460).
2. **Antes de cargar:** confirmar que los locales **117** y **118** existen en test y que sus terminales
   1 a 6 están libres a la fecha (`../00_prechecks.sql` / `../06_pruebas.sql`). El local **116** ya se usó
   en `../prueba_2026_11_23/` (fecha 01-11-2026).
3. Entrar a F8 con un usuario de Tottus (SFCL), fecha 21-11-2026.
4. Botón **Y** ▸ "Ingreso del YYY Masivo" ▸ **Buscar** → elegir el CSV.
   - Grilla: 18 grupos `CARGADO` (un terminal-día por local).
5. **Cargar** → 18 grupos `GRABADO`, mensaje "Grabado: Z + 1 Y (numeros 1 a 1)".
6. Revisar con `../06_pruebas.sql` (fecha `21-11-2026`, local 116/117/118): 1 `F8`/99 y 1 `Y` por terminal
   en `VTA_SFCLLIBVTA`, `VTA_SFCLTERMSTATY` en −1 con `C_MASIVA`.

## Limpieza

`../98_limpia_prueba.sql` con el número de carga (primero `v_ejecutar = 'N'`, después `'S'`).
