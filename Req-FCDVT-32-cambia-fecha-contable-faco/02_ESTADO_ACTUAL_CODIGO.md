# FCDVT-32 — Estado actual del código (AS-IS verificado)

Todo lo de este documento se leyó en el fuente o en el clon. Las líneas de `Form159.frm` son las del **archivo actual** (ya con FCDVT-27 y FCDVT-32); el código anterior a FCDVT-32 está en `FTEPROD/Form159.frm.bak_FCDVT-32` y el de producción en `docs/Cambios/PROD/Form159.frm`. Las líneas de los packages son del clon de desarrollo `docs/ddl/desa_2026-10-26/objetos/PACKAGE_BODY/` (los bodies no están en test; la spec de `PKG_FACO_F8_INT_SAP` es igual en los dos ambientes).

---

## 1. Cómo se llega a la pantalla

- `MDIForm1.Toolbar1_ButtonMenuClick`, clave `"buscarTienda"` → `Form159.Show 1` (`MDIForm1.frm:1954-1955`).
- `Form159.Form_Load` (`:1053`) carga locales, operaciones, tipo de fecha y estados (`sap_estadoenvios`, `:1409`).
- Operaciones de Colombia: `cargaOperaciones`, rama `FACO` (`:1169`): `VTA_FACOCONCEPDIF` ∩ `SAP_CONCEPDIF` (`cod_pais = 'FACO'`) más los códigos `6xx` de `vta_facoparam` tipo 60.

## 2. Búsqueda (POR ENVIAR y CON ERROR EN SAP)

- `listarAsociacion` (`:1451`) genera `c_idbusqueda` aleatorio y llama a `cargarTabla` (`:1963`) → `pkg_FACO_f8_int_sap.prc_ins_sel_doc_contab7(...)`, que **inserta** en `VTA_ENVIOCONTAB_FACO`.
- La pantalla lee `vta_envioContab_FACO` por `c_idbusqueda` y al terminar llama a `borrarBusqueda` (`:2529`) → `FNC_BORRA_BUSQUEDA`: **la tabla es temporal**.
- Columnas de la grilla (`listarAsociacion`): 1 paquete, 2 operación, 4 `N_IDPAREO` (título "Fech Con." en la 22, "Fech Car." en las demás), 10 `D_FECHA_CONTABLE` (título "Fech Envio." en la 22, "Fech Con." en las demás), 11 guid, 14 estado, 19 check en POR ENVIAR / N° SAP en CON ERROR, 21 check en CON ERROR.

### Qué calcula `PRC_INS_SEL_DOC_CONTAB7` (FACO, desa)

| Operación | Línea | Paquete | `N_IDPAREO` | `D_FECHA_CONTABLE` | Operación grabada |
|---|---|---|---|---|---|
| 22 POR ENVIAR | 255-290 | `REC-<fvta>-<fdep>-<sobre>-<local>-<BP>` | `prv_fechadep` (`yyyymmdd`) | **`SYSDATE`** | `'RC.'` |
| 1 VC | 428+ | `COM-VC-<fecha>-<local>-<rut>` | 0 | fecha de venta | `'COMPENSA'` |
| 3 CA | 623+ | `COM-CA-<fecha>-<local>` | 0 | fecha del movimiento | `'COMPENSA'` |
| 8 DI y 6xx | 822+ | `COM-<tipomov>-<fecha>-<local>` | 0 | fecha del movimiento (`mov_fecha` / `mov_fechareg`) | `'COMPENSA'` |
| CON ERROR EN SAP (todas) | 358+ y equivalentes | el de `SAP_ENVIADOS_FACO` | el grabado | el grabado | el grabado |

- `A_ID_GUID` en POR ENVIAR es `sys_guid()`: cambia en cada búsqueda. **La clave estable es el paquete.**
- CON ERROR EN SAP de la 22 filtra `a_movimiento = 'ECH'` y devuelve la operación como literal `'RC.'` (no lee `e.a_operacion`). El tipo de fecha "Fecha Contable" filtra por `to_date(n_idpareo)` (`:381-385`).

## 3. Envío

- `btnEnviar_Click` (`:691`): recorre la grilla; si la fila no está `ENVIADO` y está marcada:
  - POR ENVIAR → `enviarSap` (`:2346`) → `PKG_FACO_F8_INT_SAP.PRC_INS_SAP_ENVIADOS` (body `:5577`), que inserta en `SAP_ENVIADOS_FACO` con estado `POR ENVIAR A SAP`. Firma: `N_IDPAREO NUMBER`, `D_FECHA_CONTABLE DATE`; el exe pasa `pareo` (texto `yyyymmdd`) y `fechCont` con `Format(..., "dd/MMMM/yyyy")`.
  - CON ERROR EN SAP → `cambiarEstado` (`:2400`) → `PRC_UPDATE_F8(guid, op)` (body `:6587`): `a_estado = 'POR ENVIAR A SAP'` y borra el log de error. **El reenvío ya existía.**
- El envío real a SAP lo hace un proceso externo que lee `SAP_ENVIADOS_FACO` en `POR ENVIAR A SAP` (**SUPUESTO**: el llamador de `PRC_LOGCAB_F8` no está en el package).

## 4. Qué fecha recibe SAP (dato clave)

`PKG_FACO_F8_INT_SAP.PRC_LOGCAB_F8` (body `:5651`) arma la cabecera XML:

| Tipo | Línea | `FechaContDocumento` / `Ejercicio` / `MesContable` salen de |
|---|---|---|
| `RECAUDACION` (la 22) | 5663-5672 | **`N_IDPAREO`** (`yyyymmdd` → `yyyy-MM-dd`) |
| `COMPENSACION` (las demás) | 5686-5691 | **`D_FECHA_CONTABLE`** |

Consecuencia: en la 22, cambiar solo "Fech Envío" (`D_FECHA_CONTABLE`) **no** cambiaría la fecha contable que ve SAP. Hay que cambiar `N_IDPAREO`. La decisión del usuario (cambiar las dos) coincide con esto.

## 5. Bloqueos que había para la 22 en CON ERROR EN SAP (antes de FCDVT-32)

| Lugar | Línea actual | Qué hacía (rama "resto de países", incluye FACO) |
|---|---|---|
| `cmbOpera_Click` | `:1008-1016` | Elegir la 22 con estado CON ERROR desactivaba Enviar |
| `listarAsociacion` | `:1926-1934` | Al terminar la búsqueda, 22 + CON ERROR desactivaba Enviar |
| `Grid1_Click` | `:2085-2090` | "Todos" no marcaba en 22 + CON ERROR |
| `Grid1_DblClick` | `:2294-2299` | No se podía marcar una fila en 22 + CON ERROR |

Además, `cmbEstado_Click` no tenía rama para FACO: la rama `Else` interna (`'XINTEC CCG`) estaba dentro de `If (Flg_Pais$ = "")` y nunca se ejecutaba. `btnActFecha` (diseñador: `Visible = False`) no se mostraba nunca en Colombia.

## 6. Lo que ya existía y se reutiliza

- Botón `btnActFecha`, cuadro oculto `Txtfechacontable` y modal `FrmFechaContable` (`CmdAceptar_Click` copia el DTPicker a `Form159.Txtfechacontable`, `CmdCancelar_Click` lo deja vacío: `FrmFechaContable.frm:73-80`).
- El mecanismo de override de FCDVT-27 (`cambiarFechaContableNueva`, `obtenerFechaContable`, `Form159.frm:2625-2692`) como molde.
