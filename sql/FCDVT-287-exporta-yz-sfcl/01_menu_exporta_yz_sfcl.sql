-- =====================================================================
-- FCDVT-287 - Paso 01: permiso de menu 461 "Exportar Cierres Y y Z" (SFCL)
-- xintec-nruz 30-11-2026
--
-- MDIForm1.SubBuscarOpcionMenu: rama ElseIf ((FACO Or SFCL) And numero = 461)
-- muestra el submenu EXPYZ del boton Y (Button15, ButtonMenus(3))
-- -> Form176 (Exportar Cierres Y y Z, plantilla de carga).
-- Mismo codigo que FACO (docs/sql/FCDVT-259-exporta-yz-faco/01_menu_exporta_yz.sql): las
-- tablas de menu son por pais (VTA_<pais>MENU), asi que el 461 no colisiona.
-- Solo INSERT explicitos (mismos para test y produccion):
--   1 fila en VTA_SFCLMENU + 1 fila en VTA_SFCLRELPERMEN por cada perfil
--   que debe VER la opcion. Un perfil sin fila no la ve.
-- No es reejecutable: una segunda vez da ORA-00001 (PK), esperado.
-- EJECUTAR SOLO JUNTO CON EL EXE NUEVO (MDIForm1 con la rama 461 para SFCL
-- y Form176 con el package de Tottus).
-- Con el exe anterior la fila 461 cae en el Else de SubBuscarOpcionMenu
-- (Buttons(461) no existe): da error y corta la carga de los permisos
-- siguientes del perfil. Por eso no esta en INSTALAR.sql.
-- Revertir con 99_rollback.sql, parte A.
-- =====================================================================

-- 1) Opcion de menu (SubBuscarOpcionMenu filtra mnu_tipomenu = 'MenuPrincipal')
insert into VTA_SFCLMENU (mnu_codigo, mnu_descripcion, mnu_tipomenu, mnu_habilitar)
values (461, 'Exportar Cierres Y y Z', 'MenuPrincipal', -1);

-- 2) Perfiles que ven el item (rel_estado -1 = visible): los mismos del 460
--    (Ingreso de cierre de terminal Y masivo, Form174) en Tottus.
--    Agregar o quitar lineas segun negocio.
insert into VTA_SFCLRELPERMEN (per_codigo, mnu_codigo, rel_estado) values (9, 461, -1);
insert into VTA_SFCLRELPERMEN (per_codigo, mnu_codigo, rel_estado) values (10, 461, -1);
insert into VTA_SFCLRELPERMEN (per_codigo, mnu_codigo, rel_estado) values (12, 461, -1);
-- En test los perfiles 0, 1, 3, 6, 7, 8, 11 y 13 tambien tienen el permiso 15,
-- pero oculto:
-- insert into VTA_SFCLRELPERMEN (per_codigo, mnu_codigo, rel_estado) values (0, 461, -1);
-- insert into VTA_SFCLRELPERMEN (per_codigo, mnu_codigo, rel_estado) values (1, 461, -1);
-- insert into VTA_SFCLRELPERMEN (per_codigo, mnu_codigo, rel_estado) values (3, 461, -1);
-- insert into VTA_SFCLRELPERMEN (per_codigo, mnu_codigo, rel_estado) values (6, 461, -1);
-- insert into VTA_SFCLRELPERMEN (per_codigo, mnu_codigo, rel_estado) values (7, 461, -1);
-- insert into VTA_SFCLRELPERMEN (per_codigo, mnu_codigo, rel_estado) values (8, 461, -1);
-- insert into VTA_SFCLRELPERMEN (per_codigo, mnu_codigo, rel_estado) values (11, 461, -1);
-- insert into VTA_SFCLRELPERMEN (per_codigo, mnu_codigo, rel_estado) values (13, 461, -1);

commit;

-- Verificacion: misma union que SubBuscarOpcionMenu (MDIForm1)
select p.per_codigo, p.mnu_codigo, m.mnu_descripcion, p.rel_estado
  from VTA_SFCLRELPERMEN p, VTA_SFCLMENU m
 where p.mnu_codigo = m.mnu_codigo
   and m.mnu_tipomenu = 'MenuPrincipal'
   and p.mnu_codigo in (15, 460, 461)
 order by p.per_codigo, p.mnu_codigo;
