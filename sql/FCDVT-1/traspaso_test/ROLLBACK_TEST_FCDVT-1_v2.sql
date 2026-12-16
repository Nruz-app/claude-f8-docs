-- =====================================================================
-- FCDVT-1 v2 - ROLLBACK_TEST_FCDVT-1_v2.sql   (xintec-nruz 15-12-2026)
-- Deshace TRASPASO_TEST_FCDVT-1_v2.sql en TEST. Se puede ejecutar completo
-- con SQL*Plus desde esta carpeta o por partes (A, B y C).
--
--   A) VTA_PAINT_Z CHI vuelve a lo que habia (respaldo VTA_PAINT_Z_CHI_BK1215,
--      creado por 00_homologa_paint_z.sql). El respaldo NO se borra (lo borra
--      ../99_rollback.sql parte D).
--   B) VTA_CARGA_Z_DET vuelve a 92 montos: se agregan vacias las 12 columnas
--      quitadas y se quitan las 4 nuevas.
--   C) se reinstalan los packages v1 de ../anterior_2026-12-15/.
--
-- No repone los cierres que Cargar v2 haya grabado en VTA_LIBVTA / VTA_ZZZ /
-- VTA_TERMSTAT: limpiarlos antes con ../98_limpia_prueba.sql.
-- OJO: con A, Form19 vuelve a dar el error 13 en CHI (la tabla de test no
-- calza con sus filas fijas).
-- v2.1 xintec-nruz 16-12-2026: el paso 2 del traspaso (../00_homologa_zzz.sql) no
-- agrega columnas en test (ya tiene las de produccion); si agregara alguna
-- (lo informa con 'Agregada:'), se quita a mano solo si no tiene datos.
-- =====================================================================
set echo on
set serveroutput on
set linesize 250 pagesize 1000
whenever sqlerror exit failure rollback

-- ---------------------------------------------------------------------
-- PARTE A: VTA_PAINT_Z CHI desde el respaldo
-- ---------------------------------------------------------------------
declare
  v_n number;
begin
  select count(*) into v_n from user_tables where table_name = 'VTA_PAINT_Z_CHI_BK1215';
  if v_n = 0 then
    raise_application_error(-20001, 'No existe VTA_PAINT_Z_CHI_BK1215: no hay respaldo que restaurar');
  end if;
  delete from vta_paint_z where vta_localiz = 'CHI';
  execute immediate 'insert into vta_paint_z select * from VTA_PAINT_Z_CHI_BK1215';
  dbms_output.put_line('VTA_PAINT_Z CHI restaurada: ' || sql%rowcount || ' filas');
  commit;
end;
/

-- ---------------------------------------------------------------------
-- PARTE B: VTA_CARGA_Z_DET de 84 a 92 montos (v1)
-- ---------------------------------------------------------------------
declare
  v_tabla varchar2(30) := 'VTA_CARGA_Z_DET';

  function existe (p_col in varchar2) return boolean is
    v_n number;
  begin
    select count(*) into v_n from user_tab_columns
     where table_name = v_tabla and column_name = p_col;
    return v_n > 0;
  end existe;

  procedure pr_agrega (p_col in varchar2) is
  begin
    if not existe(p_col) then
      execute immediate 'alter table ' || v_tabla || ' add (' || p_col || ' number)';
      dbms_output.put_line('Agregada: ' || p_col);
    end if;
  end pr_agrega;

  procedure pr_quita (p_col in varchar2) is
  begin
    if existe(p_col) then
      execute immediate 'alter table ' || v_tabla || ' drop column ' || p_col;
      dbms_output.put_line('Quitada: ' || p_col);
    end if;
  end pr_quita;
begin
  pr_agrega('REC_MTICKETRESTAURANT');
  pr_agrega('REC_MPAGOGIFTCORP');
  pr_agrega('REC_MTOTPAGOBANCO');
  pr_agrega('REC_MTOTALREVTRF');
  pr_agrega('REC_APP');
  pr_agrega('REC_JVALDEZ');
  pr_agrega('REC_FAZZIL');
  pr_agrega('REC_RAPPI');
  pr_agrega('REC_PEDIDOSYA');
  pr_agrega('REC_SODEXO');
  pr_agrega('REC_UBEREATS');
  pr_agrega('REC_CORNERSHOP');
  pr_quita('REC_MTOTEMPRESA');
  pr_quita('REC_MTOTMISCELANEO');
  pr_quita('REC_PAGOKIOSCO');
  pr_quita('REC_REVPAGOKIOSCO');
end;
/

-- ---------------------------------------------------------------------
-- PARTE C: packages v1
-- ---------------------------------------------------------------------
@@../anterior_2026-12-15/03_pkg_carga_masiva_z_spec.sql
@@../anterior_2026-12-15/04_pkg_carga_masiva_z_body.sql
@@../anterior_2026-12-15/04b_pkg_f8_graba_masiva_z_spec.sql
@@../anterior_2026-12-15/04c_pkg_f8_graba_masiva_z_body.sql

whenever sqlerror continue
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
