-- =====================================================================
-- FCDVT-61 / FCDVT-62 (HU-16.1) - Veredicto: ECOMPAY en la Y (FACO)
-- es un error de APLICACION o de CARGA DE DATOS?
-- xintec-nruz 14-12-2026 - v1
--
-- SOLO LECTURA: solo SELECT / WITH. No crea ni modifica nada (no hay
-- objetos nuevos en la base, para poder correrlo igual en PRODUCCION).
-- Base: TEST (INTRANETTS) o PRODUCCION con un usuario de lectura.
-- Sin prefijo de esquema. Oracle 10.2 (sin LISTAGG, PIVOT ni FETCH
-- FIRST). Sin SET ni PROMPT: corre igual en DBeaver y en SQL*Plus.
-- Complementa 01_traza_ecompay_y.sql (R1 a R8): aqui va la conclusion.
--
-- Parametros: bloques "-- EDITAR" (no hay variables &).
--   PERIODO (V2, V3a, V3b): fdesde y fhasta, por fecha de venta. Tienen
--   que ser los mismos en los tres bloques.
--
-- Como decide:
--   1) La pantalla (Form3 para la Z y Form3Y para la Y) dibuja
--      VTA_FACOZZZ tal como esta: arma la consulta con VTA_PAINT_Z
--      (localiz FACO, Modulo2.bas llena_struct_z :1028) y lee las columnas
--      1..ifin, con ifin = filas de la paint (Form3Y.frm :1935,
--      Form3.frm :2397). La Y se lee con vta_tiporeg = 'Y' y
--      vta_secuencia = numero de Y (Form3Y ARMA_QUERY_Z :3921). No aplica
--      vta_signo. Si V1 dice que la columna REC_ECOMPAY no se alcanza a
--      leer -> APLICACION.
--   2) Si la pantalla la lee, la Y muestra 0 porque REC_ECOMPAY de la Y
--      esta en 0. Lo que define el tipo de error es QUIEN grabo esa Y:
--        INTERFAZ      la Y trae boletas / IVA (vino del POS)  -> DATA
--        CARGA_MASIVA  termstaty con la glosa de Form174       -> DATA
--                      (FCDVT-14: el archivo traia ECOMPAY en 0)
--        MANUAL_F8     patron de Form19Y (vta_tipof8 'N', boletas e IVA
--                      en 0). Form19Y solo graba las filas de la paint
--                      con pop_up 0 o 3 (Form19Y.frm :238 y :259): si el
--                      pop_up de ECOMPAY es otro -> APLICACION; si no,
--                      el usuario no lo ingreso -> OPERATIVO.
--   La prueba en pantalla esta en prueba_ecompay_s1/ (mismo exe, solo
--   cambian los datos): si la Y cargada CON ECOMPAY lo muestra en
--   Form3Y, el exe no es el problema.
--
-- Resultado de cada bloque: exportar a
--   docs/sql/FCDVT-61-ecompay-y-faco/resultados/<test|prod>_<aaaa-mm-dd>/V<n>.csv
-- Como leerlos: 00_LEEME.md (misma carpeta).
-- =====================================================================


-- ---------------------------------------------------------------------
-- V1. La pantalla alcanza a leer ECOMPAY? (paint FACO, una fila)
--     pantalla_lee_ecompay = SI si 6 + posicion <= n_filas (las 7
--     primeras columnas de la consulta son fijas, indices 0 a 6).
--     form19y_graba_ecompay = SI si el pop_up de ECOMPAY es 0 o 3.
--     ESPERADO en TEST (20-10-2026): n_filas 53, n_columnas 47,
--     filas_sin_columna 6, pantalla_lee_ecompay SI.
--     Si n_filas > ifin_necesario el exe pide mas columnas de las que
--     trae la consulta (error al abrir la pantalla): tambien APLICACION.
-- ---------------------------------------------------------------------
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
select pa.n_filas,
       pa.n_columnas,
       pa.n_filas - pa.n_columnas filas_sin_columna,
       pa.n_columnas + 6 ifin_necesario,
       pe.posicion posicion_ecompay,
       pa.glosa glosa_ecompay,
       pa.pop_up pop_up_ecompay,
       case
         when pa.filas_rec = 0 then 'NO_HAY_FILA'
         when 6 + pe.posicion <= pa.n_filas then 'SI'
         else 'NO'
       end pantalla_lee_ecompay,
       case
         when pa.filas_rec = 0 then 'NO_HAY_FILA'
         when pa.pop_up in (0, 3) then 'SI'
         else 'NO'
       end form19y_graba_ecompay
  from pa, pe;


-- ---------------------------------------------------------------------
-- V2. Terminal-dia FACO con ECOMPAY en la Z: suma de las Y, origen de
--     las Y y veredicto. Maximo 200 filas, primero las que no estan OK.
--     n_y_interfaz / n_y_manual / n_y_masiva: cuantas Y de cada origen.
--     veredicto:
--       OK                 la suma de ECOMPAY de las Y es igual a la Z.
--       DATA_INTERFAZ      alguna Y de la interfaz (POS) vino con ECOMPAY
--                          en 0: el monto se pierde ANTES de F8.
--       DATA_CARGA_MASIVA  alguna Y de Form174 (FCDVT-14) vino en 0: el
--                          archivo no traia ECOMPAY.
--       APP_FORM19Y        alguna Y manual en 0 y Form19Y no deja grabar
--                          ECOMPAY (pop_up distinto de 0 y 3).
--       OPERATIVO_MANUAL   alguna Y manual en 0 y Form19Y si lo permitia.
--       PARCIAL            todas las Y traen ECOMPAY pero no suman la Z.
--       SIN_Y              la Z tiene ECOMPAY y no hay ninguna Y.
--     El origen es una pista fuerte, no una prueba: confirmar un caso con
--     R4 y R5 de 01_traza_ecompay_y.sql.
-- ---------------------------------------------------------------------
with p as (select add_months(trunc(sysdate), -24) fdesde,   -- EDITAR
                  trunc(sysdate)                  fhasta    -- EDITAR
             from dual),
     pz as (select nvl(max(case when upper(trim(z.vta_cmp_asoc)) = 'REC_ECOMPAY'
                                then nvl(z.vta_pop_up, 0) end), -1) pop_up
              from vta_paint_z z
             where z.vta_localiz = 'FACO'),
     z as (select l.vta_fecha_venta fecha, l.vta_local loc, l.vta_terminal ter,
                  sum(nvl(r.rec_ecompay, 0)) ecompay_z
             from vta_facolibvta l, vta_facozzz r, p
            where l.vta_techkey = r.rec_techkey
              and l.vta_tiporeg = 'F8'
              and l.vta_estado = 'A'
              and l.vta_fecha_venta between p.fdesde and p.fhasta
            group by l.vta_fecha_venta, l.vta_local, l.vta_terminal
           having sum(nvl(r.rec_ecompay, 0)) <> 0),
     yd as (select l.vta_fecha_venta fecha, l.vta_local loc, l.vta_terminal ter,
                   nvl(r.rec_ecompay, 0) ecompay,
                   (select count(*)
                      from vta_facotermstaty t
                     where t.ter_fecha = l.vta_fecha_venta
                       and t.ter_local = l.vta_local
                       and t.ter_terminal = l.vta_terminal
                       and t.ter_cierrey = l.vta_secuencia
                       and t.ter_notas like 'CARGA MASIVA DE CIERRE Y%') n_masiva,
                   case
                     when nvl(l.vta_tipof8, 'N') = 'N'
                      and nvl(l.vta_numbol, 0) = 0 and nvl(l.vta_numfac, 0) = 0
                      and nvl(l.vta_moniva, 0) = 0 and nvl(l.vta_monbol_iva, 0) = 0
                      and nvl(l.vta_mmontobolper, 0) = 0 and nvl(l.vta_mnetotkt, 0) = 0
                     then 1 else 0
                   end ceros_f8
              from vta_facolibvta l, vta_facozzz r, z
             where l.vta_techkey = r.rec_techkey(+)
               and l.vta_tiporeg = 'Y'
               and l.vta_estado = 'A'
               and l.vta_fecha_venta = z.fecha
               and l.vta_local = z.loc
               and l.vta_terminal = z.ter),
     yo as (select yd.fecha, yd.loc, yd.ter, yd.ecompay,
                   case
                     when yd.n_masiva > 0 then 'CARGA_MASIVA'
                     when yd.ceros_f8 = 1 then 'MANUAL_F8'
                     else 'INTERFAZ'
                   end origen
              from yd),
     y as (select yo.fecha, yo.loc, yo.ter,
                  count(*) n_y,
                  sum(yo.ecompay) ecompay_y,
                  sum(case when yo.origen = 'INTERFAZ' then 1 else 0 end) n_y_interfaz,
                  sum(case when yo.origen = 'MANUAL_F8' then 1 else 0 end) n_y_manual,
                  sum(case when yo.origen = 'CARGA_MASIVA' then 1 else 0 end) n_y_masiva,
                  sum(case when yo.ecompay = 0 and yo.origen = 'INTERFAZ'
                           then 1 else 0 end) n_sin_interfaz,
                  sum(case when yo.ecompay = 0 and yo.origen = 'MANUAL_F8'
                           then 1 else 0 end) n_sin_manual,
                  sum(case when yo.ecompay = 0 and yo.origen = 'CARGA_MASIVA'
                           then 1 else 0 end) n_sin_masiva
             from yo
            group by yo.fecha, yo.loc, yo.ter),
     c as (select z.fecha, z.loc, z.ter, z.ecompay_z,
                  nvl(y.n_y, 0) n_y,
                  nvl(y.ecompay_y, 0) ecompay_y,
                  nvl(y.n_y_interfaz, 0) n_y_interfaz,
                  nvl(y.n_y_manual, 0) n_y_manual,
                  nvl(y.n_y_masiva, 0) n_y_masiva,
                  case
                    when y.n_y is null then 'SIN_Y'
                    when y.ecompay_y = z.ecompay_z then 'OK'
                    when y.n_sin_interfaz > 0 then 'DATA_INTERFAZ'
                    when y.n_sin_masiva > 0 then 'DATA_CARGA_MASIVA'
                    when y.n_sin_manual > 0 and pz.pop_up not in (0, 3) then 'APP_FORM19Y'
                    when y.n_sin_manual > 0 then 'OPERATIVO_MANUAL'
                    else 'PARCIAL'
                  end veredicto
             from z, y, pz
            where y.fecha(+) = z.fecha
              and y.loc(+) = z.loc
              and y.ter(+) = z.ter)
select *
  from (select to_char(c.fecha, 'yyyy-mm-dd') fecha_venta,
               c.loc vta_local,
               c.ter vta_terminal,
               c.ecompay_z,
               c.n_y,
               c.ecompay_y,
               c.ecompay_z - c.ecompay_y dif_z_menos_y,
               c.n_y_interfaz,
               c.n_y_manual,
               c.n_y_masiva,
               c.veredicto
          from c
         order by decode(c.veredicto, 'OK', 1, 0), c.fecha desc, c.loc, c.ter)
 where rownum <= 200;


-- ---------------------------------------------------------------------
-- V3a. Resumen de V2 por veredicto (todo el periodo, sin el tope de 200).
-- ---------------------------------------------------------------------
with p as (select add_months(trunc(sysdate), -24) fdesde,   -- EDITAR
                  trunc(sysdate)                  fhasta    -- EDITAR
             from dual),
     pz as (select nvl(max(case when upper(trim(z.vta_cmp_asoc)) = 'REC_ECOMPAY'
                                then nvl(z.vta_pop_up, 0) end), -1) pop_up
              from vta_paint_z z
             where z.vta_localiz = 'FACO'),
     z as (select l.vta_fecha_venta fecha, l.vta_local loc, l.vta_terminal ter,
                  sum(nvl(r.rec_ecompay, 0)) ecompay_z
             from vta_facolibvta l, vta_facozzz r, p
            where l.vta_techkey = r.rec_techkey
              and l.vta_tiporeg = 'F8'
              and l.vta_estado = 'A'
              and l.vta_fecha_venta between p.fdesde and p.fhasta
            group by l.vta_fecha_venta, l.vta_local, l.vta_terminal
           having sum(nvl(r.rec_ecompay, 0)) <> 0),
     yd as (select l.vta_fecha_venta fecha, l.vta_local loc, l.vta_terminal ter,
                   nvl(r.rec_ecompay, 0) ecompay,
                   (select count(*)
                      from vta_facotermstaty t
                     where t.ter_fecha = l.vta_fecha_venta
                       and t.ter_local = l.vta_local
                       and t.ter_terminal = l.vta_terminal
                       and t.ter_cierrey = l.vta_secuencia
                       and t.ter_notas like 'CARGA MASIVA DE CIERRE Y%') n_masiva,
                   case
                     when nvl(l.vta_tipof8, 'N') = 'N'
                      and nvl(l.vta_numbol, 0) = 0 and nvl(l.vta_numfac, 0) = 0
                      and nvl(l.vta_moniva, 0) = 0 and nvl(l.vta_monbol_iva, 0) = 0
                      and nvl(l.vta_mmontobolper, 0) = 0 and nvl(l.vta_mnetotkt, 0) = 0
                     then 1 else 0
                   end ceros_f8
              from vta_facolibvta l, vta_facozzz r, z
             where l.vta_techkey = r.rec_techkey(+)
               and l.vta_tiporeg = 'Y'
               and l.vta_estado = 'A'
               and l.vta_fecha_venta = z.fecha
               and l.vta_local = z.loc
               and l.vta_terminal = z.ter),
     yo as (select yd.fecha, yd.loc, yd.ter, yd.ecompay,
                   case
                     when yd.n_masiva > 0 then 'CARGA_MASIVA'
                     when yd.ceros_f8 = 1 then 'MANUAL_F8'
                     else 'INTERFAZ'
                   end origen
              from yd),
     y as (select yo.fecha, yo.loc, yo.ter,
                  count(*) n_y,
                  sum(yo.ecompay) ecompay_y,
                  sum(case when yo.ecompay = 0 and yo.origen = 'INTERFAZ'
                           then 1 else 0 end) n_sin_interfaz,
                  sum(case when yo.ecompay = 0 and yo.origen = 'MANUAL_F8'
                           then 1 else 0 end) n_sin_manual,
                  sum(case when yo.ecompay = 0 and yo.origen = 'CARGA_MASIVA'
                           then 1 else 0 end) n_sin_masiva
             from yo
            group by yo.fecha, yo.loc, yo.ter),
     c as (select z.fecha, z.loc, z.ter, z.ecompay_z,
                  nvl(y.ecompay_y, 0) ecompay_y,
                  case
                    when y.n_y is null then 'SIN_Y'
                    when y.ecompay_y = z.ecompay_z then 'OK'
                    when y.n_sin_interfaz > 0 then 'DATA_INTERFAZ'
                    when y.n_sin_masiva > 0 then 'DATA_CARGA_MASIVA'
                    when y.n_sin_manual > 0 and pz.pop_up not in (0, 3) then 'APP_FORM19Y'
                    when y.n_sin_manual > 0 then 'OPERATIVO_MANUAL'
                    else 'PARCIAL'
                  end veredicto
             from z, y, pz
            where y.fecha(+) = z.fecha
              and y.loc(+) = z.loc
              and y.ter(+) = z.ter)
select c.veredicto,
       count(*) terminal_dias,
       count(distinct c.loc) locales,
       sum(c.ecompay_z) ecompay_z,
       sum(c.ecompay_y) ecompay_y,
       to_char(min(c.fecha), 'yyyy-mm-dd') desde,
       to_char(max(c.fecha), 'yyyy-mm-dd') hasta
  from c
 group by c.veredicto
 order by c.veredicto;


-- ---------------------------------------------------------------------
-- V3b. CONCLUSION (una fila): junta V1 y V3a.
--   APLICACION     la pantalla no lee REC_ECOMPAY (V1), o la mayoria de
--                  los casos son Y manuales que Form19Y no deja completar.
--   CARGA_DE_DATA  las Y llegan sin ECOMPAY (interfaz o archivo de
--                  Form174) y el exe muestra lo que esta grabado.
--   OPERATIVO      Y manuales sin ECOMPAY aunque Form19Y lo permite.
--   SIN_PROBLEMA   en todos los casos la suma de las Y es igual a la Z.
--   SIN_CASOS      ninguna Z con ECOMPAY en el periodo: ampliarlo o
--                  correr el script en produccion.
--   REVISAR        solo casos PARCIAL o SIN_Y: ver V2 y R4 de 01.
-- ---------------------------------------------------------------------
with p as (select add_months(trunc(sysdate), -24) fdesde,   -- EDITAR
                  trunc(sysdate)                  fhasta    -- EDITAR
             from dual),
     pe as (select count(*) posicion
              from vta_paint_z a, vta_paint_z e
             where a.vta_localiz = 'FACO'
               and e.vta_localiz = 'FACO'
               and upper(trim(e.vta_cmp_asoc)) = 'REC_ECOMPAY'
               and a.vta_cmp_asoc is not null
               and a.vta_order_z <= e.vta_order_z),
     pa as (select count(*) n_filas,
                   nvl(sum(case when upper(trim(z.vta_cmp_asoc)) = 'REC_ECOMPAY'
                                then 1 else 0 end), 0) filas_rec,
                   nvl(max(case when upper(trim(z.vta_cmp_asoc)) = 'REC_ECOMPAY'
                                then nvl(z.vta_pop_up, 0) end), -1) pop_up
              from vta_paint_z z
             where z.vta_localiz = 'FACO'),
     v1 as (select pa.pop_up,
                   case
                     when pa.filas_rec = 0 then 'NO_HAY_FILA'
                     when 6 + pe.posicion <= pa.n_filas then 'SI'
                     else 'NO'
                   end se_lee
              from pa, pe),
     z as (select l.vta_fecha_venta fecha, l.vta_local loc, l.vta_terminal ter,
                  sum(nvl(r.rec_ecompay, 0)) ecompay_z
             from vta_facolibvta l, vta_facozzz r, p
            where l.vta_techkey = r.rec_techkey
              and l.vta_tiporeg = 'F8'
              and l.vta_estado = 'A'
              and l.vta_fecha_venta between p.fdesde and p.fhasta
            group by l.vta_fecha_venta, l.vta_local, l.vta_terminal
           having sum(nvl(r.rec_ecompay, 0)) <> 0),
     yd as (select l.vta_fecha_venta fecha, l.vta_local loc, l.vta_terminal ter,
                   nvl(r.rec_ecompay, 0) ecompay,
                   (select count(*)
                      from vta_facotermstaty t
                     where t.ter_fecha = l.vta_fecha_venta
                       and t.ter_local = l.vta_local
                       and t.ter_terminal = l.vta_terminal
                       and t.ter_cierrey = l.vta_secuencia
                       and t.ter_notas like 'CARGA MASIVA DE CIERRE Y%') n_masiva,
                   case
                     when nvl(l.vta_tipof8, 'N') = 'N'
                      and nvl(l.vta_numbol, 0) = 0 and nvl(l.vta_numfac, 0) = 0
                      and nvl(l.vta_moniva, 0) = 0 and nvl(l.vta_monbol_iva, 0) = 0
                      and nvl(l.vta_mmontobolper, 0) = 0 and nvl(l.vta_mnetotkt, 0) = 0
                     then 1 else 0
                   end ceros_f8
              from vta_facolibvta l, vta_facozzz r, z
             where l.vta_techkey = r.rec_techkey(+)
               and l.vta_tiporeg = 'Y'
               and l.vta_estado = 'A'
               and l.vta_fecha_venta = z.fecha
               and l.vta_local = z.loc
               and l.vta_terminal = z.ter),
     yo as (select yd.fecha, yd.loc, yd.ter, yd.ecompay,
                   case
                     when yd.n_masiva > 0 then 'CARGA_MASIVA'
                     when yd.ceros_f8 = 1 then 'MANUAL_F8'
                     else 'INTERFAZ'
                   end origen
              from yd),
     y as (select yo.fecha, yo.loc, yo.ter,
                  count(*) n_y,
                  sum(yo.ecompay) ecompay_y,
                  sum(case when yo.ecompay = 0 and yo.origen = 'INTERFAZ'
                           then 1 else 0 end) n_sin_interfaz,
                  sum(case when yo.ecompay = 0 and yo.origen = 'MANUAL_F8'
                           then 1 else 0 end) n_sin_manual,
                  sum(case when yo.ecompay = 0 and yo.origen = 'CARGA_MASIVA'
                           then 1 else 0 end) n_sin_masiva
             from yo
            group by yo.fecha, yo.loc, yo.ter),
     c as (select case
                    when y.n_y is null then 'SIN_Y'
                    when y.ecompay_y = z.ecompay_z then 'OK'
                    when y.n_sin_interfaz > 0 then 'DATA_INTERFAZ'
                    when y.n_sin_masiva > 0 then 'DATA_CARGA_MASIVA'
                    when y.n_sin_manual > 0 and v1.pop_up not in (0, 3) then 'APP_FORM19Y'
                    when y.n_sin_manual > 0 then 'OPERATIVO_MANUAL'
                    else 'PARCIAL'
                  end veredicto
             from z, y, v1
            where y.fecha(+) = z.fecha
              and y.loc(+) = z.loc
              and y.ter(+) = z.ter),
     k as (select count(*) n_casos,
                  nvl(sum(case when c.veredicto = 'OK' then 1 else 0 end), 0) n_ok,
                  nvl(sum(case when c.veredicto = 'DATA_INTERFAZ' then 1 else 0 end), 0) n_data_interfaz,
                  nvl(sum(case when c.veredicto = 'DATA_CARGA_MASIVA' then 1 else 0 end), 0) n_data_masiva,
                  nvl(sum(case when c.veredicto = 'APP_FORM19Y' then 1 else 0 end), 0) n_app_form19y,
                  nvl(sum(case when c.veredicto = 'OPERATIVO_MANUAL' then 1 else 0 end), 0) n_operativo,
                  nvl(sum(case when c.veredicto = 'PARCIAL' then 1 else 0 end), 0) n_parcial,
                  nvl(sum(case when c.veredicto = 'SIN_Y' then 1 else 0 end), 0) n_sin_y
             from c)
select v1.se_lee pantalla_lee_ecompay,
       v1.pop_up pop_up_ecompay,
       k.n_casos,
       k.n_ok,
       k.n_data_interfaz,
       k.n_data_masiva,
       k.n_app_form19y,
       k.n_operativo,
       k.n_parcial,
       k.n_sin_y,
       case
         when v1.se_lee <> 'SI'
           then 'APLICACION: la pantalla no lee REC_ECOMPAY (VTA_PAINT_Z FACO / ifin)'
         when k.n_casos = 0
           then 'SIN_CASOS: ninguna Z con ECOMPAY en el periodo; ampliarlo o correr en produccion'
         when k.n_casos = k.n_ok
           then 'SIN_PROBLEMA: en todos los terminal-dia la suma de las Y es igual a la Z'
         when k.n_app_form19y > k.n_data_interfaz + k.n_data_masiva
           then 'APLICACION: las Y manuales (Form19Y) no permiten grabar ECOMPAY'
         when k.n_data_interfaz + k.n_data_masiva > 0
           then 'CARGA_DE_DATA: las Y llegan sin ECOMPAY (interfaz o archivo); el exe muestra lo grabado'
         when k.n_operativo > 0
           then 'OPERATIVO: Y manuales sin ECOMPAY aunque Form19Y lo permite'
         else 'REVISAR: solo casos PARCIAL o SIN_Y; ver V2 y R4 de 01_traza_ecompay_y.sql'
       end conclusion
  from v1, k;
