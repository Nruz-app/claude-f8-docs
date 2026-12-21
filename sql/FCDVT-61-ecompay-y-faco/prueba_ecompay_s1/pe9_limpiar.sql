-- =====================================================================
-- FCDVT-61 (HU-16.1) - Sesion de prueba 1 "ECOMPAY en la Z y en las Y"
-- pe9: limpiar para repetir. MODIFICA DATOS: lo ejecuta el usuario, en
-- TEST, revisando antes el conteo. xintec-nruz 14-12-2026
-- Fuente: py9_limpiar.sql de FCDVT-14-carga-masiva-yz-faco/prueba_carga_y_compensa_di_s10_exporta
-- sin los sobres, la DI ni su log (esta sesion no los usa).
--
-- Sesion 1: fecha 11-12-2026, local 5, terminales 1 a 3. Borra lo que
-- grabo Cargar (Form174): la zzz de los techkeys de la libvta 'F8'/'Y',
-- esa libvta, las termstaty del dia y la termstat con la glosa 'CARGA
-- MASIVA DE CIERRE Z - CARGA <n>' (las precreadas en -1 se conservan).
-- Deja los grupos de la carga en CARGADO.
--
-- OJO: Cargar REEMPLAZA, asi que lo que habia antes en cada terminal-dia
-- NO se repone. Usar solo con terminales exclusivas de la prueba (pe0 sin
-- filas al empezar). Primero con v_ejecutar = 'N' (solo cuenta) y
-- despues con 'S'. NO es para produccion.
-- Oracle 10.2: la lista de terminales va como IN explicito; EDITAR en
-- las clausulas si cambian las terminales.
-- En DBeaver: ejecutar el bloque como script (Alt+X) y ver la salida en
-- la pestana Output (habilitar "Show server output").
-- =====================================================================
set serveroutput on

declare
  v_fecha    date   := to_date('20261211', 'yyyymmdd');  -- EDITAR: fecha de la prueba
  v_local    number := 5;                                -- EDITAR: local de la prueba
  v_ejecutar varchar2(1) := 'N';                          -- EDITAR: 'N' solo cuenta, 'S' borra

  v_n number;

  procedure say (p_txt in varchar2) is
  begin
    dbms_output.put_line(p_txt);
  end;
begin
  -- Control previo (repetir con 'N' al final: todo 0)
  select count(*) into v_n from vta_FACOzzz
   where rec_techkey in (select vta_techkey from vta_FACOlibvta
                          where vta_fecha_venta = v_fecha and vta_local = v_local
                            and vta_terminal in (1, 2, 3)
                            and vta_tiporeg in ('F8', 'Y')
                            and vta_techkey is not null);
  say('ZZZ       (de la libvta F8/Y):   ' || v_n);
  select count(*) into v_n from vta_FACOlibvta
   where vta_fecha_venta = v_fecha and vta_local = v_local
     and vta_terminal in (1, 2, 3)
     and vta_tiporeg in ('F8', 'Y');
  say('LIBVTA    (F8/Y del dia):        ' || v_n);
  select count(*) into v_n from vta_FACOtermstaty
   where ter_fecha = v_fecha and ter_local = v_local
     and ter_terminal in (1, 2, 3);
  say('TERMSTATY (del dia):             ' || v_n);
  select count(*) into v_n from vta_FACOtermstat
   where ter_fecha = v_fecha and ter_local = v_local
     and ter_terminal in (1, 2, 3)
     and ter_notas like 'CARGA MASIVA DE CIERRE Z - CARGA %';
  say('TERMSTAT  (creadas por la carga): ' || v_n);
  select count(*) into v_n from VTA_FACOCARGA_YZ_RES
   where res_fecha = v_fecha and res_local = v_local
     and res_terminal in (1, 2, 3)
     and res_estado = 'GRABADO';
  say('CARGAS    (grupos GRABADO):      ' || v_n);

  say('--------------------------------------------------');
  if v_ejecutar <> 'S' then
    say('v_ejecutar = N: solo conteo, no se borro nada.');
    return;
  end if;

  -- 1. Lo grabado por Cargar (Form174): primero la zzz, por techkey
  delete from vta_FACOzzz
   where rec_techkey in (select vta_techkey from vta_FACOlibvta
                          where vta_fecha_venta = v_fecha
                            and vta_local = v_local
                            and vta_terminal in (1, 2, 3)
                            and vta_tiporeg in ('F8', 'Y')
                            and vta_techkey is not null);
  say('1. ZZZ borradas: ' || sql%rowcount);

  delete from vta_FACOlibvta
   where vta_fecha_venta = v_fecha and vta_local = v_local
     and vta_terminal in (1, 2, 3)
     and vta_tiporeg in ('F8', 'Y');
  say('   LIBVTA F8/Y borradas: ' || sql%rowcount);

  -- Las termstaty del dia se borran todas (la caja era exclusiva de la
  -- prueba; pe0 consulta 6 tenia que dar sin filas al empezar)
  delete from vta_FACOtermstaty
   where ter_fecha = v_fecha and ter_local = v_local
     and ter_terminal in (1, 2, 3);
  say('   TERMSTATY borradas: ' || sql%rowcount);

  -- La termstat solo si la CREO la carga (glosa con el numero); las
  -- precreadas en -1, sin glosa, se conservan
  delete from vta_FACOtermstat
   where ter_fecha = v_fecha and ter_local = v_local
     and ter_terminal in (1, 2, 3)
     and ter_notas like 'CARGA MASIVA DE CIERRE Z - CARGA %';
  say('   TERMSTAT (creadas por la carga) borradas: ' || sql%rowcount);

  -- 2. Los grupos GRABADO quedan en CARGADO (como 98_limpia_prueba.sql)
  update VTA_FACOCARGA_YZ_RES
     set res_estado  = 'CARGADO',
         res_mensaje = 'Limpiado con pe9_limpiar.sql (FCDVT-61)'
   where res_fecha = v_fecha and res_local = v_local
     and res_terminal in (1, 2, 3)
     and res_estado = 'GRABADO';
  say('2. Grupos pasados a CARGADO: ' || sql%rowcount);

  commit;
  say('Borrado y confirmado (commit).');
exception
  when others then
    rollback;
    dbms_output.put_line('ERROR: ' || sqlerrm);
    raise;
end;
/

-- Control final (solo lectura). ESPERADO: 0.
select count(*) filas_libvta_restantes
  from vta_FACOlibvta
 where vta_fecha_venta = to_date('20261211','yyyymmdd')
   and vta_local = 5 and vta_terminal in (1, 2, 3)
   and vta_tiporeg in ('F8', 'Y');
