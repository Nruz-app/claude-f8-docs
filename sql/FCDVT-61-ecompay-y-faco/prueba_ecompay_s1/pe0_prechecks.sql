-- =====================================================================
-- FCDVT-61 (HU-16.1) - Sesion de prueba 1 "ECOMPAY en la Z y en las Y"
-- pe0: verificaciones previas. SOLO LECTURA. xintec-nruz 14-12-2026
--
-- Sesion 1: fecha de venta 11-12-2026 (ninguna otra sesion la usa),
-- local 5, terminales 1 a 3. Se carga carga_ecompay_11122026.csv con
-- Form174 (Buscar + Cargar, PKG_F8_CARGA_MASIVA_YZ_FACO y
-- PKG_F8_GRABA_MASIVA_YZ_FACO de FCDVT-14) y se mira la fila ECOMPAY en
-- Form3 (Z) y Form3Y (cada Y). Ver LEEME.md.
-- Ejecutar conectado al usuario de test. Si las tablas no se ven sin
-- esquema:  alter session set current_schema = INTRANETTS;
-- Sin SET ni PROMPT: corre igual en DBeaver y en SQL*Plus.
-- Cada consulta indica su resultado ESPERADO.
-- =====================================================================


-- 1. Objetos de la carga masiva (FCDVT-14). ESPERADO: los dos paquetes
--    en PACKAGE y PACKAGE BODY VALID del duenio, las tres tablas
--    VTA_FACOCARGA_YZ_* y sus dos secuencias. Con el usuario de
--    aplicacion el PACKAGE BODY puede no aparecer; un SYNONYM INVALID del
--    usuario de aplicacion es normal.
select owner, object_name, object_type, status
  from all_objects
 where object_name in ('PKG_F8_CARGA_MASIVA_YZ_FACO', 'PKG_F8_GRABA_MASIVA_YZ_FACO',
                       'VTA_FACOCARGA_YZ_DET', 'VTA_FACOCARGA_YZ_RES',
                       'VTA_FACOCARGA_YZ_LOG', 'SEQ_VTA_FACOCARGA_YZ',
                       'SEQ_VTA_FACOCARGA_YZ_LOG')
 order by owner, object_name, object_type;


-- 2. La tabla de detalle de la carga tiene REC_ECOMPAY (la graba
--    PKG_F8_GRABA_MASIVA_YZ_FACO.pr_ins_zzz en VTA_FACOZZZ).
--    ESPERADO: 1 fila (o una por esquema visible).
select owner, table_name, column_name, data_type
  from all_tab_columns
 where table_name = 'VTA_FACOCARGA_YZ_DET'
   and column_name = 'REC_ECOMPAY';


-- 3. Permiso 460 (Ingreso del YYY Masivo) por perfil. ESPERADO: la fila
--    460 del MenuPrincipal y la del perfil del usuario de prueba (10 y 11
--    en test) con rel_estado -1. Misma union que SubBuscarOpcionMenu.
select p.per_codigo, p.mnu_codigo, m.mnu_descripcion, p.rel_estado
  from VTA_FACORELPERMEN p, VTA_FACOMENU m
 where p.mnu_codigo = m.mnu_codigo
   and m.mnu_tipomenu = 'MenuPrincipal'
   and p.mnu_codigo in (15, 460)
 order by p.per_codigo, p.mnu_codigo;


-- 4. La pantalla alcanza a leer ECOMPAY (V1 de 02_veredicto_app_o_data.sql).
--    ESPERADO en TEST: n_filas 53, n_columnas 47, pantalla_lee_ecompay SI.
--    Si da NO, la sesion igual se puede correr: T1 va a mostrar 0 en
--    Form3 y Form3Y, y el problema es de APLICACION.
with pe as (select count(*) posicion
              from vta_paint_z a, vta_paint_z e
             where a.vta_localiz = 'FACO'
               and e.vta_localiz = 'FACO'
               and upper(trim(e.vta_cmp_asoc)) = 'REC_ECOMPAY'
               and a.vta_cmp_asoc is not null
               and a.vta_order_z <= e.vta_order_z),
     pa as (select count(*) n_filas,
                   count(z.vta_cmp_asoc) n_columnas,
                   nvl(sum(case when upper(trim(z.vta_cmp_asoc)) = 'REC_ECOMPAY'
                                then 1 else 0 end), 0) filas_rec,
                   nvl(max(case when upper(trim(z.vta_cmp_asoc)) = 'REC_ECOMPAY'
                                then nvl(z.vta_pop_up, 0) end), -1) pop_up,
                   max(case when upper(trim(z.vta_cmp_asoc)) = 'REC_ECOMPAY'
                            then z.vtaglosa_z end) glosa
              from vta_paint_z z
             where z.vta_localiz = 'FACO')
select pa.n_filas, pa.n_columnas, pe.posicion posicion_ecompay,
       pa.glosa glosa_ecompay, pa.pop_up pop_up_ecompay,
       case
         when pa.filas_rec = 0 then 'NO_HAY_FILA'
         when 6 + pe.posicion <= pa.n_filas then 'SI'
         else 'NO'
       end pantalla_lee_ecompay
  from pa, pe;


-- 5. Cargas previas del dia en el local 5. ESPERADO: sin filas (si hay,
--    la prueba ya se ejecuto: usar pe9_limpiar.sql).
select res_carga, to_char(res_fecha, 'dd-mm-yyyy') fecha, res_local, res_terminal,
       res_cant_y, res_total_y, res_cant_z, res_total_z, res_lin_error,
       res_estado, res_mensaje, res_usuario
  from VTA_FACOCARGA_YZ_RES
 where res_fecha = to_date('20261211','yyyymmdd')
   and res_local = 5
 order by res_carga, res_terminal;


-- 6. Y y Z ya existentes del dia en las 3 cajas. ESPERADO: sin filas.
--    Cargar REEMPLAZA: lo que haya se pierde.
select 'TERMSTATY' origen, y.ter_local local, y.ter_terminal terminal,
       y.ter_cierrey nro, to_char(y.ter_estado) estado, y.ter_notas detalle
  from vta_FACOtermstaty y
 where y.ter_fecha = to_date('20261211','yyyymmdd')
   and y.ter_local = 5 and y.ter_terminal in (1, 2, 3)
 union all
select 'LIBVTA_' || l.vta_tiporeg, l.vta_local, l.vta_terminal, l.vta_secuencia,
       l.vta_estado, 'techkey ' || l.vta_techkey
  from vta_FACOlibvta l
 where l.vta_tiporeg in ('F8', 'Y')
   and l.vta_fecha_venta = to_date('20261211','yyyymmdd')
   and l.vta_local = 5 and l.vta_terminal in (1, 2, 3)
 order by 1, 2, 3, 4;


-- 7. Estado de la Z (termstat) de las 3 cajas. ESPERADO: sin filas con
--    ter_estado 1 o 2 (Cargar rechaza el grupo). Una precreada en -1 esta
--    bien: se conserva y pe9 no la borra.
select ter_local, ter_terminal, ter_estado, ter_notas
  from vta_FACOtermstat
 where ter_fecha = to_date('20261211','yyyymmdd')
   and ter_local = 5 and ter_terminal in (1, 2, 3);


-- 8. Terminales vigentes y su tipo. ESPERADO: 3 filas (1 a 3 del local
--    5), local en estado V y ter_tipo 0. Si alguna no sale, reemplazarla
--    con la consulta 9 en arma_sesion.py (CAJAS), regenerar el CSV y
--    cambiar el IN de pe2 y pe9.
select t.ter_local, l.vta_alias, l.vta_estado_local, t.ter_terminal,
       nvl(t.ter_tipo, 0) ter_tipo, t.ter_fechabaja
  from vta_FACOterminales t, vta_FACOlocales l
 where l.vta_cod_local = t.ter_local
   and t.ter_local = 5 and t.ter_terminal in (1, 2, 3)
   and (t.ter_fechabaja >= to_date('20261211','yyyymmdd') or t.ter_fechabaja is null)
 order by t.ter_terminal;


-- 9. Terminales libres del local 5 el 11-12-2026 (por si hay que
--    reemplazar alguna): vigentes, tipo 0, sin Y, sin Z cerrada y sin
--    libvta ese dia. ESPERADO: 1, 2 y 3 entre las primeras.
select t.ter_terminal
  from vta_FACOterminales t
 where t.ter_local = 5
   and nvl(t.ter_tipo, 0) = 0
   and (t.ter_fechabaja >= to_date('20261211','yyyymmdd') or t.ter_fechabaja is null)
   and not exists (select 1 from vta_FACOtermstaty y
                    where y.ter_fecha = to_date('20261211','yyyymmdd')
                      and y.ter_local = t.ter_local and y.ter_terminal = t.ter_terminal)
   and not exists (select 1 from vta_FACOtermstat z
                    where z.ter_fecha = to_date('20261211','yyyymmdd')
                      and z.ter_local = t.ter_local and z.ter_terminal = t.ter_terminal
                      and z.ter_estado in (1, 2))
   and not exists (select 1 from vta_FACOlibvta l
                    where l.vta_fecha_venta = to_date('20261211','yyyymmdd')
                      and l.vta_local = t.ter_local and l.vta_terminal = t.ter_terminal)
 order by t.ter_terminal;
