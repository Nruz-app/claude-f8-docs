# FCDVT-285 · Exportar cierres Z de Falabella Chile (CHI)

Exporta a un CSV los cierres **Z** de un rango de fechas, local y terminal, con
la **misma estructura de la plantilla de carga masiva de Falabella Chile**, para
volver a cargarlos con Buscar de `Form174`. Es el gemelo de `FCDVT-259`
(Colombia/FACO) y `FCDVT-287` (Tottus/SFCL); aquí cambian las tablas
(`VTA_*` sin prefijo), el encabezado (93 columnas), el package y **solo hay Z**
(no Y).

- **Pantalla:** `Form176` "Exportar Cierres Z" (`FTEPROD\Form176.frm`),
  botón Z ▸ submenú `EXPZ`, permiso **463**.
- **Package:** `PKG_F8_EXPORTA_MASIVA_Z` (solo lectura).
- **Permiso:** 463 en `VTA_MENU` / `VTA_RELPERMEN` (sin prefijo), los mismos
  perfiles que el 462 de FCDVT-1.
- **Ítem `INGZ` (01-12-2026):** el botón Z gana además un primer ítem
  "Ingreso de Cierres Z" que abre `Form19` en Chile. **No requiere permiso ni
  script nuevo**: reutiliza el permiso 16 del propio botón Z (solo visible en
  `CHI`/`""`). No hay cambios de SQL por este ítem.
- **Base:** test `sgfinperds`, dueño `INTRANETTS` (app `UINTRANETTS`).

## Orden de ejecución

| Paso | Archivo | Qué hace | Cuándo |
|---|---|---|---|
| 0 | `00_prechecks.sql` | Solo lectura: 463 libre, perfiles del 462, packages VALID, encabezado de 93 columnas, columnas existentes, locales/grupos, Z recientes | Antes de todo |
| — | `INSTALAR.sql` | `02` (spec) y `03` (body) con `whenever sqlerror exit failure rollback` y verificación de `user_objects` / `user_errors` | Después de 00 y de FCDVT-1 |
| 4 | `04_grants_sinonimos.sql` | Grant + sinónimo para el usuario del exe (completar `EDITAR`) | Solo si el exe no se conecta como dueño |
| 5 | `05_pruebas.sql` | Solo lectura: encabezado, filtros, grupo, ORA-20004, formato de las líneas (93 campos, fechas, HORA, montos enteros) | Después de instalar |
| 1 | `01_menu_exporta_z.sql` | Permiso 463 de Chile (1 fila en `VTA_MENU` + 1 por perfil) | **Solo junto con el exe nuevo** |
| — | `99_rollback.sql` | Por partes: A quita el 463, B quita el package | Si hay que revertir |

`01` **no** va en `INSTALAR.sql`: con el exe anterior la fila 463 cae en el
`Else` de `MDIForm1.SubBuscarOpcionMenu` (`Buttons(463)` no existe), da error y
**corta la carga de los permisos siguientes** del perfil (mismo caso que el 462
de FCDVT-1 y el 461 de FACO/SFCL).

### Dependencias

- `PKG_F8_CARGA_MASIVA_Z` y `PKG_F8_GRABA_MASIVA_Z` de `docs/sql/FCDVT-1-carga-masiva-z-chi/`
  instalados y **VALID**. La primera aporta `c_encabezado` (93 columnas); la
  segunda define las reglas con las que el CSV exportado tiene que poder
  recargarse.
- En Chile las tablas no llevan prefijo (`VTA_LIBVTA`, `VTA_ZZZ`, `VTA_LOCALES`,
  `VTA_TERMINALES`). Ver `Req-FCDVT-1-carga-masiva-z-chi/03` §2.

## Qué hace el package

`fn_encabezado` devuelve `PKG_F8_CARGA_MASIVA_Z.c_encabezado`, y
`fn_lineas(local, terminal, fecha_ini, fecha_fin, grupo)` devuelve una línea
por cierre Z con esa misma estructura:

| Campo | Origen |
|---|---|
| `FECHA` | `vta_fecha_venta` (`dd-mm-yyyy`) |
| `LOCAL`, `TERMINAL` | `vta_local`, `vta_terminal` |
| `HORA` | `vta_hora` (HHMM → `HH:MM`) |
| `SECUENCIA` | `vta_secuencia_srx` |
| `NUM_BOLETA`, `VENDEDOR`, `CONT_REPOSICION` | `vta_bolfinal`, `vta_vendedor`, `vta_crepo_final` |
| `TIPO_CARGA` | `INGRESAR` |
| Conceptos | `VTA_LIBVTA` (los `VTA_*`) y `VTA_ZZZ` (los `REC_*`) |

Es el inverso de `PKG_F8_GRABA_MASIVA_Z.pr_ins_libvta` / `pr_ins_zzz`
(`docs/sql/FCDVT-1-carga-masiva-z-chi/04c`).

- Filtros: `vta_estado = 'A'`, `vta_tiporeg = 'F8'` (solo Z), join
  `z.rec_techkey(+) = l.vta_techkey`.
- Montos **truncados a entero y sin separador de miles**
  (`to_char(trunc(nvl(col,0)),'FM999999999999999999999')`): la plantilla de
  Chile solo acepta `^-?[0-9]{1,15}$`.
- Una columna del encabezado que no exista en `VTA_LIBVTA` ni en `VTA_ZZZ`
  **no** sale como 0: `fn_lineas` falla con **ORA-20006** y el nombre de la
  columna.
- `fn_lineas` valida fechas: sin fecha → ORA-20005; fin &lt; inicio → ORA-20004.
- Sin cierres: no devuelve filas (Form176 avisa y no genera archivo).

## Reglas de Form176 (heredadas de FCDVT-259/287)

- Local 0 = todos; terminal 0 = todos. Los combos salen de
  `Modulo1.ProLeeLocales` y de `VTA_TERMINALES` (vigentes a la Fecha Inicio).
- Fecha Fin por defecto y máximo: **ayer** (fecha del servidor); Buscar rechaza
  `FECHA >= trunc(sysdate)`.
- Fecha Fin ≥ Fecha Inicio y **rango máximo de 3 días incluidos**; sin límite
  hacia atrás.
- Sin cierres: «No existen cierres Z para los filtros seleccionados», no se
  genera archivo.
- CSV: línea 1 = encabezado (93 columnas); una línea por Z; separador `;`;
  CRLF (`Print #`). Nombre sugerido `carga_Z_compensa_<ddmmyyyy>_<ddmmyyyy>.csv`.
- Local 0 con perfil de grupo: se filtra por `VTA_LOCALES.vta_grupo`.

## Pruebas

Ver `pruebas/LEEME.md`. Resumen: exportar un día con Z, recargar el CSV sin
tocarlo en `Form174` (debe quedar `CARGADO`/`GRABADO`), y los casos negativos
(sin cierres, fin &lt; inicio, hoy, rango de 4 días, cancelar, grupo con local 0).

## Pendientes / notas

- No se compiló (no hay VB6 en esta máquina) ni se ejecutó DDL/DML.
- El permiso 463 de Chile va **con** el exe nuevo.
- Chile no tiene Y: `fn_lineas` solo devuelve `vta_tiporeg = 'F8'`, no hay
  "Z armada" (a diferencia de FACO/SFCL).
- El encabezado de 93 columnas (9 de identificación + 84 conceptos) es el de
  `PKG_F8_CARGA_MASIVA_Z.c_encabezado`; no hay columnas `TIPO` ni `NRO_Y`.
