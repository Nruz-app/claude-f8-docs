-- ============================================================================
-- FCDVT-32 - Paso 01b: adapta la tabla del 09-12-2026 (11-12-2026)
-- Objeto : VTA_FACOCAMBIO_FECHA_CONTABLE
-- Exe    : Form159.btnActFecha_Click -> cambiarFechasFaco
--          -> PKG_F8_CAMBIA_FEC_CONT_FACO.prc_cambia_fechas
--          (Form159.frm y Form177.frm, marcas 11-12-2026 FCDVT-32)
-- Uso    : para una base donde ya se ejecuto el 01 del 02-12 y el 01b del
--          09-12-2026 (test). Deja la tabla como la del 01 vigente:
--            - agrega D_FECHA_IDPAREO (col 4 "Fech Con." de la operacion 22,
--              N_IDPAREO);
--            - borra las correcciones de SOLO fecha de venta (D_FECHA_CONTABLE
--              IS NULL) y quita D_FECHA_VENTA: la venta ya no se corrige;
--            - deja D_FECHA_CONTABLE aceptando NULL (en la 22 se puede cambiar
--              solo el N_IDPAREO).
--          En una base instalada con el 01 vigente no hace nada.
-- Repetible: revisa USER_TAB_COLUMNS antes de cada cambio.
-- Ojo    : lo ya enviado a SAP no se revierte y se pierden las correcciones de
--          solo fecha de venta guardadas en test con el diseno del 09-12-2026.
--          01b no va en INSTALAR.sql: la tabla del 01 ya nace con las dos
--          columnas. Se usa con ACTUALIZAR_20261211.sql.
-- ============================================================================

DECLARE
  v_n NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_n
    FROM user_tab_columns c
   WHERE c.table_name = 'VTA_FACOCAMBIO_FECHA_CONTABLE'
     AND c.column_name = 'D_FECHA_IDPAREO';
  IF v_n = 0 THEN
    EXECUTE IMMEDIATE
      'ALTER TABLE VTA_FACOCAMBIO_FECHA_CONTABLE ADD (D_FECHA_IDPAREO DATE)';
  END IF;

  SELECT COUNT(*) INTO v_n
    FROM user_tab_columns c
   WHERE c.table_name = 'VTA_FACOCAMBIO_FECHA_CONTABLE'
     AND c.column_name = 'D_FECHA_VENTA';
  IF v_n = 1 THEN
    EXECUTE IMMEDIATE
      'DELETE FROM VTA_FACOCAMBIO_FECHA_CONTABLE WHERE D_FECHA_CONTABLE IS NULL';
    EXECUTE IMMEDIATE
      'ALTER TABLE VTA_FACOCAMBIO_FECHA_CONTABLE DROP COLUMN D_FECHA_VENTA';
  END IF;

  SELECT COUNT(*) INTO v_n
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

-- Verificacion: D_FECHA_CONTABLE (DATE,Y), D_FECHA_IDPAREO (DATE,Y) y sin D_FECHA_VENTA.
select c.column_name, c.data_type, c.nullable
  from user_tab_columns c
 where c.table_name = 'VTA_FACOCAMBIO_FECHA_CONTABLE'
 order by c.column_id;
