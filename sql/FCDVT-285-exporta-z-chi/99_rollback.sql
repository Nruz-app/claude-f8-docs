-- =====================================================================
-- FCDVT-285 - Rollback, por partes (ejecutar solo la parte que corresponda)
-- xintec-nruz 30-11-2026
--
-- Las dos partes son independientes. Ninguna borra datos de cierres:
-- el package es de solo lectura.
-- En el exe, la vuelta atras es volver a los respaldos .bak_FCDVT-285 de
-- Form176.frm y MDIForm1.frm y sincronizar docs/Cambios.
-- =====================================================================
set feedback on serveroutput on

-- ---------------------------------------------------------------------
-- PARTE A - Rollback de 01_menu_exporta_z.sql
--      Quita el permiso 463 (submenu "Exportar Cierres Z" de Chile).
--      El exe sigue funcionando: sin filas 463 la rama de MDIForm1 nunca
--      se ejecuta y el submenu queda oculto.
-- ---------------------------------------------------------------------
delete from VTA_RELPERMEN where mnu_codigo = 463;
delete from VTA_MENU where mnu_codigo = 463;
commit;

select count(*) quedan_menu from VTA_MENU where mnu_codigo = 463;
select count(*) quedan_rel from VTA_RELPERMEN where mnu_codigo = 463;

-- ---------------------------------------------------------------------
-- PARTE B - Quitar PKG_F8_EXPORTA_MASIVA_Z (pasos 02 y 03)
--      Con el package borrado, Exportar de Form176 muestra el error de
--      Oracle. Form174 (Buscar / Cargar) no lo usa.
-- ---------------------------------------------------------------------
-- drop package PKG_F8_EXPORTA_MASIVA_Z;
-- Si se ejecuto 04 (como DBA):
--   drop synonym UINTRANETTS.PKG_F8_EXPORTA_MASIVA_Z;    -- EDITAR
-- select object_name, object_type, status from user_objects
--  where object_name = 'PKG_F8_EXPORTA_MASIVA_Z';
