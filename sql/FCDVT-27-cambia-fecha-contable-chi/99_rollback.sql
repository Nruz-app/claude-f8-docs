-- ============================================================================
-- FCDVT-27 - Paso 99: rollback, por partes (ejecutar solo la parte que corresponda)
-- Objeto : PKG_F8_CAMBIA_FECHA_CONTABLE y VTA_CAMBIO_FECHA_CONTABLE
-- En el exe, la vuelta atras es copiar el original de produccion
-- Cambios/PROD/Form159.frm (md5 2085ea41...). El respaldo local
-- FTEPROD/Form159.frm.bak_FCDVT-27_pkg (md5 65dd8522...) es el estado
-- intermedio del 01-12 17:00 (version de 3 parametros, sin tabla): no es
-- produccion, solo sirve para comparar.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1) Quitar el sinonimo (como DBA) y revocar el grant al usuario de aplicacion
-- -- EDITAR: reemplazar USUARIO_APP por el usuario real (test: UINTRANETTS).
-- ----------------------------------------------------------------------------
-- DROP SYNONYM USUARIO_APP.PKG_F8_CAMBIA_FECHA_CONTABLE;
-- REVOKE EXECUTE ON PKG_F8_CAMBIA_FECHA_CONTABLE FROM USUARIO_APP;

-- ----------------------------------------------------------------------------
-- 2) Desinstalar el package (primero el body, despues la spec)
-- ----------------------------------------------------------------------------
-- DROP PACKAGE BODY PKG_F8_CAMBIA_FECHA_CONTABLE;
-- DROP PACKAGE PKG_F8_CAMBIA_FECHA_CONTABLE;

-- ----------------------------------------------------------------------------
-- 3) Borrar la tabla de overrides (solo si ya no hay datos que conservar)
-- ----------------------------------------------------------------------------
-- DROP TABLE VTA_CAMBIO_FECHA_CONTABLE;
