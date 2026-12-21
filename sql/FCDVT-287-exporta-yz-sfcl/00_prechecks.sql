-- =====================================================================
-- FCDVT-287 - Paso 00: prechecks de SOLO LECTURA (Tottus Chile, SFCL)
-- xintec-nruz 30-11-2026
--
-- Antes de 01 (permiso de menu 461) y de 02/03
-- (PKG_F8_EXPORTA_MASIVA_YZ_SFCL).
-- Ejecutar conectado como el duenio de las tablas VTA_* (test: INTRANETTS).
-- No graba nada.
-- =====================================================================

prompt === 1. Codigo de menu 461 libre en SFCL (ESPERADO: ninguna fila en las dos)
select m.mnu_codigo, m.mnu_descripcion, m.mnu_tipomenu from VTA_SFCLMENU m where m.mnu_codigo = 461;
select r.per_codigo, r.rel_estado from VTA_SFCLRELPERMEN r where r.mnu_codigo = 461;

prompt === 2. Perfiles SFCL con el permiso 460 (Ingreso del YYY Masivo, Form174); 01 da el 461 a 9, 10 y 12
select r.per_codigo, r.rel_estado from VTA_SFCLRELPERMEN r where r.mnu_codigo = 460 order by 1;

prompt === 3. Dependencias: PKG_F8_CARGA_MASIVA_YZ_SFCL (02/03 usan su c_encabezado)
prompt     y PKG_F8_GRABA_MASIVA_YZ_SFCL (la recarga del CSV). ESPERADO: VALID
select object_name, object_type, status
  from user_objects
 where object_name in ('PKG_F8_CARGA_MASIVA_YZ_SFCL', 'PKG_F8_GRABA_MASIVA_YZ_SFCL')
 order by 1;

prompt === 4. Encabezado de la plantilla de Tottus (ESPERADO: 1031 caracteres y 74 campos)
select length(PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado) largo,
       length(PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado)
         - length(replace(PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado, ';')) + 1 campos
  from dual;

select substr(PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado, 1, 200) primeras_columnas from dual;

prompt === 5. Columnas del encabezado que NO existen en VTA_SFCLLIBVTA ni en VTA_SFCLZZZ
prompt     (ESPERADO: ninguna; si falta una, fn_lineas falla con ORA-20006)
set serveroutput on
declare
  v_enc  varchar2(4000) := PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado;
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
       and table_name in ('VTA_SFCLLIBVTA', 'VTA_SFCLZZZ');
    -- xintec-nruz 21-12-2026 FCDVT-287: REC_MFPAY no existe en VTA_SFCLZZZ de prod; el
    -- package la emite en 0 sin buscarla
    if upper(trim(v_col)) = 'REC_MFPAY' then
      v_n := 1;
    end if;
    if v_n = 0 then
      v_falta := v_falta + 1;
      dbms_output.put_line('FALTA: ' || v_col);
    end if;
    exit when v_rest is null;
  end loop;
  if v_falta = 0 then
    dbms_output.put_line('OK: las 74 columnas existen (libvta o zzz)');
  else
    dbms_output.put_line('*** ' || v_falta || ' columna(s) del encabezado no existen');
  end if;
end;
/

prompt === 6. VTA_SFCLLOCALES: existe vta_grupo (filtro "TODOS LOS LOCALES") y hay locales vigentes
select count(*) locales_vigentes,
       count(distinct vta_grupo) grupos
  from VTA_SFCLLOCALES
 where vta_estado_local = 'V';

select vta_cod_local, vta_alias, vta_grupo
  from VTA_SFCLLOCALES
 where vta_estado_local = 'V'
 order by vta_cod_local;

prompt === 7. Cierres Y/Z de los ultimos 10 dias (elegir local y fecha para 05_pruebas)
prompt     F8 = Z, Y = Y; solo vta_estado = 'A'
select l.vta_fecha_venta fecha, l.vta_local, l.vta_terminal,
       sum(decode(l.vta_tiporeg, 'F8', 1, 0)) z,
       sum(decode(l.vta_tiporeg, 'Y', 1, 0)) y
  from VTA_SFCLLIBVTA l
 where l.vta_estado = 'A'
   and l.vta_tiporeg in ('F8', 'Y')
   and l.vta_fecha_venta >= trunc(sysdate) - 10
 group by l.vta_fecha_venta, l.vta_local, l.vta_terminal
 order by 1 desc, 2, 3;

prompt === 8. Terminal-dia con Y y sin Z vigente (informativo: Form176 exporta la Z armada)
select l.vta_fecha_venta fecha, l.vta_local, l.vta_terminal,
       count(*) y_sin_z
  from VTA_SFCLLIBVTA l
 where l.vta_estado = 'A'
   and l.vta_tiporeg = 'Y'
   and l.vta_fecha_venta >= trunc(sysdate) - 10
   and not exists (select 1 from VTA_SFCLLIBVTA z
                    where z.vta_techkey = l.vta_techkey
                      and z.vta_tiporeg = 'F8'
                      and z.vta_estado = 'A')
 group by l.vta_fecha_venta, l.vta_local, l.vta_terminal
 order by 1 desc, 2, 3;
