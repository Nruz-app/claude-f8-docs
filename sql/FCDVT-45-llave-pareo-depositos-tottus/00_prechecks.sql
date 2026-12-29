-- ============================================================================
-- FCDVT-45 - Paso 00: prechecks de SOLO LECTURA (Tottus Chile, SFCL)
-- Objeto : PKG_VTA_F8LV.proc_pareobancorecauda (pareo automatico, Form85).
-- Tablas : VTA_SFCLDEPBANCO, VTA_SFCLRECUENTOTESOR, VTA_SFCLCODPROSEGUR.
-- Correrlo en CADA ambiente (test y produccion) antes de instalar.
-- No modifica nada: solo SELECT y consultas de catalogo.
-- Q3 y Q4 tienen un bloque -- EDITAR con las fechas.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

prompt === Q1. PKG_VTA_F8LV: el body del ambiente es igual al del clon? ==========
prompt -- Clon: docs/ddl/desa_2026-10-26 (INTRANETDE), 1061 lineas.
prompt -- IGUAL    -> se puede instalar con INSTALAR.sql.
prompt -- DISTINTO -> NO usar el 01: aplicar 01_parche_pareo.diff a mano sobre
prompt --             el body de ESTE ambiente (ver 00_LEEME.md).

prompt -- La huella usa todos los caracteres del body (linea x posicion x codigo),
prompt -- sin contar espacios finales ni tildes: un cambio de una letra la altera.
prompt -- Antes de instalar en produccion, comparar ademas el archivo de 00b con  
prompt -- anterior/PKG_VTA_F8LV_body_desa_2026-10-26.sql (WinMerge o similar).    

select case
         when q.ya_fcdvt45 > 0 then 'YA TIENE FCDVT-45'
         when q.lineas = 1061
          and h.huella = 38280904751 then 'IGUAL AL CLON: usar INSTALAR.sql'
         else 'DISTINTO AL CLON: aplicar 01_parche_pareo.diff a mano'
       end as veredicto,
       q.lineas, h.huella, q.ya_fcdvt45
  from (select count(*) as lineas,
               sum(case when s.text like '%FCDVT-45%' then 1 else 0 end) as ya_fcdvt45
          from user_source s
         where s.name = 'PKG_VTA_F8LV'
           and s.type = 'PACKAGE BODY') q,
       (select sum(case when ascii(substr(x.texto, n.pos, 1)) < 128
                        then x.line * n.pos * ascii(substr(x.texto, n.pos, 1))
                        else 0 end) as huella
          from (select s.line, rtrim(s.text, chr(10) || chr(13) || chr(9) || ' ') as texto
                  from user_source s
                 where s.name = 'PKG_VTA_F8LV'
                   and s.type = 'PACKAGE BODY') x,
               (select level as pos from dual connect by level <= 4000) n
         where n.pos <= length(x.texto)) h;

prompt === Q1b. Estado del package y quien depende de el ========================

select o.object_name, o.object_type, o.status, o.last_ddl_time
  from user_objects o
 where o.object_name = 'PKG_VTA_F8LV'
 order by o.object_type;

select d.name, d.type
  from user_dependencies d
 where d.referenced_name = 'PKG_VTA_F8LV'
   and d.name <> 'PKG_VTA_F8LV'
 order by d.name;

prompt === Q2. Tipos de pago (E = 1 Efectivo, D = 2 Cheque dia) ==================
prompt -- Confirmar que 1 es Efectivo y 2 es Cheque Dia.

select p.vta_ccodigo, p.vta_xglosa
  from vta_sfclparam p
 where p.vta_ccodtipo = 2002
 order by p.vta_ccodigo;

prompt === Q3. Pareos AUTOMATICOS ya hechos: que llave cumplirian hoy ============
prompt -- NINGUNA = pares que la regla nueva dejaria para pareo manual.
prompt -- Es la medida del trabajo manual que puede aparecer. MOTIVO indica el
prompt -- primer campo que no calza. No descuenta coincidencias duplicadas.

with p as (
  -- EDITAR: rango de fechas de pago del banco
  select date '2026-07-01' as desde,
         date '2026-09-30' as hasta
    from dual
), x as (
  select b.dep_techkey, b.dep_mmontorecaud as monto,
         abs(trunc(r.vta_dfechadeposito) - trunc(b.dep_dfechapago)) as dias,
         case when (b.dep_formapago = 'E' and r.vta_ctipopago = 1)
                or (b.dep_formapago = 'D' and r.vta_ctipopago = 2)
              then 1 else 0 end as tipo_ok,
         r.vta_ctipopago as tipo,
         case when b.dep_mmontorecargos <> 0
               and ltrim(trim(r.vta_cnumdeposito), '0') is not null
               and substr('0000' || trim(r.vta_cnumdeposito), -4) =
                   substr('0000' || to_char(abs(b.dep_mmontorecargos)), -4)
              then 1 else 0 end as num_ok
    from vta_sfcldepbanco b, vta_sfclrecuentotesor r, p
   where b.dep_dfechapago between p.desde and p.hasta
     and b.vta_estadopareo <> 0
     and r.dep_techkey = b.dep_techkey
     and r.vta_idregistro = b.vta_idregistro
)
select case when tipo_ok = 1 and num_ok = 1 and dias = 0 then 'LLAVE 1'
            when tipo_ok = 1 and num_ok = 1 and dias <= 2 then 'LLAVE 2'
            else 'NINGUNA' end as llave,
       case when tipo = 5 then 'TIPO 5 (Form96)'
            when tipo_ok = 0 then 'TIPO DISTINTO'
            when num_ok = 0 then 'NUMERO DISTINTO'
            when dias > 2 then 'MAS DE 2 DIAS'
            else 'OK' end as motivo,
       count(*) as pares, sum(monto) as monto
  from x
 group by case when tipo_ok = 1 and num_ok = 1 and dias = 0 then 'LLAVE 1'
               when tipo_ok = 1 and num_ok = 1 and dias <= 2 then 'LLAVE 2'
               else 'NINGUNA' end,
          case when tipo = 5 then 'TIPO 5 (Form96)'
               when tipo_ok = 0 then 'TIPO DISTINTO'
               when num_ok = 0 then 'NUMERO DISTINTO'
               when dias > 2 then 'MAS DE 2 DIAS'
               else 'OK' end
 order by 1, 2;

prompt === Q4. Simulacion: que parearia hoy la regla nueva =======================
prompt -- Usa los pendientes actuales hasta la fecha de proceso.

with p as (
  -- EDITAR: la misma fecha de proceso que se usara en Form85
  select date '2026-07-27' as fecha
    from dual
), cand as (
  select b.dep_techkey as banco, r.vta_idregistro as recuento,
         case when trunc(r.vta_dfechadeposito) = trunc(b.dep_dfechapago)
              then 1 else 0 end as misma_fecha
    from vta_sfcldepbanco b, vta_sfclrecuentotesor r, p
   where b.dep_dfechapago <= p.fecha
     and b.vta_estadopareo = 0
     and b.dep_mmontorecaud > 0
     and b.dep_mmontorecargos <> 0
     and r.vta_estadopareo = 0
     and r.vta_cestado <= 2
     and r.vta_idregistro is not null
     and ltrim(trim(r.vta_cnumdeposito), '0') is not null
     and r.vta_dfechadeposito >= trunc(b.dep_dfechapago) - 2
     and r.vta_dfechadeposito < trunc(b.dep_dfechapago) + 3
     and r.vta_monto = b.dep_mmontorecaud
     and ((b.dep_formapago = 'E' and r.vta_ctipopago = 1) or
          (b.dep_formapago = 'D' and r.vta_ctipopago = 2))
     and substr('0000' || trim(r.vta_cnumdeposito), -4) =
         substr('0000' || to_char(abs(b.dep_mmontorecargos)), -4)
     and exists (select 1
            from vta_sfclcodprosegur c
           where c.vta_localsrx = r.vta_clocal
             and ltrim(trim(c.vta_clientesif), '0') = to_char(b.vta_local))
), l1 as (
  select q.banco, q.recuento
    from (select c.banco, c.recuento,
                 count(*) over (partition by c.banco) as n_rec,
                 count(*) over (partition by c.recuento) as n_dep
            from cand c
           where c.misma_fecha = 1) q
   where q.n_rec = 1 and q.n_dep = 1
), resto as (
  select c.banco, c.recuento
    from cand c
   where not exists (select 1 from l1 where l1.banco = c.banco)
     and not exists (select 1 from l1 where l1.recuento = c.recuento)
), l2 as (
  select q.banco, q.recuento
    from (select c.banco, c.recuento,
                 count(*) over (partition by c.banco) as n_rec,
                 count(*) over (partition by c.recuento) as n_dep
            from resto c) q
   where q.n_rec = 1 and q.n_dep = 1
), dup as (
  select distinct c.banco
    from resto c
   where not exists (select 1 from l2 where l2.banco = c.banco)
)
select 'LLAVE 1' as resultado, count(*) as depositos from l1
union all
select 'LLAVE 2', count(*) from l2
union all
select 'PENDIENTE POR DUPLICADO', count(*) from dup
union all
select 'TOTAL DEPOSITOS PENDIENTES HOY', count(*)
  from vta_sfcldepbanco b, p
 where b.dep_dfechapago <= p.fecha
   and b.vta_estadopareo = 0;

prompt === Q5. Recuentos pendientes por tipo (el 5 siempre queda manual) =========

select r.vta_ctipopago,
       case when ltrim(trim(r.vta_cnumdeposito), '0') is null
            then 'SIN NUMERO' else 'CON NUMERO' end as numero,
       count(*) as recuentos, sum(r.vta_monto) as monto,
       min(r.vta_dfechadeposito) as desde, max(r.vta_dfechadeposito) as hasta
  from vta_sfclrecuentotesor r
 where r.vta_estadopareo = 0
   and r.vta_cestado <= 2
 group by r.vta_ctipopago,
       case when ltrim(trim(r.vta_cnumdeposito), '0') is null
            then 'SIN NUMERO' else 'CON NUMERO' end
 order by r.vta_ctipopago;

prompt === Q6. VTA_IDREGISTRO repetidos en recuentos (esperado: ninguna fila) ====
prompt -- La tabla no tiene indice unico. Un id repetido no se parea y sale
prompt -- contado como coincidencia duplicada.

select r.vta_idregistro, count(*) as veces
  from vta_sfclrecuentotesor r
 where r.vta_idregistro is not null
 group by r.vta_idregistro
having count(*) > 1;

prompt === Q7. Depositos del banco con monto cero o negativo =====================
prompt -- La carga graba en negativo los registros "C". La regla nueva no los
prompt -- parea. Los estados distintos de 0 son los que ya se parearon antes.

select b.vta_estadopareo, count(*) as depositos, sum(b.dep_mmontorecaud) as monto
  from vta_sfcldepbanco b
 where b.dep_mmontorecaud <= 0
 group by b.vta_estadopareo
 order by b.vta_estadopareo;
