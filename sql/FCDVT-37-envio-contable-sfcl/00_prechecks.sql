-- ============================================================================
-- FCDVT-37 - Paso 00: prechecks de SOLO LECTURA (Tottus Chile, SFCL)
-- Objeto : PKG_F8_INT_SAP.PRC_INS_SEL_DOC_CONTAB7, operacion 1 Vendedor/Cajero
--          (VC), estado POR ENVIAR. Tablas VTA_SFCLDIFVEND y SAP_ENVIADOS2.
-- Exe    : Form159 (Envio Contable). cargarTabla llama a
--          pkg_f8_int_sap.prc_ins_sel_doc_contab7 cuando Flg_Pais$ = "SFCL".
--          El exe no cambia.
-- Correrlo en CADA ambiente (test y produccion) antes de instalar.
-- No modifica nada: solo SELECT y consultas de catalogo.
-- Q3 y Q4 tienen un bloque -- EDITAR con el rango de fechas de venta.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

prompt === Q1. PKG_F8_INT_SAP: el body del ambiente es igual al del clon? ========
prompt -- Clon: docs/ddl/desa_2026-10-26 (INTRANETDE). 3551 lineas, 157289-157293 --
prompt -- caracteres, y 6 lineas de referencia en su lugar.                       --
prompt -- IGUAL    -> se puede instalar con INSTALAR.sql (01_pkg_f8_int_sap_body). --
prompt -- DISTINTO -> NO usar el 01: aplicar 01_parche_contab7_vc.diff sobre el    --
prompt --             body de ESTE ambiente (ver 00_LEEME.md).                    --
prompt -- YA_FCDVT37 > 0 -> el cambio ya esta instalado.                          --

select case
         when q.ya_fcdvt37 > 0 then 'YA TIENE FCDVT-37'
         when q.lineas = 3551
          and q.largo between 157289 and 157293
          and q.marcas = 6 then 'IGUAL AL CLON: usar INSTALAR.sql'
         else 'DISTINTO AL CLON: aplicar 01_parche_contab7_vc.diff a mano'
       end as veredicto,
       q.lineas, q.largo, q.marcas, q.ya_fcdvt37
  from (select count(*) as lineas,
               sum(length(s.text)) as largo,
               sum(case
                     when s.line = 1514 and s.text like '%FUNCTION PRC_INS_SEL_DOC_CONTAB7(%' then 1
                     when s.line = 1907 and s.text like '%IF (ID_OPERACION = 1) THEN%' then 1
                     when s.line = 1934 and s.text like '%COM-VC-%d.ven_rut AS NUMERO_PAQUETE%' then 1
                     when s.line = 1954 and s.text like '%COMPENSACION-VC-%d.ven_rut AS DESCRIPCION%' then 1
                     when s.line = 1972 and s.text like '%group by d.ven_rut,d.ven_local,d.ven_fecha%' then 1
                     when s.line = 2706 and s.text like '%END PRC_INS_SEL_DOC_CONTAB7;%' then 1
                     else 0
                   end) as marcas,
               sum(case when s.text like '%FCDVT-37%' then 1 else 0 end) as ya_fcdvt37
          from user_source s
         where s.name = 'PKG_F8_INT_SAP'
           and s.type = 'PACKAGE BODY') q;

prompt === Q1b. Lineas de referencia (para comparar a ojo si Q1 da DISTINTO) =====
prompt -- En produccion hay que encontrar estas 3 lineas de la operacion 1 / POR  --
prompt -- ENVIAR de PRC_INS_SEL_DOC_CONTAB7 (pueden estar en otro numero).        --

select s.line, s.text
  from user_source s
 where s.name = 'PKG_F8_INT_SAP'
   and s.type = 'PACKAGE BODY'
   and (s.line in (1514, 1907, 1934, 1954, 1972, 2706)
        or s.text like '%d.ven_rut AS NUMERO_PAQUETE%'
        or s.text like '%d.ven_rut AS DESCRIPCION%'
        or s.text like '%group by d.ven_rut,d.ven_local,d.ven_fecha%')
 order by s.line;

prompt === Q1c. PRC_INS_SEL_DOC_CONTAB7 de la spec (no cambia) ===================
prompt -- Esperado: 7 parametros (ID_LOCAL, ID_OPERACION, ESTADO, TIPO_FECHA,     --
prompt -- FECHA_DESDE, FECHA_HASTA, ID_ALEATORIO), como los manda Form159.         --

select a.position, a.argument_name, a.data_type, a.in_out
  from user_arguments a
 where a.package_name = 'PKG_F8_INT_SAP'
   and a.object_name = 'PRC_INS_SEL_DOC_CONTAB7'
 order by a.position;

prompt === Q2. Paquetes VC de Tottus en SAP_ENVIADOS2, por formato y estado ======
prompt -- POR CAJERO = COM-VC-<fecha>-<local>-<rut> (antes de FCDVT-37).          --
prompt -- POR DIA Y LOCAL = COM-VC-<fecha>-<local> (con FCDVT-37). Antes de        --
prompt -- instalar no deberia haber ninguno POR DIA Y LOCAL.                       --
prompt -- Los CON ERROR EN SAP por cajero quedan como estan (ver 00_LEEME.md,      --
prompt -- reenvio).                                                               --

select q.formato, q.a_estado, count(*) as paquetes, sum(q.n_monto) as monto,
       min(q.d_fecha_venta) as fecha_venta_desde,
       max(q.d_fecha_venta) as fecha_venta_hasta
  from (select case length(e.a_numero_paquete)
                    - length(replace(e.a_numero_paquete, '-', ''))
                 when 4 then 'POR CAJERO'
                 when 3 then 'POR DIA Y LOCAL'
                 else 'OTRO'
               end as formato,
               e.a_estado, e.n_monto, e.d_fecha_venta
          from sap_enviados2 e
         where e.a_movimiento = 'VC'
           and e.a_numero_paquete like 'COM-VC-%') q
 group by q.formato, q.a_estado
 order by q.formato, q.a_estado;

prompt === Q3. Dias y locales enviados a medias (transicion) =====================
prompt -- Algunos cajeros del dia ya salieron por cajero y otros no. Con           --
prompt -- FCDVT-37 esos dias salen en un paquete agrupado SOLO con lo pendiente.   --
prompt -- Informativo.                                                            --

with p as (
  -- EDITAR: rango de fechas de venta a revisar
  select date '2026-07-01' as desde,
         date '2026-07-31' as hasta
    from dual
), c as (
  select d.ven_fecha, d.ven_local, d.ven_rut, sum(d.ven_monto) as monto,
         'COM-VC-' || to_char(d.ven_fecha, 'YYYYMMDD') || '-' || d.ven_local
           || '-' || d.ven_rut as paq_cajero
    from vta_sfcldifvend d, p
   where d.ven_fecha between p.desde and p.hasta
   group by d.ven_fecha, d.ven_local, d.ven_rut
), s as (
  select distinct e.a_numero_paquete
    from sap_enviados2 e
   where e.a_numero_paquete like 'COM-VC-%'
)
select c.ven_fecha, c.ven_local,
       count(*) as cajeros,
       sum(case when s.a_numero_paquete is not null then 1 else 0 end) as cajeros_enviados,
       sum(case when s.a_numero_paquete is null then c.monto else 0 end) as monto_pendiente
  from c, s
 where s.a_numero_paquete (+) = c.paq_cajero
 group by c.ven_fecha, c.ven_local
having sum(case when s.a_numero_paquete is not null then 1 else 0 end) > 0
   and sum(case when s.a_numero_paquete is null and c.monto <> 0 then 1 else 0 end) > 0
 order by c.ven_fecha, c.ven_local;

prompt === Q4. Filas de Envio Contable hoy y con FCDVT-37 (mismo rango) ==========
prompt -- Esperado: MONTO_TOTAL igual en las dos filas; FILAS de FCDVT-37 = dias  --
prompt -- x locales con diferencia (ej.: 4418 filas por cajero -> unos cientos).  --

with p as (
  -- EDITAR: rango de fechas de venta (como en Form159) y local (0 = TODOS)
  select date '2026-07-01' as desde,
         date '2026-07-26' as hasta,
         0 as id_local
    from dual
), mov as (
  select d.ven_fecha, d.ven_local, d.ven_monto,
         'COM-VC-' || to_char(d.ven_fecha, 'YYYYMMDD') || '-' || d.ven_local
           || '-' || d.ven_rut as paq_cajero,
         'COM-VC-' || to_char(d.ven_fecha, 'YYYYMMDD') || '-' || d.ven_local as paq_dia
    from vta_sfcldifvend d, p
   where d.ven_fecha between p.desde and p.hasta
     and (p.id_local = 0 or d.ven_local = p.id_local)
), pend as (
  select m.*
    from mov m
   where not exists (select 1
                       from sap_enviados2 s
                      where s.a_numero_paquete = m.paq_cajero)
), hoy as (
  select pend.paq_cajero, sum(pend.ven_monto) as monto
    from pend
   group by pend.paq_cajero
  having sum(pend.ven_monto) <> 0
), agr as (
  select pend.paq_dia, sum(pend.ven_monto) as monto
    from pend
   group by pend.paq_dia
  having sum(pend.ven_monto) <> 0
)
select 'HOY (por cajero)' as vista, count(*) as filas, sum(hoy.monto) as monto_total
  from hoy
union all
select 'FCDVT-37 (por dia y local)', count(*), sum(agr.monto)
  from agr
 where not exists (select 1
                     from sap_enviados2 s
                    where s.a_numero_paquete = agr.paq_dia);

prompt === Q5. VTA_SFCLDIFVEND con hora en VEN_FECHA (ultimo anio) ===============
prompt -- Esperado: 0. El package agrupa por VEN_FECHA tal cual: si trae hora, un  --
prompt -- mismo dia y local saldria repetido con el mismo numero de paquete.      --

select count(*) as filas_con_hora
  from vta_sfcldifvend d
 where d.ven_fecha <> trunc(d.ven_fecha)
   and d.ven_fecha >= add_months(trunc(sysdate), -12);

prompt === Q6. Estado del package (esperado: VALID en PACKAGE y PACKAGE BODY) =====

select o.object_name, o.object_type, o.status, o.last_ddl_time
  from user_objects o
 where o.object_name = 'PKG_F8_INT_SAP'
 order by o.object_type;
