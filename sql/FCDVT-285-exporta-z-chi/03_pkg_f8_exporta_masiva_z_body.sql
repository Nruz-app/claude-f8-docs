-- =====================================================================
-- FCDVT-285 - Paso 03
-- Cuerpo de PKG_F8_EXPORTA_MASIVA_Z   (Oracle 10.2)
-- FALABELLA CHILE (CHI): tablas sin prefijo (VTA_LIBVTA, VTA_ZZZ, ...).
-- xintec-nruz 30-11-2026
--
-- Boton "Exportar" de Form176: las Z grabadas de un rango de fechas,
-- local (0 = todos) y terminal (0 = todos), con el formato del CSV de
-- carga de Form174 (ver la spec, 02). Solo lectura.
--
-- Copia de PKG_F8_EXPORTA_MASIVA_YZ_SFCL (docs/sql/FCDVT-287-exporta-yz-sfcl/03, Tottus
-- Chile). Diferencias:
--   - tablas VTA_LIBVTA, VTA_ZZZ y VTA_LOCALES (sin prefijo);
--   - encabezado de Chile (PKG_F8_CARGA_MASIVA_Z.c_encabezado, 93
--     columnas: 9 de identificacion + 84 conceptos);
--   - identificacion sin NRO_Y ni TIPO (9 columnas); TIPO_CARGA = INGRESAR;
--   - solo tiporeg = 'F8' (Z): no hay Y ni Z armada;
--   - montos truncados a entero, sin separador de miles (la plantilla de
--     Chile solo acepta ^-?[0-9]{1,15}$).
-- El select se arma con SQL dinamico porque las columnas salen del
-- encabezado de la plantilla: cada columna de montos se valida contra
-- user_tab_columns de VTA_LIBVTA y VTA_ZZZ antes de concatenarla; un
-- nombre que no exista en ninguna de las dos da ORA-20006 (en vez de salir
-- como 0 en silencio). Los filtros van como binds.
-- Mapeo de identificacion: inverso de
-- PKG_F8_GRABA_MASIVA_Z.pr_ins_libvta / pr_ins_zzz
-- (docs/sql/FCDVT-1-carga-masiva-z-chi/04c_pkg_f8_graba_masiva_z_body.sql).
-- Solo filas vigentes (vta_estado = 'A'), como el resto del F8.
-- =====================================================================

create or replace package body PKG_F8_EXPORTA_MASIVA_Z as

  c_libvta constant varchar2(30) := 'VTA_LIBVTA';
  c_zzz    constant varchar2(30) := 'VTA_ZZZ';

  -- ORA-06548 (el SELECT dejo de pedir filas). NO_DATA_NEEDED es predefinida
  -- recien en 11g; en 10.2 se declara aqui para no depender de STANDARD.
  e_no_data_needed exception;
  pragma exception_init(e_no_data_needed, -6548);

  -- Identificacion del CSV de Chile (9 columnas, sin NRO_Y ni TIPO)
  c_id   constant varchar2(200) :=
    'FECHA;LOCAL;TERMINAL;HORA;SECUENCIA;NUM_BOLETA;VENDEDOR;CONT_REPOSICION;TIPO_CARGA';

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
  -- trunc: la plantilla de Chile solo acepta ^-?[0-9]{1,15}$.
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
    elsif v_col = 'TIPO_CARGA' then
      return q'['INGRESAR']';
    end if;

    -- Montos: VTA_* primero en libvta; el resto primero en zzz
    if v_col is null or length(v_col) > 30 then
      raise_application_error(-20006,
        'PKG_F8_EXPORTA_MASIVA_Z: el encabezado tiene la columna "' ||
        p_col || '" que no existe en ' || c_libvta || ' ni en ' || c_zzz);
    elsif v_col like 'VTA\_%' escape '\' and fn_existe_col(c_libvta, v_col) then
      return fn_num('l.' || v_col);
    elsif fn_existe_col(c_zzz, v_col) then
      return fn_num('z.' || v_col);
    elsif fn_existe_col(c_libvta, v_col) then
      return fn_num('l.' || v_col);
    end if;
    raise_application_error(-20006,
      'PKG_F8_EXPORTA_MASIVA_Z: el encabezado tiene la columna "' ||
      p_col || '" que no existe en ' || c_libvta || ' ni en ' || c_zzz);
  end fn_expr;

  -- ------------------------------------------------------------------
  -- Encabezado del CSV de carga de Chile
  -- ------------------------------------------------------------------
  function fn_encabezado return varchar2 is
  begin
    return PKG_F8_CARGA_MASIVA_Z.c_encabezado;
  end fn_encabezado;

  -- ------------------------------------------------------------------
  -- Lineas de las Z de los filtros de Form176 (formato del CSV)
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
    v_local  number := nvl(p_local, 0);
    v_term   number := nvl(p_terminal, 0);
  begin
    if p_fecha_ini is null or p_fecha_fin is null then
      raise_application_error(-20005,
        'PKG_F8_EXPORTA_MASIVA_Z: falta la fecha de inicio o la fecha de fin');
    end if;
    if trunc(p_fecha_fin) < trunc(p_fecha_ini) then
      raise_application_error(-20004,
        'PKG_F8_EXPORTA_MASIVA_Z: la fecha fin no puede ser anterior a la fecha inicio');
    end if;

    v_encab := fn_encabezado;
    if v_encab is null then
      raise_application_error(-20002,
        'PKG_F8_EXPORTA_MASIVA_Z: no se pudo leer el encabezado de Chile');
    end if;
    -- el encabezado debe empezar con las 9 columnas de identificacion
    if upper(substr(v_encab, 1, length(c_id))) <> c_id then
      raise_application_error(-20003,
        'PKG_F8_EXPORTA_MASIVA_Z: el encabezado de Chile no empieza con ' || c_id);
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
         from VTA_LIBVTA l, VTA_ZZZ z
        where l.vta_fecha_venta between :1 and :2
          and (:3 = 0 or l.vta_local = :4)
          and (:5 = 0 or l.vta_terminal = :6)
          and (:7 is null
               or l.vta_local in (select c.vta_cod_local
                                    from VTA_LOCALES c
                                   where c.vta_grupo = :8))
          and l.vta_tiporeg = 'F8'
          and l.vta_estado = 'A'
          and z.rec_techkey (+) = l.vta_techkey
        order by l.vta_fecha_venta, l.vta_local, l.vta_terminal]';

    open v_cur for v_sql
      using trunc(p_fecha_ini), trunc(p_fecha_fin),
            v_local, v_local, v_term, v_term, p_grupo, p_grupo;
    loop
      fetch v_cur into v_linea;
      exit when v_cur%notfound;
      pipe row (v_linea);
    end loop;
    close v_cur;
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

end PKG_F8_EXPORTA_MASIVA_Z;
/
