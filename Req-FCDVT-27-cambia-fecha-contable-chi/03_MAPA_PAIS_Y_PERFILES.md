# FCDVT-27 — País, tablas y perfiles

## 1. País

- En `Form159`, Falabella Chile es `Flg_Pais$ = ""` (en otras pantallas puede llegar como `"CHI"`; aquí todas las ramas de Chile preguntan `= ""`).
- Los objetos SAP de Chile llevan sufijo `_FR`: `PKG_FR_F8_INT_SAP`, `VTA_ENVIOCONTAB_FR`, `SAP_ENVIADOS_FR`, `VTA_SAP_ENVIALOG_FR`. `VTA_ENVIOCONTAB` y `PKG_F8_INT_SAP` (citados en el Jira) son de Tottus (`SFCL`).

## 2. Objetos

| Objeto | Tipo | Rol |
|---|---|---|
| `VTA_ENVIOCONTAB_FR` | tabla | Grilla temporal |
| `SAP_ENVIADOS_FR` | tabla | Enviados y con error (21 col.; `A_NUMERO_PAQUETE` VARCHAR2(50) en test) |
| `PKG_FR_F8_INT_SAP` | package | Búsqueda, envío, reenvío, `PRC_UPDATE_F8_FECHA_CONTABLE`, XML |
| `VTA_CAMBIO_FECHA_CONTABLE` | tabla **nueva** | Override por paquete (VARCHAR2(100)) |
| `PKG_F8_CAMBIA_FECHA_CONTABLE` | package **nuevo** | Cambiar fecha / leer override |

## 3. Perfiles

| Constante (`Módulo1.bas`) | Valor | Línea |
|---|---|---|
| `PERFIL_USER_ADM` | 9 | `:173` |
| `PERFIL_USER_CTRCAJACENTRAL` | -14 | `:179` |

En duro en `btnActFecha_Click` (`:572`) y `cmbEstado_Click` (`:858`, `:895`). No hay permiso de menú nuevo (la pantalla se abre con `buscarTienda`, `MDIForm1.frm:1954`).

## 4. Usuario de base

En test el exe usa `UINTRANETTS`, con sinónimos privados a los objetos de `INTRANETTS`. El package nuevo necesita grant y sinónimo (`docs/sql/FCDVT-27-cambia-fecha-contable-chi/04_grants_sinonimos.sql`, corregido el 02-12-2026).
