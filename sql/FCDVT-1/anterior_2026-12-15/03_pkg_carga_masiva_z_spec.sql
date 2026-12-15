-- =====================================================================
-- FCDVT-1 - Paso 03
-- Especificacion de PKG_F8_CARGA_MASIVA_Z   (Oracle 10.2)
-- Falabella Chile (Flg_Pais$ = "CHI"), SOLO cierres Z.
-- xintec-nruz 23-11-2026
--
-- Carga masiva de cierres Z, etapa 1 (boton Buscar de Form174):
-- recibe el CSV linea a linea, lo separa y valida, y arma el resumen por
-- fecha / local / terminal que muestra la grilla. NO graba libvta, zzz ni
-- termstat: eso lo hace el boton Cargar con PKG_F8_GRABA_MASIVA_Z (04b/04c).
--
-- Uso desde Form174 (ADODB.Command, autocommit), con p_flg_pais = Flg_Pais$:
--   0) select PKG_F8_CARGA_MASIVA_Z.fn_encabezado('CHI') from dual  (Exportar Excel)
--   1) prc_inicia          -> numero de carga
--   2) prc_inserta_linea   -> una llamada por linea del archivo (incluida la 1)
--   3) prc_procesa         -> validaciones contra la base + resumen
--   4) select ... from VTA_CARGA_Z_RES where res_carga = :carga
--
-- Estados del resumen: PENDIENTE, ERROR y CARGADO.
-- Formato del CSV: FORMATO_CARGA_Z_CHI.md.
-- =====================================================================

create or replace package PKG_F8_CARGA_MASIVA_Z as

  c_pais constant varchar2(10) := 'CHI';

  -- Encabezado obligatorio del CSV de Falabella Chile (101 columnas, separador ;):
  -- 9 de identificacion + 92 conceptos (vta_cmp_asoc con pop_up = 0, orden vta_order_z).
  -- varchar2(4000): el literal es largo (leccion ORA-06502 de FCDVT-10).
  c_encabezado constant varchar2(4000) := 'FECHA;LOCAL;TERMINAL;HORA;SECUENCIA;NUM_BOLETA;VENDEDOR;CONT_REPOSICION;TIPO_CARGA;VTA_MONTOBOL;VTA_MONTONCR;VTA_MONTOFAC;VTA_MONTONDB;REC_MTOTALGUIA;REC_MEFECTIVOPOS;REC_MCHKDIA;REC_MCHKFECHA;REC_MTRANSBANK;REC_MAEXPRESS;REC_MSODIMAC;REC_MCMR;REC_MCHKFALA;REC_MTREGALO;REC_MTOTCONVENIO;REC_MGIFTGEXT;REC_MTOTFACXCOB;REC_MTDE;REC_MTICKETRESTAURANT;REC_MTICKETEDENRED;REC_MTICKETSODEXO;REC_MGUIACANJEPUNTOS;REC_MDOTACIONES;REC_MRETIROS;REC_MATESORAMIENTO;REC_MABONOCMR;REC_MTOTSIF;REC_MPAGOGIFTCORP;REC_MTOTPAGOBANCO;REC_MRECAUDACION;REC_MAVANCECMR;REC_MTRANSFERENCIA;REC_MREVERSATRANS;REC_MRETIROTRANS;REC_MTRANSFERENCIAINT;REC_MREVERSATRANSINT;REC_MRETIROTRANSINT;REC_MATRFEFEC;REC_MATRFCHK;REC_MATRFCMR;REC_MATRFCRE;REC_MATRFDEB;REC_MTOTALREVTRF;REC_MREVATRFEFEC;REC_MREVATRFCMR;REC_MREVATRFCHK;REC_MREVABONOTDE;REC_MABONOTDE;REC_MTRASPASOTDE;REC_MSELLOSVRD;REC_MEMPRELACION;REC_MENTRADAS;REC_MMOVISTAR;REC_MENTEL;REC_MCLARO;REC_MBLUETEL;REC_MWPLANNER;REC_MDEVTDENOVIOS;REC_MPATENTES;REC_MSERVICIOS;REC_MDONACIONESVUELTO;REC_MREVEMPRELACION;REC_MREVENTRADAS;REC_MREVWPLANNER;REC_MREVDEVTDENOV;REC_MREVELITDENOV;REC_MREVPATENTES;REC_MREVSERVICIOS;REC_MREVDONACVUELTO;REC_MCANJEPUNTOS;REC_MREVCANJEPUNTOS;REC_MCANJEPUNTOSPESOS;REC_MREVCANJEPUNTOSPESOS;REC_MRECTERCERO;REC_RECTERCEROLINIO;REC_ECOM;REC_DEVRECTERCEROLINIO;REC_MRECTERCEROCONNECT;REC_MTICKETREGNOV;REC_MREVTICKETREGNOV;REC_MQUICKPAYCMR;REC_MQUICKPAYBCO;REC_MTOTALPESO;REC_FPAY;REC_APP;REC_JVALDEZ;REC_FAZZIL;REC_RAPPI;REC_PEDIDOSYA;REC_SODEXO;REC_UBEREATS;REC_CORNERSHOP';

  c_campos constant pls_integer := 101;

  -- Estado final de un grupo correcto
  c_estado_ok constant varchar2(20) := 'CARGADO';

  -- Encabezado del CSV (c_encabezado). Lo usa Exportar Excel de Form174.
  function fn_encabezado (p_flg_pais in varchar2) return varchar2;

  -- Abre una carga y graba el log INICIO.
  --   p_flg_pais : Flg_Pais$ (solo CHI; otro pais -> ORA-20001)
  --   p_archivo  : ruta del CSV (solo para el log)
  --   p_usuario  : LOGINUSER (log y resumen)
  --   o_carga    : numero de carga (SEQ_VTA_CARGA_Z)
  procedure prc_inicia (p_flg_pais in  varchar2,
                        p_archivo  in  varchar2,
                        p_usuario  in  varchar2,
                        o_carga    out number);

  -- Recibe una linea del archivo. La linea 1 debe ser c_encabezado (sin
  -- distinguir mayusculas; se tolera un ; final). Las lineas vacias se
  -- ignoran. Cada error de formato queda en el log (linea, campo, valor y
  -- motivo) y la fila se guarda en DET con det_estado = 'ERROR'.
  procedure prc_inserta_linea (p_flg_pais in varchar2,
                               p_carga    in number,
                               p_linea    in number,
                               p_texto    in varchar2);

  -- Valida contra la base (terminal vigente, Z duplicada en el archivo),
  -- calcula la cuadratura (7 formulas vta_validadorzzz), arma el resumen y
  -- lo cierra en CARGADO o ERROR.
  --   o_grupos_ok    : grupos CARGADO
  --   o_grupos_error : grupos ERROR
  --   o_lin_error    : lineas con error (con o sin grupo)
  procedure prc_procesa (p_flg_pais     in  varchar2,
                         p_carga        in  number,
                         o_grupos_ok    out number,
                         o_grupos_error out number,
                         o_lin_error    out number);

end PKG_F8_CARGA_MASIVA_Z;
/
