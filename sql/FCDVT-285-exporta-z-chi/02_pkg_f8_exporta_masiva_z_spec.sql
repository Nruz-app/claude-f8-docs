-- =====================================================================
-- FCDVT-285 - Paso 02
-- Especificacion de PKG_F8_EXPORTA_MASIVA_Z   (Oracle 10.2)
-- FALABELLA CHILE (CHI): tablas sin prefijo (VTA_LIBVTA, VTA_ZZZ, ...).
-- xintec-nruz 30-11-2026
--
-- Boton "Exportar" de Form176 (Exportar Cierres Z, plantilla de carga):
-- devuelve las Z grabadas (VTA_LIBVTA 'F8' + VTA_ZZZ) de un rango de
-- fechas, un local (0 = todos) y un terminal (0 = todos), vengan de la
-- carga masiva (PKG_F8_GRABA_MASIVA_Z) o de Form19.
--
-- Cada linea sale con el MISMO formato del CSV de carga de Form174 para
-- Chile (separador ;, columnas de PKG_F8_CARGA_MASIVA_Z.c_encabezado,
-- 93 columnas = 9 de identificacion + 84 conceptos): el CSV exportado se
-- vuelve a cargar con Buscar de Form174 sin cambios
-- (TIPO_CARGA = INGRESAR, que reemplaza la Z del terminal-dia).
--
-- Copia de PKG_F8_EXPORTA_MASIVA_YZ_SFCL (docs/sql/FCDVT-287-exporta-yz-sfcl/02, Tottus
-- Chile). Diferencias:
--   - tablas VTA_LIBVTA / VTA_ZZZ / VTA_LOCALES (sin prefijo);
--   - encabezado de Chile (PKG_F8_CARGA_MASIVA_Z.c_encabezado, 93
--     columnas: 9 de identificacion + 84 conceptos);
--   - SOLO Z: no hay NRO_Y ni TIPO, y no se devuelve ninguna Y ni Z armada;
--   - montos truncados a entero, sin separador de miles (la plantilla de
--     Chile solo acepta ^-?[0-9]{1,15}$; las columnas son NUMBER(15,2)).
--
-- Solo lectura: no graba nada. No usa las tablas VTA_CARGA_Z_*.
--
-- Uso desde Form176 (Recordset de solo lectura):
--   select PKG_F8_EXPORTA_MASIVA_Z.fn_encabezado encab from dual
--   select column_value linea
--     from table(PKG_F8_EXPORTA_MASIVA_Z.fn_lineas(9001, 0,
--                  to_date('20261112', 'yyyymmdd'),
--                  to_date('20261112', 'yyyymmdd'), null))
-- Detalle: 00_LEEME.md y docs/README_FCDVT-285.md.
-- =====================================================================

create or replace package PKG_F8_EXPORTA_MASIVA_Z as

  -- Coleccion de lineas de texto (tipo de package; valido en table() para
  -- funciones pipelined desde Oracle 9i)
  type t_lineas is table of varchar2(4000);

  -- Encabezado del CSV de carga de Chile
  -- (PKG_F8_CARGA_MASIVA_Z.c_encabezado, 93 columnas separadas por ;)
  function fn_encabezado return varchar2;

  -- Una linea por cierre Z, con las columnas de fn_encabezado en el mismo
  -- orden. Filtros:
  --   p_fecha_ini .. p_fecha_fin : vta_fecha_venta (se truncan; fin >= ini,
  --                                si no ORA-20004; sin fecha -> ORA-20005);
  --   p_local    : 0 = todos los locales;
  --   p_terminal : 0 = todos los terminales;
  --   p_grupo    : null = sin filtro; si viene, solo los locales de
  --                VTA_LOCALES con vta_grupo = p_grupo (usuarios de grupo
  --                que eligen "TODOS LOS LOCALES" en Form176).
  -- Orden: fecha, local, terminal (solo hay una Z por terminal-dia).
  -- Identificacion (inverso de PKG_F8_GRABA_MASIVA_Z.pr_ins_libvta):
  --   FECHA = vta_fecha_venta (dd-mm-yyyy), LOCAL = vta_local,
  --   TERMINAL = vta_terminal, HORA = vta_hora (HH:MM),
  --   SECUENCIA = vta_secuencia_srx, NUM_BOLETA = vta_bolfinal,
  --   VENDEDOR = vta_vendedor, CONT_REPOSICION = vta_crepo_final,
  --   TIPO_CARGA = INGRESAR.
  -- Montos: cada columna del encabezado se toma de VTA_LIBVTA (si empieza
  -- con VTA_) o de VTA_ZZZ (el resto) y sale truncada a entero, sin
  -- separador de miles. Si una columna del encabezado no existe en ninguna
  -- de las dos tablas -> ORA-20006 con el nombre (no se graba en 0 en
  -- silencio).
  -- Solo filas vigentes (vta_estado = 'A') y tiporeg = 'F8' (Z).
  -- Sin cierres: no devuelve filas.
  function fn_lineas (p_local     in number,
                      p_terminal  in number,
                      p_fecha_ini in date,
                      p_fecha_fin in date,
                      p_grupo     in number default null) return t_lineas pipelined;

end PKG_F8_EXPORTA_MASIVA_Z;
/
