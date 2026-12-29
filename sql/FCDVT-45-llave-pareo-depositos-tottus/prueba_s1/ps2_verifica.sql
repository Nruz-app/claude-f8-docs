-- ============================================================================
-- FCDVT-45 - prueba_s1, paso 2: resultado contra lo esperado (SOLO LECTURA)
-- Ejecutar despues de Form85 con fecha 20-01-2001. Mensaje esperado:
--   OK proceso terminado, total pareado : 6
--   Llave 1 (misma fecha) : 4  -  Llave 2 (+/- 2 dias) : 2
--   Pendientes por coincidencia duplicada : 3
-- Una segunda corrida debe dar 0, 0 y 3.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

prompt === Esperado: 17 filas, todas OK ==========================================

with esp as (
  select 'E01' as caso, 'L1' as esperado, 'Efectivo, todo igual' as texto from dual
  union all select 'E02' as caso, 'L1' as esperado, 'Cheque, todo igual' as texto from dual
  union all select 'E03' as caso, 'L2' as esperado, 'Recuento 2 dias antes' as texto from dual
  union all select 'E04' as caso, 'L2' as esperado, 'Recuento 2 dias despues' as texto from dual
  union all select 'E05' as caso, 'PENDIENTE' as esperado, 'Recuento 3 dias despues' as texto from dual
  union all select 'E06' as caso, 'PENDIENTE' as esperado, 'Tipo distinto: efectivo y cheque' as texto from dual
  union all select 'E07' as caso, 'PENDIENTE' as esperado, 'Solo 3 digitos iguales' as texto from dual
  union all select 'E08' as caso, 'PENDIENTE' as esperado, 'Mismo monto y fecha, otro numero' as texto from dual
  union all select 'E09' as caso, 'PENDIENTE' as esperado, 'Tipo 5 con numero de deposito 0' as texto from dual
  union all select 'E10' as caso, 'DUPLICADO' as esperado, 'Un deposito y dos recuentos iguales' as texto from dual
  union all select 'E11' as caso, 'DUPLICADO' as esperado, 'Dos depositos iguales y un recuento' as texto from dual
  union all select 'E12' as caso, 'L1' as esperado, 'Numero del banco con cero a la izquierda' as texto from dual
  union all select 'E13' as caso, 'PENDIENTE' as esperado, 'Termina en 153 pero no en 0153' as texto from dual
  union all select 'E14A' as caso, 'PENDIENTE' as esperado, 'Mismo numero un dia antes que E14B' as texto from dual
  union all select 'E14B' as caso, 'L1' as esperado, 'El recuento es de esta fecha' as texto from dual
  union all select 'E15' as caso, 'PENDIENTE' as esperado, 'Recuento de otra sucursal' as texto from dual
)
select e.caso, e.texto, e.esperado,
       case when b.vta_estadopareo = 0 then 'PENDIENTE'
            else substr(b.vta_descripcionpareo, -2) end as resultado,
       case when b.dep_techkey is null then 'FALTA CARGAR'
            when b.vta_estadopareo = 0 and e.esperado in ('PENDIENTE', 'DUPLICADO') then 'OK'
            when b.vta_estadopareo = 2
             and b.vta_descripcionpareo = '20010120-' || e.esperado
             and r.vta_xdescripcion = b.dep_cnombredeudor
             and r.vta_idpareo = b.vta_idpareo
             and r.vta_estadopareo = 2
             and r.vta_cestado = 3 then 'OK'
            else 'ERROR' end as veredicto
  from esp e, vta_sfcldepbanco b, vta_sfclrecuentotesor r
 where b.dep_cnombredeudor (+) = 'PRUEBA FCDVT-45 ' || e.caso
   and r.dep_techkey (+) = b.dep_techkey
 order by e.caso, b.dep_techkey;
