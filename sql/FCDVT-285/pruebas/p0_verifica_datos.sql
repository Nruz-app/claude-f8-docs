-- =====================================================================
-- FCDVT-285 - pruebas, p0: verificacion de SOLO LECTURA de los datos
-- xintec-nruz 30-11-2026
--
-- Ejecutar como el duenio de las tablas (test: INTRANETTS).
-- Elegir un dia y local de la consulta 7 de 00_prechecks.sql si el
-- ambiente cambio.
-- =====================================================================

prompt === 1. Cierres Z por fecha/local/terminal (elegir uno de estos dias)
select l.vta_fecha_venta fecha, l.vta_local, l.vta_terminal, count(*) z
  from VTA_LIBVTA l
 where l.vta_estado = 'A'
   and l.vta_tiporeg = 'F8'
   and l.vta_fecha_venta in (to_date('12-11-2026', 'dd-mm-yyyy'))
 group by l.vta_fecha_venta, l.vta_local, l.vta_terminal
 order by 1, 2, 3;

prompt === 2. Encabezado que deberia tener la linea 1 del CSV (101 columnas)
select PKG_F8_CARGA_MASIVA_Z.c_encabezado encabezado from dual;

prompt === 3. Lo que devuelve el package para el caso 12-11-2026 local 9001
select rownum n, column_value linea
  from table(PKG_F8_EXPORTA_MASIVA_Z.fn_lineas(9001, 0,          -- EDITAR local
                                               to_date('12-11-2026', 'dd-mm-yyyy'),
                                               to_date('12-11-2026', 'dd-mm-yyyy'),
                                               null));

prompt === 4. Lo mismo en columnas (FECHA, LOCAL, TERMINAL, HORA, TIPO_CARGA)
select regexp_substr(column_value, '[^;]+', 1, 1) fecha,
       regexp_substr(column_value, '[^;]+', 1, 2) local,
       regexp_substr(column_value, '[^;]+', 1, 3) terminal,
       regexp_substr(column_value, '[^;]+', 1, 4) hora,
       regexp_substr(column_value, '[^;]+', 1, 9) tipo_carga
  from table(PKG_F8_EXPORTA_MASIVA_Z.fn_lineas(9001, 0,
                                               to_date('12-11-2026', 'dd-mm-yyyy'),
                                               to_date('12-11-2026', 'dd-mm-yyyy'),
                                               null));

prompt === 5. Ultimas cargas masivas de Chile (para saber que ya esta grabado)
select *
  from (select * from VTA_CARGA_Z_LOG order by log_id desc)
 where rownum <= 20;
