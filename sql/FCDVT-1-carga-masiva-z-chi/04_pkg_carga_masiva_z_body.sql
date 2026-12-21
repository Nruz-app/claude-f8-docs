-- =====================================================================
-- FCDVT-1 - Paso 04
-- Cuerpo de PKG_F8_CARGA_MASIVA_Z   (Oracle 10.2)
-- Falabella Chile (Flg_Pais$ = "CHI"), SOLO cierres Z.
-- xintec-nruz 23-11-2026
-- v2 xintec-nruz 15-12-2026 (VTA_PAINT_Z CHI de PRODUCCION):
--   - 93 campos = 9 de identificacion + 84 conceptos (antes 101 = 9 + 92 de test);
--   - cuadratura con los 7 grupos vta_validadorzzz de produccion;
--   - total de venta = BOLETAS + N.CREDITO + FACTURA + N.DEBITO + GUIAS
--     (fila 7 de Form19; antes solo las 3 primeras);
--   - MODIFICAR: la identificacion (columnas 4 a 8) se ignora, un monto vacio
--     queda null (no cambia) y la cuadratura la valida Cargar sobre la Z
--     ya modificada (antes se exigia la identificacion y vacio = 0).
-- Patron tomado de PKG_F8_CARGA_MASIVA_YZ (FCDVT-14) y _SFCL (FCDVT-10):
-- lista blanca en pr_config + marca {P} + binds con EXECUTE IMMEDIATE.
--
-- Validaciones por linea (prc_inserta_linea, etapa LECTURA):
--   - 93 campos (se tolera un ; final);
--   - FECHA dd-mm-yyyy valida y anterior a hoy;
--   - LOCAL y TERMINAL obligatorios y enteros;
--   - INGRESAR: HORA HH:MM (24 h) y SECUENCIA, NUM_BOLETA, VENDEDOR,
--     CONT_REPOSICION obligatorios y enteros (MODIFICAR: se ignoran);
--   - TIPO_CARGA = INGRESAR o MODIFICAR;
--   - montos enteros (vacio = 0 en INGRESAR, null en MODIFICAR).
-- Validaciones contra la base (prc_procesa, etapa VALIDACION):
--   - local y terminal vigentes a la FECHA de la fila (Form19.Oklt);
--   - Z duplicada en el archivo (mismo terminal-dia).
-- Cuadratura (prc_procesa): diferencia = x7 - x6 - x5 - x4 - x3 - x2 - x1
--   (las 7 formulas de vta_validadorzzz, como FuncMontoValidaZZZ de Modulo1;
--   sin REC_MDIFERENCIAZ, que es el resultado y vale 0 en una Z nueva).
--   Un grupo descuadrado queda ERROR (rechazo por descuadre, DEC-023).
--   MODIFICAR no se cuadra aqui: lo hace Cargar (ORA-20013).
-- =====================================================================

create or replace package body PKG_F8_CARGA_MASIVA_Z as

  type t_montos is table of number index by pls_integer;
  type t_cur    is ref cursor;

  -- ------------------------------------------------------------------
  -- Configuracion del pais (lista blanca: solo CHI)
  -- ------------------------------------------------------------------
  type t_cfg is record (
    pais        varchar2(10),
    prefijo     varchar2(10),
    encabezado  varchar2(4000),
    campos      pls_integer
  );
  g_cfg t_cfg;

  procedure pr_config (p_flg_pais in varchar2) is
    v_pais varchar2(10) := upper(trim(p_flg_pais));
    v_cfg  t_cfg;
  begin
    if g_cfg.pais is not null and g_cfg.pais = v_pais then
      return;
    end if;
    if v_pais = 'CHI' or v_pais is null then
      v_cfg.pais       := 'CHI';
      v_cfg.prefijo    := '';
      v_cfg.encabezado := c_encabezado;
      v_cfg.campos     := c_campos;
    else
      raise_application_error(-20001,
        'PKG_F8_CARGA_MASIVA_Z: pais no habilitado (' || nvl(p_flg_pais, '(nulo)') || ')');
    end if;
    g_cfg := v_cfg;
  end pr_config;

  function fn_r (p_sql in varchar2) return varchar2 is
  begin
    return replace(p_sql, '{P}', g_cfg.prefijo);
  end fn_r;

  -- ------------------------------------------------------------------
  -- Log (transaccion autonoma)
  -- ------------------------------------------------------------------
  procedure prc_log (p_carga  in number, p_linea in number, p_etapa in varchar2,
                     p_campo  in varchar2, p_valor in varchar2, p_motivo in varchar2,
                     p_usuario in varchar2 default null) is
    pragma autonomous_transaction;
    v_usuario varchar2(50) := p_usuario;
  begin
    if v_usuario is null then
      execute immediate fn_r(
        q'[select max(log_usuario) from VTA_{P}CARGA_Z_LOG
            where log_carga = :1 and log_etapa = 'INICIO']')
        into v_usuario using p_carga;
    end if;
    execute immediate fn_r(
      q'[insert into VTA_{P}CARGA_Z_LOG
           (log_id, log_carga, log_linea, log_etapa, log_campo, log_valor,
            log_motivo, log_usuario, log_fechahora)
         values
           (SEQ_VTA_{P}CARGA_Z_LOG.nextval, :1, :2, :3, :4, :5, :6, :7, sysdate)]')
      using p_carga, p_linea, p_etapa,
            substr(p_campo, 1, 30), substr(p_valor, 1, 200),
            substr(p_motivo, 1, 1000), v_usuario;
    commit;
  end prc_log;

  function fn_usuario (p_carga in number) return varchar2 is
    v_usuario varchar2(50);
  begin
    execute immediate fn_r(
      q'[select max(log_usuario) from VTA_{P}CARGA_Z_LOG
          where log_carga = :1 and log_etapa = 'INICIO']')
      into v_usuario using p_carga;
    return v_usuario;
  end fn_usuario;

  -- ------------------------------------------------------------------
  -- Separacion de la linea
  -- ------------------------------------------------------------------
  function fn_ncampos (p_txt in varchar2) return pls_integer is
  begin
    return nvl(length(p_txt), 0) - nvl(length(replace(p_txt, ';')), 0) + 1;
  end fn_ncampos;

  function fn_campo (p_txt in varchar2, p_n in pls_integer) return varchar2 is
    v_ini pls_integer;
    v_fin pls_integer;
  begin
    if p_n = 1 then
      v_ini := 1;
    else
      v_ini := instr(p_txt, ';', 1, p_n - 1);
      if v_ini = 0 then return null; end if;
      v_ini := v_ini + 1;
    end if;
    v_fin := instr(p_txt, ';', 1, p_n);
    if v_fin = 0 then v_fin := nvl(length(p_txt), 0) + 1; end if;
    return trim(substr(p_txt, v_ini, v_fin - v_ini));
  end fn_campo;

  function fn_nombre (p_n in pls_integer) return varchar2 is
  begin
    return fn_campo(g_cfg.encabezado, p_n);
  end fn_nombre;

  -- ------------------------------------------------------------------
  -- Conversion con registro del error
  -- ------------------------------------------------------------------
  function fn_entero (p_carga in number, p_linea in number, p_n in pls_integer,
                      p_valor in varchar2, p_oblig in boolean, p_vacio in number,
                      io_err in out boolean) return number is
  begin
    if p_valor is null then
      if p_oblig then
        prc_log(p_carga, p_linea, 'LECTURA', fn_nombre(p_n), null, 'Campo obligatorio vacio');
        io_err := true;
      end if;
      return p_vacio;
    end if;
    if not regexp_like(p_valor, '^-?[0-9]{1,15}$') then
      prc_log(p_carga, p_linea, 'LECTURA', fn_nombre(p_n), p_valor,
              'No es un numero entero (sin separador de miles ni decimales)');
      io_err := true;
      return null;
    end if;
    return to_number(p_valor);
  end fn_entero;

  function fn_fecha (p_carga in number, p_linea in number, p_valor in varchar2,
                     io_err in out boolean) return date is
    v_fecha date;
  begin
    if p_valor is null then
      prc_log(p_carga, p_linea, 'LECTURA', 'FECHA', null, 'Campo obligatorio vacio');
      io_err := true; return null;
    end if;
    if not regexp_like(p_valor, '^[0-9]{2}-[0-9]{2}-[0-9]{4}$') then
      prc_log(p_carga, p_linea, 'LECTURA', 'FECHA', p_valor, 'Formato distinto de dd-mm-yyyy');
      io_err := true; return null;
    end if;
    begin
      v_fecha := to_date(p_valor, 'dd-mm-yyyy');
    exception
      when others then
        prc_log(p_carga, p_linea, 'LECTURA', 'FECHA', p_valor, 'Fecha inexistente');
        io_err := true; return null;
    end;
    if v_fecha >= trunc(sysdate) then
      prc_log(p_carga, p_linea, 'LECTURA', 'FECHA', p_valor, 'La fecha debe ser anterior a hoy');
      io_err := true;
    end if;
    return v_fecha;
  end fn_fecha;

  function fn_hora (p_carga in number, p_linea in number, p_valor in varchar2,
                    io_err in out boolean) return varchar2 is
    v_pos pls_integer;
  begin
    if p_valor is null then
      prc_log(p_carga, p_linea, 'LECTURA', 'HORA', null, 'Campo obligatorio vacio');
      io_err := true; return null;
    end if;
    if not regexp_like(p_valor, '^[0-9]{1,2}:[0-9]{2}$') then
      prc_log(p_carga, p_linea, 'LECTURA', 'HORA', p_valor, 'Formato distinto de HH:MM');
      io_err := true; return null;
    end if;
    v_pos := instr(p_valor, ':');
    if to_number(substr(p_valor, 1, v_pos - 1)) > 23
       or to_number(substr(p_valor, v_pos + 1)) > 59 then
      prc_log(p_carga, p_linea, 'LECTURA', 'HORA', p_valor, 'Hora fuera de rango (00:00 a 23:59)');
      io_err := true; return null;
    end if;
    return lpad(p_valor, 5, '0');
  end fn_hora;

  -- ------------------------------------------------------------------
  -- Cuadratura de una linea de DET (7 formulas de vta_validadorzzz)
  -- ------------------------------------------------------------------
  function fn_diferencia_det (p_carga in number, p_linea in number) return number is
    v_dif number;
  begin
    select  ( nvl(d.REC_MEFECTIVOPOS,0) + nvl(d.REC_MCHKDIA,0) + nvl(d.REC_MCHKFECHA,0) + nvl(d.REC_MTRANSBANK,0) + nvl(d.REC_MAEXPRESS,0) + nvl(d.REC_MSODIMAC,0) + nvl(d.REC_MCMR,0) + nvl(d.REC_MRECTERCERO,0) + nvl(d.REC_MTREGALO,0) + nvl(d.REC_MTOTCONVENIO,0) + nvl(d.REC_MGIFTGEXT,0) + nvl(d.REC_MTOTFACXCOB,0) + nvl(d.REC_MTDE,0) + nvl(d.REC_MTICKETEDENRED,0) + nvl(d.REC_MTICKETSODEXO,0) + nvl(d.REC_MGUIACANJEPUNTOS,0) + nvl(d.REC_RECTERCEROLINIO,0) + nvl(d.REC_ECOM,0) + nvl(d.REC_DEVRECTERCEROLINIO,0) + nvl(d.REC_MRECTERCEROCONNECT,0) + nvl(d.REC_MQUICKPAYCMR,0) + nvl(d.REC_MQUICKPAYBCO,0) + nvl(d.REC_FPAY,0) ) - ( nvl(d.REC_MATRFEFEC,0) + nvl(d.REC_MATRFCHK,0) + nvl(d.REC_MATRFCMR,0) + nvl(d.REC_MATRFCRE,0) + nvl(d.REC_MATRFDEB,0) + nvl(d.REC_MREVATRFEFEC,0) + nvl(d.REC_MREVATRFCMR,0) + nvl(d.REC_MREVATRFCHK,0) + nvl(d.REC_MTOTMISCELANEO,0) ) - ( nvl(d.REC_MTRANSFERENCIA,0) + nvl(d.REC_MREVERSATRANS,0) + nvl(d.REC_MRETIROTRANS,0) + nvl(d.REC_MTRANSFERENCIAINT,0) + nvl(d.REC_MREVERSATRANSINT,0) + nvl(d.REC_MRETIROTRANSINT,0) ) - ( nvl(d.REC_MDOTACIONES,0) + nvl(d.REC_MATESORAMIENTO,0) ) - ( nvl(d.REC_REVPAGOKIOSCO,0) + nvl(d.REC_MEMPRELACION,0) + nvl(d.REC_MENTRADAS,0) + nvl(d.REC_MMOVISTAR,0) + nvl(d.REC_MENTEL,0) + nvl(d.REC_MCLARO,0) + nvl(d.REC_MBLUETEL,0) + nvl(d.REC_MWPLANNER,0) + nvl(d.REC_MDEVTDENOVIOS,0) + nvl(d.REC_MPATENTES,0) + nvl(d.REC_MSERVICIOS,0) + nvl(d.REC_MDONACIONESVUELTO,0) + nvl(d.REC_MREVEMPRELACION,0) + nvl(d.REC_MREVENTRADAS,0) + nvl(d.REC_MREVWPLANNER,0) + nvl(d.REC_MREVDEVTDENOV,0) + nvl(d.REC_MREVELITDENOV,0) + nvl(d.REC_MREVPATENTES,0) + nvl(d.REC_MREVSERVICIOS,0) + nvl(d.REC_MREVDONACVUELTO,0) + nvl(d.REC_MTICKETREGNOV,0) + nvl(d.REC_MREVTICKETREGNOV,0) ) - ( nvl(d.REC_MABONOCMR,0) + nvl(d.REC_MTOTSIF,0) + nvl(d.REC_MTOTEMPRESA,0) + nvl(d.REC_MAVANCECMR,0) + nvl(d.REC_PAGOKIOSCO,0) ) - ( nvl(d.VTA_MONTOBOL,0) + nvl(d.VTA_MONTONCR,0) + nvl(d.VTA_MONTOFAC,0) + nvl(d.VTA_MONTONDB,0) + nvl(d.REC_MTOTALGUIA,0) )
      into v_dif
      from VTA_CARGA_Z_DET d
     where d.det_carga = p_carga and d.det_linea = p_linea;
    return v_dif;
  exception
    when no_data_found then
      return null;
  end fn_diferencia_det;

  -- ------------------------------------------------------------------
  -- API
  -- ------------------------------------------------------------------
  function fn_encabezado (p_flg_pais in varchar2) return varchar2 is
  begin
    pr_config(p_flg_pais);
    return c_encabezado;
  end fn_encabezado;

  procedure prc_inicia (p_flg_pais in varchar2, p_archivo in varchar2,
                        p_usuario in varchar2, o_carga out number) is
  begin
    pr_config(p_flg_pais);
    execute immediate fn_r('select SEQ_VTA_{P}CARGA_Z.nextval from dual') into o_carga;
    prc_log(o_carga, null, 'INICIO', null, g_cfg.pais, 'Archivo: ' || p_archivo, p_usuario);
  end prc_inicia;

  procedure prc_inserta_linea (p_flg_pais in varchar2, p_carga in number,
                               p_linea in number, p_texto in varchar2) is
    v_txt     varchar2(4000) := p_texto;
    v_n       pls_integer;
    v_err     boolean := false;
    v_mod     boolean := false;
    v_vacio   number;
    v_fecha   date;
    v_local   number;
    v_term    number;
    v_hora    varchar2(5);
    v_sec     number;
    v_bol     number;
    v_vend    number;
    v_crepo   number;
    v_tcarga  varchar2(20);
    v_total   number;
    v_estado  varchar2(10);
    m         t_montos;
  begin
    pr_config(p_flg_pais);

    -- Se tolera un ; final
    if substr(v_txt, -1) = ';' and fn_ncampos(v_txt) = g_cfg.campos + 1 then
      v_txt := substr(v_txt, 1, length(v_txt) - 1);
    end if;

    -- Linea 1: encabezado
    if p_linea = 1 then
      if nvl(upper(trim(v_txt)), '-') <> upper(g_cfg.encabezado) then
        prc_log(p_carga, p_linea, 'LECTURA', 'ENCABEZADO', substr(v_txt, 1, 200),
                'El encabezado no es el de la plantilla de carga masiva ('
                || g_cfg.campos || ' columnas, ver FORMATO_CARGA_Z_CHI.md)');
      end if;
      return;
    end if;

    -- Lineas vacias se ignoran
    if trim(replace(v_txt, ';')) is null then
      return;
    end if;

    v_n := fn_ncampos(v_txt);
    if v_n <> g_cfg.campos then
      prc_log(p_carga, p_linea, 'LECTURA', 'LINEA', to_char(v_n),
              'La linea tiene ' || v_n || ' campos; deben ser ' || g_cfg.campos);
      execute immediate fn_r(
        q'[insert into VTA_{P}CARGA_Z_DET (det_carga, det_linea, det_texto, det_estado)
           values (:1, :2, :3, 'ERROR')]')
        using p_carga, p_linea, substr(p_texto, 1, 4000);
      commit;
      return;
    end if;

    -- v2: TIPO_CARGA (columna 9) primero; define que se hace con la identificacion
    -- y con los montos vacios
    v_tcarga := upper(fn_campo(v_txt, 9));
    if v_tcarga is null or v_tcarga not in ('INGRESAR', 'MODIFICAR') then
      prc_log(p_carga, p_linea, 'LECTURA', 'TIPO_CARGA', v_tcarga,
              'Debe ser INGRESAR o MODIFICAR');
      v_err := true;
      v_tcarga := substr(v_tcarga, 1, 20);
    elsif v_tcarga = 'MODIFICAR' then
      v_mod := true;
    end if;

    -- Identificacion: FECHA, LOCAL y TERMINAL siempre (ubican la Z)
    v_fecha  := fn_fecha (p_carga, p_linea, fn_campo(v_txt, 1), v_err);
    v_local  := fn_entero(p_carga, p_linea, 2, fn_campo(v_txt, 2), true,  null, v_err);
    v_term   := fn_entero(p_carga, p_linea, 3, fn_campo(v_txt, 3), true,  null, v_err);

    -- HORA, SECUENCIA, NUM_BOLETA, VENDEDOR y CONT_REPOSICION: obligatorias en INGRESAR.
    -- v2: en MODIFICAR se ignoran (se conserva la identificacion de la Z existente).
    if not v_mod then
      v_hora   := fn_hora  (p_carga, p_linea, fn_campo(v_txt, 4), v_err);
      v_sec    := fn_entero(p_carga, p_linea, 5, fn_campo(v_txt, 5), true,  null, v_err);
      v_bol    := fn_entero(p_carga, p_linea, 6, fn_campo(v_txt, 6), true,  null, v_err);
      v_vend   := fn_entero(p_carga, p_linea, 7, fn_campo(v_txt, 7), true,  null, v_err);
      v_crepo  := fn_entero(p_carga, p_linea, 8, fn_campo(v_txt, 8), true,  null, v_err);

      if v_vend is not null and abs(v_vend) > 9999999999 then
        prc_log(p_carga, p_linea, 'LECTURA', 'VENDEDOR', to_char(v_vend),
                'Maximo 10 digitos (vta_vendedor es NUMBER(10))');
        v_err := true;
      end if;
    end if;

    -- Montos (columnas 10 a 93): enteros. INGRESAR: vacio = 0. MODIFICAR: vacio = null (no cambia)
    if v_mod then
      v_vacio := null;
    else
      v_vacio := 0;
    end if;
    m(1) := fn_entero(p_carga, p_linea, 10, fn_campo(v_txt, 10), false, v_vacio, v_err);
    m(2) := fn_entero(p_carga, p_linea, 11, fn_campo(v_txt, 11), false, v_vacio, v_err);
    m(3) := fn_entero(p_carga, p_linea, 12, fn_campo(v_txt, 12), false, v_vacio, v_err);
    m(4) := fn_entero(p_carga, p_linea, 13, fn_campo(v_txt, 13), false, v_vacio, v_err);
    m(5) := fn_entero(p_carga, p_linea, 14, fn_campo(v_txt, 14), false, v_vacio, v_err);
    m(6) := fn_entero(p_carga, p_linea, 15, fn_campo(v_txt, 15), false, v_vacio, v_err);
    m(7) := fn_entero(p_carga, p_linea, 16, fn_campo(v_txt, 16), false, v_vacio, v_err);
    m(8) := fn_entero(p_carga, p_linea, 17, fn_campo(v_txt, 17), false, v_vacio, v_err);
    m(9) := fn_entero(p_carga, p_linea, 18, fn_campo(v_txt, 18), false, v_vacio, v_err);
    m(10) := fn_entero(p_carga, p_linea, 19, fn_campo(v_txt, 19), false, v_vacio, v_err);
    m(11) := fn_entero(p_carga, p_linea, 20, fn_campo(v_txt, 20), false, v_vacio, v_err);
    m(12) := fn_entero(p_carga, p_linea, 21, fn_campo(v_txt, 21), false, v_vacio, v_err);
    m(13) := fn_entero(p_carga, p_linea, 22, fn_campo(v_txt, 22), false, v_vacio, v_err);
    m(14) := fn_entero(p_carga, p_linea, 23, fn_campo(v_txt, 23), false, v_vacio, v_err);
    m(15) := fn_entero(p_carga, p_linea, 24, fn_campo(v_txt, 24), false, v_vacio, v_err);
    m(16) := fn_entero(p_carga, p_linea, 25, fn_campo(v_txt, 25), false, v_vacio, v_err);
    m(17) := fn_entero(p_carga, p_linea, 26, fn_campo(v_txt, 26), false, v_vacio, v_err);
    m(18) := fn_entero(p_carga, p_linea, 27, fn_campo(v_txt, 27), false, v_vacio, v_err);
    m(19) := fn_entero(p_carga, p_linea, 28, fn_campo(v_txt, 28), false, v_vacio, v_err);
    m(20) := fn_entero(p_carga, p_linea, 29, fn_campo(v_txt, 29), false, v_vacio, v_err);
    m(21) := fn_entero(p_carga, p_linea, 30, fn_campo(v_txt, 30), false, v_vacio, v_err);
    m(22) := fn_entero(p_carga, p_linea, 31, fn_campo(v_txt, 31), false, v_vacio, v_err);
    m(23) := fn_entero(p_carga, p_linea, 32, fn_campo(v_txt, 32), false, v_vacio, v_err);
    m(24) := fn_entero(p_carga, p_linea, 33, fn_campo(v_txt, 33), false, v_vacio, v_err);
    m(25) := fn_entero(p_carga, p_linea, 34, fn_campo(v_txt, 34), false, v_vacio, v_err);
    m(26) := fn_entero(p_carga, p_linea, 35, fn_campo(v_txt, 35), false, v_vacio, v_err);
    m(27) := fn_entero(p_carga, p_linea, 36, fn_campo(v_txt, 36), false, v_vacio, v_err);
    m(28) := fn_entero(p_carga, p_linea, 37, fn_campo(v_txt, 37), false, v_vacio, v_err);
    m(29) := fn_entero(p_carga, p_linea, 38, fn_campo(v_txt, 38), false, v_vacio, v_err);
    m(30) := fn_entero(p_carga, p_linea, 39, fn_campo(v_txt, 39), false, v_vacio, v_err);
    m(31) := fn_entero(p_carga, p_linea, 40, fn_campo(v_txt, 40), false, v_vacio, v_err);
    m(32) := fn_entero(p_carga, p_linea, 41, fn_campo(v_txt, 41), false, v_vacio, v_err);
    m(33) := fn_entero(p_carga, p_linea, 42, fn_campo(v_txt, 42), false, v_vacio, v_err);
    m(34) := fn_entero(p_carga, p_linea, 43, fn_campo(v_txt, 43), false, v_vacio, v_err);
    m(35) := fn_entero(p_carga, p_linea, 44, fn_campo(v_txt, 44), false, v_vacio, v_err);
    m(36) := fn_entero(p_carga, p_linea, 45, fn_campo(v_txt, 45), false, v_vacio, v_err);
    m(37) := fn_entero(p_carga, p_linea, 46, fn_campo(v_txt, 46), false, v_vacio, v_err);
    m(38) := fn_entero(p_carga, p_linea, 47, fn_campo(v_txt, 47), false, v_vacio, v_err);
    m(39) := fn_entero(p_carga, p_linea, 48, fn_campo(v_txt, 48), false, v_vacio, v_err);
    m(40) := fn_entero(p_carga, p_linea, 49, fn_campo(v_txt, 49), false, v_vacio, v_err);
    m(41) := fn_entero(p_carga, p_linea, 50, fn_campo(v_txt, 50), false, v_vacio, v_err);
    m(42) := fn_entero(p_carga, p_linea, 51, fn_campo(v_txt, 51), false, v_vacio, v_err);
    m(43) := fn_entero(p_carga, p_linea, 52, fn_campo(v_txt, 52), false, v_vacio, v_err);
    m(44) := fn_entero(p_carga, p_linea, 53, fn_campo(v_txt, 53), false, v_vacio, v_err);
    m(45) := fn_entero(p_carga, p_linea, 54, fn_campo(v_txt, 54), false, v_vacio, v_err);
    m(46) := fn_entero(p_carga, p_linea, 55, fn_campo(v_txt, 55), false, v_vacio, v_err);
    m(47) := fn_entero(p_carga, p_linea, 56, fn_campo(v_txt, 56), false, v_vacio, v_err);
    m(48) := fn_entero(p_carga, p_linea, 57, fn_campo(v_txt, 57), false, v_vacio, v_err);
    m(49) := fn_entero(p_carga, p_linea, 58, fn_campo(v_txt, 58), false, v_vacio, v_err);
    m(50) := fn_entero(p_carga, p_linea, 59, fn_campo(v_txt, 59), false, v_vacio, v_err);
    m(51) := fn_entero(p_carga, p_linea, 60, fn_campo(v_txt, 60), false, v_vacio, v_err);
    m(52) := fn_entero(p_carga, p_linea, 61, fn_campo(v_txt, 61), false, v_vacio, v_err);
    m(53) := fn_entero(p_carga, p_linea, 62, fn_campo(v_txt, 62), false, v_vacio, v_err);
    m(54) := fn_entero(p_carga, p_linea, 63, fn_campo(v_txt, 63), false, v_vacio, v_err);
    m(55) := fn_entero(p_carga, p_linea, 64, fn_campo(v_txt, 64), false, v_vacio, v_err);
    m(56) := fn_entero(p_carga, p_linea, 65, fn_campo(v_txt, 65), false, v_vacio, v_err);
    m(57) := fn_entero(p_carga, p_linea, 66, fn_campo(v_txt, 66), false, v_vacio, v_err);
    m(58) := fn_entero(p_carga, p_linea, 67, fn_campo(v_txt, 67), false, v_vacio, v_err);
    m(59) := fn_entero(p_carga, p_linea, 68, fn_campo(v_txt, 68), false, v_vacio, v_err);
    m(60) := fn_entero(p_carga, p_linea, 69, fn_campo(v_txt, 69), false, v_vacio, v_err);
    m(61) := fn_entero(p_carga, p_linea, 70, fn_campo(v_txt, 70), false, v_vacio, v_err);
    m(62) := fn_entero(p_carga, p_linea, 71, fn_campo(v_txt, 71), false, v_vacio, v_err);
    m(63) := fn_entero(p_carga, p_linea, 72, fn_campo(v_txt, 72), false, v_vacio, v_err);
    m(64) := fn_entero(p_carga, p_linea, 73, fn_campo(v_txt, 73), false, v_vacio, v_err);
    m(65) := fn_entero(p_carga, p_linea, 74, fn_campo(v_txt, 74), false, v_vacio, v_err);
    m(66) := fn_entero(p_carga, p_linea, 75, fn_campo(v_txt, 75), false, v_vacio, v_err);
    m(67) := fn_entero(p_carga, p_linea, 76, fn_campo(v_txt, 76), false, v_vacio, v_err);
    m(68) := fn_entero(p_carga, p_linea, 77, fn_campo(v_txt, 77), false, v_vacio, v_err);
    m(69) := fn_entero(p_carga, p_linea, 78, fn_campo(v_txt, 78), false, v_vacio, v_err);
    m(70) := fn_entero(p_carga, p_linea, 79, fn_campo(v_txt, 79), false, v_vacio, v_err);
    m(71) := fn_entero(p_carga, p_linea, 80, fn_campo(v_txt, 80), false, v_vacio, v_err);
    m(72) := fn_entero(p_carga, p_linea, 81, fn_campo(v_txt, 81), false, v_vacio, v_err);
    m(73) := fn_entero(p_carga, p_linea, 82, fn_campo(v_txt, 82), false, v_vacio, v_err);
    m(74) := fn_entero(p_carga, p_linea, 83, fn_campo(v_txt, 83), false, v_vacio, v_err);
    m(75) := fn_entero(p_carga, p_linea, 84, fn_campo(v_txt, 84), false, v_vacio, v_err);
    m(76) := fn_entero(p_carga, p_linea, 85, fn_campo(v_txt, 85), false, v_vacio, v_err);
    m(77) := fn_entero(p_carga, p_linea, 86, fn_campo(v_txt, 86), false, v_vacio, v_err);
    m(78) := fn_entero(p_carga, p_linea, 87, fn_campo(v_txt, 87), false, v_vacio, v_err);
    m(79) := fn_entero(p_carga, p_linea, 88, fn_campo(v_txt, 88), false, v_vacio, v_err);
    m(80) := fn_entero(p_carga, p_linea, 89, fn_campo(v_txt, 89), false, v_vacio, v_err);
    m(81) := fn_entero(p_carga, p_linea, 90, fn_campo(v_txt, 90), false, v_vacio, v_err);
    m(82) := fn_entero(p_carga, p_linea, 91, fn_campo(v_txt, 91), false, v_vacio, v_err);
    m(83) := fn_entero(p_carga, p_linea, 92, fn_campo(v_txt, 92), false, v_vacio, v_err);
    m(84) := fn_entero(p_carga, p_linea, 93, fn_campo(v_txt, 93), false, v_vacio, v_err);
    for i in 1 .. 84 loop
      if m(i) is not null and abs(m(i)) > 999999999999 then
        prc_log(p_carga, p_linea, 'LECTURA', fn_nombre(i + 9), to_char(m(i)),
                'Monto demasiado grande (maximo 12 digitos)');
        v_err := true;
      end if;
    end loop;

    -- Total de venta (TOTALES = fila 7 de Form19 = grupo 1 de vta_validadorzzz):
    -- BOLETAS + N.CREDITO + FACTURA + N.DEBITO + GUIAS FACTURABLES (v2; antes solo las 3 primeras)
    if m(1) is not null and m(2) is not null and m(3) is not null
       and m(4) is not null and m(5) is not null then
      v_total := m(1) + m(2) + m(3) + m(4) + m(5);
    end if;

    v_estado := case when v_err then 'ERROR' else 'OK' end;

    execute immediate fn_r(
      q'[insert into VTA_{P}CARGA_Z_DET
           (det_carga, det_linea, det_texto, det_fecha, det_local, det_terminal,
            det_hora, det_secuencia, det_num_boleta, det_vendedor, det_cont_repo,
            det_tipo_carga,
            VTA_MONTOBOL,
            VTA_MONTONCR,
            VTA_MONTOFAC,
            VTA_MONTONDB,
            REC_MTOTALGUIA,
            REC_MEFECTIVOPOS,
            REC_MCHKDIA,
            REC_MCHKFECHA,
            REC_MTRANSBANK,
            REC_MAEXPRESS,
            REC_MSODIMAC,
            REC_MCMR,
            REC_MRECTERCERO,
            REC_MTREGALO,
            REC_MTOTCONVENIO,
            REC_MGIFTGEXT,
            REC_MTOTFACXCOB,
            REC_MTDE,
            REC_MTICKETEDENRED,
            REC_MTICKETSODEXO,
            REC_MGUIACANJEPUNTOS,
            REC_MDOTACIONES,
            REC_MRETIROS,
            REC_MATESORAMIENTO,
            REC_MABONOCMR,
            REC_MTOTSIF,
            REC_MTOTEMPRESA,
            REC_MAVANCECMR,
            REC_MRECAUDACION,
            REC_MTRANSFERENCIA,
            REC_MREVERSATRANS,
            REC_MRETIROTRANS,
            REC_MTRANSFERENCIAINT,
            REC_MREVERSATRANSINT,
            REC_MRETIROTRANSINT,
            REC_MATRFEFEC,
            REC_MATRFCHK,
            REC_MATRFCMR,
            REC_MATRFCRE,
            REC_MATRFDEB,
            REC_MREVATRFEFEC,
            REC_MREVATRFCMR,
            REC_MREVATRFCHK,
            REC_MTOTMISCELANEO,
            REC_MABONOTDE,
            REC_MREVABONOTDE,
            REC_MTRASPASOTDE,
            REC_PAGOKIOSCO,
            REC_REVPAGOKIOSCO,
            REC_MSELLOSVRD,
            REC_MEMPRELACION,
            REC_MENTRADAS,
            REC_MMOVISTAR,
            REC_MENTEL,
            REC_MCLARO,
            REC_MBLUETEL,
            REC_MWPLANNER,
            REC_MDEVTDENOVIOS,
            REC_MPATENTES,
            REC_MSERVICIOS,
            REC_MDONACIONESVUELTO,
            REC_MREVEMPRELACION,
            REC_MREVENTRADAS,
            REC_MREVWPLANNER,
            REC_MREVDEVTDENOV,
            REC_MREVELITDENOV,
            REC_MREVPATENTES,
            REC_MREVSERVICIOS,
            REC_MREVDONACVUELTO,
            REC_MCANJEPUNTOS,
            REC_MREVCANJEPUNTOS,
            REC_MCANJEPUNTOSPESOS,
            REC_MREVCANJEPUNTOSPESOS,
            REC_RECTERCEROLINIO,
            REC_ECOM,
            REC_DEVRECTERCEROLINIO,
            REC_MRECTERCEROCONNECT,
            REC_MCHKFALA,
            REC_MQUICKPAYCMR,
            REC_MQUICKPAYBCO,
            REC_MTICKETREGNOV,
            REC_MREVTICKETREGNOV,
            REC_MTOTALPESO,
            REC_FPAY,
            det_total, det_estado, det_fechahora)
         values
           (:1, :2, :3, :4, :5, :6, :7, :8, :9, :10, :11, :12,
            :13,
            :14,
            :15,
            :16,
            :17,
            :18,
            :19,
            :20,
            :21,
            :22,
            :23,
            :24,
            :25,
            :26,
            :27,
            :28,
            :29,
            :30,
            :31,
            :32,
            :33,
            :34,
            :35,
            :36,
            :37,
            :38,
            :39,
            :40,
            :41,
            :42,
            :43,
            :44,
            :45,
            :46,
            :47,
            :48,
            :49,
            :50,
            :51,
            :52,
            :53,
            :54,
            :55,
            :56,
            :57,
            :58,
            :59,
            :60,
            :61,
            :62,
            :63,
            :64,
            :65,
            :66,
            :67,
            :68,
            :69,
            :70,
            :71,
            :72,
            :73,
            :74,
            :75,
            :76,
            :77,
            :78,
            :79,
            :80,
            :81,
            :82,
            :83,
            :84,
            :85,
            :86,
            :87,
            :88,
            :89,
            :90,
            :91,
            :92,
            :93,
            :94,
            :95,
            :96,
            :97, :98, sysdate)]')
      using p_carga, p_linea, substr(p_texto, 1, 4000), v_fecha, v_local, v_term,
            v_hora, v_sec, v_bol, v_vend, v_crepo, v_tcarga,
            m(1), m(2), m(3), m(4), m(5), m(6), m(7), m(8), m(9), m(10), m(11), m(12), m(13), m(14), m(15), m(16), m(17), m(18), m(19), m(20), m(21), m(22), m(23), m(24), m(25), m(26), m(27), m(28), m(29), m(30), m(31), m(32), m(33), m(34), m(35), m(36), m(37), m(38), m(39), m(40), m(41), m(42), m(43), m(44), m(45), m(46), m(47), m(48), m(49), m(50), m(51), m(52), m(53), m(54), m(55), m(56), m(57), m(58), m(59), m(60), m(61), m(62), m(63), m(64), m(65), m(66), m(67), m(68), m(69), m(70), m(71), m(72), m(73), m(74), m(75), m(76), m(77), m(78), m(79), m(80), m(81), m(82), m(83), m(84),
            v_total, v_estado;
    commit;
  exception
    when others then
      if g_cfg.pais = upper(trim(p_flg_pais)) then
        prc_log(p_carga, p_linea, 'ERROR', null, null, 'prc_inserta_linea: ' || sqlerrm);
      end if;
      raise;
  end prc_inserta_linea;

  procedure prc_procesa (p_flg_pais in varchar2, p_carga in number,
                         o_grupos_ok out number, o_grupos_error out number,
                         o_lin_error out number) is
    v_usuario varchar2(50);
    v_n       number;
    v_msg     varchar2(1000);
    v_err     varchar2(1000);
    v_dif     number;
    c         t_cur;
    v_linea   number;
    v_fecha   date;
    v_local   number;
    v_term    number;
    v_cant_z  number;
    v_total_z number;
    v_lin_err number;
    v_tcarga  varchar2(20);
    v_ok_msg  varchar2(100);
  begin
    o_grupos_ok := 0; o_grupos_error := 0; o_lin_error := 0;
    pr_config(p_flg_pais);
    v_usuario := fn_usuario(p_carga);

    -- Encabezado rechazado: no se procesa nada
    execute immediate fn_r(
      q'[select count(*) from VTA_{P}CARGA_Z_LOG
          where log_carga = :1 and log_linea = 1 and log_campo = 'ENCABEZADO']')
      into v_n using p_carga;
    if v_n > 0 then
      prc_log(p_carga, null, 'FIN', null, null, 'Carga rechazada: el encabezado no es el de la plantilla', v_usuario);
      return;
    end if;

    -- VALIDACION 1: local y terminal vigentes a la fecha (Form19.Oklt)
    open c for fn_r(
      q'[select d.det_linea, d.det_fecha, d.det_local, d.det_terminal
           from VTA_{P}CARGA_Z_DET d
          where d.det_carga = :1
            and d.det_fecha is not null
            and d.det_local is not null
            and d.det_terminal is not null
            and not exists (select 1 from VTA_{P}TERMINALES t
                             where t.ter_local = d.det_local
                               and t.ter_terminal = d.det_terminal
                               and (t.ter_fechabaja >= d.det_fecha or t.ter_fechabaja is null))]')
      using p_carga;
    loop
      fetch c into v_linea, v_fecha, v_local, v_term;
      exit when c%notfound;
      prc_log(p_carga, v_linea, 'VALIDACION', 'TERMINAL', v_local || '-' || v_term,
              'Local / terminal no existe o no esta vigente al ' || to_char(v_fecha, 'dd-mm-yyyy'), v_usuario);
      execute immediate fn_r(
        q'[update VTA_{P}CARGA_Z_DET set det_estado = 'ERROR'
            where det_carga = :1 and det_linea = :2]')
        using p_carga, v_linea;
    end loop;
    close c;

    -- VALIDACION 2: Z duplicada en el archivo (mismo terminal-dia)
    open c for fn_r(
      q'[select det_linea
           from (select d.det_linea,
                        row_number() over (partition by d.det_fecha, d.det_local, d.det_terminal
                                               order by d.det_linea) rn
                   from VTA_{P}CARGA_Z_DET d
                  where d.det_carga = :1
                    and d.det_fecha is not null
                    and d.det_local is not null
                    and d.det_terminal is not null)
          where rn > 1]')
      using p_carga;
    loop
      fetch c into v_linea;
      exit when c%notfound;
      prc_log(p_carga, v_linea, 'VALIDACION', 'TERMINAL', null,
              'Z duplicada en el archivo para el mismo terminal y fecha', v_usuario);
      execute immediate fn_r(
        q'[update VTA_{P}CARGA_Z_DET set det_estado = 'ERROR'
            where det_carga = :1 and det_linea = :2]')
        using p_carga, v_linea;
    end loop;
    close c;
    commit;

    -- RESUMEN: un grupo por fecha / local / terminal, en PENDIENTE
    execute immediate fn_r('delete from VTA_{P}CARGA_Z_RES where res_carga = :1') using p_carga;
    execute immediate fn_r(
      q'[insert into VTA_{P}CARGA_Z_RES
           (res_carga, res_fecha, res_local, res_terminal,
            res_cant_z, res_total_z, res_lin_error, res_estado, res_mensaje, res_usuario, res_fechahora)
         select :1, d.det_fecha, d.det_local, d.det_terminal,
                sum(case when d.det_estado = 'OK' then 1 else 0 end),
                sum(case when d.det_estado = 'OK' then d.det_total end),
                sum(case when d.det_estado = 'ERROR' then 1 else 0 end),
                'PENDIENTE', null, :2, sysdate
           from VTA_{P}CARGA_Z_DET d
          where d.det_carga = :3
            and d.det_fecha is not null and d.det_local is not null and d.det_terminal is not null
          group by d.det_fecha, d.det_local, d.det_terminal]')
      using p_carga, v_usuario, p_carga;
    commit;

    -- Estado de cada grupo
    open c for fn_r(
      q'[select res_fecha, res_local, res_terminal, res_cant_z, res_total_z, res_lin_error
           from VTA_{P}CARGA_Z_RES where res_carga = :1]')
      using p_carga;
    loop
      fetch c into v_fecha, v_local, v_term, v_cant_z, v_total_z, v_lin_err;
      exit when c%notfound;
      v_msg := null;
      if v_lin_err > 0 then
        v_msg := v_msg || v_lin_err || ' fila(s) con error (ver log). ';
      end if;
      if v_cant_z = 0 then
        v_msg := v_msg || 'Sin fila Z. ';
      elsif v_cant_z > 1 then
        v_msg := v_msg || 'Tiene ' || v_cant_z || ' filas Z; debe ser 1. ';
      end if;

      -- Cuadratura de la Z del grupo (rechazo por descuadre)
      v_ok_msg := 'Z cuadrada';
      if v_cant_z = 1 and v_lin_err = 0 then
        execute immediate fn_r(
          q'[select max(det_linea), max(det_tipo_carga) from VTA_{P}CARGA_Z_DET
              where det_carga = :1 and det_fecha = :2 and det_local = :3
                and det_terminal = :4 and det_estado = 'OK']')
          into v_linea, v_tcarga using p_carga, v_fecha, v_local, v_term;
        if v_tcarga = 'MODIFICAR' then
          -- v2: MODIFICAR trae solo los montos que cambian; la cuadratura se valida en
          -- Cargar sobre la Z ya modificada (PKG_F8_GRABA_MASIVA_Z, ORA-20013)
          v_ok_msg := 'MODIFICAR: la cuadratura se valida al Cargar';
        else
          v_dif := fn_diferencia_det(p_carga, v_linea);
          if v_dif <> 0 then
            v_msg := v_msg || 'Z descuadrada: diferencia ' || v_dif || '. ';
          end if;
        end if;
      end if;

      if v_msg is null then
        execute immediate fn_r(
          q'[update VTA_{P}CARGA_Z_RES
                set res_estado = :1, res_mensaje = :2
              where res_carga = :3 and res_fecha = :4 and res_local = :5 and res_terminal = :6]')
          using c_estado_ok, v_ok_msg, p_carga, v_fecha, v_local, v_term;
      else
        v_msg := rtrim(v_msg);
        execute immediate fn_r(
          q'[update VTA_{P}CARGA_Z_RES
                set res_estado = 'ERROR', res_mensaje = :1
              where res_carga = :2 and res_fecha = :3 and res_local = :4 and res_terminal = :5]')
          using v_msg, p_carga, v_fecha, v_local, v_term;
        prc_log(p_carga, null, 'RESUMEN', 'GRUPO',
                to_char(v_fecha, 'dd-mm-yyyy') || ' L' || v_local || ' T' || v_term, v_msg, v_usuario);
      end if;
    end loop;
    close c;

    execute immediate fn_r(
      q'[select nvl(sum(case when res_estado = :1 then 1 else 0 end), 0),
                nvl(sum(case when res_estado = 'ERROR' then 1 else 0 end), 0)
           from VTA_{P}CARGA_Z_RES where res_carga = :2]')
      into o_grupos_ok, o_grupos_error using c_estado_ok, p_carga;

    execute immediate fn_r(
      q'[select nvl(sum(case when det_estado = 'ERROR' then 1 else 0 end), 0)
           from VTA_{P}CARGA_Z_DET where det_carga = :1]')
      into o_lin_error using p_carga;

    prc_log(p_carga, null, 'FIN', null, null,
            'Grupos ' || c_estado_ok || ': ' || o_grupos_ok || ', ERROR: ' || o_grupos_error
            || '. Lineas con error: ' || o_lin_error, v_usuario);
    commit;
  exception
    when others then
      v_err := sqlerrm;
      if c%isopen then close c; end if;
      rollback;
      if g_cfg.pais = upper(trim(p_flg_pais)) then
        prc_log(p_carga, null, 'ERROR', null, null, 'prc_procesa: ' || v_err, v_usuario);
      end if;
      raise;
  end prc_procesa;

end PKG_F8_CARGA_MASIVA_Z;
/
