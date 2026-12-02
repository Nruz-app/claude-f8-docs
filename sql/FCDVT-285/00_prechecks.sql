-- =====================================================================
-- FCDVT-285 - Paso 00: prechecks de SOLO LECTURA (Falabella Chile, CHI)
-- xintec-nruz 30-11-2026
--
-- Antes de 01 (permiso de menu 463) y de 02/03
-- (PKG_F8_EXPORTA_MASIVA_Z).
-- Ejecutar conectado como el duenio de las tablas VTA_* (test: INTRANETTS).
-- No graba nada.
-- =====================================================================
set linesize 250 pagesize 1000 feedback on

prompt === 1. Codigo de menu 463 libre (ESPERADO: ninguna fila en las dos)
select m.mnu_codigo, m.mnu_descripcion, m.mnu_tipomenu from VTA_MENU m where m.mnu_codigo = 463;
select r.per_codigo, r.rel_estado from VTA_RELPERMEN r where r.mnu_codigo = 463;

prompt === 2. Perfiles CHI con el permiso 462 (Ingreso de Z masivo); 01 da el 463 a los mismos
select r.per_codigo, r.rel_estado from VTA_RELPERMEN r where r.mnu_codigo = 462 order by 1;

prompt === 3. Dependencias: PKG_F8_CARGA_MASIVA_Z (02/03 usan su c_encabezado)
prompt     y PKG_F8_GRABA_MASIVA_Z (la recarga del CSV). ESPERADO: VALID
select object_name, object_type, status
  from user_objects
 where object_name in ('PKG_F8_CARGA_MASIVA_Z', 'PKG_F8_GRABA_MASIVA_Z')
 order by 1;

prompt === 4. Encabezado de la plantilla de Chile (ESPERADO: 101 campos)
select length(PKG_F8_CARGA_MASIVA_Z.c_encabezado) largo,
       length(PKG_F8_CARGA_MASIVA_Z.c_encabezado)
         - length(replace(PKG_F8_CARGA_MASIVA_Z.c_encabezado, ';')) + 1 campos
  from dual;

select substr(PKG_F8_CARGA_MASIVA_Z.c_encabezado, 1, 120) primeras_columnas from dual;

prompt === 5. Columnas del encabezado que NO existen en VTA_LIBVTA ni en VTA_ZZZ
prompt     (ESPERADO: ninguna; si falta una, fn_lineas falla con ORA-20006)
set serveroutput on
declare
  v_enc  varchar2(4000) := PKG_F8_CARGA_MASIVA_Z.c_encabezado;
  v_col  varchar2(4000);
  v_rest varchar2(4000) := v_enc;
  v_pos  pls_integer;
  v_n    pls_integer;
  v_falta pls_integer := 0;
begin
  loop
    v_pos := instr(v_rest, ';');
    if v_pos = 0 then
      v_col  := v_rest;
      v_rest := null;
    else
      v_col  := substr(v_rest, 1, v_pos - 1);
      v_rest := substr(v_rest, v_pos + 1);
    end if;
    select count(*) into v_n from user_tab_columns
     where column_name = upper(trim(v_col))
       and table_name in ('VTA_LIBVTA', 'VTA_ZZZ');
    if v_n = 0 then
      v_falta := v_falta + 1;
      dbms_output.put_line('FALTA: ' || v_col);
    end if;
    exit when v_rest is null;
  end loop;
  if v_falta = 0 then
    dbms_output.put_line('OK: las 101 columnas existen (libvta o zzz)');
  else
    dbms_output.put_line('*** ' || v_falta || ' columna(s) del encabezado no existen');
  end if;
end;
/

prompt === 6. VTA_LOCALES: existe vta_grupo (filtro "TODOS LOS LOCALES")
select count(*) locales,
       count(distinct vta_grupo) grupos
  from VTA_LOCALES;

prompt === 7. Z de los ultimos 10 dias (elegir local y fecha para 05_pruebas)
prompt     solo vta_estado = 'A' y vta_tiporeg = 'F8'
select l.vta_fecha_venta fecha, l.vta_local, l.vta_terminal, count(*) z
  from VTA_LIBVTA l
 where l.vta_estado = 'A'
   and l.vta_tiporeg = 'F8'
   and l.vta_fecha_venta >= trunc(sysdate) - 10
 group by l.vta_fecha_venta, l.vta_local, l.vta_terminal
 order by 1 desc, 2, 3;
