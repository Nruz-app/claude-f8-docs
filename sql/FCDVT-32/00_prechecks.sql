-- ============================================================================
-- FCDVT-32 - Paso 00: prechecks de SOLO LECTURA (Falabella Colombia, FACO)
-- Objeto : SAP_ENVIADOS_FACO / VTA_ENVIOCONTAB_FACO
-- Exe    : Form159.btnActFecha_Click -> PKG_F8_CAMBIA_FEC_CONT_FACO
--          (Form159.frm, marcas 02-12-2026 FCDVT-32). El package nuevo se crea
--          en los pasos 01-03; este script solo verifica que las tablas y
--          columnas que usa existan antes de instalarlo.
--          No modifica nada: solo SELECT / consultas de catalogo.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

prompt === Q1. SAP_ENVIADOS_FACO y VTA_ENVIOCONTAB_FACO existen y VALID =========

select o.object_name, o.object_type, o.status
  from user_objects o
 where o.object_name in ('SAP_ENVIADOS_FACO', 'VTA_ENVIOCONTAB_FACO')
 order by o.object_name;

prompt === Q2. Columnas usadas de SAP_ENVIADOS_FACO =============================
prompt -- Esperado: A_NUMERO_PAQUETE, A_OPERACION, N_IDPAREO, D_FECHA_CONTABLE,  --
prompt --           A_ID_GUID, A_ESTADO, D_FECHA_UPDATE. Si falta alguna, el      --
prompt --           package no compila.                                          --

select t.column_name, t.data_type, t.data_length
  from user_tab_columns t
 where t.table_name = 'SAP_ENVIADOS_FACO'
   and t.column_name in ('A_NUMERO_PAQUETE', 'A_OPERACION', 'N_IDPAREO',
                         'D_FECHA_CONTABLE', 'A_ID_GUID', 'A_ESTADO',
                         'D_FECHA_UPDATE')
 order by t.column_id;

prompt === Q3. Operaciones y estados presentes en SAP_ENVIADOS_FACO =============
prompt -- La 22 (Recaudaciones) se graba como 'RC.'; las demas como 'COMPENSA'. --

select e.a_operacion, e.a_estado, count(*) as filas
  from sap_enviados_faco e
 group by e.a_operacion, e.a_estado
 order by e.a_operacion, e.a_estado;

prompt === Q4. Largo maximo de A_NUMERO_PAQUETE (la tabla nueva usa 100) =========

select max(length(e.a_numero_paquete)) as largo_max
  from sap_enviados_faco e;

prompt === Q5. La tabla y el package nuevos todavia no existen ==================

select o.object_name, o.object_type, o.status
  from user_objects o
 where o.object_name in ('VTA_FACOCAMBIO_FECHA_CONTABLE',
                         'PKG_F8_CAMBIA_FEC_CONT_FACO');
