-- =====================================================================
-- FCDVT-285 / FCDVT-1 - Revision "columna faltante" carga/exportacion Z CHI
-- xintec-nruz 10-12-2026
--
-- SOLO LECTURA. Solo SELECT. Ejecutar en TEST (INTRANETTS) y, si se tiene
-- acceso de lectura, en PRODUCCION. Sin prefijo de esquema: conectarse como
-- el dueno de las tablas VTA_* (o anteponer el esquema a mano).
-- Compatible con Oracle 10.2 (sin LISTAGG).
--
-- Contexto y preguntas: REVISION_COLUMNA_FALTANTE_Z_CHI.md (misma carpeta).
-- Cada bloque R<n> responde una pregunta (P<n>) de ese documento.
-- Pegar el resultado de cada bloque en la seccion 6 del documento.
-- =====================================================================

-- R1 (P1). VTA_PAINT_Z completa de Falabella Chile (la pantalla Z / Form19).
--     Comparar contra sql/FCDVT-1-carga-masiva-z-chi/pruebas_cargar/paint_z_chi.csv (110 filas,
--     92 con pop_up 0). Esperado en TEST: igual al csv.
select z.vta_order_z, z.vtaglosa_z, z.vta_cmp_asoc,
       nvl(z.vta_pop_up, 0) pop_up, z.vta_validadorzzz, z.vta_signo
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
 order by z.vta_order_z;

-- R1b (P1). Resumen por pop_up (esperado TEST: 0=92, 1=9, 3=9).
select nvl(z.vta_pop_up, 0) pop_up, count(*) cant
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
 group by nvl(z.vta_pop_up, 0)
 order by 1;

-- R2 (P2). Conceptos KIOSCO / ECOMPAY / MISCELANEO en cualquier localizacion
--     (para ver si otro pais ya los tiene y con que columna).
select z.vta_localiz, z.vta_order_z, z.vtaglosa_z, z.vta_cmp_asoc,
       nvl(z.vta_pop_up, 0) pop_up, z.vta_validadorzzz
  from vta_paint_z z
 where upper(z.vtaglosa_z) like '%KIOSCO%'
    or upper(z.vtaglosa_z) like '%ECOM%'
    or upper(z.vta_cmp_asoc) like '%MISCEL%'
    or upper(z.vta_cmp_asoc) like '%KIOSCO%'
    or upper(z.vta_cmp_asoc) like '%ECOM%'
 order by z.vta_localiz, z.vta_order_z;

-- R3 (P2). vta_cmp_asoc duplicado en CHI (esperado: 0 filas).
select upper(trim(z.vta_cmp_asoc)) col, count(*) veces
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
   and z.vta_cmp_asoc is not null
 group by upper(trim(z.vta_cmp_asoc))
having count(*) > 1;

-- R4 (P3). Columnas de VTA_ZZZ relacionadas (en el clon de test existen
--     REC_MTOTMISCELANEO, REC_PAGOKIOSCO, REC_REVPAGOKIOSCO, REC_ECOM,
--     REC_MTOTPAGOBANCO). Ver si existen en este ambiente y su comentario.
select c.column_name, c.data_type, c.data_precision, c.data_scale,
       c.data_default, m.comments
  from user_tab_columns c, user_col_comments m
 where c.table_name = 'VTA_ZZZ'
   and m.table_name (+) = c.table_name
   and m.column_name (+) = c.column_name
   and (c.column_name like '%MISCEL%' or c.column_name like '%KIOSCO%'
        or c.column_name like '%ECOM%' or c.column_name like '%PAGOBANCO%')
 order by c.column_name;

-- R5 (P4). Uso real de esas columnas en Z de Chile (ultimos 120 dias).
--     Si REC_PAGOKIOSCO / REC_REVPAGOKIOSCO / REC_MTOTMISCELANEO tienen
--     montos <> 0, algun proceso (interfaz POS) las llena y la carga masiva
--     no las puede informar.
select count(*) z_total,
       sum(case when nvl(z.rec_mtotmiscelaneo, 0) <> 0 then 1 else 0 end) z_miscelaneo,
       sum(nvl(z.rec_mtotmiscelaneo, 0)) monto_miscelaneo,
       sum(case when nvl(z.rec_pagokiosco, 0) <> 0 then 1 else 0 end) z_pagokiosco,
       sum(nvl(z.rec_pagokiosco, 0)) monto_pagokiosco,
       sum(case when nvl(z.rec_revpagokiosco, 0) <> 0 then 1 else 0 end) z_revpagokiosco,
       sum(nvl(z.rec_revpagokiosco, 0)) monto_revpagokiosco,
       sum(case when nvl(z.rec_mtotpagobanco, 0) <> 0 then 1 else 0 end) z_pagobanco,
       sum(nvl(z.rec_mtotpagobanco, 0)) monto_pagobanco,
       sum(case when nvl(z.rec_ecom, 0) <> 0 then 1 else 0 end) z_ecom,
       sum(nvl(z.rec_ecom, 0)) monto_ecom
  from vta_libvta l, vta_zzz z
 where z.rec_techkey = l.vta_techkey
   and l.vta_tiporeg = 'F8'
   and l.vta_estado = 'A'
   and l.vta_fecha_venta >= trunc(sysdate) - 120;

-- R5b (P4). Mismo uso por mes (para ver desde cuando se llenan).
select to_char(l.vta_fecha_venta, 'yyyy-mm') mes, count(*) z_total,
       sum(case when nvl(z.rec_mtotmiscelaneo, 0) <> 0 then 1 else 0 end) z_miscelaneo,
       sum(case when nvl(z.rec_pagokiosco, 0) <> 0 then 1 else 0 end) z_pagokiosco,
       sum(case when nvl(z.rec_revpagokiosco, 0) <> 0 then 1 else 0 end) z_revpagokiosco
  from vta_libvta l, vta_zzz z
 where z.rec_techkey = l.vta_techkey
   and l.vta_tiporeg = 'F8'
   and l.vta_estado = 'A'
   and l.vta_fecha_venta >= add_months(trunc(sysdate, 'mm'), -12)
 group by to_char(l.vta_fecha_venta, 'yyyy-mm')
 order by 1;

-- R6 (P5). Codigo PL/SQL que usa esas columnas (triggers, packages, vistas).
select s.type, s.name, s.line, trim(s.text) text
  from user_source s
 where upper(s.text) like '%REC_MTOTMISCELANEO%'
    or upper(s.text) like '%PAGOKIOSCO%'
 order by s.type, s.name, s.line;

select v.view_name
  from user_views v
 where v.view_name in (select d.name from user_dependencies d
                        where d.referenced_name = 'VTA_ZZZ' and d.type = 'VIEW');

-- R7 (P6). Encabezado instalado vs conceptos editables de VTA_PAINT_Z.
--     Esperado: 0 filas en las dos consultas.
--     a) conceptos pop_up 0 que NO estan en el encabezado del CSV:
select z.vta_order_z, z.vtaglosa_z, z.vta_cmp_asoc
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
   and nvl(z.vta_pop_up, 0) = 0
   and z.vta_cmp_asoc is not null
   and instr(';' || upper(PKG_F8_CARGA_MASIVA_Z.fn_encabezado('CHI')) || ';',
             ';' || upper(trim(z.vta_cmp_asoc)) || ';') = 0
 order by z.vta_order_z;

--     b) encabezado del CSV vs exportacion (esperado: 1 fila con IGUAL = S):
select case when upper(PKG_F8_CARGA_MASIVA_Z.fn_encabezado('CHI'))
                 = upper(PKG_F8_EXPORTA_MASIVA_Z.fn_encabezado) then 'S' else 'N' end igual,
       length(PKG_F8_CARGA_MASIVA_Z.fn_encabezado('CHI'))
         - length(replace(PKG_F8_CARGA_MASIVA_Z.fn_encabezado('CHI'), ';')) + 1 campos
  from dual;

-- R8 (P7). Formulas de cuadratura CHI (vta_validadorzzz). Si se agrega un
--     concepto hay que saber en que grupo (x1..x7) entra.
select z.vta_validadorzzz, z.vta_signo, z.vta_order_z, z.vtaglosa_z, z.vta_cmp_asoc,
       nvl(z.vta_pop_up, 0) pop_up
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
   and z.vta_validadorzzz is not null
 order by z.vta_validadorzzz, z.vta_order_z;

-- R9 (P3). Ultimo DDL de VTA_ZZZ y VTA_PAINT_Z (pista de cuando se agregaron
--     REC_PAGOKIOSCO / REC_REVPAGOKIOSCO).
select o.object_name, o.object_type, o.created, o.last_ddl_time
  from user_objects o
 where o.object_name in ('VTA_ZZZ', 'VTA_PAINT_Z', 'VTA_CARGA_Z_DET',
                         'PKG_F8_CARGA_MASIVA_Z', 'PKG_F8_GRABA_MASIVA_Z',
                         'PKG_F8_EXPORTA_MASIVA_Z', 'TRG_VTA_ZZZ_I', 'TRG_VTA_ZZZ_U')
 order by o.object_name, o.object_type;

-- R10 (P6). Columnas de la tabla de detalle de la carga (una por concepto).
--     Si se agrega una columna al CSV, tambien hay que agregarla aqui.
select c.column_id, c.column_name, c.data_type
  from user_tab_columns c
 where c.table_name = 'VTA_CARGA_Z_DET'
 order by c.column_id;
