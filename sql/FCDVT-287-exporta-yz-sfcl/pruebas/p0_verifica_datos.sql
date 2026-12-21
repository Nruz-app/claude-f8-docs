-- =====================================================================
-- FCDVT-287 - pruebas, p0: verificacion de SOLO LECTURA de los datos
-- xintec-nruz 30-11-2026
--
-- Ejecutar como el duenio de las tablas (test: INTRANETTS).
-- Los datos de las fechas de ejemplo son los de las pruebas de FCDVT-10;
-- si el ambiente cambio, usar las fechas de la consulta 7 de 00_prechecks.
-- =====================================================================

prompt === 1. Cierres por fecha/local/terminal (elegir uno de estos dias)
select l.vta_fecha_venta fecha, l.vta_local, l.vta_terminal,
       sum(decode(l.vta_tiporeg, 'F8', 1, 0)) z,
       sum(decode(l.vta_tiporeg, 'Y', 1, 0)) y
  from VTA_SFCLLIBVTA l
 where l.vta_estado = 'A'
   and l.vta_tiporeg in ('F8', 'Y')
   and l.vta_fecha_venta in (to_date('21-11-2026', 'dd-mm-yyyy'),
                             to_date('24-11-2026', 'dd-mm-yyyy'))
 group by l.vta_fecha_venta, l.vta_local, l.vta_terminal
 order by 1, 2, 3;

prompt === 2. Encabezado que deberia tener la linea 1 del CSV (74 columnas)
select PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado encabezado from dual;

prompt === 3. Lo que devuelve el package para el caso 24-11-2026 local 116
prompt     (ESPERADO: 10 lineas: 2 Z y 8 Y; por terminal Z primero)
select rownum n, column_value linea
  from table(PKG_F8_EXPORTA_MASIVA_YZ_SFCL.fn_lineas(116, 0,
                                                    to_date('24-11-2026', 'dd-mm-yyyy'),
                                                    to_date('24-11-2026', 'dd-mm-yyyy'),
                                                    null));

prompt === 4. Lo mismo en columnas (FECHA, LOCAL, TERMINAL, NRO_Y, HORA, TIPO)
select regexp_substr(column_value, '[^;]+', 1, 1) fecha,
       regexp_substr(column_value, '[^;]+', 1, 2) local,
       regexp_substr(column_value, '[^;]+', 1, 3) terminal,
       regexp_substr(column_value, '[^;]+', 1, 4) nro_y,
       regexp_substr(column_value, '[^;]+', 1, 5) hora,
       regexp_substr(column_value, '[^;]+', 1, 10) tipo
  from table(PKG_F8_EXPORTA_MASIVA_YZ_SFCL.fn_lineas(116, 0,
                                                    to_date('24-11-2026', 'dd-mm-yyyy'),
                                                    to_date('24-11-2026', 'dd-mm-yyyy'),
                                                    null));

prompt === 5. Ultimas cargas masivas de SFCL (para saber que ya esta grabado)
select *
  from (select *
          from VTA_SFCLCARGA_YZ_LOG
         order by log_id desc)
 where rownum <= 20;
