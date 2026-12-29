-- ============================================================================
-- FCDVT-45 - prueba_s1, paso 1: datos FICTICIOS. SOLO desa/test, NUNCA produccion.
-- Inserta 17 depositos y 16 recuentos de enero de 2001 (casos E01 a E15) con el
-- usuario FCDVT45. La fecha antigua aisla la prueba: Form85 procesa TODOS los
-- pendientes hasta la fecha elegida, y con 20-01-2001 solo entran estos.
-- Se detiene si ya hay depositos pendientes hasta esa fecha.
-- Despues: Form85 con fecha 20-01-2001, ps2_verifica.sql y ps9_limpia.sql.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

set serveroutput on
whenever sqlerror exit failure rollback

declare
  -- EDITAR: poner 'S' solo despues de confirmar que la base es desa o test
  v_es_test   varchar2(1) := 'N';
  v_n         number;
  v_local1    number;
  v_suc1      number;
  v_local2    number;

  procedure dep(p_caso varchar2, p_dia number, p_forma varchar2, p_num number, p_monto number) is
  begin
    insert into vta_sfcldepbanco
      (dep_nnumcontrato, dep_crutcliente, dep_dfechaenvio, vta_codprs, vta_local,
       dep_cidentsegundo, dep_crutdeudor, dep_cnombredeudor, dep_nmoneda,
       dep_mmontorecaud, dep_dfechapago, dep_mmontopagado, dep_mmontorecargos,
       dep_csucursal, dep_formapago)
    values
      (0, 'FCDVT45', date '2001-01-20', v_suc1, v_suc1,
       0, 'FCDVT45', 'PRUEBA FCDVT-45 ' || p_caso, 0,
       p_monto, date '2001-01-01' + p_dia - 1, p_monto, p_num,
       to_char(v_suc1), p_forma);
  end;

  procedure rec(p_caso varchar2, p_dia number, p_tipo number, p_num varchar2,
                p_monto number, p_local number, p_guia number) is
  begin
    insert into vta_sfclrecuentotesor
      (vta_dfechaventa, vta_clocal, vta_dfechaingreso, vta_dfechadeposito,
       vta_ctipopago, vta_ctipobanco, vta_cnumguia, vta_cnumdeposito,
       vta_monto, vta_cestado, vta_xusuario, vta_xdescripcion, vta_idregistro)
    values
      (date '2001-01-05', p_local, date '2001-01-05', date '2001-01-01' + p_dia - 1,
       p_tipo, 0, to_char(p_guia), p_num,
       p_monto, 1, 'FCDVT45', 'PRUEBA FCDVT-45 ' || p_caso,
       seq_vta_sfclrecuentotesor.nextval);
  end;
begin
  select count(*) into v_n
    from vta_sfcldepbanco b
   where b.dep_dfechapago <= date '2001-01-20'
     and b.vta_estadopareo = 0;

  if v_es_test <> 'S' then
    raise_application_error(-20045, 'Editar v_es_test: este script es solo para desa/test');
  end if;
  if v_n > 0 then
    raise_application_error(-20046, 'Hay ' || v_n || ' depositos pendientes hasta el 20-01-2001: revisar o ejecutar ps9_limpia.sql');
  end if;

  -- Local 1 y su sucursal; local 2 de otra sucursal (caso E15).
  select min(c.vta_localsrx) into v_local1
    from vta_sfclcodprosegur c
   where regexp_like(trim(c.vta_clientesif), '^[1-9][0-9]{0,4}$');
  select min(to_number(trim(c.vta_clientesif))) into v_suc1
    from vta_sfclcodprosegur c
   where c.vta_localsrx = v_local1
     and regexp_like(trim(c.vta_clientesif), '^[1-9][0-9]{0,4}$');
  select min(c.vta_localsrx) into v_local2
    from vta_sfclcodprosegur c
   where c.vta_localsrx not in
         (select x.vta_localsrx
            from vta_sfclcodprosegur x
           where ltrim(trim(x.vta_clientesif), '0') = to_char(v_suc1));
  if v_local1 is null or v_suc1 is null or v_local2 is null then
    raise_application_error(-20047, 'VTA_SFCLCODPROSEGUR no tiene dos sucursales para la prueba');
  end if;

  -- E01: Efectivo, todo igual
  dep('E01', 10, 'E', 853857, 4501001);
  rec('E01', 10, 1, '853857', 4501001, v_local1, 11);
  -- E02: Cheque, todo igual
  dep('E02', 10, 'D', 741168, 4502001);
  rec('E02', 10, 2, '741168', 4502001, v_local1, 21);
  -- E03: Recuento 2 dias antes
  dep('E03', 10, 'E', 391192, 4503001);
  rec('E03', 8, 1, '391192', 4503001, v_local1, 31);
  -- E04: Recuento 2 dias despues
  dep('E04', 10, 'E', 221143, 4504001);
  rec('E04', 12, 1, '221143', 4504001, v_local1, 41);
  -- E05: Recuento 3 dias despues
  dep('E05', 10, 'E', 211185, 4505001);
  rec('E05', 13, 1, '211185', 4505001, v_local1, 51);
  -- E06: Tipo distinto: efectivo y cheque
  dep('E06', 10, 'E', 421193, 4506001);
  rec('E06', 10, 2, '421193', 4506001, v_local1, 61);
  -- E07: Solo 3 digitos iguales
  dep('E07', 10, 'E', 711166, 4507001);
  rec('E07', 10, 1, '712166', 4507001, v_local1, 71);
  -- E08: Mismo monto y fecha, otro numero
  dep('E08', 10, 'E', 611111, 4508001);
  rec('E08', 10, 1, '622222', 4508001, v_local1, 81);
  -- E09: Tipo 5 con numero de deposito 0
  dep('E09', 10, 'D', 633333, 4509001);
  rec('E09', 10, 5, '0', 4509001, v_local1, 91);
  -- E10: Un deposito y dos recuentos iguales
  dep('E10', 10, 'E', 644444, 4510001);
  rec('E10', 10, 1, '644444', 4510001, v_local1, 101);
  rec('E10', 10, 1, '644444', 4510001, v_local1, 102);
  -- E11: Dos depositos iguales y un recuento
  dep('E11', 10, 'E', 655555, 4511001);
  dep('E11', 10, 'E', 655555, 4511001);
  rec('E11', 10, 1, '655555', 4511001, v_local1, 111);
  -- E12: Numero del banco con cero a la izquierda
  dep('E12', 10, 'E', 153, 4512001);
  rec('E12', 10, 1, '8420153', 4512001, v_local1, 121);
  -- E13: Termina en 153 pero no en 0153
  dep('E13', 10, 'E', 153, 4513001);
  rec('E13', 10, 1, '8428153', 4513001, v_local1, 131);
  -- E14A: Mismo numero un dia antes que E14B
  dep('E14A', 9, 'E', 677777, 4514001);
  -- E14B: El recuento es de esta fecha
  dep('E14B', 10, 'E', 677777, 4514001);
  rec('E14B', 10, 1, '677777', 4514001, v_local1, 141);
  -- E15: Recuento de otra sucursal
  dep('E15', 10, 'E', 688888, 4515001);
  rec('E15', 10, 1, '688888', 4515001, v_local2, 151);

  commit;
  dbms_output.put_line('Cargado. Sucursal ' || v_suc1 || ', local ' || v_local1
                       || ', local de otra sucursal ' || v_local2);
end;
/
