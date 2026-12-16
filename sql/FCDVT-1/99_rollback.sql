-- =====================================================================
-- FCDVT-1 - 99_rollback.sql (por partes)
-- Revertir el permiso 462, las tablas/secuencias y los packages.
-- v2 xintec-nruz 15-12-2026: parte D (respaldo de 00_homologa_paint_z.sql).
-- Para volver de la v2 a la v1 en test: traspaso_test/ROLLBACK_TEST_FCDVT-1_v2.sql.
-- v2.1 xintec-nruz 16-12-2026: 00_homologa_zzz.sql no tiene rollback aqui (en test
--   no agrega columnas; las que sobran en test no se tocan).
-- xintec-nruz 23-11-2026
-- =====================================================================

-- =====================================================================
-- PARTE A: quita el permiso 462 (VTA_RELPERMEN y VTA_MENU)
-- =====================================================================
delete from VTA_RELPERMEN where mnu_codigo = 462;
delete from VTA_MENU      where mnu_codigo = 462;
commit;

-- =====================================================================
-- PARTE B: desinstala las tablas y secuencias (Chile: sin prefijo)
-- =====================================================================
drop table VTA_CARGA_Z_DET cascade constraints;
drop table VTA_CARGA_Z_RES cascade constraints;
drop table VTA_CARGA_Z_LOG cascade constraints;
drop sequence SEQ_VTA_CARGA_Z;
drop sequence SEQ_VTA_CARGA_Z_LOG;

-- =====================================================================
-- PARTE C: quita los packages
-- =====================================================================
drop package PKG_F8_GRABA_MASIVA_Z;
drop package PKG_F8_CARGA_MASIVA_Z;

-- Nota: el rollback no repone los cierres que Cargar haya grabado o
-- reemplazado en VTA_LIBVTA / VTA_ZZZ / VTA_TERMSTAT / VTA_ESTATUS.
-- Para limpiar datos de prueba usar 98_limpia_prueba.sql ANTES del rollback.

-- =====================================================================
-- PARTE D (solo desarrollo/test): borra el respaldo de VTA_PAINT_Z CHI que
-- crea 00_homologa_paint_z.sql. Solo cuando ya no se quiera volver atras
-- (despues de esto ROLLBACK_TEST_FCDVT-1_v2.sql parte A no funciona).
-- =====================================================================
drop table VTA_PAINT_Z_CHI_BK1215;
