-- =====================================================================
-- FCDVT-1 - s10_terminal_cerrado.sql  (SOLO TEST, DML a mano)
-- Cierra y reabre un terminal para probar el rechazo de Cargar.
-- Requiere s02_dos_terminales.csv ya cargado (T2 GRABADO).
-- xintec-nruz 23-11-2026
-- =====================================================================
set serveroutput on

declare
  v_parte number := 1;   -- EDITAR: 1 = cierra T2, 2 = reabre T2
begin
  if v_parte = 1 then
    -- 1) cierra a mano la Z del terminal 2 (ter_estado = 1)
    update vta_termstat
       set ter_estado = 1
     where ter_local = 9001 and ter_terminal = 2
       and ter_fecha = to_date('21-11-2026', 'dd-mm-yyyy');
    if sql%rowcount = 0 then
      -- si no habia termstat, la crea cerrada
      insert into vta_termstat (ter_local, ter_terminal, ter_fecha, ter_estado, ter_notas, ter_cerradopor)
      values (9001, 2, to_date('21-11-2026', 'dd-mm-yyyy'), 1, 'PRUEBA FCDVT-1', 'PRUEBA');
    end if;
    dbms_output.put_line('Terminal 2 cerrado (ter_estado = 1). Probar Buscar + Cargar s02: Cargar debe rechazar.');
  elsif v_parte = 2 then
    update vta_termstat
       set ter_estado = -1
     where ter_local = 9001 and ter_terminal = 2
       and ter_fecha = to_date('21-11-2026', 'dd-mm-yyyy');
    dbms_output.put_line('Terminal 2 reabierto (ter_estado = -1).');
  end if;
  commit;
end;
/
