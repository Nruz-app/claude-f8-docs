-- ============================================================================
-- FCDVT-27 - Paso 04: permisos y sinonimo de PKG_F8_CAMBIA_FECHA_CONTABLE
-- Objeto : grant de ejecucion y sinonimo privado para el usuario del exe
-- Exe    : Form159 (f8a.exe) llama al package SIN prefijo de esquema, asi que el
--          usuario de [CONNECT] necesita el grant Y el sinonimo (en test el exe
--          usa UINTRANETTS, que tiene un sinonimo privado por cada objeto, p. ej.
--          UINTRANETTS.PKG_FACO_F8_INT_SAP). Si el exe se conecta como el duenio
--          de las tablas VTA_* (desarrollo), este paso no hace falta.
-- Patron : docs/sql/FCDVT-259-exporta-yz-faco/04_grants_sinonimos.sql
-- -- EDITAR ------------------------------------------------------------------
-- v_usuario = usuario del exe ([CONNECT]); v_duenio = duenio de las tablas.
-- ----------------------------------------------------------------------------
-- ============================================================================
set serveroutput on

-- A) Como el duenio (test: INTRANETTS)
declare
  v_usuario varchar2(30) := 'UINTRANETTS';   -- EDITAR: usuario del exe
begin
  execute immediate 'grant execute on PKG_F8_CAMBIA_FECHA_CONTABLE to ' || v_usuario;
  dbms_output.put_line('Grant dado a ' || v_usuario);
end;
/

-- B) Como DBA (CREATE ANY SYNONYM)
declare
  v_usuario varchar2(30) := 'UINTRANETTS';   -- EDITAR: usuario del exe
  v_duenio  varchar2(30) := 'INTRANETTS';    -- EDITAR: duenio de las tablas
begin
  execute immediate 'create or replace synonym ' || v_usuario || '.PKG_F8_CAMBIA_FECHA_CONTABLE'
                    || ' for ' || v_duenio || '.PKG_F8_CAMBIA_FECHA_CONTABLE';
  dbms_output.put_line('Sinonimo ' || v_usuario || '.PKG_F8_CAMBIA_FECHA_CONTABLE');
end;
/

-- Verificacion (ESPERADO: el sinonimo del usuario del exe)
select owner, synonym_name, table_owner, table_name
  from all_synonyms
 where table_name = 'PKG_F8_CAMBIA_FECHA_CONTABLE';
