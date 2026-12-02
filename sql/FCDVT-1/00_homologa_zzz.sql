-- =====================================================================
-- FCDVT-1 - Paso 00 (homologacion de VTA_ZZZ, previo a INSTALAR.sql)
-- Homologa VTA_ZZZ de CHI (desarrollo/test) con PRODUCCION: agrega la
-- columna REC_APP, que existe en produccion pero falta en el clon de
-- desarrollo. Sin ella, PKG_F8_GRABA_MASIVA_Z no compila:
--   ORA-00904: "REC_APP": invalid identifier
--   (en fn_diferencia_z y en el MERGE de pr_upd_modificar; el INSERT
--    dinamico de pr_ins_zzz tambien la usa y fallaria en runtime).
--
-- Fuente de verdad: PRODUCCION/TEST (INTRANETTS.VTA_ZZZ), columna
-- REC_APP NUMBER(15,2), nullable (column_id 117). PRODUCCION NO SE TOCA.
--
-- Ejecutar en DESARROLLO (INTRANETDE) y, si faltara, en TEST, como
-- dueno de VTA_*, ANTES de recompilar 04c (PKG_F8_GRABA_MASIVA_Z).
-- NO ejecutar en produccion (ya tiene la columna; el bloque es no-op).
-- xintec-nruz 23-11-2026 FCDVT-1
-- =====================================================================

declare
  v_n number;
begin
  select count(*) into v_n
    from user_tab_columns
   where table_name = 'VTA_ZZZ'
     and column_name = 'REC_APP';

  if v_n = 0 then
    execute immediate 'alter table VTA_ZZZ add (REC_APP number(15,2))';
  end if;
end;
/

-- Verificacion: la columna existe (esperado: 1 fila)
select column_name, data_type, data_precision, data_scale
  from user_tab_columns
 where table_name = 'VTA_ZZZ'
   and column_name = 'REC_APP';
