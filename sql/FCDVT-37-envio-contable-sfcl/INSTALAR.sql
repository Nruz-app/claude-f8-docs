-- ============================================================================
-- FCDVT-37 - Instalacion: Vendedor/Cajero de Tottus Chile agrupado por dia y local
--   01 PKG_F8_INT_SAP (body): PRC_INS_SEL_DOC_CONTAB7, operacion 1, POR ENVIAR.
-- Requisitos:
--   - 00_prechecks.sql Q1 = IGUAL AL CLON. Si dio DISTINTO, NO usar este script:
--     aplicar 01_parche_contab7_vc.diff a mano sobre el body del ambiente.
--   - 00b_respaldo_body.sql ejecutado (respaldo del body vigente).
-- El exe no cambia (Form159 ya llama a este package para SFCL).
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

set echo on
set define off
whenever sqlerror exit failure rollback

@01_pkg_f8_int_sap_body.sql

-- Un body con errores de compilacion NO corta el script ("created with
-- compilation errors"): revisar estas dos consultas.
show errors package body pkg_f8_int_sap

-- Verificacion final: PACKAGE y PACKAGE BODY en VALID.
select o.object_name, o.object_type, o.status, o.last_ddl_time
  from user_objects o
 where o.object_name = 'PKG_F8_INT_SAP'
 order by o.object_type;

-- Esperado: ninguna fila.
select e.name, e.type, e.line, e.text
  from user_errors e
 where e.name = 'PKG_F8_INT_SAP'
 order by e.type, e.line;

-- Esperado: 4 bloques INI (8 lineas con la marca entre INI y FIN).
select count(*) as lineas_con_marca
  from user_source s
 where s.name = 'PKG_F8_INT_SAP'
   and s.type = 'PACKAGE BODY'
   and s.text like '%FCDVT-37%';
