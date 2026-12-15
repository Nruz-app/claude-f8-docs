# FCDVT-1: sesión de prueba 01-12-2026 — Falabella Chile (CHI), local 9001

> **Formato v1 (101 columnas, 15-12-2026):** esta sesión se hizo con la v1 (`VTA_PAINT_Z` de test).
> Sus CSV ya no pasan el Buscar de la v2 (93 columnas). Para repetirla usar `../pruebas_cargar/` o
> `../demo_presentacion/`, que ya están en el formato nuevo. Se deja como evidencia.

Nueva sesión de la demo de carga masiva de cierres **Z** de Falabella Chile, con **fecha vigente**
sacada de la base de test. Mismo guion que `../demo_presentacion/` (una pasada: un Buscar + un Cargar,
con éxito, pagos mixtos y validación en vivo); solo cambia la fecha.

- **Archivo:** `carga_masiva_Z_CHI_30-11-2026.csv` — local **9001**, fecha **30-11-2026**,
  3 terminales, 3 filas (una Z por terminal). Generado con `arma_demo.ps1` el 01-12-2026.
- **Formato:** 101 columnas (9 de identificación + 92 conceptos), separador `;`, ASCII, CRLF.
  Encabezado = `PKG_F8_CARGA_MASIVA_Z.c_encabezado` (verificado: coincide carácter por carácter).

## Por qué 30-11-2026

`PKG_F8_CARGA_MASIVA_Z.fn_fecha` (`../04_pkg_carga_masiva_z_body.sql:173`) rechaza la
fila con *"La fecha debe ser anterior a hoy"* si `fecha >= trunc(sysdate)`. La prueba se armó el
**01-12-2026**, así que hoy no sirve y **30-11-2026 (lunes) es la fecha más reciente aceptada**.
No hay tope de antigüedad: la fecha sigue sirviendo para presentar cualquier día posterior, mientras
los terminales no tengan baja.

## Chequeos hechos contra test (`sgfinperds` / `INTRANETTS`, 01-12-2026 10:59)

| Chequeo | Consulta | Resultado |
|---|---|---|
| Fecha de hoy en la base | `select sysdate from dual` | 01-12-2026 10:59 |
| Locales/terminales vigentes al 30-11-2026 | `VTA_TERMINALES` local 9001, T1/T10/T12 | 3 filas, `ter_estado = 'V'`, `ter_fechabaja` nula |
| Z ya cerrada ese día | `VTA_TERMSTAT` 9001, T1/T10/T12, 30-11-2026 | 0 filas (ninguna en estado 1/2) |
| Movimiento previo ese día | `VTA_LIBVTA` 30-11-2026 (todo el sistema) | 0 filas |
| Permiso de menú | `VTA_MENU.mnu_codigo = 462` + `VTA_RELPERMEN` | instalado, `-1` en 11 perfiles |
| Objetos de la carga | `ALL_OBJECTS` (`VTA_CARGA_Z_*`, `SEQ_*`, `PKG_F8_*MASIVA_Z`) | todos `VALID` (23-11-2026) |
| Cargas anteriores | `VTA_CARGA_Z_RES` | última = carga **7** (24-11-2026: 3 grupos, 2 grabados, 1 error) |

La fecha **24-11-2026** de `../demo_presentacion/` ya tiene `TERMSTAT` en −1 con `C_MASIVA` en T1 y
T10 (la demo anterior), por eso no se reutiliza.

## Filas y montos (iguales a la demo)

| Terminal | VTA_MONTOBOL | REC_MEFECTIVOPOS | REC_MTRANSBANK | REC_MCHKDIA | Diferencia | Buscar | Cargar |
|---|---|---|---|---|---|---|---|
| 1 | 600.000 | 400.000 | 100.000 | 100.000 | 0 | CARGADO — "Z cuadrada" | GRABADO — "Grabado: Z" |
| 10 | 200.000 | 200.000 | — | — | 0 | CARGADO — "Z cuadrada" | GRABADO — "Grabado: Z" |
| 12 | 550.000 | 500.000 | — | — | **−50.000** | ERROR — "Z descuadrada: diferencia -50000." | No se toca |

Las columnas llevan el nombre técnico del concepto, no la glosa de la pantalla. TRANSBANK aparece
tres veces en la pantalla Z y cada una tiene su columna: FORMAS DE PAGO > TRANSBANK = `REC_MTRANSBANK`
(col. 18, R en Excel), ACT. GIFT CARD > TRANSBANK = `REC_MATRFCRE` (col. 50, AX) y REVERSA ACTIVACION > TRANSBANK =
`REC_MREVATRFCHK` (col. 55, BC). Revisado el 10-12-2026 (FCDVT-285).

El resto de los 92 conceptos va en 0. Las columnas de las otras 6 fórmulas de `vta_validadorzzz`
(x2..x6) también van en 0, así que la cuadratura es `x7 − x1`.

## Cómo probar

1. `../INSTALAR.sql` y `../01_menu_ingreso_masivo_z.sql` ya ejecutados en test (objetos `VALID`,
   permiso 462 en la base). **El permiso 462 exige el exe nuevo** (con el anterior, `SubBuscarOpcionMenu`
   corta la carga de permisos).
2. Antes de cargar, correr el **bloque A** de `verifica_sesion.sql` (solo lectura).
3. Entrar a F8 con un usuario de Chile y fecha **30-11-2026**.
4. Botón **Z** ▸ "Ingreso Z Masivo" ▸ **Buscar** → elegir `carga_masiva_Z_CHI_30-11-2026.csv`.
   - Grilla: **2 grupos CARGADO** (T1 y T10, "Z cuadrada") y **1 grupo ERROR** (T12).
5. Clic en la fila del ERROR → `Form175` muestra el log con el motivo.
6. **Cargar** → **2 grupos GRABADO**, mensaje "Grabado: Z". El T12 sigue en ERROR sin tocar la base.
7. Cerrar con el **bloque B** de `verifica_sesion.sql` (carga **8** esperada): 2 `VTA_LIBVTA` F8/99
   con `vta_traspasado_por = 'C_MASIVA'`, 2 `VTA_ZZZ` con `rec_mdiferenciaz = 0` y 2 `VTA_TERMSTAT`
   en −1 con `C_MASIVA`; el T12 no debe aparecer en `TERMSTAT`.

## Limpieza

`../98_limpia_prueba.sql` con el número de carga que informó Cargar (8 si es la primera pasada):
primero `v_ejecutar = 'N'` (solo cuenta) y después `'Y'` (borra y hace commit). Deja los dos grupos
GRABADO en CARGADO para poder repetir la demo.

## Regenerar o cambiar fecha

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\arma_demo.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\arma_demo.ps1 -Fecha 29-11-2026
```

El script valida la fecha (formato `dd-mm-yyyy`, anterior a hoy), los 101 campos por línea y la
cuadratura antes de escribir el CSV, y nombra el archivo con la fecha usada. Si se cambia la fecha,
confirmar primero en el bloque A de `verifica_sesion.sql` que los terminales siguen vigentes y que
ese terminal-día está limpio.

## Nota de entorno (para las consultas de verificación)

En este PC el `sqlplus` de `C:\Leonardo\ClienteOracle64` aborta con
`Error 46 / SP2-1502: The HTTP proxy server specified by http_proxy is not accessible` por la variable
`NO_PROXY` del entorno. Con `Remove-Item Env:NO_PROXY` y
`W:\oracle\product\11g64\11.2.0\bin\sqlplus.exe` (sin `NLS_LANG`) conecta bien a
`//10.140.2.224:1531/sgfinperds`; credenciales en `conexiones_bdd_local.md` (no versionar).
