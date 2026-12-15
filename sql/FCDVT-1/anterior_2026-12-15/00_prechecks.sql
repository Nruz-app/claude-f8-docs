-- =====================================================================
-- FCDVT-1 Carga masiva de cierres Z (Falabella Chile) via Excel
-- 00 - Verificaciones previas (SOLO LECTURA). Ejecutar en test como dueno
--      de VTA_* (alter session set current_schema = INTRANETTS).
--      Confirma conceptos, columnas, secuencia, menu 462 libre, perfiles
--      y terminales de prueba antes de instalar.
-- =====================================================================
set linesize 250 pagesize 1000 feedback on

prompt === 1. Conceptos editables de CHI (columnas del CSV, pop_up = 0) ===
select z.vta_order_z, z.vtaglosa_z, z.vta_cmp_asoc, nvl(z.vta_pop_up,0) pop_up,
       z.vta_validadorzzz, z.vta_signo
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
   and nvl(z.vta_pop_up,0) = 0
 order by z.vta_order_z;

prompt === 2. Resumen: editables, titulos y totales de CHI ===
select nvl(z.vta_pop_up,0) pop_up, count(*) cant
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
 group by nvl(z.vta_pop_up,0)
 order by 1;

prompt === 3. Conceptos cuyo destino no existe como columna (esperado: 0 filas) ===
select z.vta_cmp_asoc
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
   and nvl(z.vta_pop_up,0) in (0,3)
   and z.vta_cmp_asoc is not null
   and not exists (select 1 from all_tab_columns c
                    where c.column_name = upper(trim(z.vta_cmp_asoc))
                      and c.table_name in ('VTA_LIBVTA','VTA_ZZZ'));

prompt === 4. Secuencia de techkey (VTA_TEC_SEC) ===
select sequence_owner, sequence_name, last_number from all_sequences
 where sequence_name = 'VTA_TEC_SEC';

prompt === 5. Codigo 462 libre (esperado: 0 filas en ambas) ===
select m.mnu_codigo, m.mnu_descripcion from vta_menu m where m.mnu_codigo = 462;
select r.per_codigo, r.rel_estado from vta_relpermen r where r.mnu_codigo = 462;

prompt === 6. Perfiles CHI con permiso 15 (Ingreso de Z); 01 les copia la visibilidad al 462 ===
select r.per_codigo, r.rel_estado from vta_relpermen r where r.mnu_codigo = 15 order by 1;

prompt === 7. Objetos de la carga masiva Z (base nueva: 0 filas; 02 los crea) ===
select object_name, object_type from user_objects
 where object_name in ('VTA_CARGA_Z_DET','VTA_CARGA_Z_RES','VTA_CARGA_Z_LOG',
                       'SEQ_VTA_CARGA_Z','SEQ_VTA_CARGA_Z_LOG',
                       'PKG_F8_CARGA_MASIVA_Z','PKG_F8_GRABA_MASIVA_Z');

prompt === 8. Volumen de Z de CHI del ultimo mes ===
select vta_tiporeg, count(*) cant
  from vta_libvta
 where vta_fecha_venta >= trunc(sysdate) - 30
   and vta_tiporeg = 'F8'
 group by vta_tiporeg;

prompt === 9. Terminales vigentes de un local de prueba (EDITAR el local y la fecha) ===
select ter_local, ter_terminal, ter_fechalta, ter_fechabaja
  from vta_terminales
 where ter_local = 9001
   and (ter_fechabaja >= to_date('30-09-2026','dd-mm-yyyy') or ter_fechabaja is null)
 order by ter_terminal;

prompt === 10. Configuracion de cuadratura de CHI (los 7 grupos vta_validadorzzz) ===
select z.vta_validadorzzz, z.vta_signo, z.vta_order_z, z.vtaglosa_z, z.vta_cmp_asoc
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
   and z.vta_validadorzzz is not null
 order by z.vta_validadorzzz, z.vta_order_z;
