-- ============================================================================
-- FCDVT-45 - Paso 00b: respaldo del body VIGENTE de PKG_VTA_F8LV (SOLO LECTURA)
-- Escribe respaldo_PKG_VTA_F8LV_body.sql en la carpeta desde donde se ejecuta
-- SQL*Plus. Es el rollback real del ambiente (99_rollback.sql parte 1b):
-- guardarlo con el nombre del ambiente (ej.: respaldo_..._PROD_<fecha>.sql).
-- En DBeaver/Toad/SQL Developer sirve igual "Save source" / "Export DDL" del
-- PACKAGE BODY PKG_VTA_F8LV.
-- El body tiene tildes: usar NLS_LANG=AMERICAN_AMERICA.WE8ISO8859P1 y comprobar
-- que no aparezcan signos "?" en el archivo.
-- No modifica nada: solo lee USER_SOURCE.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

set echo off
set feedback off
set heading off
set pagesize 0
set linesize 4000
set trimspool on
set verify off
set termout off

spool respaldo_PKG_VTA_F8LV_body.sql

prompt set define off
select case when s.line = 1 then 'CREATE OR REPLACE ' end
       || rtrim(s.text, chr(10))
  from user_source s
 where s.name = 'PKG_VTA_F8LV'
   and s.type = 'PACKAGE BODY'
 order by s.line;
prompt /

spool off

set termout on
set feedback on
set heading on
set pagesize 50

prompt Respaldo escrito en respaldo_PKG_VTA_F8LV_body.sql
prompt Revisar que empiece con CREATE OR REPLACE package body y termine en "/".

select count(*) as lineas_respaldadas
  from user_source s
 where s.name = 'PKG_VTA_F8LV'
   and s.type = 'PACKAGE BODY';
