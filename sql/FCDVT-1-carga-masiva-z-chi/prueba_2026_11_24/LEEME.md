# FCDVT-1: sesión de prueba — Falabella Chile (CHI), 3 locales

> **Formato v1 (101 columnas, 15-12-2026):** esta sesión se hizo con la v1 (`VTA_PAINT_Z` de test).
> Sus CSV ya no pasan el Buscar de la v2 (93 columnas). Para repetirla usar `../pruebas_cargar/` o
> `../demo_presentacion/`, que ya están en el formato nuevo. Se deja como evidencia.

Carga masiva de cierres **Z** de Falabella Chile, **3 locales** (9001, 3660, 510), **misma fecha 21-11-2026**.

- **Archivo:** `carga_masiva_Z_CHI_21-11-2026.csv` — 18 filas (3 locales × 6 terminales), una Z cuadrada
  por terminal (`VTA_MONTOBOL = REC_MEFECTIVOPOS`, mismo monto).
- **Formato:** 101 columnas (9 de identificación + 92 conceptos), `;`, ASCII, CRLF. Encabezado =
  `PKG_F8_CARGA_MASIVA_Z.c_encabezado`.

## Locales y fecha

| Local | Fecha | Terminales |
|---|---|---|
| 9001 | 21-11-2026 | 1, 2, 10, 12, 19, 20 |
| 3660 | 21-11-2026 | 1, 2, 10, 12, 19, 20 |
| 510 | 21-11-2026 | 1, 10, 12, 19, 20, 21 |

> Los locales **9002** y **9003** no existen en test. Se reemplazaron por **3660** (Av. Andrés Bello,
> Santiago) y **510** (Sucre 250, Viña del Mar), verificados contra `vta_terminales` (25-11-2026).
> El local **510** no tiene terminal 2: usa la **21** (conserva el monto de 860.000).

## Montos por terminal

| Terminal | Monto (BOLETAS = EFECTIVO P.O.S) |
|---|---|
| 1 | 890.000 |
| 2 | 860.000 (solo 9001 y 3660) |
| 10 | 1.250.000 |
| 12 | 500.000 |
| 19 | 741.000 |
| 20 | 1.500.800 |
| 21 | 860.000 (solo 510) |

## Cómo probar

1. `INSTALAR.sql` y `01_menu_ingreso_masivo_z.sql` ejecutados; exe nuevo compilado.
2. **Antes de cargar:** confirmar que los locales **9001**, **3660** y **510** existen en test y que sus
   terminales están vigentes a la fecha (`../00_prechecks.sql` sección 9, editando `ter_local`).
   El local **9001** ya se usó en `../prueba_2026_11_23/`.
3. Entrar a F8 con un usuario de Chile, fecha 21-11-2026.
4. Botón **Z** ▸ "Ingreso Z Masivo" ▸ **Buscar** → elegir el CSV.
   - Grilla: 18 grupos `CARGADO` (un Monto Total Z por terminal-local).
5. **Cargar** → 18 grupos `GRABADO`, mensaje "Grabado: Z".
6. Revisar con `../06_pruebas.sql` (fecha `21-11-2026`, local 9001/3660/510): 6 `F8`/99 por local en
   `VTA_LIBVTA`, 6 `VTA_ZZZ`, 6 `VTA_TERMSTAT` en −1 con `C_MASIVA`.

## Limpieza

`../98_limpia_prueba.sql` con el número de carga (primero `v_ejecutar = 'N'`, después `'Y'`).
