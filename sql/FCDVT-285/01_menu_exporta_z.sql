-- =====================================================================
-- FCDVT-285 - Paso 01: permiso de menu 463 "Exportar Cierres Z" (CHILE)
-- xintec-nruz 30-11-2026
--
-- MDIForm1.SubBuscarOpcionMenu: rama ElseIf ((CHI Or '') And numero = 463)
-- muestra el submenu EXPZ del boton Z (Button16, ButtonMenus(3))
-- -> Form176 (Exportar Cierres Z, plantilla de carga).
-- Tablas de menu de Chile SIN prefijo: VTA_MENU / VTA_RELPERMEN.
-- Solo INSERT explicitos (mismos para test y produccion):
--   1 fila en VTA_MENU + 1 fila en VTA_RELPERMEN por cada perfil
--   que debe VER la opcion (rel_estado -1 = visible).
-- No es reejecutable: una segunda vez da ORA-00001 (PK), esperado.
-- EJECUTAR SOLO JUNTO CON EL EXE NUEVO (MDIForm1 con la rama 463 y
-- Form176 con el package de Chile). Con el exe anterior la fila 463 cae
-- en el Else de SubBuscarOpcionMenu (Buttons(463) no existe): da error y
-- corta la carga de los permisos siguientes del perfil. Por eso no esta
-- en INSTALAR.sql.
-- Revertir con 99_rollback.sql, parte A.
-- =====================================================================

-- 1) Opcion de menu (SubBuscarOpcionMenu filtra mnu_tipomenu = 'MenuPrincipal')
insert into VTA_MENU (mnu_codigo, mnu_descripcion, mnu_tipomenu, mnu_habilitar)
values (463, 'Exportar Cierres Z', 'MenuPrincipal', -1);

-- 2) Perfiles que ven el item (rel_estado -1 = visible): los mismos del
--    permiso 462 (Ingreso de cierre de terminal Z masivo, Form174) en Chile.
--    Agregar o quitar lineas segun negocio.
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (0, 463, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (1, 463, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (3, 463, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (6, 463, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (7, 463, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (8, 463, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (9, 463, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (10, 463, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (11, 463, -1);
insert into VTA_RELPERMEN (per_codigo, mnu_codigo, rel_estado) values (12, 463, -1);

commit;

-- Verificacion: misma union que SubBuscarOpcionMenu (MDIForm1)
select p.per_codigo, p.mnu_codigo, m.mnu_descripcion, p.rel_estado
  from VTA_RELPERMEN p, VTA_MENU m
 where p.mnu_codigo = m.mnu_codigo
   and m.mnu_tipomenu = 'MenuPrincipal'
   and p.mnu_codigo in (15, 462, 463)
 order by p.per_codigo, p.mnu_codigo;
