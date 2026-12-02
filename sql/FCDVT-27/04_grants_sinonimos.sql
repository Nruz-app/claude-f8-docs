-- ============================================================================
-- FCDVT-27 - Paso 04: permisos de PKG_F8_CAMBIA_FECHA_CONTABLE
-- Objeto : grant de ejecucion al usuario de aplicacion (app) de [CONNECT]
-- Exe    : Form159 (f8a.exe) se conecta como el usuario app
--          (en test: UINTRANETTS; en desarrollo: dueño INTRANETDE)
-- Ejecutar conectado como el dueño del esquema VTA_*.
-- -- EDITAR ------------------------------------------------------------------
-- Reemplazar USUARIO_APP por el usuario de aplicacion real de [CONNECT].
-- En test es UINTRANETTS. En produccion, el mismo que usa el exe.
-- ----------------------------------------------------------------------------
-- ============================================================================

GRANT EXECUTE ON PKG_F8_CAMBIA_FECHA_CONTABLE TO USUARIO_APP;
