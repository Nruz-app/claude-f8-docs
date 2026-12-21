-- =====================================================================
-- FCDVT-1 - 00_homologa_paint_z.sql  (v2, xintec-nruz 15-12-2026)
-- Deja VTA_PAINT_Z de CHI IGUAL A PRODUCCION (100 filas).
--
-- Fuente de verdad: export de PRODUCCION del 15-12-2026
--   docs/Req-FCDVT-1-carga-masiva-z-chi/vta_paint_z_PROD_CHI_2026-12-15.csv
-- (VTA_LOCALIZ, VTAGLOSA_Z, VTA_CMP_ASOC, VTA_ORDER_Z, VTA_POP_UP,
--  VTA_VALIDADORZZZ, VTA_SIGNO). PRODUCCION NO SE TOCA.
--
-- Por que: test tenia otra configuracion (108 filas, 92 conceptos editables,
-- otros ordenes y validadores). Form19 (Ingreso de Cierres de Terminal) usa
-- numeros de fila fijos de la grilla, que son posiciones de VTA_PAINT_Z
-- (GrabarTerceraZZZ: filas 58+96 y 59+97; Grid1_KeyPress: totales de las
-- filas 7, 13, 24, 43, 49, 62, 65 y 75). Con la tabla de test la fila 59 era
-- un titulo vacio y CDbl("") daba "Error 13: No coinciden los tipos".
-- Con la tabla de produccion todas esas filas calzan.
--
-- Reemplaza la v1 de este script (23-11-2026), que partia de una premisa
-- equivocada: 'REV PAGO KIOSCO' y 'ECOMPAY' SI existen en produccion
-- (orden 58 -> REC_REVPAGOKIOSCO y orden 52 -> REC_MTOTMISCELANEO).
-- La v1 queda en anterior_2026-12-15/.
--
-- Pasos:
--   0) respaldo de las filas CHI actuales en VTA_PAINT_Z_CHI_BK1215 (solo si
--      no existe: una segunda ejecucion no pisa el respaldo original);
--   1) borra las filas CHI e inserta las 100 de produccion;
--   2) VTA_DENOM (no viene en el export) se conserva del respaldo para el
--      mismo vta_cmp_asoc; los conceptos nuevos y los titulos quedan en null;
--   3) commit y verificaciones.
-- Reejecutable. Rollback: traspaso_test/ROLLBACK_TEST_FCDVT-1_v2.sql.
--
-- Ejecutar SOLO en DESARROLLO y TEST (como dueno de VTA_*), antes de
-- INSTALAR.sql o del traspaso. NUNCA en produccion.
-- =====================================================================
set serveroutput on

-- 0) Respaldo (solo la primera vez)
declare
  v_n number;
begin
  select count(*) into v_n from user_tables where table_name = 'VTA_PAINT_Z_CHI_BK1215';
  if v_n = 0 then
    execute immediate 'create table VTA_PAINT_Z_CHI_BK1215 as '
                   || 'select * from vta_paint_z where vta_localiz = ''CHI''';
    dbms_output.put_line('Respaldo creado: VTA_PAINT_Z_CHI_BK1215');
  else
    dbms_output.put_line('El respaldo VTA_PAINT_Z_CHI_BK1215 ya existe; no se pisa');
  end if;
end;
/

-- 1) Las 100 filas de produccion
delete from vta_paint_z where vta_localiz = 'CHI';

insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'VENTAS', null, 0, 1, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', ' BOLETAS', 'vta_montobol', 1, 0, 1, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', ' N.CREDITO', 'vta_montoncr', 2, 0, 1, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', ' FACTURA', 'vta_montofac', 3, 0, 1, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', ' N.DEBITO', 'VTA_MONTONDB', 4, 0, 1, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', ' GUIAS FACTURABLES', 'REC_MTOTALGUIA', 5, 0, 1, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'TOTALES', 'vta_totalvta', 6, 3, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'FORMAS DE PAGO', null, 7, 1, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'EFECTIVO', 'rec_mefectivo', 8, 3, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'EFECTIVO P.O.S', 'REC_MEFECTIVOPOS', 9, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'CHEQUES AL DIA', 'rec_mchkdia', 10, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'CHEQUES A FECHA', 'rec_mchkfecha', 11, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'TOTAL TARJETAS', 'rec_mtarj', 12, 3, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  TRANSBANK', 'rec_mtransbank', 13, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  3CSI', 'rec_maexpress', 14, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'DEBITO', 'rec_msodimac', 15, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'CMR', 'rec_mcmr', 16, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'REC. TERCERO', 'REC_MRECTERCERO', 17, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'GIFT CARD', 'rec_mtregalo', 18, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'GIFT CARD EMPRESA', 'rec_mtotconvenio', 19, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'GIFT CARD EXT.', 'REC_MGIFTGEXT', 20, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'FACTURAS X COBRAR', 'rec_mtotfacxcob', 21, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'TDE', 'rec_mtde', 22, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'TICKET RESTAURANT', 'REC_MTICKETRESTAURANT', 23, 3, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  EDENRED', 'REC_MTICKETEDENRED', 24, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  SODEXO', 'REC_MTICKETSODEXO', 25, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'GUIAS CANJE PUNTOS', 'REC_MGUIACANJEPUNTOS', 26, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'OTROS INGRESOS Y EGRESOS', null, 27, 1, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'DOTACIONES', 'rec_mdotaciones', 28, 0, 4, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'RETIROS', 'rec_mretiros', 29, 0, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'ATESORAMIENTO', 'REC_MATESORAMIENTO', 30, 0, 4, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'PAGO CMR', 'rec_mabonocmr', 31, 0, 2, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'PAGO FACTURAS', 'REC_MTOTSIF', 32, 0, 2, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'PAGO GIFT CORP', 'REC_MTOTEMPRESA', 33, 0, 2, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'AVANCE CMR', 'rec_mavancecmr', 34, 0, 2, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'PAGO.CHEQUE FALABELLA.', 'rec_mrecaudacion', 35, 0, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'ENVIO DINERO NAC. WU.', 'rec_mtransferencia', 36, 0, 5, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'REV.ENV.DINERO NAC. WU.', 'rec_mreversatrans', 37, 0, 5, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'RETIRO DINERO NAC. WU.', 'rec_mretirotrans', 38, 0, 5, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'ENVIO DINERO INT.WU.', 'REC_MTRANSFERENCIAINT', 39, 0, 5, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'REV.ENV.DINERO INT.WU.', 'REC_MREVERSATRANSINT', 40, 0, 5, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'RETIRO DINERO INT.WU.', 'REC_MRETIROTRANSINT', 41, 0, 5, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'ACT. GIFT CARD', 'rec_mtotatrf', 42, 3, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '      EFECTIVO', 'rec_matrfefec', 43, 0, 6, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '      CHEQUE', 'rec_matrfchk', 44, 0, 6, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '      CMR', 'rec_matrfcmr', 45, 0, 6, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '      TRANSBANK', 'REC_MATRFCRE', 46, 0, 6, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '      DEBITO', 'REC_MATRFDEB', 47, 0, 6, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'REVERSA ACTIVACION', 'REC_MTOTALREVTRF', 48, 3, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '      EFECTIVO', 'REC_MREVATRFEFEC', 49, 0, 6, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '      CMR', 'REC_MREVATRFCMR', 50, 0, 6, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '      TRANSBANK', 'REC_MREVATRFCHK', 51, 0, 6, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '       ECOMPAY', 'REC_MTOTMISCELANEO', 52, 0, 6, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'ABONO TDE', 'rec_mabonotde', 53, 0, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'REVERSA ABONO TDE', 'REC_MREVABONOTDE', 54, 0, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'REAJUSTE UF', null, 55, 1, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'TRASPASO TDE', 'rec_mtraspasotde', 56, 0, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'PAGO KIOSCO', 'rec_pagokiosco', 57, 0, 2, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'REV PAGO KIOSCO', 'rec_revpagokiosco', 58, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'SELLOS VERDES', 'rec_msellosvrd', 62, 0, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', null, null, 63, 1, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'RECAUDACION', 'REC_MRECAUDACIONES', 64, 3, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', ' EMPRESAS RELACIONADAS', 'REC_MEMPRELACION', 81, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', ' ENTRADAS', 'REC_MENTRADAS', 82, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', ' TELEFONIA', 'REC_MTELEFONIA', 83, 3, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '    MOVISTAR', 'REC_MMOVISTAR', 84, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '    ENTEL', 'REC_MENTEL', 85, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '    CLARO', 'REC_MCLARO', 86, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '    BLUETEL', 'REC_MBLUETEL', 87, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', ' NOVIOS W.PLANNER', 'REC_MWPLANNER', 88, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', ' DEV. TDE NOVIOS', 'REC_MDEVTDENOVIOS', 89, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', ' PATENTES', 'REC_MPATENTES', 91, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', ' SERVICIOS', 'REC_MSERVICIOS', 92, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', ' DONACIONES POR VUELTO', 'REC_MDONACIONESVUELTO', 93, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'REVERSAS  RECAUDACION', 'REC_MREVRECAUDACION', 110, 3, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  EMPRESA RELACIONADAS', 'REC_MREVEMPRELACION', 111, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  ENTRADAS', 'REC_MREVENTRADAS', 112, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  NOVIOS W.PLANNER', 'REC_MREVWPLANNER', 113, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  DEV. TDE NOVIOS', 'REC_MREVDEVTDENOV', 114, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  ELIM. TDE NOVIOS', 'REC_MREVELITDENOV', 115, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  PATENTES', 'REC_MREVPATENTES', 116, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  SERVICIOS', 'REC_MREVSERVICIOS', 117, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  DONACIONES POR VUELTO', 'REC_MREVDONACVUELTO', 118, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'CANJE DE PUNTOS', 'rec_mcanjepuntos', 119, 0, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'REVERSA CANJE PUNTOS', 'rec_mrevcanjepuntos', 120, 0, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'CAJ. PUNTOS MAS $$$', 'REC_MCANJEPUNTOSPESOS', 121, 0, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'REV. PUNTOS  MAS $$$', 'REC_MREVCANJEPUNTOSPESOS', 122, 0, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'VALIDACION ZZZ', 'REC_MDIFERENCIAZ', 124, 1, 5, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  REC. TERCERO LINIO', 'REC_RECTERCEROLINIO', 126, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  REC. TERCERO ECOMPAY', 'REC_ECOM', 127, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  DEV. TERCERO LINIO', 'REC_DEVRECTERCEROLINIO', 128, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', '  REC. TERCERO CONNECT', 'REC_MRECTERCEROCONNECT', 129, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'CHEQUES FALABELLA', 'rec_mchkfala', 130, 0, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'QUICKPAYCMR', 'REC_MQUICKPAYCMR', 131, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'QUICKPAYDEBITO', 'REC_MQUICKPAYBCO', 132, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'TICKET REGALO NOVIOS', 'REC_MTICKETREGNOV', 133, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'REV T. REGALO NOVIOS', 'REC_MREVTICKETREGNOV', 134, 0, 3, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'AJUSTE LEY 20956', 'REC_MTOTALPESO', 135, 0, 0, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', 'FPAY', 'REC_FPAY', 136, 0, 7, '+');
insert into vta_paint_z (vta_localiz, vtaglosa_z, vta_cmp_asoc, vta_order_z, vta_pop_up, vta_validadorzzz, vta_signo)
  values ('CHI', null, null, 137, 1, 0, '+');

-- 2) VTA_DENOM: el que tenia la base para el mismo concepto
update vta_paint_z z
   set z.vta_denom = (select max(b.vta_denom) from VTA_PAINT_Z_CHI_BK1215 b
                       where upper(trim(b.vta_cmp_asoc)) = upper(trim(z.vta_cmp_asoc)))
 where z.vta_localiz = 'CHI'
   and z.vta_cmp_asoc is not null;

-- EDITAR (opcional): para dejar tambien VTA_DENOM igual a produccion, en
-- produccion ejecutar (solo lectura):
--   select vta_order_z, vta_denom from vta_paint_z
--    where vta_localiz = 'CHI' and vta_denom is not null order by 1;
-- y aqui, por cada fila:
--   update vta_paint_z set vta_denom = <valor>
--    where vta_localiz = 'CHI' and vta_order_z = <orden>;

commit;

-- ---------------------------------------------------------------------
-- Verificaciones
-- ---------------------------------------------------------------------
prompt === V1. Filas CHI por pop_up (esperado: 0 -> 84, 1 -> 7, 3 -> 9; total 100) ===
select nvl(vta_pop_up, 0) pop_up, count(*) cant
  from vta_paint_z where vta_localiz = 'CHI'
 group by nvl(vta_pop_up, 0) order by 1;

prompt === V2. Diferencias con produccion (esperado: 0 filas) ===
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

prompt === V3. Conceptos sin columna en VTA_LIBVTA / VTA_ZZZ (esperado: 0 filas) ===
select z.vta_order_z, z.vta_cmp_asoc
  from vta_paint_z z
 where z.vta_localiz = 'CHI'
   and nvl(z.vta_pop_up, 0) in (0, 3)
   and z.vta_cmp_asoc is not null
   and not exists (select 1 from user_tab_columns c
                    where c.column_name = upper(trim(z.vta_cmp_asoc))
                      and c.table_name in ('VTA_LIBVTA', 'VTA_ZZZ'))
 order by 1;

prompt === V4. Filas fijas de Form19 (esperado: 48 filas, todas OK) ===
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
select f.fila, f.esperado, z.vta_cmp_asoc encontrado,
       case when upper(trim(z.vta_cmp_asoc)) = f.esperado then 'OK' else 'MAL' end estado
  from f19 f,
       (select row_number() over (order by vta_order_z) fila, vta_cmp_asoc
          from vta_paint_z where vta_localiz = 'CHI') z
 where z.fila (+) = f.fila
 order by f.fila;

prompt === V5. VTA_DENOM conservado (informativo) ===
select vta_order_z, vtaglosa_z, vta_cmp_asoc, vta_denom
  from vta_paint_z where vta_localiz = 'CHI' and vta_denom is not null
 order by vta_order_z;
