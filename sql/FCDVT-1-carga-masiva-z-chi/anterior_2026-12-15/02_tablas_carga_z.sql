-- =====================================================================
-- FCDVT-1 - Paso 02: tablas de la carga masiva de cierres Z (Falabella Chile)
-- xintec-nruz 23-11-2026
-- Chile (Flg_Pais$ = "CHI"): tablas SIN prefijo (VTA_CARGA_Z_*).
-- Las usa PKG_F8_CARGA_MASIVA_Z (Buscar, pasos 03/04) y PKG_F8_GRABA_MASIVA_Z
-- (Cargar, pasos 04b/04c), llamados desde Form174 (botones Buscar y Cargar).
--
--   VTA_CARGA_Z_DET : una fila por linea del CSV, ya separada y tipada (92 montos)
--   VTA_CARGA_Z_RES : resumen por fecha / local / terminal (grilla)
--   VTA_CARGA_Z_LOG : log por carga (INICIO, errores por fila/campo, FIN)
--   SEQ_VTA_CARGA_Z y SEQ_VTA_CARGA_Z_LOG
--
-- Solo crea lo que NO existe. Buscar no graba cierres; Cargar (prc_graba)
-- graba en VTA_LIBVTA / VTA_ZZZ / VTA_TERMSTAT los grupos CARGADO.
--
-- res_estado: PENDIENTE / ERROR / CARGADO / GRABADO.
-- log_etapa: INICIO, LECTURA, VALIDACION, RESUMEN, GRABADO, FIN, ERROR.
-- =====================================================================
set serveroutput on

declare
  v_prefijo varchar2(10) := '';   -- EDITAR: Chile = '' (sin prefijo)
  v_p       varchar2(10);

  procedure crea (p_nombre in varchar2, p_tipo in varchar2, p_ddl in varchar2) is
    v_n number;
  begin
    select count(*) into v_n from user_objects
     where object_name = p_nombre and object_type = p_tipo;
    if v_n > 0 then
      dbms_output.put_line('Ya existe, no se crea: ' || p_tipo || ' ' || p_nombre);
    else
      execute immediate replace(p_ddl, '{P}', v_p);
      dbms_output.put_line('Creado: ' || p_tipo || ' ' || p_nombre);
    end if;
  end crea;
begin
  v_p := upper(trim(v_prefijo));

  crea('VTA_' || v_p || 'CARGA_Z_DET', 'TABLE', q'[
create table VTA_{P}CARGA_Z_DET (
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
  REC_MCHKFALA                   number,
  REC_MTREGALO                   number,
  REC_MTOTCONVENIO               number,
  REC_MGIFTGEXT                  number,
  REC_MTOTFACXCOB                number,
  REC_MTDE                       number,
  REC_MTICKETRESTAURANT          number,
  REC_MTICKETEDENRED             number,
  REC_MTICKETSODEXO              number,
  REC_MGUIACANJEPUNTOS           number,
  REC_MDOTACIONES                number,
  REC_MRETIROS                   number,
  REC_MATESORAMIENTO             number,
  REC_MABONOCMR                  number,
  REC_MTOTSIF                    number,
  REC_MPAGOGIFTCORP              number,
  REC_MTOTPAGOBANCO              number,
  REC_MRECAUDACION               number,
  REC_MAVANCECMR                 number,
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
  REC_MTOTALREVTRF               number,
  REC_MREVATRFEFEC               number,
  REC_MREVATRFCMR                number,
  REC_MREVATRFCHK                number,
  REC_MREVABONOTDE               number,
  REC_MABONOTDE                  number,
  REC_MTRASPASOTDE               number,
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
  REC_MRECTERCERO                number,
  REC_RECTERCEROLINIO            number,
  REC_ECOM                       number,
  REC_DEVRECTERCEROLINIO         number,
  REC_MRECTERCEROCONNECT         number,
  REC_MTICKETREGNOV              number,
  REC_MREVTICKETREGNOV           number,
  REC_MQUICKPAYCMR               number,
  REC_MQUICKPAYBCO               number,
  REC_MTOTALPESO                 number,
  REC_FPAY                       number,
  REC_APP                        number,
  REC_JVALDEZ                    number,
  REC_FAZZIL                     number,
  REC_RAPPI                      number,
  REC_PEDIDOSYA                  number,
  REC_SODEXO                     number,
  REC_UBEREATS                   number,
  REC_CORNERSHOP                 number,
  det_total           number,
  det_estado          varchar2(10)    not null,
  det_fechahora       date            default sysdate not null,
  constraint PK_VTA_{P}CARGA_Z_DET primary key (det_carga, det_linea)
)]');

  crea('VTA_' || v_p || 'CARGA_Z_RES', 'TABLE', q'[
create table VTA_{P}CARGA_Z_RES (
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
  constraint PK_VTA_{P}CARGA_Z_RES primary key (res_carga, res_fecha, res_local, res_terminal)
)]');

  crea('VTA_' || v_p || 'CARGA_Z_LOG', 'TABLE', q'[
create table VTA_{P}CARGA_Z_LOG (
  log_id              number          not null,
  log_carga           number          not null,
  log_linea           number,
  log_etapa           varchar2(20)    not null,
  log_campo           varchar2(30),
  log_valor           varchar2(200),
  log_motivo          varchar2(1000),
  log_usuario         varchar2(50),
  log_fechahora       date            default sysdate not null,
  constraint PK_VTA_{P}CARGA_Z_LOG primary key (log_id)
)]');

  crea('IND_VTA_' || v_p || 'CARGA_Z_LOG_01', 'INDEX',
       'create index IND_VTA_{P}CARGA_Z_LOG_01 on VTA_{P}CARGA_Z_LOG (log_carga, log_linea)');

  crea('SEQ_VTA_' || v_p || 'CARGA_Z', 'SEQUENCE',
       'create sequence SEQ_VTA_{P}CARGA_Z start with 1 increment by 1 nocache nocycle');
  crea('SEQ_VTA_' || v_p || 'CARGA_Z_LOG', 'SEQUENCE',
       'create sequence SEQ_VTA_{P}CARGA_Z_LOG start with 1 increment by 1 nocache nocycle');
end;
/
