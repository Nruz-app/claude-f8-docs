-- =====================================================================
-- FCDVT-14 + FCDVT-259 + FSCC-12901 - Sesion 10 "carga masiva de Y,
-- exportar con Form176 y recargar el CSV" - py2: resultados.
-- SOLO LECTURA. xintec-nruz 01-12-2026
--
-- Sesion 10: fecha de venta 27-11-2026, local 5, terminales 1 a 6, Y 1.
-- Ejecutar despues de cada paso (carga v1, exportacion, recarga, sobres).
-- Parte A: la carga masiva (Form174). Parte B: la DI (Form133).
-- Parte C: la exportacion (Form176, FCDVT-259) y la recarga del mismo
-- CSV exportado.
-- Los ESPERADO son los del final de la sesion (despues de la recarga y de
-- los 6 sobres).
-- Si las tablas no se ven sin esquema:
--   alter session set current_schema = INTRANETTS;
-- =====================================================================
set pagesize 200 linesize 200 feedback off

-- ============ PARTE A: CARGA MASIVA (Form174, FCDVT-14) ============

-- A1. Resumen de las cargas del dia. ESPERADO: 12 filas GRABADO, con
--     res_cant_y 1, res_cant_z 1 y sin res_lin_error, en dos numeros de
--     carga: la v1 (6 filas, primera) y la recarga del CSV exportado
--     (6 filas, numero mayor). Todas con el mismo total por terminal:
--       T1 2.670.800  T2 860.000  T3 2.675.000  T4 2.342.000
--       T5 1.000.000  T6 1.500.800
--     Mensaje de la v1: 'Grabado: Z + 1 Y (numeros 1 a 1)'; el de la
--     recarga agrega '. Reemplazo lo anterior: 1 Z y 1 Y'.
select res_carga, to_char(res_fecha, 'dd-mm-yyyy') fecha, res_local, res_terminal,
       res_cant_y, res_total_y, res_cant_z, res_total_z, res_lin_error,
       res_estado, res_mensaje, res_usuario
  from VTA_FACOCARGA_YZ_RES
 where res_fecha = to_date('20261127','yyyymmdd')
   and res_local = 5
 order by res_terminal, res_carga;

-- A2. Log de las cargas del dia. ESPERADO: una fila GRABADO por grupo (6
--     en la v1 y 6 en la recarga) y ninguna de ERROR; si un grupo quedo
--     ERROR, el motivo esta en log_motivo (linea log_linea).
select log_carga, log_id, log_linea, log_etapa, log_campo, log_valor,
       log_motivo, log_usuario, log_fechahora
  from VTA_FACOCARGA_YZ_LOG
 where log_carga in (select res_carga from VTA_FACOCARGA_YZ_RES
                      where res_fecha = to_date('20261127','yyyymmdd') and res_local = 5)
 order by log_carga, log_id;

-- A3. Lo grabado en el libro de ventas del dia. ESPERADO: por caja 2
--     filas (no 4: la recarga borro las de la v1): F8/99 (la Z) y Y/1,
--     con vta_totalvta = total del grupo:
--       T1 2.670.800  T2 860.000  T3 2.675.000  T4 2.342.000
--       T5 1.000.000  T6 1.500.800
select l.vta_local, l.vta_terminal, l.vta_tiporeg, l.vta_secuencia,
       l.vta_estado, l.vta_totalvta
  from vta_FACOlibvta l
 where l.vta_fecha_venta = to_date('20261127','yyyymmdd')
   and l.vta_local = 5 and l.vta_terminal in (1, 2, 3, 4, 5, 6)
   and l.vta_tiporeg in ('F8', 'Y')
 order by l.vta_terminal, l.vta_tiporeg, l.vta_secuencia;

-- A4. EFECTIVO grabado en la zzz de cada fila. ESPERADO: el de la tabla
--     del LEEME, en la fila de la Z (F8/99) y en la de la Y (que son
--     iguales: BOLETAS = EFECTIVO y hay una sola Y).
select l.vta_local, l.vta_terminal, l.vta_tiporeg, l.vta_secuencia,
       z.rec_mefectivo
  from vta_FACOlibvta l, vta_FACOzzz z
 where l.vta_techkey = z.rec_techkey
   and l.vta_fecha_venta = to_date('20261127','yyyymmdd')
   and l.vta_local = 5 and l.vta_terminal in (1, 2, 3, 4, 5, 6)
   and l.vta_tiporeg in ('F8', 'Y')
 order by l.vta_terminal, l.vta_tiporeg, l.vta_secuencia;

-- A5. Identificacion de la Y (cada campo en su columna, FORMATO 3.1).
--     ESPERADO: T1 hora 1745 y T2 1420, T3 1610 y T4 1805; secuencias
--     2101, 2103, 2105 y 2107; boletas 6101000..4000; vendedor 71001 a
--     71004; crepo 4101, 4201, 4301 y 4401; T5 1530/2109/6105000/71005/
--     4501; T6 1215/2111/6106000/71006/4601 (los de la v1: la recarga es
--     el mismo archivo).
select l.vta_local, l.vta_terminal, l.vta_secuencia, l.vta_hora,
       l.vta_bolfinal, l.vta_vendedor, l.vta_crepo_inicial
  from vta_FACOlibvta l
 where l.vta_fecha_venta = to_date('20261127','yyyymmdd')
   and l.vta_local = 5 and l.vta_terminal in (1, 2, 3, 4, 5, 6)
   and l.vta_tiporeg = 'Y'
 order by l.vta_terminal;

-- A6. Estados. ESPERADO: termstaty, 6 filas en -1 con la glosa
--     'CARGA MASIVA DE CIERRE Y - CARGA <num>', con el numero de la
--     RECARGA (Cargar borra y reinserta la termstaty en cada carga);
--     termstat, la de la Z en -1 con la glosa 'CARGA MASIVA DE CIERRE
--     Z - CARGA <num>': conserva el numero de la carga v1, porque Cargar
--     solo la inserta si no existe y no la toca al reemplazar.
select 'Y' nivel, t.ter_terminal, t.ter_cierrey, to_char(t.ter_estado) estado,
       t.ter_notas, t.ter_cerradopor
  from vta_FACOtermstaty t
 where t.ter_fecha = to_date('20261127','yyyymmdd')
   and t.ter_local = 5 and t.ter_terminal in (1, 2, 3, 4, 5, 6)
 union all
 select 'Z', s.ter_terminal, null, to_char(s.ter_estado), s.ter_notas, s.ter_cerradopor
  from vta_FACOtermstat s
 where s.ter_fecha = to_date('20261127','yyyymmdd')
   and s.ter_local = 5 and s.ter_terminal in (1, 2, 3, 4, 5, 6)
 order by 1, 2, 3;

-- ============ PARTE B: DI (Form133, FSCC-12901) ============

-- B1. Log del dia (una fila por caja evaluada). ESPERADO:
--       T1 DI_REGISTRADA  dif_real -800    monto_di -800    (prueba 1)
--       T2 DI_REGISTRADA  dif_real 15000   monto_di 15000   (prueba 2)
--       T3 FUERA_RANGO    dif_real -5000   sin DI           (prueba 3)
--       T4 DR_CERO        dif_real 0       sin DI           (prueba 4)
--       T5 FUERA_RANGO    dif_real 199500  sin DI           (prueba 5:
--                         la Y del v1 es 1.000.000 y los sobres 1.199.500)
--       T6 DI_REGISTRADA  dif_real -800    monto_di -800    (prueba 6)
--     Nota: log_dif_real y log_sobres corresponden al momento de la
--     carga; el DR actual es la consulta B2.
select log_id, log_local, log_terminal, log_cierrey, log_sobres, log_dif_real,
       log_di_anterior, log_monto_di, log_resultado, log_mensaje, log_usuario,
       log_fechahora
  from VTA_FACOLOG_COMPENSA_DI
 where log_fecha_vta = to_date('20261127','yyyymmdd')
   and log_local = 5
 order by log_id;

-- B2. Estado de las Y y DR actual. ESPERADO: las 6 abiertas (ter_estado
--     <= 0, sin PROC_CIERRE_AUTO). DR actual 0 en T1, T2, T4 y T6 (la DI
--     la compenso), -5000 en T3 y +199.500 en T5 (sin DI: queda la
--     diferencia). Despues del cierre con CC: ter_estado = 1 en T1, T2,
--     T4 y T6.
select t.ter_local, t.ter_terminal, t.ter_cierrey, t.ter_estado, t.ter_cerradopor,
       PKG_F8_COMPENSA_DI_CARGA.fn_dif_real('FACO', t.ter_fecha, t.ter_local,
                                            t.ter_terminal, t.ter_cierrey) dr_actual
  from VTA_FACOTERMSTATY t
 where t.ter_fecha = to_date('20261127','yyyymmdd')
   and t.ter_local = 5 and t.ter_terminal in (1, 2, 3, 4, 5, 6)
 order by t.ter_terminal, t.ter_cierrey;

-- B3. DI registradas. ESPERADO: 3 filas (T1 -800, T2 15000 y T6 -800),
--     con mov_hechopor PROC_DI_AUTO, mov_regul S y mov_fechareg = 27-11-2026.
select m.mov_local, m.mov_terminal, m.mov_cierrey, m.mov_tipomov, m.mov_monto,
       m.mov_hechopor, m.mov_regul, m.mov_fechareg, m.mov_techkey
  from VTA_FACOMOVDET m
 where m.mov_fecha = to_date('20261127','yyyymmdd')
   and m.mov_local = 5 and m.mov_terminal in (1, 2, 3, 4, 5, 6)
   and m.mov_tipomov = 'DI'
 order by m.mov_terminal;

-- B4. Observacion de la DI (lo que muestra Form4). ESPERADO: 3 filas
--     (T1, T2 y T6) con COMPENSACION AUTOMATICA DI.
select c.cpd_local, c.cpd_terminal, c.cpd_tipmov, c.cpd_obs
  from VTA_FACOCOMPDES c
 where c.cpd_fecha = to_date('20261127','yyyymmdd')
   and c.cpd_local = 5 and c.cpd_terminal in (1, 2, 3, 4, 5, 6)
   and c.cpd_tipmov = 'DI'
 order by c.cpd_terminal;

-- B5. Sobres cargados por caja. ESPERADO: 2 por caja (T1 2.670.000,
--     T2 875.000, T3 2.670.000, T4 2.342.000, T5 1.199.500, T6 1.500.000)
--     con prv_cierrey = 1.
select prv_local, prv_terminal, prv_cierrey, count(*) sobres,
       sum(prv_montosobre + nvl(prv_montodif, 0)) total
  from vta_FACOprd
 where prv_fechavta = to_date('20261127','yyyymmdd')
   and prv_local = 5 and prv_terminal in (1, 2, 3, 4, 5, 6)
   and prv_tiporec = 'F8'
 group by prv_local, prv_terminal, prv_cierrey
 order by prv_terminal;

-- ============ PARTE C: EXPORTACION (FCDVT-259) Y RECARGA ============

-- C1. Lo que exporta Form176 (local 5, terminal 0, 27-11 al 27-11).
--     ESPERADO: las lineas de la tabla, con 12 filas, 6 terminales, 6 Y
--     y 6 Z. El mensaje de la pantalla es 'Cierres exportados: 12 filas
--     (6 terminales - 6 Y y 6 Z)'.
select rownum n, column_value linea
  from table(PKG_F8_EXPORTA_MASIVA_YZ_FACO.fn_lineas(5, 0, to_date('20261127','yyyymmdd'),
                                                         to_date('20261127','yyyymmdd')));

with l as (select ';' || column_value || ';' x
             from table(PKG_F8_EXPORTA_MASIVA_YZ_FACO.fn_lineas(5, 0, to_date('20261127','yyyymmdd'),
                                                                    to_date('20261127','yyyymmdd')))),
     v as (select substr(x, 2, instr(x, ';', 1, 4) - 2) clave,
                  substr(x, instr(x, ';', 1, 10) + 1,
                         instr(x, ';', 1, 11) - instr(x, ';', 1, 10) - 1) tipo
             from l)
select count(*) filas,
       count(distinct clave) terminales,
       sum(case when tipo = 'Y' then 1 else 0 end) y,
       sum(case when tipo = 'Z' then 1 else 0 end) z
  from v;

-- C2. Control automatico: en cada terminal, cada monto de la Z = suma de
--     sus Y (columnas 12 a 56). ESPERADO: ninguna fila. Si sale alguna,
--     el CSV exportado no se podria volver a cargar (Buscar exige que la
--     Z cuadre).
with l as (select rownum rn, ';' || column_value || ';' x
             from table(PKG_F8_EXPORTA_MASIVA_YZ_FACO.fn_lineas(5, 0, to_date('20261127','yyyymmdd'),
                                                                    to_date('20261127','yyyymmdd')))),
     e as (select ';' || PKG_F8_EXPORTA_MASIVA_YZ_FACO.fn_encabezado || ';' x from dual),
     c as (select level + 11 n from dual connect by level <= 45),
     v as (select substr(l.x, instr(l.x, ';', 1, 3) + 1,
                         instr(l.x, ';', 1, 4) - instr(l.x, ';', 1, 3) - 1) term,
                  substr(l.x, instr(l.x, ';', 1, 10) + 1,
                         instr(l.x, ';', 1, 11) - instr(l.x, ';', 1, 10) - 1) tipo,
                  c.n,
                  to_number(nvl(substr(l.x, instr(l.x, ';', 1, c.n) + 1,
                                       instr(l.x, ';', 1, c.n + 1) - instr(l.x, ';', 1, c.n) - 1), '0'),
                            '999999999999999999D9999', 'NLS_NUMERIC_CHARACTERS=''.,''') monto
             from l, c)
select v.term, v.n columna,
       (select substr(e.x, instr(e.x, ';', 1, v.n) + 1,
                      instr(e.x, ';', 1, v.n + 1) - instr(e.x, ';', 1, v.n) - 1)
          from e) concepto,
       sum(case when v.tipo = 'Z' then v.monto else 0 end) monto_z,
       sum(case when v.tipo = 'Y' then v.monto else 0 end) suma_y
  from v
 group by v.term, v.n
having sum(case when v.tipo = 'Z' then v.monto else -v.monto end) <> 0
 order by 1, 2;

-- C3. Por caja: 1 Z y 1 Y en el CSV exportado, contra lo vigente en
--     libvta. ESPERADO: Z_CSV = 1, Y_CSV = 1, Z_LIBVTA = 1, Y_LIBVTA = 1
--     en las 6.
with l as (select ';' || column_value || ';' x
             from table(PKG_F8_EXPORTA_MASIVA_YZ_FACO.fn_lineas(5, 0, to_date('20261127','yyyymmdd'),
                                                                    to_date('20261127','yyyymmdd')))),
     v as (select to_number(substr(l.x, instr(l.x, ';', 1, 3) + 1,
                                   instr(l.x, ';', 1, 4) - instr(l.x, ';', 1, 3) - 1)) term,
                  substr(l.x, instr(l.x, ';', 1, 10) + 1,
                         instr(l.x, ';', 1, 11) - instr(l.x, ';', 1, 10) - 1) tipo
             from l)
select v.term,
       sum(case when v.tipo = 'Z' then 1 else 0 end) z_csv,
       sum(case when v.tipo = 'Y' then 1 else 0 end) y_csv,
       (select count(*) from VTA_FACOLIBVTA b
         where b.vta_fecha_venta = to_date('20261127','yyyymmdd') and b.vta_local = 5
           and b.vta_terminal = v.term and b.vta_tiporeg = 'F8' and b.vta_estado = 'A') z_libvta,
       (select count(*) from VTA_FACOLIBVTA b
         where b.vta_fecha_venta = to_date('20261127','yyyymmdd') and b.vta_local = 5
           and b.vta_terminal = v.term and b.vta_tiporeg = 'Y' and b.vta_estado = 'A') y_libvta
  from v
 group by v.term
 order by 1;

-- C4. La recarga si reemplazo: filas vigentes por caja. ESPERADO: 2 por
--     terminal en libvta (F8/99 + Y/1) y 2 en zzz; si hay 4, Cargar no
--     reemplazo y quedaron las filas de la v1 y las de la recarga.
select l.vta_terminal, count(*) filas_libvta, count(z.rec_techkey) filas_zzz,
       min(l.vta_techkey) techkey_min
  from vta_FACOlibvta l, vta_FACOzzz z
 where l.vta_techkey = z.rec_techkey (+)
   and l.vta_fecha_venta = to_date('20261127','yyyymmdd')
   and l.vta_local = 5 and l.vta_terminal in (1, 2, 3, 4, 5, 6)
   and l.vta_tiporeg in ('F8', 'Y')
 group by l.vta_terminal
 order by l.vta_terminal;

-- C5. Las dos cargas del dia lado a lado (v1 y recarga del exportado).
--     ESPERADO: 2 filas por terminal, las dos en GRABADO y con el mismo
--     res_total_y y res_total_z; la de numero mayor es la recarga y su
--     mensaje es '... Reemplazo lo anterior: 1 Z y 1 Y'.
select res_terminal, res_carga, res_total_y, res_total_z, res_estado,
       res_mensaje, res_fechahora
  from VTA_FACOCARGA_YZ_RES
 where res_fecha = to_date('20261127','yyyymmdd')
   and res_local = 5 and res_terminal in (1, 2, 3, 4, 5, 6)
 order by res_terminal, res_carga;

-- C6. Identificacion de la Z contra la Y de cada caja (HORA..CONT_REPOSICION).
--     ESPERADO: IGUAL = N en las 6: la Z del CSV trae la suya (hora 2100,
--     secuencia 2102, boleta 6101000...) y la Y la suya (1745, 2101...).
--     Asi el export distingue la Z grabada de la Y; la Z "armada" (que
--     seria IGUAL = S) solo aparece si se borra la Z de un terminal.
with l as (select rownum rn, ';' || column_value || ';' x
             from table(PKG_F8_EXPORTA_MASIVA_YZ_FACO.fn_lineas(5, 0, to_date('20261127','yyyymmdd'),
                                                                    to_date('20261127','yyyymmdd')))),
     v as (select rn,
                  substr(x, instr(x, ';', 1, 3) + 1,
                         instr(x, ';', 1, 4) - instr(x, ';', 1, 3) - 1) term,
                  substr(x, instr(x, ';', 1, 10) + 1,
                         instr(x, ';', 1, 11) - instr(x, ';', 1, 10) - 1) tipo,
                  substr(x, instr(x, ';', 1, 5) + 1,
                         instr(x, ';', 1, 10) - instr(x, ';', 1, 5) - 1) ident
             from l)
select z.term, z.ident ident_z, y.ident ident_ultima_y,
       case when z.ident = y.ident then 'S' else 'N' end igual
  from v z, v y
 where z.tipo = 'Z'
   and y.tipo = 'Y'
   and y.term = z.term
   and y.rn = (select max(y2.rn) from v y2 where y2.term = z.term and y2.tipo = 'Y')
 order by 1;
