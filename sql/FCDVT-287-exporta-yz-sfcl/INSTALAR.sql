-- =====================================================================
-- FCDVT-287 - Instalacion de Exportar Cierres Y y Z de Tottus Chile
-- (Form176, PKG_F8_EXPORTA_MASIVA_YZ_SFCL): pasos 02 y 03
-- xintec-nruz 30-11-2026
--
-- ANTES, y por separado: 00_prechecks.sql.
-- Requiere PKG_F8_CARGA_MASIVA_YZ_SFCL (docs/sql/FCDVT-10-carga-masiva-yz-sfcl, 03 y 04)
-- instalado: el body usa su c_encabezado.
-- DESPUES, por separado: 04_grants_sinonimos.sql (si el exe usa otro
-- usuario) y 05_pruebas.sql.
-- 01_menu_exporta_yz_sfcl.sql (permiso 461) NO va aqui: se ejecuta aparte
-- y solo junto con el exe nuevo. Con el exe anterior la fila 461 cae en el
-- Else de MDIForm1.SubBuscarOpcionMenu (Buttons(461) no existe), da error
-- y corta la carga de los permisos siguientes (mismo caso que el 460 de
-- FCDVT-14 y el 461 de FACO).
--
-- Ejecutar desde esta carpeta, conectado como el duenio de las tablas
-- VTA_* (test: INTRANETTS):
--   sqlplus <usuario>@<base> @INSTALAR.sql
-- En DBeaver: ejecutar 02 y 03 en ese orden (Alt+X).
-- =====================================================================
set echo on feedback on serveroutput on
whenever sqlerror exit failure rollback

@@02_pkg_f8_exporta_masiva_yz_sfcl_spec.sql
@@03_pkg_f8_exporta_masiva_yz_sfcl_body.sql

-- Estado esperado: los dos objetos VALID y sin errores
select object_name, object_type, status
  from user_objects
 where object_name = 'PKG_F8_EXPORTA_MASIVA_YZ_SFCL';

select name, type, line, position, text
  from user_errors
 where name = 'PKG_F8_EXPORTA_MASIVA_YZ_SFCL'
 order by type, line, position;
