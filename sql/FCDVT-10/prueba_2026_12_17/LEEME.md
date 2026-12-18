# FCDVT-10: sesión de prueba — demo de Tottus Chile (SFCL), local 116, fecha 16-12-2026

Repetición del guion de `../demo_presentacion/` sobre **terminal-días nuevos**: una sola pasada
Buscar + Cargar que muestra éxito, numeración automática, formas de pago mixtas y la validación en
vivo (un ERROR deliberado). El 24-11-2026 ya quedó grabado en la carga 8 (sesión del 27-11-2026) y
el 29-11-2026 en la sesión del 01-12-2026 (`../prueba_2026_12_01/`), por eso se eligió otra fecha.

- **Archivo:** `carga_masiva_YZ_SFCL_16-12-2026.csv` — local **116 (HUECHURABA)**, fecha
  **16-12-2026**, 3 terminales, 10 filas de datos.
- **Generado con** `../demo_presentacion/arma_demo.ps1 -Fecha 16-12-2026 -Local 116 -OutDir <esta carpeta>`.
- **Formato:** 74 columnas (11 de identificación + 63 conceptos), separador `;`, ASCII, CRLF.
  Encabezado = `PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado`, idéntico al de las pruebas anteriores.
- **Reglas vigentes (19-11-2026, las de Colombia):** solo INGRESAR, 1 Z y al menos 1 Y por
  terminal-día, Z = suma de las Y concepto a concepto.

## Por qué esta fecha

`PKG_F8_CARGA_MASIVA_YZ_SFCL` rechaza `FECHA >= trunc(sysdate)` ("La fecha debe ser anterior a
hoy"), así que el 17-12-2026 no sirve y la fecha más nueva usable era el **16-12-2026**.

Disponibilidad en test (`../demo_presentacion/00_disponibilidad.sql`, ya con fecha 16-12-2026 y
local 116): **pendiente de ejecutar el 17-12-2026 antes de cargar**. El paso 3 debe dar `0` en
LIBVTA, TERMSTAT y TERMSTATY; si algo aparece, elegir una fecha anterior libre (15-12, 14-12...)
y regenerar el CSV con `arma_demo.ps1`.

| Fecha | LIBVTA | TERMSTAT | TERMSTATY | Estado |
|---|---|---|---|---|
| 29-11-2026 | — | — | — | usado en la sesión del 01-12-2026 (`../prueba_2026_12_01/`) |
| **16-12-2026** | pendiente | pendiente | pendiente | por confirmar con `00_disponibilidad.sql` |

Local 116 vigente (`VTA_ESTADO_LOCAL = 'V'`, alta 08-11-2011, sin baja); terminales 1 a 6 (y el
resto del local) vigentes a la fecha, sin `TER_FECHABAJA` (verificar de nuevo en el paso 2 del script).

## Qué se ve

| Terminal | Contenido | Buscar | Cargar |
|---|---|---|---|
| 1 | Z + 4 Y (efectivo + transbank + cheque día), `NRO_Y` vacío | CARGADO | GRABADO — "Grabado: Z + 4 Y (numeros 1 a 4)" |
| 2 | Z + 2 Y (solo efectivo) | CARGADO | GRABADO — "Grabado: Z + 2 Y (numeros 1 a 2)" |
| 3 | Z descuadrada (550.000 vs 500.000) | ERROR — "Total Z (550000) distinto de la suma de las Y (500000)" | no se toca (no está CARGADO) |

Montos: los mismos de `../demo_presentacion/LEEME.md` (T1 Z 600.000; T2 Z 200.000; T3 Z 550.000
contra Y 500.000). La fila de ERROR no graba nada, así que la base queda con solo 2 terminal-días
grabados.

## Antes de cargar

1. `../demo_presentacion/00_disponibilidad.sql` (ya con fecha 16-12-2026 y local 116): el paso 3
   debe dar `0` en LIBVTA, TERMSTAT y TERMSTATY (alguien pudo ocupar la fecha después del 17-12-2026).
2. `INSTALAR.sql` y `01_menu_ingreso_masivo_y_sfcl.sql` ejecutados; exe con el permiso 460.
   Verificado en test: menú 460 "Ingreso de cierre de terminal Y masivo" habilitado en los
   perfiles 9, 10 y 12; ambos packages `VALID` y `VTA_SFCLCARGA_YZ_DET` con los 63 conceptos.
3. Entrar a F8 con un usuario de Tottus (SFCL), **local 116**, fecha **16-12-2026**.

## Cómo mostrarlo

1. Botón **Y** ▸ "Ingreso del YYY Masivo" ▸ **Buscar** → elegir el CSV.
   - Grilla: **2 grupos CARGADO** (T1 con 4 Y, T2 con 2 Y) y **1 grupo ERROR** (T3), con el mensaje
     de la Z descuadrada.
2. Clic en la fila del ERROR → `Form175` muestra el log con el motivo.
3. **Cargar** → **2 grupos GRABADO**, mensajes "Grabado: Z + 4 Y (numeros 1 a 4)" y
   "Grabado: Z + 2 Y (numeros 1 a 2)". El ERROR sigue ahí sin tocar la base.

## Verificación y limpieza

- `../06_pruebas.sql` con fecha 16-12-2026 y local 116: 2 filas `F8`/`99` (las Z) y 6 `Y` en
  `VTA_SFCLLIBVTA`; `VTA_SFCLTERMSTATY` en −1 con `C_MASIVA`.
- `../98_limpia_prueba.sql` con el número de carga que informe Cargar (confirmar el último en la
  consulta 3 de `06_pruebas.sql`; al 01-12-2026 era el 8, del 27-11-2026): primero
  `v_ejecutar = 'N'` (solo cuenta) y después `'S'` (borra y hace commit), que deja los dos grupos
  GRABADO en CARGADO.
