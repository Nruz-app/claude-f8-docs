-- =====================================================================
-- FCDVT-1 - 00_homologa_zzz.sql  (v2.1 xintec-nruz 16-12-2026)
-- VTA_ZZZ de DESARROLLO/TEST con las columnas de PRODUCCION.
--
-- Regla (decision del usuario, 16-12-2026): el flujo esta ENFOCADO EN
-- PRODUCCION y produccion NO se modifica. Si produccion tiene una columna de
-- VTA_ZZZ que el ambiente no tiene, este script la crea (solo desa/test). Las
-- columnas que sobran en el ambiente son error de ambiente: se informan y se
-- IGNORAN (no se borran). En test sobran 9:
--   REC_MPAGOGIFTCORP, REC_JVALDEZ, REC_FAZZIL, REC_RAPPI, REC_PEDIDOSYA,
--   REC_SODEXO, REC_UBEREATS, REC_CORNERSHOP, REC_APP
--
-- Fuente: columnas de VTA_ZZZ de produccion entregadas por el usuario
-- (docs/Req-FCDVT-1-carga-masiva-z-chi/VTA_ZZZ_columnas_TEST_PROD_2026-12-16.txt,
-- 110 columnas; ahi los nombres de produccion vienen cortados: "C_X" =
-- "REC_X"). El export no trae tipos: el tipo y el default de cada columna se
-- toman del clon de test (docs/ddl/test_2026-10-26). Al 16-12-2026 test y
-- desarrollo ya tienen las 110: el script no agrega nada (queda como guarda).
--
-- Reemplaza la v1 (23-11-2026), que agregaba REC_APP diciendo que existia en
-- produccion: REC_APP NO existe en produccion (v1 en anterior_2026-12-16/).
--
-- Reejecutable. Como dueno de VTA_*, en DESARROLLO y TEST, despues de
-- 00_homologa_paint_z.sql. NUNCA en produccion.
-- Rollback: si agrega columnas, las lista con "Agregada:"; quitarlas a mano
-- (alter table VTA_ZZZ drop column ...) solo si no tienen datos.
-- =====================================================================
set serveroutput on

declare
  v_tabla  varchar2(30) := 'VTA_ZZZ';   -- Chile: sin prefijo
  v_agrega number := 0;

  procedure pr_agrega (p_col in varchar2, p_tipo in varchar2) is
    v_n number;
  begin
    select count(*) into v_n from user_tab_columns
     where table_name = v_tabla and column_name = p_col;
    if v_n = 0 then
      execute immediate 'alter table ' || v_tabla || ' add (' || p_col || ' ' || p_tipo || ')';
      dbms_output.put_line('Agregada: ' || p_col || ' ' || p_tipo);
      v_agrega := v_agrega + 1;
    end if;
  end pr_agrega;
begin
  -- EDITAR (solo si alguna se llegara a agregar): confirmar su tipo en
  -- produccion (solo lectura):
  --   select column_name, data_type, data_precision, data_scale, nullable
  --     from user_tab_columns where table_name = 'VTA_ZZZ' order by column_id;
  pr_agrega('REC_TECHKEY', 'number');   -- NOT NULL sin default (PK): nunca falta
  pr_agrega('REC_MEFECTIVO', 'number(15,2)');
  pr_agrega('REC_MCHKDIA', 'number(15,2)');
  pr_agrega('REC_MCHKFECHA', 'number(15,2)');
  pr_agrega('REC_MTRANSBANK', 'number(15,2)');
  pr_agrega('REC_MAEXPRESS', 'number(15,2)');
  pr_agrega('REC_MCMR', 'number(15,2)');
  pr_agrega('REC_MCHKFALA', 'number(15,2)');
  pr_agrega('REC_MTREGALO', 'number(15,2)');
  pr_agrega('REC_MDOTACIONES', 'number(15,2)');
  pr_agrega('REC_MRETIROS', 'number(15,2)');
  pr_agrega('REC_MABONOCMR', 'number(15,2)');
  pr_agrega('REC_MAVANCECMR', 'number(15,2)');
  pr_agrega('REC_MATRFEFEC', 'number(15,2)');
  pr_agrega('REC_MATRFCHK', 'number(15,2)');
  pr_agrega('REC_MATRFCMR', 'number(15,2)');
  pr_agrega('REC_MTOTATRF', 'number(15,2)');
  pr_agrega('REC_MRECAUDACION', 'number(15,2)');
  pr_agrega('REC_MSELLOSVRD', 'number(15,2)');
  pr_agrega('REC_MTRANSFERENCIA', 'number(15,2)');
  pr_agrega('REC_MREVERSATRANS', 'number(15,2)');
  pr_agrega('REC_MRETIROTRANS', 'number(15,2)');
  pr_agrega('REC_MTOTRECAUDA', 'number(15,2)');
  pr_agrega('REC_MTOTREVRECAUDA', 'number(15,2)');
  pr_agrega('REC_MRECAUDAEFEC', 'number(15,2)');
  pr_agrega('REC_MTOTCONVENIO', 'number(15,2)');
  pr_agrega('REC_MTOTFACXCOB', 'number(15,2)');
  pr_agrega('REC_FECHAPROCESO', 'date');
  pr_agrega('REC_MTOTSUPERAVANCE', 'number(15,2)');
  pr_agrega('REC_MTOTPAGOBANCO', 'number(15,2)');
  pr_agrega('REC_MTOTMISCELANEO', 'number(15,2)');
  pr_agrega('REC_MTOTSIF', 'number(15,2)');
  pr_agrega('REC_MTOTEMPRESA', 'number(15,2)');
  pr_agrega('REC_MCANJEPUNTOS', 'number(15,2)');
  pr_agrega('REC_MREVCANJEPUNTOS', 'number(15,2)');
  pr_agrega('REC_MTDE', 'number(15,2)');
  pr_agrega('REC_MABONOTDE', 'number(15,2)');
  pr_agrega('REC_MTRASPASOTDE', 'number(15,2)');
  pr_agrega('REC_MINTERESES', 'number(15,2)');
  pr_agrega('REC_MSODIMAC', 'number(15,2)');
  pr_agrega('REC_MTARJ', 'number(15,2)');
  pr_agrega('REC_MRETIROTRANSCMP', 'number(15,2) default 0 not null');
  pr_agrega('REC_MPRESTO', 'number(15,2) default 0');
  pr_agrega('REC_MTRASPASOTDECMP', 'number(15,2) default 0');
  pr_agrega('REC_MATESORAMIENTO', 'number(15,2) default 0 not null');
  pr_agrega('REC_MPREPMOVISTAR', 'number(15,2) default 0 not null');
  pr_agrega('REC_MATRFDEB', 'number(15,2) default 0 not null');
  pr_agrega('REC_MATRFCRE', 'number(15,2) default 0 not null');
  pr_agrega('REC_MREVABONOTDE', 'number(15,2) default 0 not null');
  pr_agrega('REC_MREVATRFEFEC', 'number(15,2) default 0 not null');
  pr_agrega('REC_MREVATRFCHK', 'number(15,2) default 0 not null');
  pr_agrega('REC_MREVATRFCMR', 'number(15,2) default 0 not null');
  pr_agrega('REC_MTRANSFERENCIAINT', 'number(15,2) default 0 not null');
  pr_agrega('REC_MREVERSATRANSINT', 'number(15,2) default 0 not null');
  pr_agrega('REC_MRETIROTRANSINT', 'number(15,2) default 0 not null');
  pr_agrega('REC_MCANJEPUNTOSPESOS', 'number(15,2) default 0');
  pr_agrega('REC_MREVCANJEPUNTOSPESOS', 'number(15,2) default 0');
  pr_agrega('REC_MPREPENTEL', 'number(15,2) default 0');
  pr_agrega('REC_MPREPCLARO', 'number(15,2) default 0');
  pr_agrega('REC_NVERSION', 'varchar2(25) default '' ''');
  pr_agrega('REC_MGIFTGEXT', 'number(15,2) default 0');
  pr_agrega('REC_MTOTALREVTRF', 'number(15,2) default 0');
  pr_agrega('REC_MEFECTIVOPOS', 'number(15,2)');
  pr_agrega('REC_MNDEBITO', 'number(15,2) default 0');
  pr_agrega('REC_MRECAUDACIONES', 'number(15,2) default 0');
  pr_agrega('REC_MEMPRELACION', 'number(15,2) default 0');
  pr_agrega('REC_MENTRADAS', 'number(15,2) default 0');
  pr_agrega('REC_MTELEFONIA', 'number(15,2) default 0');
  pr_agrega('REC_MMOVISTAR', 'number(15,2) default 0');
  pr_agrega('REC_MENTEL', 'number(15,2) default 0');
  pr_agrega('REC_MCLARO', 'number(15,2) default 0');
  pr_agrega('REC_MBLUETEL', 'number(15,2) default 0');
  pr_agrega('REC_MWPLANNER', 'number(15,2) default 0');
  pr_agrega('REC_MDEVTDENOVIOS', 'number(15,2) default 0');
  pr_agrega('REC_MELIMTDENOVIOS', 'number(15,2) default 0');
  pr_agrega('REC_MPATENTES', 'number(15,2) default 0');
  pr_agrega('REC_MSERVICIOS', 'number(15,2) default 0');
  pr_agrega('REC_MDONACIONESVUELTO', 'number(15,2) default 0');
  pr_agrega('REC_MREVRECAUDACION', 'number(15,2) default 0');
  pr_agrega('REC_MREVEMPRELACION', 'number(15,2) default 0');
  pr_agrega('REC_MREVENTRADAS', 'number(15,2) default 0');
  pr_agrega('REC_MREVWPLANNER', 'number(15,2) default 0');
  pr_agrega('REC_MREVDEVTDENOV', 'number(15,2) default 0');
  pr_agrega('REC_MREVELITDENOV', 'number(15,2) default 0');
  pr_agrega('REC_MREVPATENTES', 'number(15,2) default 0');
  pr_agrega('REC_MREVSERVICIOS', 'number(15,2) default 0');
  pr_agrega('REC_MREVDONACVUELTO', 'number(15,2) default 0');
  pr_agrega('REC_MDIFERENCIAZ', 'number(15,2) default 0');
  pr_agrega('REC_MGIFTPERCORP', 'number(15,2)');
  pr_agrega('REC_MTOTALGUIA', 'number(15,2)');
  pr_agrega('REC_MTICKETRESTAURANT', 'number(15,2) default 0');
  pr_agrega('REC_MTICKETEDENRED', 'number(15,2) default 0');
  pr_agrega('REC_MTICKETSODEXO', 'number(15,2) default 0');
  pr_agrega('REC_MGUIACANJEPUNTOS', 'number(15,2) default 0');
  pr_agrega('REC_MRECARGATEL', 'number(15,2)');
  pr_agrega('REC_MRECARGATV', 'number(15,2)');
  pr_agrega('REC_MRECTERCERO', 'number(15,2)');
  pr_agrega('REC_MQUICKPAYCMR', 'number(15,2)');
  pr_agrega('REC_MQUICKPAYBCO', 'number(15,2)');
  pr_agrega('REC_MREVTICKETREGNOV', 'number(15,2) default 0');
  pr_agrega('REC_MTICKETREGNOV', 'number(15,2) default 0');
  pr_agrega('REC_MTOTALPESO', 'number(15,2) default 0');
  pr_agrega('REC_RECTERCEROLINIO', 'number default 0');
  pr_agrega('REC_DEVRECTERCEROLINIO', 'number default 0');
  pr_agrega('REC_SUMRECTERCEROLINIO', 'number default 0');
  pr_agrega('REC_FPAY', 'number(15,2)');
  pr_agrega('REC_ECOM', 'number(15,2)');
  pr_agrega('REC_MRECTERCEROCONNECT', 'number(15,2)');
  pr_agrega('REC_PAGOKIOSCO', 'number(15,2) default 0');
  pr_agrega('REC_REVPAGOKIOSCO', 'number(15,2) default 0');
  dbms_output.put_line('Columnas de produccion agregadas a ' || v_tabla || ': ' || v_agrega);
end;
/

prompt === V1. Columnas de VTA_ZZZ de produccion que faltan aqui (esperado: 0 filas) ===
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
select p.columna
  from prod p
 where not exists (select 1 from user_tab_columns c
                    where c.table_name = 'VTA_ZZZ' and c.column_name = p.columna)
 order by p.columna;

prompt === V2. Columnas de VTA_ZZZ que no estan en produccion (informativo: se ignoran; en test 9) ===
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
select c.column_id, c.column_name, c.data_type
  from user_tab_columns c
 where c.table_name = 'VTA_ZZZ'
   and not exists (select 1 from prod p where p.columna = c.column_name)
 order by c.column_id;
