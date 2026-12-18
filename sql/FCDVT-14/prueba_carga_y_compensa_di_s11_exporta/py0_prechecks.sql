-- =====================================================================
-- FCDVT-14 + FCDVT-259 + FSCC-12901 - Sesion 11 "carga masiva de Y,
-- exportar con Form176 y recargar el CSV" - py0: verificaciones de
-- SOLO LECTURA. xintec-nruz 17-12-2026
--
-- Sesion 11: fecha de venta 16-12-2026 (por confirmar libre en test con
-- este py0; ninguna otra sesion la usa), local 5, terminales 1 a 6, Y 1 en cada caja. Orden:
--   1) Form174 (Ingreso del YYY Masivo): Buscar + Cargar
--      carga_Y_compensa_v1.csv -> crea la Z y la Y 1 de las 6 cajas
--      (PKG_F8_GRABA_MASIVA_YZ_FACO REEMPLAZA lo que el terminal-dia
--      tenga);
--   2) Form176 (Exportar Cierres Y y Z): local 5, terminal 0, 16-12 al
--      16-12 -> carga_Y_compensa_16122026_16122026.csv (12 lineas: 6 Y
--      y 6 Z, PKG_F8_EXPORTA_MASIVA_YZ_FACO);
--   3) Form174: Buscar + Cargar el CSV EXPORTADO, sin modificarlo ->
--      reemplaza el mismo terminal-dia (ida y vuelta);
--   4) Form133 (Carga Manual de Sobres) en T1 a T6 -> evalua la DI
--      automatica (PKG_F8_COMPENSA_DI_CARGA, rango -1.000 a +20.000).
-- Sobres de prueba: 501161201/02 (T1), 502161201/02 (T2), 503161201/02
-- (T3), 504161201/02 (T4), 505161201/02 (T5) y 506161201/02 (T6), ver
-- LEEME.md.
-- Ejecutar conectado al usuario de test. Si las tablas no se ven sin
-- esquema:  alter session set current_schema = INTRANETTS;
-- Cada consulta indica su resultado ESPERADO.
-- =====================================================================
set pagesize 200 linesize 200 feedback off

-- 1. Objetos de los paquetes. ESPERADO: PKG_F8_CARGA_MASIVA_YZ_FACO y
--    PKG_F8_GRABA_MASIVA_YZ_FACO (FCDVT-14), PKG_F8_EXPORTA_MASIVA_YZ_FACO
--    (FCDVT-259) y PKG_F8_COMPENSA_DI_CARGA (FSCC-12901) en PACKAGE y
--    PACKAGE BODY VALID del duenio; sus tablas (VTA_FACOCARGA_YZ_DET/RES/LOG
--    con sus secuencias, VTA_FACOLOG_COMPENSA_DI con la suya).
--    PKG_F8_CIERRE_AUTO y PKG_F8_COMPENSA_DI_AUTO NO deben aparecer.
--    Con el usuario de aplicacion el PACKAGE BODY no aparece con este
--    select: la consulta 1b confirma que existe (si falta, da ORA-04067).
--    Un SYNONYM INVALID del usuario de aplicacion es normal.
select owner, object_name, object_type, status
  from all_objects
 where object_name in ('PKG_F8_CARGA_MASIVA_YZ_FACO', 'PKG_F8_GRABA_MASIVA_YZ_FACO',
                       'PKG_F8_EXPORTA_MASIVA_YZ_FACO', 'PKG_F8_COMPENSA_DI_CARGA',
                       'VTA_FACOCARGA_YZ_DET', 'VTA_FACOCARGA_YZ_RES',
                       'VTA_FACOCARGA_YZ_LOG', 'SEQ_VTA_FACOCARGA_YZ',
                       'SEQ_VTA_FACOCARGA_YZ_LOG',
                       'VTA_FACOLOG_COMPENSA_DI', 'SEQ_VTA_FACOLOG_COMPENSA_DI',
                       'PKG_F8_CIERRE_AUTO', 'PKG_F8_COMPENSA_DI_AUTO')
 order by owner, object_name, object_type;

-- 1b. Bodies sin ORA-04067. ESPERADO: fn_dif_real devuelve nulo o 0 (la
--     caja 5/1 del 16-12-2026 esta vacia) y fn_lineas del export no
--     devuelve filas.
select PKG_F8_COMPENSA_DI_CARGA.fn_dif_real('FACO', to_date('20261216','yyyymmdd'), 5, 1, 1) dr
  from dual;

select count(*) lineas_export
  from table(PKG_F8_EXPORTA_MASIVA_YZ_FACO.fn_lineas(5, 0, to_date('20261216','yyyymmdd'),
                                                         to_date('20261216','yyyymmdd')));

-- 1c. Encabezado del export vs el de la carga masiva. ESPERADO:
--     'Comparacion: IGUAL | largo 760' (56 columnas): el CSV exportado es
--     la MISMA plantilla, y por eso el Buscar de Form174 lo vuelve a
--     cargar sin cambios. (c_encabezado es una constante del package: no
--     se puede consultar desde SQL, va en bloque PL/SQL.)
set serveroutput on
declare
  v_cmp   varchar2(10);
  v_largo number;
begin
  v_largo := length(PKG_F8_EXPORTA_MASIVA_YZ_FACO.fn_encabezado);
  if PKG_F8_EXPORTA_MASIVA_YZ_FACO.fn_encabezado = PKG_F8_CARGA_MASIVA_YZ_FACO.c_encabezado then
    v_cmp := 'IGUAL';
  else
    v_cmp := 'DISTINTO';
  end if;
  dbms_output.put_line('Comparacion: ' || v_cmp || ' | largo ' || v_largo);
end;
/
set serveroutput off

-- 2. Parametros 1502. ESPERADO: CA_DECIMAL 0, CA_DI_ACTIVO S, CA_DI_MAX
--    20000, CA_DI_MIN -1000 (los CD_ son del cron de cierre diario: no
--    ejecutarlo sobre el 16-12-2026 durante la prueba).
select trim(vta_ccodigo) codigo, '[' || vta_xglosa || ']' glosa
  from VTA_FACOPARAM where vta_ccodtipo = 1502 order by 1;

-- 3. Permisos 460 (carga masiva, FCDVT-14) y 461 (exportar, FCDVT-259).
--    ESPERADO: las filas 460 y 461 del MenuPrincipal (VTA_FACOMENU) y las
--    filas por perfil (10 y 11 en test) en VTA_FACORELPERMEN. El usuario de
--    prueba debe ver "Ingreso del YYY Masivo" y "Exportar Cierres Y y Z" en
--    el boton Y: si no, falta la fila de su perfil (o el exe no trae las
--    ramas 460/461 de MDIForm1). Misma union que SubBuscarOpcionMenu.
select p.per_codigo, p.mnu_codigo, m.mnu_descripcion, p.rel_estado
  from VTA_FACORELPERMEN p, VTA_FACOMENU m
 where p.mnu_codigo = m.mnu_codigo
   and m.mnu_tipomenu = 'MenuPrincipal'
   and p.mnu_codigo in (15, 460, 461)
 order by p.per_codigo, p.mnu_codigo;

-- 4. Cargas previas del dia en las tablas de carga masiva. ESPERADO:
--    sin filas (si hay, la prueba ya se ejecuto: usar py9_limpiar.sql).
select res_carga, to_char(res_fecha, 'dd-mm-yyyy') fecha, res_local, res_terminal,
       res_cant_y, res_total_y, res_cant_z, res_total_z, res_lin_error,
       res_estado, res_mensaje, res_usuario
  from VTA_FACOCARGA_YZ_RES
 where res_fecha = to_date('20261216','yyyymmdd')
   and res_local in (5)
 order by res_carga, res_terminal;

-- 5. Y ya existentes del dia en las 6 cajas. ESPERADO: sin filas.
--    Cargar REEMPLAZA: si hay una Y, se pierde (con su termstaty) y la
--    nueva queda con la numeracion del CSV.
select 'TERMSTATY' origen, y.ter_local local, y.ter_terminal terminal, y.ter_cierrey y,
       to_char(y.ter_estado) estado, y.ter_notas detalle
  from vta_FACOtermstaty y
 where y.ter_fecha = to_date('20261216','yyyymmdd')
   and y.ter_local = 5 and y.ter_terminal in (1, 2, 3, 4, 5, 6)
 union all
 select 'LIBVTA_Y', l.vta_local, l.vta_terminal, l.vta_secuencia, l.vta_estado,
        'techkey ' || l.vta_techkey
  from vta_FACOlibvta l
 where l.vta_tiporeg = 'Y' and l.vta_fecha_venta = to_date('20261216','yyyymmdd')
   and l.vta_local = 5 and l.vta_terminal in (1, 2, 3, 4, 5, 6)
 order by 1, 2, 3, 4;

-- 6. Estado de la Z (termstat) de las 6 cajas. ESPERADO: sin filas con
--    ter_estado 1 o 2 (Cargar rechaza el grupo; una precreada en -1 esta
--    bien: se conserva y no se borra al limpiar).
select ter_local, ter_terminal, ter_estado, ter_notas
  from vta_FACOtermstat
 where ter_fecha = to_date('20261216','yyyymmdd')
   and ter_local = 5 and ter_terminal in (1, 2, 3, 4, 5, 6);

-- 7. Sobres de la prueba ya cargados (Form133 compara numero + fecha de
--    venta y salta los que existen) y otros sobres F8 de las cajas ese
--    dia (se sumarian a la DR). ESPERADO: sin filas en las dos consultas.
select prv_local, prv_terminal, prv_sobre, prv_montosobre, prv_cierrey
  from vta_FACOprd
 where prv_fechavta = to_date('20261216','yyyymmdd')
   and prv_sobre in (501161201, 501161202, 502161201, 502161202,
                     503161201, 503161202, 504161201, 504161202,
                     505161201, 505161202, 506161201, 506161202);

select prv_local, prv_terminal, count(*) sobres, sum(prv_montosobre + nvl(prv_montodif, 0)) monto
  from vta_FACOprd
 where prv_fechavta = to_date('20261216','yyyymmdd')
   and prv_local = 5 and prv_terminal in (1, 2, 3, 4, 5, 6)
   and prv_tiporec = 'F8'
 group by prv_local, prv_terminal;

-- 8. Terminales vigentes y su tipo. ESPERADO: 6 filas (1 a 6 del local
--    5), local en estado V y ter_tipo 0 (2 = Autopago, 1 = POS Mobile).
--    Si alguna no sale o no es tipo 0, reemplazarla con la consulta 11 en
--    el CSV, los Excel, el resumen y los scripts.
select t.ter_local, l.vta_alias, l.vta_estado_local, t.ter_terminal,
       nvl(t.ter_tipo, 0) ter_tipo, t.ter_fechabaja
  from vta_FACOterminales t, vta_FACOlocales l
 where l.vta_cod_local = t.ter_local
   and t.ter_local = 5 and t.ter_terminal in (1, 2, 3, 4, 5, 6)
   and (t.ter_fechabaja >= to_date('20261216','yyyymmdd') or t.ter_fechabaja is null)
 order by t.ter_terminal;

-- 9. Movimientos ya registrados en las cajas (DI, compensaciones, cartas
--    aviso) que cambiarian la DR esperada. ESPERADO: sin filas.
select 'MOVDET' fuente, mov_local local, mov_terminal terminal, mov_tipomov tipo,
       count(*) filas, sum(mov_monto) monto
  from vta_FACOmovdet
 where mov_fecha = to_date('20261216','yyyymmdd')
   and mov_local = 5 and mov_terminal in (1, 2, 3, 4, 5, 6)
 group by mov_local, mov_terminal, mov_tipomov
 union all
 select 'CARTAAVISO', mov_local, mov_terminal, mov_tipomov, count(*), sum(mov_monto)
  from vta_FACOcartaaviso
 where mov_fecha = to_date('20261216','yyyymmdd')
   and mov_local = 5 and mov_terminal in (1, 2, 3, 4, 5, 6)
 group by mov_local, mov_terminal, mov_tipomov
 union all
 select 'TARJETAS 2000-2999', vta_local, vta_terminal, null, count(*), sum(vta_monto_inf)
  from vta_FACOtarj
 where vta_fecha = to_date('20261216','yyyymmdd')
   and vta_local = 5 and vta_terminal in (1, 2, 3, 4, 5, 6)
   and vta_cod_tarj between 2000 and 2999
 group by vta_local, vta_terminal
 union all
 select 'USD recmex 305', mex_local, mex_terminal, null, count(*), sum(mex_monto)
  from vta_FACOrecmex
 where mex_fecha = to_date('20261216','yyyymmdd')
   and mex_local = 5 and mex_terminal in (1, 2, 3, 4, 5, 6)
   and id_mdareg = 305
 group by mex_local, mex_terminal;

-- 10. Log de la DI del dia en el local 5. ESPERADO: sin filas (si hay,
--     la prueba ya se ejecuto: usar py9_limpiar.sql).
select log_id, log_local, log_terminal, log_cierrey, log_resultado, log_fechahora
  from VTA_FACOLOG_COMPENSA_DI
 where log_fecha_vta = to_date('20261216','yyyymmdd')
   and log_local = 5
 order by log_id;

-- 11. Terminales libres del local 5 el 16-12-2026 (por si hay que
--     reemplazar alguna): vigentes, tipo 0, sin Y, sin Z cerrada, sin
--     sobres F8 y sin movimientos ese dia. ESPERADO: 1 a 6 entre las
--     primeras (7 a 12 tambien estan libres en test).
select t.ter_terminal
  from vta_FACOterminales t
 where t.ter_local = 5
   and nvl(t.ter_tipo, 0) = 0
   and (t.ter_fechabaja >= to_date('20261216','yyyymmdd') or t.ter_fechabaja is null)
   and not exists (select 1 from vta_FACOtermstaty y
                    where y.ter_fecha = to_date('20261216','yyyymmdd')
                      and y.ter_local = t.ter_local and y.ter_terminal = t.ter_terminal)
   and not exists (select 1 from vta_FACOtermstat z
                    where z.ter_fecha = to_date('20261216','yyyymmdd')
                      and z.ter_local = t.ter_local and z.ter_terminal = t.ter_terminal
                      and z.ter_estado in (1, 2))
   and not exists (select 1 from vta_FACOprd p
                    where p.prv_fechavta = to_date('20261216','yyyymmdd')
                      and p.prv_local = t.ter_local and p.prv_terminal = t.ter_terminal)
   and not exists (select 1 from vta_FACOmovdet m
                    where m.mov_fecha = to_date('20261216','yyyymmdd')
                      and m.mov_local = t.ter_local and m.mov_terminal = t.ter_terminal)
   and not exists (select 1 from vta_FACOlibvta l
                    where l.vta_fecha_venta = to_date('20261216','yyyymmdd')
                      and l.vta_local = t.ter_local and l.vta_terminal = t.ter_terminal)
 order by t.ter_terminal;

-- 12. Lo que exportaria Form176 antes de empezar (local 5, terminal 0,
--     16-12-2026). ESPERADO: sin filas. Si devuelve cierres, la fecha no
--     esta limpia: la recarga (paso 6 del LEEME) los reemplazaria.
select rownum n, column_value linea
  from table(PKG_F8_EXPORTA_MASIVA_YZ_FACO.fn_lineas(5, 0, to_date('20261216','yyyymmdd'),
                                                         to_date('20261216','yyyymmdd')));
