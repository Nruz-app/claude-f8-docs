-- =====================================================================
-- FCDVT-287 - Paso 04: permisos y sinonimo de
-- PKG_F8_EXPORTA_MASIVA_YZ_SFCL para el usuario del exe F8 (SFCL)
-- xintec-nruz 30-11-2026
--
-- Si el exe (Setup.ini, [CONNECT]) se conecta como el duenio de las
-- tablas VTA_*, este paso no hace falta. Si usa otro usuario, completar
-- los valores marcados EDITAR. Form176 solo ejecuta el package (no lee
-- tablas nuevas; los combos leen VTA_SFCLLOCALES y VTA_SFCLTERMINALES,
-- que el exe ya usa).
-- =====================================================================
set serveroutput on

-- A) Como el duenio (test: INTRANETTS)
declare
  v_usuario varchar2(30) := 'UINTRANETTS';   -- EDITAR: usuario del exe
begin
  execute immediate 'grant execute on PKG_F8_EXPORTA_MASIVA_YZ_SFCL to ' || v_usuario;
  dbms_output.put_line('Grant dado a ' || v_usuario);
end;
/

-- B) Como DBA (CREATE ANY SYNONYM)
declare
  v_usuario varchar2(30) := 'UINTRANETTS';   -- EDITAR: usuario del exe
  v_duenio  varchar2(30) := 'INTRANETTS';    -- EDITAR: duenio de las tablas
begin
  execute immediate 'create or replace synonym ' || v_usuario ||
                    '.PKG_F8_EXPORTA_MASIVA_YZ_SFCL for ' || v_duenio ||
                    '.PKG_F8_EXPORTA_MASIVA_YZ_SFCL';
  dbms_output.put_line('Sinonimo creado para ' || v_usuario);
end;
/

-- Verificacion
select owner, object_name, object_type, status
  from all_objects
 where object_name = 'PKG_F8_EXPORTA_MASIVA_YZ_SFCL'
 order by owner;
