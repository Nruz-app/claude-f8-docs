# FCDVT-32 — País, tablas y perfiles

## 1. País

| Variable | Valor en Colombia | Uso en `Form159` |
|---|---|---|
| `Flg_Pais$` | `"FACO"` | Todas las ramas nuevas de FCDVT-32 preguntan `Flg_Pais$ = "FACO"` |
| `PAIS$` | `"FACO"` | No se usa en las ramas nuevas |

- `Form159` arma los nombres con `Flg_Pais$`: `pkg_FACO_f8_int_sap`, `vta_envioContab_FACO`, `sap_asociacion_tienda_FACO`.
- En la rama genérica (`Else`) de `cmbOpera_Click`, `listarAsociacion`, `Grid1_Click` y `Grid1_DblClick` conviven FACO y Perú (PER, FAOR, FAIQ, HTPE, MAPE, MPAM, SPOR). Por eso los cambios agregan `Flg_Pais$ <> "FACO"` / `Or Flg_Pais$ = "FACO"`: **Perú no cambia**.

## 2. Tablas y objetos de Colombia que intervienen

| Objeto | Tipo | Rol | Verificado |
|---|---|---|---|
| `VTA_ENVIOCONTAB_FACO` | tabla | Grilla temporal de la búsqueda | clon test (24 col.) |
| `SAP_ENVIADOS_FACO` | tabla | Lo enviado / con error; se actualiza en CON ERROR | clon test (21 col., índice `IDX_SAP_ENVIADOS_FACO (A_NUMERO_PAQUETE, A_ID_GUID)`, sin triggers) |
| `PKG_FACO_F8_INT_SAP` | package | Búsqueda, envío, reenvío, XML | spec en test, body en desa |
| `VTA_FACOCAMBIO_FECHA_CONTABLE` | tabla **nueva** | Override por paquete | no existe en el clon (nombre libre) |
| `PKG_F8_CAMBIA_FEC_CONT_FACO` | package **nuevo** | Cambiar fecha / leer override | no existe en el clon (nombre libre) |

## 3. Perfiles

| Constante (`Módulo1.bas`) | Valor | Línea |
|---|---|---|
| `PERFIL_USER_ADM` | 9 | `:173` |
| `PERFIL_USER_CTRCAJACENTRAL` | -14 | `:179` |

- Es el mismo filtro que FCDVT-27 (**SUPUESTO D-04**: no se confirmó para Colombia). Si negocio pide otros perfiles, cambian las dos condiciones de `cmbEstado_Click` (`:877` y `:907`) y la de `btnActFecha_Click` (`:572`), que es común a los dos países.
- No hay permiso de menú nuevo: la pantalla ya se abre con la clave `buscarTienda` del toolbar.

## 4. Usuario de base

- En test el exe se conecta como `UINTRANETTS` y los objetos son de `INTRANETTS`; cada objeto tiene un **sinónimo privado** para el usuario del exe (p. ej. `test_2026-10-26/objetos/SYNONYM/PKG_FACO_F8_INT_SAP.sql`). El package nuevo necesita grant **y** sinónimo (`docs/sql/FCDVT-32-cambia-fecha-contable-faco/04_grants_sinonimos.sql`).
