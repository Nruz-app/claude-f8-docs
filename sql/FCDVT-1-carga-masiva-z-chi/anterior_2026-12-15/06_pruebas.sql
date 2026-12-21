-- =====================================================================
-- FCDVT-1 - 06_pruebas.sql (SOLO LECTURA)
-- Consultas para revisar una carga: resumen, errores, log y lo que grabo
-- Cargar en libvta / zzz / termstat. EDITAR el numero de carga y la fecha.
-- xintec-nruz 23-11-2026
-- =====================================================================
set linesize 250 pagesize 1000 feedback on

-- EDITAR: numero de carga y fecha/local de interes
define v_carga = 1
define v_fecha  = '30-09-2026'
define v_local  = 9001

prompt === 1. Ultimas cargas ===
select res_carga, count(*) grupos,
       sum(case when res_estado='GRABADO' then 1 else 0 end) grabados,
       sum(case when res_estado='ERROR'   then 1 else 0 end) errores
  from vta_carga_z_res
 group by res_carga
 order by res_carga desc;

prompt === 2. Resumen de la carga ===
select res_carga, to_char(res_fecha,'dd-mm-yyyy') fecha, res_local, res_terminal,
       res_cant_z, res_total_z, res_estado, res_mensaje, res_usuario
  from vta_carga_z_res
 where res_carga = &v_carga
 order by res_fecha, res_local, res_terminal;

prompt === 3. Lineas con error de la carga ===
select det_linea, det_fecha, det_local, det_terminal, det_estado
  from vta_carga_z_det
 where det_carga = &v_carga and det_estado = 'ERROR'
 order by det_linea;

prompt === 4. Log de la carga (etapa, campo, motivo) ===
select log_linea, log_etapa, log_campo, log_valor, log_motivo
  from vta_carga_z_log
 where log_carga = &v_carga
 order by log_id;

prompt === 5. Lo que grabo Cargar en libvta (Z del terminal-dia) ===
select vta_local, vta_terminal, vta_tiporeg, vta_secuencia, vta_techkey,
       vta_montobol, vta_montofac, vta_montoncr, vta_totalvta,
       vta_recaudacion, vta_revrecauda, vta_traspasado_por
  from vta_libvta
 where vta_fecha_venta = to_date('&v_fecha','dd-mm-yyyy')
   and vta_local = &v_local
   and vta_tiporeg = 'F8'
 order by vta_terminal, vta_secuencia;

prompt === 6. Termstat de la carga (marca C_MASIVA) ===
select ter_local, ter_terminal, to_char(ter_fecha,'dd-mm-yyyy') fecha, ter_estado,
       ter_notas, ter_cerradopor
  from vta_termstat
 where ter_fecha = to_date('&v_fecha','dd-mm-yyyy')
   and ter_local = &v_local
 order by ter_terminal;

prompt === 7. Cuadratura grabada (rec_mdiferenciaz) de la carga ===
select z.rec_techkey, z.rec_mdiferenciaz, z.rec_mprepclaro
  from vta_zzz z
 where z.rec_techkey in (select vta_techkey from vta_libvta
                          where vta_fecha_venta = to_date('&v_fecha','dd-mm-yyyy')
                            and vta_local = &v_local and vta_tiporeg='F8')
 order by z.rec_techkey;
