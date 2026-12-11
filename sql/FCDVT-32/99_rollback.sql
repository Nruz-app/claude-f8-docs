-- ============================================================================
-- FCDVT-32 - Paso 99: rollback, por partes (ejecutar solo la parte que corresponda)
-- Objeto : PKG_F8_CAMBIA_FEC_CONT_FACO y VTA_FACOCAMBIO_FECHA_CONTABLE
-- En el exe, la vuelta atras es copiar el original de produccion
-- Cambios/PROD/Form159.frm. El respaldo local FTEPROD/Form159.frm.bak_FCDVT-32
-- es el estado con solo FCDVT-27 (antes de FCDVT-32): no es produccion.
-- Ojo: los registros CON ERROR EN SAP cuya fecha ya se cambio con el package
-- conservan la fecha nueva en SAP_ENVIADOS_FACO; este rollback no la revierte.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1) Quitar el sinonimo (como DBA) y revocar el grant al usuario de aplicacion
-- -- EDITAR: reemplazar USUARIO_APP por el usuario real (test: UINTRANETTS).
-- ----------------------------------------------------------------------------
-- DROP SYNONYM USUARIO_APP.PKG_F8_CAMBIA_FEC_CONT_FACO;
-- REVOKE EXECUTE ON PKG_F8_CAMBIA_FEC_CONT_FACO FROM USUARIO_APP;

-- ----------------------------------------------------------------------------
-- 2) Desinstalar el package (primero el body, despues la spec)
-- ----------------------------------------------------------------------------
-- DROP PACKAGE BODY PKG_F8_CAMBIA_FEC_CONT_FACO;
-- DROP PACKAGE PKG_F8_CAMBIA_FEC_CONT_FACO;

-- ----------------------------------------------------------------------------
-- 3) Borrar la tabla de overrides (solo si ya no hay datos que conservar)
-- ----------------------------------------------------------------------------
-- DROP TABLE VTA_FACOCAMBIO_FECHA_CONTABLE;

-- ----------------------------------------------------------------------------
-- 4) Base que quedo con la version del 09-12-2026 (columna D_FECHA_VENTA y
--    prc_cambia_fechas con fecha de venta): no se "revierte" con este script.
--    Ejecutar ACTUALIZAR_20261211.sql (01b + 02 + 03) para dejarla como la
--    version vigente (D_FECHA_CONTABLE + D_FECHA_IDPAREO). Ese script borra las
--    correcciones de solo fecha de venta del diseno del 09-12-2026.
-- ----------------------------------------------------------------------------
-- @ACTUALIZAR_20261211.sql
