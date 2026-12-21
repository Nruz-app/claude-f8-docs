-- =====================================================================
-- FCDVT-1 - 98_limpia_prueba.sql  (SOLO TEST)
-- Borra lo que grabo Cargar en los grupos GRABADO de una carga y los deja
-- de nuevo en CARGADO (para poder repetir la prueba). NO repone lo que
-- Cargar reemplazo (la Z anterior se perdio). No toca las filas de error.
-- EDITAR: el numero de carga y v_ejecutar ('N' = solo cuenta, 'Y' = ejecuta).
-- xintec-nruz 23-11-2026
-- =====================================================================
set serveroutput on

declare
  v_carga    number := 1;      -- EDITAR: numero de carga a limpiar
  v_ejecutar char(1) := 'N';   -- EDITAR: 'N' para contar, 'Y' para ejecutar

  cursor c_grupos is
    select res_fecha, res_local, res_terminal
      from vta_carga_z_res
     where res_carga = v_carga and res_estado = 'GRABADO';
  v_n number := 0;
begin
  for g in c_grupos loop
    v_n := v_n + 1;
    if v_ejecutar = 'Y' then
      -- 1) borra la ZZZ de los techkeys de la Z cargada (marca C_MASIVA)
      delete from vta_zzz
       where rec_techkey in (select vta_techkey from vta_libvta
                              where vta_fecha_venta = g.res_fecha
                                and vta_local = g.res_local
                                and vta_terminal = g.res_terminal
                                and vta_tiporeg = 'F8'
                                and vta_traspasado_por = 'C_MASIVA');
      -- 2) borra la LIBVTA de la Z cargada
      delete from vta_libvta
       where vta_fecha_venta = g.res_fecha
         and vta_local = g.res_local
         and vta_terminal = g.res_terminal
         and vta_tiporeg = 'F8'
         and vta_traspasado_por = 'C_MASIVA';
      -- 3) borra el TERMSTAT creado por la carga (solo si quedo en -1)
      delete from vta_termstat
       where ter_fecha = g.res_fecha
         and ter_local = g.res_local
         and ter_terminal = g.res_terminal
         and ter_estado = -1
         and ter_cerradopor = 'C_MASIVA';
      -- 4) deja el grupo de nuevo en CARGADO
      update vta_carga_z_res
         set res_estado = 'CARGADO', res_mensaje = 'Z cuadrada', res_fechahora = sysdate
       where res_carga = v_carga
         and res_fecha = g.res_fecha and res_local = g.res_local and res_terminal = g.res_terminal;
    end if;
  end loop;

  if v_ejecutar = 'Y' then
    dbms_output.put_line('Limpios ' || v_n || ' grupo(s) GRABADO de la carga ' || v_carga);
    commit;
  else
    dbms_output.put_line('Se limpiarian ' || v_n || ' grupo(s) GRABADO de la carga ' || v_carga
                         || ' (cambiar v_ejecutar a ''Y'' para ejecutar)');
  end if;
end;
/
