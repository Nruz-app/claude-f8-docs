-- ============================================================================
-- FCDVT-66 - Paso 10: pruebas de SOLO LECTURA (Falabella Colombia, FACO)
-- Despues de instalar 01-03 y de grabar Giros ACH con el exe nuevo (Form61).
-- PRC_LOGDET_F8 solo hace SELECT (no graba nada): se puede llamar para ver el
-- XML que recibiria SAP.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

set serveroutput on size 1000000

prompt === P1. Opciones de Control Bancos (esperado: 01 Corriente, 08 Ahorros) ==

select p.vta_ccodtipo, p.vta_ccodigo, p.vta_xglosa
  from vta_facoparam p
 where p.vta_ccodtipo = 50219
 order by p.vta_ccodigo;

prompt === P2. Giros ACH de los ultimos 7 dias con su Control Bancos =============
prompt -- Los grabados con el exe nuevo tienen 01 u 08; los anteriores, nulo. --

select m.mov_fecha, m.mov_local, m.mov_terminal, m.mov_cierrey, m.mov_monto,
       m.mov_cta_bco, m.mov_control_bancos, m.mov_llave_sap, m.mov_hechopor
  from vta_facomovdet m
 where m.mov_numnc = 71
   and m.mov_fecha >= trunc(sysdate) - 7
 order by m.mov_fecha desc, m.mov_local, m.mov_terminal;

prompt === P3. Envios CRACH recientes (A_ID_GUID para el bloque P4) ===============

select e.a_id_guid, e.a_tipogroup_sap, e.a_estado, e.n_monto, e.d_fecha_documento,
       m.mov_control_bancos
  from sap_enviados_faco e,
       vta_facomovdet m
 where e.a_movimiento = 'CRACH'
   and m.mov_numnc (+) = 71
   and m.mov_llave_sap (+) = e.a_tipogroup_sap
   and e.d_fecha_documento >= trunc(sysdate) - 30
 order by e.d_fecha_documento desc;

prompt === P4. XML que arma PRC_LOGDET_F8 para un envio CRACH ====================
prompt -- Esperado: <ClaveControlBancos>01|08</ClaveControlBancos> al final del <Item>. --

declare
  -- EDITAR: A_ID_GUID de SAP_ENVIADOS_FACO (consulta P3)
  v_guid  varchar2(33) := 'PEGAR_AQUI_EL_A_ID_GUID';
  v_xml   clob;
  v_pos   number := 1;
begin
  pkg_faco_f8_int_sap.prc_logdet_f8(v_guid, v_xml);
  if v_xml is null then
    dbms_output.put_line('Sin XML: revisar el GUID');
  else
    while v_pos <= dbms_lob.getlength(v_xml) loop
      dbms_output.put_line(dbms_lob.substr(v_xml, 250, v_pos));
      v_pos := v_pos + 250;
    end loop;
  end if;
end;
/
