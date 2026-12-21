-- ============================================================================
-- FCDVT-37 - Paso 99: rollback, por partes (ejecutar solo la parte que corresponda)
-- Objeto : PKG_F8_INT_SAP (body). El exe no cambio: no hay rollback de exe.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 0) ANTES de volver atras: dias y locales que ya salieron AGRUPADOS.
--    Con el body anterior, POR ENVIAR vuelve a armar un paquete por cajero y
--    NO sabe que esos dias ya se enviaron agrupados: los volveria a mostrar y,
--    si se envian, SAP los recibe dos veces. Despues del rollback, esos dias y
--    locales NO se deben enviar desde Envio Contable (avisar a contabilidad).
-- ----------------------------------------------------------------------------
select e.n_mlocal as local, e.d_fecha_venta, e.a_numero_paquete, e.a_estado, e.n_monto
  from sap_enviados2 e
 where e.a_movimiento = 'VC'
   and e.a_numero_paquete like 'COM-VC-%'
   and length(e.a_numero_paquete) - length(replace(e.a_numero_paquete, '-', '')) = 3
 order by e.d_fecha_venta, e.n_mlocal;

-- ----------------------------------------------------------------------------
-- 1) Volver el package al body anterior
--    a) Ambiente cuyo body era igual al clon (00_prechecks Q1 = IGUAL):
-- set define off
-- @anterior/PKG_F8_INT_SAP_body_desa_2026-10-26.sql
--    b) Produccion o un ambiente con body DISTINTO: el respaldo que dejo
--       00b_respaldo_body.sql antes de instalar:
-- @respaldo_PKG_F8_INT_SAP_body.sql
--       o quitar a mano los 4 bloques marcados
--       '-- INI xintec-nruz 16-12-2026 FCDVT-37' ... '-- FIN ...' y descomentar
--       las lineas '-- antes:' (inverso de 01_parche_contab7_vc.diff).
--    Despues, verificar:
-- select object_type, status from user_objects where object_name = 'PKG_F8_INT_SAP';
-- select line, text from user_errors where name = 'PKG_F8_INT_SAP' order by line;
-- select count(*) from user_source
--  where name = 'PKG_F8_INT_SAP' and type = 'PACKAGE BODY' and text like '%FCDVT-37%';
--    (esperado: VALID, sin errores y 0 lineas con la marca)
-- ----------------------------------------------------------------------------
