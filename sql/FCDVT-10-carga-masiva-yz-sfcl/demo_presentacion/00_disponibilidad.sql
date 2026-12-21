-- =====================================================================
-- FCDVT-10 (HU-03) - Paso 00: disponibilidad de terminal-dias (SOLO LECTURA)
-- Antes de una carga masiva de Tottus Chile (SFCL) confirma que la fecha y
-- el local esten libres: local vigente, terminales vigentes a la fecha y
-- cero filas en VTA_SFCLLIBVTA / VTA_SFCLTERMSTAT / VTA_SFCLTERMSTATY.
-- No escribe nada. Reemplazar FECHA y LOCAL en cada consulta (-- EDITAR).
-- Recuerde: la FECHA de la carga debe ser anterior a hoy.
-- xintec-nruz 01-12-2026 / 17-12-2026 (fecha 16-12-2026, sesion prueba_2026_12_17)
-- =====================================================================
set pagesize 200 linesize 200 feedback off verify off
column alias format a30
column nombre format a30

prompt ===== 1) Local (vigente si VTA_ESTADO_LOCAL = 'V' y sin baja) =====
select vta_cod_local, vta_alias, vta_estado_local,
       to_char(vta_fechaalta, 'dd-mm-yyyy') alta,
       to_char(vta_fechabaja, 'dd-mm-yyyy') baja
  from VTA_SFCLLOCALES
 where vta_cod_local = 116                                  -- EDITAR: local
;

prompt ===== 2) Terminales vigentes a la fecha =====
select ter_terminal, ter_estado, ter_nombre,
       to_char(ter_fechabaja, 'dd-mm-yyyy') baja
  from VTA_SFCLTERMINALES
 where ter_local = 116                                      -- EDITAR: local
   and (ter_fechabaja is null
        or ter_fechabaja >= to_date('16-12-2026', 'dd-mm-yyyy'))  -- EDITAR: fecha
 order by ter_terminal
;

prompt ===== 3) Ocupacion de la fecha (ESPERADO: 0 en las tres tablas) =====
select 'LIBVTA' tabla, count(*) filas
  from VTA_SFCLLIBVTA
 where vta_local = 116 and vta_fecha_venta = to_date('16-12-2026', 'dd-mm-yyyy')  -- EDITAR
union all
select 'TERMSTAT', count(*)
  from VTA_SFCLTERMSTAT
 where ter_local = 116 and ter_fecha = to_date('16-12-2026', 'dd-mm-yyyy')        -- EDITAR
union all
select 'TERMSTATY', count(*)
  from VTA_SFCLTERMSTATY
 where ter_local = 116 and ter_fecha = to_date('16-12-2026', 'dd-mm-yyyy')        -- EDITAR
;

prompt ===== 4) Detalle de lo que ocupe la fecha (si algo aparece en el paso 3) =====
select 'LIBVTA' origen, to_char(vta_fecha_venta, 'dd-mm-yyyy') fecha,
       vta_terminal terminal, vta_tiporeg tipo,
       'secuencia ' || vta_secuencia detalle
  from VTA_SFCLLIBVTA
 where vta_local = 116 and vta_fecha_venta = to_date('16-12-2026', 'dd-mm-yyyy')  -- EDITAR
union all
select 'TERMSTAT', to_char(ter_fecha, 'dd-mm-yyyy'),
       ter_terminal, 'Z', 'estado ' || ter_estado
  from VTA_SFCLTERMSTAT
 where ter_local = 116 and ter_fecha = to_date('16-12-2026', 'dd-mm-yyyy')        -- EDITAR
union all
select 'TERMSTATY', to_char(ter_fecha, 'dd-mm-yyyy'),
       ter_terminal, 'Y', 'cierrey ' || ter_cierrey || ' estado ' || ter_estado
  from VTA_SFCLTERMSTATY
 where ter_local = 116 and ter_fecha = to_date('16-12-2026', 'dd-mm-yyyy')        -- EDITAR
 order by 1, 3, 4
;
