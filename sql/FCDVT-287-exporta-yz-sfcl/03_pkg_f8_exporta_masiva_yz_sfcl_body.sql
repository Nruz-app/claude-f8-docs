-- =====================================================================
-- FCDVT-287 - Paso 03
-- Cuerpo de PKG_F8_EXPORTA_MASIVA_YZ_SFCL   (Oracle 10.2)
-- TOTTUS CHILE (SFCL): tablas VTA_SFCL* fijas, sin prefijo.
-- xintec-nruz 30-11-2026
--
-- Boton "Exportar" de Form176: Z y Y grabadas de un rango de fechas,
-- local (0 = todos) y terminal (0 = todos), con el formato del CSV de
-- carga de Form174 (ver la spec, 02). Solo lectura.
--
-- Copia de PKG_F8_EXPORTA_MASIVA_YZ (docs/sql/FCDVT-259-exporta-yz-faco/03, solo FACO).
-- Diferencias:
--   - tablas VTA_SFCLLIBVTA, VTA_SFCLZZZ y VTA_SFCLLOCALES;
--   - encabezado de Tottus (PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado,
--     74 columnas: 11 de identificacion + 5 de venta en libvta + 58
--     conceptos en VTA_SFCLZZZ);
--   - montos truncados a entero, sin separador de miles (la plantilla de
--     Tottus solo acepta ^-?[0-9]{1,15}$; las columnas son NUMBER(15,2));
--   - una columna del encabezado que no exista en libvta ni en zzz ya no
--     sale como 0 en silencio: ORA-20006 con el nombre (en FACO un nombre
--     mal escrito corrompe el CSV sin avisar).
--   - xintec-nruz 21-12-2026 FCDVT-287: excepcion REC_MFPAY, que no existe en
--     VTA_SFCLZZZ de prod (si en test): sale siempre 0 (antes ORA-20006 en
--     prod). Cualquier otra columna faltante sigue dando ORA-20006.
-- El select se arma con SQL dinamico porque las columnas salen del
-- encabezado de la plantilla: cada columna de montos se valida contra
-- user_tab_columns de VTA_SFCLLIBVTA y VTA_SFCLZZZ antes de
-- concatenarla. Los filtros van como binds.
-- Mapeo de identificacion: inverso de
-- PKG_F8_GRABA_MASIVA_YZ_SFCL.pr_ins_libvta / pr_ins_zzz
-- (docs/sql/FCDVT-10-carga-masiva-yz-sfcl/04c_pkg_f8_graba_masiva_yz_sfcl_body.sql).
-- Solo filas vigentes (vta_estado = 'A'), como el resto del F8.
-- Terminal-dia con Y y sin Z vigente: fn_lineas agrega una Z armada con
-- la suma de sus Y (fn_z_armada), igual que FACO, para que el CSV se
-- pueda volver a cargar con Buscar de Form174.
-- Correccion heredada de FCDVT-259 (16-11-2026): en 10.2 NO se aceptan
-- declaraciones de datos entre subprogramas del body; c_id, c_n_id y
-- t_buf van al tope, antes de la primera rutina.
-- =====================================================================

create or replace package body PKG_F8_EXPORTA_MASIVA_YZ_SFCL as

  c_libvta constant varchar2(30) := 'VTA_SFCLLIBVTA';
  c_zzz    constant varchar2(30) := 'VTA_SFCLZZZ';

  -- ORA-06548 (el SELECT dejo de pedir filas). NO_DATA_NEEDED es predefinida
  -- recien en 11g; en 10.2 se declara aqui para no depender de STANDARD.
  e_no_data_needed exception;
  pragma exception_init(e_no_data_needed, -6548);

  -- ------------------------------------------------------------------
  -- Z armada con la suma de las Y: un terminal-dia con Y vigentes y sin Z
  -- vigente en libvta (cerrado solo con Y desde Form19Y) sale con una Z
  -- armada, para que el archivo se pueda volver a cargar con Buscar de
  -- Form174 (exige 1 Z + al menos 1 Y y Z = suma de las Y).
  --   - montos (columnas 12 en adelante): suma de las Y, columna a columna;
  --   - HORA, SECUENCIA, NUM_BOLETA, VENDEDOR y CONT_REPOSICION: los de la
  --     ultima Y (la de mayor numero);
  --   - NRO_Y vacio, TIPO = Z, TIPO_CARGA = INGRESAR.
  -- Trabaja sobre las lineas ya armadas (columnas 1 a 11 = c_id).
  -- ------------------------------------------------------------------
  c_id   constant varchar2(200) :=
    'FECHA;LOCAL;TERMINAL;NRO_Y;HORA;SECUENCIA;NUM_BOLETA;VENDEDOR;CONT_REPOSICION;TIPO;TIPO_CARGA';
  c_n_id constant pls_integer := 11;

  type t_buf is table of varchar2(4000) index by pls_integer;

  -- true si la columna existe en la tabla (del duenio del package)
  function fn_existe_col (p_tabla in varchar2, p_col in varchar2) return boolean is
    v_n number;
  begin
    select count(*)
      into v_n
      from user_tab_columns
     where table_name  = upper(p_tabla)
       and column_name = upper(p_col);
    return v_n > 0;
  end fn_existe_col;

  -- Monto como texto entero, sin separador de miles (nulo = 0).
  -- trunc: la plantilla de Tottus solo acepta ^-?[0-9]{1,15}$.
  function fn_num (p_expr in varchar2) return varchar2 is
  begin
    return 'to_char(trunc(nvl(' || p_expr || q'[, 0)), 'FM999999999999999999999')]';
  end fn_num;

  -- Expresion SQL (sobre libvta l y zzz z) de una columna del encabezado
  function fn_expr (p_col in varchar2) return varchar2 is
    v_col varchar2(30) := upper(trim(p_col));
  begin
    if v_col = 'FECHA' then
      return q'[to_char(l.vta_fecha_venta, 'dd-mm-yyyy')]';
    elsif v_col = 'LOCAL' then
      return 'to_char(l.vta_local)';
    elsif v_col = 'TERMINAL' then
      return 'to_char(l.vta_terminal)';
    elsif v_col = 'NRO_Y' then
      return q'[case when l.vta_tiporeg = 'Y' then to_char(l.vta_secuencia) end]';
    elsif v_col = 'HORA' then
      return q'[case when l.vta_hora is not null then substr(lpad(to_char(l.vta_hora), 4, '0'), 1, 2) || ':' || substr(lpad(to_char(l.vta_hora), 4, '0'), 3, 2) end]';
    elsif v_col = 'SECUENCIA' then
      return 'to_char(l.vta_secuencia_srx)';
    elsif v_col = 'NUM_BOLETA' then
      return 'to_char(l.vta_bolfinal)';
    elsif v_col = 'VENDEDOR' then
      return 'to_char(l.vta_vendedor)';
    elsif v_col = 'CONT_REPOSICION' then
      return 'to_char(l.vta_crepo_final)';
    elsif v_col = 'TIPO' then
      return q'[case when l.vta_tiporeg = 'F8' then 'Z' else 'Y' end]';
    elsif v_col = 'TIPO_CARGA' then
      return q'['INGRESAR']';
    end if;

    -- xintec-nruz 21-12-2026 FCDVT-287: REC_MFPAY no existe en VTA_SFCLZZZ de prod; el
    -- CSV la lleva en 0 (la carga, 04c de FCDVT-10, tampoco la graba)
    if v_col = 'REC_MFPAY' then
      return q'['0']';
    end if;

    -- Montos: VTA_* primero en libvta; el resto primero en zzz
    if v_col is null or length(v_col) > 30 then
      raise_application_error(-20006,
        'PKG_F8_EXPORTA_MASIVA_YZ_SFCL: el encabezado tiene la columna "' ||
        p_col || '" que no existe en ' || c_libvta || ' ni en ' || c_zzz);
    elsif v_col like 'VTA\_%' escape '\' and fn_existe_col(c_libvta, v_col) then
      return fn_num('l.' || v_col);
    elsif fn_existe_col(c_zzz, v_col) then
      return fn_num('z.' || v_col);
    elsif fn_existe_col(c_libvta, v_col) then
      return fn_num('l.' || v_col);
    end if;
    raise_application_error(-20006,
      'PKG_F8_EXPORTA_MASIVA_YZ_SFCL: el encabezado tiene la columna "' ||
      p_col || '" que no existe en ' || c_libvta || ' ni en ' || c_zzz);
  end fn_expr;

  -- Cantidad de campos de una linea separada por ;
  function fn_ncampos (p_txt in varchar2) return pls_integer is
  begin
    return nvl(length(p_txt), 0) - nvl(length(replace(p_txt, ';')), 0) + 1;
  end fn_ncampos;

  -- Campo n (desde 1) de una linea separada por ;
  function fn_campo (p_txt in varchar2, p_n in pls_integer) return varchar2 is
    v_ini pls_integer;
    v_fin pls_integer;
  begin
    if p_n = 1 then
      v_ini := 1;
    else
      v_ini := instr(p_txt, ';', 1, p_n - 1);
      if v_ini = 0 then
        return null;
      end if;
      v_ini := v_ini + 1;
    end if;
    v_fin := instr(p_txt, ';', 1, p_n);
    if v_fin = 0 then
      v_fin := length(p_txt) + 1;
    end if;
    return substr(p_txt, v_ini, v_fin - v_ini);
  end fn_campo;

  -- Clave terminal-dia de una linea: FECHA;LOCAL;TERMINAL (campos 1 a 3)
  function fn_clave (p_txt in varchar2) return varchar2 is
  begin
    return fn_campo(p_txt, 1) || ';' || fn_campo(p_txt, 2) || ';' || fn_campo(p_txt, 3);
  end fn_clave;

  -- Monto entero (salida de fn_num) a numero; vacio = 0
  function fn_a_num (p_txt in varchar2) return number is
  begin
    if trim(p_txt) is null then
      return 0;
    end if;
    return to_number(trim(p_txt), '999999999999999999999',
                     'NLS_NUMERIC_CHARACTERS=''.,''');
  end fn_a_num;

  -- Linea Z armada con las Y del buffer (p_buf(1..p_n), ordenadas por numero de Y)
  function fn_z_armada (p_buf in t_buf, p_n in pls_integer) return varchar2 is
    v_ult  varchar2(4000) := p_buf(p_n);
    v_nc   pls_integer    := fn_ncampos(p_buf(p_n));
    v_val  varchar2(4000);
    v_sum  number;
    v_out  varchar2(4000);
  begin
    for c in 1 .. v_nc loop
      if c = 4 then
        v_val := null;                       -- NRO_Y
      elsif c = 10 then
        v_val := 'Z';                        -- TIPO
      elsif c <= c_n_id then
        v_val := fn_campo(v_ult, c);         -- identificacion de la ultima Y
      else
        v_sum := 0;
        for i in 1 .. p_n loop
          v_sum := v_sum + fn_a_num(fn_campo(p_buf(i), c));
        end loop;
        v_val := to_char(trunc(v_sum), 'FM999999999999999999999');
      end if;
      if c = 1 then
        v_out := v_val;
      else
        v_out := v_out || ';' || v_val;
      end if;
    end loop;
    return v_out;
  end fn_z_armada;

  -- ------------------------------------------------------------------
  -- Encabezado del CSV de carga de Tottus
  -- ------------------------------------------------------------------
  function fn_encabezado return varchar2 is
  begin
    return PKG_F8_CARGA_MASIVA_YZ_SFCL.c_encabezado;
  end fn_encabezado;

  -- ------------------------------------------------------------------
  -- Lineas de la Z y las Y de los filtros de Form176 (formato del CSV)
  -- ------------------------------------------------------------------
  function fn_lineas (p_local     in number,
                      p_terminal  in number,
                      p_fecha_ini in date,
                      p_fecha_fin in date,
                      p_grupo     in number default null) return t_lineas pipelined is
    v_encab  varchar2(4000);
    v_resto  varchar2(4000);
    v_col    varchar2(4000);
    v_pos    pls_integer;
    v_sel    varchar2(32767);
    v_sql    varchar2(32767);
    v_cur    sys_refcursor;
    v_linea  varchar2(4000);
    v_buf    t_buf;                     -- Y de un terminal-dia sin Z
    v_nbuf   pls_integer := 0;
    v_clave  varchar2(200);             -- terminal-dia en curso (campos 1 a 3)
    v_k      varchar2(200);
    v_con_z  boolean := false;          -- el terminal-dia en curso tiene Z vigente
    v_local  number := nvl(p_local, 0);
    v_term   number := nvl(p_terminal, 0);
  begin
    if p_fecha_ini is null or p_fecha_fin is null then
      raise_application_error(-20005,
        'PKG_F8_EXPORTA_MASIVA_YZ_SFCL: falta la fecha de inicio o la fecha de fin');
    end if;
    if trunc(p_fecha_fin) < trunc(p_fecha_ini) then
      raise_application_error(-20004,
        'PKG_F8_EXPORTA_MASIVA_YZ_SFCL: la fecha fin no puede ser anterior a la fecha inicio');
    end if;

    v_encab := fn_encabezado;
    if v_encab is null then
      raise_application_error(-20002,
        'PKG_F8_EXPORTA_MASIVA_YZ_SFCL: no se pudo leer el encabezado de Tottus');
    end if;
    -- fn_z_armada supone las 11 columnas de identificacion al comienzo
    if upper(substr(v_encab, 1, length(c_id))) <> c_id then
      raise_application_error(-20003,
        'PKG_F8_EXPORTA_MASIVA_YZ_SFCL: el encabezado de Tottus no empieza con ' || c_id);
    end if;

    -- Una expresion por columna del encabezado, unidas con ;
    v_resto := v_encab;
    loop
      v_pos := instr(v_resto, ';');
      if v_pos = 0 then
        v_col   := v_resto;
        v_resto := null;
      else
        v_col   := substr(v_resto, 1, v_pos - 1);
        v_resto := substr(v_resto, v_pos + 1);
      end if;
      if v_sel is null then
        v_sel := fn_expr(v_col);
      else
        v_sel := v_sel || q'[ || ';' || ]' || fn_expr(v_col);
      end if;
      exit when v_resto is null;
    end loop;

    -- Binds posicionales: cada marca recibe su propio valor (:3 y :4 son el
    -- mismo local, :5 y :6 el mismo terminal, :7 y :8 el mismo grupo)
    v_sql :=
      'select ' || v_sel || q'[
         from VTA_SFCLLIBVTA l, VTA_SFCLZZZ z
        where l.vta_fecha_venta between :1 and :2
          and (:3 = 0 or l.vta_local = :4)
          and (:5 = 0 or l.vta_terminal = :6)
          and (:7 is null
               or l.vta_local in (select c.vta_cod_local
                                    from VTA_SFCLLOCALES c
                                   where c.vta_grupo = :8))
          and l.vta_tiporeg in ('F8', 'Y')
          and l.vta_estado = 'A'
          and z.rec_techkey (+) = l.vta_techkey
        order by l.vta_fecha_venta, l.vta_local, l.vta_terminal,
                 decode(l.vta_tiporeg, 'F8', 0, 1), l.vta_secuencia]';

    -- Por terminal-dia llega primero la Z (si existe) y despues las Y. Si la
    -- primera linea del terminal-dia es una Y, no hay Z: se guardan sus Y y
    -- al cambiar de terminal-dia se emite la Z armada y despues las Y.
    open v_cur for v_sql
      using trunc(p_fecha_ini), trunc(p_fecha_fin),
            v_local, v_local, v_term, v_term, p_grupo, p_grupo;
    loop
      fetch v_cur into v_linea;
      exit when v_cur%notfound;
      v_k := fn_clave(v_linea);
      if v_clave is null or v_k <> v_clave then
        if v_nbuf > 0 then
          pipe row (fn_z_armada(v_buf, v_nbuf));
          for i in 1 .. v_nbuf loop
            pipe row (v_buf(i));
          end loop;
          v_buf.delete;
          v_nbuf := 0;
        end if;
        v_clave := v_k;
        v_con_z := (fn_campo(v_linea, 10) = 'Z');
      end if;
      if v_con_z then
        pipe row (v_linea);
      else
        v_nbuf := v_nbuf + 1;
        v_buf(v_nbuf) := v_linea;
      end if;
    end loop;
    close v_cur;
    if v_nbuf > 0 then
      pipe row (fn_z_armada(v_buf, v_nbuf));
      for i in 1 .. v_nbuf loop
        pipe row (v_buf(i));
      end loop;
    end if;
    return;
  exception
    when e_no_data_needed then
      if v_cur%isopen then
        close v_cur;
      end if;
      return;
    when others then
      if v_cur%isopen then
        close v_cur;
      end if;
      raise;
  end fn_lineas;

end PKG_F8_EXPORTA_MASIVA_YZ_SFCL;
/
