-- ============================================================================
-- FCDVT-66 - Instalacion, parte 1 (HU-18.1): lo que necesita el exe nuevo
--   01 columna VTA_FACOMOVDET.MOV_CONTROL_BANCOS
--   02 opciones en VTA_FACOPARAM (tipo 50219: 01 Corriente, 08 Ahorros)
-- Antes: 00_prechecks.sql. Ejecutar ANTES de publicar el exe nuevo (Form61).
-- El envio a SAP (HU-18.2, paso 03) va aparte en INSTALAR_SAP.sql, cuando SAP
-- confirme el tag <ClaveControlBancos> (ver 00_LEEME.md).
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

set echo on
set serveroutput on
whenever sqlerror exit failure rollback

@01_alter_vta_facomovdet.sql
@02_param_control_bancos.sql

-- Verificacion final: objetos INVALID del esquema (esperado: ninguno nuevo; el
-- 01 ya recompilo los que dependen de VTA_FACOMOVDET).
select o.object_name, o.object_type, o.status
  from user_objects o
 where o.status = 'INVALID'
 order by o.object_type, o.object_name;
