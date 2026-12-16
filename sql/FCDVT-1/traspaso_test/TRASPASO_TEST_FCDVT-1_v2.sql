-- =====================================================================
-- FCDVT-1 v2 - TRASPASO_TEST_FCDVT-1_v2.sql   (xintec-nruz 15-12-2026)
-- Deja TEST igual a PRODUCCION en VTA_PAINT_Z (CHI) e instala la v2 de la
-- carga masiva de cierres Z de Falabella Chile (Form174).
--
-- Requisito: la v1 ya instalada en test (VTA_CARGA_Z_* y los packages del
-- 23-11-2026). Si la base no tiene nada de FCDVT-1, usar ../INSTALAR.sql
-- (antes, ../00_homologa_paint_z.sql).
--
-- Ejecutar con SQL*Plus DESDE ESTA CARPETA, conectado como dueno de VTA_*
-- (INTRANETTS):   sqlplus <usuario>@<base> @TRASPASO_TEST_FCDVT-1_v2.sql
-- En DBeaver: ejecutar a mano, en este orden y con Alt+X, los mismos
-- scripts de la carpeta de arriba.
--
--   1) ../00_homologa_paint_z.sql   VTA_PAINT_Z CHI = produccion (100 filas)
--   2) ../00_homologa_zzz.sql       VTA_ZZZ: crea las columnas de produccion que
--                                   falten (hoy ninguna); las que sobran se ignoran
--   3) ../07_migra_det_92a84.sql    VTA_CARGA_Z_DET: +4 / -12 columnas
--   4) ../03_pkg_carga_masiva_z_spec.sql
--   5) ../04_pkg_carga_masiva_z_body.sql
--   6) ../04b_pkg_f8_graba_masiva_z_spec.sql
--   7) ../04c_pkg_f8_graba_masiva_z_body.sql
--   8) verificacion (user_objects / user_errors)
-- v2.1 xintec-nruz 16-12-2026: paso 2 (enfoque produccion: produccion no se
--   modifica; a test se le crean las columnas de produccion que le falten).
--
-- NUNCA en produccion: alli VTA_PAINT_Z ya es la fuente de verdad y la DET
-- se crea directo con 84 montos (INSTALAR.sql).
-- Rollback: ROLLBACK_TEST_FCDVT-1_v2.sql.
-- =====================================================================
set echo on
set serveroutput on
set linesize 250 pagesize 1000
whenever sqlerror exit failure rollback

prompt ===== 1/8 VTA_PAINT_Z CHI = produccion =====
@@../00_homologa_paint_z.sql

prompt ===== 2/8 VTA_ZZZ: columnas de produccion que falten =====
@@../00_homologa_zzz.sql

prompt ===== 3/8 VTA_CARGA_Z_DET 92 -> 84 montos =====
@@../07_migra_det_92a84.sql

prompt ===== 4/8 a 7/8 packages v2 =====
@@../03_pkg_carga_masiva_z_spec.sql
@@../04_pkg_carga_masiva_z_body.sql
@@../04b_pkg_f8_graba_masiva_z_spec.sql
@@../04c_pkg_f8_graba_masiva_z_body.sql

whenever sqlerror continue

prompt ===== 8/8 verificacion =====
prompt === Objetos (esperado: todos VALID) ===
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

prompt === Encabezado del CSV (esperado: 93 campos) ===
select length(PKG_F8_CARGA_MASIVA_Z.fn_encabezado('CHI'))
       - length(replace(PKG_F8_CARGA_MASIVA_Z.fn_encabezado('CHI'), ';')) + 1 campos
  from dual;
