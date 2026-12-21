-- ============================================================================
-- FCDVT-27 - Paso 05: pruebas de SOLO LECTURA (Falabella Chile, CHI)
-- Objeto : PKG_F8_CAMBIA_FECHA_CONTABLE, VTA_CAMBIO_FECHA_CONTABLE
--          y VTA_ENVIOCONTAB_FR / SAP_ENVIADOS_FR
-- Ejecutar conectado como el dueno de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

prompt === Q1. La tabla nueva y el package deben existir y VALID ================

select o.object_name, o.object_type, o.status, o.last_ddl_time
  from user_objects o
 where o.object_name in ('VTA_CAMBIO_FECHA_CONTABLE', 'PKG_F8_CAMBIA_FECHA_CONTABLE')
 order by o.object_type, o.object_name;

prompt === Q2. Errores de compilacion del package (debe salir vacio) ============

select e.name, e.type, e.line, e.text
  from user_errors e
 where e.name = 'PKG_F8_CAMBIA_FECHA_CONTABLE'
 order by e.type, e.line;

prompt === Q3. Columnas de la tabla nueva =======================================

select t.column_name, t.data_type, t.data_length
  from user_tab_columns t
 where t.table_name = 'VTA_CAMBIO_FECHA_CONTABLE'
 order by t.column_id;

prompt === Q4. Overrides guardados hasta ahora (debe ir creciendo al probar) ====

select t.a_numero_paquete,
       to_char(t.d_fecha_contable, 'yyyy-mm-dd') as d_fecha_contable,
       to_char(t.d_fecha_modificacion, 'yyyy-mm-dd') as d_fecha_modificacion
  from vta_cambio_fecha_contable t
 order by t.d_fecha_modificacion desc;

prompt === Q5. Compensaciones POR ENVIAR candidatas a corregir ==================

select e.a_numero_paquete, e.a_operacion, e.a_estado, e.a_id_guid,
       to_char(e.d_fecha_contable, 'yyyy-mm-dd') as d_fecha_contable
  from vta_envioContab_fr e
 where e.a_operacion = 'COMPENSA'
   and e.a_estado = 'POR ENVIAR'
   and rownum <= 20;

prompt === Q6. Compensaciones CON ERROR EN SAP candidatas a corregir ============
select e.a_numero_paquete, e.a_operacion, e.a_estado, e.a_id_guid,
       to_char(e.d_fecha_contable, 'yyyy-mm-dd') as d_fecha_contable
  from sap_enviados_fr e
 where e.a_operacion = 'COMPENSA'
   and e.a_estado = 'CON ERROR EN SAP'
   and rownum <= 20;

prompt === Q7. Overrides de paquetes que ya estan en SAP_ENVIADOS_FR (purga) ====

-- La tabla de overrides no se limpia sola: esta consulta lista los paquetes
-- corregidos en POR ENVIAR que ya llegaron a SAP_ENVIADOS_FR. No borra nada;
-- si se quiere purgar, hacerlo a mano (delete ... where a_numero_paquete = ...).
select t.a_numero_paquete,
       to_char(t.d_fecha_contable, 'yyyy-mm-dd') as d_fecha_override,
       to_char(t.d_fecha_modificacion, 'yyyy-mm-dd') as d_fecha_modificacion,
       count(s.a_id_guid) as filas_en_sap
  from vta_cambio_fecha_contable t
  left join sap_enviados_fr s
    on s.a_numero_paquete = t.a_numero_paquete
 group by t.a_numero_paquete,
          to_char(t.d_fecha_contable, 'yyyy-mm-dd'),
          to_char(t.d_fecha_modificacion, 'yyyy-mm-dd')
 order by t.a_numero_paquete;
