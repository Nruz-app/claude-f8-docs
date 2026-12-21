-- =====================================================================
-- FCDVT-14 / FCDVT-259 - Migracion 30-11-2026: renombrar paquetes FACO
--   PKG_F8_CARGA_MASIVA_YZ   -> PKG_F8_CARGA_MASIVA_YZ_FACO
--   PKG_F8_GRABA_MASIVA_YZ   -> PKG_F8_GRABA_MASIVA_YZ_FACO
--   PKG_F8_EXPORTA_MASIVA_YZ -> PKG_F8_EXPORTA_MASIVA_YZ_FACO
--
-- Los paquetes viejos (multipais, solo FACO habilitado) estan instalados
-- en test. Este script los quita. Despues se instalan los nuevos (_FACO)
-- con INSTALAR.sql de cada carpeta y se recompila el exe (Form174/Form176
-- que ya llaman a los _FACO). TODO JUNTO (base + exe): un exe anterior no
-- encuentra los _FACO y un exe nuevo no encuentra los viejos.
--
-- Ejecutar conectado como el duenio de las tablas VTA_* (test: INTRANETTS):
--   sqlplus <usuario>@<base> @00_renombra_faco.sql
-- No es idempotente en el drop (ORA-04043 si ya no existe): se usa
-- whenever sqlerror continue para no cortar.
-- =====================================================================
set echo on feedback on serveroutput on
whenever sqlerror continue

-- Orden: primero el que depende de los demas (EXPORTA usa CARGA.c_encabezado)
drop package PKG_F8_EXPORTA_MASIVA_YZ;   -- FCDVT-259
drop package PKG_F8_GRABA_MASIVA_YZ;     -- FCDVT-14 (usa CARGA.c_estado_ok)
drop package PKG_F8_CARGA_MASIVA_YZ;     -- FCDVT-14
-- Basura del renombrado del 30-11: se instalo por error un body con el
-- nombre corrompido (las 'A' reemplazadas por 'n'). Se borra aca.
drop package PKG_F8_EXPORTN_MNSIVN_YZ_FNCO;

-- Si se ejecuto 05 (FCDVT-14) o 04 (FCDVT-259) como DBA, borrar los
-- sinonimos viejos del usuario del exe:
--   drop synonym UINTRANETTS.PKG_F8_CARGA_MASIVA_YZ;    -- EDITAR
--   drop synonym UINTRANETTS.PKG_F8_GRABA_MASIVA_YZ;    -- EDITAR
--   drop synonym UINTRANETTS.PKG_F8_EXPORTA_MASIVA_YZ;  -- EDITAR

-- Verificacion (ESPERADO: ninguna fila)
select object_name, object_type, status from user_objects
 where object_name in ('PKG_F8_CARGA_MASIVA_YZ', 'PKG_F8_GRABA_MASIVA_YZ',
                       'PKG_F8_EXPORTA_MASIVA_YZ', 'PKG_F8_EXPORTN_MNSIVN_YZ_FNCO');
