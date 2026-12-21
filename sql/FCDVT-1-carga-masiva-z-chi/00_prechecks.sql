-- =====================================================================
-- FCDVT-1 Carga masiva de cierres Z (Falabella Chile) via Excel
-- 00 - Verificaciones previas (SOLO LECTURA). Ejecutar en test como dueno
--      de VTA_* (alter session set current_schema = INTRANETTS).
--      Confirma conceptos, columnas, secuencia, menu 462 libre, perfiles
--      y terminales de prueba antes de instalar.
-- v2 xintec-nruz 15-12-2026: secciones 11 y 12 (guardas: VTA_PAINT_Z CHI
--   igual a produccion y filas fijas de Form19).
-- v2.1 xintec-nruz 16-12-2026: secciones 13 a 15 (enfoque produccion: columnas que
--   usa la carga, NOT NULL sin default y columnas de VTA_ZZZ que no estan
--   en produccion). Correr tambien en PRODUCCION antes de instalar.
-- =====================================================================
set linesize 250 pagesize 1000 feedback on

prompt === 1. Conceptos editables de CHI (columnas del CSV, pop_up = 0) ===
select z.vta_order_z, z.vtaglosa_z, z.vta_cmp_asoc, nvl(z.vta_pop_up,0) pop_up,
       z.vta_validadorzzz, z.vta_signo
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
   and nvl(z.vta_pop_up,0) = 0
 order by z.vta_order_z;

prompt === 2. Resumen: editables, titulos y totales de CHI ===
select nvl(z.vta_pop_up,0) pop_up, count(*) cant
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
 group by nvl(z.vta_pop_up,0)
 order by 1;

prompt === 3. Conceptos cuyo destino no existe como columna (esperado: 0 filas) ===
select z.vta_cmp_asoc
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
   and nvl(z.vta_pop_up,0) in (0,3)
   and z.vta_cmp_asoc is not null
   and not exists (select 1 from all_tab_columns c
                    where c.column_name = upper(trim(z.vta_cmp_asoc))
                      and c.table_name in ('VTA_LIBVTA','VTA_ZZZ'));

prompt === 4. Secuencia de techkey (VTA_TEC_SEC) ===
select sequence_owner, sequence_name, last_number from all_sequences
 where sequence_name = 'VTA_TEC_SEC';

prompt === 5. Codigo 462 libre (esperado: 0 filas en ambas) ===
select m.mnu_codigo, m.mnu_descripcion from vta_menu m where m.mnu_codigo = 462;
select r.per_codigo, r.rel_estado from vta_relpermen r where r.mnu_codigo = 462;

prompt === 6. Perfiles CHI con permiso 15 (Ingreso de Z); 01 les copia la visibilidad al 462 ===
select r.per_codigo, r.rel_estado from vta_relpermen r where r.mnu_codigo = 15 order by 1;

prompt === 7. Objetos de la carga masiva Z (base nueva: 0 filas; 02 los crea) ===
select object_name, object_type from user_objects
 where object_name in ('VTA_CARGA_Z_DET','VTA_CARGA_Z_RES','VTA_CARGA_Z_LOG',
                       'SEQ_VTA_CARGA_Z','SEQ_VTA_CARGA_Z_LOG',
                       'PKG_F8_CARGA_MASIVA_Z','PKG_F8_GRABA_MASIVA_Z');

prompt === 8. Volumen de Z de CHI del ultimo mes ===
select vta_tiporeg, count(*) cant
  from vta_libvta
 where vta_fecha_venta >= trunc(sysdate) - 30
   and vta_tiporeg = 'F8'
 group by vta_tiporeg;

prompt === 9. Terminales vigentes de un local de prueba (EDITAR el local y la fecha) ===
select ter_local, ter_terminal, ter_fechalta, ter_fechabaja
  from vta_terminales
 where ter_local = 9001
   and (ter_fechabaja >= to_date('30-09-2026','dd-mm-yyyy') or ter_fechabaja is null)
 order by ter_terminal;

prompt === 10. Configuracion de cuadratura de CHI (los 7 grupos vta_validadorzzz) ===
select z.vta_validadorzzz, z.vta_signo, z.vta_order_z, z.vtaglosa_z, z.vta_cmp_asoc
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
   and z.vta_validadorzzz is not null
 order by z.vta_validadorzzz, z.vta_order_z;

prompt === 11. VTA_PAINT_Z CHI distinto de produccion (esperado: 0 filas; si hay, ejecutar 00_homologa_paint_z.sql en desa/test) ===
with prod as (
  select   0 orden, 'VENTAS' glosa, null cmp, 1 pop_up, 0 validador, '+' signo from dual
  union all
  select   1 orden, ' BOLETAS' glosa, 'VTA_MONTOBOL' cmp, 0 pop_up, 1 validador, '+' signo from dual
  union all
  select   2 orden, ' N.CREDITO' glosa, 'VTA_MONTONCR' cmp, 0 pop_up, 1 validador, '+' signo from dual
  union all
  select   3 orden, ' FACTURA' glosa, 'VTA_MONTOFAC' cmp, 0 pop_up, 1 validador, '+' signo from dual
  union all
  select   4 orden, ' N.DEBITO' glosa, 'VTA_MONTONDB' cmp, 0 pop_up, 1 validador, '+' signo from dual
  union all
  select   5 orden, ' GUIAS FACTURABLES' glosa, 'REC_MTOTALGUIA' cmp, 0 pop_up, 1 validador, '+' signo from dual
  union all
  select   6 orden, 'TOTALES' glosa, 'VTA_TOTALVTA' cmp, 3 pop_up, 0 validador, '+' signo from dual
  union all
  select   7 orden, 'FORMAS DE PAGO' glosa, null cmp, 1 pop_up, 0 validador, '+' signo from dual
  union all
  select   8 orden, 'EFECTIVO' glosa, 'REC_MEFECTIVO' cmp, 3 pop_up, 0 validador, '+' signo from dual
  union all
  select   9 orden, 'EFECTIVO P.O.S' glosa, 'REC_MEFECTIVOPOS' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  10 orden, 'CHEQUES AL DIA' glosa, 'REC_MCHKDIA' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  11 orden, 'CHEQUES A FECHA' glosa, 'REC_MCHKFECHA' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  12 orden, 'TOTAL TARJETAS' glosa, 'REC_MTARJ' cmp, 3 pop_up, 0 validador, '+' signo from dual
  union all
  select  13 orden, '  TRANSBANK' glosa, 'REC_MTRANSBANK' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  14 orden, '  3CSI' glosa, 'REC_MAEXPRESS' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  15 orden, 'DEBITO' glosa, 'REC_MSODIMAC' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  16 orden, 'CMR' glosa, 'REC_MCMR' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  17 orden, 'REC. TERCERO' glosa, 'REC_MRECTERCERO' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  18 orden, 'GIFT CARD' glosa, 'REC_MTREGALO' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  19 orden, 'GIFT CARD EMPRESA' glosa, 'REC_MTOTCONVENIO' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  20 orden, 'GIFT CARD EXT.' glosa, 'REC_MGIFTGEXT' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  21 orden, 'FACTURAS X COBRAR' glosa, 'REC_MTOTFACXCOB' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  22 orden, 'TDE' glosa, 'REC_MTDE' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  23 orden, 'TICKET RESTAURANT' glosa, 'REC_MTICKETRESTAURANT' cmp, 3 pop_up, 0 validador, '+' signo from dual
  union all
  select  24 orden, '  EDENRED' glosa, 'REC_MTICKETEDENRED' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  25 orden, '  SODEXO' glosa, 'REC_MTICKETSODEXO' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  26 orden, 'GUIAS CANJE PUNTOS' glosa, 'REC_MGUIACANJEPUNTOS' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select  27 orden, 'OTROS INGRESOS Y EGRESOS' glosa, null cmp, 1 pop_up, 0 validador, '+' signo from dual
  union all
  select  28 orden, 'DOTACIONES' glosa, 'REC_MDOTACIONES' cmp, 0 pop_up, 4 validador, '+' signo from dual
  union all
  select  29 orden, 'RETIROS' glosa, 'REC_MRETIROS' cmp, 0 pop_up, 0 validador, '+' signo from dual
  union all
  select  30 orden, 'ATESORAMIENTO' glosa, 'REC_MATESORAMIENTO' cmp, 0 pop_up, 4 validador, '+' signo from dual
  union all
  select  31 orden, 'PAGO CMR' glosa, 'REC_MABONOCMR' cmp, 0 pop_up, 2 validador, '+' signo from dual
  union all
  select  32 orden, 'PAGO FACTURAS' glosa, 'REC_MTOTSIF' cmp, 0 pop_up, 2 validador, '+' signo from dual
  union all
  select  33 orden, 'PAGO GIFT CORP' glosa, 'REC_MTOTEMPRESA' cmp, 0 pop_up, 2 validador, '+' signo from dual
  union all
  select  34 orden, 'AVANCE CMR' glosa, 'REC_MAVANCECMR' cmp, 0 pop_up, 2 validador, '+' signo from dual
  union all
  select  35 orden, 'PAGO.CHEQUE FALABELLA.' glosa, 'REC_MRECAUDACION' cmp, 0 pop_up, 0 validador, '+' signo from dual
  union all
  select  36 orden, 'ENVIO DINERO NAC. WU.' glosa, 'REC_MTRANSFERENCIA' cmp, 0 pop_up, 5 validador, '+' signo from dual
  union all
  select  37 orden, 'REV.ENV.DINERO NAC. WU.' glosa, 'REC_MREVERSATRANS' cmp, 0 pop_up, 5 validador, '+' signo from dual
  union all
  select  38 orden, 'RETIRO DINERO NAC. WU.' glosa, 'REC_MRETIROTRANS' cmp, 0 pop_up, 5 validador, '+' signo from dual
  union all
  select  39 orden, 'ENVIO DINERO INT.WU.' glosa, 'REC_MTRANSFERENCIAINT' cmp, 0 pop_up, 5 validador, '+' signo from dual
  union all
  select  40 orden, 'REV.ENV.DINERO INT.WU.' glosa, 'REC_MREVERSATRANSINT' cmp, 0 pop_up, 5 validador, '+' signo from dual
  union all
  select  41 orden, 'RETIRO DINERO INT.WU.' glosa, 'REC_MRETIROTRANSINT' cmp, 0 pop_up, 5 validador, '+' signo from dual
  union all
  select  42 orden, 'ACT. GIFT CARD' glosa, 'REC_MTOTATRF' cmp, 3 pop_up, 0 validador, '+' signo from dual
  union all
  select  43 orden, '      EFECTIVO' glosa, 'REC_MATRFEFEC' cmp, 0 pop_up, 6 validador, '+' signo from dual
  union all
  select  44 orden, '      CHEQUE' glosa, 'REC_MATRFCHK' cmp, 0 pop_up, 6 validador, '+' signo from dual
  union all
  select  45 orden, '      CMR' glosa, 'REC_MATRFCMR' cmp, 0 pop_up, 6 validador, '+' signo from dual
  union all
  select  46 orden, '      TRANSBANK' glosa, 'REC_MATRFCRE' cmp, 0 pop_up, 6 validador, '+' signo from dual
  union all
  select  47 orden, '      DEBITO' glosa, 'REC_MATRFDEB' cmp, 0 pop_up, 6 validador, '+' signo from dual
  union all
  select  48 orden, 'REVERSA ACTIVACION' glosa, 'REC_MTOTALREVTRF' cmp, 3 pop_up, 0 validador, '+' signo from dual
  union all
  select  49 orden, '      EFECTIVO' glosa, 'REC_MREVATRFEFEC' cmp, 0 pop_up, 6 validador, '+' signo from dual
  union all
  select  50 orden, '      CMR' glosa, 'REC_MREVATRFCMR' cmp, 0 pop_up, 6 validador, '+' signo from dual
  union all
  select  51 orden, '      TRANSBANK' glosa, 'REC_MREVATRFCHK' cmp, 0 pop_up, 6 validador, '+' signo from dual
  union all
  select  52 orden, '       ECOMPAY' glosa, 'REC_MTOTMISCELANEO' cmp, 0 pop_up, 6 validador, '+' signo from dual
  union all
  select  53 orden, 'ABONO TDE' glosa, 'REC_MABONOTDE' cmp, 0 pop_up, 0 validador, '+' signo from dual
  union all
  select  54 orden, 'REVERSA ABONO TDE' glosa, 'REC_MREVABONOTDE' cmp, 0 pop_up, 0 validador, '+' signo from dual
  union all
  select  55 orden, 'REAJUSTE UF' glosa, null cmp, 1 pop_up, 0 validador, '+' signo from dual
  union all
  select  56 orden, 'TRASPASO TDE' glosa, 'REC_MTRASPASOTDE' cmp, 0 pop_up, 0 validador, '+' signo from dual
  union all
  select  57 orden, 'PAGO KIOSCO' glosa, 'REC_PAGOKIOSCO' cmp, 0 pop_up, 2 validador, '+' signo from dual
  union all
  select  58 orden, 'REV PAGO KIOSCO' glosa, 'REC_REVPAGOKIOSCO' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select  62 orden, 'SELLOS VERDES' glosa, 'REC_MSELLOSVRD' cmp, 0 pop_up, 0 validador, '+' signo from dual
  union all
  select  63 orden, null glosa, null cmp, 1 pop_up, 0 validador, '+' signo from dual
  union all
  select  64 orden, 'RECAUDACION' glosa, 'REC_MRECAUDACIONES' cmp, 3 pop_up, 0 validador, '+' signo from dual
  union all
  select  81 orden, ' EMPRESAS RELACIONADAS' glosa, 'REC_MEMPRELACION' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select  82 orden, ' ENTRADAS' glosa, 'REC_MENTRADAS' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select  83 orden, ' TELEFONIA' glosa, 'REC_MTELEFONIA' cmp, 3 pop_up, 0 validador, '+' signo from dual
  union all
  select  84 orden, '    MOVISTAR' glosa, 'REC_MMOVISTAR' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select  85 orden, '    ENTEL' glosa, 'REC_MENTEL' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select  86 orden, '    CLARO' glosa, 'REC_MCLARO' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select  87 orden, '    BLUETEL' glosa, 'REC_MBLUETEL' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select  88 orden, ' NOVIOS W.PLANNER' glosa, 'REC_MWPLANNER' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select  89 orden, ' DEV. TDE NOVIOS' glosa, 'REC_MDEVTDENOVIOS' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select  91 orden, ' PATENTES' glosa, 'REC_MPATENTES' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select  92 orden, ' SERVICIOS' glosa, 'REC_MSERVICIOS' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select  93 orden, ' DONACIONES POR VUELTO' glosa, 'REC_MDONACIONESVUELTO' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select 110 orden, 'REVERSAS  RECAUDACION' glosa, 'REC_MREVRECAUDACION' cmp, 3 pop_up, 0 validador, '+' signo from dual
  union all
  select 111 orden, '  EMPRESA RELACIONADAS' glosa, 'REC_MREVEMPRELACION' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select 112 orden, '  ENTRADAS' glosa, 'REC_MREVENTRADAS' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select 113 orden, '  NOVIOS W.PLANNER' glosa, 'REC_MREVWPLANNER' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select 114 orden, '  DEV. TDE NOVIOS' glosa, 'REC_MREVDEVTDENOV' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select 115 orden, '  ELIM. TDE NOVIOS' glosa, 'REC_MREVELITDENOV' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select 116 orden, '  PATENTES' glosa, 'REC_MREVPATENTES' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select 117 orden, '  SERVICIOS' glosa, 'REC_MREVSERVICIOS' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select 118 orden, '  DONACIONES POR VUELTO' glosa, 'REC_MREVDONACVUELTO' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select 119 orden, 'CANJE DE PUNTOS' glosa, 'REC_MCANJEPUNTOS' cmp, 0 pop_up, 0 validador, '+' signo from dual
  union all
  select 120 orden, 'REVERSA CANJE PUNTOS' glosa, 'REC_MREVCANJEPUNTOS' cmp, 0 pop_up, 0 validador, '+' signo from dual
  union all
  select 121 orden, 'CAJ. PUNTOS MAS $$$' glosa, 'REC_MCANJEPUNTOSPESOS' cmp, 0 pop_up, 0 validador, '+' signo from dual
  union all
  select 122 orden, 'REV. PUNTOS  MAS $$$' glosa, 'REC_MREVCANJEPUNTOSPESOS' cmp, 0 pop_up, 0 validador, '+' signo from dual
  union all
  select 124 orden, 'VALIDACION ZZZ' glosa, 'REC_MDIFERENCIAZ' cmp, 1 pop_up, 5 validador, '+' signo from dual
  union all
  select 126 orden, '  REC. TERCERO LINIO' glosa, 'REC_RECTERCEROLINIO' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select 127 orden, '  REC. TERCERO ECOMPAY' glosa, 'REC_ECOM' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select 128 orden, '  DEV. TERCERO LINIO' glosa, 'REC_DEVRECTERCEROLINIO' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select 129 orden, '  REC. TERCERO CONNECT' glosa, 'REC_MRECTERCEROCONNECT' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select 130 orden, 'CHEQUES FALABELLA' glosa, 'REC_MCHKFALA' cmp, 0 pop_up, 0 validador, '+' signo from dual
  union all
  select 131 orden, 'QUICKPAYCMR' glosa, 'REC_MQUICKPAYCMR' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select 132 orden, 'QUICKPAYDEBITO' glosa, 'REC_MQUICKPAYBCO' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select 133 orden, 'TICKET REGALO NOVIOS' glosa, 'REC_MTICKETREGNOV' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select 134 orden, 'REV T. REGALO NOVIOS' glosa, 'REC_MREVTICKETREGNOV' cmp, 0 pop_up, 3 validador, '+' signo from dual
  union all
  select 135 orden, 'AJUSTE LEY 20956' glosa, 'REC_MTOTALPESO' cmp, 0 pop_up, 0 validador, '+' signo from dual
  union all
  select 136 orden, 'FPAY' glosa, 'REC_FPAY' cmp, 0 pop_up, 7 validador, '+' signo from dual
  union all
  select 137 orden, null glosa, null cmp, 1 pop_up, 0 validador, '+' signo from dual
)
select 'FALTA en la base (esta en produccion)' problema, p.orden, p.glosa, p.cmp, p.pop_up, p.validador, p.signo
  from (select orden, glosa, cmp, pop_up, validador, signo from prod
        minus
        select vta_order_z, rtrim(vtaglosa_z), upper(trim(vta_cmp_asoc)), nvl(vta_pop_up, 0),
               nvl(vta_validadorzzz, 0), vta_signo
          from vta_paint_z where vta_localiz = 'CHI') p
union all
select 'SOBRA en la base (no esta en produccion)', b.orden, b.glosa, b.cmp, b.pop_up, b.validador, b.signo
  from (select vta_order_z orden, rtrim(vtaglosa_z) glosa, upper(trim(vta_cmp_asoc)) cmp,
               nvl(vta_pop_up, 0) pop_up, nvl(vta_validadorzzz, 0) validador, vta_signo signo
          from vta_paint_z where vta_localiz = 'CHI'
        minus
        select orden, glosa, cmp, pop_up, validador, signo from prod) b
 order by 2, 1;

prompt === 12. Filas fijas de Form19 que no calzan (esperado: 0 filas) ===
with f19 as (
  select   2 fila, 'VTA_MONTOBOL' esperado from dual
  union all
  select   3 fila, 'VTA_MONTONCR' esperado from dual
  union all
  select   4 fila, 'VTA_MONTOFAC' esperado from dual
  union all
  select   5 fila, 'VTA_MONTONDB' esperado from dual
  union all
  select   6 fila, 'REC_MTOTALGUIA' esperado from dual
  union all
  select   7 fila, 'VTA_TOTALVTA' esperado from dual
  union all
  select  13 fila, 'REC_MTARJ' esperado from dual
  union all
  select  14 fila, 'REC_MTRANSBANK' esperado from dual
  union all
  select  15 fila, 'REC_MAEXPRESS' esperado from dual
  union all
  select  24 fila, 'REC_MTICKETRESTAURANT' esperado from dual
  union all
  select  25 fila, 'REC_MTICKETEDENRED' esperado from dual
  union all
  select  26 fila, 'REC_MTICKETSODEXO' esperado from dual
  union all
  select  43 fila, 'REC_MTOTATRF' esperado from dual
  union all
  select  44 fila, 'REC_MATRFEFEC' esperado from dual
  union all
  select  45 fila, 'REC_MATRFCHK' esperado from dual
  union all
  select  46 fila, 'REC_MATRFCMR' esperado from dual
  union all
  select  47 fila, 'REC_MATRFCRE' esperado from dual
  union all
  select  48 fila, 'REC_MATRFDEB' esperado from dual
  union all
  select  49 fila, 'REC_MTOTALREVTRF' esperado from dual
  union all
  select  50 fila, 'REC_MREVATRFEFEC' esperado from dual
  union all
  select  51 fila, 'REC_MREVATRFCMR' esperado from dual
  union all
  select  52 fila, 'REC_MREVATRFCHK' esperado from dual
  union all
  select  58 fila, 'REC_PAGOKIOSCO' esperado from dual
  union all
  select  59 fila, 'REC_REVPAGOKIOSCO' esperado from dual
  union all
  select  62 fila, 'REC_MRECAUDACIONES' esperado from dual
  union all
  select  63 fila, 'REC_MEMPRELACION' esperado from dual
  union all
  select  64 fila, 'REC_MENTRADAS' esperado from dual
  union all
  select  65 fila, 'REC_MTELEFONIA' esperado from dual
  union all
  select  66 fila, 'REC_MMOVISTAR' esperado from dual
  union all
  select  67 fila, 'REC_MENTEL' esperado from dual
  union all
  select  68 fila, 'REC_MCLARO' esperado from dual
  union all
  select  69 fila, 'REC_MBLUETEL' esperado from dual
  union all
  select  70 fila, 'REC_MWPLANNER' esperado from dual
  union all
  select  71 fila, 'REC_MDEVTDENOVIOS' esperado from dual
  union all
  select  72 fila, 'REC_MPATENTES' esperado from dual
  union all
  select  73 fila, 'REC_MSERVICIOS' esperado from dual
  union all
  select  74 fila, 'REC_MDONACIONESVUELTO' esperado from dual
  union all
  select  75 fila, 'REC_MREVRECAUDACION' esperado from dual
  union all
  select  76 fila, 'REC_MREVEMPRELACION' esperado from dual
  union all
  select  77 fila, 'REC_MREVENTRADAS' esperado from dual
  union all
  select  78 fila, 'REC_MREVWPLANNER' esperado from dual
  union all
  select  79 fila, 'REC_MREVDEVTDENOV' esperado from dual
  union all
  select  80 fila, 'REC_MREVELITDENOV' esperado from dual
  union all
  select  81 fila, 'REC_MREVPATENTES' esperado from dual
  union all
  select  82 fila, 'REC_MREVSERVICIOS' esperado from dual
  union all
  select  83 fila, 'REC_MREVDONACVUELTO' esperado from dual
  union all
  select  96 fila, 'REC_MTICKETREGNOV' esperado from dual
  union all
  select  97 fila, 'REC_MREVTICKETREGNOV' esperado from dual
)
select f.fila, f.esperado, z.vta_cmp_asoc encontrado
  from f19 f,
       (select row_number() over (order by vta_order_z) fila, vta_cmp_asoc
          from vta_paint_z where vta_localiz = 'CHI') z
 where z.fila (+) = f.fila
   and nvl(upper(trim(z.vta_cmp_asoc)), '-') <> f.esperado
 order by f.fila;

prompt === 13. Columnas que usa la carga y faltan en este ambiente (esperado: 0 filas) ===
with req as (
  select 'VTA_ZZZ' tabla, 'REC_TECHKEY' columna from dual
  union all
  select 'VTA_ZZZ', 'REC_FECHAPROCESO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTALGUIA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MEFECTIVOPOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCHKDIA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCHKFECHA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTRANSBANK' from dual
  union all
  select 'VTA_ZZZ', 'REC_MAEXPRESS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MSODIMAC' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCMR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRECTERCERO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTREGALO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTCONVENIO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MGIFTGEXT' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTFACXCOB' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTDE' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTICKETEDENRED' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTICKETSODEXO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MGUIACANJEPUNTOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MDOTACIONES' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRETIROS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MATESORAMIENTO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MABONOCMR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTSIF' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTEMPRESA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MAVANCECMR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRECAUDACION' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTRANSFERENCIA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVERSATRANS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRETIROTRANS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTRANSFERENCIAINT' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVERSATRANSINT' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRETIROTRANSINT' from dual
  union all
  select 'VTA_ZZZ', 'REC_MATRFEFEC' from dual
  union all
  select 'VTA_ZZZ', 'REC_MATRFCHK' from dual
  union all
  select 'VTA_ZZZ', 'REC_MATRFCMR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MATRFCRE' from dual
  union all
  select 'VTA_ZZZ', 'REC_MATRFDEB' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVATRFEFEC' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVATRFCMR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVATRFCHK' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTMISCELANEO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MABONOTDE' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVABONOTDE' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTRASPASOTDE' from dual
  union all
  select 'VTA_ZZZ', 'REC_PAGOKIOSCO' from dual
  union all
  select 'VTA_ZZZ', 'REC_REVPAGOKIOSCO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MSELLOSVRD' from dual
  union all
  select 'VTA_ZZZ', 'REC_MEMPRELACION' from dual
  union all
  select 'VTA_ZZZ', 'REC_MENTRADAS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MMOVISTAR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MENTEL' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCLARO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MBLUETEL' from dual
  union all
  select 'VTA_ZZZ', 'REC_MWPLANNER' from dual
  union all
  select 'VTA_ZZZ', 'REC_MDEVTDENOVIOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MPATENTES' from dual
  union all
  select 'VTA_ZZZ', 'REC_MSERVICIOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MDONACIONESVUELTO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVEMPRELACION' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVENTRADAS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVWPLANNER' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVDEVTDENOV' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVELITDENOV' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVPATENTES' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVSERVICIOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVDONACVUELTO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCANJEPUNTOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVCANJEPUNTOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCANJEPUNTOSPESOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVCANJEPUNTOSPESOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_RECTERCEROLINIO' from dual
  union all
  select 'VTA_ZZZ', 'REC_ECOM' from dual
  union all
  select 'VTA_ZZZ', 'REC_DEVRECTERCEROLINIO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRECTERCEROCONNECT' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCHKFALA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MQUICKPAYCMR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MQUICKPAYBCO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTICKETREGNOV' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVTICKETREGNOV' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTALPESO' from dual
  union all
  select 'VTA_ZZZ', 'REC_FPAY' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTARJ' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTICKETRESTAURANT' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTATRF' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTALREVTRF' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTELEFONIA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRECAUDACIONES' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTRECAUDA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVRECAUDACION' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTREVRECAUDA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MDIFERENCIAZ' from dual
  union all
  select 'VTA_ZZZ', 'REC_MPREPCLARO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MEFECTIVO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MGIFTPERCORP' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_FECHA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_LOCAL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_TERMINAL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_TIPOREG' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_SECUENCIA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_FECHA_VENTA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONTOBOL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONTOFAC' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONTONCR' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_TOTALVTA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_NUMBOL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_NUMFAC' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_NUMNCR' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONBOL_IVA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONBOL_AD' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONBOL_EX' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONIVA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONADIC' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_BOLINICIAL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_BOLFINAL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_CANTBOL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_NROLLO' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_CREPO_INICIAL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_CREPO_FINAL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_ESTADO' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_TIPOF8' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_SECUENCIA_SRX' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_HORA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_VENDEDOR' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_TECHKEY' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MMONTOBOLPER' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MMONTOTKRUC' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MMONTONDB' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MNETOTKT' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_RECAUDACION' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_REVRECAUDA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONTONDB' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONTOGUIA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_TRASPASADO_POR' from dual
  union all
  select 'VTA_TERMSTAT', 'TER_LOCAL' from dual
  union all
  select 'VTA_TERMSTAT', 'TER_TERMINAL' from dual
  union all
  select 'VTA_TERMSTAT', 'TER_FECHA' from dual
  union all
  select 'VTA_TERMSTAT', 'TER_ESTADO' from dual
  union all
  select 'VTA_TERMSTAT', 'TER_NOTAS' from dual
  union all
  select 'VTA_TERMSTAT', 'TER_CERRADOPOR' from dual
  union all
  select 'VTA_ESTATUS', 'VTA_STFECHA' from dual
  union all
  select 'VTA_ESTATUS', 'VTA_STLOCAL' from dual
  union all
  select 'VTA_ESTATUS', 'VTA_STRECAUDA' from dual
  union all
  select 'VTA_TERMINALES', 'TER_LOCAL' from dual
  union all
  select 'VTA_TERMINALES', 'TER_TERMINAL' from dual
  union all
  select 'VTA_TERMINALES', 'TER_FECHABAJA' from dual
)
select r.tabla, r.columna
  from req r
 where not exists (select 1 from user_tab_columns c
                    where c.table_name = r.tabla and c.column_name = r.columna)
 order by r.tabla, r.columna;

prompt === 14. NOT NULL sin default que la carga no escribe en VTA_ZZZ / VTA_LIBVTA (esperado: 0 filas; si hay, ORA-01400 al Cargar) ===
with req as (
  select 'VTA_ZZZ' tabla, 'REC_TECHKEY' columna from dual
  union all
  select 'VTA_ZZZ', 'REC_FECHAPROCESO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTALGUIA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MEFECTIVOPOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCHKDIA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCHKFECHA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTRANSBANK' from dual
  union all
  select 'VTA_ZZZ', 'REC_MAEXPRESS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MSODIMAC' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCMR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRECTERCERO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTREGALO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTCONVENIO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MGIFTGEXT' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTFACXCOB' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTDE' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTICKETEDENRED' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTICKETSODEXO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MGUIACANJEPUNTOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MDOTACIONES' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRETIROS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MATESORAMIENTO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MABONOCMR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTSIF' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTEMPRESA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MAVANCECMR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRECAUDACION' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTRANSFERENCIA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVERSATRANS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRETIROTRANS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTRANSFERENCIAINT' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVERSATRANSINT' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRETIROTRANSINT' from dual
  union all
  select 'VTA_ZZZ', 'REC_MATRFEFEC' from dual
  union all
  select 'VTA_ZZZ', 'REC_MATRFCHK' from dual
  union all
  select 'VTA_ZZZ', 'REC_MATRFCMR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MATRFCRE' from dual
  union all
  select 'VTA_ZZZ', 'REC_MATRFDEB' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVATRFEFEC' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVATRFCMR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVATRFCHK' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTMISCELANEO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MABONOTDE' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVABONOTDE' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTRASPASOTDE' from dual
  union all
  select 'VTA_ZZZ', 'REC_PAGOKIOSCO' from dual
  union all
  select 'VTA_ZZZ', 'REC_REVPAGOKIOSCO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MSELLOSVRD' from dual
  union all
  select 'VTA_ZZZ', 'REC_MEMPRELACION' from dual
  union all
  select 'VTA_ZZZ', 'REC_MENTRADAS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MMOVISTAR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MENTEL' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCLARO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MBLUETEL' from dual
  union all
  select 'VTA_ZZZ', 'REC_MWPLANNER' from dual
  union all
  select 'VTA_ZZZ', 'REC_MDEVTDENOVIOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MPATENTES' from dual
  union all
  select 'VTA_ZZZ', 'REC_MSERVICIOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MDONACIONESVUELTO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVEMPRELACION' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVENTRADAS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVWPLANNER' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVDEVTDENOV' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVELITDENOV' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVPATENTES' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVSERVICIOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVDONACVUELTO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCANJEPUNTOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVCANJEPUNTOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCANJEPUNTOSPESOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVCANJEPUNTOSPESOS' from dual
  union all
  select 'VTA_ZZZ', 'REC_RECTERCEROLINIO' from dual
  union all
  select 'VTA_ZZZ', 'REC_ECOM' from dual
  union all
  select 'VTA_ZZZ', 'REC_DEVRECTERCEROLINIO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRECTERCEROCONNECT' from dual
  union all
  select 'VTA_ZZZ', 'REC_MCHKFALA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MQUICKPAYCMR' from dual
  union all
  select 'VTA_ZZZ', 'REC_MQUICKPAYBCO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTICKETREGNOV' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVTICKETREGNOV' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTALPESO' from dual
  union all
  select 'VTA_ZZZ', 'REC_FPAY' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTARJ' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTICKETRESTAURANT' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTATRF' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTALREVTRF' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTELEFONIA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MRECAUDACIONES' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTRECAUDA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MREVRECAUDACION' from dual
  union all
  select 'VTA_ZZZ', 'REC_MTOTREVRECAUDA' from dual
  union all
  select 'VTA_ZZZ', 'REC_MDIFERENCIAZ' from dual
  union all
  select 'VTA_ZZZ', 'REC_MPREPCLARO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MEFECTIVO' from dual
  union all
  select 'VTA_ZZZ', 'REC_MGIFTPERCORP' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_FECHA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_LOCAL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_TERMINAL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_TIPOREG' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_SECUENCIA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_FECHA_VENTA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONTOBOL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONTOFAC' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONTONCR' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_TOTALVTA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_NUMBOL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_NUMFAC' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_NUMNCR' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONBOL_IVA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONBOL_AD' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONBOL_EX' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONIVA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONADIC' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_BOLINICIAL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_BOLFINAL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_CANTBOL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_NROLLO' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_CREPO_INICIAL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_CREPO_FINAL' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_ESTADO' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_TIPOF8' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_SECUENCIA_SRX' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_HORA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_VENDEDOR' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_TECHKEY' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MMONTOBOLPER' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MMONTOTKRUC' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MMONTONDB' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MNETOTKT' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_RECAUDACION' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_REVRECAUDA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONTONDB' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_MONTOGUIA' from dual
  union all
  select 'VTA_LIBVTA', 'VTA_TRASPASADO_POR' from dual
  union all
  select 'VTA_TERMSTAT', 'TER_LOCAL' from dual
  union all
  select 'VTA_TERMSTAT', 'TER_TERMINAL' from dual
  union all
  select 'VTA_TERMSTAT', 'TER_FECHA' from dual
  union all
  select 'VTA_TERMSTAT', 'TER_ESTADO' from dual
  union all
  select 'VTA_TERMSTAT', 'TER_NOTAS' from dual
  union all
  select 'VTA_TERMSTAT', 'TER_CERRADOPOR' from dual
  union all
  select 'VTA_ESTATUS', 'VTA_STFECHA' from dual
  union all
  select 'VTA_ESTATUS', 'VTA_STLOCAL' from dual
  union all
  select 'VTA_ESTATUS', 'VTA_STRECAUDA' from dual
  union all
  select 'VTA_TERMINALES', 'TER_LOCAL' from dual
  union all
  select 'VTA_TERMINALES', 'TER_TERMINAL' from dual
  union all
  select 'VTA_TERMINALES', 'TER_FECHABAJA' from dual
)
select c.table_name, c.column_name, c.data_type
  from user_tab_columns c
 where c.table_name in ('VTA_ZZZ', 'VTA_LIBVTA')
   and c.nullable = 'N'
   and c.default_length is null
   and not exists (select 1 from req r where r.tabla = c.table_name and r.columna = c.column_name)
 order by c.table_name, c.column_id;

prompt === 15. Columnas de VTA_ZZZ que no estan en produccion (produccion: 0 filas; test: 9, se ignoran) ===
with prod as (
  select 'REC_TECHKEY' columna from dual
  union all
  select 'REC_MEFECTIVO' from dual
  union all
  select 'REC_MCHKDIA' from dual
  union all
  select 'REC_MCHKFECHA' from dual
  union all
  select 'REC_MTRANSBANK' from dual
  union all
  select 'REC_MAEXPRESS' from dual
  union all
  select 'REC_MCMR' from dual
  union all
  select 'REC_MCHKFALA' from dual
  union all
  select 'REC_MTREGALO' from dual
  union all
  select 'REC_MDOTACIONES' from dual
  union all
  select 'REC_MRETIROS' from dual
  union all
  select 'REC_MABONOCMR' from dual
  union all
  select 'REC_MAVANCECMR' from dual
  union all
  select 'REC_MATRFEFEC' from dual
  union all
  select 'REC_MATRFCHK' from dual
  union all
  select 'REC_MATRFCMR' from dual
  union all
  select 'REC_MTOTATRF' from dual
  union all
  select 'REC_MRECAUDACION' from dual
  union all
  select 'REC_MSELLOSVRD' from dual
  union all
  select 'REC_MTRANSFERENCIA' from dual
  union all
  select 'REC_MREVERSATRANS' from dual
  union all
  select 'REC_MRETIROTRANS' from dual
  union all
  select 'REC_MTOTRECAUDA' from dual
  union all
  select 'REC_MTOTREVRECAUDA' from dual
  union all
  select 'REC_MRECAUDAEFEC' from dual
  union all
  select 'REC_MTOTCONVENIO' from dual
  union all
  select 'REC_MTOTFACXCOB' from dual
  union all
  select 'REC_FECHAPROCESO' from dual
  union all
  select 'REC_MTOTSUPERAVANCE' from dual
  union all
  select 'REC_MTOTPAGOBANCO' from dual
  union all
  select 'REC_MTOTMISCELANEO' from dual
  union all
  select 'REC_MTOTSIF' from dual
  union all
  select 'REC_MTOTEMPRESA' from dual
  union all
  select 'REC_MCANJEPUNTOS' from dual
  union all
  select 'REC_MREVCANJEPUNTOS' from dual
  union all
  select 'REC_MTDE' from dual
  union all
  select 'REC_MABONOTDE' from dual
  union all
  select 'REC_MTRASPASOTDE' from dual
  union all
  select 'REC_MINTERESES' from dual
  union all
  select 'REC_MSODIMAC' from dual
  union all
  select 'REC_MTARJ' from dual
  union all
  select 'REC_MRETIROTRANSCMP' from dual
  union all
  select 'REC_MPRESTO' from dual
  union all
  select 'REC_MTRASPASOTDECMP' from dual
  union all
  select 'REC_MATESORAMIENTO' from dual
  union all
  select 'REC_MPREPMOVISTAR' from dual
  union all
  select 'REC_MATRFDEB' from dual
  union all
  select 'REC_MATRFCRE' from dual
  union all
  select 'REC_MREVABONOTDE' from dual
  union all
  select 'REC_MREVATRFEFEC' from dual
  union all
  select 'REC_MREVATRFCHK' from dual
  union all
  select 'REC_MREVATRFCMR' from dual
  union all
  select 'REC_MTRANSFERENCIAINT' from dual
  union all
  select 'REC_MREVERSATRANSINT' from dual
  union all
  select 'REC_MRETIROTRANSINT' from dual
  union all
  select 'REC_MCANJEPUNTOSPESOS' from dual
  union all
  select 'REC_MREVCANJEPUNTOSPESOS' from dual
  union all
  select 'REC_MPREPENTEL' from dual
  union all
  select 'REC_MPREPCLARO' from dual
  union all
  select 'REC_NVERSION' from dual
  union all
  select 'REC_MGIFTGEXT' from dual
  union all
  select 'REC_MTOTALREVTRF' from dual
  union all
  select 'REC_MEFECTIVOPOS' from dual
  union all
  select 'REC_MNDEBITO' from dual
  union all
  select 'REC_MRECAUDACIONES' from dual
  union all
  select 'REC_MEMPRELACION' from dual
  union all
  select 'REC_MENTRADAS' from dual
  union all
  select 'REC_MTELEFONIA' from dual
  union all
  select 'REC_MMOVISTAR' from dual
  union all
  select 'REC_MENTEL' from dual
  union all
  select 'REC_MCLARO' from dual
  union all
  select 'REC_MBLUETEL' from dual
  union all
  select 'REC_MWPLANNER' from dual
  union all
  select 'REC_MDEVTDENOVIOS' from dual
  union all
  select 'REC_MELIMTDENOVIOS' from dual
  union all
  select 'REC_MPATENTES' from dual
  union all
  select 'REC_MSERVICIOS' from dual
  union all
  select 'REC_MDONACIONESVUELTO' from dual
  union all
  select 'REC_MREVRECAUDACION' from dual
  union all
  select 'REC_MREVEMPRELACION' from dual
  union all
  select 'REC_MREVENTRADAS' from dual
  union all
  select 'REC_MREVWPLANNER' from dual
  union all
  select 'REC_MREVDEVTDENOV' from dual
  union all
  select 'REC_MREVELITDENOV' from dual
  union all
  select 'REC_MREVPATENTES' from dual
  union all
  select 'REC_MREVSERVICIOS' from dual
  union all
  select 'REC_MREVDONACVUELTO' from dual
  union all
  select 'REC_MDIFERENCIAZ' from dual
  union all
  select 'REC_MGIFTPERCORP' from dual
  union all
  select 'REC_MTOTALGUIA' from dual
  union all
  select 'REC_MTICKETRESTAURANT' from dual
  union all
  select 'REC_MTICKETEDENRED' from dual
  union all
  select 'REC_MTICKETSODEXO' from dual
  union all
  select 'REC_MGUIACANJEPUNTOS' from dual
  union all
  select 'REC_MRECARGATEL' from dual
  union all
  select 'REC_MRECARGATV' from dual
  union all
  select 'REC_MRECTERCERO' from dual
  union all
  select 'REC_MQUICKPAYCMR' from dual
  union all
  select 'REC_MQUICKPAYBCO' from dual
  union all
  select 'REC_MREVTICKETREGNOV' from dual
  union all
  select 'REC_MTICKETREGNOV' from dual
  union all
  select 'REC_MTOTALPESO' from dual
  union all
  select 'REC_RECTERCEROLINIO' from dual
  union all
  select 'REC_DEVRECTERCEROLINIO' from dual
  union all
  select 'REC_SUMRECTERCEROLINIO' from dual
  union all
  select 'REC_FPAY' from dual
  union all
  select 'REC_ECOM' from dual
  union all
  select 'REC_MRECTERCEROCONNECT' from dual
  union all
  select 'REC_PAGOKIOSCO' from dual
  union all
  select 'REC_REVPAGOKIOSCO' from dual
)
select c.column_id, c.column_name
  from user_tab_columns c
 where c.table_name = 'VTA_ZZZ'
   and not exists (select 1 from prod p where p.columna = c.column_name)
 order by c.column_id;
