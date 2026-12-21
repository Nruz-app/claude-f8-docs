-- =====================================================================
-- FCDVT-285 - Instalacion de Exportar Cierres Z de Falabella Chile
-- (Form176, PKG_F8_EXPORTA_MASIVA_Z): pasos 02 y 03
-- xintec-nruz 30-11-2026
--
-- ANTES, y por separado: 00_prechecks.sql.
-- Requiere PKG_F8_CARGA_MASIVA_Z (docs/sql/FCDVT-1-carga-masiva-z-chi, 03 y 04) instalado:
-- el body usa su c_encabezado (93 columnas).
-- DESPUES, por separado: 04_grants_sinonimos.sql (si el exe usa otro
-- usuario) y 05_pruebas.sql.
-- 01_menu_exporta_z.sql (permiso 463) NO va aqui: se ejecuta aparte y solo
-- junto con el exe nuevo. Con el exe anterior la fila 463 cae en el Else
-- de MDIForm1.SubBuscarOpcionMenu (Buttons(463) no existe), da error y
-- corta la carga de los permisos siguientes (mismo caso que el 462 de
-- FCDVT-1 y el 461 de FACO/SFCL).
--
-- Ejecutar desde esta carpeta, conectado como el duenio de las tablas
-- VTA_* (test: INTRANETTS):
--   sqlplus <usuario>@<base> @INSTALAR.sql
-- En DBeaver: ejecutar 02 y 03 en ese orden (Alt+X).
-- =====================================================================
set echo on feedback on serveroutput on
whenever sqlerror exit failure rollback

@@02_pkg_f8_exporta_masiva_z_spec.sql
@@03_pkg_f8_exporta_masiva_z_body.sql

-- Estado esperado: los dos objetos VALID y sin errores
select object_name, object_type, status
  from user_objects
 where object_name = 'PKG_F8_EXPORTA_MASIVA_Z';

select name, type, line, position, text
  from user_errors
 where name = 'PKG_F8_EXPORTA_MASIVA_Z'
 order by type, line, position;
