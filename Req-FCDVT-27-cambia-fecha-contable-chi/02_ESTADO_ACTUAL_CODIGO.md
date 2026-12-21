# FCDVT-27 — Estado actual del código (AS-IS verificado)

Producción = `docs/Cambios/PROD/Form159.frm` (md5 `2085ea41…`). Líneas de `Form159.frm` = archivo actual (con FCDVT-27 y FCDVT-32). Líneas de package = clon de desarrollo `docs/ddl/desa_2026-10-26/objetos/PACKAGE_BODY/PKG_FR_F8_INT_SAP.sql`.

---

## 1. "Actualiza Fecha" en producción (antes de FCDVT-27)

- `btnActFecha` (diseñador `Visible = False`) se mostraba solo en Chile y solo en **CON ERROR EN SAP** (`cmbEstado_Click`, código comentado en `:852-856` y `:889-893`).
- `btnActFecha_Click` abría `FrmFechaContable`, pedía confirmación y, para cada fila marcada en col 21 con estado CON ERROR EN SAP, llamaba a `cambiarFechaContable(Guid, operacion, fecha, paquete)` (`:2592`) → `PKG_FR_F8_INT_SAP.PRC_UPDATE_F8_FECHA_CONTABLE`.
  - `COMPENSA` → fecha `dd/MM/yyyy`; el procedimiento hace `UPDATE sap_enviados_fr SET d_fecha_contable = to_date(..,'dd-mm-yyyy')`.
  - Otras operaciones → fecha `yyyymmdd`; el procedimiento hace `UPDATE sap_enviados_fr SET n_idpareo = to_number(..)` (body `:7219-7245`).
- No había nada para POR ENVIAR ni control de perfil.

## 2. Búsqueda POR ENVIAR (Chile)

- `listarAsociacion` → `cargarTabla` → `PKG_FR_F8_INT_SAP.PRC_INS_SEL_DOC_CONTAB7`, que inserta en `VTA_ENVIOCONTAB_FR`; `borrarBusqueda` la vacía al final (tabla temporal). En Chile `idAleatorio` está fijo en `16900`.
- Compensaciones (op. 1 `:599`, op. 3 `:1059`, op. 8 `:1276` y equivalentes): `D_FECHA_CONTABLE = trunc(sysdate)`, paquete `COM-<tipomov>-<fecha>-<local>` (estable), `A_ID_GUID = sys_guid()` (cambia por búsqueda), operación `'COMPENSA'`.
- Recaudación (op. 22 `:187-212`, op. 9830 `:290+`): operación `'REC.'`, `N_IDPAREO = D_FECHA_CONTABLE = prv_fechacontable`, paquete `REC-<fvta>-<fcont>-<sobre>-16900-<BP>`.

## 3. Envío y reenvío

- POR ENVIAR → `enviarSap` → `PKG_FR_F8_INT_SAP.PRC_INS_SAP_ENVIADOS` (inserta en `SAP_ENVIADOS_FR`).
- CON ERROR EN SAP → `cambiarEstado` → `PRC_UPDATE_F8` (vuelve a `POR ENVIAR A SAP`).
- Op. 22 en CON ERROR EN SAP: las filas **no se pueden marcar** (`Grid1_Click :2059`, `Grid1_DblClick :2249`, condición `codOpera <> 22`), aunque Enviar está habilitado desde GSCFIN-2993 (`listarAsociacion :1921-1922`).

## 4. Qué fecha recibe SAP en Chile (dato clave)

`PRC_LOGCAB_F8` (body `:6004`) clasifica con `DECODE(SAP.A_OPERACION, 'REC.', 'RECAUDACION2', 'COMPENSACION')` (`:6015`):

| Tipo | Línea | `FechaContDocumento` sale de |
|---|---|---|
| `RECAUDACION` | `:6030` | `N_IDPAREO` — **rama inalcanzable**: el `DECODE` nunca devuelve `'RECAUDACION'` |
| `RECAUDACION2` (`REC.`) | `:6062` | `D_FECHA_CONTABLE` |
| `COMPENSACION` | `:6093` | `D_FECHA_CONTABLE` |

Consecuencias:
- Para compensaciones, cambiar `D_FECHA_CONTABLE` (lo que hace FCDVT-27) es exactamente lo que SAP recibe. CA-4 se cumple.
- Para recaudación, el camino de producción restaurado graba la fecha en `N_IDPAREO`, que SAP **no** usa como fecha contable. Ver `09` §2.

## 5. Por qué POR ENVIAR necesita una tabla nueva

- No hay registro persistente: `VTA_ENVIOCONTAB_FR` es temporal y la fecha es `trunc(sysdate)` en cada búsqueda.
- `PRC_UPDATE_F8_FECHA_CONTABLE` actualiza `SAP_ENVIADOS_FR`, donde POR ENVIAR todavía no existe.
- La clave estable es el paquete; el guid no sirve.
