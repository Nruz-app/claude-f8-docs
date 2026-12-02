-- =====================================================================
-- FCDVT-32 - 11_SELECTS_VERIFICACION.sql  (SOLO LECTURA, no instala nada)
-- HU-09 Cambiar fecha contable previo al envio - Falabella Colombia
--
-- Confirma los supuestos del analisis (09_RIESGOS_Y_PENDIENTES.md) y
-- ayuda a elegir datos para 08_PLAN_PRUEBAS.md. Ejecutar conectado como
-- duenio de las tablas VTA_* (en test: INTRANETTS) o con
-- alter session set current_schema = INTRANETTS;
-- =====================================================================

-- Q1. Package y objetos nuevos: deben existir y estar VALID despues de
--     instalar (antes de instalar, solo PKG_FACO_F8_INT_SAP).
select o.object_name, o.object_type, o.status
  from all_objects o
 where o.object_name in ('PKG_FACO_F8_INT_SAP', 'PKG_F8_CAMBIA_FEC_CONT_FACO',
                         'VTA_FACOCAMBIO_FECHA_CONTABLE')
 order by o.object_name, o.object_type;

-- Q2. Como se graba la operacion 22 en SAP_ENVIADOS_FACO (riesgo 3).
--     Esperado: a_operacion 'RC.' con a_movimiento 'ECH'. Si aparece 'REC.',
--     el package nuevo igual la reconoce.
select e.a_operacion, e.a_movimiento, e.a_estado, count(*) as filas
  from sap_enviados_faco e
 where e.a_movimiento = 'ECH'
    or e.a_operacion in ('RC.', 'REC.')
 group by e.a_operacion, e.a_movimiento, e.a_estado
 order by e.a_operacion, e.a_estado;

-- Q3. Sinonimos del usuario del exe (riesgo 1). Despues del paso 04 debe
--     aparecer UINTRANETTS.PKG_F8_CAMBIA_FEC_CONT_FACO.
select s.owner, s.synonym_name, s.table_owner, s.table_name
  from all_synonyms s
 where s.table_name in ('PKG_FACO_F8_INT_SAP', 'PKG_F8_CAMBIA_FEC_CONT_FACO')
 order by s.table_name, s.owner;

-- Q4. Candidatos CON ERROR EN SAP para P-08..P-11 (ultimos 60 dias).
select e.a_numero_paquete, e.a_operacion, e.a_movimiento, e.n_idpareo,
       to_char(e.d_fecha_contable, 'yyyy-mm-dd') as d_fecha_contable,
       e.a_id_guid
  from sap_enviados_faco e
 where e.a_estado = 'CON ERROR EN SAP'
   and e.d_fecha_venta >= trunc(sysdate) - 60
   and rownum <= 30;

-- Q5. Candidatos POR ENVIAR de la 22 (P-04): sobres EFE del F8 sin paquete
--     en SAP_ENVIADOS_FACO (misma clave que PRC_INS_SEL_DOC_CONTAB7).
select p.prv_local, to_char(p.prv_fechavta, 'yyyy-mm-dd') as fvta,
       to_char(p.prv_fechadep, 'yyyy-mm-dd') as fdep, count(*) as sobres
  from vta_facoprd p
 where p.prv_tiporec = 'F8'
   and p.prv_tiposobre = 'EFE'
   and p.prv_fechavta >= trunc(sysdate) - 30
   and not exists (select 1
                     from sap_enviados_faco e
                    where e.a_numero_paquete like
                          'REC-' || to_char(p.prv_fechavta, 'YYYYMMDD') || '-' ||
                          to_char(p.prv_fechadep, 'YYYYMMDD') || '-EFE-' ||
                          p.prv_local || '-%')
 group by p.prv_local, p.prv_fechavta, p.prv_fechadep
 order by fvta desc;

-- Q6. Largo maximo de A_NUMERO_PAQUETE (la tabla de override usa 100).
select max(length(e.a_numero_paquete)) as largo_max
  from sap_enviados_faco e;
