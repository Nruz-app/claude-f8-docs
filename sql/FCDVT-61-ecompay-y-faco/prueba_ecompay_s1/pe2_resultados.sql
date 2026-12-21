-- =====================================================================
-- FCDVT-61 (HU-16.1) - Sesion de prueba 1 "ECOMPAY en la Z y en las Y"
-- pe2: resultados. SOLO LECTURA. xintec-nruz 14-12-2026
--
-- Sesion 1: fecha de venta 11-12-2026, local 5, terminales 1 a 3.
-- Ejecutar despues de Cargar en Form174 (paso 3 del LEEME) y ANTES de
-- mirar las pantallas: A4 dice que valor de ECOMPAY tiene que dibujar
-- cada una.
--   T1 DATOS_CORRECTOS   Z y Y1 con ECOMPAY -1.769.800
--   T2 REPRODUCE_TICKET  Z con -1.769.800 y Y1 con 0 (como FCDVT-61)
--   T3 VARIAS_Y          Z -1.769.800 = Y1 -1.000.000 + Y2 -769.800
-- Si las tablas no se ven sin esquema:
--   alter session set current_schema = INTRANETTS;
-- Sin SET ni PROMPT: corre igual en DBeaver y en SQL*Plus.
-- =====================================================================


-- A1. Resumen de la carga del dia. ESPERADO: 3 filas GRABADO del mismo
--     numero de carga, sin res_lin_error:
--       T1 res_cant_y 1, res_total_y 1.000.000, res_cant_z 1, res_total_z 1.000.000
--       T2 res_cant_y 1, res_total_y 1.000.000, res_cant_z 1, res_total_z 1.000.000
--       T3 res_cant_y 2, res_total_y 1.000.000, res_cant_z 1, res_total_z 1.000.000
--     Mensaje: T1 y T2 'Grabado: Z + 1 Y (numeros 1 a 1)'; T3 'Grabado:
--     Z + 2 Y (numeros 1 a 2)'. Si se cargo dos veces, la segunda agrega
--     '. Reemplazo lo anterior: ...'.
select res_carga, to_char(res_fecha, 'dd-mm-yyyy') fecha, res_local, res_terminal,
       res_cant_y, res_total_y, res_cant_z, res_total_z, res_lin_error,
       res_estado, res_mensaje, res_usuario
  from VTA_FACOCARGA_YZ_RES
 where res_fecha = to_date('20261211','yyyymmdd')
   and res_local = 5
 order by res_terminal, res_carga;


-- A2. Log de la carga (lo mismo que muestra Form175 al hacer clic en el
--     grupo). ESPERADO: una fila GRABADO por grupo y ninguna de ERROR.
select log_carga, log_id, log_linea, log_etapa, log_campo, log_valor,
       log_motivo, log_usuario, log_fechahora
  from VTA_FACOCARGA_YZ_LOG
 where log_carga in (select res_carga from VTA_FACOCARGA_YZ_RES
                      where res_fecha = to_date('20261211','yyyymmdd') and res_local = 5)
 order by log_carga, log_id;


-- A3. Libro de ventas del dia. ESPERADO: T1 y T2 con F8/99 (la Z) y Y/1;
--     T3 con F8/99, Y/1 y Y/2. Todas en estado A, con techkey, y
--     vta_totalvta: Z 1.000.000; Y de T1 y T2 1.000.000; T3 Y1 600.000 e
--     Y2 400.000.
select l.vta_local, l.vta_terminal, l.vta_tiporeg, l.vta_secuencia,
       l.vta_estado, l.vta_techkey, l.vta_tipof8, l.vta_totalvta
  from vta_FACOlibvta l
 where l.vta_fecha_venta = to_date('20261211','yyyymmdd')
   and l.vta_local = 5 and l.vta_terminal in (1, 2, 3)
   and l.vta_tiporeg in ('F8', 'Y')
 order by l.vta_terminal, l.vta_tiporeg, l.vta_secuencia;


-- A3b. Estado y glosa de la Z y de cada Y. ESPERADO: termstat de la Z y
--      termstaty de cada Y en -1 (Pendiente), con 'CARGA MASIVA DE
--      CIERRE Z|Y - CARGA <n>'. Esa glosa es la que usa
--      02_veredicto_app_o_data.sql para decir que la Y vino de Form174.
select 'Y' tipo, t.ter_terminal, t.ter_cierrey, t.ter_estado,
       substr(t.ter_notas, 1, 200) ter_notas
  from vta_FACOtermstaty t
 where t.ter_fecha = to_date('20261211','yyyymmdd')
   and t.ter_local = 5 and t.ter_terminal in (1, 2, 3)
union all
select 'Z', s.ter_terminal, null, s.ter_estado, substr(s.ter_notas, 1, 200)
  from vta_FACOtermstat s
 where s.ter_fecha = to_date('20261211','yyyymmdd')
   and s.ter_local = 5 and s.ter_terminal in (1, 2, 3)
 order by 2, 1, 3;


-- A4. LO QUE VA A MOSTRAR LA PANTALLA en la fila ECOMPAY.
--     Misma lectura que ARMA_QUERY_Z de FACO: libvta + zzz por techkey,
--     vta_estado 'A'; Form3 suma las filas 'F8' del terminal-dia
--     (Form3.frm :4929) y Form3Y lee la 'Y' de vta_secuencia = numero de
--     Y elegido (Form3Y.frm :3921). La pantalla no aplica vta_signo.
--     ESPERADO: resultado OK en las 7 filas:
--       T1 Z -1.769.800 | Y 1 -1.769.800
--       T2 Z -1.769.800 | Y 1 0          (igual que la captura del ticket)
--       T3 Z -1.769.800 | Y 1 -1.000.000 | Y 2 -769.800
--     FALTA: no se grabo esa Z o Y (revisar A1 y A2).
with e as (select 1 ter, 'Z' tipo, 0 nro, -1769800 ecompay from dual union all
           select 1, 'Y', 1, -1769800 from dual union all
           select 2, 'Z', 0, -1769800 from dual union all
           select 2, 'Y', 1, 0 from dual union all
           select 3, 'Z', 0, -1769800 from dual union all
           select 3, 'Y', 1, -1000000 from dual union all
           select 3, 'Y', 2, -769800 from dual),
     g as (select l.vta_terminal ter,
                  decode(l.vta_tiporeg, 'F8', 'Z', 'Y') tipo,
                  decode(l.vta_tiporeg, 'F8', 0, l.vta_secuencia) nro,
                  count(*) filas,
                  sum(nvl(l.vta_montobol, 0)) boletas,
                  sum(nvl(r.rec_mefectivo, 0)) efectivo,
                  sum(nvl(r.rec_ecompay, 0)) ecompay
             from vta_FACOlibvta l, vta_FACOzzz r
            where l.vta_techkey = r.rec_techkey
              and l.vta_fecha_venta = to_date('20261211','yyyymmdd')
              and l.vta_local = 5
              and l.vta_terminal in (1, 2, 3)
              and l.vta_estado = 'A'
              and l.vta_tiporeg in ('F8', 'Y')
            group by l.vta_terminal,
                     decode(l.vta_tiporeg, 'F8', 'Z', 'Y'),
                     decode(l.vta_tiporeg, 'F8', 0, l.vta_secuencia))
select e.ter terminal,
       decode(e.tipo, 'Z', 'Z (Form3)', 'Y ' || e.nro || ' (Form3Y)') pantalla,
       g.filas,
       g.boletas,
       g.efectivo,
       e.ecompay ecompay_esperado,
       g.ecompay ecompay_en_pantalla,
       case
         when g.ecompay is null then 'FALTA'
         when g.ecompay = e.ecompay then 'OK'
         else 'DISTINTO'
       end resultado
  from e, g
 where g.ter(+) = e.ter
   and g.tipo(+) = e.tipo
   and g.nro(+) = e.nro
 order by e.ter, decode(e.tipo, 'Z', 0, 1), e.nro;


-- A5. Venta contra pago de cada registro y ECOMPAY de la Z contra la suma
--     de las Y, por caja. Formula de CuadraturaZZYY_FACO (Modulo1.bas,
--     con tilde, :5137); el pago incluye REC_ECOMPAY.
--     ESPERADO:
--       T1: dif_venta_pago 0 en la Z y en la Y; clase OK.
--       T2: Z 0; Y 1 -1.769.800 (venta 1.000.000 - pago 2.769.800 = el
--           ECOMPAY que falta, la misma senal de H1 en R4 de
--           01_traza_ecompay_y.sql); clase DATA_CARGA_MASIVA.
--       T3: 0 en la Z y en las dos Y; clase OK.
with d as (select l.vta_terminal ter, l.vta_tiporeg, l.vta_secuencia,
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
             from vta_FACOlibvta l, vta_FACOzzz r
            where l.vta_techkey = r.rec_techkey
              and l.vta_fecha_venta = to_date('20261211','yyyymmdd')
              and l.vta_local = 5
              and l.vta_terminal in (1, 2, 3)
              and l.vta_estado = 'A'
              and l.vta_tiporeg in ('F8', 'Y'))
select x.*,
       case
         when x.ecompay_suma_y = x.ecompay_z then 'OK'
         else 'DATA_CARGA_MASIVA'
       end clase
  from (select d.ter terminal,
               d.vta_tiporeg,
               d.vta_secuencia,
               d.total_venta,
               d.total_pago,
               d.total_venta - d.total_pago dif_venta_pago,
               d.ecompay,
               sum(case when d.vta_tiporeg = 'F8' then d.ecompay else 0 end)
                 over (partition by d.ter) ecompay_z,
               sum(case when d.vta_tiporeg = 'Y' then d.ecompay else 0 end)
                 over (partition by d.ter) ecompay_suma_y
          from d) x
 order by x.terminal, decode(x.vta_tiporeg, 'F8', 0, 1), x.vta_secuencia;
