-- =====================================================================
-- FCDVT-287 - Rollback, por partes (ejecutar solo la parte que corresponda)
-- xintec-nruz 30-11-2026
--
-- Las dos partes son independientes. Ninguna borra datos de cierres:
-- el package es de solo lectura.
-- En el exe, la vuelta atras es volver a los respaldos .bak_FCDVT-287 de
-- Form176.frm y MDIForm1.frm y sincronizar docs/Cambios.
-- =====================================================================
set feedback on serveroutput on

-- ---------------------------------------------------------------------
-- PARTE A - Rollback de 01_menu_exporta_yz_sfcl.sql
--      Quita el permiso 461 (submenu "Exportar Cierres Y y Z" de SFCL).
--      El exe sigue funcionando: sin filas 461 la rama de MDIForm1 nunca
--      se ejecuta y el submenu queda oculto.
-- ---------------------------------------------------------------------
delete from VTA_SFCLRELPERMEN where mnu_codigo = 461;
delete from VTA_SFCLMENU where mnu_codigo = 461;
commit;

select count(*) quedan_menu from VTA_SFCLMENU where mnu_codigo = 461;
select count(*) quedan_rel from VTA_SFCLRELPERMEN where mnu_codigo = 461;

-- ---------------------------------------------------------------------
-- PARTE B - Quitar PKG_F8_EXPORTA_MASIVA_YZ_SFCL (pasos 02 y 03)
--      Con el package borrado, Exportar de Form176 muestra el error de
--      Oracle. Form174 (Buscar / Cargar) no lo usa.
-- ---------------------------------------------------------------------
-- drop package PKG_F8_EXPORTA_MASIVA_YZ_SFCL;
-- Si se ejecuto 04 (como DBA):
--   drop synonym UINTRANETTS.PKG_F8_EXPORTA_MASIVA_YZ_SFCL;    -- EDITAR
-- select object_name, object_type, status from user_objects
--  where object_name = 'PKG_F8_EXPORTA_MASIVA_YZ_SFCL';
