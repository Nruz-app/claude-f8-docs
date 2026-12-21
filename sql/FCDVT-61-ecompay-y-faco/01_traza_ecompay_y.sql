-- =====================================================================
-- FCDVT-61 / FCDVT-62 (HU-16.1) - Trazar ECOMPAY de la Z a las Y (FACO)
-- xintec-nruz 14-12-2026 - v1 - paso 2 de la spec
--   docs/specs/FCDVT-61/01-FCDVT-62-investigacion-ecompay.md
--
-- SOLO LECTURA: solo SELECT / WITH. No crea ni modifica nada.
-- Base: TEST (INTRANETTS). Si R2 no trae filas en test, se corre el mismo
-- script en PRODUCCION con un usuario de lectura.
-- Sin prefijo de esquema: conectarse como el dueno de las tablas VTA_*
-- o con un usuario que tenga los sinonimos (UINTRANETTS en test).
-- Compatible con Oracle 10.2 (sin LISTAGG, PIVOT ni FETCH FIRST).
-- Sin SET ni PROMPT: corre igual en DBeaver (Alt+X) y en SQL*Plus.
--
-- Parametros: bloques "-- EDITAR" (no hay variables &).
--   PERIODO (R2, R3a, R3b, R7): fdesde y fhasta, por fecha de venta.
--   CASO    (R4, R5, R6): fecha de venta, local y terminal. Se elige de R2.
--   Los valores tienen que ser los mismos en todos los bloques del grupo.
--
-- Referencias al exe (FTEPROD):
--   Form3Y.frm  LeeZ :1879, ARMA_QUERY_Z :3921, ifin FACO :1935 (pantalla Y)
--   Form3.frm   LeeZ :2345, ARMA_QUERY_Z :4929, ifin FACO :2397 (pantalla Z)
--   Modulo2.bas (VB_Name Module1) llena_struct_z :1028: lee VTA_PAINT_Z
--               con vta_localiz = 'FACO' (no VTA_FACOPAINT_Z).
--   Modulo1.bas (el archivo lleva tilde en la o) CuadraturaZZYY_FACO :5137:
--               venta contra pago de un registro; el pago incluye REC_ECOMPAY.
--   Form19Y.frm GrabarTerceraZZZ: la Y manual queda con vta_tipof8 = 'N' y
--               los montos de IVA y boletas en 0. La carga masiva FCDVT-14
--               (PKG_F8_GRABA_MASIVA_YZ_FACO) graba igual.
--
-- Resultado de cada bloque: exportar a
--   docs/sql/FCDVT-61-ecompay-y-faco/resultados/<test|prod>_<aaaa-mm-dd>/R<n>.csv
-- Como leerlos: 00_LEEME.md (misma carpeta).
-- =====================================================================


-- ---------------------------------------------------------------------
-- R1a. VTA_PAINT_Z de FACO completa (estructura de la pantalla Z y Y).
--      Ver en que orden esta ECOMPAY, a que columna apunta y su pop_up
--      (Form19Y solo graba las filas con pop_up 0 o 3).
-- ---------------------------------------------------------------------
select z.vta_order_z,
       z.vtaglosa_z,
       z.vta_cmp_asoc,
       nvl(z.vta_pop_up, 0) pop_up,
       z.vta_validadorzzz,
       z.vta_signo
  from vta_paint_z z
 where z.vta_localiz = 'FACO'
 order by z.vta_order_z;


-- ---------------------------------------------------------------------
-- R1b. Resumen de la paint FACO y si el exe alcanza a leer ECOMPAY.
--      n_filas = ires - 1 = ifin que usa hoy el exe (Form3Y :1935,
--      Form3 :2397). El exe lee las columnas 1..ifin de la consulta; las
--      7 primeras son fijas (indices 0 a 6), asi que la columna k de la
--      paint queda en el indice 6 + k.
--      ecompay_se_lee = SI si 6 + posicion_ecompay <= n_filas.
--      Esperado en TEST (20-10-2026): n_filas 53, n_columnas 47,
--      filas_sin_columna 6, ecompay_se_lee SI.
-- ---------------------------------------------------------------------
select x.*,
       case
         when x.filas_rec_ecompay = 0 then 'NO_HAY_FILA'
         when 6 + x.posicion_ecompay <= x.n_filas then 'SI'
         else 'NO'
       end ecompay_se_lee
  from (select count(*) n_filas,
               count(z.vta_cmp_asoc) n_columnas,
               count(*) - count(z.vta_cmp_asoc) filas_sin_columna,
               count(z.vta_cmp_asoc) + 6 ifin_necesario,
               (select count(*)
                  from vta_paint_z a, vta_paint_z e
                 where a.vta_localiz = 'FACO'
                   and e.vta_localiz = 'FACO'
                   and upper(trim(e.vta_cmp_asoc)) = 'REC_ECOMPAY'
                   and a.vta_cmp_asoc is not null
                   and a.vta_order_z <= e.vta_order_z) posicion_ecompay,
               sum(case when upper(trim(z.vta_cmp_asoc)) = 'REC_ECOMPAY'
                        then 1 else 0 end) filas_rec_ecompay,
               max(case when upper(z.vtaglosa_z) like '%ECOMPAY%'
                        then z.vta_cmp_asoc end) columna_glosa_ecompay
          from vta_paint_z z
         where z.vta_localiz = 'FACO') x;


-- ---------------------------------------------------------------------
-- R2. Terminal-dia FACO con ECOMPAY en la Z, contra la suma de sus Y.
--     clase:
--       SIN_Y             la Z tiene ECOMPAY y no hay ninguna Y.
--       SIN_ECOMPAY_EN_Y  hay Y, pero ninguna trae ECOMPAY (el reclamo).
--       PARCIAL           las Y traen algo, pero no suman lo de la Z.
--       IGUAL             la suma de las Y es igual a la Z.
--     Maximo 200 filas, las mas recientes primero.
-- ---------------------------------------------------------------------
with p as (select add_months(trunc(sysdate), -24) fdesde,   -- EDITAR
                  trunc(sysdate)                  fhasta    -- EDITAR
             from dual),
     z as (select l.vta_fecha_venta fecha, l.vta_local loc, l.vta_terminal ter,
                  count(*) n_z,
                  sum(nvl(r.rec_ecompay, 0)) ecompay_z
             from vta_facolibvta l, vta_facozzz r, p
            where l.vta_techkey = r.rec_techkey
              and l.vta_tiporeg = 'F8'
              and l.vta_estado = 'A'
              and l.vta_fecha_venta between p.fdesde and p.fhasta
            group by l.vta_fecha_venta, l.vta_local, l.vta_terminal
           having sum(nvl(r.rec_ecompay, 0)) <> 0),
     y as (select l.vta_fecha_venta fecha, l.vta_local loc, l.vta_terminal ter,
                  count(*) n_y,
                  sum(case when nvl(r.rec_ecompay, 0) <> 0 then 1 else 0 end) n_y_con_ecompay,
                  sum(nvl(r.rec_ecompay, 0)) ecompay_y
             from vta_facolibvta l, vta_facozzz r, p
            where l.vta_techkey = r.rec_techkey
              and l.vta_tiporeg = 'Y'
              and l.vta_estado = 'A'
              and l.vta_fecha_venta between p.fdesde and p.fhasta
            group by l.vta_fecha_venta, l.vta_local, l.vta_terminal)
select *
  from (select to_char(z.fecha, 'yyyy-mm-dd') fecha_venta,
               z.loc vta_local,
               z.ter vta_terminal,
               z.n_z,
               z.ecompay_z,
               nvl(y.n_y, 0) n_y,
               nvl(y.n_y_con_ecompay, 0) n_y_con_ecompay,
               nvl(y.ecompay_y, 0) ecompay_y,
               z.ecompay_z - nvl(y.ecompay_y, 0) dif_z_menos_y,
               case
                 when y.n_y is null then 'SIN_Y'
                 when nvl(y.ecompay_y, 0) = 0 then 'SIN_ECOMPAY_EN_Y'
                 when y.ecompay_y = z.ecompay_z then 'IGUAL'
                 else 'PARCIAL'
               end clase
          from z, y
         where y.fecha(+) = z.fecha
           and y.loc(+) = z.loc
           and y.ter(+) = z.ter
         order by z.fecha desc, z.loc, z.ter)
 where rownum <= 200;


-- ---------------------------------------------------------------------
-- R3a. Resumen de R2 por clase (todo el periodo, sin el tope de 200).
-- ---------------------------------------------------------------------
with p as (select add_months(trunc(sysdate), -24) fdesde,   -- EDITAR
                  trunc(sysdate)                  fhasta    -- EDITAR
             from dual),
     z as (select l.vta_fecha_venta fecha, l.vta_local loc, l.vta_terminal ter,
                  sum(nvl(r.rec_ecompay, 0)) ecompay_z
             from vta_facolibvta l, vta_facozzz r, p
            where l.vta_techkey = r.rec_techkey
              and l.vta_tiporeg = 'F8'
              and l.vta_estado = 'A'
              and l.vta_fecha_venta between p.fdesde and p.fhasta
            group by l.vta_fecha_venta, l.vta_local, l.vta_terminal
           having sum(nvl(r.rec_ecompay, 0)) <> 0),
     y as (select l.vta_fecha_venta fecha, l.vta_local loc, l.vta_terminal ter,
                  count(*) n_y,
                  sum(nvl(r.rec_ecompay, 0)) ecompay_y
             from vta_facolibvta l, vta_facozzz r, p
            where l.vta_techkey = r.rec_techkey
              and l.vta_tiporeg = 'Y'
              and l.vta_estado = 'A'
              and l.vta_fecha_venta between p.fdesde and p.fhasta
            group by l.vta_fecha_venta, l.vta_local, l.vta_terminal),
     c as (select z.fecha, z.loc, z.ter, z.ecompay_z, nvl(y.ecompay_y, 0) ecompay_y,
                  case
                    when y.n_y is null then 'SIN_Y'
                    when nvl(y.ecompay_y, 0) = 0 then 'SIN_ECOMPAY_EN_Y'
                    when y.ecompay_y = z.ecompay_z then 'IGUAL'
                    else 'PARCIAL'
                  end clase
             from z, y
            where y.fecha(+) = z.fecha
              and y.loc(+) = z.loc
              and y.ter(+) = z.ter)
select c.clase,
       count(*) terminal_dias,
       count(distinct c.loc) locales,
       sum(c.ecompay_z) ecompay_z,
       sum(c.ecompay_y) ecompay_y,
       to_char(min(c.fecha), 'yyyy-mm-dd') desde,
       to_char(max(c.fecha), 'yyyy-mm-dd') hasta
  from c
 group by c.clase
 order by c.clase;


-- ---------------------------------------------------------------------
-- R3b. Resumen de R2 por local y clase (para ver si son "algunas
--      terminales", como dice el DF-SCC, fila 34).
-- ---------------------------------------------------------------------
with p as (select add_months(trunc(sysdate), -24) fdesde,   -- EDITAR
                  trunc(sysdate)                  fhasta    -- EDITAR
             from dual),
     z as (select l.vta_fecha_venta fecha, l.vta_local loc, l.vta_terminal ter,
                  sum(nvl(r.rec_ecompay, 0)) ecompay_z
             from vta_facolibvta l, vta_facozzz r, p
            where l.vta_techkey = r.rec_techkey
              and l.vta_tiporeg = 'F8'
              and l.vta_estado = 'A'
              and l.vta_fecha_venta between p.fdesde and p.fhasta
            group by l.vta_fecha_venta, l.vta_local, l.vta_terminal
           having sum(nvl(r.rec_ecompay, 0)) <> 0),
     y as (select l.vta_fecha_venta fecha, l.vta_local loc, l.vta_terminal ter,
                  count(*) n_y,
                  sum(nvl(r.rec_ecompay, 0)) ecompay_y
             from vta_facolibvta l, vta_facozzz r, p
            where l.vta_techkey = r.rec_techkey
              and l.vta_tiporeg = 'Y'
              and l.vta_estado = 'A'
              and l.vta_fecha_venta between p.fdesde and p.fhasta
            group by l.vta_fecha_venta, l.vta_local, l.vta_terminal),
     c as (select z.fecha, z.loc, z.ter,
                  case
                    when y.n_y is null then 'SIN_Y'
                    when nvl(y.ecompay_y, 0) = 0 then 'SIN_ECOMPAY_EN_Y'
                    when y.ecompay_y = z.ecompay_z then 'IGUAL'
                    else 'PARCIAL'
                  end clase
             from z, y
            where y.fecha(+) = z.fecha
              and y.loc(+) = z.loc
              and y.ter(+) = z.ter)
select c.loc vta_local,
       c.clase,
       count(*) terminal_dias,
       count(distinct c.ter) terminales,
       to_char(min(c.fecha), 'yyyy-mm-dd') desde,
       to_char(max(c.fecha), 'yyyy-mm-dd') hasta
  from c
 group by c.loc, c.clase
 order by c.loc, c.clase;


-- ---------------------------------------------------------------------
-- R4. Detalle de un terminal-dia (CASO): la Z y cada Y, con las marcas de
--     origen, ECOMPAY y la cuadratura venta contra pago con la formula de
--     CuadraturaZZYY_FACO (Modulo1.bas :5137).
--     Si a la Y le falta el pago ECOMPAY, dif_venta_pago de esa Y es
--     igual a su ECOMPAY esperado. sin_zzz = SI: la Y no tiene fila en
--     VTA_FACOZZZ. Incluye registros anulados (vta_estado <> 'A').
-- ---------------------------------------------------------------------
with p as (select to_date('20250408', 'yyyymmdd') fecha,    -- EDITAR (de R2)
                  6  loc,                                    -- EDITAR
                  95 ter                                     -- EDITAR
             from dual),
     d as (select l.vta_tiporeg, l.vta_secuencia, l.vta_estado, l.vta_techkey,
                  to_char(l.vta_fecha, 'yyyy-mm-dd hh24:mi:ss') vta_fecha,
                  l.vta_hora, l.vta_secuencia_srx, l.vta_tipof8, l.vta_traspaso,
                  to_char(l.vta_fecha_traspaso, 'yyyy-mm-dd hh24:mi:ss') vta_fecha_traspaso,
                  l.vta_traspasado_por, l.vta_vendedor, l.vta_bolfinal, l.vta_nrollo,
                  l.vta_crepo_final, l.vta_numbol, l.vta_moniva, l.vta_totalvta,
                  case when r.rec_techkey is null then 'SI' else 'NO' end sin_zzz,
                  to_char(r.rec_fechaproceso, 'yyyy-mm-dd hh24:mi:ss') rec_fechaproceso,
                  nvl(r.rec_ecompay, 0) ecompay,
                  ( nvl(l.vta_montobol, 0) + nvl(l.vta_montoncr, 0) + nvl(l.vta_montofac, 0)
                  + nvl(r.rec_mabonocmr, 0) + nvl(r.rec_mavancecmr, 0)
                  + nvl(r.rec_mtotrevrecauda, 0) + nvl(r.rec_mtotsif, 0)
                  + nvl(r.rec_mtotrecauda, 0) + nvl(r.rec_mtotatrf, 0)
                  + nvl(r.rec_mrevatottrf, 0) ) total_venta,
                  ( nvl(r.rec_mefectivo, 0) + nvl(r.rec_mchkdia, 0) + nvl(r.rec_mchkfecha, 0)
                  + nvl(r.rec_mtarj, 0) + nvl(r.rec_msodimac, 0) + nvl(r.rec_mcmr, 0)
                  + nvl(r.rec_mtregalo, 0) + nvl(r.rec_mtotconvenio, 0)
                  + nvl(r.rec_mtraspasotde, 0) + nvl(r.rec_mrenueva, 0)
                  + nvl(r.rec_mtotfacxcob, 0) + nvl(r.rec_mrectercero, 0)
                  + nvl(r.rec_mdevtercero, 0) + nvl(r.rec_mquickpaycmr, 0)
                  + nvl(r.rec_mquickpaybco, 0) + nvl(r.rec_ecompay, 0)
                  + nvl(r.rec_mpagopuntos, 0) ) total_pago
             from vta_facolibvta l, vta_facozzz r, p
            where l.vta_techkey = r.rec_techkey(+)
              and l.vta_fecha_venta = p.fecha
              and l.vta_local = p.loc
              and l.vta_terminal = p.ter
              and l.vta_tiporeg in ('F8', 'Y'))
select d.*,
       d.total_venta - d.total_pago dif_venta_pago,
       sum(case when d.vta_tiporeg = 'F8' and d.vta_estado = 'A'
                then d.ecompay else 0 end) over () ecompay_z_dia,
       sum(case when d.vta_tiporeg = 'Y' and d.vta_estado = 'A'
                then d.ecompay else 0 end) over () ecompay_y_dia
  from d
 order by decode(d.vta_tiporeg, 'F8', 0, 1), d.vta_secuencia, d.vta_estado;


-- ---------------------------------------------------------------------
-- R5. Mismo CASO: todas las columnas de VTA_FACOZZZ de la Z y de cada Y.
--     Exportar a Excel y comparar columna por columna la Z con la suma
--     de las Y: muestra si el monto de ECOMPAY quedo en otra columna.
-- ---------------------------------------------------------------------
with p as (select to_date('20250408', 'yyyymmdd') fecha,    -- EDITAR (de R2)
                  6  loc,                                    -- EDITAR
                  95 ter                                     -- EDITAR
             from dual)
select l.vta_tiporeg, l.vta_secuencia, l.vta_estado, r.*
  from vta_facolibvta l, vta_facozzz r, p
 where l.vta_techkey = r.rec_techkey
   and l.vta_fecha_venta = p.fecha
   and l.vta_local = p.loc
   and l.vta_terminal = p.ter
   and l.vta_tiporeg in ('F8', 'Y')
 order by decode(l.vta_tiporeg, 'F8', 0, 1), l.vta_secuencia, l.vta_estado;


-- ---------------------------------------------------------------------
-- R6. Mismo CASO: estado y notas de cada Y (VTA_FACOTERMSTATY) y de la Z
--     (VTA_FACOTERMSTAT). ter_estado: -1 pendiente, 1 cerrado. Las notas
--     pueden decir si el auxiliar ingreso ECOMPAY a mano.
-- ---------------------------------------------------------------------
with p as (select to_date('20250408', 'yyyymmdd') fecha,    -- EDITAR (de R2)
                  6  loc,                                    -- EDITAR
                  95 ter                                     -- EDITAR
             from dual)
select 'Y' tipo, t.ter_cierrey, t.ter_estado, t.ter_cerradopor,
       substr(t.ter_notas, 1, 1000) ter_notas
  from vta_facotermstaty t, p
 where t.ter_fecha = p.fecha
   and t.ter_local = p.loc
   and t.ter_terminal = p.ter
union all
select 'Z' tipo, null, s.ter_estado, s.ter_cerradopor,
       substr(s.ter_notas, 1, 1000)
  from vta_facotermstat s, p
 where s.ter_fecha = p.fecha
   and s.ter_local = p.loc
   and s.ter_terminal = p.ter
 order by 1, 2;


-- ---------------------------------------------------------------------
-- R7. Origen de los registros de los terminal-dia con ECOMPAY en la Z
--     (los de R2), agrupados por sus marcas.
--     patron_f8 = CEROS_COMO_F8: vta_tipof8 = 'N' y boletas, facturas e
--     IVA en 0, que es como graban Form19Y y la carga masiva FCDVT-14.
--     CON_VALORES: la fila trae esos datos (probable interfaz del POS).
--     Es una pista, no una prueba: confirmar con R4 y R8.
-- ---------------------------------------------------------------------
with p as (select add_months(trunc(sysdate), -24) fdesde,   -- EDITAR
                  trunc(sysdate)                  fhasta    -- EDITAR
             from dual),
     zd as (select l.vta_fecha_venta fecha, l.vta_local loc, l.vta_terminal ter
              from vta_facolibvta l, vta_facozzz r, p
             where l.vta_techkey = r.rec_techkey
               and l.vta_tiporeg = 'F8'
               and l.vta_estado = 'A'
               and l.vta_fecha_venta between p.fdesde and p.fhasta
             group by l.vta_fecha_venta, l.vta_local, l.vta_terminal
            having sum(nvl(r.rec_ecompay, 0)) <> 0)
select l.vta_tiporeg,
       nvl(l.vta_tipof8, '(null)') tipof8,
       nvl(l.vta_traspaso, '(null)') traspaso,
       nvl(l.vta_traspasado_por, '(null)') traspasado_por,
       case
         when nvl(l.vta_tipof8, 'N') = 'N'
          and nvl(l.vta_numbol, 0) = 0 and nvl(l.vta_numfac, 0) = 0
          and nvl(l.vta_moniva, 0) = 0 and nvl(l.vta_monbol_iva, 0) = 0
          and nvl(l.vta_mmontobolper, 0) = 0 and nvl(l.vta_mnetotkt, 0) = 0
         then 'CEROS_COMO_F8'
         else 'CON_VALORES'
       end patron_f8,
       case when nvl(r.rec_ecompay, 0) <> 0 then 'CON_ECOMPAY' else 'SIN_ECOMPAY' end ecompay,
       count(*) registros,
       count(distinct l.vta_local) locales,
       min(to_char(l.vta_fecha, 'hh24:mi')) hora_min_vta_fecha,
       max(to_char(l.vta_fecha, 'hh24:mi')) hora_max_vta_fecha,
       to_char(min(l.vta_fecha_venta), 'yyyy-mm-dd') desde,
       to_char(max(l.vta_fecha_venta), 'yyyy-mm-dd') hasta
  from vta_facolibvta l, vta_facozzz r, zd
 where l.vta_techkey = r.rec_techkey(+)
   and l.vta_fecha_venta = zd.fecha
   and l.vta_local = zd.loc
   and l.vta_terminal = zd.ter
   and l.vta_tiporeg in ('F8', 'Y')
   and l.vta_estado = 'A'
 group by l.vta_tiporeg,
          nvl(l.vta_tipof8, '(null)'),
          nvl(l.vta_traspaso, '(null)'),
          nvl(l.vta_traspasado_por, '(null)'),
          case
            when nvl(l.vta_tipof8, 'N') = 'N'
             and nvl(l.vta_numbol, 0) = 0 and nvl(l.vta_numfac, 0) = 0
             and nvl(l.vta_moniva, 0) = 0 and nvl(l.vta_monbol_iva, 0) = 0
             and nvl(l.vta_mmontobolper, 0) = 0 and nvl(l.vta_mnetotkt, 0) = 0
            then 'CEROS_COMO_F8'
            else 'CON_VALORES'
          end,
          case when nvl(r.rec_ecompay, 0) <> 0 then 'CON_ECOMPAY' else 'SIN_ECOMPAY' end
 order by 1, 5, 6;


-- ---------------------------------------------------------------------
-- R8. Quien escribe en VTA_FACOZZZ y VTA_FACOLIBVTA. Las vistas ALL_*
--     solo muestran lo que el usuario conectado puede ver; si todo vuelve
--     vacio, pedir al DBA las mismas consultas sobre DBA_*.
-- ---------------------------------------------------------------------

-- R8a. Objetos (de cualquier esquema visible) que dependen de las tablas.
select d.owner, d.name, d.type, d.referenced_owner, d.referenced_name,
       d.referenced_link_name
  from all_dependencies d
 where d.referenced_name in ('VTA_FACOZZZ', 'VTA_FACOLIBVTA')
 order by d.owner, d.name, d.type;

-- R8b. Codigo PL/SQL que nombra las tablas o la columna REC_ECOMPAY
--      (el cargador tiene que nombrar la columna para grabarla).
select s.owner, s.name, s.type, min(s.line) primera_linea, count(*) lineas
  from all_source s
 where upper(s.text) like '%FACOZZZ%'
    or upper(s.text) like '%FACOLIBVTA%'
    or upper(s.text) like '%REC_ECOMPAY%'
 group by s.owner, s.name, s.type
 order by s.owner, s.name, s.type;

-- R8c. Triggers sobre las tablas.
select t.owner, t.trigger_name, t.table_owner, t.table_name,
       t.triggering_event, t.status
  from all_triggers t
 where t.table_name in ('VTA_FACOZZZ', 'VTA_FACOLIBVTA')
 order by t.table_name, t.trigger_name;

-- R8d. Sinonimos que apuntan a las tablas (otros esquemas o DB links).
select s.owner, s.synonym_name, s.table_owner, s.table_name, s.db_link
  from all_synonyms s
 where s.table_name in ('VTA_FACOZZZ', 'VTA_FACOLIBVTA')
 order by s.owner, s.synonym_name;

-- R8e. Usuarios con permiso de INSERT o UPDATE sobre las tablas.
select g.grantor, g.grantee, g.table_schema, g.table_name, g.privilege
  from all_tab_privs g
 where g.table_name in ('VTA_FACOZZZ', 'VTA_FACOLIBVTA')
   and g.privilege in ('INSERT', 'UPDATE', 'DELETE')
 order by g.table_name, g.grantee, g.privilege;

-- R8f. Jobs (DBMS_JOB) que mencionan FACO, ZZZ o LIBVTA.
select j.job, j.log_user, j.schema_user, j.what, j.interval, j.broken,
       to_char(j.next_date, 'yyyy-mm-dd hh24:mi') next_date
  from all_jobs j
 where upper(j.what) like '%FACO%'
    or upper(j.what) like '%ZZZ%'
    or upper(j.what) like '%LIBVTA%'
 order by j.job;

-- R8g. Jobs del scheduler que mencionan FACO, ZZZ o LIBVTA.
select j.owner, j.job_name, j.job_type, j.job_action, j.program_owner,
       j.program_name, j.enabled, j.state, j.repeat_interval
  from all_scheduler_jobs j
 where upper(j.job_action) like '%FACO%'
    or upper(j.job_action) like '%ZZZ%'
    or upper(j.job_action) like '%LIBVTA%'
    or upper(j.program_name) like '%FACO%'
 order by j.owner, j.job_name;

-- R8h. DB links visibles (una interfaz externa podria escribir por uno).
select l.owner, l.db_link, l.username, l.host
  from all_db_links l
 order by l.owner, l.db_link;
