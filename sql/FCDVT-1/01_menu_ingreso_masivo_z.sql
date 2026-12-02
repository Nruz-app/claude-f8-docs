-- =====================================================================
-- FCDVT-1 Carga masiva de cierres Z (Falabella Chile) via Excel
-- 01 - Permiso de menu 462 "Ingreso de cierre de terminal Z masivo" (CHILE)
--      MDIForm1.SubBuscarOpcionMenu: rama ElseIf (CHI And numero = 462)
--      muestra el submenu INGZMA del boton Z (Button16) -> Form174.
--      Solo INSERT explicitos (mismos para test y produccion):
--        1 fila en VTA_MENU + 1 fila en VTA_RELPERMEN por cada perfil
--        que debe VER la opcion (rel_estado -1 = visible; ver MDIForm1:1258).
--      No es reejecutable: una segunda vez da ORA-00001 (PK), esperado.
--      Requiere el exe nuevo (MDIForm1 con la rama 462). Revertir con 99_rollback.
-- =====================================================================

-- 1) Opcion de menu (SubBuscarOpcionMenu filtra mnu_tipomenu = 'MenuPrincipal')
insert into VTA_MENU (mnu_codigo, mnu_descripcion, mnu_tipomenu, mnu_habilitar)
values (462, 'Ingreso de cierre de terminal Z masivo', 'MenuPrincipal', -1);

-- 2) Perfiles que ven el item (rel_estado -1 = visible).
--    Los mismos perfiles que hoy ven el "Ingreso de Z" (permiso 15, ver 00_prechecks).
--    Agregar o quitar lineas segun negocio.
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (0, 462, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (1, 462, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (3, 462, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (6, 462, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (7, 462, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (8, 462, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (9, 462, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (10, 462, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (11, 462, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (12, 462, -1);

commit;

-- Verificacion: misma union que SubBuscarOpcionMenu (MDIForm1)
select p.per_codigo, p.mnu_codigo, m.mnu_descripcion, p.rel_estado
  from VTA_RELPERMEN p, VTA_MENU m
 where p.mnu_codigo = m.mnu_codigo
   and m.mnu_tipomenu = 'MenuPrincipal'
   and p.mnu_codigo in (15, 462)
 order by p.per_codigo, p.mnu_codigo;
