-- ============================================================================
-- FCDVT-45 - prueba_s1, paso 9: borra los datos ficticios. SOLO desa/test.
-- Borra unicamente lo cargado por ps1_carga.sql (marca FCDVT45 y enero de 2001).
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

whenever sqlerror exit failure rollback

delete from vta_sfclrecuentotesor r
 where r.vta_xusuario = 'FCDVT45'
   and r.vta_xdescripcion like 'PRUEBA FCDVT-45 %'
   and r.vta_dfechaventa = date '2001-01-05';

delete from vta_sfcldepbanco b
 where b.dep_crutcliente = 'FCDVT45'
   and b.dep_cnombredeudor like 'PRUEBA FCDVT-45 %'
   and b.dep_dfechapago between date '2001-01-01' and date '2001-01-31';

commit;

-- Esperado: 0 y 0.
select (select count(*) from vta_sfcldepbanco b where b.dep_crutcliente = 'FCDVT45') as depositos,
       (select count(*) from vta_sfclrecuentotesor r where r.vta_xusuario = 'FCDVT45') as recuentos
  from dual;
