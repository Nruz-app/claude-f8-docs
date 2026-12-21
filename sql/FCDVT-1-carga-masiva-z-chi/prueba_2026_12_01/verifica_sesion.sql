-- =====================================================================
-- FCDVT-1 - Sesion de prueba 01-12-2026 (SOLO LECTURA)
-- Carga masiva de cierres Z de Falabella Chile: fecha 30-11-2026,
-- local 9001, terminales 1, 10 y 12.
-- Ejecutar en test como duenio de VTA_* (alter session set current_schema = INTRANETTS).
-- Bloque A: antes de Buscar/Cargar. Bloque B: despues de Cargar.
-- xintec-nruz 01-12-2026
-- =====================================================================
set linesize 250 pagesize 1000 feedback on

-- EDITAR: numero de carga que informa Cargar (el siguiente a la carga 7 del 24-11)
define v_carga = 8

prompt === 0. Fecha de hoy (la carga exige fecha ANTERIOR a hoy: fn_fecha) ===
select to_char(sysdate,'dd-mm-yyyy hh24:mi') hoy from dual;

prompt === A1. Terminales del local 9001 vigentes al 30-11-2026 (esperado: 3 filas) ===
select t.ter_local, t.ter_terminal, t.ter_estado,
       to_char(t.ter_fechalta,'dd-mm-yyyy') alta,
       to_char(t.ter_fechabaja,'dd-mm-yyyy') baja
  from vta_terminales t
 where t.ter_local = 9001
   and t.ter_terminal in (1, 10, 12)
   and (t.ter_fechabaja >= to_date('30-11-2026','dd-mm-yyyy') or t.ter_fechabaja is null)
 order by t.ter_terminal;

prompt === A2. TERMSTAT del terminal-dia (esperado: 0 filas; ninguna en estado 1/2) ===
select ter_local, ter_terminal, ter_estado, ter_cerradopor
  from vta_termstat
 where ter_local = 9001
   and ter_terminal in (1, 10, 12)
   and ter_fecha = to_date('30-11-2026','dd-mm-yyyy')
 order by ter_terminal;

prompt === A3. Z ya existente ese terminal-dia (esperado: 0 filas; Cargar reemplaza) ===
select vta_local, vta_terminal, vta_tiporeg, vta_secuencia, vta_techkey, vta_totalvta
  from vta_libvta
 where vta_fecha_venta = to_date('30-11-2026','dd-mm-yyyy')
   and vta_local = 9001
   and vta_terminal in (1, 10, 12)
   and vta_tiporeg = 'F8'
 order by vta_terminal, vta_secuencia;

prompt ============================================================
prompt === BLOQUE B: DESPUES DE CARGAR ===
prompt ============================================================

prompt === B1. Resumen de la carga (esperado: T1 y T10 GRABADO 'Grabado: Z'; T12 ERROR 'Z descuadrada: diferencia -50000.') ===
select res_carga, to_char(res_fecha,'dd-mm-yyyy') fecha, res_local, res_terminal,
       res_cant_z, res_total_z, res_estado, res_mensaje, res_usuario
  from vta_carga_z_res
 where res_carga = &v_carga
 order by res_terminal;

prompt === B2. Lineas con error de la carga (esperado: la linea del T12) ===
select det_linea, to_char(det_fecha,'dd-mm-yyyy') fecha, det_local, det_terminal, det_estado
  from vta_carga_z_det
 where det_carga = &v_carga and det_estado = 'ERROR'
 order by det_linea;

prompt === B3. Log de la carga (etapa, campo, motivo) ===
select log_linea, log_etapa, log_campo, log_valor, log_motivo
  from vta_carga_z_log
 where log_carga = &v_carga
 order by log_id;

prompt === B4. Lo que grabo Cargar en libvta (esperado: 2 filas F8/99, traspasado por C_MASIVA) ===
select vta_local, vta_terminal, vta_tiporeg, vta_secuencia, vta_techkey,
       vta_montobol, vta_totalvta, vta_recaudacion, vta_traspasado_por
  from vta_libvta
 where vta_fecha_venta = to_date('30-11-2026','dd-mm-yyyy')
   and vta_local = 9001
   and vta_tiporeg = 'F8'
 order by vta_terminal, vta_secuencia;

prompt === B5. Cuadratura grabada (esperado: 2 filas con rec_mdiferenciaz = 0) ===
select l.vta_terminal, z.rec_techkey, z.rec_mdiferenciaz
  from vta_zzz z
  join vta_libvta l on l.vta_techkey = z.rec_techkey
 where l.vta_fecha_venta = to_date('30-11-2026','dd-mm-yyyy')
   and l.vta_local = 9001
   and l.vta_tiporeg = 'F8'
 order by l.vta_terminal;

prompt === B6. Termstat de la carga (esperado: T1 y T10 en -1 con C_MASIVA; el T12 no existe) ===
select ter_local, ter_terminal, to_char(ter_fecha,'dd-mm-yyyy') fecha, ter_estado,
       ter_notas, ter_cerradopor
  from vta_termstat
 where ter_fecha = to_date('30-11-2026','dd-mm-yyyy')
   and ter_local = 9001
 order by ter_terminal;
