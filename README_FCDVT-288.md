# FCDVT-288 · Desplegar en PROD las mejoras de Falabella Colombia (carga F8 y exportar cierres)

- **Ticket:** FCDVT-288 — `[SCCFIN] Desplegar en ambiente PROD mejoras Falabella Colombia / Carga F8 y exportar cierres`
- **Estado:** Tareas por hacer · FCDVT Sprint 4 · 2 SP · informador `ext_lcalderonn` · asignada a `ext_nruz`
- **Padre:** `FSCC-13183` ([SCCFIN] Mejoras Legado F8 y Control de Ventas)
- **Fuente:** `Requerimiento-FCDVT-288/FCDVT-288.doc` (export de Jira, 30-11-2026)
- **Naturaleza:** despliegue. No hay desarrollo nuevo: se instalan en producción los
  objetos ya escritos de la **carga masiva de cierres Y/Z** (`Form174`/`Form175`) y de
  **exportar a CSV** (`Form176`) de **Colombia (FACO)**.

> El inventario de este requerimiento cubre los **tres países** (FACO, CHI y SFCL)
> porque el mismo patrón se replica por país y quedan despliegues pendientes en los
> otros dos. En el código, `FACO` = Falabella Colombia, `CHI` = Falabella Chile
> (sin prefijo de tablas) y `SFCL` = Tottus Chile. Los objetos se generan siempre
> **por país**; un script de un país no sirve para otro.

## Índice del requerimiento

| Archivo | Qué es |
|---|---|
| `Requerimiento-FCDVT-288/FCDVT-288.doc` | Export del ticket (Jira) al 30-11-2026 |
| `Requerimiento-FCDVT-288/FCDVT-288_inventario_objetos_por_pais.xlsx` | **Inventario**: un bloque por país con los 13 objetos, el script de cada uno y una observación; hoja **Resumen** (conteos + checklist de despliegue) y hoja **Prerequisitos** (objetos que deben existir y no se crean) |
| `Requerimiento-FCDVT-288/genera_inventario_objetos.py` | Genera el `.xlsx` con `py -3 genera_inventario_objetos.py`. Antes de escribir valida cada nombre de objeto contra los `.sql` de origen y aborta si algo no coincide |

## Matriz resumen (13 objetos por país, 39 en total)

| País | Menú (INSERT) | Secuencia | Tabla | Índice | Package | Grant/Sinónimo | Total |
|---|---|---|---|---|---|---|---|
| **FACO** · Falabella Colombia | 2 | 2 | 3 | 1 | 3 | 2 | 13 |
| **CHI** · Falabella Chile | 2 | 2 | 3 | 1 | 3 | 2 | 13 |
| **SFCL** · Tottus Chile | 2 | 2 | 3 | 1 | 3 | 2 | 13 |
| **TOTAL** | 6 | 6 | 9 | 3 | 9 | 6 | **39** |

## FACO · Falabella Colombia — `FCDVT-14` (carga) + `FCDVT-259` (exportar)

| N° | Tipo | Objeto | Script |
|---|---|---|---|
| 1 | INSERCIÓN · menú **460** "Ingreso de cierre de terminal Y masivo" | 1 fila en `VTA_FACOMENU` + 1 en `VTA_FACORELPERMEN` por perfil | `sql/FCDVT-14/01_menu_ingreso_masivo_y.sql` |
| 2 | INSERCIÓN · menú **461** "Exportar cierres Y y Z" | 1 fila en `VTA_FACOMENU` + 1 en `VTA_FACORELPERMEN` por perfil | `sql/FCDVT-259/01_menu_exporta_yz.sql` |
| 3-4 | SECUENCIA | `SEQ_VTA_FACOCARGA_YZ`, `SEQ_VTA_FACOCARGA_YZ_LOG` | `sql/FCDVT-14/02_tablas_carga_yz.sql` |
| 5-7 | TABLA | `VTA_FACOCARGA_YZ_DET` (`PK_VTA_FACOCARGA_YZ_DET`), `…_RES`, `…_LOG` | `sql/FCDVT-14/02_tablas_carga_yz.sql` |
| 8 | ÍNDICE | `IND_VTA_FACOCARGA_YZ_LOG_01` | `sql/FCDVT-14/02_tablas_carga_yz.sql` |
| 9 | PACKAGE | `PKG_F8_CARGA_MASIVA_YZ_FACO` (Buscar, 56 columnas) | `sql/FCDVT-14/03_pkg_carga_masiva_yz_faco_spec.sql` + `04_…_body.sql` |
| 10 | PACKAGE | `PKG_F8_GRABA_MASIVA_YZ_FACO` (Cargar) | `sql/FCDVT-14/04b_pkg_f8_graba_masiva_yz_faco_spec.sql` + `04c_…_body.sql` |
| 11 | PACKAGE | `PKG_F8_EXPORTA_MASIVA_YZ_FACO` (Exportar) | `sql/FCDVT-259/02_pkg_f8_exporta_masiva_yz_faco_spec.sql` + `03_…_body.sql` |
| 12-13 | GRANT/SINÓNIMO | execute de los 3 packages, select de las 3 tablas y sus sinónimos | `sql/FCDVT-14/05_grants_sinonimos.sql` · `sql/FCDVT-259/04_grants_sinonimos.sql` |

## CHI · Falabella Chile — `FCDVT-1` (carga Z) + `FCDVT-285` (exportar Z)

| N° | Tipo | Objeto | Script |
|---|---|---|---|
| 1 | INSERCIÓN · menú **462** "Ingreso de cierre de terminal Z masivo" | 1 fila en `VTA_MENU` + 1 en `VTA_RELPERMEN` por perfil | `sql/FCDVT-1/01_menu_ingreso_masivo_z.sql` |
| 2 | INSERCIÓN · menú **463** "Exportar Cierres Z" | 1 fila en `VTA_MENU` + 1 en `VTA_RELPERMEN` por perfil | `sql/FCDVT-285/01_menu_exporta_z.sql` |
| 3-4 | SECUENCIA | `SEQ_VTA_CARGA_Z`, `SEQ_VTA_CARGA_Z_LOG` | `sql/FCDVT-1/02_tablas_carga_z.sql` |
| 5-7 | TABLA | `VTA_CARGA_Z_DET` (`PK_VTA_CARGA_Z_DET`), `…_RES`, `…_LOG` | `sql/FCDVT-1/02_tablas_carga_z.sql` |
| 8 | ÍNDICE | `IND_VTA_CARGA_Z_LOG_01` | `sql/FCDVT-1/02_tablas_carga_z.sql` |
| 9 | PACKAGE | `PKG_F8_CARGA_MASIVA_Z` (Buscar, 101 columnas; **solo Z**) | `sql/FCDVT-1/03_pkg_carga_masiva_z_spec.sql` + `04_…_body.sql` |
| 10 | PACKAGE | `PKG_F8_GRABA_MASIVA_Z` (Cargar) | `sql/FCDVT-1/04b_pkg_f8_graba_masiva_z_spec.sql` + `04c_…_body.sql` |
| 11 | PACKAGE | `PKG_F8_EXPORTA_MASIVA_Z` (Exportar) | `sql/FCDVT-285/02_pkg_f8_exporta_masiva_z_spec.sql` + `03_…_body.sql` |
| 12-13 | GRANT/SINÓNIMO | ídem (execute, select y sinónimos) | `sql/FCDVT-1/05_grants_sinonimos.sql` · `sql/FCDVT-285/04_grants_sinonimos.sql` |

## SFCL · Tottus Chile — `FCDVT-10` (carga Y/Z) + `FCDVT-287` (exportar Y/Z)

| N° | Tipo | Objeto | Script |
|---|---|---|---|
| 1 | INSERCIÓN · menú **460** "Ingreso de cierre de terminal Y masivo" | 1 fila en `VTA_SFCLMENU` + 1 en `VTA_SFCLRELPERMEN` por perfil | `sql/FCDVT-10/01_menu_ingreso_masivo_y_sfcl.sql` |
| 2 | INSERCIÓN · menú **461** "Exportar Cierres Y y Z" | 1 fila en `VTA_SFCLMENU` + 1 en `VTA_SFCLRELPERMEN` por perfil | `sql/FCDVT-287/01_menu_exporta_yz_sfcl.sql` |
| 3-4 | SECUENCIA | `SEQ_VTA_SFCLCARGA_YZ`, `SEQ_VTA_SFCLCARGA_YZ_LOG` | `sql/FCDVT-10/02_tablas_carga_yz_sfcl.sql` |
| 5-7 | TABLA | `VTA_SFCLCARGA_YZ_DET` (`PK_VTA_SFCLCARGA_YZ_DET`), `…_RES`, `…_LOG` | `sql/FCDVT-10/02_tablas_carga_yz_sfcl.sql` |
| 8 | ÍNDICE | `IND_VTA_SFCLCARGA_YZ_LOG_01` | `sql/FCDVT-10/02_tablas_carga_yz_sfcl.sql` |
| 9 | PACKAGE | `PKG_F8_CARGA_MASIVA_YZ_SFCL` (Buscar, 74 columnas) | `sql/FCDVT-10/03_pkg_carga_masiva_yz_sfcl_spec.sql` + `04_…_body.sql` |
| 10 | PACKAGE | `PKG_F8_GRABA_MASIVA_YZ_SFCL` (Cargar) | `sql/FCDVT-10/04b_pkg_f8_graba_masiva_yz_sfcl_spec.sql` + `04c_…_body.sql` |
| 11 | PACKAGE | `PKG_F8_EXPORTA_MASIVA_YZ_SFCL` (Exportar) | `sql/FCDVT-287/02_pkg_f8_exporta_masiva_yz_sfcl_spec.sql` + `03_…_body.sql` |
| 12-13 | GRANT/SINÓNIMO | ídem (execute, select y sinónimos) | `sql/FCDVT-10/05_grants_sinonimos.sql` · `sql/FCDVT-287/04_grants_sinonimos.sql` |

## Objetos que deben existir (no se crean)

| País | Objetos |
|---|---|
| FACO | `VTA_FACOLIBVTA`, `VTA_FACOZZZ`, `VTA_FACOTERMSTAT`, `VTA_FACOTERMSTATY`, `VTA_FACOTERMINALES`, `SEQ_VTA_FACOTEC`, `VTA_FACOMENU`, `VTA_FACORELPERMEN` |
| CHI | `VTA_LIBVTA`, `VTA_ZZZ`, `VTA_TERMSTAT`, `VTA_TEC_SEC` (secuencia), `VTA_PAINT_Z` (solo lectura), `VTA_MENU`, `VTA_RELPERMEN` |
| SFCL | `VTA_SFCLLIBVTA`, `VTA_SFCLZZZ`, `VTA_SFCLTERMSTAT`, `VTA_SFCLTERMSTATY`, `VTA_SFCLTERMINALES`, `VTA_SFCLTARJ`, `SEQ_VTA_SFCLTEC`, `VTA_SFCLMENU`, `VTA_SFCLRELPERMEN` |

## Orden de instalación (por país)

1. `00_prechecks.sql` — solo lectura (nombres libres, perfiles con el permiso de
   ingreso, secuencias, menú).
2. `INSTALAR.sql` — `02` (tablas, secuencias e índice), `03`/`04` (Buscar) y
   `04b`/`04c` (Cargar). El package de Cargar usa `c_estado_ok` del de Buscar, así
   que **no se invierte el orden**.
3. `02`/`03` del ticket de exportación (`FCDVT-259`, `FCDVT-285` o `FCDVT-287`).
4. `01_menu_*.sql` — **solo junto con el exe nuevo**.
5. `05_grants_sinonimos.sql` (y `04` del export) — solo si el exe se conecta con un
   usuario distinto del dueño de las `VTA_*`.
6. `06_pruebas.sql` / `05_pruebas.sql` — solo lectura, para verificar.
7. `99_rollback.sql` — por partes (menú, objetos del prefijo, packages).

## Checklist de despliegue a PROD

- [ ] `Gversion` de `"3.4.9"` a `"3.4.10"` (`Módulo1.bas:203`) y `VTA_ULTVERSION`
      actualizado en los tres países.
- [ ] Exe compilado con `Form174`, `Form175`, `Form176` y `MDIForm1` (ramas 460/461/462/463).
- [ ] Permisos 460/461 (FACO y SFCL) y 462/463 (CHI) instalados **después** del exe.
- [ ] Prueba punta a punta por país: Buscar → Cargar → Exportar → recargar el CSV.
- [ ] `Cambios/archivos`, `Cambios/README.md` y `MANIFIESTO.md5` sincronizados;
      `MANIFIESTO_<ticket>.md5` regenerado y anotado en el Historial.

## Advertencias

- **Los permisos de menú solo se instalan con el exe nuevo.** Con el exe anterior,
  `SubBuscarOpcionMenu` (`MDIForm1.frm:1249`) manda el código al `Else` común
  (`:1537`), revienta el índice del botón y salta a `salir` (`:1589`), cortando la
  carga de los permisos siguientes del perfil (síntoma: "Problemas de comunicación
  con servidor, buscando información de perfiles 463").
- `VTA_SFCLCARGA_YZ_DETM` **ya no existe**: la eliminó `sql/FCDVT-10/07_migra_det_ancha.sql`.
  En una instalación limpia no se crea (la `DET` ya nace ancha, con los 63 conceptos).
- `PKG_F8_CARGA_MASIVA_YZ`, `PKG_F8_GRABA_MASIVA_YZ` y `PKG_F8_EXPORTA_MASIVA_YZ`
  (sin sufijo de país) son la **versión vieja** de FACO; `sql/FCDVT-14/00_renombra_faco.sql`
  los dropea si existen. No se reinstalan.
- Las homologaciones de `FCDVT-1` (`00_homologa_paint_z.sql`, `00_homologa_zzz.sql`)
  son **solo para desarrollo/test**, nunca para producción.
- El agente no ejecuta DDL/DML y en esta máquina no hay VB6: los scripts y los
  `.frm` se entregan sin compilar; los ejecuta e instala el usuario.

## Estado (03-12-2026)

- Base: FCDVT-14/10/1 y FCDVT-259/285/287 escritos. Probados en test el 27-11-2026
  (con exe compilado): FCDVT-10 Tottus, regresión FACO, FCDVT-259 y FCDVT-1.
  **Sin compilar ni ejecutar**: FCDVT-285, FCDVT-287, FCDVT-27 y FCDVT-32.
- Exe: sin compilar en esta máquina.
- Inventario: generado el 03-12-2026 y validado contra los `.sql`.

## Historial

- **03-12-2026**: se crea `Requerimiento-FCDVT-288/` con el inventario por país
  (`FCDVT-288_inventario_objetos_por_pais.xlsx`) y su generador
  (`genera_inventario_objetos.py`), y este índice. Sin cambios en exe ni en base.
