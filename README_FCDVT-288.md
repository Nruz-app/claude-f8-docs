# FCDVT-288 · Desplegar en PROD las mejoras de Falabella Colombia (carga F8 y exportar cierres)

- **Ticket:** FCDVT-288 — `[SCCFIN] Desplegar en ambiente PROD mejoras Falabella Colombia / Carga F8 y exportar cierres`
- **Estado:** Tareas por hacer · FCDVT Sprint 4 · 2 SP · informador `ext_lcalderonn` · asignada a `ext_nruz`
- **Padre:** `FSCC-13183` ([SCCFIN] Mejoras Legado F8 y Control de Ventas)
- **Fuente:** `Req-FCDVT-288-despliegue-inventario/FCDVT-288.doc` (export de Jira, 30-11-2026)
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
| `Req-FCDVT-288-despliegue-inventario/FCDVT-288.doc` | Export del ticket (Jira) al 30-11-2026 |
| `Req-FCDVT-288-despliegue-inventario/FCDVT-288_inventario_objetos_por_pais.xlsx` | **Inventario**: un bloque por país con los 13 objetos, el script de cada uno y una observación; hoja **Resumen** (conteos + checklist de despliegue) y hoja **Prerequisitos** (objetos que deben existir y no se crean) |
| `Req-FCDVT-288-despliegue-inventario/genera_inventario_objetos.py` | Genera el `.xlsx` con `py -3 genera_inventario_objetos.py`. Antes de escribir valida cada nombre de objeto contra los `.sql` de origen y aborta si algo no coincide |
| `Req-FCDVT-288-despliegue-inventario/FCDVT-288_verifica_objetos.sql` | Script SQL **solo lectura** de verificación post-instalación: 39 objetos creados, PKs, columnas de las DET, menús, prerrequisitos, triggers y `user_errors` de los 9 packages |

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
| 1 | INSERCIÓN · menú **460** "Ingreso de cierre de terminal Y masivo" | 1 fila en `VTA_FACOMENU` + 1 en `VTA_FACORELPERMEN` por perfil | `sql/FCDVT-14-carga-masiva-yz-faco/01_menu_ingreso_masivo_y.sql` |
| 2 | INSERCIÓN · menú **461** "Exportar cierres Y y Z" | 1 fila en `VTA_FACOMENU` + 1 en `VTA_FACORELPERMEN` por perfil | `sql/FCDVT-259-exporta-yz-faco/01_menu_exporta_yz.sql` |
| 3-4 | SECUENCIA | `SEQ_VTA_FACOCARGA_YZ`, `SEQ_VTA_FACOCARGA_YZ_LOG` | `sql/FCDVT-14-carga-masiva-yz-faco/02_tablas_carga_yz.sql` |
| 5-7 | TABLA | `VTA_FACOCARGA_YZ_DET` (`PK_VTA_FACOCARGA_YZ_DET`, 45 conceptos / 62 columnas), `…_RES`, `…_LOG` | `sql/FCDVT-14-carga-masiva-yz-faco/02_tablas_carga_yz.sql` |
| 8 | ÍNDICE | `IND_VTA_FACOCARGA_YZ_LOG_01` | `sql/FCDVT-14-carga-masiva-yz-faco/02_tablas_carga_yz.sql` |
| 9 | PACKAGE | `PKG_F8_CARGA_MASIVA_YZ_FACO` (Buscar, 56 columnas = 11 identificación + 45 conceptos) | `sql/FCDVT-14-carga-masiva-yz-faco/03_pkg_carga_masiva_yz_faco_spec.sql` + `04_…_body.sql` |
| 10 | PACKAGE | `PKG_F8_GRABA_MASIVA_YZ_FACO` (Cargar) | `sql/FCDVT-14-carga-masiva-yz-faco/04b_pkg_f8_graba_masiva_yz_faco_spec.sql` + `04c_…_body.sql` |
| 11 | PACKAGE | `PKG_F8_EXPORTA_MASIVA_YZ_FACO` (Exportar) | `sql/FCDVT-259-exporta-yz-faco/02_pkg_f8_exporta_masiva_yz_faco_spec.sql` + `03_…_body.sql` |
| 12-13 | GRANT/SINÓNIMO | execute de los 3 packages, select de las 3 tablas y sus sinónimos | `sql/FCDVT-14-carga-masiva-yz-faco/05_grants_sinonimos.sql` · `sql/FCDVT-259-exporta-yz-faco/04_grants_sinonimos.sql` |

## CHI · Falabella Chile — `FCDVT-1` (carga Z) + `FCDVT-285` (exportar Z)

| N° | Tipo | Objeto | Script |
|---|---|---|---|
| 1 | INSERCIÓN · menú **462** "Ingreso de cierre de terminal Z masivo" | 1 fila en `VTA_MENU` + 1 en `VTA_RELPERMEN` por perfil | `sql/FCDVT-1-carga-masiva-z-chi/01_menu_ingreso_masivo_z.sql` |
| 2 | INSERCIÓN · menú **463** "Exportar Cierres Z" | 1 fila en `VTA_MENU` + 1 en `VTA_RELPERMEN` por perfil | `sql/FCDVT-285-exporta-z-chi/01_menu_exporta_z.sql` |
| 3-4 | SECUENCIA | `SEQ_VTA_CARGA_Z`, `SEQ_VTA_CARGA_Z_LOG` | `sql/FCDVT-1-carga-masiva-z-chi/02_tablas_carga_z.sql` |
| 5-7 | TABLA | `VTA_CARGA_Z_DET` (`PK_VTA_CARGA_Z_DET`, 84 montos / 99 columnas), `…_RES`, `…_LOG` | `sql/FCDVT-1-carga-masiva-z-chi/02_tablas_carga_z.sql` |
| 8 | ÍNDICE | `IND_VTA_CARGA_Z_LOG_01` | `sql/FCDVT-1-carga-masiva-z-chi/02_tablas_carga_z.sql` |
| 9 | PACKAGE | `PKG_F8_CARGA_MASIVA_Z` (Buscar, 93 columnas = 9 identificación + 84 conceptos; **solo Z**, v2.2) | `sql/FCDVT-1-carga-masiva-z-chi/03_pkg_carga_masiva_z_spec.sql` + `04_…_body.sql` |
| 10 | PACKAGE | `PKG_F8_GRABA_MASIVA_Z` (Cargar) | `sql/FCDVT-1-carga-masiva-z-chi/04b_pkg_f8_graba_masiva_z_spec.sql` + `04c_…_body.sql` |
| 11 | PACKAGE | `PKG_F8_EXPORTA_MASIVA_Z` (Exportar) | `sql/FCDVT-285-exporta-z-chi/02_pkg_f8_exporta_masiva_z_spec.sql` + `03_…_body.sql` |
| 12-13 | GRANT/SINÓNIMO | ídem (execute, select y sinónimos) | `sql/FCDVT-1-carga-masiva-z-chi/05_grants_sinonimos.sql` · `sql/FCDVT-285-exporta-z-chi/04_grants_sinonimos.sql` |

## SFCL · Tottus Chile — `FCDVT-10` (carga Y/Z) + `FCDVT-287` (exportar Y/Z)

| N° | Tipo | Objeto | Script |
|---|---|---|---|
| 1 | INSERCIÓN · menú **460** "Ingreso de cierre de terminal Y masivo" | 1 fila en `VTA_SFCLMENU` + 1 en `VTA_SFCLRELPERMEN` por perfil | `sql/FCDVT-10-carga-masiva-yz-sfcl/01_menu_ingreso_masivo_y_sfcl.sql` |
| 2 | INSERCIÓN · menú **461** "Exportar Cierres Y y Z" | 1 fila en `VTA_SFCLMENU` + 1 en `VTA_SFCLRELPERMEN` por perfil | `sql/FCDVT-287-exporta-yz-sfcl/01_menu_exporta_yz_sfcl.sql` |
| 3-4 | SECUENCIA | `SEQ_VTA_SFCLCARGA_YZ`, `SEQ_VTA_SFCLCARGA_YZ_LOG` | `sql/FCDVT-10-carga-masiva-yz-sfcl/02_tablas_carga_yz_sfcl.sql` |
| 5-7 | TABLA | `VTA_SFCLCARGA_YZ_DET` (`PK_VTA_SFCLCARGA_YZ_DET`, 63 conceptos / 80 columnas), `…_RES`, `…_LOG` | `sql/FCDVT-10-carga-masiva-yz-sfcl/02_tablas_carga_yz_sfcl.sql` |
| 8 | ÍNDICE | `IND_VTA_SFCLCARGA_YZ_LOG_01` | `sql/FCDVT-10-carga-masiva-yz-sfcl/02_tablas_carga_yz_sfcl.sql` |
| 9 | PACKAGE | `PKG_F8_CARGA_MASIVA_YZ_SFCL` (Buscar, 74 columnas) | `sql/FCDVT-10-carga-masiva-yz-sfcl/03_pkg_carga_masiva_yz_sfcl_spec.sql` + `04_…_body.sql` |
| 10 | PACKAGE | `PKG_F8_GRABA_MASIVA_YZ_SFCL` (Cargar) | `sql/FCDVT-10-carga-masiva-yz-sfcl/04b_pkg_f8_graba_masiva_yz_sfcl_spec.sql` + `04c_…_body.sql` |
| 11 | PACKAGE | `PKG_F8_EXPORTA_MASIVA_YZ_SFCL` (Exportar) | `sql/FCDVT-287-exporta-yz-sfcl/02_pkg_f8_exporta_masiva_yz_sfcl_spec.sql` + `03_…_body.sql` |
| 12-13 | GRANT/SINÓNIMO | ídem (execute, select y sinónimos) | `sql/FCDVT-10-carga-masiva-yz-sfcl/05_grants_sinonimos.sql` · `sql/FCDVT-287-exporta-yz-sfcl/04_grants_sinonimos.sql` |

## Objetos que deben existir (no se crean)

| País | Objetos |
|---|---|
| FACO | `VTA_FACOLIBVTA`, `VTA_FACOZZZ`, `VTA_FACOTERMSTAT`, `VTA_FACOTERMSTATY`, `VTA_FACOTERMINALES`, `SEQ_VTA_FACOTEC`, `VTA_FACOLOCALES`, `VTA_FACOMENU`, `VTA_FACORELPERMEN`, trigger `TRG_VTA_FACOZZZ_I` |
| CHI | `VTA_LIBVTA`, `VTA_ZZZ`, `VTA_TERMSTAT`, `VTA_ESTATUS`, `VTA_TERMINALES`, `VTA_TEC_SEC`, `VTA_LOCALES`, `VTA_PAINT_Z` (pantallas/prechecks; el package v2 ya no lo lee), `TRG_VTA_ZZZ_I`, `VTA_MENU`, `VTA_RELPERMEN` |
| SFCL | `VTA_SFCLLIBVTA`, `VTA_SFCLZZZ`, `VTA_SFCLTERMSTAT`, `VTA_SFCLTERMSTATY`, `VTA_SFCLTERMINALES`, `VTA_SFCLTARJ`, `SEQ_VTA_SFCLTEC`, `VTA_SFCLLOCALES`, `VTA_SFCLMENU`, `VTA_SFCLRELPERMEN`, trigger `TRG_VTA_SFCLZZZ_I` |

El detalle de uso y el error que produce su ausencia está en la hoja **Prerequisitos**
del `.xlsx` y en `FCDVT-288_verifica_objetos.sql`.

## Orden de instalación (por país)

1. `00_prechecks.sql` — solo lectura (nombres libres, perfiles con el permiso de
   ingreso, secuencias, menú). En `FCDVT-1`, las secciones **11 a 15** deben dar
   **0 filas** en PROD (gate obligatorio).
2. `INSTALAR.sql` — `02` (tablas, secuencias e índice), `03`/`04` (Buscar) y
   `04b`/`04c` (Cargar). El package de Cargar usa `c_estado_ok` del de Buscar, así
   que **no se invierte el orden**. `02` es DDL directo no reejecutable (`ORA-00955`
   si la tabla ya existe y sigue con el resto).
3. `02`/`03` del ticket de exportación (`FCDVT-259`, `FCDVT-285` o `FCDVT-287`).
4. `01_menu_*.sql` — **solo junto con el exe nuevo**.
5. Grants/sinónimos (`05_grants_sinonimos.sql` y `04` del export) — **no aplica en
   este despliegue**: el exe se conecta con el mismo dueño de las `VTA_*`. Si
   cambiara el modelo, editar `-- EDITAR` y ejecutar como dueño/DBA (en CHI el `05`
   está todo comentado).
6. `06_pruebas.sql` / `05_pruebas.sql` — solo lectura, para verificar.
7. `FCDVT-288_verifica_objetos.sql` — solo lectura, verificación final.
8. `99_rollback.sql` — por partes (menú, objetos del prefijo, packages).

**PROD es instalación limpia (sin versiones previas):** no se ejecutan
`00_renombra_faco.sql`, `07_migra_det_ancha.sql` (SFCL) ni `07_migra_det_92a84.sql`
(CHI v1→v2); esas migraciones solo aplican a bases con versiones anteriores.

## Checklist de despliegue a PROD

- [ ] `Gversion` de `"3.4.9"` a `"3.4.10"` (`Módulo1.bas:203`) y `VTA_ULTVERSION`
      actualizado en los tres países.
- [ ] Exe compilado con `Form174`, `Form175`, `Form176` y `MDIForm1` (ramas 460/461/462/463).
- [ ] `00_prechecks.sql` de cada país ejecutado; en `FCDVT-1` secciones 11 a 15 = **0 filas**.
- [ ] Objetos instalados en orden por país (CHI, SFCL, FACO), sin invertir Buscar → Cargar.
- [ ] Permisos 460/461 (FACO y SFCL) y 462/463 (CHI) instalados **después** del exe.
- [ ] Grants/sinónimos: **no aplica** (mismo dueño).
- [ ] Prueba punta a punta por país: Buscar → Cargar → Exportar → recargar el CSV.
- [ ] `FCDVT-288_verifica_objetos.sql` sin faltantes ni objetos inválidos.
- [ ] `Cambios/archivos`, `Cambios/README.md` y `MANIFIESTO.md5` sincronizados;
      `MANIFIESTO_<ticket>.md5` regenerado y anotado en el Historial.

## Advertencias

- **Los permisos de menú solo se instalan con el exe nuevo.** Con el exe anterior,
  `SubBuscarOpcionMenu` (`MDIForm1.frm:1249`) manda el código al `Else` común
  (`:1537`), revienta el índice del botón y salta a `salir` (`:1589`), cortando la
  carga de los permisos siguientes del perfil (síntoma: "Problemas de comunicación
  con servidor, buscando información de perfiles 463").
- `VTA_SFCLCARGA_YZ_DETM` **ya no existe**: la eliminó `sql/FCDVT-10-carga-masiva-yz-sfcl/07_migra_det_ancha.sql`.
  En una instalación limpia no se crea (la `DET` ya nace ancha, con los 63 conceptos).
- `PKG_F8_CARGA_MASIVA_YZ`, `PKG_F8_GRABA_MASIVA_YZ` y `PKG_F8_EXPORTA_MASIVA_YZ`
  (sin sufijo de país) son la **versión vieja** de FACO; `sql/FCDVT-14-carga-masiva-yz-faco/00_renombra_faco.sql`
  los dropea si existen. No se reinstalan.
- En CHI, `FCDVT-1` v2.2 usa `VTA_CARGA_Z_DET` con **84 montos** y
  `c_encabezado` de **93 columnas** (9 + 84). `07_migra_det_92a84.sql` es solo
  para bases con la v1 instalada; **no se ejecuta en PROD**.
- Los triggers `TRG_VTA_ZZZ_I`, `TRG_VTA_SFCLZZZ_I` y `TRG_VTA_FACOZZZ_I` deben
  existir en PROD: ningún script de estos tickets los crea y su ausencia no da
  error, pero deja campos/movimientos sin calcular.
- Las homologaciones de `FCDVT-1` (`00_homologa_paint_z.sql`, `00_homologa_zzz.sql`)
  son **solo para desarrollo/test**, nunca para producción.
- El agente no ejecuta DDL/DML y en esta máquina no hay VB6: los scripts y los
  `.frm` se entregan sin compilar; los ejecuta e instala el usuario.

## Estado (21-12-2026)

- Base: FCDVT-14/10/1 y FCDVT-259/285/287 escritos. Probados en test el 27-11-2026
  (con exe compilado): FCDVT-10 Tottus, regresión FACO, FCDVT-259 y FCDVT-1.
  **Sin compilar ni ejecutar**: FCDVT-285, FCDVT-287, FCDVT-27 y FCDVT-32.
- FCDVT-1 va en **v2.2** (DET 84 montos / 99 columnas, encabezado 93 = 9 + 84).
- Exe: sin compilar en esta máquina.
- Inventario: regenerado el 21-12-2026 y validado contra los `.sql`; incluye
  `FCDVT-288_verifica_objetos.sql` (solo lectura). Sin cambios en exe ni en base.

## Historial

- **03-12-2026**: se crea `Req-FCDVT-288-despliegue-inventario/` con el inventario por país
  (`FCDVT-288_inventario_objetos_por_pais.xlsx`) y su generador
  (`genera_inventario_objetos.py`), y este índice. Sin cambios en exe ni en base.
- **21-12-2026**: se actualiza el inventario a FCDVT-1 v2.2 (84 montos / 93 columnas),
  se corrige el conteo de FACO (45 conceptos / 56 columnas totales), se amplía la hoja
  Prerequisitos (tablas y triggers existentes), se actualiza el checklist (gates
  `00_prechecks` 11–15, mismo dueño, instalación limpia sin migraciones) y se agrega
  `FCDVT-288_verifica_objetos.sql` (solo lectura). Sin cambios en exe ni en base.
