-- ============================================================================
-- FCDVT-27 - Paso 00: prechecks de SOLO LECTURA (Falabella Chile, CHI)
-- Objeto : SAP_ENVIADOS_FR / VTA_ENVIOCONTAB_FR y operacion COMPENSA
-- Exe    : Form159.btnActFecha_Click -> PKG_F8_CAMBIA_FECHA_CONTABLE
--          (Form159.frm, marcas 01-12-2026 FCDVT-27). El package nuevo se crea
--          en los pasos 01-03; este script solo verifica que las tablas y
--          columnas que usa existan antes de instalarlo.
--          No modifica nada: solo SELECT / consultas de catalogo.
-- Ejecutar conectado como el dueno de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

prompt === Q1. SAP_ENVIADOS_FR existe y VALID ==================================

select o.object_name, o.object_type, o.status
  from user_objects o
 where o.object_name = 'SAP_ENVIADOS_FR';

prompt === Q2. Columnas usadas de SAP_ENVIADOS_FR ==============================
prompt -- Esperado: A_ID_GUID, A_NUMERO_PAQUETE, A_OPERACION, A_ESTADO,        --
prompt --           D_FECHA_CONTABLE. Si falta alguna, el package no compila.  --

select t.column_name, t.data_type, t.data_length
  from user_tab_columns t
 where t.table_name = 'SAP_ENVIADOS_FR'
   and t.column_name in ('A_ID_GUID', 'A_NUMERO_PAQUETE', 'A_OPERACION',
                         'A_ESTADO', 'D_FECHA_CONTABLE')
 order by t.column_id;

prompt === Q3. VTA_ENVIOCONTAB_FR (grilla del form) existe =====================

select o.object_name, o.object_type, o.status
  from user_objects o
 where o.object_name = 'VTA_ENVIOCONTAB_FR';

prompt === Q4. Operaciones COMPENSA presentes en SAP_ENVIADOS_FR ===============

select e.a_operacion, count(*) as filas
  from sap_enviados_fr e
 where e.a_operacion = 'COMPENSA'
 group by e.a_operacion;

prompt === Q5. Estados del combo (sap_estadoenvios), referencia ================

select e.n_idestadoenvio, e.a_estadoenvio
  from sap_estadoenvios e
 order by e.n_idestadoenvio;
