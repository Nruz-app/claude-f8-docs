-- =====================================================================
-- FCDVT-1 - 11_SELECTS_VERIFICACION.sql  (SOLO LECTURA, no instala nada)
-- HU-02 Ingreso masivo de cierres Z - Falabella Chile
--
-- Consultas para confirmar los datos que el analisis no pudo leer de la
-- base (sin conexion). Ejecutar conectado como dueno de las tablas VTA_*
-- (en test: alter session set current_schema = INTRANETTS;).
--
-- Cada bloque (Q1..Q10) responde una pregunta. El resultado de Q1 es el
-- dato mas importante: define el encabezado del CSV y las columnas de
-- VTA_CARGA_Z_DET (ver 04_DISENO_FUNCIONAL_PANTALLA.md y 05_DISENO_TECNICO_BD.md).
--
-- Convenciones: sin prefijo de esquema; Chile usa tablas SIN prefijo
-- (VTA_LIBVTA, VTA_ZZZ, VTA_TERMSTAT, ...) y VTA_PAINT_Z filtrada por
-- vta_localiz = 'CHI'.
-- =====================================================================

-- Q1. Conceptos de VTA_PAINT_Z de Falabella Chile (la plantilla de carga).
--     pop_up: 0 editable (va al archivo), 1/2 titulo o separador, 3 total calculado.
select z.vta_order_z, z.vtaglosa_z, z.vta_cmp_asoc,
       nvl(z.vta_pop_up, 0) pop_up, z.vta_validadorzzz, z.vta_signo
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
 order by z.vta_order_z;

-- Q1b. Resumen de Q1: cuantos editables, calculados y titulos.
select nvl(z.vta_pop_up, 0) pop_up, count(*) cant
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
 group by nvl(z.vta_pop_up, 0)
 order by 1;

-- Q1c. Destino de cada concepto editable/calculado: LIBVTA (empieza con VTA_) o ZZZ.
select case when upper(trim(z.vta_cmp_asoc)) like 'VTA%' then 'LIBVTA' else 'ZZZ' end destino,
       count(*) cant
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
   and nvl(z.vta_pop_up, 0) in (0, 3)
 group by case when upper(trim(z.vta_cmp_asoc)) like 'VTA%' then 'LIBVTA' else 'ZZZ' end
 order by 1;

-- Q1d. Conceptos cuyo destino no existe como columna de LIBVTA/ZZZ (esperado: 0 filas).
select z.vta_cmp_asoc
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
   and nvl(z.vta_pop_up, 0) in (0, 3)
   and z.vta_cmp_asoc is not null
   and not exists (select 1 from all_tab_columns c
                    where c.column_name = upper(trim(z.vta_cmp_asoc))
                      and c.table_name in ('VTA_LIBVTA', 'VTA_ZZZ'));

-- Q2. Parametros de Chile: prefijo (debe ser vacio) y version del exe.
select vta_localiz, vta_prefijo, vta_ultversion
  from vta_parametros
 where upper(trim(vta_localiz)) = 'CHI';

-- Q2b. Todos los paises y su version (para el Gversion al subir el exe).
select vta_localiz, vta_prefijo, vta_ultversion
  from vta_parametros
 order by vta_localiz;

-- Q3. Perfil(es) del usuario de prueba 16472091 con Empresa = CHILE.
select u.vta_loginname, u.vta_perfil, u.vta_localiz, u.vta_uslocal
  from vta_users u
 where u.vta_loginname = '16472091'
   and upper(trim(u.vta_localiz)) = 'CHI'
 order by u.vta_perfil;

-- Q4. Columnas de las tablas de Chile que graba la carga (confirmar nombres y tipos).
select c.table_name, c.column_id, c.column_name, c.data_type,
       c.data_length, c.data_precision, c.data_scale, c.nullable
  from all_tab_columns c
 where c.table_name in ('VTA_LIBVTA', 'VTA_ZZZ', 'VTA_TERMSTAT', 'VTA_ESTATUS', 'VTA_TERMINALES')
 order by c.table_name, c.column_id;

-- Q5. Codigo de permiso 462 libre (esperado: 0 filas en cada consulta).
select m.mnu_codigo, m.mnu_descripcion, m.mnu_tipomenu
  from vta_menu m
 where m.mnu_codigo = 462;

select r.per_codigo, r.mnu_codigo, r.rel_estado
  from vta_relpermen r
 where r.mnu_codigo = 462;

-- Q6. Perfiles de Chile con permiso 15 (Ingreso de Z); copiar su estado al 462 en 01_menu.
select r.per_codigo, r.rel_estado
  from vta_relpermen r
 where r.mnu_codigo = 15
 order by 1;

-- Q7. Secuencia de techkey de Chile (VTA_TEC_SEC).
select sequence_owner, sequence_name, last_number, min_value, max_value, increment_by
  from all_sequences
 where sequence_name = 'VTA_TEC_SEC';

-- Q8. Volumen de cierres Z de Chile del ultimo mes (orden de magnitud de una carga).
select vta_tiporeg, count(*) cant
  from vta_libvta
 where vta_fecha_venta >= trunc(sysdate) - 30
   and vta_tiporeg = 'F8'
 group by vta_tiporeg;

-- Q9. Locales con mas terminales vigentes (para elegir uno de prueba).
select ter_local, count(*) terminales
  from vta_terminales
 where ter_fechabaja is null or ter_fechabaja >= trunc(sysdate)
 group by ter_local
 order by 2 desc;

-- Q9b. Terminales vigentes de un local concreto (EDITAR el local y la fecha):
-- select ter_local, ter_terminal, ter_fechalta, ter_fechabaja
--   from vta_terminales
--  where ter_local = <LOCAL>
--    and (ter_fechabaja is null or ter_fechabaja >= to_date('<DD-MM-YYYY>', 'dd-mm-yyyy'))
--  order by ter_terminal;

-- Q10. Configuracion de cuadratura de Chile (los 7 grupos vta_validadorzzz con su signo).
select z.vta_validadorzzz, z.vta_signo, z.vta_order_z, z.vtaglosa_z, z.vta_cmp_asoc,
       nvl(z.vta_pop_up, 0) pop_up
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
   and z.vta_validadorzzz is not null
 order by z.vta_validadorzzz, z.vta_order_z;
