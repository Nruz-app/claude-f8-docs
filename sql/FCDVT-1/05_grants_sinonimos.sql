-- =====================================================================
-- FCDVT-1 - Paso 05: grants y sinonimos (solo si el exe se conecta con
-- un usuario distinto del dueno de las tablas VTA_*).
-- Chile: tablas SIN prefijo (VTA_CARGA_Z_*, VTA_LIBVTA, VTA_ZZZ, ...).
-- xintec-nruz 23-11-2026
-- =====================================================================

-- EDITAR: usuario del exe y dueno de las tablas
--   v_usuario_app := 'UINTRANETTS';   -- usuario con que se conecta el exe (si es distinto del dueno)
--   v_dueno       := 'INTRANETTS';    -- dueno de las tablas VTA_*

-- Si el exe se conecta como el mismo dueno, este script NO se necesita.

-- Grants de ejecucion de los packages
-- grant execute on PKG_F8_CARGA_MASIVA_Z to <usuario_app>;
-- grant execute on PKG_F8_GRABA_MASIVA_Z to <usuario_app>;

-- Grants de lectura/escritura sobre las tablas de la carga (el package es
-- del dueno y usa las tablas del dueno; solo falta si el dueno difiere)
-- grant select, insert, update, delete on VTA_CARGA_Z_DET to <usuario_app>;
-- grant select, insert, update, delete on VTA_CARGA_Z_RES to <usuario_app>;
-- grant select, insert, update, delete on VTA_CARGA_Z_LOG to <usuario_app>;
-- grant select on SEQ_VTA_CARGA_Z     to <usuario_app>;
-- grant select on SEQ_VTA_CARGA_Z_LOG to <usuario_app>;

-- Sinonimos (si el exe llama a los packages sin prefijo de esquema)
-- create or replace synonym <usuario_app>.PKG_F8_CARGA_MASIVA_Z for <dueno>.PKG_F8_CARGA_MASIVA_Z;
-- create or replace synonym <usuario_app>.PKG_F8_GRABA_MASIVA_Z for <dueno>.PKG_F8_GRABA_MASIVA_Z;

-- En el modelo actual (FCDVT-14/FCDVT-10) el exe y los packages usan el mismo
-- dueno, asi que este script queda como referencia y normalmente no se ejecuta.
