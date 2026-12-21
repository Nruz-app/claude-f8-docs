# FCDVT-1: sesión de prueba — Falabella Chile (CHI)

> **Formato v1 (101 columnas, 15-12-2026):** esta sesión se hizo con la v1 (`VTA_PAINT_Z` de test).
> Sus CSV ya no pasan el Buscar de la v2 (93 columnas). Para repetirla usar `../pruebas_cargar/` o
> `../demo_presentacion/`, que ya están en el formato nuevo. Se deja como evidencia.

Carga masiva de cierres **Z** de Falabella Chile, local **9001**, fecha **21-11-2026**.

- **Archivo:** `carga_masiva_Z_CHI_21-11-2026.csv` — 6 terminales (T1, T2, T10, T12, T19, T20), una Z
  cuadrada por terminal (`VTA_MONTOBOL = REC_MEFECTIVOPOS`, misma monto).
- **Formato:** 101 columnas (9 de identificación + 92 conceptos), `;`, ASCII, CRLF. Encabezado =
  `PKG_F8_CARGA_MASIVA_Z.c_encabezado`.

| Terminal | Monto (BOLETAS = EFECTIVO P.O.S) |
|---|---|
| 1 | 890.000 |
| 2 | 860.000 |
| 10 | 1.250.000 |
| 12 | 500.000 |
| 19 | 741.000 |
| 20 | 1.500.800 |

## Cómo probar

1. `INSTALAR.sql` y `01_menu_ingreso_masivo_z.sql` ejecutados; exe nuevo compilado.
2. Entrar a F8 con un usuario de Chile (local 9001), fecha 21-11-2026.
3. Botón **Z** ▸ "Ingreso Z Masivo" ▸ **Buscar** → elegir el CSV.
   - Grilla: 6 grupos `CARGADO` (Monto Total Z por terminal).
4. **Cargar** → 6 grupos `GRABADO`, mensaje "Grabado: Z".
5. Revisar con `../06_pruebas.sql` (fecha `21-11-2026`, local `9001`): 6 `F8`/99 en `VTA_LIBVTA`,
   6 `VTA_ZZZ`, 6 `VTA_TERMSTAT` en −1 con `C_MASIVA`.

## Limpieza

`../98_limpia_prueba.sql` con el número de carga (primero `v_ejecutar = 'N'`, después `'Y'`).
