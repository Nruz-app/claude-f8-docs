# Modelo de datos e integraciones de F8 Automático (referencia)

Inventario por dominio de las tablas, packages, secuencias e integraciones externas que usa el exe. Se sacó de `CLAUDE.md` (§4.6 y §4.8) el 14-12-2026 para aligerarlo; las reglas de uso (verificar en el clon antes de escribir SQL, tablas por prefijo de país) siguen en `CLAUDE.md`.

Es un documento escrito a mano. La existencia real de cada objeto por esquema y prefijo está en `docs/ddl/MAPA_TABLAS_F8.md`, que **genera** `docs/ddl/tools/arma_clon.py` (no editarlo a mano).

## 1. Tablas por dominio

Las tablas por país se escriben aquí como `vta_<pfx>X`.

- **Parámetros**: `vta_<pfx>param` (el objeto más usado; clave `vta_ccodtipo` + `vta_ccodigo` → `vta_xglosa`, que se lee con `Fuctiondatoparam`), `vta_parametros` (por localización: versión, formato, prefijo), `vta_param`, `vta_facoparam` (usada directamente en `Form62`/`Form72`).
- **Seguridad**: `vta_users`, `vta_<pfx>perfiles`, `vta_<pfx>menu`, `vta_<pfx>relpermen`, `vis_adm_personas`, `mae_personas_falabella`, `VTA_LOG_SISTEMA`.
- **Venta y Z**: `vta_<pfx>locales` / `locales2`, `vta_<pfx>terminales`, `vta_<pfx>libvta` (libro de ventas), `vta_<pfx>zzz` / `vta_paint_z` / `vta_order_z` (estructura y validación de la Z), `vta_zvirtual`, `vta_<pfx>tarj` / `dettarj` / `detpago`.
- **Estado de terminales**: `vta_<pfx>termstat` (cierre Z), `termstaty` (cierres Y), `termstatesc`, `estatus`, `esttrx`.
- **Tesorería y sobres**: `vta_<pfx>tes`, `retiros`, `recuentotesor`, `sobreprd`, `prd` (carga de la transportadora), `prs`, `codprosegur`, `gruposprd`, `temp_cab` / `temp_cuerpo` / `temp_cue_ini` (cargas de escucha), `deporeci` y `procrecicladora` (recicladoras).
- **Compensaciones**: `vta_<pfx>movdet`, el detalle de movimientos con `vta_tipomov` de 2 letras (p. ej. `SN` sobre no enviado, `AF` atesoramiento fondo fijo, `ND`, `FN` factura no digitada, `NP` NC publicidad; ver `CierraTerminal` en `Form3.frm`). También `concepdif` (catálogo de conceptos), `difvend` / `relvendedor` (vendedor-cajero), `cartaaviso`, `compensacion`, `compdes`, `movdetcert` (certificados).
- **Cheques y moneda extranjera**: `vta_<pfx>cheques`, `vta_<pfx>_f8cheques`, `tes_ccheque`, `vta_<pfx>tasamda`, `vta_<pfx>recmex`, `cmn_mdareg`.
- **Banco**: `vta_<pfx>depbanco`, `conciliacion`, `pareo`, `cartola`, `cmn_bancosvs`.
- **Contabilidad**: `vta_<pfx>enviofoso`, `OF_CORP_AR_RECIBOS`, `OF_CORP_AR_INTERFACE`, `OF_CORP_GL_INTERFACE` (en `Ado_Conn_apps`), `sap_concepdif`, `sap_transportadora[_fr]`, `sap_asociacion_tienda[_fr]`, `vta_homologactactesap`, `vta_enviocontab_*`.
- **Depositaria Prosegur (API)**: `PROSEGUR_TRANSACTIONS` (sin prefijo de país; ver §4).

## 2. Paquetes PL/SQL

- acceso: `PKG_VTA_F8LV` (login, pareo banco, moneda extranjera SOAR) y `PKG_VTA_F8LV_NEW` (usuarios);
- días hábiles: `PKG_CMNFPI2`;
- recicladoras y recuento: `PKG_INT_F8_PROCREC`, `PKG_INT_F8_MEJORARECI`;
- compensación por diferencia no imputable y billetes falsos: `PKG_F8_COMPENSACION_DI`;
- interfaces de Oracle Financials: `PKG_OF_CORP_GL_INTERFACE`, `PKG_OF_CORP_AR_INTERFACE[_COL]`;
- SAP por empresa: `PKG_F8_INT_SAP`, `PKG_FR_F8_INT_SAP`, `PKG_FAIQ_F8_INT_SAP` y uno por empresa de Perú y Colombia (`PKG_<pfx>_F8_INT_SAP`: `FACO`, `SOCO`, `PER`, `FAOR`, `HTPE`, `HTOR`, `MAPE`, `MPAM`, `SPOR`). En `PKG_FACO_F8_INT_SAP`, el movimiento `CRACH` (Giros ACH, certificado tipo 71) envía los datos del cliente de `VTA_FACOMOVDET` tal cual: `mov_cta_bco` → `<CuentaBancaria>` (variable `VARCHAR2(20)`), `mov_clave_banco`, `mov_rut`, `mov_tipo_nif` y `mov_region`. Ver `README_FCDVT-64.md`;
- depositaria Prosegur: `F8_TRANSACC_DEPO_PKG`;
- otros: `PKG_CMP_PRS_TJE` (retenciones), `PKG_VTA_F8UYALL` (reporte Uruguay);
- los packages de los requerimientos recientes (carga y exportación masiva de cierres `PKG_F8_*_MASIVA_*`, cambio de fecha contable `PKG_F8_CAMBIA_FEC*`) están, con su pantalla y país, en `docs/REQUERIMIENTOS.md`.

## 3. Secuencias

`SEQ_VTA_*` (muchas por país, p. ej. `SEQ_VTA_<pfx>PRS`), `SEQ_OF_CORP_GL_INTERFACE`, `SEQ_SAP_*`, `SEQ_TES_*`.

## 4. Integraciones externas

- **Archivos de entrada**: se leen con `Open … For Input`:
  - depósitos y cartolas bancarias: `Form57`, `Form95`;
  - escucha de efectivo: `Form124`/`Form99`.

  Las cargas de sobres desde Excel usan `Workbooks.Open` (`Form81`, `Form133`, `Form155`, `Form171`).
- **Archivos de salida**: `Form37` (interfaz vendedor-cajero, que abre el resultado en `notepad`) y `Form126` (sobres pendientes Prosegur). Unos 78 formularios exportan a Excel.
- **Impresión directa** con el objeto `Printer`: libro de ventas (`Form24`, `Form79`), informes de conceptos (`Form15`, `Form26`, `Form36`) y recaudación (`Form88`, `Form89`).
- **Correo**: CDO en `Form89` (envío de recaudación).
- **Autoactualización**: `actuf8.exe` (ver `CLAUDE.md` §2).
- **Contabilización**: Oracle Financials ("FOSO") por `Ado_Conn_apps` (`Form62`; `Form72` para `SOAR`/`SOUY`) y SAP por los packages `PKG_*_INT_SAP`.
- **Depositaria Prosegur (API)**: tabla `PROSEGUR_TRANSACTIONS` (`VALIDA` 1 = hizo match con `VTA_TEMP_CAB`). Pantallas: `ButtonMenu.Key = "CECB"` → `Form172` → `Form173`, con rematch manual en `Form173.ExisteVtaTempEsc` (`F8_TRANSACC_DEPO_PKG.EXISTE_VTA_TEMPESC` vía `ADODB.Command`). Su `ErrHandler` no repone `mEjecutando = False`, así que después de un error las llamadas siguientes se saltan sin aviso. Modelo, flujo y el rematch automático de FSCC-12948: `docs/README_FSCC-12948.md`.
