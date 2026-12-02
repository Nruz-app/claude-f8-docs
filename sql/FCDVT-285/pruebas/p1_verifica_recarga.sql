-- =====================================================================
-- FCDVT-285 - pruebas, p1: verificacion de SOLO LECTURA de la recarga
-- xintec-nruz 30-11-2026
--
-- Despues de Cargar el CSV exportado en Form174 (carga masiva de Z).
-- =====================================================================

prompt === 1. Ultimas cargas (resultado por grupo)
select *
  from (select * from VTA_CARGA_Z_RES order by res_carga desc)
 where rownum <= 10;

prompt === 2. Detalle de las ultimas lineas (estado y errores)
select log_carga, log_linea, log_etapa, log_campo, log_valor, log_motivo
  from (select * from VTA_CARGA_Z_LOG
         where log_etapa in ('ERROR', 'GRABADO')
         order by log_id desc)
 where rownum <= 40;

prompt === 3. Z vigentes por terminal-dia de la fecha probada
select l.vta_fecha_venta fecha, l.vta_local, l.vta_terminal, count(*) z
  from VTA_LIBVTA l
 where l.vta_estado = 'A'
   and l.vta_tiporeg = 'F8'
   and l.vta_fecha_venta = to_date('12-11-2026', 'dd-mm-yyyy')   -- EDITAR
 group by l.vta_fecha_venta, l.vta_local, l.vta_terminal
 order by 2, 3;
