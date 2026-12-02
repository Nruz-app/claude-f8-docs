-- =====================================================================
-- FCDVT-287 - pruebas, p1: simular un terminal con Y y SIN Z (solo test)
-- xintec-nruz 30-11-2026
--
-- MODIFICA DATOS. NO ejecutar en produccion.
-- Apaga la Z (vta_tiporeg = 'F8') del 24-11-2026, local 116, terminal 1,
-- dejando vigentes sus 4 Y. Con eso Form176 debe exportar la Z ARMADA
-- (suma de las 4 Y) y despues las 4 Y.
-- Restaurar con p2_restaura_z.sql.
-- =====================================================================

prompt === Antes: Z vigente del terminal
select l.vta_techkey, l.vta_fecha_venta, l.vta_local, l.vta_terminal,
       l.vta_tiporeg, l.vta_estado, l.vta_secuencia
  from VTA_SFCLLIBVTA l
 where l.vta_fecha_venta = to_date('24-11-2026', 'dd-mm-yyyy')
   and l.vta_local = 116
   and l.vta_terminal = 1
   and l.vta_tiporeg = 'F8';

update VTA_SFCLLIBVTA
   set vta_estado = 'I'
 where vta_fecha_venta = to_date('24-11-2026', 'dd-mm-yyyy')
   and vta_local = 116
   and vta_terminal = 1
   and vta_tiporeg = 'F8'
   and vta_estado = 'A';

commit;

prompt === Despues: 0 filas (la Z quedo apagada)
select count(*) z_vigentes
  from VTA_SFCLLIBVTA
 where vta_fecha_venta = to_date('24-11-2026', 'dd-mm-yyyy')
   and vta_local = 116
   and vta_terminal = 1
   and vta_tiporeg = 'F8'
   and vta_estado = 'A';

prompt === Y vigentes del terminal (ESPERADO: 4)
select count(*) y_vigentes
  from VTA_SFCLLIBVTA
 where vta_fecha_venta = to_date('24-11-2026', 'dd-mm-yyyy')
   and vta_local = 116
   and vta_terminal = 1
   and vta_tiporeg = 'Y'
   and vta_estado = 'A';
