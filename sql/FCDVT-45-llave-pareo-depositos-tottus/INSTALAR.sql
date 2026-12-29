-- ============================================================================
-- FCDVT-45 - Instalacion: llave de pareo de depositos banco - tienda (Tottus CL)
--   01 PKG_VTA_F8LV (body): proc_pareobancorecauda.
-- Requisitos:
--   - 00_prechecks.sql Q1 = IGUAL AL CLON. Si dio DISTINTO, NO usar este script:
--     aplicar 01_parche_pareo.diff a mano sobre el body del ambiente.
--   - 00b_respaldo_body.sql ejecutado (respaldo del body vigente).
--   - FUERA DE HORARIO: el package tambien valida el login de F8.
-- SQL*Plus con NLS_LANG=AMERICAN_AMERICA.WE8ISO8859P1: el 01 va en ISO-8859-1.
-- El exe no cambia (Form85 ya muestra el texto que devuelve el procedimiento).
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

set echo on
set define off
whenever sqlerror exit failure rollback

@01_pkg_vta_f8lv_body.sql

-- Un body con errores de compilacion NO corta el script. Si aparece alguno,
-- volver atras de inmediato (99_rollback.sql): el login depende de este package.
show errors package body pkg_vta_f8lv

-- Esperado: PACKAGE y PACKAGE BODY en VALID.
select o.object_name, o.object_type, o.status, o.last_ddl_time
  from user_objects o
 where o.object_name = 'PKG_VTA_F8LV'
 order by o.object_type;

-- Esperado: ninguna fila.
select e.name, e.type, e.line, e.text
  from user_errors e
 where e.name = 'PKG_VTA_F8LV'
 order by e.type, e.line;

-- Esperado: 2 lineas con la marca (INI y FIN).
select count(*) as lineas_con_marca
  from user_source s
 where s.name = 'PKG_VTA_F8LV'
   and s.type = 'PACKAGE BODY'
   and s.text like '%FCDVT-45%';

-- Esperado: 0. Si no, las tildes se grabaron mal: revisar NLS_LANG y reinstalar.
select count(*) as tildes_perdidas
  from user_source s
 where s.name = 'PKG_VTA_F8LV'
   and s.type = 'PACKAGE BODY'
   and s.text like '%per_descripci%'
   and s.text not like '%per_descripci' || unistr('\00F3') || 'n%';
