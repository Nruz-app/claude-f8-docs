-- ============================================================================
-- FCDVT-32 - Paso 03: body del package PKG_F8_CAMBIA_FEC_CONT_FACO
-- Objeto : PKG_F8_CAMBIA_FEC_CONT_FACO (package NUEVO; NO toca
--          PKG_FACO_F8_INT_SAP)
-- Exe    : Form159.btnActFecha_Click -> cambiarFechaContableFaco
--          -> PKG_F8_CAMBIA_FEC_CONT_FACO.prc_cambia_fecha_contable
--          Form159.btnEnviar_Click  -> obtenerFechaContableFaco
--          -> PKG_F8_CAMBIA_FEC_CONT_FACO.fnc_get_fecha_contable
--          (Form159.frm, marcas 02-12-2026 FCDVT-32)
--          09-12-2026: cambiarFechasFaco -> prc_cambia_fechas y
--          obtenerFechaVentaFaco -> fnc_get_fecha_venta (fecha de venta,
--          Colombia POR ENVIAR; requiere el paso 01b)
-- Pais   : solo Falabella Colombia (sap_enviados_faco /
--          vta_facocambio_fecha_contable)
-- Nota   : en POR ENVIAR, PKG_FACO_F8_INT_SAP.PRC_INS_SEL_DOC_CONTAB7 arma la
--          grilla en vta_envioContab_faco (temporal, se borra al terminar la
--          busqueda) y en la operacion 22 calcula D_FECHA_CONTABLE = SYSDATE.
--          Por eso se guarda el override por paquete y Form159 lo aplica al
--          enviar (PRC_INS_SAP_ENVIADOS). En CON ERROR EN SAP el registro ya
--          esta en SAP_ENVIADOS_FACO: se actualiza ahi y luego el reenvio
--          (PRC_UPDATE_F8) lo deja en 'POR ENVIAR A SAP' con la fecha nueva.
-- ============================================================================

CREATE OR REPLACE PACKAGE BODY PKG_F8_CAMBIA_FEC_CONT_FACO AS

  PROCEDURE prc_cambia_fecha_contable(
    p_estado          IN VARCHAR2,
    p_numero_paquete  IN VARCHAR2,
    p_id_guid         IN VARCHAR2,
    p_nueva_fecha     IN VARCHAR2
  ) IS
  BEGIN

    IF p_estado = 'CON ERROR EN SAP' THEN
      -- Fecha contable de todas las operaciones; en la 22 tambien la
      -- "Fech Con." (N_IDPAREO, yyyymmdd), que es la que filtra el tipo de
      -- fecha FECHA_CONTABLE de la busqueda y la que PRC_LOGCAB_F8 manda a SAP
      -- como fecha contable del documento. La 22 se graba como 'RC.'; se
      -- acepta tambien 'REC.' (valor que PKG_FACO_F8_INT_SAP conoce en
      -- PRC_LOGDET_F8_D) y el movimiento 'ECH' que filtra su busqueda.
      UPDATE sap_enviados_faco e
         SET e.d_fecha_contable = to_date(p_nueva_fecha, 'yyyymmdd'),
             e.n_idpareo = CASE
                             WHEN e.a_operacion IN ('RC.', 'REC.')
                               OR e.a_movimiento = 'ECH' THEN to_number(p_nueva_fecha)
                             ELSE e.n_idpareo
                           END,
             e.d_fecha_update = trunc(sysdate)
       WHERE e.a_id_guid = p_id_guid
         AND e.a_numero_paquete = p_numero_paquete
         AND e.a_estado = 'CON ERROR EN SAP';

      -- Si el registro ya no esta CON ERROR EN SAP (otro usuario lo reenvio
      -- despues de la busqueda) no se cuenta como actualizado: Form159 muestra
      -- el error y no lo suma.
      IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20001,
          'FCDVT-32: el paquete ' || p_numero_paquete ||
          ' ya no esta CON ERROR EN SAP; vuelva a buscar.');
      END IF;

    ELSIF p_estado = 'POR ENVIAR' THEN
      -- Guarda (o actualiza) el override de la fecha del paquete. Lo aplica
      -- Form159 al enviar el paquete a SAP.
      MERGE INTO vta_facocambio_fecha_contable t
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
      FROM vta_facocambio_fecha_contable
     WHERE a_numero_paquete = p_numero_paquete;
    RETURN v_fecha;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN NULL;
  END fnc_get_fecha_contable;

  -- FCDVT-32 (09-12-2026): fecha contable y/o fecha de venta (POR ENVIAR).
  -- NULL en un parametro = esa fecha no se cambia (NVL conserva la guardada).
  -- Form159 aplica la fecha de venta al enviar (PRC_INS_SAP_ENVIADOS recibe
  -- D_FECHA_VENTA tal cual la manda el exe).
  PROCEDURE prc_cambia_fechas(
    p_numero_paquete  IN VARCHAR2,
    p_fecha_contable  IN VARCHAR2,
    p_fecha_venta     IN VARCHAR2
  ) IS
    v_contable DATE;
    v_venta    DATE;
    v_cont_fin DATE;
    v_vta_fin  DATE;
  BEGIN

    IF p_fecha_contable IS NULL AND p_fecha_venta IS NULL THEN
      RAISE_APPLICATION_ERROR(-20002,
        'FCDVT-32: no se indico ninguna fecha para el paquete ' ||
        p_numero_paquete || '.');
    END IF;

    v_contable := to_date(p_fecha_contable, 'yyyymmdd');
    v_venta    := to_date(p_fecha_venta, 'yyyymmdd');

    MERGE INTO vta_facocambio_fecha_contable t
    USING (SELECT p_numero_paquete AS a_numero_paquete FROM dual) s
       ON (t.a_numero_paquete = s.a_numero_paquete)
     WHEN MATCHED THEN UPDATE
        SET t.d_fecha_contable = NVL(v_contable, t.d_fecha_contable),
            t.d_fecha_venta = NVL(v_venta, t.d_fecha_venta),
            t.d_fecha_modificacion = sysdate
     WHEN NOT MATCHED THEN INSERT
        (t.a_numero_paquete, t.d_fecha_contable, t.d_fecha_venta,
         t.d_fecha_modificacion)
        VALUES
        (s.a_numero_paquete, v_contable, v_venta, sysdate);

    -- Revision 09-12-2026: la fecha contable y la de venta que quedan
    -- guardadas para el paquete no pueden ser iguales (regla del Jira). El
    -- exe ya lo valida; esto cubre las correcciones anteriores que la grilla
    -- no muestra.
    SELECT t.d_fecha_contable, t.d_fecha_venta
      INTO v_cont_fin, v_vta_fin
      FROM vta_facocambio_fecha_contable t
     WHERE t.a_numero_paquete = p_numero_paquete;

    IF v_cont_fin IS NOT NULL AND v_vta_fin IS NOT NULL
       AND trunc(v_cont_fin) = trunc(v_vta_fin) THEN
      ROLLBACK;
      RAISE_APPLICATION_ERROR(-20003,
        'FCDVT-32: el paquete ' || p_numero_paquete ||
        ' quedaria con la fecha contable igual a la fecha de venta (' ||
        to_char(v_cont_fin, 'dd/mm/yyyy') || '); no se actualizo.');
    END IF;

    COMMIT;

  END prc_cambia_fechas;

  FUNCTION fnc_get_fecha_venta(p_numero_paquete IN VARCHAR2) RETURN DATE IS
    v_fecha DATE;
  BEGIN
    SELECT d_fecha_venta
      INTO v_fecha
      FROM vta_facocambio_fecha_contable
     WHERE a_numero_paquete = p_numero_paquete;
    RETURN v_fecha;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN NULL;
  END fnc_get_fecha_venta;

END PKG_F8_CAMBIA_FEC_CONT_FACO;
/
