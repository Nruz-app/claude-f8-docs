-- ============================================================================
-- FCDVT-27 - Paso 03: body del package PKG_F8_CAMBIA_FECHA_CONTABLE
-- Objeto : PKG_F8_CAMBIA_FECHA_CONTABLE (package NUEVO; NO toca PKG_FR_F8_INT_SAP)
-- Exe    : Form159.btnActFecha_Click -> cambiarFechaContableNueva
--          -> PKG_F8_CAMBIA_FECHA_CONTABLE.prc_cambia_fecha_contable
--          Form159.btnEnviar_Click  -> obtenerFechaContable
--          -> PKG_F8_CAMBIA_FECHA_CONTABLE.fnc_get_fecha_contable
--          (Form159.frm, marcas 01-12-2026 FCDVT-27)
-- Pais   : solo Falabella Chile (sap_enviados_fr / vta_cambio_fecha_contable)
-- Alcance: solo a_operacion = 'COMPENSA' (compensaciones)
-- Nota   : la fecha contable de "POR ENVIAR" se calcula como sysdate en cada
--          busqueda (PRC_INS_SEL_DOC_CONTAB7) y no hay fuente persistente; por
--          eso se guarda el override en VTA_CAMBIO_FECHA_CONTABLE y Form159 lo
--          aplica al enviar (PRC_INS_SAP_ENVIADOS). El A_ID_GUID de POR ENVIAR
--          es sys_guid() (cambia por busqueda), la clave estable es el paquete.
-- ============================================================================

CREATE OR REPLACE PACKAGE BODY PKG_F8_CAMBIA_FECHA_CONTABLE AS

  PROCEDURE prc_cambia_fecha_contable(
    p_estado          IN VARCHAR2,
    p_numero_paquete  IN VARCHAR2,
    p_id_guid         IN VARCHAR2,
    p_nueva_fecha     IN VARCHAR2
  ) IS
  BEGIN

    IF p_estado = 'CON ERROR EN SAP' THEN
      -- Replica el comportamiento que ya tenia el exe (PKG_FR_F8_INT_SAP.
      -- PRC_UPDATE_F8_FECHA_CONTABLE) para compensaciones: actualiza la fecha
      -- contable del registro que esta en sap_enviados_fr.
      UPDATE sap_enviados_fr e
         SET e.d_fecha_contable = to_date(p_nueva_fecha, 'yyyymmdd')
       WHERE e.a_id_guid = p_id_guid
         AND e.a_numero_paquete = p_numero_paquete
         AND e.a_operacion = 'COMPENSA'
         AND e.a_estado = 'CON ERROR EN SAP';

    ELSIF p_estado = 'POR ENVIAR' THEN
      -- Guarda (o actualiza) el override de la fecha contable del paquete. La
      -- aplica Form159 al enviar el paquete a SAP.
      MERGE INTO vta_cambio_fecha_contable t
      USING (SELECT p_numero_paquete AS a_numero_paquete FROM dual) s
         ON (t.a_numero_paquete = s.a_numero_paquete)
       WHEN MATCHED THEN UPDATE
          SET t.d_fecha_contable = to_date(p_nueva_fecha, 'yyyymmdd'),
              t.d_fecha_modificacion = sysdate
       WHEN NOT MATCHED THEN INSERT
          (t.a_numero_paquete, t.d_fecha_contable, t.d_fecha_modificacion)
          VALUES
          (s.a_numero_paquete, to_date(p_nueva_fecha, 'yyyymmdd'), sysdate);

    END IF;

    COMMIT;

  END prc_cambia_fecha_contable;

  FUNCTION fnc_get_fecha_contable(p_numero_paquete IN VARCHAR2) RETURN DATE IS
    v_fecha DATE;
  BEGIN
    SELECT d_fecha_contable
      INTO v_fecha
      FROM vta_cambio_fecha_contable
     WHERE a_numero_paquete = p_numero_paquete;
    RETURN v_fecha;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN NULL;
  END fnc_get_fecha_contable;

END PKG_F8_CAMBIA_FECHA_CONTABLE;
/
