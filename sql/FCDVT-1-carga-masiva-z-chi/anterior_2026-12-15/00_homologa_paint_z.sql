-- =====================================================================
-- FCDVT-1 - 00_homologa_paint_z.sql
-- Homologa VTA_PAINT_Z de CHI con PRODUCCION para corregir el concepto
-- duplicado que impide crear VTA_CARGA_Z_DET (ORA-00957: duplicate column name).
--
-- Fuente de verdad: PRODUCCION (export en
--   Req-FCDVT-1-carga-masiva-z-chi/vta_paint_z-2026-11-23.sql). PRODUCCION NO SE TOCA.
--
-- El problema: en test, VTA_PAINT_Z CHI tiene 4 filas con datos distintos a
-- produccion en el tramo de "otros ingresos / activacion gift":
--   order 35 = 'REV PAGO KIOSCO'        -> rec_mtotmiscelaneo    (prod: PAGO.CHEQUE FALABELLA. -> rec_mrecaudacion)
--   order 37 = 'PAGO.CHEQUE FALABELLA.' -> rec_mrecaudacion      (desplazada; duplicada)
--   order 54 = 'ECOMPAY'                -> REC_MTOTMISCELANEO    (prod: REVERSA ABONO TDE -> REC_MREVABONOTDE)
--   order 56 = 'REVERSA ABONO TDE'      -> REC_MREVABONOTDE      (desplazada; duplicada)
-- 'REV PAGO KIOSCO' y 'ECOMPAY' no existen en produccion.
--
-- Este script: corrige order 35 y 54 y elimina las 2 filas desplazadas
-- (37 y 56). Resultado: 92 conceptos editables, sin vta_cmp_asoc duplicado.
--
-- Ejecutar en DESARROLLO y TEST (como dueno de VTA_*) ANTES de INSTALAR.sql.
-- NO ejecutar en produccion.
-- =====================================================================

-- 1) corregir las 2 filas con glosa/cmp_asoc incorrectos (a los valores de prod)
update vta_paint_z
   set vtaglosa_z = 'PAGO.CHEQUE FALABELLA.',
       vta_cmp_asoc = 'rec_mrecaudacion'
 where vta_localiz = 'CHI'
   and vta_order_z = 35;

update vta_paint_z
   set vtaglosa_z = 'REVERSA ABONO TDE',
       vta_cmp_asoc = 'REC_MREVABONOTDE'
 where vta_localiz = 'CHI'
   and vta_order_z = 54;

-- 2) eliminar las 2 filas desplazadas (ahora duplicadas)
delete from vta_paint_z
 where vta_localiz = 'CHI'
   and vta_order_z = 37
   and upper(trim(vta_cmp_asoc)) = 'REC_MRECAUDACION';

delete from vta_paint_z
 where vta_localiz = 'CHI'
   and vta_order_z = 56
   and upper(trim(vta_cmp_asoc)) = 'REC_MREVABONOTDE';

commit;

-- Verificacion: no debe quedar ningun vta_cmp_asoc duplicado (esperado: 0 filas)
select upper(trim(vta_cmp_asoc)) col, count(*) veces
  from vta_paint_z
 where vta_localiz = 'CHI'
   and nvl(vta_pop_up, 0) = 0
   and vta_cmp_asoc is not null
 group by upper(trim(vta_cmp_asoc))
having count(*) > 1;

-- Verificacion: las 2 filas homologadas (esperado: 2 filas, una por order)
select vta_order_z, vtaglosa_z, vta_cmp_asoc, vta_validadorzzz, vta_signo
  from vta_paint_z
 where vta_localiz = 'CHI'
   and vta_order_z in (35, 54)
 order by vta_order_z;
