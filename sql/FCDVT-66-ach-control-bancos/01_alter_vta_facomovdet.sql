-- ============================================================================
-- FCDVT-66 - Paso 01: columna MOV_CONTROL_BANCOS en VTA_FACOMOVDET (FACO)
-- Objeto : VTA_FACOMOVDET.MOV_CONTROL_BANCOS VARCHAR2(15), nullable (los Giros
--          ACH anteriores quedan en nulo). Largo = VTA_FACOPARAM.VTA_CCODIGO.
-- Exe    : Form61.AgregaMovCartaAviso71 (alta), ModificarMovCartaAvisoCo3
--          (modificacion) y DetalleMovCartaAviso (lectura, campo 28).
--          Sin esta columna el exe nuevo da ORA-00904 en los Giros ACH de FACO:
--          ejecutar ANTES de publicar el exe.
-- Package: PKG_FACO_F8_INT_SAP.PRC_LOGDET_F8 (paso 03) la lee para SAP.
-- Oracle 10.2: el ALTER TABLE invalida los objetos que usan VTA_FACOMOVDET
-- (en el clon: PKG_FACO_F8_INT_SAP y PKG_F8_FACO_CIERRE_TER_PM_AP). Al final se
-- recompilan los que hayan quedado INVALID.
-- Idempotente: si la columna ya existe, no la vuelve a crear.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

declare
  v_existe number;
begin
  select count(*)
    into v_existe
    from user_tab_columns c
   where c.table_name = 'VTA_FACOMOVDET'
     and c.column_name = 'MOV_CONTROL_BANCOS';

  if v_existe = 0 then
    execute immediate 'alter table vta_facomovdet add (mov_control_bancos varchar2(15))';
    dbms_output.put_line('MOV_CONTROL_BANCOS creada en VTA_FACOMOVDET');
  else
    dbms_output.put_line('MOV_CONTROL_BANCOS ya existia: sin cambios');
  end if;
end;
/

comment on column vta_facomovdet.mov_control_bancos is
  'FCDVT-66: Control Bancos del Giro ACH (VTA_FACOPARAM tipo 50219: 01 Corriente, 08 Ahorros). Se envia a SAP como Clave control bancos';

-- Recompila lo que dependa de VTA_FACOMOVDET y haya quedado INVALID
declare
  v_sql varchar2(200);
begin
  for r in (select distinct d.name, d.type
              from user_dependencies d,
                   user_objects o
             where d.referenced_name = 'VTA_FACOMOVDET'
               and d.referenced_type = 'TABLE'
               and o.object_name = d.name
               and o.object_type = d.type
               and o.status = 'INVALID'
             order by d.type, d.name) loop
    if r.type = 'PACKAGE BODY' then
      v_sql := 'alter package ' || r.name || ' compile body';
    else
      v_sql := 'alter ' || lower(r.type) || ' ' || r.name || ' compile';
    end if;
    begin
      execute immediate v_sql;
      dbms_output.put_line('OK      ' || v_sql);
    exception
      when others then
        dbms_output.put_line('REVISAR ' || v_sql || ' -> ' || sqlerrm);
    end;
  end loop;
end;
/

-- Verificacion: la columna y los dependientes (esperado: todos VALID)
select c.column_name, c.data_type, c.data_length, c.nullable
  from user_tab_columns c
 where c.table_name = 'VTA_FACOMOVDET'
   and c.column_name = 'MOV_CONTROL_BANCOS';

select distinct o.object_name, o.object_type, o.status
  from user_dependencies d,
       user_objects o
 where d.referenced_name = 'VTA_FACOMOVDET'
   and d.referenced_type = 'TABLE'
   and o.object_name = d.name
   and o.object_type = d.type
 order by o.object_type, o.object_name;
