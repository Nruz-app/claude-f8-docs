-- ============================================================================
-- FCDVT-27 - Paso 02: spec del package PKG_F8_CAMBIA_FECHA_CONTABLE
-- Objeto : PKG_F8_CAMBIA_FECHA_CONTABLE (package NUEVO; NO toca PKG_FR_F8_INT_SAP)
-- Exe    : Form159.btnActFecha_Click -> cambiarFechaContableNueva
--          -> PKG_F8_CAMBIA_FECHA_CONTABLE.prc_cambia_fecha_contable
--          Form159.btnEnviar_Click  -> obtenerFechaContable
--          -> PKG_F8_CAMBIA_FECHA_CONTABLE.fnc_get_fecha_contable
--          (Form159.frm, marcas 01-12-2026 FCDVT-27)
-- Pais   : solo Falabella Chile (vta_envioContab_fr / sap_enviados_fr)
-- Alcance: solo a_operacion = 'COMPENSA' (compensaciones)
-- ============================================================================

CREATE OR REPLACE PACKAGE PKG_F8_CAMBIA_FECHA_CONTABLE AS

  -- Cambia la fecha contable de un paquete de compensacion antes de enviarlo a SAP.
  -- p_estado         : 'POR ENVIAR'       -> guarda el override en VTA_CAMBIO_FECHA_CONTABLE
  --                    'CON ERROR EN SAP' -> actualiza sap_enviados_fr (mismo
  --                                          comportamiento que el exe ya tenia)
  -- p_numero_paquete : a_numero_paquete (clave estable; ej. 'COM-VC-20260123-2103')
  -- p_id_guid        : a_id_guid de la fila (solo se usa en CON ERROR EN SAP)
  -- p_nueva_fecha    : nueva fecha contable, formato 'yyyymmdd' (NLS-independiente)
  PROCEDURE prc_cambia_fecha_contable(
    p_estado          IN VARCHAR2,
    p_numero_paquete  IN VARCHAR2,
    p_id_guid         IN VARCHAR2,
    p_nueva_fecha     IN VARCHAR2
  );

  -- Devuelve la fecha contable corregida de un paquete (override de POR ENVIAR),
  -- o NULL si no hay correccion. La usa Form159 al enviar.
  FUNCTION fnc_get_fecha_contable(p_numero_paquete IN VARCHAR2) RETURN DATE;

END PKG_F8_CAMBIA_FECHA_CONTABLE;
/
