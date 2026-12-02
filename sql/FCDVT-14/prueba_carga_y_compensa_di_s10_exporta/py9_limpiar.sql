-- =====================================================================
-- FCDVT-14 + FCDVT-259 + FSCC-12901 - Sesion 10 "carga masiva de Y,
-- exportar con Form176 y recargar el CSV" - py9: limpiar para repetir.
-- MODIFICA DATOS: lo ejecuta el usuario, en TEST, revisando antes el
-- SELECT de control. xintec-nruz 01-12-2026
--
-- Sesion 10: fecha 27-11-2026, local 5, terminales 1 a 6. Borra:
--   1) los sobres de prueba (los 12 numeros del LEEME);
--   2) las DI automaticas y su observacion;
--   3) lo que grabo Cargar (Form174) en los grupos GRABADO del dia: la
--      zzz de los techkeys de la libvta 'F8'/'Y', esa libvta, las
--      termstaty del dia y la termstat con la glosa 'CARGA MASIVA DE
--      CIERRE Z - CARGA <n>' (las precreadas en -1 se conservan);
--   4) el log de la DI del dia;
-- y deja los grupos de las dos cargas (la v1 y la recarga del CSV
-- exportado) en CARGADO.
-- Para repetir la sesion conviene volver a hacer Buscar + Cargar con el
-- v1 y despues con el CSV exportado (numeros de carga nuevos), en el
-- mismo orden: primero la carga, despues la exportacion.
--
-- OJO: Cargar REEMPLAZA, asi que lo que habia antes en cada terminal-dia
-- NO se repone (igual que 98_limpia_prueba.sql). Usar solo con
-- terminales exclusivas de la prueba (py0 sin filas al empezar).
-- Primero con v_ejecutar = 'N' (solo cuenta) y despues con 'S'.
-- NO es para produccion.
--
-- OJO con la lista de terminales: Oracle 10.2 no admite una coleccion
-- local en SQL (ni MEMBER OF con un tipo PL/SQL), por eso va el IN
-- explicito. EDITAR en las clausulas si cambian las terminales.
-- =====================================================================
set serveroutput on pagesize 100 linesize 200 feedback off

declare
  v_fecha    date   := to_date('20261127', 'yyyymmdd');  -- EDITAR: fecha de la prueba
  v_local    number := 5;                                -- EDITAR: local de la prueba
  v_ejecutar varchar2(1) := 'N';                          -- EDITAR: 'N' solo cuenta, 'S' borra

  v_n number;

  procedure say (p_txt in varchar2) is
  begin
    dbms_output.put_line(p_txt);
  end;
begin
  -- Control previo (repetir los conteos al final: todo 0)
  select count(*) into v_n from vta_FACOprd p
   where p.prv_fechavta = v_fecha and p.prv_local = v_local
     and p.prv_terminal in (1, 2, 3, 4, 5, 6)
     and p.prv_tiporec = 'F8';
  say('PRD      (sobres F8 del dia):      ' || v_n);
  select count(*) into v_n from vta_FACOmovdet
   where mov_fecha = v_fecha and mov_local = v_local
     and mov_terminal in (1, 2, 3, 4, 5, 6)
     and mov_tipomov = 'DI' and mov_hechopor = 'PROC_DI_AUTO';
  say('MOVDET   (DI automaticas):        ' || v_n);
  select count(*) into v_n from vta_FACOcompdes
   where cpd_fecha = v_fecha and cpd_local = v_local
     and cpd_terminal in (1, 2, 3, 4, 5, 6)
     and cpd_tipmov = 'DI';
  say('COMPDES  (observaciones):         ' || v_n);
  select count(*) into v_n from vta_FACOlibvta
   where vta_fecha_venta = v_fecha and vta_local = v_local
     and vta_terminal in (1, 2, 3, 4, 5, 6)
     and vta_tiporeg in ('F8', 'Y');
  say('LIBVTA   (F8/Y del dia):          ' || v_n);
  select count(*) into v_n from vta_FACOtermstaty
   where ter_fecha = v_fecha and ter_local = v_local
     and ter_terminal in (1, 2, 3, 4, 5, 6);
  say('TERMSTATY (del dia):              ' || v_n);
  select count(*) into v_n from vta_FACOLOG_COMPENSA_DI
   where log_fecha_vta = v_fecha and log_local = v_local
     and log_terminal in (1, 2, 3, 4, 5, 6);
  say('LOG DI   (compensacion):          ' || v_n);
  select count(*) into v_n from vta_FACOCARGA_YZ_RES
   where res_fecha = v_fecha and res_local = v_local
     and res_terminal in (1, 2, 3, 4, 5, 6)
     and res_estado = 'GRABADO';
  say('CARGAS   (grupos GRABADO):        ' || v_n);

  say('--------------------------------------------------');
  if v_ejecutar <> 'S' then
    say('v_ejecutar = N: solo conteo, no se borro nada.');
    return;
  end if;

  -- 1. Sobres de la prueba (los 12 numeros del LEEME)
  delete from vta_FACOprd
   where prv_fechavta = v_fecha and prv_local = v_local
     and prv_terminal in (1, 2, 3, 4, 5, 6)
     and prv_sobre in (501271101, 501271102, 502271101, 502271102,
                       503271101, 503271102, 504271101, 504271102,
                       505271101, 505271102, 506271101, 506271102);
  say('1. Sobres borrados: ' || sql%rowcount);

  -- 2. DI automaticas y su observacion
  delete from vta_FACOmovdet
   where mov_fecha = v_fecha and mov_local = v_local
     and mov_terminal in (1, 2, 3, 4, 5, 6)
     and mov_tipomov = 'DI' and mov_hechopor = 'PROC_DI_AUTO';
  say('2. DI borradas: ' || sql%rowcount);

  delete from vta_FACOcompdes
   where cpd_fecha = v_fecha and cpd_local = v_local
     and cpd_terminal in (1, 2, 3, 4, 5, 6)
     and cpd_tipmov = 'DI'
     and cpd_obs in ('COMPENSACION AUTOMATICA DI',
                     'COMPENSACION AUTOMATICA DIFERENCIA DE DI');
  say('   Observaciones borradas: ' || sql%rowcount);

  -- 3. Lo grabado por Cargar (Form174): primero la zzz, por techkey
  delete from vta_FACOzzz
   where rec_techkey in (select vta_techkey from vta_FACOlibvta
                          where vta_fecha_venta = v_fecha
                            and vta_local = v_local
                            and vta_terminal in (1, 2, 3, 4, 5, 6)
                            and vta_tiporeg in ('F8', 'Y')
                            and vta_techkey is not null);
  say('3. ZZZ borradas: ' || sql%rowcount);

  delete from vta_FACOlibvta
   where vta_fecha_venta = v_fecha and vta_local = v_local
     and vta_terminal in (1, 2, 3, 4, 5, 6)
     and vta_tiporeg in ('F8', 'Y');
  say('   LIBVTA F8/Y borradas: ' || sql%rowcount);

  -- Las termstaty del dia se borran todas (la caja era exclusiva de la
  -- prueba; py0 consulta 5 tenia que dar sin filas al empezar)
  delete from vta_FACOtermstaty
   where ter_fecha = v_fecha and ter_local = v_local
     and ter_terminal in (1, 2, 3, 4, 5, 6);
  say('   TERMSTATY borradas: ' || sql%rowcount);

  -- La termstat solo si la CREO la carga (glosa con el numero); las
  -- precreadas en -1, sin glosa, se conservan
  delete from vta_FACOtermstat
   where ter_fecha = v_fecha and ter_local = v_local
     and ter_terminal in (1, 2, 3, 4, 5, 6)
     and ter_notas like 'CARGA MASIVA DE CIERRE Z - CARGA %';
  say('   TERMSTAT (creadas por la carga) borradas: ' || sql%rowcount);

  -- 4. Log de la DI del dia
  delete from VTA_FACOLOG_COMPENSA_DI
   where log_fecha_vta = v_fecha and log_local = v_local
     and log_terminal in (1, 2, 3, 4, 5, 6);
  say('4. LOG DI borradas: ' || sql%rowcount);

  -- 5. Los grupos GRABADO quedan en CARGADO (como 98_limpia_prueba.sql)
  update VTA_FACOCARGA_YZ_RES
     set res_estado  = 'CARGADO',
         res_mensaje = 'Limpiado con py9_limpiar.sql'
   where res_fecha = v_fecha and res_local = v_local
     and res_terminal in (1, 2, 3, 4, 5, 6)
     and res_estado = 'GRABADO';
  say('5. Grupos pasados a CARGADO: ' || sql%rowcount);

  commit;
  say('Borrado y confirmado (commit).');
exception
  when others then
    dbms_output.put_line('ERROR: ' || sqlerrm);
    raise;
end;
/

-- Control final (solo lectura). ESPERADO: las dos cuentas en 0: no queda
-- nada que exportar ni cargar en el local 5 para el 27-11-2026.
select count(*) lineas_export_restantes
  from table(PKG_F8_EXPORTA_MASIVA_YZ_FACO.fn_lineas(5, 0, to_date('20261127','yyyymmdd'),
                                                         to_date('20261127','yyyymmdd')));

select count(*) filas_libvta_restantes
  from vta_FACOlibvta
 where vta_fecha_venta = to_date('20261127','yyyymmdd')
   and vta_local = 5 and vta_terminal in (1, 2, 3, 4, 5, 6)
   and vta_tiporeg in ('F8', 'Y');
