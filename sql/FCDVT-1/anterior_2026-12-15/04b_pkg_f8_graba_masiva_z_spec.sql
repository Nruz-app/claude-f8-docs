-- =====================================================================
-- FCDVT-1 - Paso 04b
-- Especificacion de PKG_F8_GRABA_MASIVA_Z   (Oracle 10.2)
-- Falabella Chile (Flg_Pais$ = "CHI"), SOLO cierres Z.
-- xintec-nruz 23-11-2026
--
-- Carga masiva de cierres Z, etapa 2 (boton Cargar de Form174).
-- Graba solo los grupos CARGADO de una carga y los deja en GRABADO.
-- INGRESAR reemplaza la Z del terminal-dia (borra tambien su ZZZ);
-- MODIFICAR actualiza solo los montos informados.
-- Usa PKG_F8_CARGA_MASIVA_Z.c_estado_ok, asi que va despues de 03/04.
-- =====================================================================

create or replace package PKG_F8_GRABA_MASIVA_Z as

  c_estado_grabado constant varchar2(20) := 'GRABADO';

  -- Graba los grupos CARGADO de la carga. commit por grupo.
  --   p_flg_pais : Flg_Pais$ (solo CHI; otro pais -> ORA-20001)
  --   p_carga    : numero de carga (de prc_inicia)
  --   p_usuario  : LOGINUSER (solo para el log; la marca es C_MASIVA)
  --   o_grupos_ok / o_grupos_error : contadores
  procedure prc_graba (p_flg_pais     in  varchar2,
                       p_carga        in  number,
                       p_usuario      in  varchar2,
                       o_grupos_ok    out number,
                       o_grupos_error out number);

end PKG_F8_GRABA_MASIVA_Z;
/
