-- =====================================================================
-- FCDVT-1 - 06_pruebas.sql (SOLO LECTURA)
-- Consultas para revisar una carga: resumen, errores, log y lo que grabo
-- Cargar en libvta / zzz / termstat. EDITAR el numero de carga, la fecha y
-- el local en el bloque de abajo.
-- xintec-nruz 23-11-2026
-- v2 xintec-nruz 15-12-2026: variables bind (antes define/&); secciones 8 y 9
--   (totales de ZZZ y recaudacion como Form19). En DBeaver, al ejecutar pide
--   el valor de :v_carga, :v_fecha y :v_local.
-- =====================================================================
set linesize 250 pagesize 1000 feedback on

-- EDITAR: numero de carga y fecha (dd-mm-yyyy) / local de interes
variable v_carga number
variable v_fecha varchar2(10)
variable v_local number
exec :v_carga := 1; :v_fecha := '30-09-2026'; :v_local := 9001;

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
 where res_carga = :v_carga
 order by res_fecha, res_local, res_terminal;

prompt === 3. Lineas con error de la carga ===
select det_linea, det_fecha, det_local, det_terminal, det_tipo_carga, det_estado
  from vta_carga_z_det
 where det_carga = :v_carga and det_estado = 'ERROR'
 order by det_linea;

prompt === 4. Log de la carga (etapa, campo, motivo) ===
select log_linea, log_etapa, log_campo, log_valor, log_motivo
  from vta_carga_z_log
 where log_carga = :v_carga
 order by log_id;

prompt === 5. Lo que grabo Cargar en libvta (Z del terminal-dia) ===
-- v2: vta_totalvta = bol + ncr + fac + ndb + guia; vta_recaudacion = PAGO KIOSCO +
-- TICKET REGALO NOVIOS; vta_revrecauda = REV PAGO KIOSCO + REV T. REGALO NOVIOS (como Form19)
select vta_local, vta_terminal, vta_tiporeg, vta_secuencia, vta_techkey,
       vta_montobol, vta_montofac, vta_montoncr, vta_montondb, vta_montoguia, vta_totalvta,
       vta_recaudacion, vta_revrecauda, vta_traspasado_por
  from vta_libvta
 where vta_fecha_venta = to_date(:v_fecha,'dd-mm-yyyy')
   and vta_local = :v_local
   and vta_tiporeg = 'F8'
 order by vta_terminal, vta_secuencia;

prompt === 6. Termstat de la carga (marca C_MASIVA) ===
select ter_local, ter_terminal, to_char(ter_fecha,'dd-mm-yyyy') fecha, ter_estado,
       ter_notas, ter_cerradopor
  from vta_termstat
 where ter_fecha = to_date(:v_fecha,'dd-mm-yyyy')
   and ter_local = :v_local
 order by ter_terminal;

prompt === 7. Cuadratura grabada (rec_mdiferenciaz) de la carga ===
select z.rec_techkey, z.rec_mdiferenciaz, z.rec_mprepclaro
  from vta_zzz z
 where z.rec_techkey in (select vta_techkey from vta_libvta
                          where vta_fecha_venta = to_date(:v_fecha,'dd-mm-yyyy')
                            and vta_local = :v_local and vta_tiporeg='F8')
 order by z.rec_techkey;

prompt === 8. Totales de ZZZ que graba la carga (como Form19) y los del trigger ===
select z.rec_techkey, z.REC_MTARJ, z.REC_MTICKETRESTAURANT, z.REC_MTOTATRF, z.REC_MTOTALREVTRF, z.REC_MTELEFONIA, z.REC_MRECAUDACIONES, z.REC_MTOTRECAUDA, z.REC_MREVRECAUDACION, z.REC_MTOTREVRECAUDA,
       z.rec_mefectivo, z.rec_mgiftpercorp
  from vta_zzz z
 where z.rec_techkey in (select vta_techkey from vta_libvta
                          where vta_fecha_venta = to_date(:v_fecha,'dd-mm-yyyy')
                            and vta_local = :v_local and vta_tiporeg='F8')
 order by z.rec_techkey;

prompt === 9. Control: recaudacion de libvta vs ZZZ (esperado: 0 filas) ===
select l.vta_terminal, l.vta_techkey, l.vta_recaudacion, l.vta_revrecauda,
       nvl(z.REC_PAGOKIOSCO,0) + nvl(z.REC_MTICKETREGNOV,0) recauda_zzz,
       nvl(z.REC_REVPAGOKIOSCO,0) + nvl(z.REC_MREVTICKETREGNOV,0) revrecauda_zzz
  from vta_libvta l, vta_zzz z
 where l.vta_fecha_venta = to_date(:v_fecha,'dd-mm-yyyy')
   and l.vta_local = :v_local and l.vta_tiporeg = 'F8' and l.vta_secuencia = 99
   and l.vta_traspasado_por = 'C_MASIVA'
   and z.rec_techkey = l.vta_techkey
   and (nvl(l.vta_recaudacion,0) <> nvl(z.REC_PAGOKIOSCO,0) + nvl(z.REC_MTICKETREGNOV,0)
        or nvl(l.vta_revrecauda,0) <> nvl(z.REC_REVPAGOKIOSCO,0) + nvl(z.REC_MREVTICKETREGNOV,0));
