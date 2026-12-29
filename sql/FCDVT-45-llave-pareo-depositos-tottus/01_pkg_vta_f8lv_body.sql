-- ============================================================================
-- FCDVT-45 - Paso 01: PACKAGE BODY PKG_VTA_F8LV (Tottus Chile, SFCL)
-- Cambio : proc_pareobancorecauda, pareo automatico banco - recuento (HU-12):
--          llave 1 = fecha, sucursal, monto, tipo y 4 digitos del deposito;
--          llave 2 = lo mismo con la fecha a +/- 2 dias, sobre lo pendiente.
--          Una coincidencia duplicada no se parea. Devuelve la cantidad por llave.
--          Va entre '-- INI xintec-nruz 29-12-2026 FCDVT-45' y '-- FIN ...';
--          el procedimiento anterior queda comentado. La spec y los demas
--          procedimientos no cambian.
-- Exe    : Form85.FuncDatoPareo (:200). El exe no cambia.
-- Fuente : body de INTRANETDE (clon docs/ddl/desa_2026-10-26). Usarlo SOLO si
--          00_prechecks Q1 dice IGUAL AL CLON; si no, aplicar 01_parche_pareo.diff.
-- OJO LOGIN: este package tambien valida el login de F8 (proc_cmp_acceso). Si
--          queda INVALID nadie entra a F8: instalar fuera de horario.
-- OJO CODIFICACION: este archivo va en ISO-8859-1, NO en ASCII, a proposito:
--          prc_vta_users_lectura usa una columna con tilde. Ejecutar con
--          NLS_LANG=AMERICAN_AMERICA.WE8ISO8859P1 en SQL*Plus; en DBeaver,
--          abrirlo con codificacion ISO-8859-1.
-- Antes  : 00b_respaldo_body.sql (respaldo del body vigente = rollback real).
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

CREATE OR REPLACE package body PKG_VTA_F8LV is

  /*---------------------------------------------------------------------------------------*/
  /* Objetivo       : Lee tabla Usuarios segun pais                                        */
  /* Param. Input   : ipais         --> Pais de selección                                  */
  /* Retorno Output : data retorno query (ref_cursor)                                      */
  /* Autor          : Alejandro Sotelo                                                     */
  /*---------------------------------------------------------------------------------------*/
  procedure PRO_VTA_LeeUsrPais(ipais       in varchar2,
                               indpais     in varchar2,
                               temp_cursor out types.ref_cursor) is
    /* variables locales*/
    miSQL1 varchar2(4096);
  
    /* Armo query seún parametro de entrada*/
  begin
  
    miSQL1 := 'select U.VTA_USLOCAL,U.VTA_LOGINNAME,U.VTA_PASSWORD, U.VTA_PERFIL,  ';
    miSQL1 := miSQL1 || 'U.VTA_CPERFIL_LV,U.VTA_USLOCAL,U.VTA_LOCALIZ  ';
    miSQL1 := miSQL1 || 'from  vta_users u ';
    miSQL1 := miSQL1 || 'where U.VTA_PERFIL <> ''A''';
    miSQL1 := miSQL1 || ' and VTA_PERFIL <> ''S''';
  
    if indpais <> 'S' then
      miSQL1 := miSQL1 || ' AND VTA_PERFIL = ''' || indpais || '''';
    else
      miSQL1 := miSQL1 ||
                ' and VTA_PERFIL <> ''CHI'' and VTA_PERFIL <> ''ARG''';
      miSQL1 := miSQL1 || ' and VTA_PERFIL <> ''PER''';
    end if;
    if iPais <> '1' then
      miSQL1 := miSQL1 || ' and u.vta_localiz = ''' || ipais || '''';
    end if;
  
    miSQL1 := miSQL1 || ' order by u.vta_localiz ,u.vta_loginname ';
    OPEN temp_cursor FOR miSQL1;
    -- SELECT miSQL1 FROM DUAL ;
  
  end;

  /*--- Fin PRO_VTA_LeeUsrPais ------------------------------------------------------------*/

  /*---------------------------------------------------------------------------------------*/
  /* Objetivo       : Devuekve glosa local segun cod in gresado, dicrima por pais          */
  /* Param. Input   : ilocal        --> Cod. Local                                         */
  /* Param. Input   : ipais         --> Pais de selección                                  */
  /* Retorno Output : data retorno query (ref_cursor)                                      */
  /* Autor          : Alejandro Sotelo                                                     */
  /*---------------------------------------------------------------------------------------*/
  procedure PRO_VTA_AliasLocal(ilocal      in Number,
                               ipais       in varchar2,
                               temp_cursor out types.ref_cursor) is
    /* variables locales*/
    miSQL varchar2(4096);
    /* Armo query seún parametro de entrada*/
  begin
  
    if ipais <> 'CHI' then
      miSQL := 'select vta_Alias From vta_' || ipais || 'locales ';
      miSQL := miSQL || ' Where vta_cod_local = ' || ilocal;
    else
      miSQL := 'select vta_Alias From vta_locales ';
      miSQL := miSQL || ' Where vta_cod_local = ' || ilocal;
    end if;
  
    OPEN temp_cursor FOR miSQL;
  end;
  /*--- Fin PRO_VTA_AliasLocal ------------------------------------------------------------*/

  /*---------------------------------------------------------------------------------------*/
  /* Objetivo       : Verifica si existe usuario                                           */
  /* Param. Input   : ilocal        --> login usuario                                      */
  /* Retorno Output : data retorno query (ref_cursor)                                      */
  /* Autor          : Alejandro Sotelo                                                     */
  /*---------------------------------------------------------------------------------------*/
  procedure PRO_VTA_ValidaUSR(iLogin      in varchar2,
                              temp_cursor out types.ref_cursor) is
    /* variables locales*/
    ncont number;
    /* Armo query seún parametro de entrada*/
  begin
  
    select count(*)
      into ncont
      from vta_users t
     where t.vta_loginname = iLogin;
  
    OPEN temp_cursor FOR
      select ncont from dual;
  
  end;
  procedure PRO_VTA_ValidaUSRnew(iLogin      in varchar2,
                           iper_F8     in varchar2,
                           ipass       in varchar2,
                           iper_lv     in number,
                           ipais       in varchar2,
                              temp_cursor out types.ref_cursor) is
    /* variables locales*/
    ncont number;
    /* Armo query seún parametro de entrada*/
  begin
  
    select count(*)
      into ncont
      from vta_users t
     where t.vta_loginname = iLogin
        and vta_perfil      = iper_F8
       and vta_cperfil_lv  = iper_lv
       and vta_localiz     = ipais;
  
    OPEN temp_cursor FOR
      select ncont from dual;
  
  end;
  /*--- Fin PRO_VTA_Validaocal ------------------------------------------------------------*/

  /*---------------------------------------------------------------------------------------*/
  /* Objetivo       : Devuelve locales segun un país                                       */
  /* Param. Input   : ipais         --> Pais en consulta                                   */
  /* Retorno Output : data retorno query (ref_cursor)                                      */
  /* Autor          : Alejandro Sotelo                                                     */
  /*---------------------------------------------------------------------------------------*/
  procedure PRO_VTA_LlenaLocal(ipais       in varchar2,
                               temp_cursor out types.ref_cursor) is
    /* variables locales*/
    /* Armo query seún parametro de entrada*/
    miSQL varchar2(4096);
  
  begin
  
    miSQL := ' ';
    miSQL := miSQL || '  select vta_cod_local, vta_Alias ';
    miSQL := miSQL || '   From vta_' || ipais || 'locales ';
    miSQL := miSQL || '   where  vta_estado_local = ' || '''V''';
    miSQL := miSQL || '   order by vta_Alias ';
    OPEN temp_cursor FOR miSQL;
    /*
      if ipais = 'ARG' then
        OPEN temp_cursor FOR      
             select vta_cod_local, vta_Alias 
             From vta_ARGlocales 
             where  vta_estado_local =  'V'
             order by vta_Alias;
      elsif ipais = 'PER' then
        OPEN temp_cursor FOR   
             select vta_cod_local, vta_Alias 
             From vta_PERlocales
             where  vta_estado_local =   'V' 
             order by vta_Alias;
      elsif ipais = 'CHI' then
        OPEN temp_cursor FOR   
             select vta_cod_local, vta_Alias From vta_locales
             where  vta_estado_local =   'V'
             order by vta_Alias;
      end if; 
              
    */
  end;
  /*--- Fin PRO_VTA_Validaocal ------------------------------------------------------------*/

  /*---------------------------------------------------------------------------------------*/
  /* Objetivo       : Actualiza/Inserta Usuarios                                           */
  /* Retorno Output : 0 = exitoso || 1 = no exitoso                                        */
  /* Autor          : Alejandro Sotelo                                                     */
  /*---------------------------------------------------------------------------------------*/
  procedure PRO_VTA_ManUSRnew(ilogin      in varchar2,
                           iper_F8     in varchar2,
                           ilocal      in number,
                           ipass       in varchar2,
                           iper_lv     in number,
                           ipais       in varchar2,
                           iaccion     in number,
                           temp_cursor out types.ref_cursor) IS
  
  BEGIN
  ---VTA_LOGINNAME, VTA_PERFIL, VTA_CPERFIL_LV, VTA_LOCALIZ
    if iaccion = 1 then
      insert into vta_users
        (vta_loginname,
         vta_alias,
         vta_perfil,
         vta_uslocal,
         vta_tienda,
         vta_password,
         vta_cperfil_lv,
         vta_localiz)
      Values
        (ilogin, ilogin, iper_F8, ilocal, ilocal, ipass, iper_lv, ipais);
    elsif iaccion = 2 then
      Update vta_users
         Set vta_uslocal    = ilocal,
             vta_tienda     = ilocal,
             vta_password   = ipass
            
            
       where vta_loginname = ilogin 
       and vta_perfil      = iper_F8
       and vta_cperfil_lv  = iper_lv
       and vta_localiz     = ipais;
       
    elsif iaccion = 3 then
      Delete VTA_USERS 
      WHERE vta_loginname = ilogin
       and vta_perfil      = iper_F8
       and vta_cperfil_lv  = iper_lv
       and vta_localiz     = ipais;
    end if;
  
    OPEN temp_cursor FOR
      select 0 from dual;
    commit;
    return;
  
  EXCEPTION
    WHEN OTHERS THEN
      OPEN temp_cursor FOR
        select 1 from dual;
      rollback;
  END;
  procedure PRO_VTA_ManUSR(ilogin      in varchar2,
                           iper_F8     in varchar2,
                           ilocal      in number,
                           ipass       in varchar2,
                           iper_lv     in number,
                           ipais       in varchar2,
                           iaccion     in number,
                           temp_cursor out types.ref_cursor) IS
  
  BEGIN
  ---VTA_LOGINNAME, VTA_PERFIL, VTA_CPERFIL_LV, VTA_LOCALIZ
    if iaccion = 1 then
      insert into vta_users
        (vta_loginname,
         vta_alias,
         vta_perfil,
         vta_uslocal,
         vta_tienda,
         vta_password,
         vta_cperfil_lv,
         vta_localiz)
      Values
        (ilogin, ilogin, iper_F8, ilocal, ilocal, ipass, iper_lv, ipais);
    elsif iaccion = 2 then
      Update vta_users
         Set vta_perfil     = iper_F8,
             vta_uslocal    = ilocal,
             vta_tienda     = ilocal,
             vta_password   = ipass,
             vta_cperfil_lv = iper_lv,
             vta_localiz    = ipais
       where vta_loginname = ilogin;
    elsif iaccion = 3 then
      Delete VTA_USERS WHERE vta_loginname = ilogin;
    end if;
  
    OPEN temp_cursor FOR
      select 0 from dual;
    commit;
    return;
  
  EXCEPTION
    WHEN OTHERS THEN
      OPEN temp_cursor FOR
        select 1 from dual;
      rollback;
  END;
  /*--- Fin PRO_VTA_ManUSR ----------------------------------------------------------------*/

procedure prc_vta_users_lectura(ipais       in varchar2,
                                  iperfil     in varchar2,
                                  temp_cursor out types.ref_cursor) is
  
    miSQL1    varchar2(4096);
    perfilADM varchar2(5);
    Tpais     varchar2(5);
   
  begin
  
    Tpais := ipais;
    
     
    if ipais = 'CHI' then
      Tpais := '';
    end if;
    /*
    else
       Tpais:=ipais;
    end if;
    */
    if iperfil = '99' or iperfil = 'S' then
      Tpais := '';
    end if;
  
    miSQL1 := ' select U.VTA_USLOCAL  ';
    miSQL1 := miSQL1 || '  ,u.VTA_LOGINNAME ';
    miSQL1 := miSQL1 || '  ,u.VTA_PASSWORD';
    miSQL1 := miSQL1 || '  ,u.VTA_PERFIL';
    miSQL1 := miSQL1 || '  ,nvl((select  t.per_descripción  from  vta_' ||
              Tpais ||
              'perfiles t where u.VTA_PERFIL =  to_char(t.per_codigo)) ,''desconocido '')  as per_descripción ';
    miSQL1 := miSQL1 || '  ,(select  p.per_descripción  from  vta_' ||
              Tpais ||
              'perfiles p where u.VTA_CPERFIL_LV =  to_char(p.per_codigo)) as per_descripción_LV';
    miSQL1 := miSQL1 || '  ,u.VTA_CPERFIL_LV ';
    miSQL1 := miSQL1 || '  ,u.VTA_USLOCAL    ';
    miSQL1 := miSQL1 || '  ,(select l.vta_alias from vta_' || Tpais ||
              'locales l  where  l.vta_cod_local =   u.VTA_USLOCAL ) as per_des_local';
    miSQL1 := miSQL1 || '  ,u.VTA_LOCALIZ    ';
    if ipais = 'CHI' then
       miSQL1 := miSQL1 || '  ,( select v.a_nombres || '' '' || v.a_apepaterno || '' '' || v.a_apematerno   from vis_adm_personas  v where v.c_rutpersona =u.vta_loginname  )';
    else 
       miSQL1 := miSQL1 || '  , '' '' as nombre';
    end if;
    miSQL1 := miSQL1 || ' from  vta_users u  ';
    miSQL1 := miSQL1 || ' where u.VTA_PERFIL <> ''A''';
    miSQL1 := miSQL1 || '  and u.VTA_PERFIL <> ''S''';
    
    if iperfil = '99' or iperfil = 'S' then
      miSQL1 := miSQL1 || ' AND  u.VTA_PERFIL =    ''' || perfilADM || '''';
    else
      miSQL1 := miSQL1 || ' and  u.vta_localiz = ''' || ipais || '''';
    end if;
    miSQL1 := miSQL1 || ' order by u.vta_localiz ,u.vta_loginname ';
  
    OPEN temp_cursor FOR miSQL1;
  
  end;

procedure prc_vta_users_lecturanew(ipais       in varchar2,
                                  iperfil     in varchar2,
                                  temp_cursor out types.ref_cursor) is
  
    miSQL1    varchar2(4096);
    perfilADM varchar2(5);
    Tpais     varchar2(5);
  begin
  
    Tpais := ipais;
  
    if ipais = 'CHI' then
      Tpais := '';
    end if;
    /*
    else
       Tpais:=ipais;
    end if;
    */
    if iperfil = '99' or iperfil = 'S' then
      Tpais := '';
    end if;
  
    miSQL1 := ' select U.VTA_USLOCAL  ';
    miSQL1 := miSQL1 || '  ,u.VTA_LOGINNAME ';
    miSQL1 := miSQL1 || '  ,u.VTA_PASSWORD';
    miSQL1 := miSQL1 || '  ,u.VTA_PERFIL';
    miSQL1 := miSQL1 || '  ,nvl((select  t.per_descripción  from  vta_' ||
              Tpais ||
              'perfiles t where u.VTA_PERFIL =  to_char(t.per_codigo)) ,''desconocido '')  as per_descripción ';
    miSQL1 := miSQL1 || '  ,(select  p.per_descripción  from  vta_' ||
              Tpais ||
              'perfiles p where u.VTA_CPERFIL_LV =  to_char(p.per_codigo)) as per_descripción_LV';
    miSQL1 := miSQL1 || '  ,u.VTA_CPERFIL_LV ';
    miSQL1 := miSQL1 || '  ,u.VTA_USLOCAL    ';
    miSQL1 := miSQL1 || '  ,(select l.vta_alias from vta_' || Tpais ||
              'locales l  where  l.vta_cod_local =   u.VTA_USLOCAL ) as per_des_local';
    miSQL1 := miSQL1 || '  ,u.VTA_LOCALIZ    ';
    
    miSQL1 := miSQL1 || '  ,( select v.a_nombres || '' '' || v.a_apepaterno || '' '' || v.a_apematerno   from vis_adm_personas  v where v.c_rutpersona =u.vta_loginname  )';
    
    miSQL1 := miSQL1 || ' from  vta_users u  ';
    miSQL1 := miSQL1 || ' where u.VTA_PERFIL <> ''A''';
    miSQL1 := miSQL1 || '  and u.VTA_PERFIL <> ''S''';
    
    if iperfil = '99' or iperfil = 'S' then
      miSQL1 := miSQL1 || ' AND  u.VTA_PERFIL =    ''' || perfilADM || '''';
    else
      miSQL1 := miSQL1 || ' and  u.vta_localiz = ''' || ipais || '''';
    end if;
    miSQL1 := miSQL1 || ' order by u.vta_localiz ,u.vta_loginname ';
  
    OPEN temp_cursor FOR miSQL1;
   -- select miSQL1 from dual;
  
  end;  
procedure proc_actualiza_tarjetaf8(techkey     in number,
                                     temp_cursor out types.ref_cursor) is
  
    fecha_venta date;
    nlocal      number;
    nterminal   number;
    numero_reg  number;
    secuencia   number;
    mtransbank  number;
    maexpress   number;
    respuesta   varchar(258);
  begin
    begin
      select /*+  index(l IND_VTA_LIBVTA_ALT_07)*/
       l.vta_fecha_venta,
       l.vta_local,
       l.vta_terminal,
       l.vta_secuencia,
       nvl(z.rec_mtransbank, 0),
       nvl(z.rec_maexpress, 0)
        into fecha_venta,
             nlocal,
             nterminal,
             secuencia,
             mtransbank,
             maexpress
        From vta_libvta l, vta_zzz z
       where l.vta_techkey = z.rec_techkey
         and l.vta_techkey = techkey
         and l.vta_tiporeg = 'F8'
         and l.vta_estado = 'A'
         and rownum = 1;
    EXCEPTION
      When NO_DATA_FOUND Then
        numero_reg := -1;
    end;
    begin
      select nvl(count(*), 0)
        into numero_reg
        from vta_tarj t
       where t.vta_fecha = fecha_venta
         and t.vta_cod_tarj = 2
         and t.vta_local = nlocal
         and t.vta_terminal = nterminal;
    EXCEPTION
      When NO_DATA_FOUND Then
        numero_reg := -1;
    end;
    if mtransbank <> 0 then
      if numero_reg >= 0 then
        ---                      insert into vta_tarj t (VTA_COD_TARJ, VTA_FECHA,VTA_LOCAL, VTA_TERMINAL, VTA_MONTO_Z, VTA_MONTO_INF, VTA_TRANS)                      values (cod_tarj,fecha_venta, nlocal,  nterminal, mtransbank,mtransbank,1);
        if secuencia = 99 then
          update vta_tarj t
             set t.VTA_MONTO_Z = 0, t.VTA_MONTO_INF = 0, t.VTA_TRANS = 2
           where t.vta_fecha = fecha_venta
             and t.vta_cod_tarj = 2
             and t.vta_local = nlocal
             and t.vta_terminal = nterminal;
        else
          update vta_tarj t
             set t.VTA_MONTO_Z   = (t.VTA_MONTO_Z - mtransbank),
                 t.VTA_MONTO_INF = (t.VTA_MONTO_INF - mtransbank),
                 t.VTA_TRANS     = 2
           where t.vta_fecha = fecha_venta
             and t.vta_cod_tarj = 2
             and t.vta_local = nlocal
             and t.vta_terminal = nterminal;
        end if;
      end if;
    end if;
    if maexpress <> 0 then
      begin
        select nvl(count(*), 0)
          into numero_reg
          from vta_tarj t
         where t.vta_fecha = fecha_venta
           and t.vta_cod_tarj = 1
           and t.vta_local = nlocal
           and t.vta_terminal = nterminal;
      EXCEPTION
        When NO_DATA_FOUND Then
          numero_reg := -1;
      end;
      if numero_reg >= 0 then
        ----                    insert into vta_tarj t (VTA_COD_TARJ, VTA_FECHA,VTA_LOCAL, VTA_TERMINAL, VTA_MONTO_Z, VTA_MONTO_INF, VTA_TRANS)           values (1,fecha_venta, nlocal,  nterminal, monto,monto,1);---
        if secuencia = 99 then
          update vta_tarj t
             set t.VTA_MONTO_Z = 0, t.VTA_MONTO_INF = 0, t.VTA_TRANS = 0
           where t.vta_fecha = fecha_venta
             and t.vta_cod_tarj = 1
             and t.vta_local = nlocal
             and t.vta_terminal = nterminal;
        else
          update vta_tarj t
             set t.VTA_MONTO_Z   = t.VTA_MONTO_Z - maexpress,
                 t.VTA_MONTO_INF = t.VTA_MONTO_INF - maexpress,
                 t.VTA_TRANS     = 1
           where t.vta_fecha = fecha_venta
             and t.vta_cod_tarj = 1
             and t.vta_local = nlocal
             and t.vta_terminal = nterminal;
        end if;
      
      end if;
    end if;
  
    commit;
    respuesta := 'OK';
    OPEN temp_cursor FOR
      select respuesta from dual;
  EXCEPTION
    WHEN OTHERS THEN
      rollback;
      respuesta := 'OK' || ' ' || sqlerrm;
      OPEN temp_cursor FOR
        select respuesta from dual;
  end;

procedure proc_actsuma_tarjetaf8(techkey     in number,
                                   temp_cursor out types.ref_cursor) is
    fecha_venta date;
    nlocal      number;
    nterminal   number;
    numero_reg  number;
    secuencia   number;
    mtransbank  number;
    maexpress   number;
    respuesta   varchar(258);
  begin
    begin
      select /*+  index(l IND_VTA_LIBVTA_ALT_07)*/
       l.vta_fecha_venta,
       l.vta_local,
       l.vta_terminal,
       l.vta_secuencia,
       nvl(z.rec_mtransbank, 0),
       nvl(z.rec_maexpress, 0)
        into fecha_venta,
             nlocal,
             nterminal,
             secuencia,
             mtransbank,
             maexpress
        From vta_libvta l, vta_zzz z
       where l.vta_techkey = z.rec_techkey
         and l.vta_techkey = techkey
         and l.vta_tiporeg = 'F8'
         and l.vta_estado = 'A'
         and rownum = 1;
    EXCEPTION
      When NO_DATA_FOUND Then
        numero_reg := -1;
    end;
    begin
      select nvl(count(*), 0)
        into numero_reg
        from vta_tarj t
       where t.vta_fecha = fecha_venta
         and t.vta_cod_tarj = 2
         and t.vta_local = nlocal
         and t.vta_terminal = nterminal;
    EXCEPTION
      When NO_DATA_FOUND Then
        numero_reg := -1;
    end;
    if mtransbank <> 0 then
      if numero_reg >= 0 then
        if secuencia = 99 then
          update vta_tarj t
             set t.VTA_MONTO_Z   = mtransbank,
                 t.VTA_MONTO_INF = mtransbank,
                 t.VTA_TRANS     = 2
           where t.vta_fecha = fecha_venta
             and t.vta_cod_tarj = 2
             and t.vta_local = nlocal
             and t.vta_terminal = nterminal;
        else
          update vta_tarj t
             set t.VTA_MONTO_Z   = (t.VTA_MONTO_Z + mtransbank),
                 t.VTA_MONTO_INF = (t.VTA_MONTO_INF + mtransbank),
                 t.VTA_TRANS     = 2
           where t.vta_fecha = fecha_venta
             and t.vta_cod_tarj = 2
             and t.vta_local = nlocal
             and t.vta_terminal = nterminal;
        end if;
      else
        insert into vta_tarj
          (VTA_COD_TARJ,
           VTA_FECHA,
           VTA_LOCAL,
           VTA_TERMINAL,
           VTA_MONTO_Z,
           VTA_MONTO_INF,
           VTA_TRANS)
        values
          (2, fecha_venta, nlocal, nterminal, mtransbank, mtransbank, 2);
      end if;
    end if;
    if maexpress <> 0 then
      begin
        select nvl(count(*), 0)
          into numero_reg
          from vta_tarj t
         where t.vta_fecha = fecha_venta
           and t.vta_cod_tarj = 1
           and t.vta_local = nlocal
           and t.vta_terminal = nterminal;
      EXCEPTION
        When NO_DATA_FOUND Then
          numero_reg := -1;
      end;
      if numero_reg >= 0 then
        if secuencia = 99 then
          update vta_tarj t
             set t.VTA_MONTO_Z   = maexpress,
                 t.VTA_MONTO_INF = maexpress,
                 t.VTA_TRANS     = 1
           where t.vta_fecha = fecha_venta
             and t.vta_cod_tarj = 1
             and t.vta_local = nlocal
             and t.vta_terminal = nterminal;
        else
          update vta_tarj t
             set t.VTA_MONTO_Z   = t.VTA_MONTO_Z + maexpress,
                 t.VTA_MONTO_INF = t.VTA_MONTO_INF + maexpress,
                 t.VTA_TRANS     = 1
           where t.vta_fecha = fecha_venta
             and t.vta_cod_tarj = 1
             and t.vta_local = nlocal
             and t.vta_terminal = nterminal;
        end if;
      else
        insert into vta_tarj
          (VTA_COD_TARJ,
           VTA_FECHA,
           VTA_LOCAL,
           VTA_TERMINAL,
           VTA_MONTO_Z,
           VTA_MONTO_INF,
           VTA_TRANS)
        values
          (1, fecha_venta, nlocal, nterminal, maexpress, maexpress, 1);
      end if;
    end if;
  
    commit;
    respuesta := 'OK';
    OPEN temp_cursor FOR
      select respuesta from dual;
  EXCEPTION
    WHEN OTHERS THEN
      rollback;
      respuesta := 'OK' || ' ' || sqlerrm;
      OPEN temp_cursor FOR
        select respuesta from dual;
    
  end;

-- INI xintec-nruz 29-12-2026 FCDVT-45: pareo automatico de Tottus Chile por llave 1 (exacta) y llave 2 (+/- 2 dias).
-- Reemplaza las 4 busquedas anteriores (3 o 2 digitos, sin fecha, sin numero, sin comparar el tipo, rownum = 1).
procedure proc_pareobancorecauda(prt_fecha   in varchar,  prt_usuario in varchar2, temp_cursorsal out types.ref_cursor) is

    type t_numeros is table of number index by binary_integer;
    v_banco       t_numeros;
    v_recuento    t_numeros;
    v_fecha       date;
    v_dias        number;
    v_llave1      number := 0;
    v_llave2      number := 0;
    v_duplicados  number := 0;
    xidpareo      number;
    respuesta     varchar2(1000);

    -- Pares deposito - recuento que cumplen la llave y son unicos en los dos
    -- sentidos (n_rec = recuentos del deposito, n_dep = depositos del recuento).
    -- p_dias: 0 = llave 1 (misma fecha), 2 = llave 2 (+/- 2 dias corridos).
    -- El numero de deposito del banco esta en dep_mmontorecargos (numerico, sin
    -- ceros a la izquierda): por eso se rellena antes de tomar los 4 digitos.
    cursor c_pares(p_fecha date, p_dias number) is
      select q.dep_techkey, q.vta_idregistro
        from (select b.dep_techkey,
                     r.vta_idregistro,
                     count(*) over (partition by b.dep_techkey) as n_rec,
                     count(*) over (partition by r.vta_idregistro) as n_dep
                from vta_sfcldepbanco b, vta_sfclrecuentotesor r
               where b.dep_dfechapago <= p_fecha
                 and b.vta_estadopareo = 0
                 and b.dep_mmontorecaud > 0
                 and b.dep_mmontorecargos <> 0
                 and r.vta_estadopareo = 0
                 and r.vta_cestado <= 2
                 and r.vta_idregistro is not null
                 and ltrim(trim(r.vta_cnumdeposito), '0') is not null
                 and r.vta_dfechadeposito >= trunc(b.dep_dfechapago) - p_dias
                 and r.vta_dfechadeposito < trunc(b.dep_dfechapago) + p_dias + 1
                 and r.vta_monto = b.dep_mmontorecaud
                 and ((b.dep_formapago = 'E' and r.vta_ctipopago = 1) or
                      (b.dep_formapago = 'D' and r.vta_ctipopago = 2))
                 and substr('0000' || trim(r.vta_cnumdeposito), -4) =
                     substr('0000' || to_char(abs(b.dep_mmontorecargos)), -4)
                 and exists (select 1
                        from vta_sfclcodprosegur c
                       where c.vta_localsrx = r.vta_clocal
                         and ltrim(trim(c.vta_clientesif), '0') = to_char(b.vta_local))) q
       where q.n_rec = 1
         and q.n_dep = 1
       order by q.dep_techkey;
  begin
    v_fecha := to_date(prt_fecha, 'yyyymmdd');

    -- La llave 1 se resuelve para TODOS los depositos antes de empezar la 2.
    for v_llave in 1 .. 2 loop
      if v_llave = 1 then
        v_dias := 0;
      else
        v_dias := 2;
      end if;

      open c_pares(v_fecha, v_dias);
      fetch c_pares bulk collect into v_banco, v_recuento;
      close c_pares;

      for i in 1 .. v_banco.count loop
        select SEQ_VTA_SFCLPAREO.NEXTVAL into xidpareo from dual;
        savepoint sp_par;

        update vta_sfcldepbanco p
           set p.VTA_ESTADOPAREO      = 2,
               p.VTA_FECHAPAREO       = sysdate,
               p.VTA_IDPAREO          = xidpareo,
               p.vta_idregistro       = v_recuento(i),
               p.VTA_USUARIOPAREO     = prt_usuario,
               p.VTA_DESCRIPCIONPAREO = prt_fecha || '-L' || to_char(v_llave)
         where p.dep_techkey = v_banco(i)
           and p.vta_estadopareo = 0;

        if sql%rowcount = 1 then
          update vta_sfclrecuentotesor r
             set r.VTA_ESTADOPAREO      = 2,
                 r.VTA_FECHAPAREO       = sysdate,
                 r.DEP_TECHKEY          = v_banco(i),
                 r.VTA_IDPAREO          = xidpareo,
                 r.VTA_USUARIOPAREO     = prt_usuario,
                 r.VTA_DESCRIPCIONPAREO = prt_fecha || '-L' || to_char(v_llave),
                 r.vta_cestado          = 3
           where r.vta_idregistro = v_recuento(i)
             and r.vta_estadopareo = 0;
        end if;

        -- Si otro usuario tomo el deposito o el recuento entre medio, no se parea.
        if sql%rowcount = 1 then
          if v_llave = 1 then
            v_llave1 := v_llave1 + 1;
          else
            v_llave2 := v_llave2 + 1;
          end if;
        else
          rollback to sp_par;
        end if;
      end loop;
    end loop;

    -- Depositos que siguen pendientes y si tienen recuento para la llave 2: su
    -- coincidencia esta duplicada (del lado del banco o del recuento).
    select count(*)
      into v_duplicados
      from vta_sfcldepbanco b
     where b.dep_dfechapago <= v_fecha
       and b.vta_estadopareo = 0
       and b.dep_mmontorecaud > 0
       and b.dep_mmontorecargos <> 0
       and exists (select 1
              from vta_sfclrecuentotesor r, vta_sfclcodprosegur c
             where r.vta_estadopareo = 0
               and r.vta_cestado <= 2
               and r.vta_idregistro is not null
               and ltrim(trim(r.vta_cnumdeposito), '0') is not null
               and r.vta_dfechadeposito >= trunc(b.dep_dfechapago) - 2
               and r.vta_dfechadeposito < trunc(b.dep_dfechapago) + 3
               and r.vta_monto = b.dep_mmontorecaud
               and ((b.dep_formapago = 'E' and r.vta_ctipopago = 1) or
                    (b.dep_formapago = 'D' and r.vta_ctipopago = 2))
               and substr('0000' || trim(r.vta_cnumdeposito), -4) =
                   substr('0000' || to_char(abs(b.dep_mmontorecargos)), -4)
               and c.vta_localsrx = r.vta_clocal
               and ltrim(trim(c.vta_clientesif), '0') = to_char(b.vta_local));

    commit;

    -- 3 lineas: es lo que cabe en Form85.Labelresultado.
    respuesta := 'OK proceso terminado, total pareado : ' || to_char(v_llave1 + v_llave2)
              || chr(13) || chr(10)
              || 'Llave 1 (misma fecha) : ' || to_char(v_llave1)
              || '  -  Llave 2 (+/- 2 dias) : ' || to_char(v_llave2)
              || chr(13) || chr(10)
              || 'Pendientes por coincidencia duplicada : ' || to_char(v_duplicados);
    OPEN temp_cursorsal FOR
      select respuesta, v_llave1 + v_llave2 from dual;

  EXCEPTION
    WHEN OTHERS THEN
      respuesta := 'ERROR ' || sqlerrm;
      rollback;
      OPEN temp_cursorsal FOR
        select respuesta, -1 from dual;
  end;
-- antes:
-- procedure proc_pareobancorecauda(prt_fecha   in varchar,  prt_usuario in varchar2, temp_cursorsal out types.ref_cursor) is
--
--     temp_cursor   Types.ref_cursor;
--     xdfechapago   date;
--     xlocal        number;
--     xmmontorecaud number;
--     xidrecuento   number;
--     xidbanco      number;
--     respuesta     varchar2(100);
--     xidpareo      number;
--     xcontador       number;
--     mmontorecargos number;
--   begin
--   xcontador  :=  0 ;
--     OPEN temp_cursor FOR
--       select p.dep_dfechapago,
--              p.vta_local,
--              p.dep_mmontorecaud,
--              CASE WHEN (length( p.dep_mmontorecargos) <  4  )
--              THEN abs( nvl(p.dep_mmontorecargos,0))
--                 ELSE
--               abs(   to_number( substr(p.dep_mmontorecargos,(length( p.dep_mmontorecargos)-3),4)) ) 
--              END   ,             
--              p.dep_techkey
--         from vta_sfcldepbanco p
--        where p.dep_dfechapago <= to_date(prt_fecha, 'yyyymmdd')
--          and p.dep_formapago in ('D', 'E')
--          and p.vta_estadopareo = 0;
--
--     LOOP
--       FETCH temp_cursor
--         INTO xdfechapago, xlocal, xmmontorecaud,mmontorecargos, xidbanco;
--       EXIT WHEN(temp_cursor%NOTFOUND) or(temp_cursor%NOTFOUND is NULL);
--       xidrecuento := -1;
--
--       begin
--         select r.vta_idregistro
--           into xidrecuento
--           from vta_sfclrecuentotesor r , vta_sfclcodprosegur p
--          where r.vta_dfechadeposito = xdfechapago
--            and ( to_number( nvl( substr( lpad(r.vta_cnumdeposito,10,0),(length(lpad(r.vta_cnumdeposito,10,0) )-3),4),'0') )  = mmontorecargos  or
--                  to_number( substr( lpad(r.vta_cnumdeposito,10,0),(length( lpad(r.vta_cnumdeposito,10,0) )-2),3) ) = mmontorecargos or
--                  to_number( substr( lpad(r.vta_cnumdeposito,10,0),(length( lpad(r.vta_cnumdeposito,10,0) )-1),2) ) = mmontorecargos )
--            and r.vta_clocal =  p.vta_localsrx    
--            and p.vta_clientesif  = xlocal
--            and r.vta_monto = xmmontorecaud
--            and r.vta_ctipopago in (1, 2   )
--            and r.vta_cestado <= 2
--            and r.vta_estadopareo = 0
--            and rownum = 1;
--       EXCEPTION
--         When NO_DATA_FOUND Then
--           xidrecuento := -1;
--         WHEN OTHERS THEN
--           xidrecuento := -1;
--
--       end;
--
--        if xidrecuento = -1 then
--
--             begin
--               select r.vta_idregistro
--                 into xidrecuento
--                 from vta_sfclrecuentotesor r , vta_sfclcodprosegur p
--                where   r.vta_clocal =  p.vta_localsrx    and 
--                  ((r.vta_dfechadeposito - xdfechapago ) ) between -2 and 2
--                  and (   to_number(substr( lpad(r.vta_cnumdeposito,10,0),(length( lpad(r.vta_cnumdeposito,10,0) )-3),4) ) = mmontorecargos                  
--                       or  to_number(substr( lpad(r.vta_cnumdeposito,10,0),(length( lpad(r.vta_cnumdeposito,10,0) )-2),3) ) = mmontorecargos        )
--                  and p.vta_clientesif  = xlocal
--                  and r.vta_monto = xmmontorecaud
--                  and r.vta_ctipopago in (1, 2)
--                  and r.vta_cestado <= 2
--                  and r.vta_estadopareo = 0
--                  and rownum = 1;
--             EXCEPTION
--               When NO_DATA_FOUND Then
--                 xidrecuento := -1;
--               WHEN OTHERS THEN
--                 xidrecuento := -1;
--
--             end;
--        end if;
--        if xidrecuento = -1 then
--
--             begin
--               select r.vta_idregistro
--                 into xidrecuento
--                 from vta_sfclrecuentotesor r , vta_sfclcodprosegur p
--                where r.vta_clocal =  p.vta_localsrx and 
--                  (  to_number( substr( lpad(r.vta_cnumdeposito,10,0),(length(lpad(r.vta_cnumdeposito,10,0))-3),4)) = mmontorecargos                       or  to_number( substr( r.vta_cnumdeposito,(length( r.vta_cnumdeposito)-2),3))  =  mmontorecargos                       )
--                   and p.vta_clientesif  = xlocal
--                  and r.vta_monto = xmmontorecaud
--                  and r.vta_ctipopago in (1, 2)
--                  and r.vta_cestado <= 2
--                  and r.vta_estadopareo = 0
--                  and rownum = 1;
--             EXCEPTION
--               When NO_DATA_FOUND Then
--                 xidrecuento := -1;
--               WHEN OTHERS THEN
--                 xidrecuento := -1;
--
--             end;
--        end if;
--
--     if xidrecuento = -1 then
--        begin
--         select r.vta_idregistro
--           into xidrecuento
--           from vta_sfclrecuentotesor r , vta_sfclcodprosegur p
--          where r.vta_dfechadeposito = xdfechapago
--            and r.vta_clocal =  p.vta_localsrx    
--            and p.vta_clientesif  = xlocal
--            and r.vta_monto = xmmontorecaud
--            and r.vta_ctipopago in (1, 2  ,5 )
--            and r.vta_cestado <= 2
--            and r.vta_estadopareo = 0
--            and rownum = 1;
--       EXCEPTION
--         When NO_DATA_FOUND Then
--           xidrecuento := -1;
--         WHEN OTHERS THEN
--           xidrecuento := -1;
--
--       end;
--       end if; 
--
--
--       if xidrecuento <> -1 then
--         begin
--           select SEQ_VTA_SFCLPAREO.NEXTVAL into xidpareo from dual;
--
--           update vta_sfcldepbanco p
--              set p.VTA_ESTADOPAREO      = 2,
--                  p.VTA_FECHAPAREO       = sysdate,
--                  p.VTA_IDPAREO          = xidpareo,
--                  p.vta_idregistro       = xidrecuento,
--                  p.VTA_USUARIOPAREO     = prt_usuario,
--                  p.VTA_DESCRIPCIONPAREO = prt_fecha
--
--            where p.dep_techkey = xidbanco;
--
--           update vta_sfclrecuentotesor r
--              set r.VTA_ESTADOPAREO      = 2,
--                  r.VTA_FECHAPAREO       = sysdate,
--                  r.DEP_TECHKEY          = xidbanco,
--                  r.VTA_IDPAREO          = xidpareo,
--                  r.VTA_USUARIOPAREO     = prt_usuario,
--                  r.VTA_DESCRIPCIONPAREO = prt_fecha,
--                  r.vta_cestado          = 3
--            where r.vta_idregistro = xidrecuento;
--            xcontador:= xcontador+1;
--         end;
--       end if;
--     END LOOP;
--
--     CLOSE temp_cursor;
--
--
--
--     commit;
--     respuesta := 'OK proceso terminado, N° pareado : ' || to_char(xcontador) ;
--     OPEN temp_cursorsal FOR
--       select respuesta , xcontador  from dual;
--
--   EXCEPTION
--     WHEN OTHERS THEN
--       rollback;
--       respuesta := 'ERROR ' || sqlerrm;
--       OPEN temp_cursorsal FOR
--       select respuesta,-1 from dual;
--
--   end;
-- FIN xintec-nruz 29-12-2026 FCDVT-45
  
procedure proc_cmp_acceso(p_rut varchar2,  p_clave varchar2 , temp_cursor out types.ref_cursor) is
 
 
  
 
 
  dum_nombre        varchar2(30);
  C_CODEMPRESA      varchar2(3);
  A_RAZSOCIAL       varchar2(40);
  A_NOMEMPRESA      varchar2(20);
  C_CODCARGO        varchar2(4);
  A_NOMCARGO        varchar2(40);
  C_CODORIGEN       varchar2(3);
  A_ORIGEN          varchar2(80);
  C_CODPAIS         varchar2(2);
  C_TIPODOCU        varchar2(2);
  A_NUMDOCU         varchar2(20);
  A_NUMDV           varchar2(2);
  C_NUMUSER         varchar2(12);
  ucu_detalle_email varchar2(100);
  Estado   varchar2(50);
  cod_empresa varchar2(20);
 
begin 
  cod_empresa:='';
 
 
  dum_nombre   :=' ';
  C_CODEMPRESA    :=' ';
  A_RAZSOCIAL   :=' ';
  A_NOMEMPRESA   :=' ';
  C_CODCARGO    :=' ';
  A_NOMCARGO      :=' ';
  C_CODORIGEN     :=' ';
  A_ORIGEN        :=' ';
  C_CODPAIS        :=' ';
  C_TIPODOCU  :=' ';
  A_NUMDOCU    :=' ';
  A_NUMDV      :=' ';
  C_NUMUSER     :=' ';
  ucu_detalle_email  :=' ';
 

      PROC_SSO_ACCESOS(p_rut  ,p_clave ,dum_nombre ,C_CODEMPRESA ,  A_RAZSOCIAL  , A_NOMEMPRESA  , C_CODCARGO  , A_NOMCARGO  , C_CODORIGEN  , A_ORIGEN  , C_CODPAIS  , C_TIPODOCU  , A_NUMDOCU , A_NUMDV  , C_NUMUSER  , ucu_detalle_email  ,Estado  );
      
     
     
      
      OPEN temp_cursor FOR 
      select Estado as Estado 
            ,p_rut   as p_rut
            ,dum_nombre as dum_nombre 
            ,cod_empresa as C_CODEMPRESA 
            ,A_RAZSOCIAL  as A_RAZSOCIAL  
            ,A_NOMEMPRESA  as A_NOMEMPRESA  
            ,C_CODCARGO   as C_CODCARGO  
            ,A_NOMCARGO  as A_NOMCARGO  
            ,C_CODORIGEN  as C_CODORIGEN  
            ,A_ORIGEN  as A_ORIGEN  
            ,C_CODPAIS  as C_CODPAIS  
            ,C_TIPODOCU  as C_TIPODOCU  
            ,A_NUMDOCU as A_NUMDOCU 
            ,A_NUMDV  as A_NUMDV  
            ,C_NUMUSER  as C_NUMUSER  
            ,ucu_detalle_email as ucu_detalle_email
        ----   ,p_clave as p_clave
      from dual;


                                               
      EXCEPTION
      WHEN OTHERS THEN
      rollback;
      OPEN temp_cursor FOR 
      select 'Error' as Estado 
            ,p_rut   as p_rut
            ,dum_nombre as dum_nombre 
            ,C_CODEMPRESA as C_CODEMPRESA 
            ,A_RAZSOCIAL  as A_RAZSOCIAL  
            ,A_NOMEMPRESA  as A_NOMEMPRESA  
            ,C_CODCARGO   as C_CODCARGO  
            ,A_NOMCARGO  as A_NOMCARGO  
            ,C_CODORIGEN  as C_CODORIGEN  
            ,A_ORIGEN  as A_ORIGEN  
            ,C_CODPAIS  as C_CODPAIS  
            ,C_TIPODOCU  as C_TIPODOCU  
            ,A_NUMDOCU as A_NUMDOCU 
            ,A_NUMDV  as A_NUMDV  
            ,C_NUMUSER  as C_NUMUSER  
            ,ucu_detalle_email as ucu_detalle_email
    ---        ,p_clave as p_clave
      from dual;

end;
procedure Proc_SoarInsertaRecMex(v_fechavta in varchar2  , temp_cursor out types.ref_cursor ) is
 cursor c1 is

 select p.prv_local
 ,p.prv_terminal
 ,p.prv_tiposobre
 ,sum(p.prv_montosobre + p.prv_montodif)as Monto
 ,ROW_NUMBER() OVER (ORDER BY p.prv_local asc) as Orden
 from vta_soarprd p 
 where p.prv_tiporec = 'DOL'
 and p.prv_fechavta = to_date(v_fechavta,'yyyymmdd')
 group by p.prv_local,p.prv_terminal,p.prv_tiposobre
 order by p.prv_terminal;

 v_local           number;
 v_terminal        number;
 v_totComp         number;
 v_cantCompUsd     number; 
 v_tcComp          number;
 v_totVend         number;
 v_cantVendUsd     number;
 v_tcVend          number;
 v_totZetaUsd      number;
 v_monedaC         number;
 v_monedaV         number;
 x_cantidad        number;
 x_tc              number;
 x_total           number;
 x_moneda          number;
 v_fechav          date;
 v_orden           number;
 v_existe          number;
 
 BEGIN
   
 v_monedaC := 302;
 v_monedaV := 303;
  
 for ciclo in c1 loop
 
 select to_date(v_fechavta,'yyyymmdd') into v_fechav from dual; 
 
 begin
    select t.ter_terminal
    into v_existe
    from vta_soarterminales t 
    where t.ter_local = ciclo.prv_local
    and t.ter_terminal = ciclo.prv_terminal;
 exception
    when no_data_found then
    v_existe := 0;  
 end;  
  
 begin
   select 
   z.mnc_visa,
   z.mnc_electron,
   z.mnc_provencred,
   z.mnc_naranja,
   z.mnc_nativa,
   z.mnc_nevada
   into v_totComp,v_cantCompUsd,v_tcComp,v_totVend,v_cantVendUsd,v_tcVend
   from vta_soarlibvta t, vta_soarzzz z
   where t.vta_techkey = z.rec_techkey 
   and t.vta_fecha = v_fechav
   and t.vta_local = ciclo.prv_local
   and t.vta_terminal = ciclo.prv_terminal;
   
 exception
       when no_data_found then
       v_totComp := 0;
       v_cantCompUsd := 0;
       v_tcComp := 0;
       v_totVend := 0;
       v_cantVendUsd := 0;
       v_tcVend := 0;
       v_existe := 0;
 end;

 v_totZetaUsd := v_cantCompUsd + v_cantVendUsd;
 v_local := ciclo.prv_local;
 v_terminal := ciclo.prv_terminal;
 v_orden := ciclo.orden;

 if ciclo.prv_tiposobre = 'OTR' then
   
     if v_existe = 0 then
        v_tcComp := FUN_VTA_MONTO_TC(v_monedaC,to_char(v_fechav,'yyyymmdd')); 
        v_tcVend := FUN_VTA_MONTO_TC(v_monedaV,to_char(v_fechav,'yyyymmdd')); 
     end if;
   
     if ciclo.monto <> v_totZetaUsd then
       if ciclo.monto > v_cantCompUsd then     
          v_cantVendUsd := ciclo.monto - v_cantCompUsd;
          v_totVend := v_cantVendUsd * v_tcVend;
       elsif ciclo.monto < v_cantCompUsd then
          v_cantCompUsd := ciclo.monto;
          v_totComp := v_cantCompUsd * v_tcComp;
          v_cantVendUsd := 0;
          v_totVend := 0;
       end if;
     end if;
     
     begin
     Proc_SoarInsertaDetalleRec(to_char(v_fechav,'yyyymmdd'),v_local,v_terminal,v_monedaC,v_cantCompUsd,v_tcComp,v_totComp,v_orden);
     Proc_SoarInsertaDetalleRec(to_char(v_fechav,'yyyymmdd'),v_local,v_terminal,v_monedaV,v_cantVendUsd,v_tcVend,v_totVend,v_orden);
     end;
 else
   
     if ciclo.prv_tiposobre = 'ARS' then
       x_moneda := 12;
       elsif ciclo.prv_tiposobre = 'REA' then
         x_moneda := 36;
       elsif ciclo.prv_tiposobre = 'EUR' then
         x_moneda := 304;
       end if;
             
/*       begin
         select TAS_VALOR
         into x_tc
         from VTA_SOARTASAMDA
         Where ID_MDAREG = x_moneda
         AND TAS_FECHA in (select max(TAS_FECHA)from VTA_SOARTASAMDA
               Where ID_MDAREG = x_moneda AND TAS_FECHA <= to_date(v_fechav, 'yyyymmdd'));            
       end;*/
       
       x_tc := FUN_VTA_MONTO_TC(x_moneda,to_char(v_fechav,'yyyymmdd'));
       
       x_cantidad := ciclo.monto;
       x_total := ciclo.monto * x_tc;
       
       begin
       Proc_SoarInsertaDetalleRec(to_char(v_fechav,'yyyymmdd'),v_local,v_terminal,x_moneda,x_cantidad,x_tc,x_total,v_orden);
       end;
 end if;
   
 end loop;
  OPEN temp_cursor FOR 
   select 'ok'  from dual;
 commit;
 
 exception
           when others then
             OPEN temp_cursor FOR 
               select 'error'  from dual;
 
           rollback;

END Proc_SoarInsertaRecMex;
end PKG_VTA_F8LV;
/
