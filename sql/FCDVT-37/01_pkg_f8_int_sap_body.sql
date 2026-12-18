-- ============================================================================
-- FCDVT-37 - Paso 01: PACKAGE BODY PKG_F8_INT_SAP (Tottus Chile, SFCL)
-- Cambio : PRC_INS_SEL_DOC_CONTAB7, operacion 1 Vendedor/Cajero, estado
--          POR ENVIAR: un paquete por fecha de venta y local
--          (COM-VC-<yyyymmdd>-<local>, como PKG_FR_F8_INT_SAP de Falabella
--          Chile) en vez de uno por cajero (COM-VC-<yyyymmdd>-<local>-<rut>).
--          La descripcion, que SAP recibe como TextoPosicion, queda sin el RUT.
--          Transicion: los movimientos que ya salieron en un paquete por cajero
--          (SAP_ENVIADOS2) no entran en el grupo.
--          Cada cambio va entre '-- INI xintec-nruz 16-12-2026 FCDVT-37' y
--          '-- FIN xintec-nruz 16-12-2026 FCDVT-37'; la linea anterior queda
--          comentada con '-- antes:'. La spec no cambia. PRC_INS_SEL_DOC_CONTAB6
--          no se toca (ni el exe ni otros objetos la llaman).
-- Exe    : Form159.cargarTabla llama a pkg_f8_int_sap.prc_ins_sel_doc_contab7
--          cuando Flg_Pais$ = "SFCL". El exe no cambia.
-- Fuente : body de INTRANETDE (clon docs/ddl/desa_2026-10-26). Usarlo SOLO si
--          00_prechecks Q1 dice IGUAL AL CLON; si no, aplicar
--          01_parche_contab7_vc.diff a mano sobre el body del ambiente.
-- Antes  : 00b_respaldo_body.sql (respaldo del body vigente = rollback real).
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

CREATE OR REPLACE package body PKG_F8_INT_SAP is

  FUNCTION OBTIENE_RUT(IDPC number) return VARCHAR2 as
    -- Author  : GCONA
    -- Created : 14-06-2018 18:26:28
    -- Purpose : Funcion que devuelve el rut de la empresa segun idpc de algun docuemnto en particular
  
    rut_empresa VARCHAR2(20);
  begin
    select d.a_nombre
      into rut_empresa
      from cmn_empresaquetiene d
     where d.c_idpc = IDPC
       and d.c_codigo = 1
       and d.c_idtipoparam = 341
       and d.n_codparam = 7;
    return rut_empresa;
  end OBTIENE_RUT;

  FUNCTION OBTIENE_RUTBP(MLOCAL varchar2, ID_OPERACION NUMBER)
    return VARCHAR2 as
    -- Author  : GCONA
    -- Created : 14-06-2018 18:26:28
    -- Purpose : Funcion que devuelve el rut de la empresa Transportadora(BP) segun Local y operacion
    RUTBP VARCHAR2(20);
  begin
  
    select t.sap_rut_empresa || '' || t.sap_digito_empresa
      INTO RUTBP
      from sap_transportadora t, sap_asociacion_tienda ti
     where T.SAP_RUT_EMPRESA = TI.SAP_RUT_EMPRESA
       AND ti.sap_codigo_local = MLOCAL
       and ti.sap_coddif = ID_OPERACION
       AND ROWNUM = 1;
  
    return RUTBP;
  end OBTIENE_RUTBP;

  FUNCTION OBTIENE_RUTBP_NOM(MLOCAL varchar2, NOMBRE_OPERACION varchar2)
    return VARCHAR2 as
    -- Author  : GCONA
    -- Created : 14-06-2018 18:26:28
    -- Purpose : Funcion que devuelve el rut de la empresa Transportadora(BP) segun Local y operacion
    RUTBP        VARCHAR2(20);
    ID_OPERACION NUMBER;
  begin
    IF (NOMBRE_OPERACION = 'EH') THEN
      ID_OPERACION := 17;
    ELSE
      SELECT C.VTA_ORDER
        INTO ID_OPERACION
        FROM VTA_SFCLCONCEPDIF C
       WHERE C.MOV_TIPOMOV = NOMBRE_OPERACION;
    END IF;
  
    select t.sap_rut_empresa || '' || t.sap_digito_empresa
      INTO RUTBP
      from sap_transportadora t, sap_asociacion_tienda ti
     where T.SAP_RUT_EMPRESA = TI.SAP_RUT_EMPRESA
       AND ti.sap_codigo_local = MLOCAL
       and ti.sap_coddif = ID_OPERACION
       AND ROWNUM = 1;
  
    return RUTBP;
  end OBTIENE_RUTBP_NOM;

  FUNCTION ResultadoTransaccionSqlStmt(guid_SAP   IN VARCHAR2,
                                       codigo     IN VARCHAR2,
                                       msg_in     IN VARCHAR2,
                                       numero_sap IN VARCHAR2)
    return VARCHAR2 AS
    -- Author  : GCONA
    -- Created : 14-10-2018 18:26:28
    -- Purpose : Funcion que el resultado de las transacciones una vez que retorna de SAP 
    EXISTEDOC     NUMBER;
    A_NUM_PAQUETE VARCHAR2(33);
    QRY           VARCHAR2(1000);
    QRY2          VARCHAR2(1000);
    QRY3          VARCHAR2(1000);
    QRY4          VARCHAR2(1000);
    RESP          VARCHAR2(50);
  
  BEGIN
    RESP := 'OK';
  
    BEGIN
      INSERT INTO vta_sap_enviadoslog_aux
        (a_guid_SAP, a_codigo, a_msg_in, a_numero_sap, d_fecha)
      VALUES
        (guid_SAP, codigo, msg_in, numero_sap, sysdate);
      commit;
    exception
      when others then
        dbms_output.put_line('ok');
    END;
  
    SELECT COUNT(*)
      into EXISTEDOC
      FROM vta_sap_enviadoslog log
     WHERE log.a_guid_sap = guid_SAP;
  
    IF (EXISTEDOC = 1) THEN
      BEGIN
        IF (codigo = 0) THEN
          --EXITO en SAP
          --ACTUALIZADO DE vta_sap_enviadoslog
          QRY := 'UPDATE vta_sap_enviadoslog ';
          QRY := QRY || 'SET A_ESTADO = ''PROCESADO OK EN SAP'' ';
          QRY := QRY || ' ,A_NUMERO_SAP=''' || numero_sap || ''' ';
          QRY := QRY || ' ,A_DESCRIPCION_PROBLEMA=''' || msg_in || ''' ';
          QRY := QRY || ' WHERE A_GUID_SAP=''' || guid_SAP || '''  ';
          DBMS_OUTPUT.put_line(QRY);
          EXECUTE IMMEDIATE QRY;
          COMMIT;
        
          --ACTUALIZADO DE sap_enviados2
          QRY2 := 'UPDATE sap_enviados2 ';
          QRY2 := QRY2 ||
                  'SET A_ESTADO = ''PROCESADO OK EN SAP'' , D_FECHA_UPDATE=sysdate  ';
          QRY2 := QRY2 || ' WHERE A_ID_GUID=''' || guid_SAP || ''' ';
          DBMS_OUTPUT.put_line(QRY2);
          EXECUTE IMMEDIATE QRY2;
          COMMIT;
        
          --ACTUALIZAR EN LAS RESPECTIVAS ESTADOS  (EXITO EN SAP=4)
          QRY3 := 'UPDATE vta_SFCLrecuentotesor SET vta_estadopareo =4  ';
          QRY3 := QRY3 || ' WHERE vta_guidsap=''' || guid_SAP || ''' ';
          DBMS_OUTPUT.put_line(QRY3);
          EXECUTE IMMEDIATE QRY3;
          COMMIT;
        
          QRY3 := 'UPDATE vta_SFCLdepbanco SET vta_estadopareo= 4,  ';
          QRY3 := QRY3 || ' A_NUMERO_SAP=''' || numero_sap || ''' ';
          QRY3 := QRY3 || ' WHERE vta_guidsap=''' || guid_SAP || ''' ';
          DBMS_OUTPUT.put_line(QRY3);
          EXECUTE IMMEDIATE QRY3;
          COMMIT;
        
        ELSE
          -- ERROR en SAP  
        
          --ACTUALIZADO DE vta_sap_enviadoslog
          QRY := 'UPDATE vta_sap_enviadoslog ';
          QRY := QRY || 'SET A_ESTADO = ''CON ERROR EN SAP'' ';
          QRY := QRY || ' ,A_NUMERO_SAP=''' || numero_sap || ''' ';
          QRY := QRY || ' ,A_DESCRIPCION_PROBLEMA=''' || msg_in || ''' ';
          QRY := QRY || ' WHERE A_GUID_SAP=''' || guid_SAP || '''  ';
          DBMS_OUTPUT.put_line(QRY);
          EXECUTE IMMEDIATE QRY;
          COMMIT;
        
          --ACTUALIZADO DE sap_enviados2
          QRY2 := 'UPDATE sap_enviados2 ';
          QRY2 := QRY2 ||
                  'SET A_ESTADO = ''CON ERROR EN SAP'' , D_FECHA_UPDATE=sysdate  ';
          QRY2 := QRY2 || ' WHERE A_ID_GUID=''' || guid_SAP || ''' ';
          DBMS_OUTPUT.put_line(QRY2);
          EXECUTE IMMEDIATE QRY2;
          COMMIT;
        
          -- ACTUALIZAR EN LAS RESPECTIVAS ESTADOS (ERROR EN SAP=7)
        
          QRY3 := 'UPDATE vta_SFCLrecuentotesor SET vta_estadopareo =7  ';
          QRY3 := QRY3 || ' WHERE vta_guidsap=''' || guid_SAP || '''  ';
          DBMS_OUTPUT.put_line(QRY3);
          EXECUTE IMMEDIATE QRY3;
          COMMIT;
        
          QRY4 := 'UPDATE vta_SFCLdepbanco SET vta_estadopareo=7  ';
          QRY4 := QRY4 || ' WHERE vta_guidsap=''' || guid_SAP || '''  ';
          DBMS_OUTPUT.put_line(QRY4);
          EXECUTE IMMEDIATE QRY4;
          COMMIT;
        
        END IF;
      
        RESP := 'OK';
      END;
    ELSE
      RESP := 'NO SE EXISTE GUID';
    END IF;
    RETURN RESP;
  END ResultadoTransaccionSqlStmt;

  FUNCTION PRC_INS_SEL_DOC_CONTAB6(ID_LOCAL     NUMBER,
                                   ID_OPERACION NUMBER,
                                   ESTADO       VARCHAR2,
                                   TIPO_FECHA   VARCHAR2,
                                   FECHA_DESDE  DATE,
                                   FECHA_HASTA  DATE,
                                   ID_ALEATORIO NUMBER) return VARCHAR2 as
  
    -- Author  : GCONA
    -- Created : 11-11-2018 18:26:28
    -- Purpose : Funcion que retorna un conjunto de valores para contabilizar en SAP
    C_PORENVIAR    TYPES.REF_CURSOR;
    RESULTADO      VARCHAR2(20);
    QRY            VARCHAR2(4000);
    QRY2           VARCHAR2(60);
    QRY5           VARCHAR2(60);
    QRY3           VARCHAR2(4000);
    V_FECHA_VENTA  DATE;
    V_IDPAREP      VARCHAR2(10);
    V_FECHA_SALIDA NUMBER;
    temp_cur_list  TYPES.ref_cursor;
    temp_cur_monto TYPES.ref_cursor;
    temp_cur_agrup TYPES.ref_cursor;
    QRY4           VARCHAR2(1000);
    IDPAREO        VARCHAR2(20);
    FECHA_VTA      DATE;
    VN_MONTO       NUMBER;
    QRY6           VARCHAR2(1000);
    VN_IDPAREO     VARCHAR2(20);
    VN_FECHA_VTA   DATE;
  
    temp_cur_inicial     types.ref_cursor;
    temp_cur_final       types.ref_cursor;
    qry8                 varchar2(2000);
    qry9                 varchar2(1000);
    v_dep_mmontorecargos number;
    v_dep_dfechapago     date;
    v_vta_dfechaventa    date;
    v_vta_idpareo        number;
    v_dep_mmontopagado   number;
    v_tipo_group         varchar2(2);
  
    v_idpareo2   varchar2(20);
    v_fecha_vta2 date;
    v_monto      number;
    v_tipogroup2 varchar2(2);
    tiene_d      number;
  begin
    --trunca_generico('vta_envioContab');
    --delete from vta_enviocontab
    QRY2 := 'delete from vta_enviocontab';
    DBMS_OUTPUT.put_line(QRY2);
    EXECUTE IMMEDIATE QRY2;
    COMMIT;
    QRY5 := 'delete from vta_enviocontab_aux';
    EXECUTE IMMEDIATE QRY5;
    COMMIT;
  
    --inicio de muestra la query de recaudacion
    V_FECHA_SALIDA := ID_ALEATORIO; --numero aleatorio 
  
    QRY := 'INSERT INTO vta_envioContab(A_NUMERO_PAQUETE,A_OPERACION,A_MOVIMIENTO,N_IDPAREO,D_FECHA_DOCUMENTO,A_MONEDA,A_SOCIEDAD,N_MONTO,D_FECHA_VENTA,D_FECHA_CONTABLE,A_ID_GUID,A_BP,N_MLOCAL,A_ESTADO,A_DESCRIPCION,N_NUMDEPOSITO,A_NUMERO_SAP,A_DESCRIPCION_PROBLEMA,A_TIPOGROUP_SAP)';
  
    IF (ID_OPERACION = 17) THEN
      --17 Recaudacion RC.ECH
    
      IF (ESTADO = 'POR ENVIAR') THEN
        BEGIN
        
          qry8 := 'select b.dep_mmontorecargos,b.dep_dfechapago,min(t.vta_dfechaventa),b.vta_idpareo,b.dep_mmontopagado,''M''
                                from vta_sfclrecuentotesor t , vta_SFCLdepbanco b
                                  where b.vta_idregistro = 0
                                    and   t.dep_techkey = 0
                                    and   b.vta_idpareo = t.vta_idpareo
                                    and   b.vta_estadopareo = 2
                                    and   t.vta_dfechaventa between ''' ||
                  FECHA_DESDE || ''' and ''' || FECHA_HASTA || '''
                                    group by b.dep_mmontorecargos,b.dep_dfechapago,b.vta_idpareo,b.dep_mmontopagado
                               union
                               select b.dep_mmontorecargos,b.dep_dfechapago,t.vta_dfechaventa,b.vta_idpareo,b.dep_mmontopagado,''A''
                                from vta_sfclrecuentotesor t , vta_SFCLdepbanco b
                                  where b.vta_idregistro = t.vta_idregistro
                                    and   t.dep_techkey = b.dep_techkey
                                    and   b.vta_idpareo = t.vta_idpareo
                                    and   b.vta_estadopareo = 2
                                    and   t.vta_dfechaventa between ''' ||
                  FECHA_DESDE || ''' and ''' || FECHA_HASTA || ''' ';
        
          OPEN temp_cur_inicial for QRY8;
          LOOP
            FETCH temp_cur_inicial
              INTO v_dep_mmontorecargos,
                   v_dep_dfechapago,
                   v_vta_dfechaventa,
                   v_vta_idpareo,
                   v_dep_mmontopagado,
                   v_tipo_group;
            exit when temp_cur_inicial%notfound;
          
            INSERT INTO vta_envioContab_aux
              (A_NUMERO_PAQUETE,
               A_OPERACION,
               A_MOVIMIENTO,
               N_IDPAREO,
               D_FECHA_DOCUMENTO,
               A_MONEDA,
               A_SOCIEDAD,
               N_MONTO,
               D_FECHA_VENTA,
               D_FECHA_CONTABLE,
               A_ID_GUID,
               A_BP,
               N_MLOCAL,
               A_ESTADO,
               A_DESCRIPCION,
               N_NUMDEPOSITO,
               N_IDPAREO_SAP,
               A_TIPOGROUP_SAP,
               A_FORMAPAGO_DETALLE,
               N_NUM_CARTOLA_DETALLE,
               N_MLOCAL_DETALLE)
              Select 'REC-' || TO_CHAR(v_vta_dfechaventa, 'YYYYMMDD') || '-' ||
                     TO_CHAR(P.DEP_DFECHAPAGO, 'YYYYMMDD') || '-' ||
                     ID_ALEATORIO || '' AS NUMERO_PAQUETE,
                     'REC.' AS OPERACION,
                     'ECH' as MOVIMIENTO,
                     TO_CHAR(P.DEP_DFECHAPAGO, 'YYYYMMDD') as IDPAREO,
                     v_vta_dfechaventa AS FECHA_DOCUMENTO,
                     NVL((select trim(tp.vta_xglosa)
                           from vta_SFCLparam tp
                          Where tp.vta_ccodtipo = (913)
                            and tp.vta_ccodigo = '9'),
                         'CLP') AS MONEDA,
                     NVL((select trim(tp.vta_xglosa)
                           from vta_SFCLparam tp
                          Where tp.vta_ccodtipo = (913)
                            and tp.vta_ccodigo = '11'),
                         '080') AS SOCIEDAD,
                     p.dep_mmontopagado AS MONTO,
                     v_vta_dfechaventa AS FECHA_VENTA,
                     SYSDATE AS FECHA_CONTABLE,
                     sys_guid() as ID_GUID,
                     NVL(PKG_F8_INT_SAP.OBTIENE_RUTBP(0, 17), '0') AS BP,
                     '0' AS MLOCAL,
                     'POR ENVIAR' AS ESTADO,
                     'RECAUDACION-' ||
                     TO_CHAR(v_vta_dfechaventa, 'YYYYMMDD') || '-' ||
                     TO_CHAR(P.DEP_DFECHAPAGO, 'YYYYMMDD') || '-' ||
                     v_vta_idpareo as DESCRIPCION,
                     P.DEP_MMONTORECARGOS AS NUMDEPOSITO,
                     v_vta_idpareo AS N_IDPAREO_SAP,
                     v_tipo_group AS A_TIPOGROUP_SAP,
                     p.dep_formapago as A_FORMAPAGO_DETALLE,
                     p.dep_nnumcontrato as N_NUM_CARTOLA_DETALLE,
                     (select rr.vta_clocal
                        from vta_sfclrecuentotesor rr
                       where rr.vta_idpareo = p.vta_idpareo
                         and rownum = 1) as N_MLOCAL_DETALLE
                from vta_SFCLdepbanco p
               Where p.vta_estadopareo = 2
                 AND P.VTA_IDPAREO = v_vta_idpareo
                 AND P.VTA_IDPAREO <> 0
                 AND P.DEP_MMONTORECARGOS = v_dep_mmontorecargos
                 AND P.DEP_DFECHAPAGO = v_dep_dfechapago
                 AND P.DEP_MMONTOPAGADO = v_dep_mmontopagado;
            commit;
          
          end loop;
        
          begin
            select count(*) into tiene_d from sap_enviados2_aux;
          exception
            when others then
              tiene_d := 0;
          end;
        
          if (tiene_d = 0) then
            INSERT INTO sap_enviados2_aux
              select * from vta_envioContab_aux;
            commit;
          end if;
        
          qry9 := 'select max(n_idpareo),
                                             max(d_fecha_documento),
                                             sum(n_monto),
                                             a_tipogroup_sap
                                      from vta_envioContab_aux
                                         group by d_fecha_documento,n_idpareo,a_tipogroup_sap';
        
          OPEN temp_cur_final for QRY9;
          LOOP
            FETCH temp_cur_final
              INTO v_idpareo2, v_fecha_vta2, v_monto, v_tipogroup2;
            exit when temp_cur_final%notfound;
          
            if (v_monto = 0 and v_tipogroup2 = 'A') then
              insert into vta_enviocontab
                select a_numero_paquete,
                       a_operacion,
                       a_movimiento,
                       n_idpareo,
                       d_fecha_documento,
                       a_moneda,
                       a_sociedad,
                       n_monto,
                       d_fecha_venta,
                       d_fecha_contable,
                       a_id_guid,
                       a_bp,
                       n_mlocal,
                       a_estado,
                       a_descripcion,
                       n_numdeposito,
                       a_numero_sap,
                       a_descripcion_problema,
                       n_idpareo_sap,
                       A_TIPOGROUP_SAP,
                       '0',
                       0,
                       0
                  from vta_envioContab_aux
                 where n_idpareo = v_idpareo2
                   and d_fecha_documento = v_fecha_vta2
                   and A_TIPOGROUP_SAP = 'A';
            
            elsif (v_tipogroup2 = 'M') then
              insert into vta_enviocontab
                select a_numero_paquete,
                       a_operacion,
                       a_movimiento,
                       n_idpareo,
                       d_fecha_documento,
                       a_moneda,
                       a_sociedad,
                       n_monto,
                       d_fecha_venta,
                       d_fecha_contable,
                       a_id_guid,
                       a_bp,
                       n_mlocal,
                       a_estado,
                       a_descripcion,
                       n_numdeposito,
                       a_numero_sap,
                       a_descripcion_problema,
                       n_idpareo_sap,
                       A_TIPOGROUP_SAP,
                       '0',
                       0,
                       0
                  from vta_envioContab_aux
                 where n_idpareo = v_idpareo2
                   and d_fecha_documento = v_fecha_vta2
                   and A_TIPOGROUP_SAP = 'M';
            else
              insert into vta_enviocontab
                select max(a_numero_paquete),
                       max(a_operacion),
                       max(a_movimiento),
                       max(n_idpareo),
                       max(d_fecha_documento),
                       max(a_moneda),
                       max(a_sociedad),
                       sum(n_monto),
                       max(d_fecha_venta),
                       max(d_fecha_contable),
                       max(a_id_guid),
                       max(a_bp),
                       max(n_mlocal),
                       max(a_estado),
                       max(a_descripcion),
                       0,
                       max(a_numero_sap),
                       max(a_descripcion_problema),
                       max(n_idpareo_sap),
                       max(A_TIPOGROUP_SAP),
                       '0',
                       0,
                       0
                  from vta_envioContab_aux
                 where n_idpareo = v_idpareo2
                   and d_fecha_documento = v_fecha_vta2
                   and A_TIPOGROUP_SAP = 'A'
                 group by d_fecha_documento, n_idpareo;
            end if;
            commit;
          END LOOP;
        END;
      END IF;
      IF (ESTADO = 'CON ERROR EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''REC.'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  e.n_idpareo as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON ERROR EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || ' where e.a_estado=''CON ERROR EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
        QRY := QRY || ' AND p.mov_tipomov = ''RC''  ';
        QRY := QRY || ' AND e.a_movimiento=''ECH''  ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      
        DBMS_OUTPUT.put_line(QRY);
        EXECUTE IMMEDIATE QRY;
      END IF;
      IF (ESTADO = 'CON EXITO EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''REC.'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  e.n_idpareo as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || ' where e.a_estado=''PROCESADO OK EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
        QRY := QRY || ' AND p.mov_tipomov = ''RC''  ';
        QRY := QRY || ' AND e.a_movimiento=''ECH''  ';
      
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      
        DBMS_OUTPUT.put_line(QRY);
        EXECUTE IMMEDIATE QRY;
      END IF;
      IF (ESTADO = 'EN PROCESO DE ENVIO') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''REC.'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  e.n_idpareo as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''EN PROCESO DE ENVIO'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
        QRY := QRY || ' AND p.mov_tipomov = ''RC''  ';
        QRY := QRY || ' AND e.a_movimiento=''ECH''  ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      
        DBMS_OUTPUT.put_line(QRY);
        EXECUTE IMMEDIATE QRY;
      END IF;
      IF (ESTADO = 'ENVIADO A SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''ENVIADO A SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''ENVIANDO'' ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = ''RC''  ';
        QRY := QRY || ' AND e.a_movimiento=''ECH''  ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
        DBMS_OUTPUT.put_line(QRY);
        EXECUTE IMMEDIATE QRY;
      END IF;
    
    END IF; --fin de muestra la query de recaudacion
  
    IF (ID_OPERACION = 1) THEN
      -- 1 vendedor cajero VC
      IF (ESTADO = 'POR ENVIAR') THEN
        QRY := QRY || '  select a.NUMERO_PAQUETE,  ';
        QRY := QRY || '  a.OPERACION,  ';
        QRY := QRY || '  a.MOVIMIENTO,  ';
        QRY := QRY || '  a.IDPAREO,  ';
        QRY := QRY ||
               '  TO_CHAR(TO_DATE(a.FECHA_DOCUMENTO,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
        QRY := QRY || '  a.MONEDA,  ';
        QRY := QRY || '  a.SOCIEDAD,  ';
        QRY := QRY || '  a.MONTO,  ';
        QRY := QRY ||
               '  TO_CHAR(TO_DATE(a.FECHA_VENTA,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
        --QRY := QRY || '  TO_CHAR(TO_DATE(a.FECHA_CONTABLE,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
        QRY := QRY || '  a.FECHA_CONTABLE,  ';
      
        QRY := QRY || '  a.ID_GUID,  ';
        QRY := QRY || '  a.BP,  ';
        QRY := QRY || '  a.MLOCAL,  ';
        QRY := QRY || '  a.ESTADO,  ';
        QRY := QRY || '  a.DESCRIPCION,  ';
        QRY := QRY || '  a.NUMDEPOSITO,  ';
        QRY := QRY || '  a.NUMERO_SAP,  ';
        QRY := QRY || '  a.DESCRIPCION_PROBLEMA,  ';
        QRY := QRY || '  a.A_TIPOGROUP_SAP  ';
      
        QRY := QRY ||
               '  from ( select ''COM-VC-''||TO_CHAR(d.ven_fecha,''YYYYMMDD'')||''-''||d.ven_local||''-''||d.ven_rut AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  ''VC'' as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY ||
               '  TO_CHAR(d.ven_fecha,''YYYY-MM-DD'') as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  ''CLP'' AS MONEDA,  ';
        QRY := QRY || '  ''080'' AS SOCIEDAD,  ';
        QRY := QRY || '  sum(d.ven_monto) as MONTO,  ';
        QRY := QRY ||
               '  TO_CHAR(d.ven_fecha,''YYYY-MM-DD'') AS FECHA_VENTA,  ';
      
        --QRY := QRY || '  TO_CHAR(d.ven_fecha,''YYYY-MM-DD'') AS FECHA_CONTABLE,  ';
        --QRY := QRY || '   AS FECHA_CONTABLE,  ';
        --QRY := QRY || '  SYSDATE AS FECHA_CONTABLE,  ';
      
        --QRY := QRY || '  TO_CHAR(SYSDATE,''YYYY-MM-DD'') AS FECHA_CONTABLE,  ';
        --FECHA_HASTA
      
        --QRY := QRY || '  TO_char('''||FECHA_HASTA||''',''YYYY-MM-DD'') AS FECHA_CONTABLE,  ';
        --QRY := QRY || '  TO_DATE('''||FECHA_HASTA||''',''YYYY-MM-DD'') AS FECHA_CONTABLE,  ';
        --QRY := QRY || '  TO_CHAR(TO_DATE('''||FECHA_HASTA||''',''YYYY-MM-DD''),''DD-MON-YYYY'') AS FECHA_CONTABLE,  ';
      
        QRY := QRY || '  TO_date(''' || FECHA_HASTA ||
               ''', ''DD-MM-RRRR'') AS FECHA_CONTABLE,  ';
      
        QRY := QRY || '  sys_guid() AS ID_GUID,  ';
        QRY := QRY ||
               '  NVL(PKG_F8_INT_SAP.OBTIENE_RUTBP(d.ven_local,1),''0'') AS BP,  ';
        QRY := QRY || '  d.ven_local AS MLOCAL,  ';
        QRY := QRY || '  ''POR ENVIAR'' AS ESTADO,  ';
        QRY := QRY ||
               '  ''COMPENSACION-VC-''||TO_CHAR(d.ven_fecha,''YYYYMMDD'')||''-''||d.ven_local||''-''||d.ven_rut AS DESCRIPCION,  ';
        QRY := QRY || '  ''0'' AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' AS NUMERO_SAP, ';
        QRY := QRY || '  ''0'' AS DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || '  from vta_sfcldifvend d  ';
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || '  where d.ven_local = ''' || ID_LOCAL || '''  ';
          QRY := QRY || ' AND d.ven_fecha between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --QRY := QRY || '  where d.ven_local = '''||ID_LOCAL||'''  ';                    
          QRY := QRY || ' where d.ven_fecha between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        QRY := QRY ||
               ' group by d.ven_rut,d.ven_local,d.ven_fecha having sum(d.ven_monto)<>0 ) a  ';
        QRY := QRY || ' left join sap_enviados2 e  ';
        QRY := QRY || ' on a.NUMERO_PAQUETE=e.a_numero_paquete  ';
        QRY := QRY || ' where e.a_numero_paquete is null  ';
      
      END IF;
      IF (ESTADO = 'EN PROCESO DE ENVIO') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''EN PROCESO DE ENVIO'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
      
        --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
        QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
               ''' and ''' || FECHA_HASTA || '''  ';
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      IF (ESTADO = 'ENVIADO A SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''ENVIADO A SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''ENVIANDO'' ';
      
        --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
        QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
               ''' and ''' || FECHA_HASTA || '''  ';
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      IF (ESTADO = 'CON ERROR EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON ERROR EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || ' where e.a_estado=''CON ERROR EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YY'')';
        QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
               ''' and ''' || FECHA_HASTA || '''  ';
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      IF (ESTADO = 'CON EXITO EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || ' where e.a_estado=''PROCESADO OK EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
        QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
               ''' and ''' || FECHA_HASTA || '''  ';
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      DBMS_OUTPUT.put_line(QRY);
      EXECUTE IMMEDIATE QRY;
    END IF;
  
    IF (ID_OPERACION = 3) THEN
      -- 3 Carta Aviso  CA 
      IF (ESTADO = 'POR ENVIAR') THEN
        QRY := QRY || '  select a.NUMERO_PAQUETE,  ';
        QRY := QRY || '  a.OPERACION,  ';
        QRY := QRY || '  a.MOVIMIENTO,  ';
        QRY := QRY || '  a.IDPAREO,  ';
        --QRY := QRY || '  a.FECHA_DOCUMENTO,       ';
        QRY := QRY ||
               '  TO_CHAR(TO_DATE(a.FECHA_DOCUMENTO,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
        QRY := QRY || '  a.MONEDA,  ';
        QRY := QRY || '  a.SOCIEDAD,  ';
        QRY := QRY || '  a.MONTO,  ';
        --QRY := QRY || '  a.FECHA_VENTA,       ';
        QRY := QRY ||
               '  TO_CHAR(TO_DATE(a.FECHA_VENTA,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
        --QRY := QRY || '  a.FECHA_CONTABLE,       ';
        --QRY := QRY || '  TO_CHAR(TO_DATE(a.FECHA_CONTABLE,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
        QRY := QRY || '  a.FECHA_CONTABLE,  ';
      
        QRY := QRY || '  a.ID_GUID,  ';
        QRY := QRY || '  a.BP,  ';
        QRY := QRY || '  a.MLOCAL,  ';
        QRY := QRY || '  a.ESTADO,  ';
        QRY := QRY || '  a.DESCRIPCION,  ';
        QRY := QRY || '  a.NUMDEPOSITO,  ';
        QRY := QRY || '  a.NUMERO_SAP,  ';
        QRY := QRY || '  a.DESCRIPCION_PROBLEMA,  ';
        QRY := QRY || '  a.A_TIPOGROUP_SAP  ';
      
        QRY := QRY ||
               '  from (SELECT ''COM-CA-''||TO_CHAR(A.MOV_FECHA,''YYYYMMDD'')||''-''||A.MOV_LOCAL AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  ''CA'' as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY ||
               '  TO_CHAR(A.MOV_FECHA,''YYYY-MM-DD'') as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  ''CLP'' AS MONEDA,  ';
        QRY := QRY || '  ''080'' AS SOCIEDAD,  ';
        QRY := QRY || '  SUM(A.MOV_MONTO) AS MONTO,  ';
        QRY := QRY ||
               '  TO_CHAR(A.MOV_FECHA,''YYYY-MM-DD'') AS FECHA_VENTA,  ';
        --QRY := QRY || '  TO_CHAR(A.MOV_FECHA,''YYYY-MM-DD'') AS FECHA_CONTABLE,  ';
        --QRY := QRY || '  SYSDATE AS FECHA_CONTABLE,  ';
      
        --QRY := QRY || '  TO_CHAR(SYSDATE,''YYYY-MM-DD'') AS FECHA_CONTABLE,  ';
        --QRY := QRY || '  TO_CHAR('''||FECHA_HASTA||''',''YYYY-MM-DD'') AS FECHA_CONTABLE,  ';
        QRY := QRY || '  TO_date(''' || FECHA_HASTA ||
               ''', ''DD-MM-RRRR'') AS FECHA_CONTABLE,  ';
      
        QRY := QRY || '  sys_guid() AS ID_GUID,  ';
        QRY := QRY ||
               '  NVL(PKG_F8_INT_SAP.OBTIENE_RUTBP(A.MOV_LOCAL,3),''0'') AS BP,  ';
        QRY := QRY || '  A.MOV_LOCAL AS MLOCAL,  ';
        QRY := QRY || '  ''POR ENVIAR'' AS ESTADO,  ';
        QRY := QRY ||
               '  ''COMPENSACION-CA-''||TO_CHAR(A.MOV_FECHA,''YYYYMMDD'')||''-''||A.MOV_LOCAL AS DESCRIPCION,  ';
        QRY := QRY || '  ''0'' AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' AS NUMERO_SAP, ';
        QRY := QRY || '  ''0'' AS DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' A_TIPOGROUP_SAP  ';
      
        QRY := QRY || '  FROM VTA_SFCLCARTAAVISO a  ';
      
        --QRY := QRY || '   where a.mov_fecha = ''07-ABR-2018'' ';
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          --QRY := QRY || ' where a.mov_fecha between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' where a.mov_fecha between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        
        ELSE
          --FECHA_CONTABLE
          --QRY := QRY || ' where a.mov_fecha between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' where a.mov_fecha between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' and a.mov_local = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND a.mov_regul=''S''  ';
        QRY := QRY || ' AND A.MOV_TIPO_PAGO<>51  '; --modificacion
        QRY := QRY ||
               ' GROUP BY A.MOV_LOCAL,A.MOV_FECHA having SUM(A.MOV_MONTO)<>0 ) a  ';
        QRY := QRY || ' left join sap_enviados2 e  ';
        QRY := QRY || ' on a.NUMERO_PAQUETE=e.a_numero_paquete  ';
        QRY := QRY || ' where e.a_numero_paquete is null  ';
      
      END IF;
      IF (ESTADO = 'EN PROCESO DE ENVIO') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''EN PROCESO DE ENVIO'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      IF (ESTADO = 'ENVIADO A SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''ENVIADO A SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''ENVIANDO'' ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      IF (ESTADO = 'CON ERROR EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON ERROR EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || ' where e.a_estado=''CON ERROR EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      IF (ESTADO = 'CON EXITO EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || ' where e.a_estado=''PROCESADO OK EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      
      END IF;
      DBMS_OUTPUT.put_line(QRY);
      EXECUTE IMMEDIATE QRY;
    END IF;
  
    IF ((ID_OPERACION = 16) or (ID_OPERACION = 13) or (ID_OPERACION = 8) or
       (ID_OPERACION = 9) or (ID_OPERACION = 11) or (ID_OPERACION = 6) or
       (ID_OPERACION = 64)) THEN
      -- 16 Ajuste Ley - AL  
      -- 13 Billete Falso - BF 
      -- 8  Diferencia No Inputable - DI 
      -- 9 Sobre No Enviado - SN
      -- 11 Diferencia Prestadora - DP
      -- 6  CR
      --por enviar
      IF (ESTADO = 'POR ENVIAR') THEN
      
        --QRY := QRY || ' Select distinct P.VTA_IDPAREO || ''-'' || P.DEP_TECHKEY || ''-'' || p.dep_mmontorecargos as NUMERO_PAQUETE,';
        QRY := QRY || ' Select a.A_NUMERO_PAQUETE AS NUMERO_PAQUETE,';
        QRY := QRY || ' ''COMPENSA'' as OPERACION,   ';
        QRY := QRY || ' a.A_MOVIMIENTO as MOVIMIENTO,   ';
        QRY := QRY || ' 0 as IDPAREO,    ';
        QRY := QRY || ' a.D_FECHA_DOCUMENTO as FECHA_DOCUMENTO,   ';
        QRY := QRY || ' a.C_MONEDA AS MONEDA, ';
        QRY := QRY || ' a.A_SOCIEDAD AS SOCIEDAD,   ';
        QRY := QRY || ' a.M_MONTO as MONTO,   ';
        QRY := QRY || ' a.D_FECHA_VENTA AS FECHA_VENTA, ';
        QRY := QRY || ' a.D_FECHA_CONTABLE as FECHA_CONTABLE, ';
        QRY := QRY || ' a.A_ID_GUID AS ID_GUID, ';
        QRY := QRY || ' a.A_BP AS BP, ';
        QRY := QRY || ' a.N_MLOCAL AS MLOCAL,   ';
        QRY := QRY || ' ''POR ENVIAR'' AS ESTADO,';
        QRY := QRY || ' a.A_DESCRIPCION AS DESCRIPCION,   ';
        QRY := QRY || ' a.N_NUMDEPOSITO AS NUMDEPOSITO,   ';
        QRY := QRY || ' a.A_NUMERO_SAP,  ';
        QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA,  ';
        QRY := QRY || ' a.A_TIPOGROUP_SAP  ';
      
        --QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov ||''-''||to_char(m.vta_mov_fechavb,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
        QRY := QRY ||
               ' from (SELECT ''COM-''||m.vta_tipomov ||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
        QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
      
        IF (ID_OPERACION = 64) then
          QRY := QRY || ' m.vta_tipomov||''TBK'' as A_MOVIMIENTO,   ';
        ELSE
          QRY := QRY || ' m.vta_tipomov as A_MOVIMIENTO,   ';
        END IF;
      
        QRY := QRY || ' ''0'' as N_IDPAREO,   ';
        --QRY := QRY || ' to_date(SYSDATE, ''dd-mm-yyyy'') as D_FECHA_CONTABLE,   ';
      
        --QRY := QRY || ' SYSDATE as D_FECHA_CONTABLE,   ';
        --QRY := QRY || '  TO_CHAR('''||FECHA_HASTA||''',''YYYY-MM-DD'') AS D_FECHA_CONTABLE,  ';
        QRY := QRY || '  TO_date(''' || FECHA_HASTA ||
               ''', ''DD-MM-RRRR'') AS D_FECHA_CONTABLE,  ';
      
        QRY := QRY ||
               ' NVL((select trim(tp.vta_xglosa) from vta_SFCLparam tp Where tp.vta_ccodtipo = (900 + m.vta_order) and tp.vta_ccodigo = ''9''), ''CLP'') as C_MONEDA,   ';
        QRY := QRY ||
               ' NVL((select trim(tp.vta_xglosa) from vta_SFCLparam tp Where tp.vta_ccodtipo = (900 + m.vta_order) and tp.vta_ccodigo = ''11''),''080'') as A_SOCIEDAD,   ';
      
        IF (ID_OPERACION = 64) then
          QRY := QRY || ' abs(m.ven_monto) as M_MONTO,   ';
        ELSE
          QRY := QRY || ' m.ven_monto as M_MONTO,   ';
        END IF;
        --QRY := QRY || ' to_date(m.vta_mov_fecha, ''dd-mm-yyyy'') as D_FECHA_DOCUMENTO,   ';
        QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
        --QRY := QRY || ' to_date(m.vta_mov_fechavb, ''dd-mm-yyyy'') as D_FECHA_VENTA,   ';
        QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
        QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
      
        QRY := QRY || '  NVL(PKG_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,''' ||
               ID_OPERACION || '''),''0'') AS A_BP,  ';
      
        QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
        QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
      
        IF (ID_OPERACION = 64) then
          --texto posicion
          QRY := QRY ||
                 ' m.mov_numero||''COMPENSACION-''||m.vta_tipomov ||''-''||to_char(m.vta_mov_fechavb,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
        ELSE
          QRY := QRY ||
                 ' ''COMPENSACION-''||m.vta_tipomov ||''-''||to_char(m.vta_mov_fechavb,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
        END IF;
      
        QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
        QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' FROM vta_SFCLlocales l,   ';
        QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
        QRY := QRY || '   m.mov_local as ven_local, ';
        QRY := QRY || '   (sum(m.mov_monto)) as ven_monto, ';
        QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
        QRY := QRY || '   (p.vta_order) as vta_order, ';
        QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
      
        IF (ID_OPERACION = 64) then
          --1 cr?dito, 2 d?bito (mov_numero) TBK
          QRY := QRY ||
                 ' (case m.mov_numero when 3 then 1 when 93 then 2 end) as mov_numero,  ';
        END IF;
      
        QRY := QRY || '   -1 as mov_montoprd ';
        QRY := QRY || '   from vta_SFCLmovdet m, vta_SFCLconcepdif p ';
      
        --QRY := QRY || '    Where m.mov_fecha between to_date(''23-04-2018'', ''dd-mm-yyyy'') and to_date(''25-04-2018'', ''dd-mm-yyyy'') ';
        --FECHA    
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          --QRY := QRY || ' Where m.mov_fecha between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          --QRY := QRY || ' Where m.mov_fecha between to_date(''01-09-2018'', ''dd-mm-yyyy'') and to_date(''30-09-2018'', ''dd-mm-yyyy'')   ';
          QRY := QRY || ' Where m.mov_fecha between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        
        ELSE
          --FECHA_CONTABLE
          --QRY := QRY || ' Where m.mov_fecha between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          --QRY := QRY || ' Where m.mov_fecha between to_date(''01-09-2018'', ''dd-mm-yyyy'') and to_date(''30-09-2018'', ''dd-mm-yyyy'')   ';
          QRY := QRY || ' Where m.mov_fecha between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
        QRY := QRY || ' and m.mov_regul = ''S'' ';
      
        --id operacion 
        --QRY := QRY || ' and p.vta_coddif=16 ';
        IF (ID_OPERACION = 64) then
          QRY := QRY || ' and p.vta_coddif   = ''6''  ';
          QRY := QRY || ' and m.MOV_NUMNC = ''4''  ';
          QRY := QRY ||
                 ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_numero) m   ';
        ELSE
          QRY := QRY || ' and p.vta_coddif   = ''' || ID_OPERACION || '''';
          QRY := QRY ||
                 ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha) m   ';
        END IF;
      
        QRY := QRY ||
               ' Where l.vta_cod_local = m.ven_local and m.ven_monto<>0 ';
      
        --para revisar
        --QRY := QRY || ' and m.vta_mov_fechavb IS NOT NULL   ';
      
        --local
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' and m.ven_local = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' ) a  ';
      
        QRY := QRY ||
               ' left jOIN sap_enviados2 e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
      END IF;
      IF (ESTADO = 'EN PROCESO DE ENVIO') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''EN PROCESO DE ENVIO'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        IF (ID_OPERACION = 64) THEN
          QRY := QRY || ' and p.vta_coddif   = ''6''  ';
          QRY := QRY || ' AND e.a_movimiento = ''CRTBK'' ';
        ELSE
          QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
          QRY := QRY || ' and p.vta_coddif   = ''' || ID_OPERACION || '''';
        END IF;
      END IF;
      IF (ESTADO = 'ENVIADO A SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_venta as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''ENVIADO A SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        IF (ID_OPERACION = 64) THEN
          QRY := QRY || ' and p.vta_coddif   = ''6''  ';
          QRY := QRY || ' AND e.a_movimiento = ''CRTBK'' ';
        ELSE
          QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
          QRY := QRY || ' and p.vta_coddif   = ''' || ID_OPERACION || '''';
        END IF;
      END IF;
      IF (ESTADO = 'CON ERROR EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_venta as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON ERROR EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          --QRY := QRY || ' AND e.D_FECHA_VENTA between to_date(''01-04-2018'', ''dd-mm-yyyy'') and to_date(''25-04-2018'', ''dd-mm-yyyy'') ';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          --QRY := QRY || ' AND e.D_FECHA_VENTA between to_date(''01-04-2018'', ''dd-mm-yyyy'') and to_date(''25-04-2018'', ''dd-mm-yyyy'') ';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        --id local
        --QRY := QRY || ' AND e.n_mlocal=203 ';
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        IF (ID_OPERACION = 64) THEN
          QRY := QRY || ' and p.vta_coddif   = ''6''  ';
          QRY := QRY || ' AND e.a_movimiento = ''CRTBK'' ';
        ELSE
          QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
          QRY := QRY || ' and p.vta_coddif   = ''' || ID_OPERACION || '''';
        END IF;
      END IF;
      IF (ESTADO = 'CON EXITO EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_venta as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          --QRY := QRY || ' AND e.D_FECHA_VENTA between to_date(''01-04-2018'', ''dd-mm-yyyy'') and to_date(''25-04-2018'', ''dd-mm-yyyy'') ';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          --QRY := QRY || ' AND e.D_FECHA_VENTA between TO_DATE('''||FECHA_DESDE||''',''DD-MM-YYYY'') and TO_DATE('''||FECHA_HASTA||''',''DD-MM-YYYY'')';
          --QRY := QRY || ' AND e.D_FECHA_VENTA between to_date(''01-04-2018'', ''dd-mm-yyyy'') and to_date(''25-04-2018'', ''dd-mm-yyyy'') ';
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        --id local
        --QRY := QRY || ' AND e.n_mlocal=203 ';
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        IF (ID_OPERACION = 64) THEN
          QRY := QRY || ' and p.vta_coddif   = ''6''  ';
          QRY := QRY || ' AND e.a_movimiento = ''CRTBK''';
        ELSE
          QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
          QRY := QRY || ' and p.vta_coddif   = ''' || ID_OPERACION || '''';
        END IF;
      
      END IF;
      DBMS_OUTPUT.put_line(QRY);
      EXECUTE IMMEDIATE QRY;
    END IF;
  
    DBMS_OUTPUT.put_line(QRY);
  
    COMMIT;
  
    RESULTADO := 'OK';
    return RESULTADO;
  
  END PRC_INS_SEL_DOC_CONTAB6;

  FUNCTION PRC_INS_SEL_DOC_CONTAB7(ID_LOCAL     NUMBER,
                                   ID_OPERACION NUMBER,
                                   ESTADO       VARCHAR2,
                                   TIPO_FECHA   VARCHAR2,
                                   FECHA_DESDE  DATE,
                                   FECHA_HASTA  DATE,
                                   ID_ALEATORIO NUMBER) return VARCHAR2 as
  
    -- Author  : Xintec
    -- Purpose : Funcion que retorna un conjunto de valores para contabilizar en SAP
    C_PORENVIAR    TYPES.REF_CURSOR;
    RESULTADO      VARCHAR2(20);
    QRY            VARCHAR2(4000);
    QRY2           VARCHAR2(60);
    QRY5           VARCHAR2(60);
    QRY3           VARCHAR2(4000);
    V_FECHA_VENTA  DATE;
    V_IDPAREP      VARCHAR2(10);
    V_FECHA_SALIDA NUMBER;
    temp_cur_list  TYPES.ref_cursor;
    temp_cur_monto TYPES.ref_cursor;
    temp_cur_agrup TYPES.ref_cursor;
    QRY4           VARCHAR2(1000);
    IDPAREO        VARCHAR2(20);
    FECHA_VTA      DATE;
    VN_MONTO       NUMBER;
    QRY6           VARCHAR2(1000);
    VN_IDPAREO     VARCHAR2(20);
    VN_FECHA_VTA   DATE;
  
    temp_cur_inicial     types.ref_cursor;
    temp_cur_final       types.ref_cursor;
    qry8                 varchar2(2000);
    qry9                 varchar2(1000);
    v_dep_mmontorecargos number;
    v_dep_dfechapago     date;
    v_vta_dfechaventa    date;
    v_vta_idpareo        number;
    v_dep_mmontopagado   number;
    v_tipo_group         varchar2(2);
  
    v_idpareo2   varchar2(20);
    v_fecha_vta2 date;
    v_monto      number;
    v_tipogroup2 varchar2(2);
    tiene_d      number;
  begin
  
    QRY2 := 'delete from vta_enviocontab';
    DBMS_OUTPUT.put_line(QRY2);
    EXECUTE IMMEDIATE QRY2;
    COMMIT;
  
    QRY5 := 'delete from vta_enviocontab_aux';
    EXECUTE IMMEDIATE QRY5;
    COMMIT;
  
    --inicio de muestra la query de recaudacion
    V_FECHA_SALIDA := ID_ALEATORIO; --numero aleatorio 
  
    QRY := 'INSERT INTO vta_envioContab(A_NUMERO_PAQUETE,A_OPERACION,A_MOVIMIENTO,N_IDPAREO,D_FECHA_DOCUMENTO,A_MONEDA,A_SOCIEDAD,N_MONTO,D_FECHA_VENTA,D_FECHA_CONTABLE,A_ID_GUID,A_BP,N_MLOCAL,A_ESTADO,A_DESCRIPCION,N_NUMDEPOSITO,A_NUMERO_SAP,A_DESCRIPCION_PROBLEMA,A_TIPOGROUP_SAP)';
  
    IF (ID_OPERACION = 17) THEN
      --17 Recaudacion RC.ECH
    
      IF (ESTADO = 'POR ENVIAR') THEN
        BEGIN
        
          qry8 := 'select b.dep_mmontorecargos,b.dep_dfechapago,min(t.vta_dfechaventa),b.vta_idpareo,b.dep_mmontopagado,''M''
                                from vta_sfclrecuentotesor t , vta_SFCLdepbanco b
                                  where b.vta_idregistro = 0
                                    and   t.dep_techkey = 0
                                    and   b.vta_idpareo = t.vta_idpareo
                                    and   b.vta_estadopareo = 2
                                    and   t.vta_dfechaventa between ''' ||
                  FECHA_DESDE || ''' and ''' || FECHA_HASTA || '''
                                    group by b.dep_mmontorecargos,b.dep_dfechapago,b.vta_idpareo,b.dep_mmontopagado
                               union
                               select b.dep_mmontorecargos,b.dep_dfechapago,t.vta_dfechaventa,b.vta_idpareo,b.dep_mmontopagado,''A''
                                from vta_sfclrecuentotesor t , vta_SFCLdepbanco b
                                  where b.vta_idregistro = t.vta_idregistro
                                    and   t.dep_techkey = b.dep_techkey
                                    and   b.vta_idpareo = t.vta_idpareo
                                    and   b.vta_estadopareo = 2
                                    and   t.vta_dfechaventa between ''' ||
                  FECHA_DESDE || ''' and ''' || FECHA_HASTA || ''' ';
        
          /*qry8 := 'select b.dep_mmontorecargos,b.dep_dfechapago, R.VTA_DFECHAVENTA, R.VTA_IDPAREO, b.dep_mmontopagado  
           from vta_SFCLrecuentotesor r, vta_SFCLdepbanco b 
          where r.vta_estadopareo = 2 
          and r.VTA_DFECHAVENTA between ''' ||
          FECHA_DESDE || ''' and ''' || FECHA_HASTA || ''' 
          and b.vta_idpareo = r.vta_idpareo';*/
        
          OPEN temp_cur_inicial for QRY8;
          LOOP
            FETCH temp_cur_inicial
              INTO v_dep_mmontorecargos,
                   v_dep_dfechapago,
                   v_vta_dfechaventa,
                   v_vta_idpareo,
                   v_dep_mmontopagado,
                   v_tipo_group;
            exit when temp_cur_inicial%notfound;
          
            INSERT INTO vta_envioContab_aux
              (A_NUMERO_PAQUETE,
               A_OPERACION,
               A_MOVIMIENTO,
               N_IDPAREO,
               D_FECHA_DOCUMENTO,
               A_MONEDA,
               A_SOCIEDAD,
               N_MONTO,
               D_FECHA_VENTA,
               D_FECHA_CONTABLE,
               A_ID_GUID,
               A_BP,
               N_MLOCAL,
               A_ESTADO,
               A_DESCRIPCION,
               N_NUMDEPOSITO,
               N_IDPAREO_SAP,
               A_TIPOGROUP_SAP,
               A_FORMAPAGO_DETALLE,
               N_NUM_CARTOLA_DETALLE,
               N_MLOCAL_DETALLE)
              Select 'REC-' || TO_CHAR(v_vta_dfechaventa, 'YYYYMMDD') || '-' ||
                     TO_CHAR(P.DEP_DFECHAPAGO, 'YYYYMMDD') || '-' ||
                     v_vta_idpareo || '-' ||
                     ID_ALEATORIO || '' AS NUMERO_PAQUETE,
                     'REC.' AS OPERACION,
                     'ECH' as MOVIMIENTO,
                     TO_CHAR(P.DEP_DFECHAPAGO, 'YYYYMMDD') as IDPAREO,
                     v_vta_dfechaventa AS FECHA_DOCUMENTO,
                     NVL((select trim(tp.vta_xglosa)
                           from vta_SFCLparam tp
                          Where tp.vta_ccodtipo = (913)
                            and tp.vta_ccodigo = '9'),
                         'CLP') AS MONEDA,
                     NVL((select trim(tp.vta_xglosa)
                           from vta_SFCLparam tp
                          Where tp.vta_ccodtipo = (913)
                            and tp.vta_ccodigo = '11'),
                         '080') AS SOCIEDAD,
                     p.dep_mmontopagado AS MONTO,
                     v_vta_dfechaventa AS FECHA_VENTA,
                     SYSDATE AS FECHA_CONTABLE,
                     sys_guid() as ID_GUID,
                     NVL(PKG_F8_INT_SAP.OBTIENE_RUTBP(0, 17), '0') AS BP,
                     '0' AS MLOCAL,
                     'POR ENVIAR' AS ESTADO,
                     'RECAUDACION-' ||
                     TO_CHAR(v_vta_dfechaventa, 'YYYYMMDD') || '-' ||
                     TO_CHAR(P.DEP_DFECHAPAGO, 'YYYYMMDD') || '-' ||
                     v_vta_idpareo as DESCRIPCION,
                     P.DEP_MMONTORECARGOS AS NUMDEPOSITO,
                     v_vta_idpareo AS N_IDPAREO_SAP,
                     v_tipo_group AS A_TIPOGROUP_SAP,
                     p.dep_formapago as A_FORMAPAGO_DETALLE,
                     p.dep_nnumcontrato as N_NUM_CARTOLA_DETALLE,
                     (select rr.vta_clocal
                        from vta_sfclrecuentotesor rr
                       where rr.vta_idpareo = p.vta_idpareo
                         and rownum = 1) as N_MLOCAL_DETALLE
                from vta_SFCLdepbanco p
               Where p.vta_estadopareo = 2
                 AND P.VTA_IDPAREO = v_vta_idpareo
                 AND P.VTA_IDPAREO <> 0
                 AND P.DEP_MMONTORECARGOS = v_dep_mmontorecargos
                 AND P.DEP_DFECHAPAGO = v_dep_dfechapago
                 AND P.DEP_MMONTOPAGADO = v_dep_mmontopagado;
            commit;
          
          end loop;
        
          begin
            select count(*) into tiene_d from sap_enviados2_aux;
          exception
            when others then
              tiene_d := 0;
          end;
        
          if (tiene_d = 0) then
            INSERT INTO sap_enviados2_aux
              select * from vta_envioContab_aux;
            commit;
          end if;
        
          qry9 := 'select max(n_idpareo_sap), max(d_fecha_documento), sum(n_monto)
                                      from vta_envioContab_aux group by d_fecha_documento,n_idpareo_sap,a_tipogroup_sap';
        
          OPEN temp_cur_final for QRY9;
          LOOP
            FETCH temp_cur_final
              INTO v_idpareo2, v_fecha_vta2, v_monto;
            exit when temp_cur_final%notfound;
          
            insert into vta_enviocontab
              select a_numero_paquete,
                     a_operacion,
                     a_movimiento,
                     n_idpareo,
                     d_fecha_documento,
                     a_moneda,
                     a_sociedad,
                     n_monto,
                     d_fecha_venta,
                     d_fecha_contable,
                     a_id_guid,
                     a_bp,
                     n_mlocal,
                     a_estado,
                     a_descripcion,
                     n_numdeposito,
                     a_numero_sap,
                     a_descripcion_problema,
                     n_idpareo_sap,
                     A_TIPOGROUP_SAP,
                     '0',
                     0,
                     0
                from vta_envioContab_aux
               where n_idpareo_sap = v_idpareo2
                 and d_fecha_documento = v_fecha_vta2;
            commit;
          END LOOP;
        END;
      
      END IF;
      IF (ESTADO = 'CON ERROR EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''REC.'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  e.n_idpareo as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON ERROR EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || ' where e.a_estado=''CON ERROR EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
        QRY := QRY || ' AND p.mov_tipomov = ''RC''  ';
        QRY := QRY || ' AND e.a_movimiento=''ECH''  ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      
        DBMS_OUTPUT.put_line(QRY);
        EXECUTE IMMEDIATE QRY;
      END IF;
      IF (ESTADO = 'CON EXITO EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''REC.'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  e.n_idpareo as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || ' where e.a_estado=''PROCESADO OK EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
        QRY := QRY || ' AND p.mov_tipomov = ''RC''  ';
        QRY := QRY || ' AND e.a_movimiento=''ECH''  ';
      
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      
        DBMS_OUTPUT.put_line(QRY);
        EXECUTE IMMEDIATE QRY;
      END IF;
      IF (ESTADO = 'EN PROCESO DE ENVIO') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''REC.'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  e.n_idpareo as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''EN PROCESO DE ENVIO'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
        QRY := QRY || ' AND p.mov_tipomov = ''RC''  ';
        QRY := QRY || ' AND e.a_movimiento=''ECH''  ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      
        DBMS_OUTPUT.put_line(QRY);
        EXECUTE IMMEDIATE QRY;
      END IF;
      IF (ESTADO = 'ENVIADO A SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''ENVIADO A SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''ENVIANDO'' ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = ''RC''  ';
        QRY := QRY || ' AND e.a_movimiento=''ECH''  ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
        DBMS_OUTPUT.put_line(QRY);
        EXECUTE IMMEDIATE QRY;
      END IF;
    
    END IF; --fin de muestra la query de recaudacion
  
    IF (ID_OPERACION = 1) THEN
      -- 1 vendedor cajero VC
      IF (ESTADO = 'POR ENVIAR') THEN
        QRY := QRY || '  select a.NUMERO_PAQUETE,  ';
        QRY := QRY || '  a.OPERACION,  ';
        QRY := QRY || '  a.MOVIMIENTO,  ';
        QRY := QRY || '  a.IDPAREO,  ';
        QRY := QRY ||
               '  TO_CHAR(TO_DATE(a.FECHA_DOCUMENTO,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
        QRY := QRY || '  a.MONEDA,  ';
        QRY := QRY || '  a.SOCIEDAD,  ';
        QRY := QRY || '  a.MONTO,  ';
        QRY := QRY ||
               '  TO_CHAR(TO_DATE(a.FECHA_VENTA,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
        QRY := QRY || '  a.FECHA_CONTABLE,  ';
      
        QRY := QRY || '  a.ID_GUID,  ';
        QRY := QRY || '  a.BP,  ';
        QRY := QRY || '  a.MLOCAL,  ';
        QRY := QRY || '  a.ESTADO,  ';
        QRY := QRY || '  a.DESCRIPCION,  ';
        QRY := QRY || '  a.NUMDEPOSITO,  ';
        QRY := QRY || '  a.NUMERO_SAP,  ';
        QRY := QRY || '  a.DESCRIPCION_PROBLEMA,  ';
        QRY := QRY || '  a.A_TIPOGROUP_SAP  ';
      
        -- INI xintec-nruz 16-12-2026 FCDVT-37: un paquete por fecha de venta y local, como PKG_FR_F8_INT_SAP
        -- (Falabella Chile), en vez de uno por cajero
        -- antes: '  from ( select ''COM-VC-''||TO_CHAR(d.ven_fecha,''YYYYMMDD'')||''-''||d.ven_local||''-''||d.ven_rut AS NUMERO_PAQUETE,  ';
        QRY := QRY ||
               '  from ( select ''COM-VC-''||TO_CHAR(d.ven_fecha,''YYYYMMDD'')||''-''||d.ven_local AS NUMERO_PAQUETE,  ';
        -- FIN xintec-nruz 16-12-2026 FCDVT-37
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  ''VC'' as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY ||
               '  TO_CHAR(d.ven_fecha,''YYYY-MM-DD'') as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  ''CLP'' AS MONEDA,  ';
        QRY := QRY || '  ''080'' AS SOCIEDAD,  ';
        QRY := QRY || '  sum(d.ven_monto) as MONTO,  ';
        QRY := QRY ||
               '  TO_CHAR(d.ven_fecha,''YYYY-MM-DD'') AS FECHA_VENTA,  ';
        QRY := QRY || '  TO_date(''' || FECHA_HASTA ||
               ''', ''DD-MM-RRRR'') AS FECHA_CONTABLE,  ';
      
        QRY := QRY || '  sys_guid() AS ID_GUID,  ';
        QRY := QRY ||
               '  NVL(PKG_F8_INT_SAP.OBTIENE_RUTBP(d.ven_local,1),''0'') AS BP,  ';
        QRY := QRY || '  d.ven_local AS MLOCAL,  ';
        QRY := QRY || '  ''POR ENVIAR'' AS ESTADO,  ';
        -- INI xintec-nruz 16-12-2026 FCDVT-37: texto del asiento (TextoPosicion en SAP) sin el RUT del cajero
        -- antes: '  ''COMPENSACION-VC-''||TO_CHAR(d.ven_fecha,''YYYYMMDD'')||''-''||d.ven_local||''-''||d.ven_rut AS DESCRIPCION,  ';
        QRY := QRY ||
               '  ''COMPENSACION-VC-''||TO_CHAR(d.ven_fecha,''YYYYMMDD'')||''-''||d.ven_local AS DESCRIPCION,  ';
        -- FIN xintec-nruz 16-12-2026 FCDVT-37
        QRY := QRY || '  ''0'' AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' AS NUMERO_SAP, ';
        QRY := QRY || '  ''0'' AS DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || '  from vta_sfcldifvend d  ';
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || '  where d.ven_local = ''' || ID_LOCAL || '''  ';
          QRY := QRY || ' AND d.ven_fecha between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          QRY := QRY || ' where d.ven_fecha between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
        -- INI xintec-nruz 16-12-2026 FCDVT-37: transicion. No entra en el grupo un movimiento que ya
        -- salio en un paquete por cajero (COM-VC-<fecha>-<local>-<rut>, formato anterior):
        -- asi no se envia dos veces a SAP. Con ven_rut nulo da el mismo texto que el paquete viejo.
        QRY := QRY || ' AND NOT EXISTS (select 1 from sap_enviados2 s  ';
        QRY := QRY || '  where s.a_numero_paquete = ''COM-VC-''||TO_CHAR(d.ven_fecha,''YYYYMMDD'')||''-''||d.ven_local||''-''||d.ven_rut)  ';
        -- FIN xintec-nruz 16-12-2026 FCDVT-37
      
        -- INI xintec-nruz 16-12-2026 FCDVT-37: se agrupa por local y fecha de venta, sin d.ven_rut
        -- antes: ' group by d.ven_rut,d.ven_local,d.ven_fecha having sum(d.ven_monto)<>0 ) a  ';
        QRY := QRY ||
               ' group by d.ven_local,d.ven_fecha having sum(d.ven_monto)<>0 ) a  ';
        -- FIN xintec-nruz 16-12-2026 FCDVT-37
        QRY := QRY || ' left join sap_enviados2 e  ';
        QRY := QRY || ' on a.NUMERO_PAQUETE=e.a_numero_paquete  ';
        QRY := QRY || ' where e.a_numero_paquete is null  ';
      
      END IF;
      IF (ESTADO = 'EN PROCESO DE ENVIO') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''EN PROCESO DE ENVIO'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
      
        QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
               ''' and ''' || FECHA_HASTA || '''  ';
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      IF (ESTADO = 'ENVIADO A SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''ENVIADO A SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''ENVIANDO'' ';
      
        QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
               ''' and ''' || FECHA_HASTA || '''  ';
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      IF (ESTADO = 'CON ERROR EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON ERROR EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || ' where e.a_estado=''CON ERROR EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
               ''' and ''' || FECHA_HASTA || '''  ';
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      IF (ESTADO = 'CON EXITO EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || ' where e.a_estado=''PROCESADO OK EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
               ''' and ''' || FECHA_HASTA || '''  ';
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      DBMS_OUTPUT.put_line(QRY);
      EXECUTE IMMEDIATE QRY;
    END IF;
  
    IF (ID_OPERACION = 3) THEN
      -- 3 Carta Aviso  CA 
      IF (ESTADO = 'POR ENVIAR') THEN
        QRY := QRY || '  select a.NUMERO_PAQUETE,  ';
        QRY := QRY || '  a.OPERACION,  ';
        QRY := QRY || '  a.MOVIMIENTO,  ';
        QRY := QRY || '  a.IDPAREO,  ';
        QRY := QRY ||
               '  TO_CHAR(TO_DATE(a.FECHA_DOCUMENTO,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
        QRY := QRY || '  a.MONEDA,  ';
        QRY := QRY || '  a.SOCIEDAD,  ';
        QRY := QRY || '  a.MONTO,  ';
        QRY := QRY ||
               '  TO_CHAR(TO_DATE(a.FECHA_VENTA,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
        QRY := QRY || '  a.FECHA_CONTABLE,  ';
      
        QRY := QRY || '  a.ID_GUID,  ';
        QRY := QRY || '  a.BP,  ';
        QRY := QRY || '  a.MLOCAL,  ';
        QRY := QRY || '  a.ESTADO,  ';
        QRY := QRY || '  a.DESCRIPCION,  ';
        QRY := QRY || '  a.NUMDEPOSITO,  ';
        QRY := QRY || '  a.NUMERO_SAP,  ';
        QRY := QRY || '  a.DESCRIPCION_PROBLEMA,  ';
        QRY := QRY || '  a.A_TIPOGROUP_SAP  ';
      
        QRY := QRY ||
               '  from (SELECT ''COM-CA-''||TO_CHAR(A.MOV_FECHA,''YYYYMMDD'')||''-''||A.MOV_LOCAL AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  ''CA'' as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY ||
               '  TO_CHAR(A.MOV_FECHA,''YYYY-MM-DD'') as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  ''CLP'' AS MONEDA,  ';
        QRY := QRY || '  ''080'' AS SOCIEDAD,  ';
        QRY := QRY || '  SUM(A.MOV_MONTO) AS MONTO,  ';
        QRY := QRY ||
               '  TO_CHAR(A.MOV_FECHA,''YYYY-MM-DD'') AS FECHA_VENTA,  ';
        QRY := QRY || '  TO_date(''' || FECHA_HASTA ||
               ''', ''DD-MM-RRRR'') AS FECHA_CONTABLE,  ';
      
        QRY := QRY || '  sys_guid() AS ID_GUID,  ';
        QRY := QRY ||
               '  NVL(PKG_F8_INT_SAP.OBTIENE_RUTBP(A.MOV_LOCAL,3),''0'') AS BP,  ';
        QRY := QRY || '  A.MOV_LOCAL AS MLOCAL,  ';
        QRY := QRY || '  ''POR ENVIAR'' AS ESTADO,  ';
        QRY := QRY ||
               '  ''COMPENSACION-CA-''||TO_CHAR(A.MOV_FECHA,''YYYYMMDD'')||''-''||A.MOV_LOCAL AS DESCRIPCION,  ';
        QRY := QRY || '  ''0'' AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' AS NUMERO_SAP, ';
        QRY := QRY || '  ''0'' AS DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' A_TIPOGROUP_SAP  ';
      
        QRY := QRY || '  FROM VTA_SFCLCARTAAVISO a  ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' where a.mov_fecha between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' where a.mov_fecha between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' and a.mov_local = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND a.mov_regul=''S''  ';
        QRY := QRY || ' AND A.MOV_TIPO_PAGO<>51  '; --modificacion
        QRY := QRY ||
               ' GROUP BY A.MOV_LOCAL,A.MOV_FECHA having SUM(A.MOV_MONTO)<>0 ) a  ';
        QRY := QRY || ' left join sap_enviados2 e  ';
        QRY := QRY || ' on a.NUMERO_PAQUETE=e.a_numero_paquete  ';
        QRY := QRY || ' where e.a_numero_paquete is null  ';
      
      END IF;
      IF (ESTADO = 'EN PROCESO DE ENVIO') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''EN PROCESO DE ENVIO'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      IF (ESTADO = 'ENVIADO A SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''ENVIADO A SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''ENVIANDO'' ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      IF (ESTADO = 'CON ERROR EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON ERROR EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || ' where e.a_estado=''CON ERROR EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      END IF;
      IF (ESTADO = 'CON EXITO EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || ' where e.a_estado=''PROCESADO OK EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
        QRY := QRY || ' AND p.vta_coddif   = ''' || ID_OPERACION || '''  ';
      
      END IF;
      DBMS_OUTPUT.put_line(QRY);
      EXECUTE IMMEDIATE QRY;
    END IF;
  
    IF ((ID_OPERACION = 16) or (ID_OPERACION = 13) or (ID_OPERACION = 8) or
       (ID_OPERACION = 9) or (ID_OPERACION = 11) or (ID_OPERACION = 6) or
       (ID_OPERACION = 64)) THEN
      -- 16 Ajuste Ley - AL  
      -- 13 Billete Falso - BF 
      -- 8  Diferencia No Inputable - DI 
      -- 9 Sobre No Enviado - SN
      -- 11 Diferencia Prestadora - DP
      -- 6  CR
      --por enviar
      IF (ESTADO = 'POR ENVIAR') THEN
      
        QRY := QRY || ' Select a.A_NUMERO_PAQUETE AS NUMERO_PAQUETE,';
        QRY := QRY || ' ''COMPENSA'' as OPERACION,   ';
        QRY := QRY || ' a.A_MOVIMIENTO as MOVIMIENTO,   ';
        QRY := QRY || ' 0 as IDPAREO,    ';
        QRY := QRY || ' a.D_FECHA_DOCUMENTO as FECHA_DOCUMENTO,   ';
        QRY := QRY || ' a.C_MONEDA AS MONEDA, ';
        QRY := QRY || ' a.A_SOCIEDAD AS SOCIEDAD,   ';
        QRY := QRY || ' a.M_MONTO as MONTO,   ';
        QRY := QRY || ' a.D_FECHA_VENTA AS FECHA_VENTA, ';
        QRY := QRY || ' a.D_FECHA_CONTABLE as FECHA_CONTABLE, ';
        QRY := QRY || ' a.A_ID_GUID AS ID_GUID, ';
        QRY := QRY || ' a.A_BP AS BP, ';
        QRY := QRY || ' a.N_MLOCAL AS MLOCAL,   ';
        QRY := QRY || ' ''POR ENVIAR'' AS ESTADO,';
        QRY := QRY || ' a.A_DESCRIPCION AS DESCRIPCION,   ';
        QRY := QRY || ' a.N_NUMDEPOSITO AS NUMDEPOSITO,   ';
        QRY := QRY || ' a.A_NUMERO_SAP,  ';
        QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA,  ';
        QRY := QRY || ' a.A_TIPOGROUP_SAP  ';
      
        QRY := QRY ||
               ' from (SELECT ''COM-''||m.vta_tipomov ||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
        QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
      
        IF (ID_OPERACION = 64) then
          QRY := QRY || ' m.vta_tipomov||''TBK'' as A_MOVIMIENTO,   ';
        ELSE
          QRY := QRY || ' m.vta_tipomov as A_MOVIMIENTO,   ';
        END IF;
      
        QRY := QRY || ' ''0'' as N_IDPAREO,   ';
        QRY := QRY || '  TO_date(''' || FECHA_HASTA ||
               ''', ''DD-MM-RRRR'') AS D_FECHA_CONTABLE,  ';
      
        QRY := QRY ||
               ' NVL((select trim(tp.vta_xglosa) from vta_SFCLparam tp Where tp.vta_ccodtipo = (900 + m.vta_order) and tp.vta_ccodigo = ''9''), ''CLP'') as C_MONEDA,   ';
        QRY := QRY ||
               ' NVL((select trim(tp.vta_xglosa) from vta_SFCLparam tp Where tp.vta_ccodtipo = (900 + m.vta_order) and tp.vta_ccodigo = ''11''),''080'') as A_SOCIEDAD,   ';
      
        IF (ID_OPERACION = 64) then
          QRY := QRY || ' abs(m.ven_monto) as M_MONTO,   ';
        ELSE
          QRY := QRY || ' m.ven_monto as M_MONTO,   ';
        END IF;
        QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
        QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
        QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
      
        QRY := QRY || '  NVL(PKG_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,''' ||
               ID_OPERACION || '''),''0'') AS A_BP,  ';
      
        QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
        QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
      
        IF (ID_OPERACION = 64) then
          --texto posicion
          QRY := QRY ||
                 ' m.mov_numero||''COMPENSACION-''||m.vta_tipomov ||''-''||to_char(m.vta_mov_fechavb,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
        ELSE
          QRY := QRY ||
                 ' ''COMPENSACION-''||m.vta_tipomov ||''-''||to_char(m.vta_mov_fechavb,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
        END IF;
      
        QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
        QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' FROM vta_SFCLlocales l,   ';
        QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
        QRY := QRY || '   m.mov_local as ven_local, ';
        QRY := QRY || '   (sum(m.mov_monto)) as ven_monto, ';
        QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
        QRY := QRY || '   (p.vta_order) as vta_order, ';
        QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
      
        IF (ID_OPERACION = 64) then
          --1 cr?dito, 2 d?bito (mov_numero) TBK
          QRY := QRY ||
                 ' (case m.mov_numero when 3 then 1 when 93 then 2 end) as mov_numero,  ';
        END IF;
      
        QRY := QRY || '   -1 as mov_montoprd ';
        QRY := QRY || '   from vta_SFCLmovdet m, vta_SFCLconcepdif p ';
      
        --FECHA    
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' Where m.mov_fecha between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' Where m.mov_fecha between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
        QRY := QRY || ' and m.mov_regul = ''S'' ';
      
        --id operacion 
        IF (ID_OPERACION = 64) then
          QRY := QRY || ' and p.vta_coddif   = ''6''  ';
          QRY := QRY || ' and m.MOV_NUMNC = ''4''  ';
          QRY := QRY ||
                 ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_numero) m   ';
        ELSE
          QRY := QRY || ' and p.vta_coddif   = ''' || ID_OPERACION || '''';
          QRY := QRY ||
                 ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha) m   ';
        END IF;
      
        QRY := QRY ||
               ' Where l.vta_cod_local = m.ven_local and m.ven_monto<>0 ';
      
        --local
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' and m.ven_local = ''' || ID_LOCAL || '''  ';
        END IF;
      
        QRY := QRY || ' ) a  ';
      
        QRY := QRY ||
               ' left jOIN sap_enviados2 e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
      END IF;
      IF (ESTADO = 'EN PROCESO DE ENVIO') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_contable as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''EN PROCESO DE ENVIO'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        IF (ID_OPERACION = 64) THEN
          QRY := QRY || ' and p.vta_coddif   = ''6''  ';
          QRY := QRY || ' AND e.a_movimiento = ''CRTBK'' ';
        ELSE
          QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
          QRY := QRY || ' and p.vta_coddif   = ''' || ID_OPERACION || '''';
        END IF;
      END IF;
      IF (ESTADO = 'ENVIADO A SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_venta as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''ENVIADO A SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  ''0'' as NUMERO_SAP, ';
        QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY || ' from sap_enviados2 e,vta_SFCLconcepdif p ';
        QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        IF (ID_OPERACION = 64) THEN
          QRY := QRY || ' and p.vta_coddif   = ''6''  ';
          QRY := QRY || ' AND e.a_movimiento = ''CRTBK'' ';
        ELSE
          QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
          QRY := QRY || ' and p.vta_coddif   = ''' || ID_OPERACION || '''';
        END IF;
      END IF;
      IF (ESTADO = 'CON ERROR EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_venta as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON ERROR EN SAP'' AS ESTADO,  ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          --FECHA_CONTABLE
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        --id local
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        IF (ID_OPERACION = 64) THEN
          QRY := QRY || ' and p.vta_coddif   = ''6''  ';
          QRY := QRY || ' AND e.a_movimiento = ''CRTBK'' ';
        ELSE
          QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
          QRY := QRY || ' and p.vta_coddif   = ''' || ID_OPERACION || '''';
        END IF;
      END IF;
      IF (ESTADO = 'CON EXITO EN SAP') THEN
        QRY := QRY || '  select e.a_numero_paquete AS NUMERO_PAQUETE,  ';
        QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
        QRY := QRY || '  e.a_movimiento as MOVIMIENTO,  ';
        QRY := QRY || '  ''0'' as IDPAREO,  ';
        QRY := QRY || '  e.d_fecha_documento as FECHA_DOCUMENTO,  ';
        QRY := QRY || '  e.a_moneda AS MONEDA,  ';
        QRY := QRY || '  e.a_sociedad AS SOCIEDAD,  ';
        QRY := QRY || '  e.n_monto as MONTO,  ';
        QRY := QRY || '  e.d_fecha_venta AS FECHA_VENTA,  ';
        QRY := QRY || '  e.d_fecha_venta as FECHA_CONTABLE,  ';
        QRY := QRY || '  e.a_id_guid AS ID_GUID,  ';
        QRY := QRY || '  e.a_bp AS BP,  ';
        QRY := QRY || '  e.n_mlocal AS MLOCAL,  ';
        QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
        QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
        QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
        QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
        QRY := QRY ||
               '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA, ';
        QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
      
        QRY := QRY ||
               ' from sap_enviados2 e,vta_SFCLconcepdif p,vta_sap_enviadoslog l ';
        QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
        QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
      
        IF (TIPO_FECHA = 'FECHA_DOCUMENTO' OR TIPO_FECHA = 'FECHA_VENTA') THEN
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        ELSE
          QRY := QRY || ' AND e.D_FECHA_VENTA between ''' || FECHA_DESDE ||
                 ''' and ''' || FECHA_HASTA || '''  ';
        END IF;
      
        --id local
        IF (ID_LOCAL <> 0) THEN
          QRY := QRY || ' AND e.n_mlocal = ''' || ID_LOCAL || '''  ';
        END IF;
      
        IF (ID_OPERACION = 64) THEN
          QRY := QRY || ' and p.vta_coddif   = ''6''  ';
          QRY := QRY || ' AND e.a_movimiento = ''CRTBK''';
        ELSE
          QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
          QRY := QRY || ' and p.vta_coddif   = ''' || ID_OPERACION || '''';
        END IF;
      
      END IF;
      DBMS_OUTPUT.put_line(QRY);
      EXECUTE IMMEDIATE QRY;
    END IF;
  
    DBMS_OUTPUT.put_line(QRY);
  
    COMMIT;
  
    RESULTADO := 'OK';
    return RESULTADO;
  
  END PRC_INS_SEL_DOC_CONTAB7;

  PROCEDURE PRC_INS_SAP_ENVIADOS(A_NUMERO_PAQUETE  varchar2,
                                 A_OPERACION       varchar2,
                                 A_MOVIMIENTO      varchar2,
                                 N_IDPAREO         NUMBER,
                                 D_FECHA_DOCUMENTO date,
                                 A_MONEDA          varchar2,
                                 A_SOCIEDAD        varchar2,
                                 N_MONTO           NUMBER,
                                 D_FECHA_VENTA     date,
                                 D_FECHA_CONTABLE  date,
                                 A_ID_GUID         varchar2,
                                 A_BP              varchar2,
                                 N_MLOCAL          NUMBER,
                                 A_ESTADO          varchar2,
                                 A_DESCRIPCION     varchar2,
                                 N_NUMDEPOSITO     NUMBER,
                                 N_IDPAREO_SAP     NUMBER,
                                 A_TIPOGROUP_SAP   VARCHAR2) as
    -- Author  : GCONA
    -- Created : 14-10-2018 18:26:28
    -- Purpose : Procedimiento que envia registros para enviar a SAP
  
    QRY VARCHAR2(1000);
    --DATA VARCHAR2(60);
    D_FECHA_DEPOSITO DATE;
    --QRY2 VARCHAR2(1000); 
    temp_cur_update types.ref_cursor;
    qry19           varchar2(500);
    v_idpareo2      varchar2(20);
    v_numdeposito   number;
    v_id_guid       varchar2(33);
  
  begin
  
    IF (A_ESTADO = 'POR ENVIAR') THEN
      INSERT INTO SAP_ENVIADOS2
        (A_NUMERO_PAQUETE,
         A_OPERACION,
         A_MOVIMIENTO,
         N_IDPAREO,
         D_FECHA_DOCUMENTO,
         A_MONEDA,
         A_SOCIEDAD,
         N_MONTO,
         D_FECHA_VENTA,
         D_FECHA_CONTABLE,
         A_ID_GUID,
         A_BP,
         N_MLOCAL,
         A_ESTADO,
         A_DESCRIPCION,
         N_NUMDEPOSITO,
         D_FECHA_INSERCION,
         D_FECHA_UPDATE,
         N_IDPAREO_SAP,
         A_TIPOGROUP_SAP)
      VALUES
        (A_NUMERO_PAQUETE,
         A_OPERACION,
         A_MOVIMIENTO,
         N_IDPAREO,
         D_FECHA_DOCUMENTO,
         A_MONEDA,
         A_SOCIEDAD,
         N_MONTO,
         D_FECHA_VENTA,
         D_FECHA_CONTABLE,
         A_ID_GUID,
         A_BP,
         N_MLOCAL,
         'POR ENVIAR A SAP',
         A_DESCRIPCION,
         N_NUMDEPOSITO,
         TRUNC(SYSDATE),
         TRUNC(SYSDATE),
         N_IDPAREO_SAP,
         A_TIPOGROUP_SAP);
      COMMIT;
    
      --update vta_SFCLdepbanco set vta_estadopareo=4 where dep_techkey=21821; 
      IF (N_IDPAREO = 0) THEN
        DBMS_OUTPUT.put_line('EN UNA COMPENSACION');
      ELSE
        DBMS_OUTPUT.put_line('EN UNA RECAUDACION');
      
        begin
          if (A_TIPOGROUP_SAP = 'M') then
            --solo un valor
            qry19 := 'select a.n_idpareo_sap,a.n_numdeposito,a.a_id_guid 
                             from vta_enviocontab_aux a
                               where a.n_idpareo = ' ||
                     N_IDPAREO || '
                                 and a.d_fecha_documento =''' ||
                     D_FECHA_DOCUMENTO || '''
                                 and a.n_numdeposito = ' ||
                     N_NUMDEPOSITO || '
                                 and a.n_idpareo_sap = ' ||
                     N_IDPAREO_SAP || '
                                 and A_TIPOGROUP_SAP = ''M''';
          
            OPEN temp_cur_update for qry19;
            LOOP
              FETCH temp_cur_update
                INTO v_idpareo2, v_numdeposito, v_id_guid;
              exit when temp_cur_update%notfound;
            
              update vta_sfcldepbanco b
                 set b.vta_estadopareo = 8, b.vta_guidsap = A_ID_GUID --SE AGREGA EL guid ORIGINAL
               where b.dep_mmontorecargos = v_numdeposito
                 and b.dep_dfechapago = to_date(N_IDPAREO, 'yyyy-mm-dd')
                 and b.vta_idpareo = v_idpareo2
                 and b.vta_estadopareo = 2;
              commit;
              update vta_sfclrecuentotesor t
                 set t.vta_estadopareo = 8, t.vta_guidsap = A_ID_GUID --SE AGREGA EL guid ORIGINAL
               where t.vta_idpareo = v_idpareo2
                 and t.vta_estadopareo = 2
                 and t.vta_dfechaventa = D_FECHA_DOCUMENTO;
              commit;
            END LOOP;
          
          else
            --debe existir multiples valores
            qry19 := 'select a.n_idpareo_sap,a.n_numdeposito,a.a_id_guid 
                             from vta_enviocontab_aux a
                               where a.n_idpareo = ' ||
                     N_IDPAREO || '
                                 and a.d_fecha_documento =''' ||
                     D_FECHA_DOCUMENTO || '''
                                 and A_TIPOGROUP_SAP = ''A''';
          
            OPEN temp_cur_update for qry19;
            LOOP
              FETCH temp_cur_update
                INTO v_idpareo2, v_numdeposito, v_id_guid;
              exit when temp_cur_update%notfound;
            
              update vta_sfcldepbanco b
                 set b.vta_estadopareo = 8, b.vta_guidsap = A_ID_GUID
               where b.dep_mmontorecargos = v_numdeposito
                 and b.dep_dfechapago = to_date(N_IDPAREO, 'yyyy-mm-dd')
                 and b.vta_idpareo = v_idpareo2
                 and b.vta_estadopareo = 2;
              commit;
              update vta_sfclrecuentotesor t
                 set t.vta_estadopareo = 8, t.vta_guidsap = A_ID_GUID
               where t.vta_idpareo = v_idpareo2
                 and t.vta_estadopareo = 2
                 and t.vta_dfechaventa = D_FECHA_DOCUMENTO;
              commit;
            END LOOP;
          
          end if;
        
        exception
          when others then
            dbms_output.put_line('PROBLEMA NO DETECTADO');
        end;
      
      END IF;
    
    ELSE
      --A_ESTADO='CON ERROR EN SAP'
    
      QRY := 'UPDATE SAP_ENVIADOS2 SET A_ESTADO=''POR ENVIAR A SAP'' ';
      QRY := QRY || ' WHERE A_NUMERO_PAQUETE=''' || A_NUMERO_PAQUETE || '''';
      DBMS_OUTPUT.put_line(QRY);
      EXECUTE IMMEDIATE QRY;
      COMMIT;
    
      QRY := 'UPDATE vta_SFCLdepbanco SET vta_estadopareo=4 ';
      QRY := QRY || ' WHERE dep_techkey=''' || A_NUMERO_PAQUETE || '''';
      DBMS_OUTPUT.put_line(QRY);
      EXECUTE IMMEDIATE QRY;
      COMMIT;
    
      --ACTUALIZO     
    END IF;
  END PRC_INS_SAP_ENVIADOS;

  PROCEDURE PRC_LOGCAB_F8(A_NUM_PAQ              IN VARCHAR2,
                          A_TIPO_OPERACION       VARCHAR2,
                          XML_CABECERA_DOCUMENTO OUT CLOB) AS
    -- Author  : GCONA
    -- Created : 14-10-2018 18:26:28
    -- Purpose : Procedimiento que genera estructura cabecera xml para el envioa SAP.
  
    XML XMLTYPE;
  BEGIN
  
    IF (A_TIPO_OPERACION = 'RECAUDACION') THEN
      Select XMLElement("Cabecera",
                        XMLElement("GUID", SAP.a_id_guid),
                        XMLElement("TextoCabecera",
                                   SAP.A_OPERACION || '' || SAP.A_MOVIMIENTO),
                        XMLElement("ClaseDocumento", 'NA'),
                        XMLElement("FechaDocumento",
                                   TO_CHAR(SAP.D_FECHA_DOCUMENTO,
                                           'yyyy-MM-dd')), --fecha de venta
                        XMLElement("FechaContDocumento",
                                   TO_DATE(SAP.N_IDPAREO, 'yyyy-MM-dd')), --fecha de deposito(agrupado)
                        XMLElement("Sociedad", SAP.A_SOCIEDAD),
                        XMLElement("Ejercicio",
                                   TO_CHAR(SAP.D_FECHA_DOCUMENTO, 'yyyy')),
                        XMLElement("MesContable",
                                   TO_CHAR(SAP.D_FECHA_DOCUMENTO, 'MM')),
                        XMLElement("NombreUsuario", 'NA'),
                        XMLElement("NumeroDocumento", 'NA'),
                        XMLElement("TipoCambio", 'NA'),
                        XMLElement("ClaveMoneda", SAP.A_MONEDA))
        into XML
      
        from sap_enviados2 SAP
       WHERE SAP.a_id_guid = A_NUM_PAQ
         and rownum <= 1;
      XML_CABECERA_DOCUMENTO := XML.getclobval();
    
    ELSE
      --A_TIPO_OPERACION='COMPENSACION'
    
      Select XMLElement("Cabecera",
                        XMLElement("GUID", SAP.a_id_guid),
                        XMLElement("NormaPresentacionCuentas", 'NA'),
                        XMLElement("TextoCabecera",
                                   SAP.N_MLOCAL || '/' || SAP.A_OPERACION || ' ' ||
                                   SAP.A_MOVIMIENTO),
                        XMLElement("ClaseDocumento", 'NA'),
                        XMLElement("FechaDocumento",
                                   TO_CHAR(SAP.D_FECHA_DOCUMENTO,
                                           'yyyy-MM-dd')),
                        XMLElement("FechaContDocumento",
                                   TO_CHAR(SAP.D_FECHA_CONTABLE, 'yyyy-MM-dd')),
                        XMLElement("Sociedad", SAP.A_SOCIEDAD),
                        XMLElement("Ejercicio",
                                   TO_CHAR(SAP.D_FECHA_DOCUMENTO, 'yyyy')),
                        XMLElement("MesContable",
                                   TO_CHAR(SAP.D_FECHA_DOCUMENTO, 'MM')),
                        XMLElement("NombreUsuario", 'NA'),
                        XMLElement("NumeroDocumento", 'NA'),
                        XMLElement("TipoCambio", 'NA'),
                        XMLElement("ClaveMoneda", SAP.A_MONEDA))
        into XML
      
        from sap_enviados2 SAP
       WHERE SAP.a_id_guid = A_NUM_PAQ
         and rownum <= 1;
      XML_CABECERA_DOCUMENTO := XML.getclobval();
    END IF;
  end PRC_LOGCAB_F8;

  PROCEDURE PRC_LOGCAB_F8_AUX(A_NUM_PAQ              IN VARCHAR2,
                              A_TIPO_OPERACION       VARCHAR2,
                              XML_CABECERA_DOCUMENTO OUT CLOB) AS
    -- Author  : GCONA
    -- Created : 14-10-2018 18:26:28
    -- Purpose : Procedimiento que genera estructura cabecera xml para el envioa SAP.
  
    XML XMLTYPE;
  BEGIN
  
    IF (A_TIPO_OPERACION = 'RECAUDACION') THEN
      Select XMLElement("Cabecera",
                        XMLElement("GUID", SAP.a_id_guid),
                        XMLElement("TextoCabecera",
                                   SAP.A_OPERACION || '' || SAP.A_MOVIMIENTO),
                        XMLElement("ClaseDocumento", 'NA'),
                        XMLElement("FechaDocumento",
                                   TO_CHAR(SAP.D_FECHA_DOCUMENTO,
                                           'yyyy-MM-dd')), --fecha de venta
                        XMLElement("FechaContDocumento",
                                   TO_DATE(SAP.N_IDPAREO, 'yyyy-MM-dd')), --fecha de deposito()
                        XMLElement("Sociedad", SAP.A_SOCIEDAD),
                        XMLElement("Ejercicio",
                                   TO_CHAR(SAP.D_FECHA_DOCUMENTO, 'yyyy')),
                        XMLElement("MesContable",
                                   TO_CHAR(SAP.D_FECHA_DOCUMENTO, 'MM')),
                        XMLElement("NombreUsuario", 'NA'),
                        XMLElement("NumeroDocumento", 'NA'),
                        XMLElement("TipoCambio", 'NA'),
                        XMLElement("ClaveMoneda", SAP.A_MONEDA))
        into XML
      
        from sap_enviados2_aux SAP
       WHERE SAP.a_id_guid = A_NUM_PAQ
         and rownum <= 1;
      XML_CABECERA_DOCUMENTO := XML.getclobval();
    
    ELSE
      --A_TIPO_OPERACION='COMPENSACION'
    
      Select XMLElement("Cabecera",
                        XMLElement("GUID", SAP.a_id_guid),
                        XMLElement("NormaPresentacionCuentas", 'NA'),
                        XMLElement("TextoCabecera",
                                   SAP.N_MLOCAL || '/' || SAP.A_OPERACION || ' ' ||
                                   SAP.A_MOVIMIENTO),
                        XMLElement("ClaseDocumento", 'NA'),
                        XMLElement("FechaDocumento",
                                   TO_CHAR(SAP.D_FECHA_DOCUMENTO,
                                           'yyyy-MM-dd')),
                        XMLElement("FechaContDocumento",
                                   TO_CHAR(SAP.D_FECHA_CONTABLE, 'yyyy-MM-dd')),
                        XMLElement("Sociedad", SAP.A_SOCIEDAD),
                        XMLElement("Ejercicio",
                                   TO_CHAR(SAP.D_FECHA_DOCUMENTO, 'yyyy')),
                        XMLElement("MesContable",
                                   TO_CHAR(SAP.D_FECHA_DOCUMENTO, 'MM')),
                        XMLElement("NombreUsuario", 'NA'),
                        XMLElement("NumeroDocumento", 'NA'),
                        XMLElement("TipoCambio", 'NA'),
                        XMLElement("ClaveMoneda", SAP.A_MONEDA))
        into XML
      
        from sap_enviados2_aux SAP
       WHERE SAP.a_id_guid = A_NUM_PAQ
         and rownum <= 1;
      XML_CABECERA_DOCUMENTO := XML.getclobval();
    END IF;
  end PRC_LOGCAB_F8_AUX;

  PROCEDURE PRC_LOGDET_F8(A_NUM_PAQ             IN VARCHAR2,
                          XML_DETALLE_DOCUMENTO OUT CLOB) AS
    -- Author  : GCONA
    -- Created : 14-10-2018 18:26:28
    -- Purpose : Procedimiento que genera estructura Detalle xml para el envioa SAP.
  
    CURSOR DETALLES_ITEM_UN_DETALLE IS
      select SAP.N_MONTO       AS MONTO_NETO,
             SAP.N_MLOCAL      AS CentroCosto,
             SAP.A_DESCRIPCION AS TextoPosicion,
             SAP.A_BP          AS NumeroDeudor
        from sap_enviados2 SAP
       WHERE SAP.a_id_guid = A_NUM_PAQ
         and rownum <= 1;
  
    MONTO_NETO    VARCHAR2(24);
    CentroCosto   VARCHAR2(10);
    TextoPosicion VARCHAR2(50);
    NumeroDeudor  VARCHAR2(10);
    ITEM          XMLTYPE;
  
  BEGIN
  
    SELECT XMLElement("Detalle") into ITEM from dual;
    OPEN DETALLES_ITEM_UN_DETALLE;
    LOOP
      FETCH DETALLES_ITEM_UN_DETALLE
        INTO MONTO_NETO, CentroCosto, TextoPosicion, NumeroDeudor;
    
      EXIT
      
      WHEN DETALLES_ITEM_UN_DETALLE%NOTFOUND;
      --Query que crea la plantilla para el detalle generico 
      select XMLElement("item",
                        XMLElement("ImporteMonedaDoc", MONTO_NETO),
                        XMLElement("CentroCosto", CentroCosto),
                        XMLElement("NumeroPosicionFI", 1),
                        XMLElement("TextoPosicion", TextoPosicion),
                        XMLElement("NumeroDeudor", NumeroDeudor))
        into ITEM
        FROM DUAL;
    
      XML_DETALLE_DOCUMENTO := ITEM.getclobval();
    END LOOP;
  
  END PRC_LOGDET_F8;

  PROCEDURE PRC_LOGDET_F8_REC(A_NUM_PAQ             IN VARCHAR2,
                              XML_DETALLE_DOCUMENTO OUT CLOB) AS
    -- Author  : GCONA
    -- Created : 14-10-2018 18:26:28
    -- Purpose : Procedimiento que genera estructura Detalle xml para el envioa SAP.
  
    CURSOR DETALLES_ITEM_UN_DETALLE IS
      select SAP.N_MONTO       AS MONTO_NETO,
             SAP.N_MLOCAL      AS CentroCosto,
             SAP.A_DESCRIPCION AS TextoPosicion,
             SAP.A_BP          AS NumeroDeudor
        from sap_enviados2 SAP
       WHERE SAP.a_id_guid = A_NUM_PAQ
         and rownum <= 1;
  
    MONTO_NETO    VARCHAR2(24);
    CentroCosto   VARCHAR2(10);
    TextoPosicion VARCHAR2(50);
    NumeroDeudor  VARCHAR2(10);
    ITEM          XMLTYPE;
  
  BEGIN
  
    SELECT XMLElement("Detalle") into ITEM from dual;
    OPEN DETALLES_ITEM_UN_DETALLE;
    LOOP
      FETCH DETALLES_ITEM_UN_DETALLE
        INTO MONTO_NETO, CentroCosto, TextoPosicion, NumeroDeudor;
    
      EXIT
      
      WHEN DETALLES_ITEM_UN_DETALLE%NOTFOUND;
      --Query que crea la plantilla para el detalle generico 
      select XMLElement("item",
                        XMLElement("ImporteMonedaDoc", MONTO_NETO),
                        XMLElement("NumeroPosicionFI", 1),
                        XMLElement("TextoPosicion", TextoPosicion),
                        XMLElement("NumeroDeudor", NumeroDeudor))
        into ITEM
        FROM DUAL;
    
      XML_DETALLE_DOCUMENTO := ITEM.getclobval();
    END LOOP;
  
  END PRC_LOGDET_F8_REC;

  PROCEDURE PRC_LOGDET_F8_REE(A_NUM_PAQ             IN VARCHAR2,
                              XML_DETALLE_DOCUMENTO OUT CLOB) AS
    -- Author  : GCONA
    -- Created : 14-10-2018 18:26:28
    -- Purpose : Procedimiento que genera estructura Detalle xml para el envioa SAP.
  
    CURSOR DETALLES_ITEM_UN_DETALLE IS
      select SAP.N_MONTO       AS MONTO_NETO,
             SAP.N_MLOCAL      AS CentroCosto,
             SAP.A_DESCRIPCION AS TextoPosicion,
             --SAP.A_BP AS NumeroDeudor
             CASE sap.a_movimiento
               WHEN 'ECH' THEN
                NVL(PKG_F8_INT_SAP.OBTIENE_RUTBP_NOM(0, SAP.A_MOVIMIENTO),
                    '0')
               else
                NVL(PKG_F8_INT_SAP.OBTIENE_RUTBP_NOM(SAP.N_MLOCAL,
                                                     SAP.A_MOVIMIENTO),
                    '0')
             END AS NumeroDeudor
        from sap_enviados2 SAP
       WHERE SAP.a_id_guid = A_NUM_PAQ
         and rownum <= 1;
  
    MONTO_NETO    VARCHAR2(24);
    CentroCosto   VARCHAR2(10);
    TextoPosicion VARCHAR2(50);
    NumeroDeudor  VARCHAR2(10);
    ITEM          XMLTYPE;
  
  BEGIN
    SELECT XMLElement("Detalle") into ITEM from dual;
    OPEN DETALLES_ITEM_UN_DETALLE;
    LOOP
      FETCH DETALLES_ITEM_UN_DETALLE
        INTO MONTO_NETO, CentroCosto, TextoPosicion, NumeroDeudor;
      EXIT
      
      WHEN DETALLES_ITEM_UN_DETALLE%NOTFOUND;
      --Query que crea la plantilla para el detalle generico 
      select XMLElement("item",
                        XMLElement("ImporteMonedaDoc", MONTO_NETO),
                        XMLElement("CentroCosto", CentroCosto),
                        XMLElement("NumeroPosicionFI", 1),
                        XMLElement("TextoPosicion", TextoPosicion),
                        XMLElement("NumeroDeudor", NumeroDeudor))
        into ITEM
        FROM DUAL;
    
      XML_DETALLE_DOCUMENTO := ITEM.getclobval();
    END LOOP;
  END PRC_LOGDET_F8_REE;

  PROCEDURE PRC_LOG_DETALLE_F8(A_NUM_PAQ             IN VARCHAR2,
                               XML_DETALLE_DOCUMENTO OUT CLOB) AS
    -- Author  : GCONA
    -- Created : 14-10-2018 18:26:28
    -- Purpose : Procedimiento que genera estructura Detalle xml para el envioa SAP.
  
    CURSOR DETALLES_ITEM_UN_DETALLE IS
      select SAP.N_MONTO       AS MONTO_NETO,
             SAP.N_MLOCAL      AS CentroCosto,
             SAP.A_DESCRIPCION AS TextoPosicion,
             --SAP.A_BP AS NumeroDeudor
             CASE sap.a_movimiento
               WHEN 'ECH' THEN
                NVL(PKG_F8_INT_SAP.OBTIENE_RUTBP_NOM(0, SAP.A_MOVIMIENTO),
                    '0')
               else
                NVL(PKG_F8_INT_SAP.OBTIENE_RUTBP_NOM(SAP.N_MLOCAL,
                                                     SAP.A_MOVIMIENTO),
                    '0')
             END AS NumeroDeudor
        from sap_enviados2 SAP
       WHERE SAP.a_id_guid = A_NUM_PAQ
         and rownum <= 1;
  
    MONTO_NETO    VARCHAR2(24);
    CentroCosto   VARCHAR2(10);
    TextoPosicion VARCHAR2(50);
    NumeroDeudor  VARCHAR2(10);
    ITEM          XMLTYPE;
  
  BEGIN
    SELECT XMLElement("Detalle") into ITEM from dual;
    OPEN DETALLES_ITEM_UN_DETALLE;
    LOOP
      FETCH DETALLES_ITEM_UN_DETALLE
        INTO MONTO_NETO, CentroCosto, TextoPosicion, NumeroDeudor;
      EXIT
      
      WHEN DETALLES_ITEM_UN_DETALLE%NOTFOUND;
      --Query que crea la plantilla para el detalle generico 
      select XMLElement("item",
                        XMLElement("ImporteMonedaDoc", MONTO_NETO),
                        XMLElement("CentroCosto", CentroCosto),
                        XMLElement("NumeroPosicionFI", 1),
                        XMLElement("TextoPosicion", TextoPosicion),
                        XMLElement("NumeroDeudor", NumeroDeudor))
        into ITEM
        FROM DUAL;
    
      XML_DETALLE_DOCUMENTO := ITEM.getclobval();
    END LOOP;
  END PRC_LOG_DETALLE_F8;

  PROCEDURE PRC_LOGDET_F8_U(guid_sap     in varchar2,
                            idpareo_f8   in varchar2,
                            fechadoc_sap in varchar2,
                            bp_sap       in varchar2) AS
  
    fechadoc_sap2 date;
  BEGIN
    fechadoc_sap2 := TO_DATE(fechadoc_sap, 'YYYY-MM-DD');
    update sap_enviados2 s
       set s.a_id_guid = guid_sap
     where s.a_tipogroup_sap in ('A')
       and s.n_idpareo = idpareo_f8
       and s.d_fecha_documento = fechadoc_sap2
       and s.a_bp = bp_sap;
    commit;
  
  exception
    when others then
      dbms_output.put_line('Error update pkg_F8_int_sap.PRC_LOGDET_F8_U ');
  END PRC_LOGDET_F8_U;

  PROCEDURE PRC_ACTUALIZA_REC(V_FECHA_PROCESO VARCHAR2,
                              V_ESTADO_1      NUMBER,
                              V_ESTADO_2      NUMBER)
  
    -- Author  : Carlos Cantillano
    -- Created : 22-12-2018 18:26:28
    -- Purpose : Procedimiento que actualiza vta_SFCLrecuentotesor y  vta_SFCLdepbanco.                 
   IS
    P_FECHA_PROCESO DATE;
  BEGIN
    P_FECHA_PROCESO := TO_DATE(V_FECHA_PROCESO, 'DD/MM/YYYY');
  
    DECLARE
      CURSOR C_CURSOR1 IS
        SELECT r.dep_techkey AS NUM1
          FROM vta_SFCLrecuentotesor r, vta_SFCLdepbanco p
         where R.VTA_IDPAREO <> 0
           AND r.vta_dfechaventa BETWEEN P_FECHA_PROCESO AND
               P_FECHA_PROCESO
           AND r.vta_estadopareo = V_ESTADO_1
           AND r.dep_techkey = p.dep_techkey;
    
      CURSOR C_CURSOR2 is
        Select p.dep_techkey as NUM2
          from vta_SFCLdepbanco p
         inner join vta_SFCLrecuentotesor r
            on r.dep_techkey = p.dep_techkey
         Where R.VTA_IDPAREO <> 0
           AND p.vta_estadopareo = V_ESTADO_1
           AND r.vta_dfechaventa BETWEEN P_FECHA_PROCESO AND
               P_FECHA_PROCESO;
    
      CURSOR C_CURSOR3 is
        Select r.dep_techkey as NUM3
          from vta_SFCLdepbanco p
         inner join vta_SFCLrecuentotesor r
            on R.VTA_IDPAREO = p.VTA_IDPAREO
           AND R.DEP_TECHKEY = P.VTA_IDREGISTRO
         Where R.VTA_IDPAREO <> 0
           AND r.vta_estadopareo = V_ESTADO_1
           AND r.vta_dfechaventa BETWEEN P_FECHA_PROCESO AND
               P_FECHA_PROCESO;
    
      CURSOR C_CURSOR4 is
        Select p.dep_techkey as NUM4
          from vta_SFCLdepbanco p, vta_SFCLrecuentotesor r
         Where R.VTA_IDPAREO = p.VTA_IDPAREO
           AND R.DEP_TECHKEY = P.VTA_IDREGISTRO
           AND R.VTA_IDPAREO <> 0
           AND p.vta_estadopareo = V_ESTADO_1
           AND r.vta_dfechaventa BETWEEN P_FECHA_PROCESO AND
               P_FECHA_PROCESO;
    
    BEGIN
    
      FOR C_NUMEROS_VAR IN C_CURSOR1 LOOP
        UPDATE vta_SFCLrecuentotesor r
           SET r.vta_estadopareo = V_ESTADO_2
         WHERE r.dep_techkey = C_NUMEROS_VAR.NUM1;
        COMMIT;
      
        UPDATE vta_SFCLdepbanco p
           SET p.vta_estadopareo = V_ESTADO_2
         WHERE p.dep_techkey = C_NUMEROS_VAR.NUM1;
        COMMIT;
      END LOOP;
    
      --************************************************
      FOR C_NUMEROS_VAR2 IN C_CURSOR2 LOOP
        UPDATE vta_SFCLrecuentotesor r
           SET r.vta_estadopareo = V_ESTADO_2
         WHERE r.dep_techkey = C_NUMEROS_VAR2.NUM2;
        COMMIT;
      
        UPDATE vta_SFCLdepbanco p
           SET p.vta_estadopareo = V_ESTADO_2
         WHERE p.dep_techkey = C_NUMEROS_VAR2.NUM2;
        COMMIT;
      END LOOP;
      --************************************************
    
      FOR C_NUMEROS_VAR3 IN C_CURSOR3 LOOP
        UPDATE vta_SFCLrecuentotesor r
           SET r.vta_estadopareo = V_ESTADO_2
         WHERE r.dep_techkey = C_NUMEROS_VAR3.NUM3;
        COMMIT;
      
        UPDATE vta_SFCLdepbanco p
           SET p.vta_estadopareo = V_ESTADO_2
         WHERE p.dep_techkey = C_NUMEROS_VAR3.NUM3;
        COMMIT;
      END LOOP;
      --*************************************************
      FOR C_NUMEROS_VAR4 IN C_CURSOR4 LOOP
        UPDATE vta_SFCLrecuentotesor r
           SET r.vta_estadopareo = V_ESTADO_2
         WHERE r.dep_techkey = C_NUMEROS_VAR4.NUM4;
        COMMIT;
      
        UPDATE vta_SFCLdepbanco p
           SET p.vta_estadopareo = V_ESTADO_2
         WHERE p.dep_techkey = C_NUMEROS_VAR4.NUM4;
        COMMIT;
      END LOOP;
    
    END;
  
  END PRC_ACTUALIZA_REC;

  PROCEDURE PRC_UPDATE_REC(V_GUID_SAP VARCHAR2)
  
    -- Author  : Gonzalo Cona
    -- Created : 29-12-2018 18:26:28
    -- Purpose : Procedimiento que actualiza vta_SFCLrecuentotesor y  vta_SFCLdepbanco, segun GUID_SAP.                 
   is
  BEGIN
    DELETE FROM SAP_ENVIADOS2 E WHERE E.A_ID_GUID = V_GUID_SAP;
    COMMIT;
  
    DELETE FROM VTA_SAP_ENVIADOSLOG L WHERE L.A_GUID_SAP = V_GUID_SAP;
    COMMIT;
  
    UPDATE vta_SFCLdepbanco p
       SET p.vta_estadopareo = 2, p.vta_guidsap = 0
     WHERE p.vta_guidsap = V_GUID_SAP;
    COMMIT;
  
    UPDATE vta_SFCLrecuentotesor r
       SET r.vta_estadopareo = 2, r.vta_guidsap = 0
     WHERE r.vta_guidsap = V_GUID_SAP;
    COMMIT;
  
  END PRC_UPDATE_REC;

  PROCEDURE PRC_UPDATE_COM(V_GUID_SAP VARCHAR2)
  
    -- Author  : Gonzalo Cona
    -- Created : 29-12-2018 18:26:28
    -- Purpose : Procedimiento que actualiza vta_SFCLrecuentotesor y  vta_SFCLdepbanco, segun GUID_SAP.                 
   is
  BEGIN
    DELETE FROM SAP_ENVIADOS2 E WHERE E.A_ID_GUID = V_GUID_SAP;
    COMMIT;
  
    DELETE FROM VTA_SAP_ENVIADOSLOG L WHERE L.A_GUID_SAP = V_GUID_SAP;
    COMMIT;
  
  END PRC_UPDATE_COM;

  PROCEDURE PRC_UPDATE_F8(V_GUID_SAP VARCHAR2, NUM_OPERACION NUMBER)
  
    -- Author  : Gonzalo Cona
    -- Created : 29-12-2018 18:26:28
    -- Purpose : Procedimiento que actualiza vta_SFCLrecuentotesor y  vta_SFCLdepbanco, segun GUID_SAP.                 
   is
  BEGIN
    IF (NUM_OPERACION = 17) THEN
      DELETE FROM SAP_ENVIADOS2 E WHERE E.A_ID_GUID = V_GUID_SAP;
      COMMIT;
    
      DELETE FROM VTA_SAP_ENVIADOSLOG L WHERE L.A_GUID_SAP = V_GUID_SAP;
      COMMIT;
    
      UPDATE vta_SFCLdepbanco p
         SET p.vta_estadopareo = 2, p.vta_guidsap = 0
       WHERE p.vta_guidsap = V_GUID_SAP;
      COMMIT;
    
      UPDATE vta_SFCLrecuentotesor r
         SET r.vta_estadopareo = 2, r.vta_guidsap = 0
       WHERE r.vta_guidsap = V_GUID_SAP;
      COMMIT;
    ELSE
      DELETE FROM SAP_ENVIADOS2 E WHERE E.A_ID_GUID = V_GUID_SAP;
      COMMIT;
    
      DELETE FROM VTA_SAP_ENVIADOSLOG L WHERE L.A_GUID_SAP = V_GUID_SAP;
      COMMIT;
    END IF;
  
  END PRC_UPDATE_F8;

  PROCEDURE PRC_ENVIO_SAP as
  
    qry            varchar2(1500);
    QRY2           VARCHAR2(60);
    QRY5           VARCHAR2(60);
    QRY3           VARCHAR2(4000);
    V_FECHA_VENTA  DATE;
    V_IDPAREP      VARCHAR2(10);
    V_FECHA_SALIDA NUMBER;
    temp_cur_list  TYPES.ref_cursor;
    temp_cur_monto TYPES.ref_cursor;
    temp_cur_agrup TYPES.ref_cursor;
    QRY4           VARCHAR2(1000);
    IDPAREO        VARCHAR2(20);
    FECHA_VTA      DATE;
    VN_MONTO       NUMBER;
    QRY6           VARCHAR2(1000);
    VN_IDPAREO     VARCHAR2(20);
    VN_FECHA_VTA   DATE;
  
    temp_cur_inicial     types.ref_cursor;
    temp_cur_final       types.ref_cursor;
    qry8                 varchar2(2000);
    qry9                 varchar2(1000);
    v_dep_mmontorecargos number;
    v_dep_dfechapago     date;
    v_vta_dfechaventa    date;
    v_vta_idpareo        number;
    v_dep_mmontopagado   number;
    v_tipo_group         varchar2(2);
  
    v_idpareo2   varchar2(20);
    v_fecha_vta2 date;
    v_monto      number;
    v_tipogroup2 varchar2(2);
  begin
    --trunca_generico('vta_envioContab');
    --delete from vta_enviocontab
    --QRY1 := 'delete from vta_enviocontab';
    DBMS_OUTPUT.put_line(QRY2);
    EXECUTE IMMEDIATE QRY2;
    COMMIT;
  
    /*   qry:='select b.dep_mmontorecargos,b.dep_dfechapago,t.vta_dfechaventa,b.vta_idpareo,b.dep_mmontopagado,''M''
     from vta_sfclrecuentotesor t , vta_SFCLdepbanco b
       where b.vta_idregistro = 0
         and   t.dep_techkey = 0
         and   b.vta_idpareo = t.vta_idpareo
         and   b.vta_estadopareo = 2
         and   t.vta_dfechaventa between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''
    union
    select b.dep_mmontorecargos,b.dep_dfechapago,t.vta_dfechaventa,b.vta_idpareo,b.dep_mmontopagado,''A''
     from vta_sfclrecuentotesor t , vta_SFCLdepbanco b
       where b.vta_idregistro = t.vta_idregistro
         and   t.dep_techkey = b.dep_techkey
         and   b.vta_idpareo = t.vta_idpareo
         and   b.vta_estadopareo = 2
         and   t.vta_dfechaventa between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||''' ';*/
  
    OPEN temp_cur_inicial for QRY8;
    LOOP
      FETCH temp_cur_inicial
        INTO v_dep_mmontorecargos,
             v_dep_dfechapago,
             v_vta_dfechaventa,
             v_vta_idpareo,
             v_dep_mmontopagado,
             v_tipo_group;
      exit when temp_cur_inicial%notfound;
      /*   INSERT INTO vta_envioContab_aux
                    (A_NUMERO_PAQUETE,
                     A_OPERACION,
                     A_MOVIMIENTO,
                     N_IDPAREO,
                     D_FECHA_DOCUMENTO,
                     A_MONEDA,
                     A_SOCIEDAD,
                     N_MONTO,
                     D_FECHA_VENTA,
                     D_FECHA_CONTABLE,
                     A_ID_GUID,
                     A_BP,
                     N_MLOCAL,
                     A_ESTADO,
                     A_DESCRIPCION,
                     N_NUMDEPOSITO,
                     N_IDPAREO_SAP,
                     A_TIPOGROUP_SAP
                     )
      Select 'REC-'||TO_CHAR(v_vta_dfechaventa,'YYYYMMDD')||'-'||TO_CHAR(P.DEP_DFECHAPAGO,'YYYYMMDD')||'-'||ID_ALEATORIO||'' AS NUMERO_PAQUETE,
             'REC.' AS OPERACION,
             'ECH' as MOVIMIENTO,
             TO_CHAR(P.DEP_DFECHAPAGO, 'YYYYMMDD') as IDPAREO,
             v_vta_dfechaventa AS FECHA_DOCUMENTO,
             NVL((select trim(tp.vta_xglosa) from vta_SFCLparam tp Where tp.vta_ccodtipo = (913) and tp.vta_ccodigo = '9'),'CLP') AS MONEDA,
             NVL((select trim(tp.vta_xglosa) from vta_SFCLparam tp Where tp.vta_ccodtipo = (913) and tp.vta_ccodigo = '11'),'080') AS SOCIEDAD,
             p.dep_mmontopagado AS MONTO,
             v_vta_dfechaventa AS FECHA_VENTA,
             SYSDATE AS FECHA_CONTABLE,
             sys_guid() as ID_GUID,
             NVL(PKG_F8_INT_SAP.OBTIENE_RUTBP(0, 17), '0') AS BP,
             '0' AS MLOCAL,
             'POR ENVIAR' AS ESTADO,
             'RECAUDACION-' ||TO_CHAR(v_vta_dfechaventa, 'YYYYMMDD') || '-' ||TO_CHAR(P.DEP_DFECHAPAGO, 'YYYYMMDD')||'-'||v_vta_idpareo as DESCRIPCION,
             P.DEP_MMONTORECARGOS AS NUMDEPOSITO,
             v_vta_idpareo AS N_IDPAREO_SAP,
             v_tipo_group AS A_TIPOGROUP_SAP
       from vta_SFCLdepbanco p
         Where P.VTA_IDPAREO <> 0
           AND p.vta_estadopareo = 2
           AND P.VTA_IDPAREO = v_vta_idpareo
           AND P.DEP_MMONTORECARGOS = v_dep_mmontorecargos
           AND P.DEP_DFECHAPAGO = v_dep_dfechapago; */
    
      commit;
    end loop;
  
    return;
  
  END PRC_ENVIO_SAP;

END PKG_F8_INT_SAP;
/
