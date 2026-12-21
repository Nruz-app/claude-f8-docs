-- ============================================================================
-- FCDVT-66 - Paso 02: opciones de Control Bancos en VTA_FACOPARAM (FACO)
-- Objeto : VTA_FACOPARAM, un tipo nuevo con dos codigos:
--            50219 / '01' / 'Corriente'
--            50219 / '08' / 'Ahorros'
--          VTA_DFECHAREG toma el default (sysdate).
-- Exe    : Form61.Combo_16_Faco arma la lista como codigo + glosa
--          ("01 Corriente", "08 Ahorros") con "where vta_ccodtipo = 50219".
--          Para agregar otro tipo de cuenta basta otra fila con el mismo tipo.
-- Si 00_prechecks Q2b mostro el tipo 50219 ocupado con otros codigos, cambiar
-- v_tipo en el bloque EDITAR y el 50219 de Form61.Combo_16_Faco (mismo numero).
-- Idempotente: no duplica filas. Falla (ORA-20066) si el tipo esta ocupado
-- con codigos distintos de '01' y '08'.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

declare
  -- EDITAR: tipo de parametro de Control Bancos (debe coincidir con Form61)
  v_tipo   number := 50219;
  v_otros  number;

  procedure agrega(p_codigo varchar2, p_glosa varchar2) is
  begin
    insert into vta_facoparam (vta_ccodtipo, vta_ccodigo, vta_xglosa)
    select v_tipo, p_codigo, p_glosa
      from dual
     where not exists (select 1
                         from vta_facoparam p
                        where p.vta_ccodtipo = v_tipo
                          and p.vta_ccodigo = p_codigo);
    dbms_output.put_line(v_tipo || ' / ' || p_codigo || ' / ' || p_glosa || ': '
                         || case when sql%rowcount = 1 then 'insertado' else 'ya existia' end);
  end;
begin
  select count(*)
    into v_otros
    from vta_facoparam p
   where p.vta_ccodtipo = v_tipo
     and p.vta_ccodigo not in ('01', '08');

  if v_otros > 0 then
    raise_application_error(-20066, 'FCDVT-66: el tipo ' || v_tipo
      || ' de VTA_FACOPARAM ya se usa con otros codigos. Elegir otro tipo libre.');
  end if;

  agrega('01', 'Corriente');
  agrega('08', 'Ahorros');
  commit;
end;
/

-- Verificacion: esperado 2 filas
select p.vta_ccodtipo, p.vta_ccodigo, p.vta_xglosa, p.vta_dfechareg
  from vta_facoparam p
 where p.vta_ccodtipo = 50219
 order by p.vta_ccodigo;

/
INSERT INTO VTA_FACOPARAM (VTA_CCODTIPO, VTA_CCODIGO, VTA_XGLOSA, VTA_DFECHAREG)
VALUES (50219, '01', 'Corriente', TIMESTAMP'2026-12-18 10:53:02.0');

INSERT INTO VTA_FACOPARAM (VTA_CCODTIPO, VTA_CCODIGO, VTA_XGLOSA, VTA_DFECHAREG)
VALUES (50219, '08', 'Ahorros', TIMESTAMP'2026-12-18 10:53:02.0');