# FCDVT-287 · Exportar cierres Y y Z de Tottus Chile (SFCL)

Exporta a un CSV los cierres **Y y Z** de un rango de fechas, local y terminal,
con la **misma estructura de la plantilla de carga masiva de Tottus Chile**,
para volver a cargarlos con Buscar de `Form174`. Es el gemelo de
`FCDVT-259` (que hizo lo mismo para Falabella Colombia); aquí cambian las
tablas (`VTA_SFCL*`), los 63 conceptos y el package.

- **Pantalla:** `Form176` "Exportar Cierres Y y Z" (`FTEPROD\Form176.frm`),
  botón Y ▸ submenú `EXPYZ`, permiso **461**.
- **Package:** `PKG_F8_EXPORTA_MASIVA_YZ_SFCL` (solo lectura), con las mismas
  firmas que el de FACO.
- **Permiso:** 461 en `VTA_SFCLMENU` / `VTA_SFCLRELPERMEN`, perfiles 9, 10 y 12
  (los del 460 de Tottus).
- **Base:** test `sgfinperds`, dueño `INTRANETTS` (app `UINTRANETTS`).

## Orden de ejecución

| Paso | Archivo | Qué hace | Cuándo |
|---|---|---|---|
| 0 | `00_prechecks.sql` | Solo lectura: 461 libre, perfiles del 460, packages VALID, encabezado de 74 columnas, columnas existentes, locales/grupos, cierres recientes | Antes de todo |
| — | `INSTALAR.sql` | `02` (spec) y `03` (body) con `whenever sqlerror exit failure rollback` y verificación de `user_objects` / `user_errors` | Después de 00 y de FCDVT-10 |
| 4 | `04_grants_sinonimos.sql` | Grant + sinónimo para el usuario del exe (completar `EDITAR`) | Solo si el exe no se conecta como dueño |
| 5 | `05_pruebas.sql` | Solo lectura: encabezado, filtros, grupo, ORA-20004, formato de las líneas (74 campos, fechas, HORA, montos enteros) | Después de instalar |
| 1 | `01_menu_exporta_yz_sfcl.sql` | Permiso 461 de SFCL (1 fila en `VTA_SFCLMENU` + 1 por perfil) | **Solo junto con el exe nuevo** |
| — | `99_rollback.sql` | Por partes: A quita el 461, B quita el package | Si hay que revertir |

`01` **no** va en `INSTALAR.sql`: con el exe anterior la fila 461 cae en el
`Else` de `MDIForm1.SubBuscarOpcionMenu` (`Buttons(461)` no existe), da error y
**corta la carga de los permisos siguientes** del perfil (mismo caso que el 460
de FCDVT-14 y el 461 de FACO).

### Dependencias

- `PKG_F8_CARGA_MASIVA_YZ_SFCL` y `PKG_F8_GRABA_MASIVA_YZ_SFCL` de
  `docs/sql/FCDVT-10-carga-masiva-yz-sfcl/` instalados y **VALID**. La primera aporta
  `c_encabezado` (74 columnas); la segunda define las reglas con las que el CSV
  exportado tiene que poder recargarse.
- En test, la versión de FCDVT-10 del 11-11-2026 quedó pendiente de `07` y de
  recompilar `03`/`04` (el `ORA-06502` de `c_encabezado` se corrigió con
  `varchar2(4000)`). Verificar con el paso 3 de `00_prechecks.sql` antes de
  probar.

## Qué hace el package

`fn_encabezado` devuelve `PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado`, y
`fn_lineas(local, terminal, fecha_ini, fecha_fin, grupo)` devuelve una línea
por cierre con esa misma estructura:

| Campo | Origen |
|---|---|
| `FECHA` | `vta_fecha_venta` (`dd-mm-yyyy`) |
| `LOCAL`, `TERMINAL` | `vta_local`, `vta_terminal` |
| `NRO_Y` | `vta_secuencia` en las Y; **vacío** en la Z |
| `HORA` | `vta_hora` (HHMM → `HH:MM`) |
| `SECUENCIA` | `vta_secuencia_srx` |
| `NUM_BOLETA`, `VENDEDOR`, `CONT_REPOSICION` | `vta_bolfinal`, `vta_vendedor`, `vta_crepo_final` |
| `TIPO` | `Z` si `vta_tiporeg = 'F8'`, `Y` si `'Y'` |
| `TIPO_CARGA` | `INGRESAR` |
| Ventas y conceptos | `VTA_SFCLLIBVTA` (5 `VTA_*`) y `VTA_SFCLZZZ` (58 conceptos) |

Es el inverso de `PKG_F8_GRABA_MASIVA_YZ_SFCL.pr_ins_libvta` /
`pr_ins_zzz` (`docs/sql/FCDVT-10-carga-masiva-yz-sfcl/04c`).

- Filtros: `vta_estado = 'A'`, `vta_tiporeg in ('F8','Y')`, join
  `z.rec_techkey(+) = l.vta_techkey`.
- Montos **truncados a entero y sin separador de miles**
  (`to_char(trunc(nvl(col,0)),'FM999999999999999999999')`): la plantilla de
  Tottus solo acepta `^-?[0-9]{1,15}$`.
- Una columna del encabezado que no exista en `VTA_SFCLLIBVTA` ni en
  `VTA_SFCLZZZ` **no** sale como 0: `fn_lineas` falla con **ORA-20006** y el
  nombre de la columna (mejora sobre FACO, que devolvía 0 en silencio).
- `fn_lineas` valida fechas: sin fecha → ORA-20005; fin &lt; inicio → ORA-20004.
- Sin cierres: no devuelve filas (Form176 avisa y no genera archivo).

### Z armada

Un terminal-día con Y vigentes y **sin Z vigente** (cerrado solo desde
`Form19Y`) sale con una **Z armada**: suma de las Y columna a columna, con la
identificación de la última Y y `NRO_Y` vacía. Es la misma decisión de
FCDVT-259 y la que permite recargar el archivo, porque Buscar exige 1 Z y al
menos 1 Y y que la Z cuadre con la suma.

Límite conocido que se conserva: la Z armada existe solo en el CSV; si se
recarga, se crea una Z que en la base no existía (el usuario lo decide
cargando o no).

## Decisiones de la HU (30-11-2026)

1. **Orden igual que FACO**: fecha, local, terminal, la Z y después las Y por
   número. El criterio de aceptación dice "primero las Y y luego la Z, y por
   hora"; se mantuvo el orden de FCDVT-259 por simetría (la numeración de Y es
   cronológica y la recarga no depende del orden). Queda como desviación
   consciente documentada.
2. **Z armada** con la suma de las Y, como FACO.
3. **Montos truncados** a entero.
4. **Nombre de archivo de la maqueta**:
   `carga_Y_compensa_<ddmmyyyy>_<ddmmyyyy>.csv` (aunque en Tottus no exista la
   compensación DI).
5. `Cambios\` se sincroniza **completo** desde `FTEPROD\` al cerrar (deuda
   acumulada de FCDVT-1/FCDVT-10). `Cambios\PROD\` no se toca.

## Reglas de Form176 (heredadas de FCDVT-259)

- Local 0 = todos; terminal 0 = todos. Los combos salen de
  `Modulo1.ProLeeLocales` y de `VTA_<país>TERMINALES` (vigentes a la Fecha
  Inicio).
- Fecha Fin por defecto y máximo: **ayer** (fecha del servidor); Buscar rechaza
  `FECHA >= trunc(sysdate)`.
- Fecha Fin ≥ Fecha Inicio y **rango máximo de 3 días incluidos**; sin límite
  hacia atrás.
- Sin cierres: «No existen cierres Y/Z para los filtros seleccionados», no se
  genera archivo.
- CSV: línea 1 = encabezado; una línea por cierre; separador `;`; CRLF
  (`Print #`).
- Local 0 con perfil de grupo: se filtra por `VTA_SFCLLOCALES.vta_grupo`.

## Pruebas

Ver `pruebas/LEEME.md`. Resumen:

1. Exportar **24-11-2026, local 116** (Z+4Y y Z+2Y): 10 filas, 2 terminales,
   6 Y y 2 Z → recargar el CSV sin tocarlo en `Form174` → GRABADO.
2. Exportar **21-11-2026, locales 116/117/118** con local 0 (36 filas) y con
   un terminal.
3. Simular **Y sin Z** (poner en `'I'` la Z de un terminal-día de test) →
   el CSV trae la Z armada y se recarga.
4. Negativos: día sin cierres, rango de 4 días, fin &lt; inicio, hoy,
   Cancelar, terminal sin cierres, usuario de grupo con local 0.
5. Regresión FACO: los mismos filtros en Form176 con un usuario FACO.

## Pendientes / notas

- **21-12-2026, error en prod:** `ORA-20006 ... el encabezado tiene la columna "REC_MFPAY" que no existe en VTA_SFCLLIBVTA ni en VTA_SFCLZZZ`. En prod `VTA_SFCLZZZ` no tiene `REC_MFPAY` (test sí). `fn_expr` la emite siempre en `0` (cualquier otra columna faltante sigue dando ORA-20006) y `00_prechecks.sql` §5 la da por buena. Recompilar `03_pkg_f8_exporta_masiva_yz_sfcl_body.sql` como dueño en prod y test.
- No se compiló (no hay VB6 en esta máquina) ni se ejecutó DDL/DML.
- El permiso 461 de SFCL va **con** el exe nuevo.
- `Form19Y` de SFCL graba `vta_secuencia_srx = HHMM` (la hora), no la
  secuencia; el export la devuelve como `SECUENCIA`, igual que FACO. Es dato
  informativo en la recarga.
- En SFCL `Form19` crea siempre la Y1 al cerrar la Z, así que "Z sin Y" es
  improbable y "Y sin Z" sí es posible (al revés que FACO).
