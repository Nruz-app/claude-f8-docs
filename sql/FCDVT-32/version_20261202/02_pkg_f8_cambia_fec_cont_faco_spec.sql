-- VERSION DEL 02-12-2026 (sin fecha de venta). Solo para el rollback
-- parcial de 99_rollback.sql parte 4; la vigente es la de la carpeta padre.
-- ============================================================================
-- FCDVT-32 - Paso 02: spec del package PKG_F8_CAMBIA_FEC_CONT_FACO
-- Objeto : PKG_F8_CAMBIA_FEC_CONT_FACO (package NUEVO; NO toca
--          PKG_FACO_F8_INT_SAP). El nombre se abrevia porque
--          PKG_F8_CAMBIA_FECHA_CONTABLE_FACO pasa de 30 caracteres.
-- Exe    : Form159.btnActFecha_Click -> cambiarFechaContableFaco
--          -> PKG_F8_CAMBIA_FEC_CONT_FACO.prc_cambia_fecha_contable
--          Form159.btnEnviar_Click  -> obtenerFechaContableFaco
--          -> PKG_F8_CAMBIA_FEC_CONT_FACO.fnc_get_fecha_contable
--          (Form159.frm, marcas 02-12-2026 FCDVT-32)
-- Pais   : solo Falabella Colombia (vta_envioContab_faco / sap_enviados_faco)
-- Alcance: todas las operaciones. En la 22 (a_operacion = 'RC.') se cambian
--          D_FECHA_CONTABLE y N_IDPAREO; en las demas solo D_FECHA_CONTABLE.
-- Gemelo : PKG_F8_CAMBIA_FECHA_CONTABLE (FCDVT-27, Chile).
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

  -- Devuelve la fecha corregida de un paquete (override de POR ENVIAR), o
  -- NULL si no hay correccion. La usa Form159 al enviar.
  FUNCTION fnc_get_fecha_contable(p_numero_paquete IN VARCHAR2) RETURN DATE;

END PKG_F8_CAMBIA_FEC_CONT_FACO;
/
