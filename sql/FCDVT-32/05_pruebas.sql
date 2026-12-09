-- ============================================================================
-- FCDVT-32 - Paso 05: pruebas de SOLO LECTURA (Falabella Colombia, FACO)
-- Objeto : PKG_F8_CAMBIA_FEC_CONT_FACO, VTA_FACOCAMBIO_FECHA_CONTABLE
--          y SAP_ENVIADOS_FACO
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

prompt === Q1. La tabla nueva y el package deben existir y VALID ================

select o.object_name, o.object_type, o.status, o.last_ddl_time
  from user_objects o
 where o.object_name in ('VTA_FACOCAMBIO_FECHA_CONTABLE',
                         'PKG_F8_CAMBIA_FEC_CONT_FACO')
 order by o.object_type, o.object_name;

prompt === Q2. Errores de compilacion del package (debe salir vacio) ============

select e.name, e.type, e.line, e.text
  from user_errors e
 where e.name = 'PKG_F8_CAMBIA_FEC_CONT_FACO'
 order by e.type, e.line;

prompt === Q3. Overrides guardados hasta ahora (debe ir creciendo al probar) ====

select t.a_numero_paquete,
       to_char(t.d_fecha_contable, 'yyyy-mm-dd') as d_fecha_contable,
       to_char(t.d_fecha_venta, 'yyyy-mm-dd') as d_fecha_venta,
       to_char(t.d_fecha_modificacion, 'yyyy-mm-dd hh24:mi') as d_fecha_modificacion
  from vta_facocambio_fecha_contable t
 order by t.d_fecha_modificacion desc;

prompt === Q4. Paquetes corregidos que ya llegaron a SAP_ENVIADOS_FACO ==========
prompt -- Despues de Enviar: D_FECHA_CONTABLE = override y, en RC., N_IDPAREO   --
prompt -- = yyyymmdd del override. La columna OK debe ser S.                    --
prompt -- 09-12-2026: si hay override de venta, D_FECHA_VENTA = override.       --
prompt -- Un override NULL (esa fecha no se corrigio) no se compara.            --

select t.a_numero_paquete, s.a_operacion, s.a_estado,
       to_char(t.d_fecha_contable, 'yyyy-mm-dd') as d_fecha_override,
       to_char(s.d_fecha_contable, 'yyyy-mm-dd') as d_fecha_sap,
       s.n_idpareo,
       to_char(t.d_fecha_venta, 'yyyy-mm-dd') as d_venta_override,
       to_char(s.d_fecha_venta, 'yyyy-mm-dd') as d_venta_sap,
       case
         when (t.d_fecha_contable is null
               or (trunc(s.d_fecha_contable) = t.d_fecha_contable
                   and (s.a_operacion <> 'RC.'
                        or s.n_idpareo = to_number(to_char(t.d_fecha_contable, 'yyyymmdd')))))
          and (t.d_fecha_venta is null
               or trunc(s.d_fecha_venta) = t.d_fecha_venta)
         then 'S' else 'N'
       end as ok
  from vta_facocambio_fecha_contable t, sap_enviados_faco s
 where s.a_numero_paquete = t.a_numero_paquete
 order by t.a_numero_paquete;

prompt === Q5. Candidatos CON ERROR EN SAP (para probar el cambio y reenvio) ====

select e.a_numero_paquete, e.a_operacion, e.a_estado, e.a_id_guid, e.n_idpareo,
       to_char(e.d_fecha_contable, 'yyyy-mm-dd') as d_fecha_contable
  from sap_enviados_faco e
 where e.a_estado = 'CON ERROR EN SAP'
   and rownum <= 20;
