-- ============================================================================
-- FCDVT-32 - Paso 01b: fecha de venta en la tabla de correcciones (09-12-2026)
-- Objeto : VTA_FACOCAMBIO_FECHA_CONTABLE (tabla del paso 01)
-- Exe    : Form159.btnActFecha_Click -> cambiarFechasFaco
--          -> PKG_F8_CAMBIA_FEC_CONT_FACO.prc_cambia_fechas
--          Form159.btnEnviar_Click -> obtenerFechaVentaFaco
--          (Form159.frm y Form177.frm, marcas 09-12-2026 FCDVT-32)
-- Pais   : solo Falabella Colombia (FACO), estado POR ENVIAR
-- Uso    : Colombia corrige tambien la fecha de venta ("Fech Ven.") antes del
--          envio. Se agrega D_FECHA_VENTA y D_FECHA_CONTABLE pasa a aceptar
--          NULL (el usuario puede cambiar solo la fecha de venta). NULL en una
--          columna = esa fecha no se corrige.
-- Repetible: revisa USER_TAB_COLUMNS antes de cada ALTER; si ya esta aplicado
--          no hace nada. Sirve para una base donde 01 ya se ejecuto (test) y
--          para una instalacion nueva (INSTALAR.sql lo corre despues de 01).
-- ============================================================================

DECLARE
  v_n NUMBER;
BEGIN
  SELECT COUNT(*)
    INTO v_n
    FROM user_tab_columns c
   WHERE c.table_name = 'VTA_FACOCAMBIO_FECHA_CONTABLE'
     AND c.column_name = 'D_FECHA_VENTA';
  IF v_n = 0 THEN
    EXECUTE IMMEDIATE
      'ALTER TABLE VTA_FACOCAMBIO_FECHA_CONTABLE ADD (D_FECHA_VENTA DATE)';
  END IF;

  SELECT COUNT(*)
    INTO v_n
    FROM user_tab_columns c
   WHERE c.table_name = 'VTA_FACOCAMBIO_FECHA_CONTABLE'
     AND c.column_name = 'D_FECHA_CONTABLE'
     AND c.nullable = 'N';
  IF v_n = 1 THEN
    EXECUTE IMMEDIATE
      'ALTER TABLE VTA_FACOCAMBIO_FECHA_CONTABLE MODIFY (D_FECHA_CONTABLE NULL)';
  END IF;
END;
/

-- Verificacion: D_FECHA_CONTABLE y D_FECHA_VENTA con NULLABLE = Y.
select c.column_name, c.data_type, c.nullable
  from user_tab_columns c
 where c.table_name = 'VTA_FACOCAMBIO_FECHA_CONTABLE'
 order by c.column_id;
