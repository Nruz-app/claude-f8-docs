-- =====================================================================
-- FCDVT-287 - pruebas, p2: restaurar la Z apagada por p1 (solo test)
-- xintec-nruz 30-11-2026
--
-- Devuelve a 'A' la Z del 24-11-2026, local 116, terminal 1.
-- =====================================================================

update VTA_SFCLLIBVTA
   set vta_estado = 'A'
 where vta_fecha_venta = to_date('24-11-2026', 'dd-mm-yyyy')
   and vta_local = 116
   and vta_terminal = 1
   and vta_tiporeg = 'F8';

commit;

prompt === Z vigente restaurada (ESPERADO: 1)
select count(*) z_vigentes
  from VTA_SFCLLIBVTA
 where vta_fecha_venta = to_date('24-11-2026', 'dd-mm-yyyy')
   and vta_local = 116
   and vta_terminal = 1
   and vta_tiporeg = 'F8'
   and vta_estado = 'A';
