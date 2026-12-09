-- ============================================================================
-- FCDVT-32 - Actualizacion del 09-12-2026: fecha de venta (Colombia, POR ENVIAR)
-- Para una base donde ya estan VTA_FACOCAMBIO_FECHA_CONTABLE y
-- PKG_F8_CAMBIA_FEC_CONT_FACO (version del 02-12-2026, p. ej. test).
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- Grants y sinonimo (paso 04) no cambian: son del package completo.
-- ============================================================================

set echo on
whenever sqlerror exit failure rollback

@01b_alter_fecha_venta.sql
@02_pkg_f8_cambia_fec_cont_faco_spec.sql
@03_pkg_f8_cambia_fec_cont_faco_body.sql

-- Verificacion final: todo VALID y sin errores de compilacion.
select o.object_name, o.object_type, o.status
  from user_objects o
 where o.object_name in ('VTA_FACOCAMBIO_FECHA_CONTABLE', 'PKG_F8_CAMBIA_FEC_CONT_FACO')
 order by o.object_type, o.object_name;

select e.name, e.type, e.line, e.text
  from user_errors e
 where e.name = 'PKG_F8_CAMBIA_FEC_CONT_FACO'
 order by e.type, e.line;
