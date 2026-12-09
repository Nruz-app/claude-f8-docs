-- ============================================================================
-- FCDVT-32 - Instalacion: PKG_F8_CAMBIA_FEC_CONT_FACO + VTA_FACOCAMBIO_FECHA_CONTABLE
-- (cambiar la fecha contable / de envio antes del envio a SAP, Falabella Colombia)
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

set echo on
whenever sqlerror exit failure rollback

@01_tabla_faco_cambio_fecha_contable.sql
@01b_alter_fecha_venta.sql
@02_pkg_f8_cambia_fec_cont_faco_spec.sql
@03_pkg_f8_cambia_fec_cont_faco_body.sql

-- El paso 04 (grants) se ejecuta APARTE, reemplazando USUARIO_APP.
-- Base donde 01..03 ya estaban instalados (version del 02-12-2026): usar
-- ACTUALIZAR_FECHA_VENTA.sql en lugar de este script (01 fallaria: la tabla
-- ya existe).

-- Verificacion final: todo VALID y sin errores de compilacion.
select o.object_name, o.object_type, o.status
  from user_objects o
 where o.object_name in ('VTA_FACOCAMBIO_FECHA_CONTABLE', 'PKG_F8_CAMBIA_FEC_CONT_FACO')
 order by o.object_type, o.object_name;

select e.name, e.type, e.line, e.text
  from user_errors e
 where e.name = 'PKG_F8_CAMBIA_FEC_CONT_FACO'
 order by e.type, e.line;
