-- =====================================================================
-- FCDVT-1 - Paso 02: tablas de la carga masiva de cierres Z (Falabella Chile)
-- xintec-nruz 23-11-2026
-- v2 xintec-nruz 15-12-2026: DET con los 84 conceptos del VTA_PAINT_Z CHI de
--   PRODUCCION (antes 92, tomados de test). En un ambiente donde la DET ya
--   existe con 92 montos (test, desarrollo) se corrige con 07_migra_det_92a84.sql.
-- v2.2 xintec-nruz 16-12-2026: DDL directo (create table / index / sequence),
--   sin bloque PL/SQL ni execute immediate (antes: procedimiento "crea" con
--   marca {P} de prefijo; Chile no lleva prefijo).
--   NO es reejecutable: si un objeto ya existe, Oracle responde ORA-00955
--   ("name is already used by an existing object") y se sigue con el
--   siguiente (INSTALAR.sql no corta por error). Para recrearlas: antes,
--   99_rollback.sql parte B.
--
-- Chile (Flg_Pais$ = "CHI"): tablas SIN prefijo (VTA_CARGA_Z_*).
-- Las usa PKG_F8_CARGA_MASIVA_Z (Buscar, pasos 03/04) y PKG_F8_GRABA_MASIVA_Z
-- (Cargar, pasos 04b/04c), llamados desde Form174 (botones Buscar y Cargar).
--
--   VTA_CARGA_Z_DET : una fila por linea del CSV, ya separada y tipada (84 montos)
--   VTA_CARGA_Z_RES : resumen por fecha / local / terminal (grilla)
--   VTA_CARGA_Z_LOG : log por carga (INICIO, errores por fila/campo, FIN)
--   SEQ_VTA_CARGA_Z y SEQ_VTA_CARGA_Z_LOG
--
-- Buscar no graba cierres; Cargar (prc_graba) graba en VTA_LIBVTA /
-- VTA_ZZZ / VTA_TERMSTAT los grupos CARGADO.
--
-- res_estado: PENDIENTE / ERROR / CARGADO / GRABADO.
-- log_etapa: INICIO, LECTURA, VALIDACION, RESUMEN, GRABADO, FIN, ERROR.
-- =====================================================================

prompt === 1. VTA_CARGA_Z_DET (una fila por linea del CSV) ===
create table VTA_CARGA_Z_DET (
  det_carga           number          not null,
  det_linea           number          not null,
  det_texto           varchar2(4000),
  det_fecha           date,
  det_local           number,
  det_terminal        number,
  det_hora            varchar2(5),
  det_secuencia       number,
  det_num_boleta      number,
  det_vendedor        number,
  det_cont_repo       number,
  det_tipo_carga      varchar2(20),
  -- 84 conceptos: vta_cmp_asoc de VTA_PAINT_Z CHI de produccion
  -- (pop_up = 0), en orden vta_order_z = columnas 10 a 93 del CSV
  VTA_MONTOBOL                   number,
  VTA_MONTONCR                   number,
  VTA_MONTOFAC                   number,
  VTA_MONTONDB                   number,
  REC_MTOTALGUIA                 number,
  REC_MEFECTIVOPOS               number,
  REC_MCHKDIA                    number,
  REC_MCHKFECHA                  number,
  REC_MTRANSBANK                 number,
  REC_MAEXPRESS                  number,
  REC_MSODIMAC                   number,
  REC_MCMR                       number,
  REC_MRECTERCERO                number,
  REC_MTREGALO                   number,
  REC_MTOTCONVENIO               number,
  REC_MGIFTGEXT                  number,
  REC_MTOTFACXCOB                number,
  REC_MTDE                       number,
  REC_MTICKETEDENRED             number,
  REC_MTICKETSODEXO              number,
  REC_MGUIACANJEPUNTOS           number,
  REC_MDOTACIONES                number,
  REC_MRETIROS                   number,
  REC_MATESORAMIENTO             number,
  REC_MABONOCMR                  number,
  REC_MTOTSIF                    number,
  REC_MTOTEMPRESA                number,
  REC_MAVANCECMR                 number,
  REC_MRECAUDACION               number,
  REC_MTRANSFERENCIA             number,
  REC_MREVERSATRANS              number,
  REC_MRETIROTRANS               number,
  REC_MTRANSFERENCIAINT          number,
  REC_MREVERSATRANSINT           number,
  REC_MRETIROTRANSINT            number,
  REC_MATRFEFEC                  number,
  REC_MATRFCHK                   number,
  REC_MATRFCMR                   number,
  REC_MATRFCRE                   number,
  REC_MATRFDEB                   number,
  REC_MREVATRFEFEC               number,
  REC_MREVATRFCMR                number,
  REC_MREVATRFCHK                number,
  REC_MTOTMISCELANEO             number,
  REC_MABONOTDE                  number,
  REC_MREVABONOTDE               number,
  REC_MTRASPASOTDE               number,
  REC_PAGOKIOSCO                 number,
  REC_REVPAGOKIOSCO              number,
  REC_MSELLOSVRD                 number,
  REC_MEMPRELACION               number,
  REC_MENTRADAS                  number,
  REC_MMOVISTAR                  number,
  REC_MENTEL                     number,
  REC_MCLARO                     number,
  REC_MBLUETEL                   number,
  REC_MWPLANNER                  number,
  REC_MDEVTDENOVIOS              number,
  REC_MPATENTES                  number,
  REC_MSERVICIOS                 number,
  REC_MDONACIONESVUELTO          number,
  REC_MREVEMPRELACION            number,
  REC_MREVENTRADAS               number,
  REC_MREVWPLANNER               number,
  REC_MREVDEVTDENOV              number,
  REC_MREVELITDENOV              number,
  REC_MREVPATENTES               number,
  REC_MREVSERVICIOS              number,
  REC_MREVDONACVUELTO            number,
  REC_MCANJEPUNTOS               number,
  REC_MREVCANJEPUNTOS            number,
  REC_MCANJEPUNTOSPESOS          number,
  REC_MREVCANJEPUNTOSPESOS       number,
  REC_RECTERCEROLINIO            number,
  REC_ECOM                       number,
  REC_DEVRECTERCEROLINIO         number,
  REC_MRECTERCEROCONNECT         number,
  REC_MCHKFALA                   number,
  REC_MQUICKPAYCMR               number,
  REC_MQUICKPAYBCO               number,
  REC_MTICKETREGNOV              number,
  REC_MREVTICKETREGNOV           number,
  REC_MTOTALPESO                 number,
  REC_FPAY                       number,
  det_total           number,
  det_estado          varchar2(10)    not null,
  det_fechahora       date            default sysdate not null,
  constraint PK_VTA_CARGA_Z_DET primary key (det_carga, det_linea)
);

prompt === 2. VTA_CARGA_Z_RES (resumen por fecha / local / terminal) ===
create table VTA_CARGA_Z_RES (
  res_carga           number          not null,
  res_fecha           date            not null,
  res_local           number          not null,
  res_terminal        number          not null,
  res_cant_z          number          not null,
  res_total_z         number,
  res_lin_error       number          not null,
  res_estado          varchar2(20)    not null,
  res_mensaje         varchar2(1000),
  res_usuario         varchar2(50),
  res_fechahora       date            default sysdate not null,
  constraint PK_VTA_CARGA_Z_RES primary key (res_carga, res_fecha, res_local, res_terminal)
);

prompt === 3. VTA_CARGA_Z_LOG (log por carga) ===
create table VTA_CARGA_Z_LOG (
  log_id              number          not null,
  log_carga           number          not null,
  log_linea           number,
  log_etapa           varchar2(20)    not null,
  log_campo           varchar2(30),
  log_valor           varchar2(200),
  log_motivo          varchar2(1000),
  log_usuario         varchar2(50),
  log_fechahora       date            default sysdate not null,
  constraint PK_VTA_CARGA_Z_LOG primary key (log_id)
);

create index IND_VTA_CARGA_Z_LOG_01 on VTA_CARGA_Z_LOG (log_carga, log_linea);

prompt === 4. Secuencias ===
create sequence SEQ_VTA_CARGA_Z     start with 1 increment by 1 nocache nocycle;
create sequence SEQ_VTA_CARGA_Z_LOG start with 1 increment by 1 nocache nocycle;

prompt === Verificacion: objetos (esperado: 6 filas, todas VALID) ===
select object_name, object_type, status
  from user_objects
 where object_name in ('VTA_CARGA_Z_DET', 'VTA_CARGA_Z_RES', 'VTA_CARGA_Z_LOG',
                       'IND_VTA_CARGA_Z_LOG_01', 'SEQ_VTA_CARGA_Z', 'SEQ_VTA_CARGA_Z_LOG')
 order by object_type, object_name;

prompt === Verificacion: montos de VTA_CARGA_Z_DET (esperado: 84) ===
select count(*) montos
  from user_tab_columns
 where table_name = 'VTA_CARGA_Z_DET'
   and (column_name like 'REC\_%' escape '\' or column_name like 'VTA\_%' escape '\');
