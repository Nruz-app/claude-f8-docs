-- =====================================================================
-- FCDVT-285 - Paso 05: pruebas de SOLO LECTURA de
-- PKG_F8_EXPORTA_MASIVA_Z
-- xintec-nruz 30-11-2026
--
-- Lo mismo que exporta Form176 con cada combinacion de filtros. EDITAR el
-- local, el terminal y las fechas (elegir un local y fecha de la consulta 7
-- de 00_prechecks.sql). El package no aplica el tope de ayer ni el rango
-- maximo de 3 dias (los valida Form176): aqui se puede consultar cualquier
-- fecha.
-- Prueba de punta a punta con datos propios: carpeta pruebas/.
-- =====================================================================

prompt === 1. Encabezado (ESPERADO: 101 columnas, igual a PKG_F8_CARGA_MASIVA_Z.c_encabezado)
select PKG_F8_EXPORTA_MASIVA_Z.fn_encabezado encabezado from dual;

select length(PKG_F8_EXPORTA_MASIVA_Z.fn_encabezado) largo,
       length(PKG_F8_EXPORTA_MASIVA_Z.fn_encabezado)
         - length(replace(PKG_F8_EXPORTA_MASIVA_Z.fn_encabezado, ';')) + 1 campos
  from dual;

prompt === 2. Un local, todos los terminales, un dia (una fila por Z)
select rownum n, column_value linea
  from table(PKG_F8_EXPORTA_MASIVA_Z.fn_lineas(9001, 0,                -- EDITAR local
                                               to_date('12-11-2026', 'dd-mm-yyyy'),  -- EDITAR
                                               to_date('12-11-2026', 'dd-mm-yyyy'),
                                               null));

prompt === 3. Un local y un terminal (ESPERADO: la Z de ese terminal)
select rownum n, column_value linea
  from table(PKG_F8_EXPORTA_MASIVA_Z.fn_lineas(9001, 1,                -- EDITAR local, terminal
                                               to_date('12-11-2026', 'dd-mm-yyyy'),
                                               to_date('12-11-2026', 'dd-mm-yyyy'),
                                               null));

prompt === 4. Todos los locales, un dia (ESPERADO: el conteo de la consulta 7 de 00_prechecks)
select rownum n, column_value linea
  from table(PKG_F8_EXPORTA_MASIVA_Z.fn_lineas(0, 0,
                                               to_date('12-11-2026', 'dd-mm-yyyy'),   -- EDITAR
                                               to_date('12-11-2026', 'dd-mm-yyyy'),
                                               null));

prompt === 5. Filtro por grupo (usuarios de grupo con "TODOS LOS LOCALES"):
prompt     solo locales de VTA_LOCALES con vta_grupo = 0
select rownum n, column_value linea
  from table(PKG_F8_EXPORTA_MASIVA_Z.fn_lineas(0, 0,
                                               to_date('12-11-2026', 'dd-mm-yyyy'),   -- EDITAR
                                               to_date('12-11-2026', 'dd-mm-yyyy'),
                                               0));                                  -- EDITAR grupo

prompt === 6. Fecha fin anterior a la fecha inicio (ESPERADO: ORA-20004)
select column_value linea
  from table(PKG_F8_EXPORTA_MASIVA_Z.fn_lineas(9001, 0,
                                               to_date('13-11-2026', 'dd-mm-yyyy'),
                                               to_date('12-11-2026', 'dd-mm-yyyy'),
                                               null));

prompt === 7. Formato de cada linea: 101 campos, fechas dd-mm-yyyy, HORA HH:MM
prompt     (ESPERADO: 0 en las tres columnas)
with l as (
  select column_value linea
    from table(PKG_F8_EXPORTA_MASIVA_Z.fn_lineas(9001, 0,
                                                 to_date('12-11-2026', 'dd-mm-yyyy'),
                                                 to_date('12-11-2026', 'dd-mm-yyyy'),
                                                 null))
)
select sum(decode(length(linea) - length(replace(linea, ';')) + 1, 101, 0, 1)) campos_mal,
       sum(case when substr(linea, 1, 10) like '__-__-____' then 0 else 1 end) fecha_mal,
       sum(case when regexp_like(linea, ';([0-9]{2}:[0-9]{2});') then 0 else 1 end) hora_mal
  from l;

prompt === 8. Montos enteros: ninguna columna 10 a 101 con punto decimal
with l as (
  select column_value linea
    from table(PKG_F8_EXPORTA_MASIVA_Z.fn_lineas(9001, 0,
                                                 to_date('12-11-2026', 'dd-mm-yyyy'),
                                                 to_date('12-11-2026', 'dd-mm-yyyy'),
                                                 null))
)
select count(*) lineas_con_decimales
  from l
 where regexp_like(linea, ';-?[0-9]+\.[0-9]+');
