-- ============================================================================
-- FCDVT-66 - Paso 00: prechecks de SOLO LECTURA (Falabella Colombia, FACO)
-- Objeto : VTA_FACOMOVDET (columna nueva MOV_CONTROL_BANCOS), VTA_FACOPARAM
--          (tipo 50219 = Control Bancos: '01' Corriente, '08' Ahorros) y
--          PKG_FACO_F8_INT_SAP (PRC_LOGDET_F8, movimiento CRACH).
-- Exe    : Form61 (Giros ACH, tipo 71): Combo_16_Faco lee vta_facoparam 50219;
--          AgregaMovCartaAviso71 / ModificarMovCartaAvisoCo3 graban
--          mov_control_bancos; DetalleMovCartaAviso lo lee (campo 28).
--          Marcas 'xintec-nruz 16-12-2026 FCDVT-66'.
-- Correrlo en CADA ambiente (test y produccion) antes de instalar.
-- No modifica nada: solo SELECT y consultas de catalogo.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

prompt === Q1. VTA_FACOMOVDET: la columna nueva todavia NO existe ===============
prompt -- Esperado: 0 filas. Si aparece, el paso 01 ya se ejecuto (es idempotente). --

select c.column_name, c.data_type, c.data_length, c.nullable
  from user_tab_columns c
 where c.table_name = 'VTA_FACOMOVDET'
   and c.column_name = 'MOV_CONTROL_BANCOS';

prompt === Q1b. VTA_FACOMOVDET: columnas que usa el Giro ACH (Form61 y el package) =
prompt -- Esperado: las 11 columnas. Si falta alguna, avisar antes de instalar.  --

select c.column_name, c.data_type, c.data_length, c.nullable
  from user_tab_columns c
 where c.table_name = 'VTA_FACOMOVDET'
   and c.column_name in ('MOV_NUMNC', 'MOV_LLAVE_SAP', 'MOV_PREFIJO',
                         'MOV_NOMBRE_ACH', 'MOV_CALLE', 'MOV_POBL', 'MOV_EMAIL',
                         'MOV_CLAVE_BANCO', 'MOV_CTA_BCO', 'MOV_RUT',
                         'MOV_REGION')
 order by c.column_id;

prompt === Q1c. VTA_FACOMOVDET: columnas NOT NULL sin default =====================
prompt -- Solo informativo: la columna nueva es nullable y no cambia los INSERT. --

select c.column_name, c.data_type
  from user_tab_columns c
 where c.table_name = 'VTA_FACOMOVDET'
   and c.nullable = 'N'
   and c.data_default is null
 order by c.column_id;

prompt === Q2. VTA_FACOPARAM: columnas (el paso 02 inserta las 3 primeras) =======
prompt -- Esperado: VTA_CCODTIPO, VTA_CCODIGO, VTA_XGLOSA y VTA_DFECHAREG con   --
prompt --           default sysdate.                                            --

select c.column_name, c.data_type, c.data_length, c.nullable, c.data_default
  from user_tab_columns c
 where c.table_name = 'VTA_FACOPARAM'
 order by c.column_id;

prompt === Q2b. VTA_FACOPARAM 50217 a 50230 ======================================
prompt -- 50217-50218 = lista de Cta Bancaria (Form61.Combo_12_Faco, FCDVT-64).   --
prompt -- Esperado: NINGUNA fila con tipo 50219 (o solo '01' y '08' si el paso 02 --
prompt -- ya se ejecuto). Si 50219 tiene otros codigos, NO instalar: elegir otro   --
prompt -- tipo libre y cambiarlo en 02 (bloque EDITAR) y en Form61.Combo_16_Faco. --

select p.vta_ccodtipo, p.vta_ccodigo, p.vta_xglosa, p.vta_dfechareg
  from vta_facoparam p
 where p.vta_ccodtipo between 50217 and 50230
 order by p.vta_ccodtipo, p.vta_ccodigo;

prompt === Q3. PKG_FACO_F8_INT_SAP: el body del ambiente es igual al del clon? ===
prompt -- Clon: docs/ddl/desa_2026-10-26 (INTRANETDE). 6760 lineas, 429077-429079 --
prompt -- caracteres, y 6 lineas de referencia en su lugar.                       --
prompt -- IGUAL    -> se puede instalar 03_pkg_faco_f8_int_sap_body.sql.          --
prompt -- DISTINTO -> NO usar el 03: aplicar 03_parche_PRC_LOGDET_F8.diff sobre el --
prompt --             body de ESTE ambiente (ver 00_LEEME.md).                    --
prompt -- YA_FCDVT66 > 0 -> el cambio ya esta instalado.                          --

select case
         when q.ya_fcdvt66 > 0 then 'YA TIENE FCDVT-66'
         when q.lineas = 6760
          and q.largo between 429077 and 429079
          and q.marcas = 6 then 'IGUAL AL CLON: usar 03_pkg_faco_f8_int_sap_body.sql'
         else 'DISTINTO AL CLON: aplicar 03_parche_PRC_LOGDET_F8.diff a mano'
       end as veredicto,
       q.lineas, q.largo, q.marcas, q.ya_fcdvt66
  from (select count(*) as lineas,
               sum(length(s.text)) as largo,
               sum(case
                     when s.line = 5702 and s.text like '%PROCEDURE PRC_LOGDET_F8(%' then 1
                     when s.line = 5739 and s.text like '%TIPO_NIF      VARCHAR2(50);%' then 1
                     when s.line = 5767 and s.text like '%SELECT t.mov_clave_banco, t.mov_rut, t.mov_cta_bco, t.mov_pobl,%' then 1
                     when s.line = 5769 and s.text like '%t.Mov_Region, t.Mov_Tipo_Nif%' then 1
                     when s.line = 5830 and s.text like '%XMLElement("PersonaFisica",'''')%' then 1
                     when s.line = 6117 and s.text like '%END PRC_LOGDET_F8;%' then 1
                     else 0
                   end) as marcas,
               sum(case when lower(s.text) like '%mov_control_bancos%' then 1 else 0 end) as ya_fcdvt66
          from user_source s
         where s.name = 'PKG_FACO_F8_INT_SAP'
           and s.type = 'PACKAGE BODY') q;

prompt === Q3b. Lineas de referencia (para comparar a ojo si Q3 da DISTINTO) =====

select s.line, s.text
  from user_source s
 where s.name = 'PKG_FACO_F8_INT_SAP'
   and s.type = 'PACKAGE BODY'
   and s.line in (5702, 5739, 5767, 5769, 5830, 6117)
 order by s.line;

prompt === Q4. Estado del package (esperado: VALID en PACKAGE y PACKAGE BODY) =====

select o.object_name, o.object_type, o.status, o.last_ddl_time
  from user_objects o
 where o.object_name = 'PKG_FACO_F8_INT_SAP'
 order by o.object_type;

prompt === Q5. Juego de caracteres de la base (para NLS_LANG del paso 03) ========
prompt -- El 03 va en ISO-8859-1: con WE8ISO8859P1 usar                           --
prompt -- NLS_LANG=AMERICAN_AMERICA.WE8ISO8859P1 en SQL*Plus.                      --

select p.parameter, p.value
  from nls_database_parameters p
 where p.parameter in ('NLS_CHARACTERSET', 'NLS_NCHAR_CHARACTERSET');

prompt === Q6. Giros ACH de FACO por estado de envio (informativo) ===============
prompt -- Los ya creados quedan con MOV_CONTROL_BANCOS nulo: si todavia no se    --
prompt -- enviaron a SAP, llegan con <ClaveControlBancos/> vacio salvo que se     --
prompt -- modifiquen en Form61 (al grabar se exige el campo).                     --

select e.a_estado, count(*) as giros_ach
  from sap_enviados_faco e
 where e.a_movimiento = 'CRACH'
 group by e.a_estado
 order by e.a_estado;
