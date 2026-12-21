-- =====================================================================
-- FCDVT-1 - prueba_2026_12_17/verifica_sesion.sql  (SOLO LECTURA)
-- Sesion de prueba de la v2.1 (enfocada en produccion), solo INGRESAR.
-- GENERADO por arma_sesion.py: no editar a mano (salvo el bloque EDITAR).
-- Ejecutar en TEST como dueno de VTA_* (INTRANETTS), por bloques:
--   A: antes de Buscar/Cargar.  B: despues de Cargar la carga 1.
--   C: despues de Cargar la carga 2 (reemplazo de T1).
-- Las consultas "esperado: 0 filas" listan solo las diferencias (columna,
-- esperado, real); "(sin fila o nulo)" = no se grabo. Si se corre el
-- script entero antes de cargar, B y C muestran diferencias: es normal.
-- En DBeaver pide el valor de :v_fecha, :v_local, :v_carga1 y :v_carga2.
-- xintec-nruz 17-12-2026
-- =====================================================================
set linesize 250 pagesize 1000 feedback on serveroutput on
column columna format a40
column esperado format a20
column real format a20

variable v_fecha  varchar2(10)
variable v_local  number
variable v_carga1 number
variable v_carga2 number
-- EDITAR: fecha y local de la prueba; numero de carga 1 y 2 que informa Cargar
exec :v_fecha := '16-12-2026'; :v_local := 9001; :v_carga1 := 0; :v_carga2 := 0;

prompt ============================================================
prompt === BLOQUE A: ANTES DE BUSCAR / CARGAR ===
prompt ============================================================

prompt === A1. Fecha de la base (la fecha de la prueba debe ser ANTERIOR a hoy: fn_fecha) ===
select to_char(sysdate, 'dd-mm-yyyy hh24:mi') hoy,
       case when to_date(:v_fecha, 'dd-mm-yyyy') < trunc(sysdate) then 'OK' else 'ERROR: la fecha no es anterior a hoy' end fecha_prueba
  from dual;

prompt === A2. Objetos de la carga (esperado: todos VALID) ===
select object_name, object_type, status
  from user_objects
 where object_name in ('PKG_F8_CARGA_MASIVA_Z', 'PKG_F8_GRABA_MASIVA_Z',
                       'VTA_CARGA_Z_DET', 'VTA_CARGA_Z_RES', 'VTA_CARGA_Z_LOG')
 order by object_name, object_type;

prompt === A3. Body de Cargar instalado = v2.1 (esperado: OK) ===
select case when count(*) > 0 then 'OK: PKG_F8_GRABA_MASIVA_Z es la v2.1'
            else 'FALTA: instalar ../04c_pkg_f8_graba_masiva_z_body.sql (v2.1)' end version
  from user_source
 where name = 'PKG_F8_GRABA_MASIVA_Z' and type = 'PACKAGE BODY'
   and text like '%v2.1 xintec-nruz 16-12-2026%';

prompt === A4. Los packages NO usan columnas de VTA_ZZZ que solo existen en test (esperado: 0 filas) ===
prompt === (si nombran una, en produccion no compilarian: ORA-00904) ===
select name, type, line, trim(text) texto
  from user_source
 where name in ('PKG_F8_CARGA_MASIVA_Z', 'PKG_F8_GRABA_MASIVA_Z')
   and ltrim(text) not like '--%'
   and regexp_like(upper(text),
       '(^|[^A-Z0-9_#$])(REC_MPAGOGIFTCORP|REC_JVALDEZ|REC_FAZZIL|REC_RAPPI|REC_PEDIDOSYA|REC_SODEXO|REC_UBEREATS|REC_CORNERSHOP|REC_APP)([^A-Z0-9_#$]|$)')
 order by name, type, line;

prompt === A5. Encabezado del package = encabezado de los CSV de la sesion (esperado: OK) ===
select case when PKG_F8_CARGA_MASIVA_Z.fn_encabezado('CHI') =
         'FECHA;LOCAL;TERMINAL;HORA;SECUENCIA;NUM_BOLETA;VENDEDOR;CONT_REPOSICION;' ||
         'TIPO_CARGA;VTA_MONTOBOL;VTA_MONTONCR;VTA_MONTOFAC;VTA_MONTONDB;REC_MTOTALGUIA;REC_MEFECTIVOPOS;REC_MCHKDIA;' ||
         'REC_MCHKFECHA;REC_MTRANSBANK;REC_MAEXPRESS;REC_MSODIMAC;REC_MCMR;REC_MRECTERCERO;REC_MTREGALO;REC_MTOTCONVENIO;' ||
         'REC_MGIFTGEXT;REC_MTOTFACXCOB;REC_MTDE;REC_MTICKETEDENRED;REC_MTICKETSODEXO;REC_MGUIACANJEPUNTOS;REC_MDOTACIONES;REC_MRETIROS;' ||
         'REC_MATESORAMIENTO;REC_MABONOCMR;REC_MTOTSIF;REC_MTOTEMPRESA;REC_MAVANCECMR;REC_MRECAUDACION;REC_MTRANSFERENCIA;REC_MREVERSATRANS;' ||
         'REC_MRETIROTRANS;REC_MTRANSFERENCIAINT;REC_MREVERSATRANSINT;REC_MRETIROTRANSINT;REC_MATRFEFEC;REC_MATRFCHK;REC_MATRFCMR;REC_MATRFCRE;' ||
         'REC_MATRFDEB;REC_MREVATRFEFEC;REC_MREVATRFCMR;REC_MREVATRFCHK;REC_MTOTMISCELANEO;REC_MABONOTDE;REC_MREVABONOTDE;REC_MTRASPASOTDE;' ||
         'REC_PAGOKIOSCO;REC_REVPAGOKIOSCO;REC_MSELLOSVRD;REC_MEMPRELACION;REC_MENTRADAS;REC_MMOVISTAR;REC_MENTEL;REC_MCLARO;' ||
         'REC_MBLUETEL;REC_MWPLANNER;REC_MDEVTDENOVIOS;REC_MPATENTES;REC_MSERVICIOS;REC_MDONACIONESVUELTO;REC_MREVEMPRELACION;REC_MREVENTRADAS;' ||
         'REC_MREVWPLANNER;REC_MREVDEVTDENOV;REC_MREVELITDENOV;REC_MREVPATENTES;REC_MREVSERVICIOS;REC_MREVDONACVUELTO;REC_MCANJEPUNTOS;REC_MREVCANJEPUNTOS;' ||
         'REC_MCANJEPUNTOSPESOS;REC_MREVCANJEPUNTOSPESOS;REC_RECTERCEROLINIO;REC_ECOM;REC_DEVRECTERCEROLINIO;REC_MRECTERCEROCONNECT;REC_MCHKFALA;REC_MQUICKPAYCMR;' ||
         'REC_MQUICKPAYBCO;REC_MTICKETREGNOV;REC_MREVTICKETREGNOV;REC_MTOTALPESO;REC_FPAY'
       then 'OK' else 'DISTINTO: el package no es el de 93 columnas' end encabezado
  from dual;

prompt === A6. VTA_PAINT_Z CHI = produccion (esperado: 100 filas, 84 conceptos, 9 totales) ===
prompt === (detalle completo: ../00_prechecks.sql secciones 11 a 15) ===
select count(*) filas,
       sum(case when vta_pop_up = 0 and vta_cmp_asoc is not null then 1 else 0 end) conceptos,
       sum(case when vta_pop_up = 3 then 1 else 0 end) totales
  from vta_paint_z
 where vta_localiz = 'CHI';

prompt === A7. Terminales 1, 10 y 12 vigentes en la fecha (esperado: 3 filas) ===
select t.ter_local, t.ter_terminal, t.ter_estado,
       to_char(t.ter_fechalta, 'dd-mm-yyyy') alta, to_char(t.ter_fechabaja, 'dd-mm-yyyy') baja
  from vta_terminales t
 where t.ter_local = :v_local
   and t.ter_terminal in (1, 10, 12)
   and (t.ter_fechabaja >= to_date(:v_fecha, 'dd-mm-yyyy') or t.ter_fechabaja is null)
 order by t.ter_terminal;

prompt === A8. TERMSTAT del terminal-dia (esperado: 0 filas en la primera pasada; nunca estado 1 o 2) ===
select ter_local, ter_terminal, ter_estado, ter_cerradopor
  from vta_termstat
 where ter_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and ter_local = :v_local and ter_terminal in (1, 10, 12)
 order by ter_terminal;

prompt === A9. Z (F8) ya existentes ese dia (esperado: 0 filas; Cargar las reemplaza) ===
select vta_terminal, vta_secuencia, vta_techkey, vta_totalvta, vta_traspasado_por
  from vta_libvta
 where vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local
   and vta_terminal in (1, 10, 12) and vta_tiporeg = 'F8'
 order by vta_terminal, vta_secuencia;

prompt === A10. VTA_TARJ y VTA_MOVDET 'AL' del terminal-dia (informativo: 0 en la primera pasada; ===
prompt === si se repite la sesion quedan los de la anterior y los triggers los actualizan) ===
select 'TARJ' tabla, vta_terminal terminal, vta_cod_tarj codigo, vta_monto_z monto
  from vta_tarj
 where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal in (1, 10, 12)
union all
select 'MOVDET AL', mov_terminal, mov_secuencia, mov_monto
  from vta_movdet
 where mov_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and mov_local = :v_local and mov_terminal in (1, 10, 12)
   and mov_tipomov = 'AL'
 order by 1, 2, 3;

prompt ============================================================
prompt === BLOQUE B: DESPUES DE CARGAR LA CARGA 1 (:v_carga1) ===
prompt ============================================================

prompt === B1. Resumen de la carga 1: T1 y T10 GRABADO, T12 ERROR por descuadre (esperado: 0 filas) ===
select columna, esperado, nvl(real, '(sin fila o nulo)') real
  from (
        select 'grupos de la carga' columna, '3' esperado, (select to_char(count(*)) from vta_carga_z_res where res_carga = :v_carga1) real from dual union all
        select 'T1 RES_ESTADO' columna, 'GRABADO' esperado, (select max(res_estado) from vta_carga_z_res where res_carga = :v_carga1 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 1) real from dual union all
        select 'T1 RES_MENSAJE' columna, 'Grabado: Z' esperado, (select max(res_mensaje) from vta_carga_z_res where res_carga = :v_carga1 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 1) real from dual union all
        select 'T1 RES_CANT_Z' columna, '1' esperado, (select to_char(max(res_cant_z)) from vta_carga_z_res where res_carga = :v_carga1 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 1) real from dual union all
        select 'T1 RES_TOTAL_Z' columna, '60060' esperado, (select to_char(max(res_total_z)) from vta_carga_z_res where res_carga = :v_carga1 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 1) real from dual union all
        select 'T10 RES_ESTADO' columna, 'GRABADO' esperado, (select max(res_estado) from vta_carga_z_res where res_carga = :v_carga1 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 10) real from dual union all
        select 'T10 RES_MENSAJE' columna, 'Grabado: Z' esperado, (select max(res_mensaje) from vta_carga_z_res where res_carga = :v_carga1 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 10) real from dual union all
        select 'T10 RES_CANT_Z' columna, '1' esperado, (select to_char(max(res_cant_z)) from vta_carga_z_res where res_carga = :v_carga1 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 10) real from dual union all
        select 'T10 RES_TOTAL_Z' columna, '300000' esperado, (select to_char(max(res_total_z)) from vta_carga_z_res where res_carga = :v_carga1 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 10) real from dual union all
        select 'T12 RES_ESTADO' columna, 'ERROR' esperado, (select max(res_estado) from vta_carga_z_res where res_carga = :v_carga1 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 12) real from dual union all
        select 'T12 RES_MENSAJE' columna, 'Z descuadrada: diferencia -7.' esperado, (select max(res_mensaje) from vta_carga_z_res where res_carga = :v_carga1 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 12) real from dual union all
        select 'T12 RES_CANT_Z' columna, '1' esperado, (select to_char(max(res_cant_z)) from vta_carga_z_res where res_carga = :v_carga1 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 12) real from dual union all
        select 'T12 RES_TOTAL_Z' columna, '60067' esperado, (select to_char(max(res_total_z)) from vta_carga_z_res where res_carga = :v_carga1 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 12) real from dual
       )
 where real is null or real <> esperado;

prompt === B2. Log de la carga 1 (informativo: INICIO, RESUMEN del T12, GRABADO, FIN) ===
select log_linea, log_etapa, log_campo, log_valor, log_motivo
  from vta_carga_z_log
 where log_carga = :v_carga1
 order by log_id;

prompt === B3. VTA_LIBVTA de T1 (Z completa) y T10 (Z minima) (esperado: 0 filas) ===
with l as (
  select l.*
    from vta_libvta l
   where l.vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy')
     and l.vta_local = :v_local
     and l.vta_tiporeg = 'F8' and l.vta_secuencia = 99 and l.vta_estado = 'A')
select columna, esperado, nvl(real, '(sin fila o nulo)') real
  from (
        select 'T1 filas F8 en libvta' columna, '1' esperado, (select to_char(count(*)) from vta_libvta where vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 1 and vta_tiporeg = 'F8') real from dual union all
        select 'T1 VTA_MONTOBOL' columna, '10010' esperado, (select to_char(VTA_MONTOBOL) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_MONTONCR' columna, '11011' esperado, (select to_char(VTA_MONTONCR) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_MONTOFAC' columna, '12012' esperado, (select to_char(VTA_MONTOFAC) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_MONTONDB' columna, '13013' esperado, (select to_char(VTA_MONTONDB) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_MMONTONDB' columna, '13013' esperado, (select to_char(VTA_MMONTONDB) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_MONTOGUIA' columna, '14014' esperado, (select to_char(VTA_MONTOGUIA) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_TOTALVTA' columna, '60060' esperado, (select to_char(VTA_TOTALVTA) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_RECAUDACION' columna, '147147' esperado, (select to_char(VTA_RECAUDACION) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_REVRECAUDA' columna, '149149' esperado, (select to_char(VTA_REVRECAUDA) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_FECHA' columna, '16-12-2026' esperado, (select to_char(vta_fecha, 'dd-mm-yyyy') from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_HORA' columna, '2100' esperado, (select to_char(vta_hora) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_SECUENCIA_SRX' columna, '102' esperado, (select to_char(vta_secuencia_srx) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_BOLFINAL' columna, '5002' esperado, (select to_char(vta_bolfinal) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_VENDEDOR' columna, '93343' esperado, (select to_char(vta_vendedor) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_CREPO_INICIAL' columna, '2918' esperado, (select to_char(vta_crepo_inicial) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_CREPO_FINAL' columna, '2918' esperado, (select to_char(vta_crepo_final) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_TIPOF8' columna, 'N' esperado, (select to_char(vta_tipof8) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_TRASPASADO_POR' columna, 'C_MASIVA' esperado, (select to_char(vta_traspasado_por) from l where vta_terminal = 1) real from dual union all
        select 'T10 filas F8 en libvta' columna, '1' esperado, (select to_char(count(*)) from vta_libvta where vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 10 and vta_tiporeg = 'F8') real from dual union all
        select 'T10 VTA_MONTOBOL' columna, '300000' esperado, (select to_char(VTA_MONTOBOL) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_MONTONCR' columna, '0' esperado, (select to_char(VTA_MONTONCR) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_MONTOFAC' columna, '0' esperado, (select to_char(VTA_MONTOFAC) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_MONTONDB' columna, '0' esperado, (select to_char(VTA_MONTONDB) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_MMONTONDB' columna, '0' esperado, (select to_char(VTA_MMONTONDB) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_MONTOGUIA' columna, '0' esperado, (select to_char(VTA_MONTOGUIA) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_TOTALVTA' columna, '300000' esperado, (select to_char(VTA_TOTALVTA) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_RECAUDACION' columna, '0' esperado, (select to_char(VTA_RECAUDACION) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_REVRECAUDA' columna, '0' esperado, (select to_char(VTA_REVRECAUDA) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_FECHA' columna, '16-12-2026' esperado, (select to_char(vta_fecha, 'dd-mm-yyyy') from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_HORA' columna, '2100' esperado, (select to_char(vta_hora) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_SECUENCIA_SRX' columna, '102' esperado, (select to_char(vta_secuencia_srx) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_BOLFINAL' columna, '5003' esperado, (select to_char(vta_bolfinal) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_VENDEDOR' columna, '93343' esperado, (select to_char(vta_vendedor) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_CREPO_INICIAL' columna, '2918' esperado, (select to_char(vta_crepo_inicial) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_CREPO_FINAL' columna, '2918' esperado, (select to_char(vta_crepo_final) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_TIPOF8' columna, 'N' esperado, (select to_char(vta_tipof8) from l where vta_terminal = 10) real from dual union all
        select 'T10 VTA_TRASPASADO_POR' columna, 'C_MASIVA' esperado, (select to_char(vta_traspasado_por) from l where vta_terminal = 10) real from dual
       )
 where real is null or real <> esperado;

prompt === B4. VTA_ZZZ de T1: 80 conceptos de produccion, 9 totales de Form19 y diferencia 0 (esperado: 0 filas) ===
with zz as (
  select l.vta_terminal term, z.*
    from vta_zzz z, vta_libvta l
   where l.vta_techkey = z.rec_techkey
     and l.vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy')
     and l.vta_local = :v_local
     and l.vta_tiporeg = 'F8' and l.vta_secuencia = 99 and l.vta_estado = 'A')
select columna, esperado, nvl(real, '(sin fila o nulo)') real
  from (
        select 'T1 REC_MTOTALGUIA' columna, '14014' esperado, (select to_char(REC_MTOTALGUIA) from zz where term = 1) real from dual union all
        select 'T1 REC_MEFECTIVOPOS' columna, '1611610' esperado, (select to_char(REC_MEFECTIVOPOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MCHKDIA' columna, '16016' esperado, (select to_char(REC_MCHKDIA) from zz where term = 1) real from dual union all
        select 'T1 REC_MCHKFECHA' columna, '17017' esperado, (select to_char(REC_MCHKFECHA) from zz where term = 1) real from dual union all
        select 'T1 REC_MTRANSBANK' columna, '18018' esperado, (select to_char(REC_MTRANSBANK) from zz where term = 1) real from dual union all
        select 'T1 REC_MAEXPRESS' columna, '19019' esperado, (select to_char(REC_MAEXPRESS) from zz where term = 1) real from dual union all
        select 'T1 REC_MSODIMAC' columna, '20020' esperado, (select to_char(REC_MSODIMAC) from zz where term = 1) real from dual union all
        select 'T1 REC_MCMR' columna, '21021' esperado, (select to_char(REC_MCMR) from zz where term = 1) real from dual union all
        select 'T1 REC_MRECTERCERO' columna, '22022' esperado, (select to_char(REC_MRECTERCERO) from zz where term = 1) real from dual union all
        select 'T1 REC_MTREGALO' columna, '23023' esperado, (select to_char(REC_MTREGALO) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTCONVENIO' columna, '24024' esperado, (select to_char(REC_MTOTCONVENIO) from zz where term = 1) real from dual union all
        select 'T1 REC_MGIFTGEXT' columna, '25025' esperado, (select to_char(REC_MGIFTGEXT) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTFACXCOB' columna, '26026' esperado, (select to_char(REC_MTOTFACXCOB) from zz where term = 1) real from dual union all
        select 'T1 REC_MTDE' columna, '27027' esperado, (select to_char(REC_MTDE) from zz where term = 1) real from dual union all
        select 'T1 REC_MTICKETEDENRED' columna, '28028' esperado, (select to_char(REC_MTICKETEDENRED) from zz where term = 1) real from dual union all
        select 'T1 REC_MTICKETSODEXO' columna, '29029' esperado, (select to_char(REC_MTICKETSODEXO) from zz where term = 1) real from dual union all
        select 'T1 REC_MGUIACANJEPUNTOS' columna, '30030' esperado, (select to_char(REC_MGUIACANJEPUNTOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MDOTACIONES' columna, '31031' esperado, (select to_char(REC_MDOTACIONES) from zz where term = 1) real from dual union all
        select 'T1 REC_MRETIROS' columna, '32032' esperado, (select to_char(REC_MRETIROS) from zz where term = 1) real from dual union all
        select 'T1 REC_MATESORAMIENTO' columna, '33033' esperado, (select to_char(REC_MATESORAMIENTO) from zz where term = 1) real from dual union all
        select 'T1 REC_MABONOCMR' columna, '34034' esperado, (select to_char(REC_MABONOCMR) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTSIF' columna, '35035' esperado, (select to_char(REC_MTOTSIF) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTEMPRESA' columna, '36036' esperado, (select to_char(REC_MTOTEMPRESA) from zz where term = 1) real from dual union all
        select 'T1 REC_MAVANCECMR' columna, '37037' esperado, (select to_char(REC_MAVANCECMR) from zz where term = 1) real from dual union all
        select 'T1 REC_MRECAUDACION' columna, '38038' esperado, (select to_char(REC_MRECAUDACION) from zz where term = 1) real from dual union all
        select 'T1 REC_MTRANSFERENCIA' columna, '39039' esperado, (select to_char(REC_MTRANSFERENCIA) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVERSATRANS' columna, '40040' esperado, (select to_char(REC_MREVERSATRANS) from zz where term = 1) real from dual union all
        select 'T1 REC_MRETIROTRANS' columna, '41041' esperado, (select to_char(REC_MRETIROTRANS) from zz where term = 1) real from dual union all
        select 'T1 REC_MTRANSFERENCIAINT' columna, '42042' esperado, (select to_char(REC_MTRANSFERENCIAINT) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVERSATRANSINT' columna, '43043' esperado, (select to_char(REC_MREVERSATRANSINT) from zz where term = 1) real from dual union all
        select 'T1 REC_MRETIROTRANSINT' columna, '44044' esperado, (select to_char(REC_MRETIROTRANSINT) from zz where term = 1) real from dual union all
        select 'T1 REC_MATRFEFEC' columna, '45045' esperado, (select to_char(REC_MATRFEFEC) from zz where term = 1) real from dual union all
        select 'T1 REC_MATRFCHK' columna, '46046' esperado, (select to_char(REC_MATRFCHK) from zz where term = 1) real from dual union all
        select 'T1 REC_MATRFCMR' columna, '47047' esperado, (select to_char(REC_MATRFCMR) from zz where term = 1) real from dual union all
        select 'T1 REC_MATRFCRE' columna, '48048' esperado, (select to_char(REC_MATRFCRE) from zz where term = 1) real from dual union all
        select 'T1 REC_MATRFDEB' columna, '49049' esperado, (select to_char(REC_MATRFDEB) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVATRFEFEC' columna, '50050' esperado, (select to_char(REC_MREVATRFEFEC) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVATRFCMR' columna, '51051' esperado, (select to_char(REC_MREVATRFCMR) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVATRFCHK' columna, '52052' esperado, (select to_char(REC_MREVATRFCHK) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTMISCELANEO' columna, '53053' esperado, (select to_char(REC_MTOTMISCELANEO) from zz where term = 1) real from dual union all
        select 'T1 REC_MABONOTDE' columna, '54054' esperado, (select to_char(REC_MABONOTDE) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVABONOTDE' columna, '55055' esperado, (select to_char(REC_MREVABONOTDE) from zz where term = 1) real from dual union all
        select 'T1 REC_MTRASPASOTDE' columna, '56056' esperado, (select to_char(REC_MTRASPASOTDE) from zz where term = 1) real from dual union all
        select 'T1 REC_PAGOKIOSCO' columna, '57057' esperado, (select to_char(REC_PAGOKIOSCO) from zz where term = 1) real from dual union all
        select 'T1 REC_REVPAGOKIOSCO' columna, '58058' esperado, (select to_char(REC_REVPAGOKIOSCO) from zz where term = 1) real from dual union all
        select 'T1 REC_MSELLOSVRD' columna, '59059' esperado, (select to_char(REC_MSELLOSVRD) from zz where term = 1) real from dual union all
        select 'T1 REC_MEMPRELACION' columna, '60060' esperado, (select to_char(REC_MEMPRELACION) from zz where term = 1) real from dual union all
        select 'T1 REC_MENTRADAS' columna, '61061' esperado, (select to_char(REC_MENTRADAS) from zz where term = 1) real from dual union all
        select 'T1 REC_MMOVISTAR' columna, '62062' esperado, (select to_char(REC_MMOVISTAR) from zz where term = 1) real from dual union all
        select 'T1 REC_MENTEL' columna, '63063' esperado, (select to_char(REC_MENTEL) from zz where term = 1) real from dual union all
        select 'T1 REC_MCLARO' columna, '64064' esperado, (select to_char(REC_MCLARO) from zz where term = 1) real from dual union all
        select 'T1 REC_MBLUETEL' columna, '65065' esperado, (select to_char(REC_MBLUETEL) from zz where term = 1) real from dual union all
        select 'T1 REC_MWPLANNER' columna, '66066' esperado, (select to_char(REC_MWPLANNER) from zz where term = 1) real from dual union all
        select 'T1 REC_MDEVTDENOVIOS' columna, '67067' esperado, (select to_char(REC_MDEVTDENOVIOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MPATENTES' columna, '68068' esperado, (select to_char(REC_MPATENTES) from zz where term = 1) real from dual union all
        select 'T1 REC_MSERVICIOS' columna, '69069' esperado, (select to_char(REC_MSERVICIOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MDONACIONESVUELTO' columna, '70070' esperado, (select to_char(REC_MDONACIONESVUELTO) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVEMPRELACION' columna, '71071' esperado, (select to_char(REC_MREVEMPRELACION) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVENTRADAS' columna, '72072' esperado, (select to_char(REC_MREVENTRADAS) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVWPLANNER' columna, '73073' esperado, (select to_char(REC_MREVWPLANNER) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVDEVTDENOV' columna, '74074' esperado, (select to_char(REC_MREVDEVTDENOV) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVELITDENOV' columna, '75075' esperado, (select to_char(REC_MREVELITDENOV) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVPATENTES' columna, '76076' esperado, (select to_char(REC_MREVPATENTES) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVSERVICIOS' columna, '77077' esperado, (select to_char(REC_MREVSERVICIOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVDONACVUELTO' columna, '78078' esperado, (select to_char(REC_MREVDONACVUELTO) from zz where term = 1) real from dual union all
        select 'T1 REC_MCANJEPUNTOS' columna, '79079' esperado, (select to_char(REC_MCANJEPUNTOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVCANJEPUNTOS' columna, '80080' esperado, (select to_char(REC_MREVCANJEPUNTOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MCANJEPUNTOSPESOS' columna, '81081' esperado, (select to_char(REC_MCANJEPUNTOSPESOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVCANJEPUNTOSPESOS' columna, '82082' esperado, (select to_char(REC_MREVCANJEPUNTOSPESOS) from zz where term = 1) real from dual union all
        select 'T1 REC_RECTERCEROLINIO' columna, '83083' esperado, (select to_char(REC_RECTERCEROLINIO) from zz where term = 1) real from dual union all
        select 'T1 REC_ECOM' columna, '84084' esperado, (select to_char(REC_ECOM) from zz where term = 1) real from dual union all
        select 'T1 REC_DEVRECTERCEROLINIO' columna, '85085' esperado, (select to_char(REC_DEVRECTERCEROLINIO) from zz where term = 1) real from dual union all
        select 'T1 REC_MRECTERCEROCONNECT' columna, '86086' esperado, (select to_char(REC_MRECTERCEROCONNECT) from zz where term = 1) real from dual union all
        select 'T1 REC_MCHKFALA' columna, '87087' esperado, (select to_char(REC_MCHKFALA) from zz where term = 1) real from dual union all
        select 'T1 REC_MQUICKPAYCMR' columna, '88088' esperado, (select to_char(REC_MQUICKPAYCMR) from zz where term = 1) real from dual union all
        select 'T1 REC_MQUICKPAYBCO' columna, '89089' esperado, (select to_char(REC_MQUICKPAYBCO) from zz where term = 1) real from dual union all
        select 'T1 REC_MTICKETREGNOV' columna, '90090' esperado, (select to_char(REC_MTICKETREGNOV) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVTICKETREGNOV' columna, '91091' esperado, (select to_char(REC_MREVTICKETREGNOV) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTALPESO' columna, '92092' esperado, (select to_char(REC_MTOTALPESO) from zz where term = 1) real from dual union all
        select 'T1 REC_FPAY' columna, '93093' esperado, (select to_char(REC_FPAY) from zz where term = 1) real from dual union all
        select 'T1 REC_MTARJ' columna, '37037' esperado, (select to_char(REC_MTARJ) from zz where term = 1) real from dual union all
        select 'T1 REC_MTICKETRESTAURANT' columna, '57057' esperado, (select to_char(REC_MTICKETRESTAURANT) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTATRF' columna, '235235' esperado, (select to_char(REC_MTOTATRF) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTALREVTRF' columna, '153153' esperado, (select to_char(REC_MTOTALREVTRF) from zz where term = 1) real from dual union all
        select 'T1 REC_MTELEFONIA' columna, '254254' esperado, (select to_char(REC_MTELEFONIA) from zz where term = 1) real from dual union all
        select 'T1 REC_MRECAUDACIONES' columna, '715715' esperado, (select to_char(REC_MRECAUDACIONES) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTRECAUDA' columna, '715715' esperado, (select to_char(REC_MTOTRECAUDA) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVRECAUDACION' columna, '596596' esperado, (select to_char(REC_MREVRECAUDACION) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTREVRECAUDA' columna, '596596' esperado, (select to_char(REC_MTOTREVRECAUDA) from zz where term = 1) real from dual union all
        select 'T1 REC_MDIFERENCIAZ' columna, '0' esperado, (select to_char(REC_MDIFERENCIAZ) from zz where term = 1) real from dual union all
        select 'T1 REC_FECHAPROCESO' columna, '16-12-2026' esperado, (select to_char(rec_fechaproceso, 'dd-mm-yyyy') from zz where term = 1) real from dual
       )
 where real is null or real <> esperado;

prompt === B5. VTA_ZZZ de T1: columnas que calculan los triggers TRG_VTA_ZZZ_I/_U (esperado: 0 filas) ===
with zz as (
  select l.vta_terminal term, z.*
    from vta_zzz z, vta_libvta l
   where l.vta_techkey = z.rec_techkey
     and l.vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy')
     and l.vta_local = :v_local
     and l.vta_tiporeg = 'F8' and l.vta_secuencia = 99 and l.vta_estado = 'A')
select columna, esperado, nvl(real, '(sin fila o nulo)') real
  from (
        select 'T1 REC_MEFECTIVO' columna, '1547546' esperado, (select to_char(REC_MEFECTIVO) from zz where term = 1) real from dual union all
        select 'T1 REC_MGIFTPERCORP' columna, '411411' esperado, (select to_char(REC_MGIFTPERCORP) from zz where term = 1) real from dual union all
        select 'T1 REC_SUMRECTERCEROLINIO' columna, '168168' esperado, (select to_char(REC_SUMRECTERCEROLINIO) from zz where term = 1) real from dual union all
        select 'T1 REC_MRETIROTRANSCMP' columna, '-41041' esperado, (select to_char(REC_MRETIROTRANSCMP) from zz where term = 1) real from dual union all
        select 'T1 REC_MTRASPASOTDECMP' columna, '-56056' esperado, (select to_char(REC_MTRASPASOTDECMP) from zz where term = 1) real from dual
       )
 where real is null or real <> esperado;

prompt === B6. VTA_ZZZ de T10 (Z minima): todo en 0 salvo el efectivo; triggers (esperado: 0 filas) ===
with zz as (
  select l.vta_terminal term, z.*
    from vta_zzz z, vta_libvta l
   where l.vta_techkey = z.rec_techkey
     and l.vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy')
     and l.vta_local = :v_local
     and l.vta_tiporeg = 'F8' and l.vta_secuencia = 99 and l.vta_estado = 'A')
select columna, esperado, nvl(real, '(sin fila o nulo)') real
  from (
        select 'T10 REC_MTOTALGUIA' columna, '0' esperado, (select to_char(REC_MTOTALGUIA) from zz where term = 10) real from dual union all
        select 'T10 REC_MEFECTIVOPOS' columna, '300000' esperado, (select to_char(REC_MEFECTIVOPOS) from zz where term = 10) real from dual union all
        select 'T10 REC_MCHKDIA' columna, '0' esperado, (select to_char(REC_MCHKDIA) from zz where term = 10) real from dual union all
        select 'T10 REC_MCHKFECHA' columna, '0' esperado, (select to_char(REC_MCHKFECHA) from zz where term = 10) real from dual union all
        select 'T10 REC_MTRANSBANK' columna, '0' esperado, (select to_char(REC_MTRANSBANK) from zz where term = 10) real from dual union all
        select 'T10 REC_MAEXPRESS' columna, '0' esperado, (select to_char(REC_MAEXPRESS) from zz where term = 10) real from dual union all
        select 'T10 REC_MSODIMAC' columna, '0' esperado, (select to_char(REC_MSODIMAC) from zz where term = 10) real from dual union all
        select 'T10 REC_MCMR' columna, '0' esperado, (select to_char(REC_MCMR) from zz where term = 10) real from dual union all
        select 'T10 REC_MRECTERCERO' columna, '0' esperado, (select to_char(REC_MRECTERCERO) from zz where term = 10) real from dual union all
        select 'T10 REC_MTREGALO' columna, '0' esperado, (select to_char(REC_MTREGALO) from zz where term = 10) real from dual union all
        select 'T10 REC_MTOTCONVENIO' columna, '0' esperado, (select to_char(REC_MTOTCONVENIO) from zz where term = 10) real from dual union all
        select 'T10 REC_MGIFTGEXT' columna, '0' esperado, (select to_char(REC_MGIFTGEXT) from zz where term = 10) real from dual union all
        select 'T10 REC_MTOTFACXCOB' columna, '0' esperado, (select to_char(REC_MTOTFACXCOB) from zz where term = 10) real from dual union all
        select 'T10 REC_MTDE' columna, '0' esperado, (select to_char(REC_MTDE) from zz where term = 10) real from dual union all
        select 'T10 REC_MTICKETEDENRED' columna, '0' esperado, (select to_char(REC_MTICKETEDENRED) from zz where term = 10) real from dual union all
        select 'T10 REC_MTICKETSODEXO' columna, '0' esperado, (select to_char(REC_MTICKETSODEXO) from zz where term = 10) real from dual union all
        select 'T10 REC_MGUIACANJEPUNTOS' columna, '0' esperado, (select to_char(REC_MGUIACANJEPUNTOS) from zz where term = 10) real from dual union all
        select 'T10 REC_MDOTACIONES' columna, '0' esperado, (select to_char(REC_MDOTACIONES) from zz where term = 10) real from dual union all
        select 'T10 REC_MRETIROS' columna, '0' esperado, (select to_char(REC_MRETIROS) from zz where term = 10) real from dual union all
        select 'T10 REC_MATESORAMIENTO' columna, '0' esperado, (select to_char(REC_MATESORAMIENTO) from zz where term = 10) real from dual union all
        select 'T10 REC_MABONOCMR' columna, '0' esperado, (select to_char(REC_MABONOCMR) from zz where term = 10) real from dual union all
        select 'T10 REC_MTOTSIF' columna, '0' esperado, (select to_char(REC_MTOTSIF) from zz where term = 10) real from dual union all
        select 'T10 REC_MTOTEMPRESA' columna, '0' esperado, (select to_char(REC_MTOTEMPRESA) from zz where term = 10) real from dual union all
        select 'T10 REC_MAVANCECMR' columna, '0' esperado, (select to_char(REC_MAVANCECMR) from zz where term = 10) real from dual union all
        select 'T10 REC_MRECAUDACION' columna, '0' esperado, (select to_char(REC_MRECAUDACION) from zz where term = 10) real from dual union all
        select 'T10 REC_MTRANSFERENCIA' columna, '0' esperado, (select to_char(REC_MTRANSFERENCIA) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVERSATRANS' columna, '0' esperado, (select to_char(REC_MREVERSATRANS) from zz where term = 10) real from dual union all
        select 'T10 REC_MRETIROTRANS' columna, '0' esperado, (select to_char(REC_MRETIROTRANS) from zz where term = 10) real from dual union all
        select 'T10 REC_MTRANSFERENCIAINT' columna, '0' esperado, (select to_char(REC_MTRANSFERENCIAINT) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVERSATRANSINT' columna, '0' esperado, (select to_char(REC_MREVERSATRANSINT) from zz where term = 10) real from dual union all
        select 'T10 REC_MRETIROTRANSINT' columna, '0' esperado, (select to_char(REC_MRETIROTRANSINT) from zz where term = 10) real from dual union all
        select 'T10 REC_MATRFEFEC' columna, '0' esperado, (select to_char(REC_MATRFEFEC) from zz where term = 10) real from dual union all
        select 'T10 REC_MATRFCHK' columna, '0' esperado, (select to_char(REC_MATRFCHK) from zz where term = 10) real from dual union all
        select 'T10 REC_MATRFCMR' columna, '0' esperado, (select to_char(REC_MATRFCMR) from zz where term = 10) real from dual union all
        select 'T10 REC_MATRFCRE' columna, '0' esperado, (select to_char(REC_MATRFCRE) from zz where term = 10) real from dual union all
        select 'T10 REC_MATRFDEB' columna, '0' esperado, (select to_char(REC_MATRFDEB) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVATRFEFEC' columna, '0' esperado, (select to_char(REC_MREVATRFEFEC) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVATRFCMR' columna, '0' esperado, (select to_char(REC_MREVATRFCMR) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVATRFCHK' columna, '0' esperado, (select to_char(REC_MREVATRFCHK) from zz where term = 10) real from dual union all
        select 'T10 REC_MTOTMISCELANEO' columna, '0' esperado, (select to_char(REC_MTOTMISCELANEO) from zz where term = 10) real from dual union all
        select 'T10 REC_MABONOTDE' columna, '0' esperado, (select to_char(REC_MABONOTDE) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVABONOTDE' columna, '0' esperado, (select to_char(REC_MREVABONOTDE) from zz where term = 10) real from dual union all
        select 'T10 REC_MTRASPASOTDE' columna, '0' esperado, (select to_char(REC_MTRASPASOTDE) from zz where term = 10) real from dual union all
        select 'T10 REC_PAGOKIOSCO' columna, '0' esperado, (select to_char(REC_PAGOKIOSCO) from zz where term = 10) real from dual union all
        select 'T10 REC_REVPAGOKIOSCO' columna, '0' esperado, (select to_char(REC_REVPAGOKIOSCO) from zz where term = 10) real from dual union all
        select 'T10 REC_MSELLOSVRD' columna, '0' esperado, (select to_char(REC_MSELLOSVRD) from zz where term = 10) real from dual union all
        select 'T10 REC_MEMPRELACION' columna, '0' esperado, (select to_char(REC_MEMPRELACION) from zz where term = 10) real from dual union all
        select 'T10 REC_MENTRADAS' columna, '0' esperado, (select to_char(REC_MENTRADAS) from zz where term = 10) real from dual union all
        select 'T10 REC_MMOVISTAR' columna, '0' esperado, (select to_char(REC_MMOVISTAR) from zz where term = 10) real from dual union all
        select 'T10 REC_MENTEL' columna, '0' esperado, (select to_char(REC_MENTEL) from zz where term = 10) real from dual union all
        select 'T10 REC_MCLARO' columna, '0' esperado, (select to_char(REC_MCLARO) from zz where term = 10) real from dual union all
        select 'T10 REC_MBLUETEL' columna, '0' esperado, (select to_char(REC_MBLUETEL) from zz where term = 10) real from dual union all
        select 'T10 REC_MWPLANNER' columna, '0' esperado, (select to_char(REC_MWPLANNER) from zz where term = 10) real from dual union all
        select 'T10 REC_MDEVTDENOVIOS' columna, '0' esperado, (select to_char(REC_MDEVTDENOVIOS) from zz where term = 10) real from dual union all
        select 'T10 REC_MPATENTES' columna, '0' esperado, (select to_char(REC_MPATENTES) from zz where term = 10) real from dual union all
        select 'T10 REC_MSERVICIOS' columna, '0' esperado, (select to_char(REC_MSERVICIOS) from zz where term = 10) real from dual union all
        select 'T10 REC_MDONACIONESVUELTO' columna, '0' esperado, (select to_char(REC_MDONACIONESVUELTO) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVEMPRELACION' columna, '0' esperado, (select to_char(REC_MREVEMPRELACION) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVENTRADAS' columna, '0' esperado, (select to_char(REC_MREVENTRADAS) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVWPLANNER' columna, '0' esperado, (select to_char(REC_MREVWPLANNER) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVDEVTDENOV' columna, '0' esperado, (select to_char(REC_MREVDEVTDENOV) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVELITDENOV' columna, '0' esperado, (select to_char(REC_MREVELITDENOV) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVPATENTES' columna, '0' esperado, (select to_char(REC_MREVPATENTES) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVSERVICIOS' columna, '0' esperado, (select to_char(REC_MREVSERVICIOS) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVDONACVUELTO' columna, '0' esperado, (select to_char(REC_MREVDONACVUELTO) from zz where term = 10) real from dual union all
        select 'T10 REC_MCANJEPUNTOS' columna, '0' esperado, (select to_char(REC_MCANJEPUNTOS) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVCANJEPUNTOS' columna, '0' esperado, (select to_char(REC_MREVCANJEPUNTOS) from zz where term = 10) real from dual union all
        select 'T10 REC_MCANJEPUNTOSPESOS' columna, '0' esperado, (select to_char(REC_MCANJEPUNTOSPESOS) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVCANJEPUNTOSPESOS' columna, '0' esperado, (select to_char(REC_MREVCANJEPUNTOSPESOS) from zz where term = 10) real from dual union all
        select 'T10 REC_RECTERCEROLINIO' columna, '0' esperado, (select to_char(REC_RECTERCEROLINIO) from zz where term = 10) real from dual union all
        select 'T10 REC_ECOM' columna, '0' esperado, (select to_char(REC_ECOM) from zz where term = 10) real from dual union all
        select 'T10 REC_DEVRECTERCEROLINIO' columna, '0' esperado, (select to_char(REC_DEVRECTERCEROLINIO) from zz where term = 10) real from dual union all
        select 'T10 REC_MRECTERCEROCONNECT' columna, '0' esperado, (select to_char(REC_MRECTERCEROCONNECT) from zz where term = 10) real from dual union all
        select 'T10 REC_MCHKFALA' columna, '0' esperado, (select to_char(REC_MCHKFALA) from zz where term = 10) real from dual union all
        select 'T10 REC_MQUICKPAYCMR' columna, '0' esperado, (select to_char(REC_MQUICKPAYCMR) from zz where term = 10) real from dual union all
        select 'T10 REC_MQUICKPAYBCO' columna, '0' esperado, (select to_char(REC_MQUICKPAYBCO) from zz where term = 10) real from dual union all
        select 'T10 REC_MTICKETREGNOV' columna, '0' esperado, (select to_char(REC_MTICKETREGNOV) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVTICKETREGNOV' columna, '0' esperado, (select to_char(REC_MREVTICKETREGNOV) from zz where term = 10) real from dual union all
        select 'T10 REC_MTOTALPESO' columna, '0' esperado, (select to_char(REC_MTOTALPESO) from zz where term = 10) real from dual union all
        select 'T10 REC_FPAY' columna, '0' esperado, (select to_char(REC_FPAY) from zz where term = 10) real from dual union all
        select 'T10 REC_MTARJ' columna, '0' esperado, (select to_char(REC_MTARJ) from zz where term = 10) real from dual union all
        select 'T10 REC_MTICKETRESTAURANT' columna, '0' esperado, (select to_char(REC_MTICKETRESTAURANT) from zz where term = 10) real from dual union all
        select 'T10 REC_MTOTATRF' columna, '0' esperado, (select to_char(REC_MTOTATRF) from zz where term = 10) real from dual union all
        select 'T10 REC_MTOTALREVTRF' columna, '0' esperado, (select to_char(REC_MTOTALREVTRF) from zz where term = 10) real from dual union all
        select 'T10 REC_MTELEFONIA' columna, '0' esperado, (select to_char(REC_MTELEFONIA) from zz where term = 10) real from dual union all
        select 'T10 REC_MRECAUDACIONES' columna, '0' esperado, (select to_char(REC_MRECAUDACIONES) from zz where term = 10) real from dual union all
        select 'T10 REC_MTOTRECAUDA' columna, '0' esperado, (select to_char(REC_MTOTRECAUDA) from zz where term = 10) real from dual union all
        select 'T10 REC_MREVRECAUDACION' columna, '0' esperado, (select to_char(REC_MREVRECAUDACION) from zz where term = 10) real from dual union all
        select 'T10 REC_MTOTREVRECAUDA' columna, '0' esperado, (select to_char(REC_MTOTREVRECAUDA) from zz where term = 10) real from dual union all
        select 'T10 REC_MDIFERENCIAZ' columna, '0' esperado, (select to_char(REC_MDIFERENCIAZ) from zz where term = 10) real from dual union all
        select 'T10 REC_FECHAPROCESO' columna, '16-12-2026' esperado, (select to_char(rec_fechaproceso, 'dd-mm-yyyy') from zz where term = 10) real from dual union all
        select 'T10 REC_MEFECTIVO' columna, '300000' esperado, (select to_char(REC_MEFECTIVO) from zz where term = 10) real from dual union all
        select 'T10 REC_MGIFTPERCORP' columna, '0' esperado, (select to_char(REC_MGIFTPERCORP) from zz where term = 10) real from dual union all
        select 'T10 REC_SUMRECTERCEROLINIO' columna, '0' esperado, (select to_char(REC_SUMRECTERCEROLINIO) from zz where term = 10) real from dual
       )
 where real is null or real <> esperado;

prompt === B7. VTA_TARJ (TRANSBANK / 3CSI) y VTA_MOVDET 'AL' (REC_MTOTALPESO) que dejan los triggers (esperado: 0 filas) ===
select columna, esperado, nvl(real, '(sin fila o nulo)') real
  from (
        select 'T1 TARJ cod 2 filas' columna, '1' esperado, (select to_char(count(*)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 1 and vta_cod_tarj = 2) real from dual union all
        select 'T1 TARJ cod 2 MONTO_Z (TRANSBANK)' columna, '18018' esperado, (select to_char(max(vta_monto_z)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 1 and vta_cod_tarj = 2) real from dual union all
        select 'T1 TARJ cod 2 MONTO_INF' columna, '18018' esperado, (select to_char(max(vta_monto_inf)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 1 and vta_cod_tarj = 2) real from dual union all
        select 'T1 TARJ cod 1 filas' columna, '1' esperado, (select to_char(count(*)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 1 and vta_cod_tarj = 1) real from dual union all
        select 'T1 TARJ cod 1 MONTO_Z (3CSI)' columna, '19019' esperado, (select to_char(max(vta_monto_z)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 1 and vta_cod_tarj = 1) real from dual union all
        select 'T1 MOVDET AL filas' columna, '1' esperado, (select to_char(count(*)) from vta_movdet where mov_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and mov_local = :v_local and mov_terminal = 1 and mov_tipomov = 'AL') real from dual union all
        select 'T1 MOVDET AL MONTO (TOTALPESO)' columna, '92092' esperado, (select to_char(max(mov_monto)) from vta_movdet where mov_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and mov_local = :v_local and mov_terminal = 1 and mov_tipomov = 'AL') real from dual union all
        select 'T10 TARJ cod 2 filas' columna, '1' esperado, (select to_char(count(*)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 10 and vta_cod_tarj = 2) real from dual union all
        select 'T10 TARJ cod 2 MONTO_Z (TRANSBANK)' columna, '0' esperado, (select to_char(max(vta_monto_z)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 10 and vta_cod_tarj = 2) real from dual union all
        select 'T10 TARJ cod 2 MONTO_INF' columna, '0' esperado, (select to_char(max(vta_monto_inf)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 10 and vta_cod_tarj = 2) real from dual union all
        select 'T10 TARJ cod 1 filas' columna, '1' esperado, (select to_char(count(*)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 10 and vta_cod_tarj = 1) real from dual union all
        select 'T10 TARJ cod 1 MONTO_Z (3CSI)' columna, '0' esperado, (select to_char(max(vta_monto_z)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 10 and vta_cod_tarj = 1) real from dual union all
        select 'T10 MOVDET AL filas' columna, '1' esperado, (select to_char(count(*)) from vta_movdet where mov_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and mov_local = :v_local and mov_terminal = 10 and mov_tipomov = 'AL') real from dual union all
        select 'T10 MOVDET AL MONTO (TOTALPESO)' columna, '0' esperado, (select to_char(max(mov_monto)) from vta_movdet where mov_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and mov_local = :v_local and mov_terminal = 10 and mov_tipomov = 'AL') real from dual
       )
 where real is null or real <> esperado;

prompt === B8. TERMSTAT de T1 y T10 en -1 con C_MASIVA; T12 (ERROR) sin nada grabado (esperado: 0 filas) ===
select columna, esperado, nvl(real, '(sin fila o nulo)') real
  from (
        select 'T1 TERMSTAT filas' columna, '1' esperado, (select to_char(count(*)) from vta_termstat where ter_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and ter_local = :v_local and ter_terminal = 1) real from dual union all
        select 'T1 TERMSTAT TER_ESTADO' columna, '-1' esperado, (select to_char(max(ter_estado)) from vta_termstat where ter_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and ter_local = :v_local and ter_terminal = 1) real from dual union all
        select 'T1 TERMSTAT TER_CERRADOPOR' columna, 'C_MASIVA' esperado, (select max(ter_cerradopor) from vta_termstat where ter_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and ter_local = :v_local and ter_terminal = 1) real from dual union all
        select 'T10 TERMSTAT filas' columna, '1' esperado, (select to_char(count(*)) from vta_termstat where ter_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and ter_local = :v_local and ter_terminal = 10) real from dual union all
        select 'T10 TERMSTAT TER_ESTADO' columna, '-1' esperado, (select to_char(max(ter_estado)) from vta_termstat where ter_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and ter_local = :v_local and ter_terminal = 10) real from dual union all
        select 'T10 TERMSTAT TER_CERRADOPOR' columna, 'C_MASIVA' esperado, (select max(ter_cerradopor) from vta_termstat where ter_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and ter_local = :v_local and ter_terminal = 10) real from dual union all
        select 'T12 filas F8 en libvta' columna, '0' esperado, (select to_char(count(*)) from vta_libvta where vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 12 and vta_tiporeg = 'F8') real from dual union all
        select 'T12 TERMSTAT filas' columna, '0' esperado, (select to_char(count(*)) from vta_termstat where ter_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and ter_local = :v_local and ter_terminal = 12) real from dual
       )
 where real is null or real <> esperado;

prompt === B9. Columnas de VTA_ZZZ que solo existen en test, en la Z de T1 (informativo) ===
prompt === (la carga no las escribe: quedan con su default; en produccion no existen) ===
declare
  type t_cols is table of varchar2(30);
  v_cols t_cols := t_cols('REC_MPAGOGIFTCORP', 'REC_JVALDEZ', 'REC_FAZZIL', 'REC_RAPPI', 'REC_PEDIDOSYA',
                          'REC_SODEXO', 'REC_UBEREATS', 'REC_CORNERSHOP', 'REC_APP');
  v_tk   number;
  v_n    number;
  v_val  varchar2(100);
begin
  select max(vta_techkey) into v_tk
    from vta_libvta
   where vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 1
     and vta_tiporeg = 'F8' and vta_secuencia = 99 and vta_estado = 'A';
  if v_tk is null then
    dbms_output.put_line('T1 no tiene Z cargada (correr despues de Cargar).');
    return;
  end if;
  for i in 1 .. v_cols.count loop
    select count(*) into v_n from user_tab_columns
     where table_name = 'VTA_ZZZ' and column_name = v_cols(i);
    if v_n = 0 then
      dbms_output.put_line(rpad(v_cols(i), 20) || 'no existe en este ambiente (como en produccion)');
    else
      execute immediate 'select to_char(' || v_cols(i) || ') from vta_zzz where rec_techkey = :1'
        into v_val using v_tk;
      dbms_output.put_line(rpad(v_cols(i), 20) || nvl(v_val, '(nulo)'));
    end if;
  end loop;
end;
/

prompt === B10. Estado de recaudacion del local (informativo; Cargar lo recalcula como Form19) ===
select to_char(vta_stfecha, 'dd-mm-yyyy') fecha, vta_stlocal, vta_strecauda
  from vta_estatus
 where vta_stfecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_stlocal = :v_local;

prompt ============================================================
prompt === BLOQUE C: DESPUES DE CARGAR LA CARGA 2 (:v_carga2, reemplazo de T1) ===
prompt ============================================================

prompt === C1. Resumen de la carga 2: T1 GRABADO (esperado: 0 filas) ===
select columna, esperado, nvl(real, '(sin fila o nulo)') real
  from (
        select 'grupos de la carga' columna, '1' esperado, (select to_char(count(*)) from vta_carga_z_res where res_carga = :v_carga2) real from dual union all
        select 'T1 RES_ESTADO' columna, 'GRABADO' esperado, (select max(res_estado) from vta_carga_z_res where res_carga = :v_carga2 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 1) real from dual union all
        select 'T1 RES_MENSAJE' columna, 'Grabado: Z' esperado, (select max(res_mensaje) from vta_carga_z_res where res_carga = :v_carga2 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 1) real from dual union all
        select 'T1 RES_CANT_Z' columna, '1' esperado, (select to_char(max(res_cant_z)) from vta_carga_z_res where res_carga = :v_carga2 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 1) real from dual union all
        select 'T1 RES_TOTAL_Z' columna, '62560' esperado, (select to_char(max(res_total_z)) from vta_carga_z_res where res_carga = :v_carga2 and res_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and res_local = :v_local and res_terminal = 1) real from dual
       )
 where real is null or real <> esperado;

prompt === C2. VTA_LIBVTA de T1: una sola Z, con los montos y la identificacion nuevos (esperado: 0 filas) ===
with l as (
  select l.*
    from vta_libvta l
   where l.vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy')
     and l.vta_local = :v_local
     and l.vta_tiporeg = 'F8' and l.vta_secuencia = 99 and l.vta_estado = 'A')
select columna, esperado, nvl(real, '(sin fila o nulo)') real
  from (
        select 'T1 filas F8 en libvta' columna, '1' esperado, (select to_char(count(*)) from vta_libvta where vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 1 and vta_tiporeg = 'F8') real from dual union all
        select 'T1 VTA_MONTOBOL' columna, '10510' esperado, (select to_char(VTA_MONTOBOL) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_MONTONCR' columna, '11511' esperado, (select to_char(VTA_MONTONCR) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_MONTOFAC' columna, '12512' esperado, (select to_char(VTA_MONTOFAC) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_MONTONDB' columna, '13513' esperado, (select to_char(VTA_MONTONDB) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_MMONTONDB' columna, '13513' esperado, (select to_char(VTA_MMONTONDB) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_MONTOGUIA' columna, '14514' esperado, (select to_char(VTA_MONTOGUIA) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_TOTALVTA' columna, '62560' esperado, (select to_char(VTA_TOTALVTA) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_RECAUDACION' columna, '148147' esperado, (select to_char(VTA_RECAUDACION) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_REVRECAUDA' columna, '150149' esperado, (select to_char(VTA_REVRECAUDA) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_FECHA' columna, '16-12-2026' esperado, (select to_char(vta_fecha, 'dd-mm-yyyy') from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_HORA' columna, '2130' esperado, (select to_char(vta_hora) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_SECUENCIA_SRX' columna, '7212' esperado, (select to_char(vta_secuencia_srx) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_BOLFINAL' columna, '7212' esperado, (select to_char(vta_bolfinal) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_VENDEDOR' columna, '93343' esperado, (select to_char(vta_vendedor) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_CREPO_INICIAL' columna, '2918' esperado, (select to_char(vta_crepo_inicial) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_CREPO_FINAL' columna, '2918' esperado, (select to_char(vta_crepo_final) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_TIPOF8' columna, 'N' esperado, (select to_char(vta_tipof8) from l where vta_terminal = 1) real from dual union all
        select 'T1 VTA_TRASPASADO_POR' columna, 'C_MASIVA' esperado, (select to_char(vta_traspasado_por) from l where vta_terminal = 1) real from dual
       )
 where real is null or real <> esperado;

prompt === C3. VTA_ZZZ de T1 con los valores nuevos; sin ZZZ huerfana de la carga 1 (esperado: 0 filas) ===
with zz as (
  select l.vta_terminal term, z.*
    from vta_zzz z, vta_libvta l
   where l.vta_techkey = z.rec_techkey
     and l.vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy')
     and l.vta_local = :v_local
     and l.vta_tiporeg = 'F8' and l.vta_secuencia = 99 and l.vta_estado = 'A')
select columna, esperado, nvl(real, '(sin fila o nulo)') real
  from (
        select 'T1 REC_MTOTALGUIA' columna, '14514' esperado, (select to_char(REC_MTOTALGUIA) from zz where term = 1) real from dual union all
        select 'T1 REC_MEFECTIVOPOS' columna, '1625110' esperado, (select to_char(REC_MEFECTIVOPOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MCHKDIA' columna, '16516' esperado, (select to_char(REC_MCHKDIA) from zz where term = 1) real from dual union all
        select 'T1 REC_MCHKFECHA' columna, '17517' esperado, (select to_char(REC_MCHKFECHA) from zz where term = 1) real from dual union all
        select 'T1 REC_MTRANSBANK' columna, '18518' esperado, (select to_char(REC_MTRANSBANK) from zz where term = 1) real from dual union all
        select 'T1 REC_MAEXPRESS' columna, '19519' esperado, (select to_char(REC_MAEXPRESS) from zz where term = 1) real from dual union all
        select 'T1 REC_MSODIMAC' columna, '20520' esperado, (select to_char(REC_MSODIMAC) from zz where term = 1) real from dual union all
        select 'T1 REC_MCMR' columna, '21521' esperado, (select to_char(REC_MCMR) from zz where term = 1) real from dual union all
        select 'T1 REC_MRECTERCERO' columna, '22522' esperado, (select to_char(REC_MRECTERCERO) from zz where term = 1) real from dual union all
        select 'T1 REC_MTREGALO' columna, '23523' esperado, (select to_char(REC_MTREGALO) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTCONVENIO' columna, '24524' esperado, (select to_char(REC_MTOTCONVENIO) from zz where term = 1) real from dual union all
        select 'T1 REC_MGIFTGEXT' columna, '25525' esperado, (select to_char(REC_MGIFTGEXT) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTFACXCOB' columna, '26526' esperado, (select to_char(REC_MTOTFACXCOB) from zz where term = 1) real from dual union all
        select 'T1 REC_MTDE' columna, '27527' esperado, (select to_char(REC_MTDE) from zz where term = 1) real from dual union all
        select 'T1 REC_MTICKETEDENRED' columna, '28528' esperado, (select to_char(REC_MTICKETEDENRED) from zz where term = 1) real from dual union all
        select 'T1 REC_MTICKETSODEXO' columna, '29529' esperado, (select to_char(REC_MTICKETSODEXO) from zz where term = 1) real from dual union all
        select 'T1 REC_MGUIACANJEPUNTOS' columna, '30530' esperado, (select to_char(REC_MGUIACANJEPUNTOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MDOTACIONES' columna, '31531' esperado, (select to_char(REC_MDOTACIONES) from zz where term = 1) real from dual union all
        select 'T1 REC_MRETIROS' columna, '32532' esperado, (select to_char(REC_MRETIROS) from zz where term = 1) real from dual union all
        select 'T1 REC_MATESORAMIENTO' columna, '33533' esperado, (select to_char(REC_MATESORAMIENTO) from zz where term = 1) real from dual union all
        select 'T1 REC_MABONOCMR' columna, '34534' esperado, (select to_char(REC_MABONOCMR) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTSIF' columna, '35535' esperado, (select to_char(REC_MTOTSIF) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTEMPRESA' columna, '36536' esperado, (select to_char(REC_MTOTEMPRESA) from zz where term = 1) real from dual union all
        select 'T1 REC_MAVANCECMR' columna, '37537' esperado, (select to_char(REC_MAVANCECMR) from zz where term = 1) real from dual union all
        select 'T1 REC_MRECAUDACION' columna, '38538' esperado, (select to_char(REC_MRECAUDACION) from zz where term = 1) real from dual union all
        select 'T1 REC_MTRANSFERENCIA' columna, '39539' esperado, (select to_char(REC_MTRANSFERENCIA) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVERSATRANS' columna, '40540' esperado, (select to_char(REC_MREVERSATRANS) from zz where term = 1) real from dual union all
        select 'T1 REC_MRETIROTRANS' columna, '41541' esperado, (select to_char(REC_MRETIROTRANS) from zz where term = 1) real from dual union all
        select 'T1 REC_MTRANSFERENCIAINT' columna, '42542' esperado, (select to_char(REC_MTRANSFERENCIAINT) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVERSATRANSINT' columna, '43543' esperado, (select to_char(REC_MREVERSATRANSINT) from zz where term = 1) real from dual union all
        select 'T1 REC_MRETIROTRANSINT' columna, '44544' esperado, (select to_char(REC_MRETIROTRANSINT) from zz where term = 1) real from dual union all
        select 'T1 REC_MATRFEFEC' columna, '45545' esperado, (select to_char(REC_MATRFEFEC) from zz where term = 1) real from dual union all
        select 'T1 REC_MATRFCHK' columna, '46546' esperado, (select to_char(REC_MATRFCHK) from zz where term = 1) real from dual union all
        select 'T1 REC_MATRFCMR' columna, '47547' esperado, (select to_char(REC_MATRFCMR) from zz where term = 1) real from dual union all
        select 'T1 REC_MATRFCRE' columna, '48548' esperado, (select to_char(REC_MATRFCRE) from zz where term = 1) real from dual union all
        select 'T1 REC_MATRFDEB' columna, '49549' esperado, (select to_char(REC_MATRFDEB) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVATRFEFEC' columna, '50550' esperado, (select to_char(REC_MREVATRFEFEC) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVATRFCMR' columna, '51551' esperado, (select to_char(REC_MREVATRFCMR) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVATRFCHK' columna, '52552' esperado, (select to_char(REC_MREVATRFCHK) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTMISCELANEO' columna, '53553' esperado, (select to_char(REC_MTOTMISCELANEO) from zz where term = 1) real from dual union all
        select 'T1 REC_MABONOTDE' columna, '54554' esperado, (select to_char(REC_MABONOTDE) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVABONOTDE' columna, '55555' esperado, (select to_char(REC_MREVABONOTDE) from zz where term = 1) real from dual union all
        select 'T1 REC_MTRASPASOTDE' columna, '56556' esperado, (select to_char(REC_MTRASPASOTDE) from zz where term = 1) real from dual union all
        select 'T1 REC_PAGOKIOSCO' columna, '57557' esperado, (select to_char(REC_PAGOKIOSCO) from zz where term = 1) real from dual union all
        select 'T1 REC_REVPAGOKIOSCO' columna, '58558' esperado, (select to_char(REC_REVPAGOKIOSCO) from zz where term = 1) real from dual union all
        select 'T1 REC_MSELLOSVRD' columna, '59559' esperado, (select to_char(REC_MSELLOSVRD) from zz where term = 1) real from dual union all
        select 'T1 REC_MEMPRELACION' columna, '60560' esperado, (select to_char(REC_MEMPRELACION) from zz where term = 1) real from dual union all
        select 'T1 REC_MENTRADAS' columna, '61561' esperado, (select to_char(REC_MENTRADAS) from zz where term = 1) real from dual union all
        select 'T1 REC_MMOVISTAR' columna, '62562' esperado, (select to_char(REC_MMOVISTAR) from zz where term = 1) real from dual union all
        select 'T1 REC_MENTEL' columna, '63563' esperado, (select to_char(REC_MENTEL) from zz where term = 1) real from dual union all
        select 'T1 REC_MCLARO' columna, '64564' esperado, (select to_char(REC_MCLARO) from zz where term = 1) real from dual union all
        select 'T1 REC_MBLUETEL' columna, '65565' esperado, (select to_char(REC_MBLUETEL) from zz where term = 1) real from dual union all
        select 'T1 REC_MWPLANNER' columna, '66566' esperado, (select to_char(REC_MWPLANNER) from zz where term = 1) real from dual union all
        select 'T1 REC_MDEVTDENOVIOS' columna, '67567' esperado, (select to_char(REC_MDEVTDENOVIOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MPATENTES' columna, '68568' esperado, (select to_char(REC_MPATENTES) from zz where term = 1) real from dual union all
        select 'T1 REC_MSERVICIOS' columna, '69569' esperado, (select to_char(REC_MSERVICIOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MDONACIONESVUELTO' columna, '70570' esperado, (select to_char(REC_MDONACIONESVUELTO) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVEMPRELACION' columna, '71571' esperado, (select to_char(REC_MREVEMPRELACION) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVENTRADAS' columna, '72572' esperado, (select to_char(REC_MREVENTRADAS) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVWPLANNER' columna, '73573' esperado, (select to_char(REC_MREVWPLANNER) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVDEVTDENOV' columna, '74574' esperado, (select to_char(REC_MREVDEVTDENOV) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVELITDENOV' columna, '75575' esperado, (select to_char(REC_MREVELITDENOV) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVPATENTES' columna, '76576' esperado, (select to_char(REC_MREVPATENTES) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVSERVICIOS' columna, '77577' esperado, (select to_char(REC_MREVSERVICIOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVDONACVUELTO' columna, '78578' esperado, (select to_char(REC_MREVDONACVUELTO) from zz where term = 1) real from dual union all
        select 'T1 REC_MCANJEPUNTOS' columna, '79579' esperado, (select to_char(REC_MCANJEPUNTOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVCANJEPUNTOS' columna, '80580' esperado, (select to_char(REC_MREVCANJEPUNTOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MCANJEPUNTOSPESOS' columna, '81581' esperado, (select to_char(REC_MCANJEPUNTOSPESOS) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVCANJEPUNTOSPESOS' columna, '82582' esperado, (select to_char(REC_MREVCANJEPUNTOSPESOS) from zz where term = 1) real from dual union all
        select 'T1 REC_RECTERCEROLINIO' columna, '83583' esperado, (select to_char(REC_RECTERCEROLINIO) from zz where term = 1) real from dual union all
        select 'T1 REC_ECOM' columna, '84584' esperado, (select to_char(REC_ECOM) from zz where term = 1) real from dual union all
        select 'T1 REC_DEVRECTERCEROLINIO' columna, '85585' esperado, (select to_char(REC_DEVRECTERCEROLINIO) from zz where term = 1) real from dual union all
        select 'T1 REC_MRECTERCEROCONNECT' columna, '86586' esperado, (select to_char(REC_MRECTERCEROCONNECT) from zz where term = 1) real from dual union all
        select 'T1 REC_MCHKFALA' columna, '87587' esperado, (select to_char(REC_MCHKFALA) from zz where term = 1) real from dual union all
        select 'T1 REC_MQUICKPAYCMR' columna, '88588' esperado, (select to_char(REC_MQUICKPAYCMR) from zz where term = 1) real from dual union all
        select 'T1 REC_MQUICKPAYBCO' columna, '89589' esperado, (select to_char(REC_MQUICKPAYBCO) from zz where term = 1) real from dual union all
        select 'T1 REC_MTICKETREGNOV' columna, '90590' esperado, (select to_char(REC_MTICKETREGNOV) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVTICKETREGNOV' columna, '91591' esperado, (select to_char(REC_MREVTICKETREGNOV) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTALPESO' columna, '92592' esperado, (select to_char(REC_MTOTALPESO) from zz where term = 1) real from dual union all
        select 'T1 REC_FPAY' columna, '93593' esperado, (select to_char(REC_FPAY) from zz where term = 1) real from dual union all
        select 'T1 REC_MTARJ' columna, '38037' esperado, (select to_char(REC_MTARJ) from zz where term = 1) real from dual union all
        select 'T1 REC_MTICKETRESTAURANT' columna, '58057' esperado, (select to_char(REC_MTICKETRESTAURANT) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTATRF' columna, '237735' esperado, (select to_char(REC_MTOTATRF) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTALREVTRF' columna, '154653' esperado, (select to_char(REC_MTOTALREVTRF) from zz where term = 1) real from dual union all
        select 'T1 REC_MTELEFONIA' columna, '256254' esperado, (select to_char(REC_MTELEFONIA) from zz where term = 1) real from dual union all
        select 'T1 REC_MRECAUDACIONES' columna, '721215' esperado, (select to_char(REC_MRECAUDACIONES) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTRECAUDA' columna, '721215' esperado, (select to_char(REC_MTOTRECAUDA) from zz where term = 1) real from dual union all
        select 'T1 REC_MREVRECAUDACION' columna, '600596' esperado, (select to_char(REC_MREVRECAUDACION) from zz where term = 1) real from dual union all
        select 'T1 REC_MTOTREVRECAUDA' columna, '600596' esperado, (select to_char(REC_MTOTREVRECAUDA) from zz where term = 1) real from dual union all
        select 'T1 REC_MDIFERENCIAZ' columna, '0' esperado, (select to_char(REC_MDIFERENCIAZ) from zz where term = 1) real from dual union all
        select 'T1 REC_FECHAPROCESO' columna, '16-12-2026' esperado, (select to_char(rec_fechaproceso, 'dd-mm-yyyy') from zz where term = 1) real from dual union all
        select 'T1 REC_MEFECTIVO' columna, '1560046' esperado, (select to_char(REC_MEFECTIVO) from zz where term = 1) real from dual union all
        select 'T1 REC_MGIFTPERCORP' columna, '415911' esperado, (select to_char(REC_MGIFTPERCORP) from zz where term = 1) real from dual union all
        select 'T1 REC_SUMRECTERCEROLINIO' columna, '169168' esperado, (select to_char(REC_SUMRECTERCEROLINIO) from zz where term = 1) real from dual union all
        select 'T1 REC_MRETIROTRANSCMP' columna, '-41541' esperado, (select to_char(REC_MRETIROTRANSCMP) from zz where term = 1) real from dual union all
        select 'T1 REC_MTRASPASOTDECMP' columna, '-56556' esperado, (select to_char(REC_MTRASPASOTDECMP) from zz where term = 1) real from dual union all
        select 'ZZZ con la huella de la carga 1' columna, '0' esperado, (select to_char(count(*)) from vta_zzz where REC_MCHKDIA = 16016 and REC_MTRANSBANK = 18018 and REC_FPAY = 93093) real from dual
       )
 where real is null or real <> esperado;

prompt === C4. VTA_TARJ y VTA_MOVDET 'AL' de T1 actualizados (una fila cada uno); TERMSTAT sin duplicar (esperado: 0 filas) ===
select columna, esperado, nvl(real, '(sin fila o nulo)') real
  from (
        select 'T1 TARJ cod 2 filas' columna, '1' esperado, (select to_char(count(*)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 1 and vta_cod_tarj = 2) real from dual union all
        select 'T1 TARJ cod 2 MONTO_Z (TRANSBANK)' columna, '18518' esperado, (select to_char(max(vta_monto_z)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 1 and vta_cod_tarj = 2) real from dual union all
        select 'T1 TARJ cod 2 MONTO_INF' columna, '18518' esperado, (select to_char(max(vta_monto_inf)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 1 and vta_cod_tarj = 2) real from dual union all
        select 'T1 TARJ cod 1 filas' columna, '1' esperado, (select to_char(count(*)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 1 and vta_cod_tarj = 1) real from dual union all
        select 'T1 TARJ cod 1 MONTO_Z (3CSI)' columna, '19519' esperado, (select to_char(max(vta_monto_z)) from vta_tarj where vta_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 1 and vta_cod_tarj = 1) real from dual union all
        select 'T1 MOVDET AL filas' columna, '1' esperado, (select to_char(count(*)) from vta_movdet where mov_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and mov_local = :v_local and mov_terminal = 1 and mov_tipomov = 'AL') real from dual union all
        select 'T1 MOVDET AL MONTO (TOTALPESO)' columna, '92592' esperado, (select to_char(max(mov_monto)) from vta_movdet where mov_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and mov_local = :v_local and mov_terminal = 1 and mov_tipomov = 'AL') real from dual union all
        select 'T1 TERMSTAT filas' columna, '1' esperado, (select to_char(count(*)) from vta_termstat where ter_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and ter_local = :v_local and ter_terminal = 1) real from dual union all
        select 'T1 TERMSTAT TER_ESTADO' columna, '-1' esperado, (select to_char(max(ter_estado)) from vta_termstat where ter_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and ter_local = :v_local and ter_terminal = 1) real from dual union all
        select 'T1 TERMSTAT TER_CERRADOPOR' columna, 'C_MASIVA' esperado, (select max(ter_cerradopor) from vta_termstat where ter_fecha = to_date(:v_fecha, 'dd-mm-yyyy') and ter_local = :v_local and ter_terminal = 1) real from dual
       )
 where real is null or real <> esperado;

prompt === C5. T10 no cambia con la carga 2 (esperado: 0 filas) ===
with zz as (
  select l.vta_terminal term, z.*
    from vta_zzz z, vta_libvta l
   where l.vta_techkey = z.rec_techkey
     and l.vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy')
     and l.vta_local = :v_local
     and l.vta_tiporeg = 'F8' and l.vta_secuencia = 99 and l.vta_estado = 'A')
select columna, esperado, nvl(real, '(sin fila o nulo)') real
  from (
        select 'T10 filas F8 en libvta' columna, '1' esperado, (select to_char(count(*)) from vta_libvta where vta_fecha_venta = to_date(:v_fecha, 'dd-mm-yyyy') and vta_local = :v_local and vta_terminal = 10 and vta_tiporeg = 'F8') real from dual union all
        select 'T10 REC_MEFECTIVOPOS' columna, '300000' esperado, (select to_char(rec_mefectivopos) from zz where term = 10) real from dual
       )
 where real is null or real <> esperado;

prompt === Limpieza: ../98_limpia_prueba.sql con :v_carga2 y despues con :v_carga1 (ver LEEME.md) ===
