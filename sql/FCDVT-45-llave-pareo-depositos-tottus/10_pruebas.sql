-- ============================================================================
-- FCDVT-45 - Paso 10: verificacion de SOLO LECTURA despues de procesar en Form85
-- Los pares de FCDVT-45 se reconocen por VTA_DESCRIPCIONPAREO = yyyymmdd-L1 / -L2.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

prompt === P1. Pares por proceso y llave (comparar con el mensaje de Form85) =====

select b.vta_descripcionpareo as proceso_llave, b.vta_usuariopareo,
       trunc(b.vta_fechapareo) as dia, count(*) as pares,
       sum(b.dep_mmontorecaud) as monto
  from vta_sfcldepbanco b
 where b.vta_descripcionpareo like '________-L_'
   and b.vta_estadopareo <> 0
 group by b.vta_descripcionpareo, b.vta_usuariopareo, trunc(b.vta_fechapareo)
 order by dia, proceso_llave;

prompt === P2. Pares que NO cumplen su llave (esperado: ninguna fila) ============

select b.dep_techkey, b.vta_idpareo, b.vta_descripcionpareo,
       b.dep_dfechapago, r.vta_dfechadeposito,
       b.dep_mmontorecaud, r.vta_monto,
       b.dep_formapago, r.vta_ctipopago,
       b.dep_mmontorecargos, r.vta_cnumdeposito,
       b.vta_local, r.vta_clocal
  from vta_sfcldepbanco b, vta_sfclrecuentotesor r
 where b.vta_descripcionpareo like '________-L_'
   and b.vta_estadopareo = 2
   and r.vta_idregistro = b.vta_idregistro
   and not (abs(trunc(r.vta_dfechadeposito) - trunc(b.dep_dfechapago)) <=
            case when b.vta_descripcionpareo like '%-L1' then 0 else 2 end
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
             and ltrim(trim(c.vta_clientesif), '0') = to_char(b.vta_local)))
 order by b.dep_techkey;

prompt === P3. Cada deposito con un solo recuento y viceversa (ninguna fila) =====

select b.vta_idpareo, count(distinct b.dep_techkey) as depositos,
       count(distinct r.vta_idregistro) as recuentos
  from vta_sfcldepbanco b, vta_sfclrecuentotesor r
 where b.vta_descripcionpareo like '________-L_'
   and b.vta_estadopareo = 2
   and r.vta_idpareo (+) = b.vta_idpareo
 group by b.vta_idpareo
having count(distinct b.dep_techkey) <> 1
    or count(distinct r.vta_idregistro) <> 1;

prompt === P4. Pendientes por coincidencia duplicada (resolver en Form83) ========

with p as (
  -- EDITAR: fecha de proceso usada en Form85
  select date '2026-07-27' as fecha
    from dual
)
select b.dep_techkey, b.dep_dfechapago, b.vta_local as sucursal,
       b.dep_mmontorecaud as monto, b.dep_formapago, b.dep_mmontorecargos as numero_banco,
       r.vta_idregistro, r.vta_dfechadeposito, r.vta_clocal,
       r.vta_cnumdeposito as numero_recuento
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
 order by b.dep_dfechapago, b.dep_mmontorecaud, b.dep_techkey;
