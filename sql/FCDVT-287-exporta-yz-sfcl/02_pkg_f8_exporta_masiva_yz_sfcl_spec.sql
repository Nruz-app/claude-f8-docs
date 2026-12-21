-- =====================================================================
-- FCDVT-287 - Paso 02
-- Especificacion de PKG_F8_EXPORTA_MASIVA_YZ_SFCL   (Oracle 10.2)
-- TOTTUS CHILE (SFCL): tablas VTA_SFCL* fijas, sin prefijo.
-- xintec-nruz 30-11-2026
--
-- Boton "Exportar" de Form176 (Exportar Cierres Y y Z, plantilla de
-- carga): devuelve las Z y las Y grabadas (VTA_SFCLLIBVTA 'F8' / 'Y' +
-- VTA_SFCLZZZ) de un rango de fechas, un local (0 = todos) y un terminal
-- (0 = todos), vengan de la carga masiva
-- (PKG_F8_GRABA_MASIVA_YZ_SFCL) o de Form19 / Form19Y.
--
-- Cada linea sale con el MISMO formato del CSV de carga de Form174 para
-- Tottus (separador ;, columnas de
-- PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado, 74 columnas = 11 de
-- identificacion + 63 conceptos): el CSV exportado se vuelve a cargar con
-- Buscar de Form174 sin cambios (TIPO_CARGA = INGRESAR, que reemplaza la
-- Z y las Y del terminal-dia).
--
-- Copia de PKG_F8_EXPORTA_MASIVA_YZ (docs/sql/FCDVT-259-exporta-yz-faco/02, solo FACO).
-- Diferencias: tablas VTA_SFCL*, encabezado de Tottus y montos truncados
-- a entero (la plantilla de Tottus solo acepta enteros, sin decimales).
--
-- Solo lectura: no graba nada. No usa las tablas VTA_SFCLCARGA_YZ_*.
--
-- Uso desde Form176 (Recordset de solo lectura):
--   select PKG_F8_EXPORTA_MASIVA_YZ_SFCL.fn_encabezado encab from dual
--   select column_value linea
--     from table(PKG_F8_EXPORTA_MASIVA_YZ_SFCL.fn_lineas(116, 0,
--                  to_date('20261124', 'yyyymmdd'),
--                  to_date('20261124', 'yyyymmdd'), null))
-- Detalle: 00_LEEME.md y docs/README_FCDVT-287.md.
-- =====================================================================

create or replace package PKG_F8_EXPORTA_MASIVA_YZ_SFCL as

  -- Coleccion de lineas de texto (tipo de package; valido en table() para
  -- funciones pipelined desde Oracle 9i)
  type t_lineas is table of varchar2(4000);

  -- Encabezado del CSV de carga de Tottus
  -- (PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado, 74 columnas separadas por ;)
  function fn_encabezado return varchar2;

  -- Una linea por cierre (Z y cada Y), con las columnas de fn_encabezado en
  -- el mismo orden. Filtros:
  --   p_fecha_ini .. p_fecha_fin : vta_fecha_venta (se truncan; fin >= ini,
  --                                si no ORA-20004);
  --   p_local    : 0 = todos los locales;
  --   p_terminal : 0 = todos los terminales;
  --   p_grupo    : null = sin filtro; si viene, solo los locales de
  --                VTA_SFCLLOCALES con vta_grupo = p_grupo (usuarios de
  --                grupo que eligen "TODOS LOS LOCALES" en Form176).
  -- Orden: fecha, local, terminal, la Z y despues las Y por numero, igual
  -- que FCDVT-259. El criterio de aceptacion de FCDVT-287 pide las Y
  -- primero (por hora); el 30-11-2026 se decidio mantener el orden de FACO
  -- (ver README_FCDVT-287).
  -- Identificacion (inverso de PKG_F8_GRABA_MASIVA_YZ_SFCL.pr_ins_libvta):
  --   FECHA = vta_fecha_venta (dd-mm-yyyy), NRO_Y = vta_secuencia (vacio
  --   en la Z), HORA = vta_hora (HH:MM), SECUENCIA = vta_secuencia_srx,
  --   NUM_BOLETA = vta_bolfinal, VENDEDOR = vta_vendedor,
  --   CONT_REPOSICION = vta_crepo_final, TIPO = Z / Y, TIPO_CARGA = INGRESAR.
  -- Montos: cada columna del encabezado se toma de VTA_SFCLLIBVTA o de
  -- VTA_SFCLZZZ (la que la tenga) y sale truncada a entero, sin separador
  -- de miles. Si una columna del encabezado no existe en ninguna de las dos
  -- tablas -> ORA-20006 con la lista (no se graba en 0 en silencio).
  -- Solo filas vigentes (vta_estado = 'A'). Sin cierres: no devuelve filas.
  -- Terminal-dia con Y y sin Z vigente: se agrega una Z ARMADA con la suma
  -- de sus Y columna a columna e identificacion de la ultima Y (asi Buscar
  -- de Form174 la acepta: exige una Z y al menos una Y que cuadre).
  function fn_lineas (p_local     in number,
                      p_terminal  in number,
                      p_fecha_ini in date,
                      p_fecha_fin in date,
                      p_grupo     in number default null) return t_lineas pipelined;

end PKG_F8_EXPORTA_MASIVA_YZ_SFCL;
/
