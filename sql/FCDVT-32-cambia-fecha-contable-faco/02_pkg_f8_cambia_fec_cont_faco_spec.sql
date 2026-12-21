-- ============================================================================
-- FCDVT-32 - Paso 02: spec del package PKG_F8_CAMBIA_FEC_CONT_FACO
-- Objeto : PKG_F8_CAMBIA_FEC_CONT_FACO (package NUEVO; NO toca
--          PKG_FACO_F8_INT_SAP). El nombre se abrevia porque
--          PKG_F8_CAMBIA_FECHA_CONTABLE_FACO pasa de 30 caracteres.
-- Exe    : Form159.btnActFecha_Click -> cambiarFechasFaco
--          -> PKG_F8_CAMBIA_FEC_CONT_FACO.prc_cambia_fechas
--          Form159.btnEnviar_Click  -> obtenerFechaContableFaco
--          -> PKG_F8_CAMBIA_FEC_CONT_FACO.fnc_get_fecha_contable
--          Form159.btnEnviar_Click  -> obtenerFechaIdPareoFaco
--          -> PKG_F8_CAMBIA_FEC_CONT_FACO.fnc_get_fecha_idpareo
--          (Form159.frm, marcas 02-12-2026 y 11-12-2026 FCDVT-32)
-- Pais   : solo Falabella Colombia (vta_envioContab_faco / sap_enviados_faco)
-- Alcance: todas las operaciones. En la 22 (a_operacion = 'RC.') el exe puede
--          corregir D_FECHA_CONTABLE ("Fech Envio.") y N_IDPAREO ("Fech Con.");
--          en las demas solo D_FECHA_CONTABLE.
-- Gemelo : PKG_F8_CAMBIA_FECHA_CONTABLE (FCDVT-27, Chile).
-- Hist.  09-12-2026: prc_cambia_fechas recibia fecha contable y fecha de venta y
--          fnc_get_fecha_venta devolvia la venta corregida. 11-12-2026: la
--          venta deja de corregirse; el segundo parametro de prc_cambia_fechas
--          es el N_IDPAREO y fnc_get_fecha_venta se reemplaza por
--          fnc_get_fecha_idpareo.
-- ============================================================================

CREATE OR REPLACE PACKAGE PKG_F8_CAMBIA_FEC_CONT_FACO AS

  -- Cambia la fecha de un paquete antes de enviarlo (o reenviarlo) a SAP.
  -- p_estado         : 'POR ENVIAR'       -> guarda el override en
  --                                          VTA_FACOCAMBIO_FECHA_CONTABLE
  --                    'CON ERROR EN SAP' -> actualiza SAP_ENVIADOS_FACO
  -- p_numero_paquete : a_numero_paquete (clave estable)
  -- p_id_guid        : a_id_guid de la fila (solo se usa en CON ERROR EN SAP)
  -- p_nueva_fecha    : nueva fecha, formato 'yyyymmdd' (NLS-independiente)
  PROCEDURE prc_cambia_fecha_contable(
    p_estado          IN VARCHAR2,
    p_numero_paquete  IN VARCHAR2,
    p_id_guid         IN VARCHAR2,
    p_nueva_fecha     IN VARCHAR2
  );

  -- Devuelve D_FECHA_CONTABLE corregida de un paquete (override de POR ENVIAR),
  -- o NULL si no hay correccion. La usa Form159 al enviar.
  FUNCTION fnc_get_fecha_contable(p_numero_paquete IN VARCHAR2) RETURN DATE;

  -- FCDVT-32 (11-12-2026): Colombia en POR ENVIAR corrige la fecha contable
  -- (D_FECHA_CONTABLE, col 10) y/o el N_IDPAREO (col 4, operacion 22) del
  -- paquete (override en VTA_FACOCAMBIO_FECHA_CONTABLE).
  -- p_fecha_contable : 'yyyymmdd' o NULL (no se cambia: conserva la guardada)
  -- p_fecha_idpareo  : 'yyyymmdd' o NULL (no se cambia: conserva la guardada)
  -- Las dos NULL: ORA-20002 y no se graba.
  -- La regla "la fecha contable no puede ser igual a la fecha de venta" la
  -- valida el exe antes de grabar (la tabla ya no guarda la fecha de venta).
  PROCEDURE prc_cambia_fechas(
    p_numero_paquete  IN VARCHAR2,
    p_fecha_contable  IN VARCHAR2,
    p_fecha_idpareo   IN VARCHAR2
  );

  -- Devuelve el N_IDPAREO corregido de un paquete (col 4 de la operacion 22),
  -- o NULL si no hay correccion. La usa Form159 al enviar.
  FUNCTION fnc_get_fecha_idpareo(p_numero_paquete IN VARCHAR2) RETURN DATE;

END PKG_F8_CAMBIA_FEC_CONT_FACO;
/
