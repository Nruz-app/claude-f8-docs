-- =====================================================================
-- FCDVT-1 - 07_migra_det_92a84.sql  (v2, xintec-nruz 15-12-2026)
-- Lleva VTA_CARGA_Z_DET de la v1 (92 montos, conceptos de test) a la v2
-- (84 montos, VTA_PAINT_Z CHI de produccion).
--
-- Solo para ambientes donde 02_tablas_carga_z.sql v1 YA se ejecuto (test,
-- desarrollo). En una base nueva (produccion) no hace falta: 02 v2 crea la
-- DET directamente con las 84 columnas.
--
--   agrega (4): REC_MTOTEMPRESA, REC_MTOTMISCELANEO, REC_PAGOKIOSCO, REC_REVPAGOKIOSCO
--   quita (12):  REC_MTICKETRESTAURANT, REC_MPAGOGIFTCORP, REC_MTOTPAGOBANCO, REC_MTOTALREVTRF,
--               REC_APP, REC_JVALDEZ, REC_FAZZIL, REC_RAPPI,
--               REC_PEDIDOSYA, REC_SODEXO, REC_UBEREATS, REC_CORNERSHOP
--
-- Las cargas de prueba anteriores se conservan (RES y LOG siguen enlazados);
-- se pierde solo el valor de las 12 columnas quitadas. Cada paso revisa
-- user_tab_columns: se puede reejecutar. Va ANTES de recompilar 04 y 04c.
-- Rollback: traspaso_test/ROLLBACK_TEST_FCDVT-1_v2.sql (parte B).
-- =====================================================================
set serveroutput on

declare
  v_tabla varchar2(30) := 'VTA_CARGA_Z_DET';   -- Chile: sin prefijo
  v_n     number;

  function existe (p_col in varchar2) return boolean is
    v_n number;
  begin
    select count(*) into v_n from user_tab_columns
     where table_name = v_tabla and column_name = p_col;
    return v_n > 0;
  end existe;

  procedure pr_agrega (p_col in varchar2) is
  begin
    if existe(p_col) then
      dbms_output.put_line('Ya existe, no se agrega: ' || p_col);
    else
      execute immediate 'alter table ' || v_tabla || ' add (' || p_col || ' number)';
      dbms_output.put_line('Agregada: ' || p_col);
    end if;
  end pr_agrega;

  procedure pr_quita (p_col in varchar2) is
  begin
    if existe(p_col) then
      execute immediate 'alter table ' || v_tabla || ' drop column ' || p_col;
      dbms_output.put_line('Quitada: ' || p_col);
    else
      dbms_output.put_line('No existe, no se quita: ' || p_col);
    end if;
  end pr_quita;
begin
  select count(*) into v_n from user_tables where table_name = v_tabla;
  if v_n = 0 then
    dbms_output.put_line('No existe ' || v_tabla || ': no hay nada que migrar (02 v2 la crea con 84 montos)');
    return;
  end if;
  pr_agrega('REC_MTOTEMPRESA');
  pr_agrega('REC_MTOTMISCELANEO');
  pr_agrega('REC_PAGOKIOSCO');
  pr_agrega('REC_REVPAGOKIOSCO');
  pr_quita('REC_MTICKETRESTAURANT');
  pr_quita('REC_MPAGOGIFTCORP');
  pr_quita('REC_MTOTPAGOBANCO');
  pr_quita('REC_MTOTALREVTRF');
  pr_quita('REC_APP');
  pr_quita('REC_JVALDEZ');
  pr_quita('REC_FAZZIL');
  pr_quita('REC_RAPPI');
  pr_quita('REC_PEDIDOSYA');
  pr_quita('REC_SODEXO');
  pr_quita('REC_UBEREATS');
  pr_quita('REC_CORNERSHOP');
end;
/

prompt === Columnas de monto de VTA_CARGA_Z_DET (esperado: 84) ===
select count(*) montos
  from user_tab_columns
 where table_name = 'VTA_CARGA_Z_DET'
   and (column_name like 'REC\_%' escape '\' or column_name like 'VTA\_%' escape '\');
