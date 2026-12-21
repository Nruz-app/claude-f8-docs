-- =====================================================================
-- FCDVT-288 - Verificacion de objetos en la base (SOLO LECTURA)
-- xintec-nruz 21-12-2026
--
-- Inventario por pais (CHI, SFCL, FACO): carga masiva de cierres Y/Z
-- (FCDVT-1 / FCDVT-10 / FCDVT-14) y exportacion a CSV (FCDVT-285 /
-- FCDVT-287 / FCDVT-259). Oracle 10.2.
-- Ejecutar conectado como el duenio de las VTA_* y con el current_schema
-- del duenio. No crea, modifica ni borra nada.
--
-- Cada consulta marcada "ESPERADO: 0 filas" debe devolver 0 filas.
-- Los grants/sinonimos NO APLICA en este despliegue (exe y dueno de las
-- VTA_* son el mismo usuario).
-- =====================================================================
set linesize 250 pagesize 1000 feedback on

prompt === 1. Objetos creados por pais: faltantes o no VALID (ESPERADO: 0 filas) ===
prompt     Por pais: 2 secuencias, 3 tablas, 1 indice y 3 packages (spec y body).
prompt     Se listan 12 filas esperadas por pais (el package figura como PACKAGE y PACKAGE BODY).
with esperado as (
  select 'CHI' pais, 'SEQ_VTA_CARGA_Z' obj, 'SEQUENCE' tipo from dual
  union all select 'CHI', 'SEQ_VTA_CARGA_Z_LOG', 'SEQUENCE' from dual
  union all select 'CHI', 'VTA_CARGA_Z_DET', 'TABLE' from dual
  union all select 'CHI', 'VTA_CARGA_Z_RES', 'TABLE' from dual
  union all select 'CHI', 'VTA_CARGA_Z_LOG', 'TABLE' from dual
  union all select 'CHI', 'IND_VTA_CARGA_Z_LOG_01', 'INDEX' from dual
  union all select 'CHI', 'PKG_F8_CARGA_MASIVA_Z', 'PACKAGE' from dual
  union all select 'CHI', 'PKG_F8_CARGA_MASIVA_Z', 'PACKAGE BODY' from dual
  union all select 'CHI', 'PKG_F8_GRABA_MASIVA_Z', 'PACKAGE' from dual
  union all select 'CHI', 'PKG_F8_GRABA_MASIVA_Z', 'PACKAGE BODY' from dual
  union all select 'CHI', 'PKG_F8_EXPORTA_MASIVA_Z', 'PACKAGE' from dual
  union all select 'CHI', 'PKG_F8_EXPORTA_MASIVA_Z', 'PACKAGE BODY' from dual
  union all select 'SFCL', 'SEQ_VTA_SFCLCARGA_YZ', 'SEQUENCE' from dual
  union all select 'SFCL', 'SEQ_VTA_SFCLCARGA_YZ_LOG', 'SEQUENCE' from dual
  union all select 'SFCL', 'VTA_SFCLCARGA_YZ_DET', 'TABLE' from dual
  union all select 'SFCL', 'VTA_SFCLCARGA_YZ_RES', 'TABLE' from dual
  union all select 'SFCL', 'VTA_SFCLCARGA_YZ_LOG', 'TABLE' from dual
  union all select 'SFCL', 'IND_VTA_SFCLCARGA_YZ_LOG_01', 'INDEX' from dual
  union all select 'SFCL', 'PKG_F8_CARGA_MASIVA_YZ_SFCL', 'PACKAGE' from dual
  union all select 'SFCL', 'PKG_F8_CARGA_MASIVA_YZ_SFCL', 'PACKAGE BODY' from dual
  union all select 'SFCL', 'PKG_F8_GRABA_MASIVA_YZ_SFCL', 'PACKAGE' from dual
  union all select 'SFCL', 'PKG_F8_GRABA_MASIVA_YZ_SFCL', 'PACKAGE BODY' from dual
  union all select 'SFCL', 'PKG_F8_EXPORTA_MASIVA_YZ_SFCL', 'PACKAGE' from dual
  union all select 'SFCL', 'PKG_F8_EXPORTA_MASIVA_YZ_SFCL', 'PACKAGE BODY' from dual
  union all select 'FACO', 'SEQ_VTA_FACOCARGA_YZ', 'SEQUENCE' from dual
  union all select 'FACO', 'SEQ_VTA_FACOCARGA_YZ_LOG', 'SEQUENCE' from dual
  union all select 'FACO', 'VTA_FACOCARGA_YZ_DET', 'TABLE' from dual
  union all select 'FACO', 'VTA_FACOCARGA_YZ_RES', 'TABLE' from dual
  union all select 'FACO', 'VTA_FACOCARGA_YZ_LOG', 'TABLE' from dual
  union all select 'FACO', 'IND_VTA_FACOCARGA_YZ_LOG_01', 'INDEX' from dual
  union all select 'FACO', 'PKG_F8_CARGA_MASIVA_YZ_FACO', 'PACKAGE' from dual
  union all select 'FACO', 'PKG_F8_CARGA_MASIVA_YZ_FACO', 'PACKAGE BODY' from dual
  union all select 'FACO', 'PKG_F8_GRABA_MASIVA_YZ_FACO', 'PACKAGE' from dual
  union all select 'FACO', 'PKG_F8_GRABA_MASIVA_YZ_FACO', 'PACKAGE BODY' from dual
  union all select 'FACO', 'PKG_F8_EXPORTA_MASIVA_YZ_FACO', 'PACKAGE' from dual
  union all select 'FACO', 'PKG_F8_EXPORTA_MASIVA_YZ_FACO', 'PACKAGE BODY' from dual
)
select e.pais, e.obj, e.tipo, nvl(o.status, 'FALTA') estado
  from esperado e
  left join user_objects o
    on o.object_name = e.obj
   and o.object_type = e.tipo
 where o.object_name is null
    or o.status <> 'VALID'
 order by e.pais, e.tipo, e.obj;

prompt === 2. PKs de las tablas DET / RES / LOG (ESPERADO: 0 filas) ===
prompt     Se esperan 9 PKs (3 por pais), ENABLED y VALIDATED.
with esperado as (
  select 'CHI' pais, 'PK_VTA_CARGA_Z_DET' pk, 'VTA_CARGA_Z_DET' tabla from dual
  union all select 'CHI', 'PK_VTA_CARGA_Z_RES', 'VTA_CARGA_Z_RES' from dual
  union all select 'CHI', 'PK_VTA_CARGA_Z_LOG', 'VTA_CARGA_Z_LOG' from dual
  union all select 'SFCL', 'PK_VTA_SFCLCARGA_YZ_DET', 'VTA_SFCLCARGA_YZ_DET' from dual
  union all select 'SFCL', 'PK_VTA_SFCLCARGA_YZ_RES', 'VTA_SFCLCARGA_YZ_RES' from dual
  union all select 'SFCL', 'PK_VTA_SFCLCARGA_YZ_LOG', 'VTA_SFCLCARGA_YZ_LOG' from dual
  union all select 'FACO', 'PK_VTA_FACOCARGA_YZ_DET', 'VTA_FACOCARGA_YZ_DET' from dual
  union all select 'FACO', 'PK_VTA_FACOCARGA_YZ_RES', 'VTA_FACOCARGA_YZ_RES' from dual
  union all select 'FACO', 'PK_VTA_FACOCARGA_YZ_LOG', 'VTA_FACOCARGA_YZ_LOG' from dual
)
select e.pais, e.tabla, e.pk,
       nvl(c.status, 'FALTA') status,
       nvl(c.validated, '-') validated
  from esperado e
  left join user_constraints c
    on c.constraint_name = e.pk
   and c.table_name = e.tabla
   and c.constraint_type = 'P'
 where c.constraint_name is null
    or c.status <> 'ENABLED'
    or c.validated <> 'VALIDATED'
 order by e.pais, e.tabla;

prompt === 3. Columnas de cada VTA_*_CARGA_*_DET (ESPERADO: CHI 99/84, SFCL 80/63, FACO 62/45) ===
prompt     Formato: total columnas / columnas de concepto (todas menos DET_*).
select decode(table_name,
              'VTA_CARGA_Z_DET', 'CHI',
              'VTA_SFCLCARGA_YZ_DET', 'SFCL',
              'VTA_FACOCARGA_YZ_DET', 'FACO') pais,
       table_name,
       count(*) columnas,
       sum(case when column_name not like 'DET\_%' escape '\' then 1 else 0 end) conceptos
  from user_tab_columns
 where table_name in ('VTA_CARGA_Z_DET', 'VTA_SFCLCARGA_YZ_DET', 'VTA_FACOCARGA_YZ_DET')
 group by table_name
 order by 1;

prompt === 3.1 Descuadre de columnas de la DET (ESPERADO: 0 filas) ===
with esperado as (
  select 'VTA_CARGA_Z_DET' tabla, 'CHI' pais, 99 total, 84 conceptos from dual
  union all select 'VTA_SFCLCARGA_YZ_DET', 'SFCL', 80, 63 from dual
  union all select 'VTA_FACOCARGA_YZ_DET', 'FACO', 62, 45 from dual
), actual as (
  select table_name,
         count(*) total,
         sum(case when column_name not like 'DET\_%' escape '\' then 1 else 0 end) conceptos
    from user_tab_columns
   where table_name in ('VTA_CARGA_Z_DET', 'VTA_SFCLCARGA_YZ_DET', 'VTA_FACOCARGA_YZ_DET')
   group by table_name
)
select e.pais, e.tabla,
       e.total esperado_total, nvl(a.total, 0) actual_total,
       e.conceptos esperado_conceptos, nvl(a.conceptos, 0) actual_conceptos
  from esperado e
  left join actual a
    on a.table_name = e.tabla
 where nvl(a.total, 0) <> e.total
    or nvl(a.conceptos, 0) <> e.conceptos
 order by e.pais;

prompt === 4.1 CHI: menu 462 y 463 en VTA_MENU (ESPERADO: 2 filas, MenuPrincipal, habilitar -1) ===
select mnu_codigo, mnu_descripcion, mnu_tipomenu, mnu_habilitar
  from VTA_MENU
 where mnu_codigo in (462, 463)
 order by mnu_codigo;

prompt === 4.2 CHI: perfiles en VTA_RELPERMEN (ESPERADO: 462 = 10 filas y 463 = 10 filas, rel_estado -1) ===
select mnu_codigo, count(*) filas,
       sum(case when rel_estado = -1 then 1 else 0 end) visibles
  from VTA_RELPERMEN
 where mnu_codigo in (462, 463)
 group by mnu_codigo
 order by mnu_codigo;

prompt === 4.3 CHI: descuadre de menu (ESPERADO: 0 filas) ===
with esperado as (
  select 462 codigo, 1 filas_menu, 10 filas_rel from dual
  union all select 463, 1, 10 from dual
), menu as (
  select mnu_codigo codigo, count(*) filas
    from VTA_MENU
   where mnu_codigo in (462, 463)
   group by mnu_codigo
), rel as (
  select mnu_codigo codigo, count(*) filas
    from VTA_RELPERMEN
   where mnu_codigo in (462, 463)
   group by mnu_codigo
)
select e.codigo,
       e.filas_menu, nvl(m.filas, 0) menu_actual,
       e.filas_rel, nvl(r.filas, 0) rel_actual
  from esperado e
  left join menu m on m.codigo = e.codigo
  left join rel r on r.codigo = e.codigo
 where nvl(m.filas, 0) <> e.filas_menu
    or nvl(r.filas, 0) <> e.filas_rel
 order by e.codigo;

prompt === 5.1 SFCL: menu 460 y 461 en VTA_SFCLMENU (ESPERADO: 2 filas, MenuPrincipal, habilitar -1) ===
select mnu_codigo, mnu_descripcion, mnu_tipomenu, mnu_habilitar
  from VTA_SFCLMENU
 where mnu_codigo in (460, 461)
 order by mnu_codigo;

prompt === 5.2 SFCL: perfiles en VTA_SFCLRELPERMEN (ESPERADO: 460 = 3 filas y 461 = 3 filas, rel_estado -1) ===
select mnu_codigo, count(*) filas,
       sum(case when rel_estado = -1 then 1 else 0 end) visibles
  from VTA_SFCLRELPERMEN
 where mnu_codigo in (460, 461)
 group by mnu_codigo
 order by mnu_codigo;

prompt === 5.3 SFCL: descuadre de menu (ESPERADO: 0 filas) ===
with esperado as (
  select 460 codigo, 1 filas_menu, 3 filas_rel from dual
  union all select 461, 1, 3 from dual
), menu as (
  select mnu_codigo codigo, count(*) filas
    from VTA_SFCLMENU
   where mnu_codigo in (460, 461)
   group by mnu_codigo
), rel as (
  select mnu_codigo codigo, count(*) filas
    from VTA_SFCLRELPERMEN
   where mnu_codigo in (460, 461)
   group by mnu_codigo
)
select e.codigo,
       e.filas_menu, nvl(m.filas, 0) menu_actual,
       e.filas_rel, nvl(r.filas, 0) rel_actual
  from esperado e
  left join menu m on m.codigo = e.codigo
  left join rel r on r.codigo = e.codigo
 where nvl(m.filas, 0) <> e.filas_menu
    or nvl(r.filas, 0) <> e.filas_rel
 order by e.codigo;

prompt === 6.1 FACO: menu 460 y 461 en VTA_FACOMENU (ESPERADO: 2 filas, MenuPrincipal, habilitar -1) ===
select mnu_codigo, mnu_descripcion, mnu_tipomenu, mnu_habilitar
  from VTA_FACOMENU
 where mnu_codigo in (460, 461)
 order by mnu_codigo;

prompt === 6.2 FACO: perfiles en VTA_FACORELPERMEN (ESPERADO: 460 = 2 filas y 461 = 2 filas, rel_estado -1) ===
select mnu_codigo, count(*) filas,
       sum(case when rel_estado = -1 then 1 else 0 end) visibles
  from VTA_FACORELPERMEN
 where mnu_codigo in (460, 461)
 group by mnu_codigo
 order by mnu_codigo;

prompt === 6.3 FACO: descuadre de menu (ESPERADO: 0 filas) ===
with esperado as (
  select 460 codigo, 1 filas_menu, 2 filas_rel from dual
  union all select 461, 1, 2 from dual
), menu as (
  select mnu_codigo codigo, count(*) filas
    from VTA_FACOMENU
   where mnu_codigo in (460, 461)
   group by mnu_codigo
), rel as (
  select mnu_codigo codigo, count(*) filas
    from VTA_FACORELPERMEN
   where mnu_codigo in (460, 461)
   group by mnu_codigo
)
select e.codigo,
       e.filas_menu, nvl(m.filas, 0) menu_actual,
       e.filas_rel, nvl(r.filas, 0) rel_actual
  from esperado e
  left join menu m on m.codigo = e.codigo
  left join rel r on r.codigo = e.codigo
 where nvl(m.filas, 0) <> e.filas_menu
    or nvl(r.filas, 0) <> e.filas_rel
 order by e.codigo;

prompt === 7. Prerrequisitos por pais: faltantes o no VALID (ESPERADO: 0 filas) ===
prompt     Tablas y secuencias existentes que usan los packages o la exportacion.
with esperado as (
  select 'CHI' pais, 'VTA_LIBVTA' obj, 'TABLE' tipo from dual
  union all select 'CHI', 'VTA_ZZZ', 'TABLE' from dual
  union all select 'CHI', 'VTA_TERMSTAT', 'TABLE' from dual
  union all select 'CHI', 'VTA_ESTATUS', 'TABLE' from dual
  union all select 'CHI', 'VTA_TERMINALES', 'TABLE' from dual
  union all select 'CHI', 'VTA_TEC_SEC', 'SEQUENCE' from dual
  union all select 'CHI', 'VTA_LOCALES', 'TABLE' from dual
  union all select 'CHI', 'VTA_PAINT_Z', 'TABLE' from dual
  union all select 'CHI', 'VTA_MENU', 'TABLE' from dual
  union all select 'CHI', 'VTA_RELPERMEN', 'TABLE' from dual
  union all select 'SFCL', 'VTA_SFCLLIBVTA', 'TABLE' from dual
  union all select 'SFCL', 'VTA_SFCLZZZ', 'TABLE' from dual
  union all select 'SFCL', 'VTA_SFCLTERMSTAT', 'TABLE' from dual
  union all select 'SFCL', 'VTA_SFCLTERMSTATY', 'TABLE' from dual
  union all select 'SFCL', 'VTA_SFCLTERMINALES', 'TABLE' from dual
  union all select 'SFCL', 'VTA_SFCLTARJ', 'TABLE' from dual
  union all select 'SFCL', 'SEQ_VTA_SFCLTEC', 'SEQUENCE' from dual
  union all select 'SFCL', 'VTA_SFCLLOCALES', 'TABLE' from dual
  union all select 'SFCL', 'VTA_SFCLMENU', 'TABLE' from dual
  union all select 'SFCL', 'VTA_SFCLRELPERMEN', 'TABLE' from dual
  union all select 'FACO', 'VTA_FACOLIBVTA', 'TABLE' from dual
  union all select 'FACO', 'VTA_FACOZZZ', 'TABLE' from dual
  union all select 'FACO', 'VTA_FACOTERMSTAT', 'TABLE' from dual
  union all select 'FACO', 'VTA_FACOTERMSTATY', 'TABLE' from dual
  union all select 'FACO', 'VTA_FACOTERMINALES', 'TABLE' from dual
  union all select 'FACO', 'SEQ_VTA_FACOTEC', 'SEQUENCE' from dual
  union all select 'FACO', 'VTA_FACOLOCALES', 'TABLE' from dual
  union all select 'FACO', 'VTA_FACOMENU', 'TABLE' from dual
  union all select 'FACO', 'VTA_FACORELPERMEN', 'TABLE' from dual
)
select e.pais, e.obj, e.tipo, nvl(o.status, 'FALTA') estado
  from esperado e
  left join user_objects o
    on o.object_name = e.obj
   and o.object_type = e.tipo
 where o.object_name is null
    or o.status <> 'VALID'
 order by e.pais, e.tipo, e.obj;

prompt === 8. Triggers existentes por pais (ESPERADO: 3 filas ENABLED) ===
prompt     TRG_VTA_ZZZ_I (calcula REC_MEFECTIVO), TRG_VTA_SFCLZZZ_I (VTA_SFCLTARJ y mov 'AL'),
prompt     TRG_VTA_FACOZZZ_I (REC_MCMRREVCMP y REC_TARJEXTERNA).
select trigger_name, table_name, status, triggering_event
  from user_triggers
 where trigger_name in ('TRG_VTA_ZZZ_I', 'TRG_VTA_SFCLZZZ_I', 'TRG_VTA_FACOZZZ_I')
 order by trigger_name;

prompt === 8.1 Triggers faltantes o deshabilitados (ESPERADO: 0 filas) ===
with esperado as (
  select 'TRG_VTA_ZZZ_I' trg, 'VTA_ZZZ' tabla from dual
  union all select 'TRG_VTA_SFCLZZZ_I', 'VTA_SFCLZZZ' from dual
  union all select 'TRG_VTA_FACOZZZ_I', 'VTA_FACOZZZ' from dual
)
select e.trg, e.tabla, nvl(t.status, 'FALTA') estado
  from esperado e
  left join user_triggers t
    on t.trigger_name = e.trg
   and t.table_name = e.tabla
 where t.trigger_name is null
    or t.status <> 'ENABLED'
 order by e.trg;

prompt === 9. Errores de compilacion de los 9 packages (ESPERADO: 0 filas) ===
select name, type, line, position, text
  from user_errors
 where name in ('PKG_F8_CARGA_MASIVA_Z', 'PKG_F8_GRABA_MASIVA_Z', 'PKG_F8_EXPORTA_MASIVA_Z',
                'PKG_F8_CARGA_MASIVA_YZ_SFCL', 'PKG_F8_GRABA_MASIVA_YZ_SFCL',
                'PKG_F8_EXPORTA_MASIVA_YZ_SFCL',
                'PKG_F8_CARGA_MASIVA_YZ_FACO', 'PKG_F8_GRABA_MASIVA_YZ_FACO',
                'PKG_F8_EXPORTA_MASIVA_YZ_FACO')
 order by name, type, line;

prompt === 10. Grants y sinonimos: NO APLICA en este despliegue ===
prompt     El exe y el dueno de las VTA_* son el mismo usuario: no se ejecutan los
prompt     05_grants_sinonimos.sql ni los 04_grants_sinonimos.sql de exportacion.
