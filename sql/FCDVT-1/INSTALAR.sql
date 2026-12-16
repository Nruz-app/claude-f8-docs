-- =====================================================================
-- FCDVT-1 - INSTALAR.sql
-- Ejecuta en orden: 02 (tablas), 03 (spec Buscar), 04 (body Buscar),
-- 04b (spec Cargar), 04c (body Cargar) y verifica compilacion.
-- Conectado como dueno de las tablas VTA_* (INTRANETTS en test).
-- xintec-nruz 23-11-2026
-- v2 xintec-nruz 15-12-2026: mismos pasos (02 v2 crea la DET con 84 montos).
--   En desarrollo y test, ANTES: 00_homologa_paint_z.sql (VTA_PAINT_Z CHI =
--   produccion). Si la v1 ya estaba instalada (DET con 92 montos), no usar
--   este script: usar traspaso_test/TRASPASO_TEST_FCDVT-1_v2.sql (incluye
--   00_homologa_paint_z.sql y 07_migra_det_92a84.sql).
-- v2.1 xintec-nruz 16-12-2026: enfocado en produccion. En desarrollo/test, antes,
--   tambien 00_homologa_zzz.sql (crea las columnas de VTA_ZZZ de produccion
--   que falten). En PRODUCCION, antes: 00_prechecks.sql secciones 11 a 15
--   en 0 filas (produccion no se modifica).
-- v2.2 xintec-nruz 16-12-2026: 02 con create directos (sin PL/SQL); si las
--   tablas ya existen da ORA-00955 y sigue con el resto.
-- =====================================================================
set serveroutput on

@@02_tablas_carga_z.sql
@@03_pkg_carga_masiva_z_spec.sql
@@04_pkg_carga_masiva_z_body.sql
@@04b_pkg_f8_graba_masiva_z_spec.sql
@@04c_pkg_f8_graba_masiva_z_body.sql

-- Verificacion de compilacion
prompt === Objetos creados ===
select object_name, object_type, status
  from user_objects
 where object_name in ('VTA_CARGA_Z_DET', 'VTA_CARGA_Z_RES', 'VTA_CARGA_Z_LOG',
                       'SEQ_VTA_CARGA_Z', 'SEQ_VTA_CARGA_Z_LOG',
                       'PKG_F8_CARGA_MASIVA_Z', 'PKG_F8_GRABA_MASIVA_Z')
 order by object_type, object_name;

prompt === Errores de compilacion (esperado: 0 filas) ===
select name, type, line, text
  from user_errors
 where name in ('PKG_F8_CARGA_MASIVA_Z', 'PKG_F8_GRABA_MASIVA_Z')
 order by name, type, line;
