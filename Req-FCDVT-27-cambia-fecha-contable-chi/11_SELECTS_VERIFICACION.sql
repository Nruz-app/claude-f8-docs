-- =====================================================================
-- FCDVT-27 - 11_SELECTS_VERIFICACION.sql  (SOLO LECTURA, no instala nada)
-- HU-08 Cambiar fecha contable previo al envio - Falabella Chile
--
-- Confirma supuestos del analisis y ayuda a elegir datos para
-- 08_PLAN_PRUEBAS.md. Ejecutar conectado como duenio de las tablas VTA_*
-- (en test: INTRANETTS).
-- =====================================================================

-- Q1. Objetos: PKG_FR_F8_INT_SAP existe; los nuevos, despues de instalar.
select o.object_name, o.object_type, o.status
  from all_objects o
 where o.object_name in ('PKG_FR_F8_INT_SAP', 'PKG_F8_CAMBIA_FECHA_CONTABLE',
                         'VTA_CAMBIO_FECHA_CONTABLE')
 order by o.object_name, o.object_type;

-- Q2. Sinonimos del usuario del exe (H-2). Despues del paso 04 debe
--     aparecer UINTRANETTS.PKG_F8_CAMBIA_FECHA_CONTABLE.
select s.owner, s.synonym_name, s.table_owner, s.table_name
  from all_synonyms s
 where s.table_name in ('PKG_FR_F8_INT_SAP', 'PKG_F8_CAMBIA_FECHA_CONTABLE')
 order by s.table_name, s.owner;

-- Q3. Operaciones y estados en SAP_ENVIADOS_FR (esperado: COMPENSA y REC.).
select e.a_operacion, e.a_estado, count(*) as filas
  from sap_enviados_fr e
 group by e.a_operacion, e.a_estado
 order by e.a_operacion, e.a_estado;

-- Q4. Recaudacion (REC.): N_IDPAREO vs D_FECHA_CONTABLE. Si difieren, la
--     fecha que ve SAP es D_FECHA_CONTABLE (09_RIESGOS_Y_PENDIENTES.md 2).
select e.a_numero_paquete, e.a_estado, e.n_idpareo,
       to_char(e.d_fecha_contable, 'yyyymmdd') as d_fecha_contable
  from sap_enviados_fr e
 where e.a_operacion = 'REC.'
   and e.n_idpareo <> to_number(to_char(e.d_fecha_contable, 'yyyymmdd'))
   and rownum <= 30;

-- Q5. Compensaciones CON ERROR EN SAP para P-07.
select e.a_numero_paquete, e.a_id_guid,
       to_char(e.d_fecha_contable, 'yyyy-mm-dd') as d_fecha_contable
  from sap_enviados_fr e
 where e.a_operacion = 'COMPENSA'
   and e.a_estado = 'CON ERROR EN SAP'
   and rownum <= 30;

-- Q6. Paquetes COMPENSA con varias filas (P-05).
select e.a_numero_paquete, count(*) as filas
  from sap_enviados_fr e
 where e.a_operacion = 'COMPENSA'
 group by e.a_numero_paquete
having count(*) > 1
   and rownum <= 20;
