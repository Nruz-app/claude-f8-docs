-- ============================================================================
-- FCDVT-45 - Paso 99: rollback, por partes (ejecutar solo la que corresponda)
-- Objeto : PKG_VTA_F8LV (body). El exe no cambio: no hay rollback de exe.
-- Los pares hechos con FCDVT-45 siguen siendo validos con el body anterior: usan
-- las mismas columnas y estados. No hay que deshacerlos.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1) Volver el package al body anterior (con NLS_LANG=...WE8ISO8859P1)
--    a) Ambiente cuyo body era igual al clon (00_prechecks Q1 = IGUAL):
-- set define off
-- @anterior/PKG_VTA_F8LV_body_desa_2026-10-26.sql
--    b) Produccion o un ambiente con body DISTINTO: el respaldo que dejo
--       00b_respaldo_body.sql antes de instalar:
-- @respaldo_PKG_VTA_F8LV_body.sql
--
-- 2) Verificar (esperado: VALID, sin errores, 0 lineas con la marca) y entrar a F8:
-- select object_type, status from user_objects where object_name = 'PKG_VTA_F8LV';
-- select line, text from user_errors where name = 'PKG_VTA_F8LV' order by line;
-- select count(*) from user_source
--  where name = 'PKG_VTA_F8LV' and type = 'PACKAGE BODY' and text like '%FCDVT-45%';
--
-- 3) Datos de prueba (solo desa/test): prueba_s1/ps9_limpia.sql
-- ----------------------------------------------------------------------------

-- Informativo: pares hechos con cada llave desde la instalacion.
select substr(b.vta_descripcionpareo, -2) as llave, b.vta_estadopareo, count(*) as pares
  from vta_sfcldepbanco b
 where b.vta_descripcionpareo like '________-L_'
   and b.vta_estadopareo <> 0
 group by substr(b.vta_descripcionpareo, -2), b.vta_estadopareo
 order by 1, 2;
