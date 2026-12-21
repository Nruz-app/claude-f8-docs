-- ============================================================================
-- FCDVT-66 - Instalacion, parte 2 (HU-18.2): envio de la Clave control bancos a SAP
--   03 PKG_FACO_F8_INT_SAP.PRC_LOGDET_F8, movimiento CRACH: agrega
--      <ClaveControlBancos> (tag PROVISIONAL) al final del <Item>.
-- Requisitos:
--   - INSTALAR.sql (parte 1) ya ejecutado: el body lee MOV_CONTROL_BANCOS.
--   - SAP confirmo el nombre y la posicion del tag y su interfaz lo acepta.
--   - 00_prechecks.sql Q3 = IGUAL AL CLON. Si dio DISTINTO, NO usar este script:
--     aplicar 03_parche_PRC_LOGDET_F8.diff a mano sobre el body del ambiente.
--   - Respaldar antes el body vigente del ambiente (rollback, ver 00_LEEME.md).
-- SQL*Plus con NLS_LANG=AMERICAN_AMERICA.WE8ISO8859P1: el 03 va en ISO-8859-1
-- (literales con tildes de COLUMNA_REEMPLAZAR).
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

set echo on
whenever sqlerror exit failure rollback

@03_pkg_faco_f8_int_sap_body.sql

-- Verificacion final: todo VALID y sin errores de compilacion.
select o.object_name, o.object_type, o.status
  from user_objects o
 where o.object_name = 'PKG_FACO_F8_INT_SAP'
 order by o.object_type;

select e.name, e.type, e.line, e.text
  from user_errors e
 where e.name = 'PKG_FACO_F8_INT_SAP'
 order by e.type, e.line;
