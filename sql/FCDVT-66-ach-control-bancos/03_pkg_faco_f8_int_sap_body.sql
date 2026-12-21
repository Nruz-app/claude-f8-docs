-- ============================================================================
-- FCDVT-66 - Paso 03: PACKAGE BODY PKG_FACO_F8_INT_SAP (Falabella Colombia, FACO)
-- Cambio : PRC_LOGDET_F8, movimiento CRACH (Giro ACH): lee
--          VTA_FACOMOVDET.MOV_CONTROL_BANCOS y lo envia a SAP como
--          <ClaveControlBancos> (tag PROVISIONAL, confirmar con SAP).
--          Cada cambio va entre '-- INI xintec-nruz 16-12-2026 FCDVT-66' y
--          '-- FIN xintec-nruz 16-12-2026 FCDVT-66'; la linea anterior queda
--          comentada con '-- antes:'. La spec no cambia.
-- Fuente : body de INTRANETDE (clon docs/ddl/desa_2026-10-26). Usarlo SOLO si
--          00_prechecks Q3 confirma que el body del ambiente es igual al clon;
--          si no, aplicar 03_parche_PRC_LOGDET_F8.diff sobre el body del ambiente.
-- Requiere: 01_alter_vta_facomovdet.sql (columna MOV_CONTROL_BANCOS).
-- OJO CODIFICACION: este archivo va en ISO-8859-1, NO en ASCII, a proposito:
--          COLUMNA_REEMPLAZAR tiene literales con tildes y simbolos (lineas 80-125
--          aprox.). Ejecutar con NLS_LANG=AMERICAN_AMERICA.WE8ISO8859P1 en SQL*Plus;
--          en DBeaver, abrirlo con codificacion ISO-8859-1.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

CREATE OR REPLACE package body PKG_FACO_F8_INT_SAP is
  -- PKG_FACO_F8_INT_SAP
  -- SAP_TRANSPORTADORA_FACO
  -- SAP_ASOCIACION_TIENDA_FACO
  -- VTA_ENVIOCONTAB_FACO 
  --  SAP_ENVIADOS_FACO 
  --  VTA_SAP_ENVIALOG_FACO 
  -- vta_facolocales 
  -- vta_sap_envialog_faco_aux

  FUNCTION OBTIENE_RUT (IDPC number) return VARCHAR2 as
  -- Author  : Luis Poblete
  -- Created : 10-06-2016
  -- Purpose : Funcion que devuelve el rut de la empresa segun idpc de algun docuemnto en particular
  
  rut_empresa   VARCHAR2(20);
  begin  
   select d.a_nombre into rut_empresa
        from cmn_empresaquetiene d 
            where d.c_idpc=IDPC
                  and d.c_codigo=1
                  and d.c_idtipoparam=341
                  and d.n_codparam=7;    
    return rut_empresa;
  
    
  end OBTIENE_RUT;
  
  FUNCTION OBTIENE_RUTBP(MLOCAL varchar2,ID_OPERACION NUMBER) return VARCHAR2 as 
  -- Author  : Luis Poblete
  -- Created : 10-06-2016
  -- Purpose : Funcion que devuelve el rut de la empresa Transportadora(BP) segun Local y operacion
  RUTBP   VARCHAR2(20);
  begin  
   
               
   select t.sap_rut_empresa ||''||t.sap_digito_empresa INTO RUTBP 
     from sap_transportadora_faco t ,sap_asociacion_tienda_faco ti 
          where T.SAP_RUT_EMPRESA=TI.SAP_RUT_EMPRESA AND 
                ti.sap_codigo_local=MLOCAL and ti.sap_coddif=ID_OPERACION AND ROWNUM=1;              
                    
    return RUTBP;    
  end OBTIENE_RUTBP;
  
  FUNCTION OBTIENE_CEBE(VCEBE varchar2) return VARCHAR2 as 
  -- Author  : Gonzalo Cona
  -- Created : 13-08-2019
  -- Purpose : Funcion que devuelve el cebe segun Local
  CEBE   VARCHAR2(20);
      mensaje varchar2(4000);
    numero_error number;
    texto_error varchar2(300);
  begin  
   
               
   select NVL(C.VTA_CC, '') INTO CEBE 
     from  vta_facomovdet M, VTA_FACOCEBE C  
          where M.VTA_CCODIGO_CEBE=C.VTA_CCODIGO AND  
                 M.VTA_CCODIGO_CEBE=VCEBE AND ROWNUM=1;                                 
    return CEBE; 
    
    EXCEPTION

       WHEN OTHERS THEN
            numero_error := SQLCODE;
            texto_error := SUBSTR(SQLERRM, 1, 200);
            dbms_output.put_line(texto_error);
            CEBE := '0';
            return CEBE;
           

       
  end OBTIENE_CEBE;
  
  
  FUNCTION COLUMNA_REEMPLAZAR( NOMBRE_COLUMNA VARCHAR2 )
  RETURN VARCHAR2 IS
    V_RESULT_CAMPO VARCHAR2(1000);
  
  BEGIN 
    V_RESULT_CAMPO := NOMBRE_COLUMNA;
             
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'&',' '),'¥',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'/',' '),'¦',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'<',' '),'§',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'>',' '),'¨',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'¡',' '),'©',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'¢',' '),'«',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'£',' '),'¬',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'¤',' '),'­',' ');

    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'¯',' '),'®',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'´',' '),'?',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'µ',' '),'$',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'¶',' '),'*',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'·',' '),'[',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'÷',' '),']',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'°',' '),'{',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'¿',' '),'}',' ');
    V_RESULT_CAMPO := REPLACE(REPLACE(V_RESULT_CAMPO,'%',' '),'~',' ');

    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'à','a'),'À','A'),'è','e'),'Ë','E');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'á','a'),'Á','A'),'é','e'),'Ð','E');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'â','a'),'Â','A'),'ê','e'),'ì','i');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'ã','a'),'Ã','A'),'ë','e'),'í','i');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'ä','a'),'Ä','A'),'ð','e'),'î','i');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'å','a'),'Å','A'),'È','E'),'ï','i');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'æ','a'),'Æ','A'),'É','E'),'Ì','I');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'ª','a'),'^',' '),'Ê','E'),'Í','I');

    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'Î','I'),'º','o'),'ú','u'),'Ç','C');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'Ï','I'),'Ò','o'),'û','u'),'ý','y');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'ò','o'),'Ó','o'),'ü','u'),'ÿ','y');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'ó','o'),'Ô','o'),'Ù','U'),'Ý','Y');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'ô','o'),'Õ','o'),'Ú','U'),'Ÿ','Y');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'õ','o'),'Ö','o'),'Û','U'),'ñ','n');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'ö','o'),'Ø','o'),'Ü','U'),'Ñ','N');
    V_RESULT_CAMPO := REPLACE(REPLACE(REPLACE(REPLACE(V_RESULT_CAMPO,'ø','o'),'ù','u'),'ç','c'),'þ','t');
    V_RESULT_CAMPO := REPLACE(V_RESULT_CAMPO,'Þ','T');
    V_RESULT_CAMPO := REPLACE(V_RESULT_CAMPO,'ß','s');
    
    RETURN V_RESULT_CAMPO;  
  END;
  
  
  
  
  
  FUNCTION OBTIENE_RUTBP_NOM(MLOCAL varchar2,NOMBRE_OPERACION varchar2) return VARCHAR2 as 
  -- Author  : Luis Poblete
  -- Created : 10-06-2016
  -- Purpose : Funcion que devuelve el rut de la empresa Transportadora(BP) segun Local y operacion
  RUTBP   VARCHAR2(20);
  ID_OPERACION NUMBER;
  begin  
    IF (NOMBRE_OPERACION='EH') THEN
      ID_OPERACION:=17;
    ELSE
      SELECT C.VTA_ORDER INTO ID_OPERACION FROM VTA_FACOCONCEPDIF C WHERE C.MOV_TIPOMOV=NOMBRE_OPERACION;
      END IF;
               
   select t.sap_rut_empresa ||''||t.sap_digito_empresa INTO RUTBP 
     from sap_transportadora_faco t ,sap_asociacion_tienda_faco ti 
          where T.SAP_RUT_EMPRESA=TI.SAP_RUT_EMPRESA AND 
                ti.sap_codigo_local=MLOCAL and ti.sap_coddif=ID_OPERACION AND ROWNUM=1;              
                    
    return RUTBP;    
  end OBTIENE_RUTBP_NOM;
  
  FUNCTION ResultadoTransaccionSqlStmt(guid_SAP IN VARCHAR2,codigo IN VARCHAR2,msg_in IN VARCHAR2,numero_sap IN VARCHAR2) return VARCHAR2 AS
  -- Author  : Luis Poblete
  -- Created : 10-06-2016
  -- Purpose : Funcion que el resultado de las transacciones una vez que retorna de SAP 
    EXISTEDOC   NUMBER;
   -- EXISTEDOC2  NUMBER;
    
    QRY         VARCHAR2(1000);
    QRY2        VARCHAR2(1000);
    QRY3        VARCHAR2(1000);
    QRY4        VARCHAR2(1000);
    RESP        VARCHAR2(10); 

   BEGIN
     RESP:='OK'; 

     BEGIN 
       INSERT INTO vta_sap_envialog_faco_aux  (a_guid_SAP ,a_codigo,a_msg_in,a_numero_sap,d_fecha) VALUES (guid_SAP ,codigo,msg_in,numero_sap,sysdate);
       commit;
     exception when others then
      dbms_output.put_line('ok');    
     END;
   
     SELECT COUNT(*)
         into EXISTEDOC
         FROM VTA_SAP_ENVIALOG_FACO log
          WHERE log.a_guid_sap=guid_SAP;
     
               
           IF (EXISTEDOC >= 1) THEN
              BEGIN
                 IF (codigo=0) THEN 
                       --EXITO en SAP
                       --ACTUALIZADO DE VTA_SAP_ENVIALOG_FACO
                       QRY := 'UPDATE VTA_SAP_ENVIALOG_FACO ';
                       QRY := QRY || 'SET A_ESTADO = ''PROCESADO OK EN SAP'' ';
                       QRY := QRY || ' ,A_NUMERO_SAP='''||numero_sap||''' ';
                       QRY := QRY || ' ,A_DESCRIPCION_PROBLEMA='''||msg_in||''' ';
                       QRY := QRY || ' WHERE A_GUID_SAP='''||guid_SAP||'''  ';
                       DBMS_OUTPUT.put_line (QRY);
                       EXECUTE IMMEDIATE QRY;
                       COMMIT;
                                   
                       --ACTUALIZADO DE sap_enviados2
                       QRY2 := 'UPDATE SAP_ENVIADOS_FACO ';
                       QRY2 := QRY2 || 'SET A_ESTADO = ''PROCESADO OK EN SAP'' , D_FECHA_UPDATE=sysdate  ';
                       QRY2 := QRY2 || ' WHERE A_ID_GUID='''||guid_SAP||''' ';
                       DBMS_OUTPUT.put_line (QRY2);
                       EXECUTE IMMEDIATE QRY2;
                       COMMIT;
                 ELSE      -- ERROR en SAP  
                       --ACTUALIZADO DE VTA_SAP_ENVIALOG_FACO
                       QRY := 'UPDATE VTA_SAP_ENVIALOG_FACO ';
                       QRY := QRY || 'SET A_ESTADO = ''CON ERROR EN SAP'' ';
                       QRY := QRY || ' ,A_NUMERO_SAP='''||numero_sap||''' ';
                       QRY := QRY || ' ,A_DESCRIPCION_PROBLEMA='''||msg_in||''' ';
                       QRY := QRY || ' WHERE A_GUID_SAP='''||guid_SAP||'''  ';
                       DBMS_OUTPUT.put_line (QRY);
                       EXECUTE IMMEDIATE QRY;
                       COMMIT;
                                   
                       --ACTUALIZADO DE sap_enviados2
                       QRY2 := 'UPDATE SAP_ENVIADOS_FACO ';
                       QRY2 := QRY2 || 'SET A_ESTADO = ''CON ERROR EN SAP'' , D_FECHA_UPDATE=sysdate  ';
                       QRY2 := QRY2 || ' WHERE A_ID_GUID='''||guid_SAP||''' ';
                       DBMS_OUTPUT.put_line (QRY2);
                       EXECUTE IMMEDIATE QRY2;
                       COMMIT;
                  END IF;
                             
                 RESP:='OK';
              END;
           ELSE
                 RESP:='NO SE EXISTE GUID';     
           END IF;
           RETURN RESP;     
   END ResultadoTransaccionSqlStmt;
 
  FUNCTION PRC_INS_SEL_DOC_CONTAB7(IDBUSQUEDA  IN    VARCHAR2
                                  ,ID_LOCAL     IN    NUMBER
                                  ,ID_OPERACION IN    NUMBER
                                  ,ESTADO       IN    VARCHAR2
                                  ,TIPO_FECHA   IN    VARCHAR2
                                  ,FECHA_DESDE  IN    DATE
                                  ,FECHA_HASTA  IN    DATE
                                  ,ID_ALEATORIO IN    NUMBER) 
   return VARCHAR2 as 
   
       -- Author  : Luis Poblete
       -- Created : 18-06-2019
       -- Purpose : Funcion que retorna un conjunto de valores para contabilizar en SAP

       RESULTADO      VARCHAR2(100);
       QRY            VARCHAR2(8000);
       QRY2           VARCHAR2(60);
       id_busqueda    varchar2(100);                               
 begin
     id_busqueda :=IDBUSQUEDA;
     QRY := 'INSERT INTO VTA_ENVIOCONTAB_FACO(c_idbusqueda,A_NUMERO_PAQUETE,A_OPERACION,A_MOVIMIENTO,N_IDPAREO
                                             ,D_FECHA_DOCUMENTO,A_MONEDA,A_SOCIEDAD,N_MONTO,D_FECHA_VENTA
                                             ,D_FECHA_CONTABLE,A_ID_GUID,A_BP,N_MLOCAL,A_ESTADO
                                             ,A_DESCRIPCION,N_NUMDEPOSITO,A_NUMERO_SAP,A_TIPOGROUP_SAP,A_DESCRIPCION_PROBLEMA)';
     
    IF (ID_OPERACION=22) THEN -- 22 Recaudacion RC.ECH
         IF (ESTADO='POR ENVIAR') THEN
                qry := qry|| ' select '''||id_busqueda||''',  ';
                qry := qry|| '        ''REC-''||TO_CHAR(P.PRV_FECHAVTA,''YYYYMMDD'')||''-''||TO_CHAR(p.prv_fechadep,''YYYYMMDD'')||''-''||p.prv_tiposobre||''-''||p.prv_local||''-''||NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(p.prv_local, 22), ''0'') AS NUMERO_PAQUETE,';
                qry := qry|| '        ''RC.'' AS OPERACION, ';
                qry := qry|| '        ''ECH'' as MOVIMIENTO, ';
                qry := qry|| '        TO_CHAR(p.prv_fechadep, ''YYYYMMDD'') as IDPAREO, ';
                qry := qry|| '        P.PRV_FECHAVTA AS FECHA_DOCUMENTO, ';
                qry := qry|| '        NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (813) and tp.vta_ccodigo = ''9''),''COP'') AS MONEDA, ';
                qry := qry|| '        NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (813) and tp.vta_ccodigo = ''11''),''O002'') AS SOCIEDAD, ';
                qry := qry|| '        sum(p.prv_montosobre + p.prv_montodif) AS MONTO, ';
                qry := qry|| '        P.PRV_FECHAVTA AS FECHA_VENTA, ';
                qry := qry|| '        SYSDATE AS FECHA_CONTABLE, ';
                qry := qry|| '        sys_guid() as ID_GUID, ';
                qry := qry|| '        NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(p.prv_local, 22), ''0'') AS BP,';
                qry := qry|| '        p.prv_local AS MLOCAL, ';
                qry := qry|| '        ''POR ENVIAR'' AS ESTADO, ';
                qry := qry|| '        ''RECAUDACION-'' ||TO_CHAR(P.PRV_FECHAVTA, ''YYYYMMDD'') || ''-'' ||TO_CHAR(p.prv_fechadep, ''YYYYMMDD'')||''-''||p.prv_tiposobre as DESCRIPCION, ';
                qry := qry|| '        ''0'' AS NUMDEPOSITO, ';
                qry := qry|| '        ''0'' AS N_IDPAREO_SAP, ';
                qry := qry|| '        p.prv_tiposobre AS A_TIPOGROUP_SAP, ';
                qry := qry|| '        ''0'' as N_MLOCAL_DETALLE ';
                qry := qry|| ' From vta_facoprd p ';
                qry := qry|| ' left join SAP_ENVIADOS_FACO e  ';
                qry := qry|| ' on ''REC-''||TO_CHAR(P.PRV_FECHAVTA,''YYYYMMDD'')||''-''||TO_CHAR(p.prv_fechadep,''YYYYMMDD'')||''-''||p.prv_tiposobre||''-''||p.prv_local||''-''||NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(p.prv_local, 22), ''0'') = e.a_numero_paquete  ';
                qry := qry|| ' where e.a_numero_paquete is null  ';
                if (TIPO_FECHA = 'D_FECHA_VENTA') then
                  qry := qry|| '    and p.PRV_FECHAVTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||''' ';
                else
                  qry := qry|| '    and p.prv_fechadep between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||''' ';
                end if;
                qry := qry|| '    and p.prv_tiporec = ''F8'' ';
                qry := qry|| '    and p.prv_tiposobre = ''EFE'' ';
                IF (ID_LOCAL<>0) THEN
                     qry := qry || ' AND p.prv_local = '''||ID_LOCAL||'''  '; 
                END IF;
                qry := qry|| '  group by p.prv_local, p.prv_fechadep, P.PRV_FECHAVTA,p.prv_tiposobre ';
 
         END IF; 
         IF (ESTADO='EN PROCESO DE ENVIO') THEN
                QRY := QRY || '  select '''||id_busqueda||''', ';
                QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
                QRY := QRY || '  ''RC.'' as OPERACION,  ';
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
                QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p ';
                QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND to_date(to_char(e.n_idpareo),''yyyymmdd'') between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                END IF;
                QRY := QRY || ' AND p.mov_tipomov = ''RS''  ';
                QRY := QRY || ' AND e.a_movimiento=''ECH''  ';
                QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
         END IF; 
         IF (ESTADO='ENVIADO A SAP') THEN
                QRY := QRY || '  select '''||id_busqueda||''', ';
                QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
                QRY := QRY || '  ''RC.'' as OPERACION,  ';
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
                QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p ';
                QRY := QRY || ' where e.a_estado=''ENVIANDO'' ';
                IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND to_date(to_char(e.n_idpareo),''yyyymmdd'') between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                END IF;
                QRY := QRY || ' AND p.mov_tipomov = ''RS''  ';
                QRY := QRY || ' AND e.a_movimiento=''ECH''  ';
                QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;   
         IF (ESTADO='CON ERROR EN SAP') THEN
                QRY := QRY || '  select '''||id_busqueda||''', ';
                QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
                QRY := QRY || '  ''RC.'' as OPERACION,  ';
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
                QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p,VTA_SAP_ENVIALOG_FACO l ';
                QRY := QRY || ' where e.a_estado=''CON ERROR EN SAP'' ';
                QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND to_date(to_char(e.n_idpareo),''yyyymmdd'') between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                END IF;
                QRY := QRY || ' AND p.mov_tipomov = ''RS''  ';
                QRY := QRY || ' AND e.a_movimiento=''ECH''  ';
                QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
         END IF;
         IF (ESTADO='CON EXITO EN SAP') THEN
                QRY := QRY || '  select '''||id_busqueda||''', ';
                QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
                QRY := QRY || '  ''RC.'' as OPERACION,  ';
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
                QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p,VTA_SAP_ENVIALOG_FACO l ';
                QRY := QRY || ' where e.a_estado=''PROCESADO OK EN SAP'' ';
                QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND to_date(to_char(e.n_idpareo),''yyyymmdd'') between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                END IF;
                QRY := QRY || ' AND p.mov_tipomov = ''RS''  ';
                QRY := QRY || ' AND e.a_movimiento=''ECH''  ';
                QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
         END IF;
     DBMS_OUTPUT.put_line (QRY);
     EXECUTE IMMEDIATE QRY;
     END IF;   
             
    IF (ID_OPERACION=1)  THEN -- 1 Vendedor/Cajero VC
         IF (ESTADO='POR ENVIAR') THEN                         
                    QRY := QRY || '  select '''||id_busqueda||''',  ';
                    QRY := QRY || '         a.NUMERO_PAQUETE, ';
                    QRY := QRY || '         a.OPERACION,  ';
                    QRY := QRY || '         a.MOVIMIENTO,  ';
                    QRY := QRY || '         a.IDPAREO,  ';
                    QRY := QRY || '         TO_CHAR(TO_DATE(a.FECHA_DOCUMENTO,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
                    QRY := QRY || '         a.MONEDA,  ';
                    QRY := QRY || '         a.SOCIEDAD,  ';
                    QRY := QRY || '         a.MONTO,  ';
                    QRY := QRY || '         TO_CHAR(TO_DATE(a.FECHA_VENTA,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
                    QRY := QRY || '         a.FECHA_CONTABLE,  ';
                    QRY := QRY || '         a.ID_GUID,  ';
                    QRY := QRY || '         a.BP,  ';
                    QRY := QRY || '         a.MLOCAL,  ';
                    QRY := QRY || '         a.ESTADO,  ';
                    QRY := QRY || '         a.DESCRIPCION,  ';
                    QRY := QRY || '         a.NUMDEPOSITO,  ';
                    QRY := QRY || '         a.NUMERO_SAP,  ';
                    QRY := QRY || '         a.A_TIPOGROUP_SAP,  ';
                    QRY := QRY || '         a.DESCRIPCION_PROBLEMA  ';
                    QRY := QRY || '     from ( select ''COM-VC-''||TO_CHAR(d.ven_fecha,''YYYYMMDD'')||''-''||d.ven_local||''-''||d.ven_rut AS NUMERO_PAQUETE,  ';
                    QRY := QRY || '                   ''COMPENSA'' as OPERACION,  ';
                    QRY := QRY || '                   ''VC'' as MOVIMIENTO,  ';
                    QRY := QRY || '                   ''0'' as IDPAREO,  ';
                    QRY := QRY || '                   TO_CHAR(d.ven_fecha,''YYYY-MM-DD'') as FECHA_DOCUMENTO,  ';
                    QRY := QRY || '                   ''COP'' AS MONEDA,  ';
                    QRY := QRY || '                   ''O002'' AS SOCIEDAD,  ';
                    QRY := QRY || '                   sum(d.ven_monto) as MONTO,  ';
                    QRY := QRY || '                   TO_CHAR(d.ven_fecha,''YYYY-MM-DD'') AS FECHA_VENTA,  ';                    
                    QRY := QRY || '                   TO_DATE(trunc(d.ven_fecha), ''DD-MM-RRRR'') AS FECHA_CONTABLE, '; --CCG cambio fecha venta igual a fecha contable                   
                    QRY := QRY || '                   sys_guid() AS ID_GUID,  ';
                    QRY := QRY || '                   NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(d.ven_local,1),''0'') AS BP,  ';
                    QRY := QRY || '                   d.ven_local AS MLOCAL,  ';
                    QRY := QRY || '                   ''POR ENVIAR'' AS ESTADO,  ';
                    QRY := QRY || '                   ''COMPENSACION-VC-''||TO_CHAR(d.ven_fecha,''YYYYMMDD'')||''-''||d.ven_local||''-''||d.ven_rut AS DESCRIPCION,  ';
                    QRY := QRY || '                   ''0'' AS NUMDEPOSITO, ';
                    QRY := QRY || '                   ''0'' AS NUMERO_SAP, ';
                    QRY := QRY || '                   ''0'' AS DESCRIPCION_PROBLEMA, ';
                    QRY := QRY || '                   ''0'' AS A_TIPOGROUP_SAP ';
                    QRY := QRY || '              from vta_facodifvend d  ';
                    IF (ID_LOCAL<>0) THEN
                         QRY := QRY || ' where d.ven_local = '''||ID_LOCAL||'''  '; 
                         QRY := QRY || '   AND d.ven_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';                                                 
                    ELSE                    
                         QRY := QRY || ' where d.ven_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';                         
                    END IF;
                    QRY := QRY || ' group by d.ven_rut,d.ven_local,d.ven_fecha having sum(d.ven_monto)<>0 ) a  ';
                    QRY := QRY || ' left join SAP_ENVIADOS_FACO e  ';
                    QRY := QRY || ' on a.NUMERO_PAQUETE=e.a_numero_paquete  ';
                    QRY := QRY || ' where e.a_numero_paquete is null  ';       
          END IF;
         IF (ESTADO='EN PROCESO DE ENVIO') THEN
                    QRY := QRY || '  select '''||id_busqueda||''',  ';
                    QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                    QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                    QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                    QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p ';
                    QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                    IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                    QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                       ELSE --FECHA_CONTABLE
                         QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    END IF;
                    IF (ID_LOCAL<>0) THEN
                         QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                    END IF;                
                    QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
                    QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
         END IF;
         IF (ESTADO='ENVIADO A SAP') THEN
                    QRY := QRY || '  select '''||id_busqueda||''',  ';
                    QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                    QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                    QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                    QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p ';
                    QRY := QRY || ' where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                      QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 ELSE --FECHA_CONTABLE
                    QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                    IF (ID_LOCAL<>0) THEN
                         QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                    END IF;
                    QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
                    QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;   
         IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || ' where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                      QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                 QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
                 QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF; 
         IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || ' where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                 QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';    
                 ELSE --FECHA_CONTABLE
                      QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                      QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
                 QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
        DBMS_OUTPUT.put_line (QRY);  
        EXECUTE IMMEDIATE QRY;    
     END IF;
        
    IF (ID_OPERACION=3) THEN  -- 3 Carta Aviso  CA 
          IF (ESTADO='POR ENVIAR') THEN 
                    QRY := QRY || '  select '''||id_busqueda||''',  ';
                    QRY := QRY || '  a.NUMERO_PAQUETE AS NUMERO_PAQUETE,  ';
                    QRY := QRY || '  a.OPERACION,  ';
                    QRY := QRY || '  a.MOVIMIENTO,  ';
                    QRY := QRY || '  a.IDPAREO,  ';
                    QRY := QRY || '  TO_CHAR(TO_DATE(a.FECHA_DOCUMENTO,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
                    QRY := QRY || '  a.MONEDA,  ';
                    QRY := QRY || '  a.SOCIEDAD,  ';
                    QRY := QRY || '  a.MONTO,  ';
                    QRY := QRY || '  TO_CHAR(TO_DATE(a.FECHA_VENTA,''YYYY-MM-DD''),''DD-MON-YYYY''),  ';
                    QRY := QRY || '  a.FECHA_CONTABLE,  ';
                    QRY := QRY || '  a.ID_GUID,  ';
                    QRY := QRY || '  a.BP,  ';
                    QRY := QRY || '  a.MLOCAL,  ';
                    QRY := QRY || '  a.ESTADO,  ';
                    QRY := QRY || '  a.DESCRIPCION,  ';
                    QRY := QRY || '  a.NUMDEPOSITO,  ';
                    QRY := QRY || '  a.NUMERO_SAP,  ';
                    QRY := QRY || '  a.A_TIPOGROUP_SAP,  ';
                    QRY := QRY || '  a.DESCRIPCION_PROBLEMA  ';
                    QRY := QRY || '  from (SELECT ''COM-CA-''||TO_CHAR(A.MOV_FECHA,''YYYYMMDD'')||''-''||A.MOV_LOCAL AS NUMERO_PAQUETE,  ';
                    QRY := QRY || '  ''COMPENSA'' as OPERACION,  ';
                    QRY := QRY || '  ''CA'' as MOVIMIENTO,  ';
                    QRY := QRY || '  ''0'' as IDPAREO,  ';
                    QRY := QRY || '  TO_CHAR(A.MOV_FECHA,''YYYY-MM-DD'') as FECHA_DOCUMENTO,  ';
                    QRY := QRY || '  ''COP'' AS MONEDA,  ';
                    QRY := QRY || '  ''O002'' AS SOCIEDAD,  ';
                    QRY := QRY || '  SUM(A.MOV_MONTO) AS MONTO,  ';
                    QRY := QRY || '  TO_CHAR(A.MOV_FECHA,''YYYY-MM-DD'') AS FECHA_VENTA,  ';
                    QRY := QRY || '  TO_DATE(trunc(A.MOV_FECHA), ''DD-MM-RRRR'') AS FECHA_CONTABLE, '; --CCG cambio fecha venta igual a fecha contable                   
                    QRY := QRY || '  sys_guid() AS ID_GUID,  ';                   
                    QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(A.MOV_LOCAL,3),''0'') AS BP,  ';
                    QRY := QRY || '  A.MOV_LOCAL AS MLOCAL,  ';
                    QRY := QRY || '  ''POR ENVIAR'' AS ESTADO,  ';
                    QRY := QRY || '  ''COMPENSACION-CA-''||TO_CHAR(A.MOV_FECHA,''YYYYMMDD'')||''-''||A.MOV_LOCAL AS DESCRIPCION,  ';
                    QRY := QRY || '  ''0'' AS NUMDEPOSITO, ';
                    QRY := QRY || '  ''0'' AS NUMERO_SAP, ';
                    QRY := QRY || '  ''0'' AS DESCRIPCION_PROBLEMA, ';
                    QRY := QRY || '  ''0'' A_TIPOGROUP_SAP  ';
                    QRY := QRY || '  FROM VTA_FACOCARTAAVISO a  ';
                    IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                         QRY := QRY || ' where a.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    ELSE --FECHA_CONTABLE
                         QRY := QRY || ' where a.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    END IF;
                    IF (ID_LOCAL<>0) THEN
                         QRY := QRY || ' and a.mov_local = '''||ID_LOCAL||'''  ';                         
                    END IF;
                    QRY := QRY || ' AND a.mov_regul=''S''  ';
                    QRY := QRY || ' AND A.MOV_TIPO_PAGO<>51  ';   --modificacion
                    QRY := QRY || ' GROUP BY A.MOV_LOCAL,A.MOV_FECHA having SUM(A.MOV_MONTO)<>0 ) a  ';
                    QRY := QRY || ' left join SAP_ENVIADOS_FACO e  ';
                    QRY := QRY || ' on a.NUMERO_PAQUETE=e.a_numero_paquete  ';
                    QRY := QRY || ' where e.a_numero_paquete is null  ';
           END IF;
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                    QRY := QRY || '  select '''||id_busqueda||''',  ';
                    QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                    QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                    QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                    QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p ';
                    QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                    IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                         QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                       ELSE --FECHA_CONTABLE
                         QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    END IF;
                    IF (ID_LOCAL<>0) THEN
                         QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                    END IF;                   
                    QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
                    QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
           END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p ';
                 QRY := QRY || ' where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                      QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 ELSE --FECHA_CONTABLE
                      QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                      QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
                 QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
           END IF;  
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || ' where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                      QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                      QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                      QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
                 QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF; 
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || ' where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                      QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';   
                 ELSE --FECHA_CONTABLE
                      QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                      QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
                 QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
           END IF;
        DBMS_OUTPUT.put_line (QRY);  
        EXECUTE IMMEDIATE QRY;    
      END IF; 

    IF (ID_OPERACION =8) THEN  -- 8 Diferencia no Imputable DI
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov ||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || ' m.vta_tipomov as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || '  TO_DATE(trunc(m.vta_mov_fecha), ''DD-MM-RRRR'') AS D_FECHA_CONTABLE, '; --CCG cambio fecha venta igual a fecha contable                 
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''13''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''14''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov ||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(m.mov_monto)) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = '''||ID_OPERACION||'''  ';
                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto<>0 ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                    QRY := QRY || '  select '''||id_busqueda||''',  ';
                    QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                    QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                    QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                    QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p ';
                    QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                    IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                         QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    ELSE --FECHA_CONTABLE
                         QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    END IF;
                    IF (ID_LOCAL<>0) THEN
                         QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                    END IF;                
                    QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
                    QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                    QRY := QRY || '  select '''||id_busqueda||''',  ';
                    QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                    QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                    QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                    QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p ';
                    QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                    IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                      QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                    ELSE --FECHA_CONTABLE
                        QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    END IF;
                    IF (ID_LOCAL<>0) THEN
                        QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                    END IF;
                 QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
                    QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
           END IF;  
          IF (ESTADO='CON ERROR EN SAP') THEN
                    QRY := QRY || '  select '''||id_busqueda||''',  ';
                    QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                    QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                    QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                    QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p,VTA_SAP_ENVIALOG_FACO l ';
                    QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                    QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                    IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                         QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    ELSE --FECHA_CONTABLE
                      QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                     END IF;
                     IF (ID_LOCAL<>0) THEN
                        QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                     END IF;
                 QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
                 QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF; 
          IF (ESTADO='CON EXITO EN SAP') THEN
                    QRY := QRY || '  select '''||id_busqueda||''',  ';
                    QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                    QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                    QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                    QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                    QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                    QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                    QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                    QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p,VTA_SAP_ENVIALOG_FACO l ';
                    QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                    QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                    IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                      QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';   
                    ELSE --FECHA_CONTABLE
                         QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    END IF;
                    IF (ID_LOCAL<>0) THEN
                         QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                    END IF;
                 QRY := QRY || ' AND p.mov_tipomov = e.a_movimiento ';
                 QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
           END IF;
        DBMS_OUTPUT.put_line (QRY);  
        EXECUTE IMMEDIATE QRY;               
      END IF;

    IF (ID_OPERACION =601) THEN  ----Evento Novios/Bebes + (Código del evento) CREN
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''EN''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''EN'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = 801 and tp.vta_ccodigo = ''13''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = 801 and tp.vta_ccodigo = ''15''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''EN''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(-1*abs(m.mov_monto))) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 1  ';


                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CREN'' ';
                -- QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CREN'' ';   
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CREN'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CREN'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;         
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
      END IF;

    IF (ID_OPERACION =650) THEN  --Canjes CMR
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CCMR''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''CCMR'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = 850 and tp.vta_ccodigo = ''13''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = 850 and tp.vta_ccodigo = ''15''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''CCMR''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(-1*abs(m.mov_monto))) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 50  ';


                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCCMR'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCCMR'' ';    
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCCMR'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCCMR'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;        
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
      END IF;

    IF (ID_OPERACION =651) THEN  --CXC Chartis/Linio
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CCL''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''CCL'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''CCL''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(-1*abs(m.mov_monto))) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd, m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 51  ';


                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCCL'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCCL'' ';   
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCCL'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCCL'' ';
                 QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;         
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
    END IF;

    IF (ID_OPERACION =653) THEN  --Gasto Tienda
          IF (ESTADO='POR ENVIAR') THEN
                 DBMS_OUTPUT.put_line ('GASTO TIENDA...');
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''GT''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local||''-''||m.ven_ccodigo_cebe||''-''||to_char(m.mov_fechareg,''yyyymmdd'') as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''GT'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || ' NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';  --CCG
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''GT''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local||''-''||m.ven_ccodigo_cebe||''-''||to_char(m.mov_fechareg,''yyyymmdd'') AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || ' NVL(PKG_FACO_F8_INT_SAP.OBTIENE_CEBE(m.ven_ccodigo_cebe), ''0'') AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';                                        
                 QRY := QRY || '   (sum(m.mov_monto)) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd, m.mov_fechareg as mov_fechareg, ';
                 QRY := QRY || '   m.vta_ccodigo_cebe as ven_ccodigo_cebe ';  
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 53  ';


                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg, m.vta_ccodigo_cebe) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRGT'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRGT'' ';   
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRGT'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRGT'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;         
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
    END IF;
    
    IF (ID_OPERACION =654) THEN  ----Convenio Nielasen
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CN''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local||''-''||to_char(m.mov_fechareg,''mmdd'') as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''CN'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''CN''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local||''-''||to_char(m.mov_fechareg,''mmdd'') AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(-1*abs(m.mov_monto))) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 54  ';


                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCN'' ';
                -- QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCN'' ';   
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCN'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCN'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;         
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
      END IF;

    IF (ID_OPERACION =655) THEN  --Cierre Admr. CAD
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CAD''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''CAD'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''CAD''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(-1*abs(m.mov_monto))) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 55  ';


                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCAD'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCAD'' ';    
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCAD'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCAD'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;        
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
      END IF;

    IF (ID_OPERACION =657) THEN  --Faltantes Inferiores a $6.000 FI
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''FI''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''FI'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''FI''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(-1*abs(m.mov_monto))) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd, m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 57  ';


                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRFI'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRFI'' ';   
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRFI'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRFI'' ';
                 QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;         
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
    END IF;

    IF (ID_OPERACION =658) THEN  --Bases Ult. Día BUD
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''BUD''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''BUD'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''BUD''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(m.mov_monto)) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd, m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 58  ';


                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRBUD'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRBUD'' ';   
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRBUD'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRBUD'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;         
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
    END IF;
    
    IF (ID_OPERACION =659) THEN  ----CUENTA PUENTE CANJE PUNTOS GIFT CRCPG 
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CPG''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''CPG'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''CPG''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(-1*abs(m.mov_monto))) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 59  ';


                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCPG'' ';
                -- QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCPG'' ';   
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCPG'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCPG'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;         
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
      END IF;

    IF (ID_OPERACION =660) THEN  --Eventos Promociones
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''EP''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''EP'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''EP''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(-1*abs(m.mov_monto))) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 60  ';


                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CREP'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CREP'' ';    
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CREP'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CREP'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;        
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
      END IF;

    IF (ID_OPERACION =661) THEN  --Gasto. Asum. Falabella.com
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''GAF''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local||''-''||m.ven_ccodigo_cebe as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''GAF'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''GAF''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local||''-''||m.ven_ccodigo_cebe AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_CEBE(m.ven_ccodigo_cebe), ''0'') AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(-1*abs(m.mov_monto))) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd, m.mov_fechareg as mov_fechareg, ';
                 QRY := QRY || '   m.vta_ccodigo_cebe as ven_ccodigo_cebe '; 
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 61  ';

                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order, m.mov_fechavb, m.mov_fecha, m.mov_fechareg, m.vta_ccodigo_cebe) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRGAF'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRGAF'' ';   
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRGAF'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                -- QRY := QRY || ' from SAP_ENVIADOS_FACO e,vta_facoconcepdif p,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e, VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRGAF'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;         
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
    END IF;

    IF (ID_OPERACION =662) THEN  --Comvenio Fondefal
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CF''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''CF'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''CF''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(m.mov_monto)) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd, m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 62  ';


                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCF'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCF'' ';   
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCF'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCF'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;         
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
    END IF;
    
    IF (ID_OPERACION =663) THEN  ----Factura por Cobrar Venta Empresa
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''FCV''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''FCV'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''FCV''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(m.mov_monto)) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 63  ';


                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRFCV'' ';
                -- QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRFCV'' ';   
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRFCV'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRFCV'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;         
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
      END IF;

    IF (ID_OPERACION =665) THEN  --Atesoramiento
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''PRO''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''PRO'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''PRO''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   (sum(-1*abs(m.mov_monto))) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 65  ';


                 QRY := QRY || ' group by m.mov_local, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRPRO'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRPRO'' ';    
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRPRO'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRPRO'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;        
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
      END IF;
      
    IF (ID_OPERACION =666) THEN  --Ajuste AMEX
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 -- CCG CAMBIO **SIGUIENTE LINEA**
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CA''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local||''-''||to_char(m.mov_fechareg,''mmdd'')||''-''||m.llave_sap as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''CA'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''CA''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  NVL(m.llave_sap,''0'') AS A_TIPOGROUP_SAP '; --CCG CAMBIO
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   m.mov_llave_sap as llave_sap, '; --CCG CAMBIO
                 QRY := QRY || '   sum(m.mov_monto) as ven_monto, '; --CCG CAMBIO
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 66  ';

                   -- CCG CAMBIO m.mov_llave_sap, **ENTRE m.mov_local, y p.mov_tipomov, LINEA SIGUIENTE 

                 QRY := QRY || ' group by m.mov_local, m.mov_llave_sap, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCA'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCA'' ';    
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCA'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCA'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;        
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
    END IF;
      
    IF (ID_OPERACION =667) THEN  --Ajuste DINERS
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CD''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local||''-''||to_char(m.mov_fechareg,''mmdd'')||''-''||m.llave_sap as A_NUMERO_PAQUETE,   ';
                -- QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CD''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''CD'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''CD''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';                 
                 QRY := QRY || '  NVL(m.llave_sap,''0'') AS A_TIPOGROUP_SAP '; --CCG CAMBIO
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   m.mov_llave_sap as llave_sap, '; --CCG CAMBIO
                 QRY := QRY || '   sum(m.mov_monto) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 67  ';

                 --CCG CAMBIO m.mov_llave_sap, en el group by
                 QRY := QRY || ' group by m.mov_local, m.mov_llave_sap, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCD'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCD'' ';    
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCD'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCD'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;        
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
    END IF;
      
    IF (ID_OPERACION =668) THEN  --Ajuste OTRAS
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CO''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local||''-''||to_char(m.mov_fechareg,''mmdd'')||''-''||m.llave_sap as A_NUMERO_PAQUETE,   ';
                 --QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CO''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''CO'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''CO''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  NVL(m.llave_sap,''0'') AS A_TIPOGROUP_SAP '; --CCG CAMBIO
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   m.mov_llave_sap as llave_sap, '; --CCG CAMBIO
                 QRY := QRY || '   sum(m.mov_monto) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 68  ';

                 --CCG CAMBIO m.mov_llave_sap en group by
                 QRY := QRY || ' group by m.mov_local, m.mov_llave_sap, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCO'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCO'' ';    
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCO'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCO'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;        
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
    END IF;
      
      
    IF (ID_OPERACION =669) THEN  --Ajuste CMR
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CMR''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local||''-''||to_char(m.mov_fechareg,''mmdd'')||''-''||m.llave_sap as A_NUMERO_PAQUETE,   ';
                 --QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CMR''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''CMR'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''CMR''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';                 
                 QRY := QRY || '  NVL(m.llave_sap,''0'') AS A_TIPOGROUP_SAP '; --CCG CAMBIO
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   m.mov_llave_sap as llave_sap, '; --CCG CAMBIO
                 QRY := QRY || '   sum(m.mov_monto) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 69  ';

                 --CCG CAMBIO m.mov_llave_sap, en group by
                 QRY := QRY || ' group by m.mov_local, m.mov_llave_sap, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCMR'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCMR'' ';    
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCMR'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCMR'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;        
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
    END IF;
      
    IF (ID_OPERACION =670) THEN  --Ajuste PRIVADAS
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 --QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CP''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''CP''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local||''-''||to_char(m.mov_fechareg,''mmdd'')||''-''||m.llave_sap as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''CP'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''CP''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  NVL(m.llave_sap,''0'') AS A_TIPOGROUP_SAP '; --CCG CAMBIO
                 --QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   m.mov_llave_sap as llave_sap, '; --CCG CAMBIO
                 QRY := QRY || '   sum(m.mov_monto) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 70  ';

                 -- CCG m.mov_llave_sap en Group by
                 QRY := QRY || ' group by m.mov_local, m.mov_llave_sap, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCP'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCP'' ';    
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCP'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRCP'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;        
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
    END IF;
      
    IF (ID_OPERACION =671) THEN  --Giros ACH
          IF (ESTADO='POR ENVIAR') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  a.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || ' a.A_TIPOGROUP_SAP,  ';
                 QRY := QRY || ' a.A_DESCRIPCION_PROBLEMA  ';
                 QRY := QRY || ' from (SELECT ''COM-''||m.vta_tipomov||''ACH''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local||''-''||to_char(m.mov_fechareg,''mmdd'')||''-''||m.llave_sap as A_NUMERO_PAQUETE,   ';
                 QRY := QRY || ' ''COMPENSA'' as A_OPERACION,   ';
                 QRY := QRY || '  m.vta_tipomov||''ACH'' as A_MOVIMIENTO,   ';
                 QRY := QRY || ' ''0'' as N_IDPAREO,   ';
                 QRY := QRY || ' m.mov_fechareg AS D_FECHA_CONTABLE,  ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''9''), ''COP'') as C_MONEDA,   ';
                 QRY := QRY || ' NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (800 + m.vta_order) and tp.vta_ccodigo = ''11''),''O002'') as A_SOCIEDAD,   ';
                 QRY := QRY || ' m.ven_monto as M_MONTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_DOCUMENTO,   ';
                 QRY := QRY || ' m.vta_mov_fecha as D_FECHA_VENTA,   ';
                 QRY := QRY || ' sys_guid() as A_ID_GUID,   ';
                 QRY := QRY || '  NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(m.ven_local,'''||ID_OPERACION||'''),''0'') AS A_BP,  ';
                 QRY := QRY || ' m.ven_local AS N_MLOCAL,   ';
                 QRY := QRY || ' ''POR ENVIAR'' AS A_ESTADO,   ';
                 QRY := QRY || ' ''COMPENSACION-''||m.vta_tipomov||''ACH''||''-''||to_char(m.vta_mov_fecha,''yyyymmdd'')||''-''||m.ven_local||''-''||to_char(m.mov_fechareg,''mmdd'') AS A_DESCRIPCION,   ';
                 QRY := QRY || ' ''0'' AS N_NUMDEPOSITO, ';
                 QRY := QRY || '  ''0'' AS A_NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_DESCRIPCION_PROBLEMA, ';
                 QRY := QRY || '  m.llave_sap AS A_TIPOGROUP_SAP ';
                 QRY := QRY || ' FROM vta_facolocales l,   ';
                 QRY := QRY || '  (select m.mov_fechavb AS vta_mov_fechavb,  ';
                 QRY := QRY || '   m.mov_local as ven_local, ';
                 QRY := QRY || '   m.mov_llave_sap as llave_sap, ';                 
                 QRY := QRY || '   (sum(m.mov_monto)) as ven_monto, ';
                 QRY := QRY || '   p.mov_tipomov as vta_tipomov, ';
                 QRY := QRY || '   (p.vta_order) as vta_order, ';
                 QRY := QRY || '   m.mov_fecha AS vta_mov_fecha, ';
                 QRY := QRY || '   -1 as mov_montoprd,m.mov_fechareg as mov_fechareg ';
                 QRY := QRY || '   from vta_facomovdet m, vta_facoconcepdif p ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' Where m.mov_fecha between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 QRY := QRY || ' and p.mov_tipomov = m.MOV_TIPOMOV ';
                 QRY := QRY || ' and m.mov_regul = ''S'' ';
                 QRY := QRY || ' and p.vta_coddif   = ''6''  ';
                 QRY := QRY || ' and m.MOV_NUMNC = 71  ';


                 QRY := QRY || ' group by m.mov_local, m.mov_llave_sap, p.mov_tipomov, p.vta_order,m.mov_fechavb,m.mov_fecha,m.mov_fechareg) m   ';
                 QRY := QRY || ' Where l.vta_cod_local = m.ven_local and m.ven_monto <> 0 and L.VTA_ESTADO_LOCAL=''V'' ';
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' and m.ven_local = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' ) a  ';
                 QRY := QRY || ' left jOIN SAP_ENVIADOS_FACO e on a.A_NUMERO_PAQUETE=e.a_numero_paquete where e.a_numero_paquete is null   ';
          END IF; 
          IF (ESTADO='EN PROCESO DE ENVIO') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || ' where e.a_estado=''POR ENVIAR A SAP'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                   QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                   QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRACH'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='ENVIADO A SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  ''0'' as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e ';
                 QRY := QRY || '  where e.a_estado=''ENVIANDO'' ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRACH'' ';    
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  ';
          END IF;
          IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRACH'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;
          IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || '  e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || '  e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || '  l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || ' AND e.a_movimiento = ''CRACH'' ';
                 --QRY := QRY || ' AND p.vta_coddif   = '''||ID_OPERACION||'''  '; 
          END IF;        
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;               
    END IF;

    /* inicio query de reporte */
    IF (ID_OPERACION =99) THEN
        IF (ESTADO='EN PROCESO DE ENVIO') THEN
                    QRY := QRY || 'select '''||id_busqueda||''',  ';
                    QRY := QRY || 'e.a_numero_paquete AS NUMERO_PAQUETE,  ';
                    QRY := QRY || '''COMPENSA'' as OPERACION,  ';
                    QRY := QRY || 'e.a_movimiento as MOVIMIENTO,  ';
                    QRY := QRY || '''0'' as IDPAREO,  ';
                    QRY := QRY || 'e.d_fecha_documento as FECHA_DOCUMENTO,  ';
                    QRY := QRY || 'e.a_moneda AS MONEDA,  ';
                    QRY := QRY || 'e.a_sociedad AS SOCIEDAD,  ';
                    QRY := QRY || 'e.n_monto as MONTO,  ';
                    QRY := QRY || 'e.d_fecha_venta AS FECHA_VENTA,  ';
                    QRY := QRY || 'e.d_fecha_contable as FECHA_CONTABLE,  ';
                    QRY := QRY || 'e.a_id_guid AS ID_GUID,  ';
                    QRY := QRY || 'e.a_bp AS BP,  ';
                    QRY := QRY || 'e.n_mlocal AS MLOCAL,  ';
                    QRY := QRY || '''EN PROCESO DE ENVIO'' AS ESTADO,  ';
                    QRY := QRY || 'e.a_descripcion AS DESCRIPCION, ';
                    QRY := QRY || 'e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                    QRY := QRY || '''0'' as NUMERO_SAP, ';
                    QRY := QRY || '''0'' AS A_TIPOGROUP_SAP, ';
                    QRY := QRY || '''0'' as DESCRIPCION_PROBLEMA ';
                    QRY := QRY || 'from SAP_ENVIADOS_FACO e,vta_facoconcepdif p ';
                    QRY := QRY || 'where e.a_estado=''POR ENVIAR A SAP'' ';
                    IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                    QRY := QRY || 'AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                       ELSE --FECHA_CONTABLE
                         QRY := QRY || 'AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    END IF;
                    IF (ID_LOCAL<>0) THEN
                         QRY := QRY || 'AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                    END IF;                
                    QRY := QRY || 'AND p.mov_tipomov = e.a_movimiento ';
                    QRY := QRY || 'AND p.vta_coddif in (1,11,3,8,7,17,20,13,14,18,19,21,615) ';
                    
                    QRY := QRY || 'UNION ALL ';
                 
                    QRY := QRY || 'select '''||id_busqueda||''',  ';
                    QRY := QRY || 'e.a_numero_paquete AS NUMERO_PAQUETE,  ';
                    QRY := QRY || '''COMPENSA'' as OPERACION,  ';
                    QRY := QRY || 'e.a_movimiento as MOVIMIENTO,  ';
                    QRY := QRY || '''0'' as IDPAREO,  ';
                    QRY := QRY || 'e.d_fecha_documento as FECHA_DOCUMENTO,  ';
                    QRY := QRY || 'e.a_moneda AS MONEDA,  ';
                    QRY := QRY || 'e.a_sociedad AS SOCIEDAD,  ';
                    QRY := QRY || 'e.n_monto as MONTO,  ';
                    QRY := QRY || 'e.d_fecha_venta AS FECHA_VENTA,  ';
                    QRY := QRY || 'e.d_fecha_contable as FECHA_CONTABLE,  ';
                    QRY := QRY || 'e.a_id_guid AS ID_GUID,  ';
                    QRY := QRY || 'e.a_bp AS BP,  ';
                    QRY := QRY || 'e.n_mlocal AS MLOCAL,  ';
                    QRY := QRY || '''EN PROCESO DE ENVIO'' AS ESTADO,  ';
                    QRY := QRY || 'e.a_descripcion AS DESCRIPCION, ';
                    QRY := QRY || 'e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                    QRY := QRY || '''0'' as NUMERO_SAP, ';
                    QRY := QRY || '''0'' AS A_TIPOGROUP_SAP, ';
                    QRY := QRY || '''0'' as DESCRIPCION_PROBLEMA ';
                    QRY := QRY || 'from SAP_ENVIADOS_FACO e ';
                    QRY := QRY || 'where e.a_estado=''POR ENVIAR A SAP'' ';
                    IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || 'AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    ELSE --FECHA_CONTABLE
                       QRY := QRY || 'AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    END IF;
                    IF (ID_LOCAL<>0) THEN
                       QRY := QRY || 'AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                     END IF;
                     QRY := QRY || 'AND e.a_movimiento in (''CRCHEQ'',''CRTBK'',''CRPRO'',''CRCMR'',''CRDEV'') ';
        END IF;
        IF (ESTADO='ENVIADO A SAP') THEN
                    QRY := QRY || 'select '''||id_busqueda||''', ';
                    QRY := QRY || 'e.a_numero_paquete AS NUMERO_PAQUETE, ';
                    QRY := QRY || '''COMPENSA'' as OPERACION, ';
                    QRY := QRY || 'e.a_movimiento as MOVIMIENTO, ';
                    QRY := QRY || '''0'' as IDPAREO, ';
                    QRY := QRY || 'e.d_fecha_documento as FECHA_DOCUMENTO, ';
                    QRY := QRY || 'e.a_moneda AS MONEDA, ';
                    QRY := QRY || 'e.a_sociedad AS SOCIEDAD, ';
                    QRY := QRY || 'e.n_monto as MONTO, ';
                    QRY := QRY || 'e.d_fecha_venta AS FECHA_VENTA, ';
                    QRY := QRY || 'e.d_fecha_contable as FECHA_CONTABLE, ';
                    QRY := QRY || 'e.a_id_guid AS ID_GUID, ';
                    QRY := QRY || 'e.a_bp AS BP, ';
                    QRY := QRY || 'e.n_mlocal AS MLOCAL, ';
                    QRY := QRY || '''EN PROCESO DE ENVIO'' AS ESTADO, ';
                    QRY := QRY || 'e.a_descripcion AS DESCRIPCION, ';
                    QRY := QRY || 'e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                    QRY := QRY || '''0'' as NUMERO_SAP, ';
                    QRY := QRY || '''0'' AS A_TIPOGROUP_SAP, ';
                    QRY := QRY || '''0'' as DESCRIPCION_PROBLEMA ';
                    QRY := QRY || 'from SAP_ENVIADOS_FACO e,vta_facoconcepdif p ';
                    QRY := QRY || 'where e.a_estado=''ENVIANDO'' ';
                    IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                    QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                       ELSE --FECHA_CONTABLE
                         QRY := QRY || 'AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    END IF;
                    IF (ID_LOCAL<>0) THEN
                         QRY := QRY || 'AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                    END IF;                
                    QRY := QRY || 'AND p.mov_tipomov = e.a_movimiento ';
                    QRY := QRY || 'AND p.vta_coddif in (1,11,3,8,7,17,20,13,14,18,19,21,615) ';
                    
                    QRY := QRY || 'UNION ALL ';
                    
                    QRY := QRY || 'select '''||id_busqueda||''',  ';
                    QRY := QRY || 'e.a_numero_paquete AS NUMERO_PAQUETE,  ';
                    QRY := QRY || '''COMPENSA'' as OPERACION,  ';
                    QRY := QRY || 'e.a_movimiento as MOVIMIENTO,  ';
                    QRY := QRY || '''0'' as IDPAREO,  ';
                    QRY := QRY || 'e.d_fecha_documento as FECHA_DOCUMENTO,  ';
                    QRY := QRY || 'e.a_moneda AS MONEDA,  ';
                    QRY := QRY || 'e.a_sociedad AS SOCIEDAD,  ';
                    QRY := QRY || 'e.n_monto as MONTO,  ';
                    QRY := QRY || 'e.d_fecha_venta AS FECHA_VENTA,  ';
                    QRY := QRY || 'e.d_fecha_contable as FECHA_CONTABLE,  ';
                    QRY := QRY || 'e.a_id_guid AS ID_GUID,  ';
                    QRY := QRY || 'e.a_bp AS BP,  ';
                    QRY := QRY || 'e.n_mlocal AS MLOCAL,  ';
                    QRY := QRY || '''ENVIADO A SAP'' AS ESTADO,  ';
                    QRY := QRY || 'e.a_descripcion AS DESCRIPCION, ';
                    QRY := QRY || 'e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                    QRY := QRY || '''0'' as NUMERO_SAP, ';
                    QRY := QRY || '''0'' AS A_TIPOGROUP_SAP, ';
                    QRY := QRY || '''0'' as DESCRIPCION_PROBLEMA ';
                    QRY := QRY || 'from SAP_ENVIADOS_FACO e ';
                    QRY := QRY || 'where e.a_estado=''ENVIANDO'' ';
                    IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                        QRY := QRY || 'AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    ELSE --FECHA_CONTABLE
                        QRY := QRY || 'AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                    END IF;
                    IF (ID_LOCAL<>0) THEN
                        QRY := QRY || 'AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                    END IF;
                    QRY := QRY || 'AND e.a_movimiento in (''CRCHEQ'',''CRTBK'',''CRPRO'',''CRCMR'',''CRDEV'') ';
                     
        END IF;  
        IF (ESTADO='CON ERROR EN SAP') THEN
                 QRY := QRY || 'select '''||id_busqueda||''', ';
                 QRY := QRY || 'e.a_numero_paquete AS NUMERO_PAQUETE, ';
                 QRY := QRY || '''COMPENSA'' as OPERACION, ';
                 QRY := QRY || 'e.a_movimiento as MOVIMIENTO, ';
                 QRY := QRY || '''0'' as IDPAREO, ';
                 QRY := QRY || 'e.d_fecha_documento as FECHA_DOCUMENTO, ';
                 QRY := QRY || 'e.a_moneda AS MONEDA, ';
                 QRY := QRY || 'e.a_sociedad AS SOCIEDAD, ';
                 QRY := QRY || 'e.n_monto as MONTO, ';
                 QRY := QRY || 'e.d_fecha_venta AS FECHA_VENTA, ';
                 QRY := QRY || 'e.d_fecha_contable as FECHA_CONTABLE, ';
                 QRY := QRY || 'e.a_id_guid AS ID_GUID, ';
                 QRY := QRY || 'e.a_bp AS BP, ';
                 QRY := QRY || 'e.n_mlocal AS MLOCAL, ';
                 QRY := QRY || '''CON ERROR EN SAP'' AS ESTADO, ';
                 QRY := QRY || 'e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || 'e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || 'l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || 'l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || 'from SAP_ENVIADOS_FACO e,vta_facoconcepdif p,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || 'where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || 'AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                      QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                 QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || 'AND e.n_mlocal = '''||ID_LOCAL||''' ';                         
                 END IF;
                 QRY := QRY || 'AND p.mov_tipomov = e.a_movimiento ';
                 QRY := QRY || 'AND p.vta_coddif in (1,11,3,8,7,17,20,13,14,18,19,21,615)  ';
                 
                 QRY := QRY || 'UNION ALL ';
                 
                 QRY := QRY || '  select '''||id_busqueda||''',  ';
                 QRY := QRY || '  e.a_numero_paquete AS NUMERO_PAQUETE,  ';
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
                 QRY := QRY || '  ''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || '  l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || ' from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || '  where e.a_estado=''CON ERROR EN SAP'' ';
                 QRY := QRY || ' AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                       QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  '; 
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                    QRY := QRY || ' AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || 'AND e.a_movimiento in (''CRCHEQ'',''CRTBK'',''CRPRO'',''CRCMR'',''CRDEV'') ';

        END IF;  
        IF (ESTADO='CON EXITO EN SAP') THEN
                 QRY := QRY || 'select '''||id_busqueda||''', ';
                 QRY := QRY || 'e.a_numero_paquete AS NUMERO_PAQUETE, ';
                 QRY := QRY || '''COMPENSA'' as OPERACION, ';
                 QRY := QRY || 'e.a_movimiento as MOVIMIENTO, ';
                 QRY := QRY || '''0'' as IDPAREO, ';
                 QRY := QRY || 'e.d_fecha_documento as FECHA_DOCUMENTO, ';
                 QRY := QRY || 'e.a_moneda AS MONEDA, ';
                 QRY := QRY || 'e.a_sociedad AS SOCIEDAD, ';
                 QRY := QRY || 'e.n_monto as MONTO, ';
                 QRY := QRY || 'e.d_fecha_venta AS FECHA_VENTA, ';
                 QRY := QRY || 'e.d_fecha_contable as FECHA_CONTABLE, ';
                 QRY := QRY || 'e.a_id_guid AS ID_GUID, ';
                 QRY := QRY || 'e.a_bp AS BP, ';
                 QRY := QRY || 'e.n_mlocal AS MLOCAL, ';
                 QRY := QRY || '''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || 'e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || 'e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || 'l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || 'l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || 'from SAP_ENVIADOS_FACO e,vta_facoconcepdif p,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || 'where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || 'AND e.a_id_guid=l.a_guid_sap ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                 QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';    
                 ELSE --FECHA_CONTABLE
                      QRY := QRY || 'AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                      QRY := QRY || 'AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || 'AND p.mov_tipomov = e.a_movimiento ';
                 QRY := QRY || 'AND p.vta_coddif in (1,11,3,8,7,17,20,13,14,18,19,21,615)  '; 
                 
                 QRY := QRY || 'UNION ALL ';
                 
                 QRY := QRY || 'select '''||id_busqueda||''',  ';
                 QRY := QRY || 'e.a_numero_paquete AS NUMERO_PAQUETE,  ';
                 QRY := QRY || '''COMPENSA'' as OPERACION,  ';
                 QRY := QRY || 'e.a_movimiento as MOVIMIENTO,  ';
                 QRY := QRY || '''0'' as IDPAREO,  ';
                 QRY := QRY || 'e.d_fecha_documento as FECHA_DOCUMENTO,  ';
                 QRY := QRY || 'e.a_moneda AS MONEDA,  ';
                 QRY := QRY || 'e.a_sociedad AS SOCIEDAD,  ';
                 QRY := QRY || 'e.n_monto as MONTO,  ';
                 QRY := QRY || 'e.d_fecha_venta AS FECHA_VENTA,  ';
                 QRY := QRY || 'e.d_fecha_contable as FECHA_CONTABLE,  ';
                 QRY := QRY || 'e.a_id_guid AS ID_GUID,  ';
                 QRY := QRY || 'e.a_bp AS BP,  ';
                 QRY := QRY || 'e.n_mlocal AS MLOCAL,  ';
                 QRY := QRY || '''CON EXITO EN SAP'' AS ESTADO, ';
                 QRY := QRY || 'e.a_descripcion AS DESCRIPCION, ';
                 QRY := QRY || 'e.n_NUMDEPOSITO AS NUMDEPOSITO, ';
                 QRY := QRY || 'l.a_numero_sap as NUMERO_SAP, ';
                 QRY := QRY || '''0'' AS A_TIPOGROUP_SAP, ';
                 QRY := QRY || 'l.a_descripcion_problema as DESCRIPCION_PROBLEMA ';
                 QRY := QRY || 'from SAP_ENVIADOS_FACO e,VTA_SAP_ENVIALOG_FACO l ';
                 QRY := QRY || 'where e.a_estado=''PROCESADO OK EN SAP'' ';
                 QRY := QRY || 'AND e.a_id_guid=l.a_guid_sap  ';
                 IF (TIPO_FECHA='FECHA_DOCUMENTO' OR TIPO_FECHA='FECHA_VENTA')THEN
                     QRY := QRY || ' AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 ELSE --FECHA_CONTABLE
                     QRY := QRY || 'AND e.D_FECHA_VENTA between '''||FECHA_DESDE||''' and '''||FECHA_HASTA||'''  ';
                 END IF;
                 IF (ID_LOCAL<>0) THEN
                     QRY := QRY || 'AND e.n_mlocal = '''||ID_LOCAL||'''  ';                         
                 END IF;
                 QRY := QRY || 'AND e.a_movimiento in (''CRCHEQ'',''CRTBK'',''CRPRO'',''CRCMR'',''CRDEV'') ';
                  
        END IF;  
    
        DBMS_OUTPUT.put_line (QRY);
        EXECUTE IMMEDIATE QRY;
    END IF;  
    /* fin query de reporte */
            
     DBMS_OUTPUT.put_line (QRY);                         
     COMMIT;     
           
     RESULTADO:=id_busqueda;
     return RESULTADO;
      
   END PRC_INS_SEL_DOC_CONTAB7;
 
  FUNCTION FNC_BORRA_BUSQUEDA (ID_BUSQUEDA VARCHAR2) return VARCHAR2 as
  -- Author  : Luis Poblete
  -- Created : 14-02-2018 18:26:28
  -- Purpose : Funcion Borra la busqueda por id
    resp   VARCHAR2(20);
  begin
     resp := 'OK';  
     delete from VTA_ENVIOCONTAB_FACO where c_idbusqueda = ID_BUSQUEDA;
     commit;    
     return resp;
  exception when others then
    resp := 'ERROR';
    return resp;
  end FNC_BORRA_BUSQUEDA;

  PROCEDURE PRC_INS_SAP_ENVIADOS(A_NUMERO_PAQUETE varchar2,
                                  A_OPERACION varchar2,
                                  A_MOVIMIENTO varchar2,
                                  N_IDPAREO NUMBER,
                                  D_FECHA_DOCUMENTO date,
                                  A_MONEDA varchar2,
                                  A_SOCIEDAD varchar2,
                                  N_MONTO NUMBER,
                                  D_FECHA_VENTA date,
                                  D_FECHA_CONTABLE date,
                                  A_ID_GUID varchar2,
                                  A_BP varchar2,
                                  N_MLOCAL NUMBER,
                                  A_ESTADO varchar2,
                                  A_DESCRIPCION varchar2,
                                  N_NUMDEPOSITO NUMBER,
                                  N_IDPAREO_SAP NUMBER,
                                  A_TIPOGROUP_SAP VARCHAR2) as 
     -- Author  : Luis Poblete
     -- Created : 18-06-2019
     -- Purpose : Procedimiento que envia registros para enviar a SAP
     
   begin 
     
   IF (A_ESTADO='POR ENVIAR')THEN
    INSERT INTO SAP_ENVIADOS_FACO(A_NUMERO_PAQUETE
                                ,A_OPERACION
                                ,A_MOVIMIENTO
                                ,N_IDPAREO
                                ,D_FECHA_DOCUMENTO
                                ,A_MONEDA
                                ,A_SOCIEDAD
                                ,N_MONTO
                                ,D_FECHA_VENTA
                                ,D_FECHA_CONTABLE
                                ,A_ID_GUID
                                ,A_BP
                                ,N_MLOCAL
                                ,A_ESTADO
                                ,A_DESCRIPCION
                                ,N_NUMDEPOSITO
                                ,D_FECHA_INSERCION
                                ,D_FECHA_UPDATE
                                ,N_IDPAREO_SAP
                                ,A_TIPOGROUP_SAP)
                                             VALUES
                                                  (A_NUMERO_PAQUETE
                                                   ,A_OPERACION
                                                  ,A_MOVIMIENTO
                                                  ,N_IDPAREO
                                                  ,D_FECHA_DOCUMENTO
                                                  ,A_MONEDA
                                                  ,A_SOCIEDAD
                                                  ,N_MONTO
                                                  ,D_FECHA_VENTA
                                                  ,D_FECHA_CONTABLE
                                                  ,A_ID_GUID
                                                  ,A_BP
                                                  ,N_MLOCAL
                                                  ,'POR ENVIAR A SAP'
                                                  ,A_DESCRIPCION
                                                  ,N_NUMDEPOSITO
                                                  ,TRUNC(SYSDATE)
                                                  ,TRUNC(SYSDATE)
                                                  ,N_IDPAREO_SAP
                                                  ,A_TIPOGROUP_SAP);
           COMMIT;
           
   END IF;          
   END PRC_INS_SAP_ENVIADOS;
   



  PROCEDURE PRC_LOGCAB_F8(A_NUM_PAQ IN VARCHAR2,
                        A_TIPO_OPERACION VARCHAR2, 
                        XML_CABECERA_DOCUMENTO OUT CLOB)
AS
     -- Author  : Luis Poblete
     -- Created : 16-06-2019
     -- Purpose : Procedimiento que genera estructura cabecera xml para el envioa SAP.
     -- Modificado: Gonzalo Cona, cambio en la estrctura del xml(23-08-2019)

CABECERA   varchar2(1000);
BEGIN

IF (A_TIPO_OPERACION='RECAUDACION')THEN
  
       select '<GUID>'||SAP.a_id_guid||'</GUID>'||
              '<TextoCabecera>'||SAP.A_OPERACION ||''|| SAP.A_MOVIMIENTO||'</TextoCabecera>'||
              '<ClaseDocumento>'||'NA'||'</ClaseDocumento>'||
              '<FechaDocumento>'||TO_CHAR(SAP.D_FECHA_DOCUMENTO,'yyyy-MM-dd')||'</FechaDocumento>'||    
              '<FechaContDocumento>'||SUBSTR(SAP.N_IDPAREO, 1, 4)||'-'||SUBSTR(SAP.N_IDPAREO, 5, 2)||'-'||SUBSTR(SAP.N_IDPAREO, 7, 2)||'</FechaContDocumento>'||   
              '<Sociedad>'||SAP.A_SOCIEDAD||'</Sociedad>'||
              '<Ejercicio>'||TO_CHAR(TO_DATE(SAP.N_IDPAREO,'yyyy-MM-dd'), 'yyyy')||'</Ejercicio>'||
              '<MesContable>'||TO_CHAR(TO_DATE(SAP.N_IDPAREO,'yyyy-MM-dd'), 'MM')||'</MesContable>'||      
              '<NombreUsuario>NA</NombreUsuario>'||    
              '<NumeroDocumento>NA</NumeroDocumento>'||
              '<TipoCambio>NA</TipoCambio>'|| 
              '<ClaveMoneda>'||SAP.A_MONEDA||'</ClaveMoneda>' into CABECERA
              from SAP_ENVIADOS_FACO SAP
               WHERE SAP.a_id_guid=A_NUM_PAQ and rownum <= 1;
       XML_CABECERA_DOCUMENTO:= CABECERA;
            
ELSE    --A_TIPO_OPERACION='COMPENSACION'

       select '<GUID>'||SAP.a_id_guid||'</GUID>'||
              '<NormaPresentacionCuentas>'||'NA'||'</NormaPresentacionCuentas>'||
              '<TextoCabecera>'||SAP.N_MLOCAL||'/'|| SAP.A_MOVIMIENTO||'</TextoCabecera>'||
              '<ClaseDocumento>'||'NA'||'</ClaseDocumento>'||
              '<FechaDocumento>'||TO_CHAR(SAP.D_FECHA_DOCUMENTO,'yyyy-MM-dd')||'</FechaDocumento>'||    
              '<FechaContDocumento>'||TO_CHAR(SAP.D_FECHA_CONTABLE,'yyyy-MM-dd')||'</FechaContDocumento>'||   
              '<Sociedad>'||SAP.A_SOCIEDAD||'</Sociedad>'||
              '<Ejercicio>'||TO_CHAR(SAP.D_FECHA_CONTABLE,'yyyy')||'</Ejercicio>'||
              '<MesContable>'||TO_CHAR(SAP.D_FECHA_CONTABLE,'MM')||'</MesContable>'||      
              '<NombreUsuario>NA</NombreUsuario>'||    
              '<NumeroDocumento>NA</NumeroDocumento>'||
              '<TipoCambio>NA</TipoCambio>'|| 
              '<ClaveMoneda>'||SAP.A_MONEDA||'</ClaveMoneda>' into CABECERA
         from SAP_ENVIADOS_FACO SAP
               WHERE SAP.a_id_guid=A_NUM_PAQ and rownum <= 1;
       XML_CABECERA_DOCUMENTO:= CABECERA;

END IF; 
end PRC_LOGCAB_F8;


  PROCEDURE PRC_LOGDET_F8(A_NUM_PAQ  IN VARCHAR2,
                        XML_DETALLE_DOCUMENTO OUT CLOB)
AS
     -- Author  : Luis Poblete
     -- Created : 18-06-2019
     -- Purpose : Procedimiento que genera estructura Detalle xml para el envioa SAP.
     -- modificado: Gonzalo Cona, se cambia la estructura de salida
     
    CURSOR DETALLES_ITEM_UN_DETALLE
  IS
   select SAP.N_MONTO AS MONTO_NETO,
       SAP.N_MLOCAL AS CentroCosto,
       SAP.A_DESCRIPCION AS TextoPosicion,
       SAP.A_BP AS NumeroDeudor,
       SAP.A_MOVIMIENTO AS Movimiento,
       NVL(SAP.A_TIPOGROUP_SAP,'0') AS Tipogroup 
        from SAP_ENVIADOS_FACO SAP
         WHERE SAP.a_id_guid=A_NUM_PAQ and rownum <= 1;
     

    MONTO_NETO        VARCHAR2(24);
    CentroCosto       VARCHAR2(10);
    TextoPosicion     VARCHAR2(50);    
    NumeroDeudor      VARCHAR2(10);
    Movimiento        VARCHAR2(10);
    Tipogroup         VARCHAR2(50); 
    ITEM XMLTYPE;
    
    CLAVE_BANCO   VARCHAR2(20);
    RUT           VARCHAR2(20);
    CTA_BANCO     VARCHAR2(20);
    POBLACION     VARCHAR2(50);
    CALLE         VARCHAR2(50);
    NOMBRE_ACH    VARCHAR2(50);
    MAIL          VARCHAR2(50);
    TRATAMIENTO   VARCHAR2(50);
    REGION        VARCHAR2(50);
    TIPO_NIF      VARCHAR2(50);
    -- INI xintec-nruz 16-12-2026 FCDVT-66: Clave control bancos del Giro ACH (01 Corriente / 08 Ahorros)
    CTRL_BANCOS   VARCHAR2(15);
    -- FIN xintec-nruz 16-12-2026 FCDVT-66
    APARTADO      VARCHAR2(50);
    
    COD_ATORIZA  VARCHAR2(50);
    TARJETA      VARCHAR2(50);
    CONTADOR_APARTADO NUMBER;

    
BEGIN
       SELECT XMLElement("Detalle") into ITEM from dual;  
       OPEN DETALLES_ITEM_UN_DETALLE;
        LOOP
          FETCH DETALLES_ITEM_UN_DETALLE
          INTO MONTO_NETO,
          CentroCosto,
          TextoPosicion,
          NumeroDeudor,
          Movimiento,
          Tipogroup;
          
          EXIT
          
               WHEN DETALLES_ITEM_UN_DETALLE%NOTFOUND;
                  IF (Movimiento='CRACH') THEN
                         
                         
                        IF Tipogroup <> '0' then
                          --************************************************************************
                             -- INI xintec-nruz 16-12-2026 FCDVT-66: se agrega t.mov_control_bancos -> CTRL_BANCOS
                             SELECT t.mov_clave_banco, t.mov_rut, t.mov_cta_bco, t.mov_pobl,
                                    t.mov_calle, t.mov_nombre_ach, t.mov_email, t.Mov_Prefijo,
                                    -- antes: t.Mov_Region, t.Mov_Tipo_Nif
                                    t.Mov_Region, t.Mov_Tipo_Nif, t.mov_control_bancos
                                    INTO
                                    CLAVE_BANCO, RUT, CTA_BANCO, POBLACION,
                                    CALLE, NOMBRE_ACH, MAIL, TRATAMIENTO,
                                    -- antes: REGION, TIPO_NIF
                                    REGION, TIPO_NIF, CTRL_BANCOS
                              FROM vta_facomovdet t where t.MOV_NUMNC = 71 AND t.MOV_LLAVE_SAP=Tipogroup;
                             -- FIN xintec-nruz 16-12-2026 FCDVT-66
                              
                              select Count(trim (t.vta_xglosa)) INTO CONTADOR_APARTADO 
                                 from vta_facoparam t,vta_facomovdet d
                                       Where t.vta_ccodtipo > 50183 and t.vta_ccodtipo <= 50216
                                             and d.MOV_NUMNC = 71 and d.MOV_LLAVE_SAP=Tipogroup
                                             and d.Mov_Region=t.vta_ccodigo and rownum <= 1;
                           --************************************************************************                  
                        ELSE  
                                    CLAVE_BANCO := '';
                                    RUT := '';
                                    CTA_BANCO := '';
                                    POBLACION := '';
                                    CALLE := '';
                                    NOMBRE_ACH := ''; 
                                    MAIL := '';
                                    TRATAMIENTO := '';
                                    REGION := '';
                                    TIPO_NIF := '';
                                    -- INI xintec-nruz 16-12-2026 FCDVT-66: limpia la Clave control bancos
                                    CTRL_BANCOS := '';
                                    -- FIN xintec-nruz 16-12-2026 FCDVT-66
                                    CONTADOR_APARTADO := 0;
                        END IF; 
                                                                                                        
                          IF (CONTADOR_APARTADO=0) THEN
                             APARTADO:='SIN DATA';
                          ELSE
                            --SOLICITUD COLOMBIA, TRUNCAR GLOSA HASTA LARGO 10  FECHA 08012020
                            select trim (SUBSTR(t.vta_xglosa, 1, 10)) INTO APARTADO 
                                 from vta_facoparam t,vta_facomovdet d
                                       Where t.vta_ccodtipo > 50183 and t.vta_ccodtipo <= 50216
                                             and d.MOV_NUMNC = 71 and d.MOV_LLAVE_SAP=Tipogroup
                                             and d.Mov_Region=t.vta_ccodigo and rownum <= 1;
                          END IF;
                          
                          POBLACION := COLUMNA_REEMPLAZAR(POBLACION);
                          MAIL := COLUMNA_REEMPLAZAR(MAIL);
                          APARTADO := COLUMNA_REEMPLAZAR(APARTADO);
                          
                          
                            --Query que crea la plantilla para el detalle POR GENERAR OJO 
                            select XMLElement("Item",
                                   XMLElement("ImporteMonedaDoc",MONTO_NETO),
                                   XMLElement("CentroCosto",CentroCosto),
                                   XMLElement("NumeroPosicion",1),
                                   XMLElement("TextoPosicion",TextoPosicion),
                                   XMLElement("NumeroDeudor",NumeroDeudor),
                                   XMLElement("Tratamiento",TRATAMIENTO),
                                   XMLElement("Nombre",NOMBRE_ACH),
                                   XMLElement("Calle",CALLE),
                                   XMLElement("Poblacion",POBLACION), --POBLACION
                                   XMLElement("E_mail",MAIL), --MAIL
                                   XMLElement("Clave_De_Banco",CLAVE_BANCO),
                                   XMLElement("CuentaBancaria",CTA_BANCO),
                                   XMLElement("NumeroRutCliente",RUT),
                                   XMLElement("Apartado",APARTADO), --APARTADO                              
                                   XMLElement("TipoNIF",TIPO_NIF),                               
                                   XMLElement("Region",REGION),                                
                                   -- INI xintec-nruz 16-12-2026 FCDVT-66: tag ClaveControlBancos PROVISIONAL, confirmar nombre y posicion con SAP
                                   -- antes: XMLElement("PersonaFisica",'')
                                   XMLElement("PersonaFisica",''),
                                   XMLElement("ClaveControlBancos",CTRL_BANCOS)
                                   -- FIN xintec-nruz 16-12-2026 FCDVT-66
                                   ) into ITEM
                                    FROM DUAL;

                                   XML_DETALLE_DOCUMENTO:= ITEM.getclobval();
                      -- Modificacion gasto tienda             
                                   
                   ELSIF (Movimiento='CRGT')THEN
                   
                       select XMLElement("Item",
                                     XMLElement("ImporteMonedaDoc",MONTO_NETO),              
                                     XMLElement("CentroCosto",Tipogroup),                  
                                     XMLElement("NumeroPosicion",1),                         
                                     XMLElement("TextoPosicion",TextoPosicion),              
                                     XMLElement("NumeroDeudor",NumeroDeudor),                
                                     XMLElement("Tratamiento",''),                           
                                     XMLElement("Nombre",''),                                
                                     XMLElement("Calle",''),                                 
                                     XMLElement("Poblacion",''),                             
                                     XMLElement("E_mail",''),                                
                                     XMLElement("Clave_De_Banco",''),                        
                                     XMLElement("CuentaBancaria",''),                        
                                     XMLElement("NumeroRutCliente",''),                      
                                     XMLElement("Apartado",''),                              
                                     XMLElement("TipoNIF",''),                               
                                     XMLElement("Region",''),                                
                                     XMLElement("PersonaFisica",'')                          
                                     ) into ITEM
                                      FROM DUAL;
                                    XML_DETALLE_DOCUMENTO:= ITEM.getclobval();
                   
                   
                       ELSIF (Movimiento='CRCA')THEN
                       
                       /*SELECT t.mov_clave_banco INTO CLAVE_BANCO from vta_facomovdet t where t.MOV_NUMNC = 66 AND t.MOV_LLAVE_SAP=Tipogroup;
                       SELECT t.mov_numaprobacion_co INTO COD_ATORIZA from vta_facomovdet t where t.MOV_NUMNC = 66 AND t.MOV_LLAVE_SAP=Tipogroup;
                       SELECT t.mov_numtarjeta_co INTO TARJETA from vta_facomovdet t where t.MOV_NUMNC = 66 AND t.MOV_LLAVE_SAP=Tipogroup;*/
                                                                                                                          
                       IF Tipogroup <> '0' then
                          --************************************************************************
                          SELECT t.mov_clave_banco,
                                  t.mov_numaprobacion_co,
                                  t.mov_numtarjeta_co 
                           INTO
                                  CLAVE_BANCO,
                                  COD_ATORIZA,
                                  TARJETA
                          from vta_facomovdet t where t.MOV_NUMNC = 66 AND t.MOV_LLAVE_SAP=Tipogroup;
                          --************************************************************************                  
                        ELSE  
                                    CLAVE_BANCO := '';
                                    COD_ATORIZA := '0';
                                    TARJETA := '0';
                        END IF; 
                       
                                                                    
                       select XMLElement("Item",
                                     XMLElement("ImporteMonedaDoc",MONTO_NETO),              
                                     XMLElement("CentroCosto",CentroCosto),                  
                                     XMLElement("NumeroPosicion",1),                         
                                     XMLElement("TextoPosicion",TextoPosicion||'-'||COD_ATORIZA||'-'||TARJETA),              
                                     XMLElement("NumeroDeudor",NumeroDeudor),                
                                     XMLElement("Tratamiento",''),                           
                                     XMLElement("Nombre",''),                                
                                     XMLElement("Calle",''),                                 
                                     XMLElement("Poblacion",''),                             
                                     XMLElement("E_mail",''),                                
                                     XMLElement("Clave_De_Banco",''),                        
                                     XMLElement("CuentaBancaria",''),                        
                                     XMLElement("NumeroRutCliente",''),                      
                                     XMLElement("Apartado",''),                              
                                     XMLElement("TipoNIF",''),                               
                                     XMLElement("Region",''),                                
                                     XMLElement("PersonaFisica",'')                          
                                     ) into ITEM
                                      FROM DUAL;
                                    XML_DETALLE_DOCUMENTO:= ITEM.getclobval();                                                              

                 ELSIF (Movimiento='CRCD')THEN
                       
                     /*SELECT t.mov_clave_banco INTO CLAVE_BANCO from vta_facomovdet t where t.MOV_NUMNC = 67 AND t.MOV_LLAVE_SAP=Tipogroup;
                       SELECT t.mov_numaprobacion_co INTO COD_ATORIZA from vta_facomovdet t where t.MOV_NUMNC = 67 AND t.MOV_LLAVE_SAP=Tipogroup;
                       SELECT t.mov_numtarjeta_co INTO TARJETA from vta_facomovdet t where t.MOV_NUMNC = 67 AND t.MOV_LLAVE_SAP=Tipogroup;*/
                                                                                             
                        IF Tipogroup <> '0' then
                          --************************************************************************
                          SELECT t.mov_clave_banco, 
                                 t.mov_numaprobacion_co, 
                                 t.mov_numtarjeta_co
                               INTO 
                                 CLAVE_BANCO,
                                 COD_ATORIZA,
                                 TARJETA                        
                               from vta_facomovdet t where t.MOV_NUMNC = 67 AND t.MOV_LLAVE_SAP=Tipogroup;
                          --************************************************************************                  
                          ELSE  
                               CLAVE_BANCO := '';
                               COD_ATORIZA := '0';
                               TARJETA := '0';
                          END IF; 
                   
                       select XMLElement("Item",
                                     XMLElement("ImporteMonedaDoc",MONTO_NETO),              
                                     XMLElement("CentroCosto",CentroCosto),                  
                                     XMLElement("NumeroPosicion",1),                         
                                     XMLElement("TextoPosicion",TextoPosicion||'-'||COD_ATORIZA||'-'||TARJETA),              
                                     XMLElement("NumeroDeudor",NumeroDeudor),                
                                     XMLElement("Tratamiento",''),                           
                                     XMLElement("Nombre",''),                                
                                     XMLElement("Calle",''),                                 
                                     XMLElement("Poblacion",''),                             
                                     XMLElement("E_mail",''),                                
                                     XMLElement("Clave_De_Banco",''),                        
                                     XMLElement("CuentaBancaria",''),                        
                                     XMLElement("NumeroRutCliente",''),                      
                                     XMLElement("Apartado",''),                              
                                     XMLElement("TipoNIF",''),                               
                                     XMLElement("Region",''),                                
                                     XMLElement("PersonaFisica",'')                          
                                     ) into ITEM
                                      FROM DUAL;
                                    XML_DETALLE_DOCUMENTO:= ITEM.getclobval();
                                    
                 ELSIF (Movimiento='CRCO')THEN
                       
                       /*SELECT t.mov_clave_banco INTO CLAVE_BANCO from vta_facomovdet t where t.MOV_NUMNC = 68 AND t.MOV_LLAVE_SAP=Tipogroup;
                       SELECT t.mov_numaprobacion_co INTO COD_ATORIZA from vta_facomovdet t where t.MOV_NUMNC = 68 AND t.MOV_LLAVE_SAP=Tipogroup;
                       SELECT t.mov_numtarjeta_co INTO TARJETA from vta_facomovdet t where t.MOV_NUMNC = 68 AND t.MOV_LLAVE_SAP=Tipogroup;*/
                                                                                            
                       IF Tipogroup <> '0' then
                          --************************************************************************                      
                           SELECT t.mov_clave_banco,
                                  t.mov_numaprobacion_co,
                                  t.mov_numtarjeta_co
                           INTO 
                                  CLAVE_BANCO,
                                  COD_ATORIZA,
                                  TARJETA
                           from vta_facomovdet t where t.MOV_NUMNC = 68 AND t.MOV_LLAVE_SAP=Tipogroup;                            
                          --************************************************************************                  
                          ELSE  
                               CLAVE_BANCO := '';
                               COD_ATORIZA := '0';
                               TARJETA := '0';
                          END IF;
                                                                 
                       select XMLElement("Item",
                                     XMLElement("ImporteMonedaDoc",MONTO_NETO),              
                                     XMLElement("CentroCosto",CentroCosto),                  
                                     XMLElement("NumeroPosicion",1),                         
                                     XMLElement("TextoPosicion",TextoPosicion||'-'||COD_ATORIZA||'-'||TARJETA),              
                                     XMLElement("NumeroDeudor",NumeroDeudor),                
                                     XMLElement("Tratamiento",''),                           
                                     XMLElement("Nombre",''),                                
                                     XMLElement("Calle",''),                                 
                                     XMLElement("Poblacion",''),                             
                                     XMLElement("E_mail",''),                                
                                     XMLElement("Clave_De_Banco",''),                        
                                     XMLElement("CuentaBancaria",''),                        
                                     XMLElement("NumeroRutCliente",''),                      
                                     XMLElement("Apartado",''),                              
                                     XMLElement("TipoNIF",''),                               
                                     XMLElement("Region",''),                                
                                     XMLElement("PersonaFisica",'')                          
                                     ) into ITEM
                                      FROM DUAL;
                                    XML_DETALLE_DOCUMENTO:= ITEM.getclobval();
                                    
                ELSIF (Movimiento='CRCMR')THEN
                       
                       /*SELECT t.mov_clave_banco INTO CLAVE_BANCO from vta_facomovdet t where t.MOV_NUMNC = 69 AND t.MOV_LLAVE_SAP=Tipogroup;
                       SELECT t.mov_numaprobacion_co INTO COD_ATORIZA from vta_facomovdet t where t.MOV_NUMNC = 69 AND t.MOV_LLAVE_SAP=Tipogroup;
                       SELECT t.mov_numtarjeta_co INTO TARJETA from vta_facomovdet t where t.MOV_NUMNC = 69 AND t.MOV_LLAVE_SAP=Tipogroup;*/
                                                                     
                        IF Tipogroup <> '0' then
                          --************************************************************************                      
                              SELECT t.mov_clave_banco,
                                     t.mov_numaprobacion_co,
                                     t.mov_numtarjeta_co
                              INTO 
                                     CLAVE_BANCO,
                                     COD_ATORIZA,
                                     TARJETA 
                               from vta_facomovdet t where t.MOV_NUMNC = 69 AND t.MOV_LLAVE_SAP=Tipogroup;                            
                          --************************************************************************                  
                          ELSE  
                               CLAVE_BANCO := '';
                               COD_ATORIZA := '0';
                               TARJETA := '0';
                          END IF;
                                          
                       select XMLElement("Item",
                                     XMLElement("ImporteMonedaDoc",MONTO_NETO),              
                                     XMLElement("CentroCosto",CentroCosto),                  
                                     XMLElement("NumeroPosicion",1),                         
                                     XMLElement("TextoPosicion",TextoPosicion||'-'||COD_ATORIZA||'-'||TARJETA),              
                                     XMLElement("NumeroDeudor",NumeroDeudor),                
                                     XMLElement("Tratamiento",''),                           
                                     XMLElement("Nombre",''),                                
                                     XMLElement("Calle",''),                                 
                                     XMLElement("Poblacion",''),                             
                                     XMLElement("E_mail",''),                                
                                     XMLElement("Clave_De_Banco",''),                        
                                     XMLElement("CuentaBancaria",''),                        
                                     XMLElement("NumeroRutCliente",''),                      
                                     XMLElement("Apartado",''),                              
                                     XMLElement("TipoNIF",''),                               
                                     XMLElement("Region",''),                                
                                     XMLElement("PersonaFisica",'')                          
                                     ) into ITEM
                                      FROM DUAL;
                                    XML_DETALLE_DOCUMENTO:= ITEM.getclobval();                                                                         
                                    
 ELSIF (Movimiento='CRCP')THEN
                       
                       /*SELECT t.mov_clave_banco INTO CLAVE_BANCO from vta_facomovdet t where t.MOV_NUMNC = 70 AND t.MOV_LLAVE_SAP=Tipogroup;
                       SELECT t.mov_numaprobacion_co INTO COD_ATORIZA from vta_facomovdet t where t.MOV_NUMNC = 70 AND t.MOV_LLAVE_SAP=Tipogroup;
                       SELECT t.mov_numtarjeta_co INTO TARJETA from vta_facomovdet t where t.MOV_NUMNC = 70 AND t.MOV_LLAVE_SAP=Tipogroup;*/
                       
                       IF Tipogroup <> '0' then
                          --************************************************************************
                          SELECT t.mov_clave_banco,
                              t.mov_numaprobacion_co,
                              t.mov_numtarjeta_co
                          INTO CLAVE_BANCO,
                              COD_ATORIZA,
                              TARJETA
                          from vta_facomovdet t where t.MOV_NUMNC = 70 AND t.MOV_LLAVE_SAP=Tipogroup;  
                          --************************************************************************                  
                       ELSE  
                              CLAVE_BANCO := '';
                              COD_ATORIZA := '0';
                              TARJETA := '0';                               
                       END IF; 
                                                                 
                       select XMLElement("Item",
                                     XMLElement("ImporteMonedaDoc",MONTO_NETO),              
                                     XMLElement("CentroCosto",CentroCosto),                  
                                     XMLElement("NumeroPosicion",1),                         
                                     XMLElement("TextoPosicion",TextoPosicion||'-'||COD_ATORIZA||'-'||TARJETA),              
                                     XMLElement("NumeroDeudor",NumeroDeudor),                
                                     XMLElement("Tratamiento",''),                           
                                     XMLElement("Nombre",''),                                
                                     XMLElement("Calle",''),                                 
                                     XMLElement("Poblacion",''),                             
                                     XMLElement("E_mail",''),                                
                                     XMLElement("Clave_De_Banco",''),                        
                                     XMLElement("CuentaBancaria",''),                        
                                     XMLElement("NumeroRutCliente",''),                      
                                     XMLElement("Apartado",''),                              
                                     XMLElement("TipoNIF",''),                               
                                     XMLElement("Region",''),                                
                                     XMLElement("PersonaFisica",'')                          
                                     ) into ITEM
                                      FROM DUAL;
                                    XML_DETALLE_DOCUMENTO:= ITEM.getclobval();                                    
                                                                                                  
                   ELSE
                      --Query que crea la plantilla para el detalle generico 
                            select XMLElement("Item",
                                   XMLElement("ImporteMonedaDoc",MONTO_NETO),              
                                   XMLElement("CentroCosto",CentroCosto),                  
                                   XMLElement("NumeroPosicion",1),                         
                                   XMLElement("TextoPosicion",TextoPosicion),              
                                   XMLElement("NumeroDeudor",NumeroDeudor),                
                                   XMLElement("Tratamiento",''),                           
                                   XMLElement("Nombre",''),                                
                                   XMLElement("Calle",''),                                 
                                   XMLElement("Poblacion",''),                             
                                   XMLElement("E_mail",''),                                
                                   XMLElement("Clave_De_Banco",''),                        
                                   XMLElement("CuentaBancaria",''),                        
                                   XMLElement("NumeroRutCliente",''),                      
                                   XMLElement("Apartado",''),                              
                                   XMLElement("TipoNIF",''),                               
                                   XMLElement("Region",''),                                
                                   XMLElement("PersonaFisica",'')                          
                                   ) into ITEM
                                    FROM DUAL;
                                  XML_DETALLE_DOCUMENTO:= ITEM.getclobval();
                                   
                   END IF;                
    
          END LOOP;
              
                   
  
END PRC_LOGDET_F8;

PROCEDURE PRC_LOGDET_F8_RE(  v_guid     in varchar2,    
                            XML_DETALLE_DOCUMENTO OUT CLOB)
AS

detalle varchar2(1000);
cheque   varchar2(1000);
vfechadoc2 date;
rec        types.ref_cursor;    
BEGIN
   begin
       select '<Item>'||
              '<ImporteMonedaDoc>'||sap.n_monto||'</ImporteMonedaDoc>'||
              '<TextoPosicion>1/'||SAP.N_IDPAREO||'/'||TO_char(sap.d_fecha_venta,'yyyyMMdd')||'/RecaudacionF8'||'</TextoPosicion>'|| 
              '<NumeroPosicion>1</NumeroPosicion>'||
              '<NumeroDeudor>'||SAP.a_bp||'</NumeroDeudor>'||
              '<Tienda>'||SAP.N_MLOCAL||'</Tienda></Item>' into detalle
       from SAP_ENVIADOS_FACO SAP
               WHERE SAP.a_id_guid=v_guid and rownum <= 1;
   end;

XML_DETALLE_DOCUMENTO:= detalle;             
                   
  
END PRC_LOGDET_F8_RE;



PROCEDURE PRC_LOGDET_F8_R(  v_guid     in varchar2,    
                            v_idpareo  in varchar2,
                            vfechadoc  in varchar2,
                            bp         in varchar2,
                            XML_DETALLE_DOCUMENTO OUT CLOB)
AS

efectivo varchar2(1000);
cheque   varchar2(1000);
control  varchar2(10);
vfechadoc2 date;
rec        types.ref_cursor;    
BEGIN
   control := 'S'; 
   vfechadoc2 := TO_DATE(vfechadoc, 'YYYY-MM-DD');    
   begin
       select '<item>'||
              '<ImporteMonedaDoc>'||sum(sap.n_monto)||'</ImporteMonedaDoc>'||
              '<NumeroPosicionFI>1</NumeroPosicionFI>'||
              '<TextoPosicion>1/'||v_idpareo||'/'||v_idpareo||'/'||TO_char(max(sap.d_fecha_venta),'yyyyMMdd')||'/RecaudacionF8/'||(select sum(b.n_monto) from SAP_ENVIADOS_FACO b where b.n_idpareo =  v_idpareo and b.a_tipogroup_sap = sap.a_tipogroup_sap and b.a_bp = bp)||'</TextoPosicion>'|| 
              '<NumeroDeudor>'||max(sap.a_bp)||'</NumeroDeudor></item>' into efectivo
       from SAP_ENVIADOS_FACO sap 
        where sap.a_tipogroup_sap  ='EFE'
         and sap.n_idpareo         = v_idpareo
         and sap.d_fecha_documento = vfechadoc2
         and sap.a_bp              = bp
         group by sap.a_tipogroup_sap;
         --and rownum = 1;
       exception when others then
        control := 'N';
        efectivo:='';
   end;
  if (control = 'N') then
     begin
       select '<item>'||
              '<ImporteMonedaDoc>'||sum(sap.n_monto)||'</ImporteMonedaDoc>'||
              '<NumeroPosicionFI>1</NumeroPosicionFI>'||
              '<TextoPosicion>3/'||v_idpareo||'/'||v_idpareo||'/'||TO_char(max(sap.d_fecha_venta),'yyyyMMdd')||'/RecaudacionF8/'||(select sum(b.n_monto) from SAP_ENVIADOS_FACO b where b.n_idpareo =  v_idpareo and b.a_tipogroup_sap = sap.a_tipogroup_sap and b.a_bp = bp)||'</TextoPosicion>'|| 
              '<NumeroDeudor>'||max(sap.a_bp)||'</NumeroDeudor></item>' into cheque
       from SAP_ENVIADOS_FACO sap 
         where sap.a_tipogroup_sap ='CHE'
          and sap.n_idpareo         = v_idpareo
          and sap.d_fecha_documento = vfechadoc2
          and sap.a_bp              = bp
          group by sap.a_tipogroup_sap;
         -- and rownum = 1;
      exception when others then
       control:='N';
       cheque :='';
     end;
  else
     begin
       select '<item>'||
              '<ImporteMonedaDoc>'||sum(sap.n_monto)||'</ImporteMonedaDoc>'||
              '<NumeroPosicionFI>2</NumeroPosicionFI>'||
              '<TextoPosicion>3/'||v_idpareo||'/'||v_idpareo||'/'||TO_char(max(sap.d_fecha_venta),'yyyyMMdd')||'/RecaudacionF8/'||(select sum(b.n_monto) from SAP_ENVIADOS_FACO b where b.n_idpareo =  v_idpareo and b.a_tipogroup_sap = sap.a_tipogroup_sap and b.a_bp = bp)||'</TextoPosicion>'|| 
              '<NumeroDeudor>'||max(sap.a_bp)||'</NumeroDeudor></item>' into cheque
       from SAP_ENVIADOS_FACO sap 
         where sap.a_tipogroup_sap   ='CHE' 
           and sap.n_idpareo         = v_idpareo
           and sap.d_fecha_documento = vfechadoc2
           and sap.a_bp              = bp
           group by sap.a_tipogroup_sap;
         --  and rownum                = 1;
     exception when others then
       control:='N';
       cheque :='';
     end;
  end if;

XML_DETALLE_DOCUMENTO:= efectivo||cheque;             
                   
  
END PRC_LOGDET_F8_R;

PROCEDURE PRC_LOGDET_F8_U(  v_guid     in varchar2,    
                            v_idpareo  in varchar2,
                            vfechadoc  in varchar2,
                            bp         in varchar2)
AS


vfechadoc2 date;
    
BEGIN

   vfechadoc2 := TO_DATE(vfechadoc, 'YYYY-MM-DD');    

   update SAP_ENVIADOS_FACO s set s.a_id_guid = v_guid  
     where s.a_tipogroup_sap  in ('CHE','EFE') 
       and s.n_idpareo = v_idpareo 
       and s.d_fecha_documento = vfechadoc2
       and s.a_bp =bp ;
   commit;
            
exception when others then
 dbms_output.put_line('Error update');                   
  
END PRC_LOGDET_F8_U;
PROCEDURE PRC_LOGDET_F8_F(  v_guid     in varchar2,    
                            v_idpareo  in varchar2,
                            vfechadoc  in varchar2,
                            bp         in varchar2,
                            XML_DETALLE_DOCUMENTO OUT CLOB)
AS

cheque   varchar2(1000);
control  varchar2(10);
vfechadoc2 date;
    
BEGIN
        
     vfechadoc2 := TO_DATE(vfechadoc, 'YYYY-MM-DD');
     begin
       select '<item>'||
              '<ImporteMonedaDoc>'||sap.n_monto||'</ImporteMonedaDoc>'||
              '<NumeroPosicionFI>1</NumeroPosicionFI>'||
              '<TextoPosicion>D/'||SAP.N_IDPAREO||'/'||SAP.N_IDPAREO||'/'||TO_char(sap.d_fecha_venta,'yyyyMMdd')||'/RecaudacionF8/'||(select sum(b.n_monto) from SAP_ENVIADOS_FACO b where b.n_idpareo =  SAP.N_IDPAREO and b.a_tipogroup_sap = sap.a_tipogroup_sap and b.a_bp = sap.a_bp)||'</TextoPosicion>'|| 
              '<NumeroDeudor>'||sap.a_bp||'</NumeroDeudor></item>' into cheque
       from SAP_ENVIADOS_FACO sap 
         where sap.a_tipogroup_sap   ='CHEF' 
           and sap.n_idpareo         = v_idpareo
           and sap.d_fecha_documento = vfechadoc2
           and sap.a_bp              = bp
           and rownum                = 1;
     exception when others then
       control:='N';
       cheque :='';
     end;
    update SAP_ENVIADOS_FACO s set s.a_id_guid = v_guid  
     where s.a_tipogroup_sap  ='CHEF' 
       and s.n_idpareo = v_idpareo 
       and s.d_fecha_documento = vfechadoc2 
       and s.a_bp = bp;
   commit;

XML_DETALLE_DOCUMENTO:= cheque;             
                   
  
END PRC_LOGDET_F8_F;

  PROCEDURE PRC_LOGDET_F8_REC(A_NUM_PAQ  IN VARCHAR2,
                        XML_DETALLE_DOCUMENTO OUT CLOB)
AS
     -- Author  : GCONA
     -- Created : 14-10-2018 18:26:28
     -- Purpose : Procedimiento que genera estructura Detalle xml para el envioa SAP.
     
    CURSOR DETALLES_ITEM_UN_DETALLE
  IS
   select SAP.N_MONTO AS MONTO_NETO,
       SAP.N_MLOCAL AS CentroCosto,
       SAP.A_DESCRIPCION AS TextoPosicion,
       SAP.A_BP AS NumeroDeudor
        from SAP_ENVIADOS_FACO SAP
         WHERE SAP.a_id_guid=A_NUM_PAQ and rownum <= 1;

    MONTO_NETO        VARCHAR2(24);
    CentroCosto       VARCHAR2(10);
    TextoPosicion     VARCHAR2(50);
    NumeroDeudor      VARCHAR2(10);
    ITEM XMLTYPE;
    
BEGIN
        
       SELECT XMLElement("Detalle") into ITEM from dual;  
       OPEN DETALLES_ITEM_UN_DETALLE;
        LOOP
          FETCH DETALLES_ITEM_UN_DETALLE
          INTO MONTO_NETO,
          CentroCosto,
          TextoPosicion,
          NumeroDeudor;
          
          EXIT
          
         WHEN DETALLES_ITEM_UN_DETALLE%NOTFOUND;
            --Query que crea la plantilla para el detalle generico 
            select XMLElement("item",
                   XMLElement("ImporteMonedaDoc",MONTO_NETO),
                   XMLElement("NumeroPosicionFI",1),
                   XMLElement("TextoPosicion",TextoPosicion),
                   XMLElement("NumeroDeudor",NumeroDeudor)) into ITEM
                    FROM DUAL;

                   XML_DETALLE_DOCUMENTO:= ITEM.getclobval();
          END LOOP;
              
                   
  
END PRC_LOGDET_F8_REC;

  PROCEDURE PRC_LOGDET_F8_REE(A_NUM_PAQ  IN VARCHAR2,
                        XML_DETALLE_DOCUMENTO OUT CLOB)
AS
     -- Author  : GCONA
     -- Created : 14-10-2018 18:26:28
     -- Purpose : Procedimiento que genera estructura Detalle xml para el envioa SAP.
     
    CURSOR DETALLES_ITEM_UN_DETALLE
  IS
     select SAP.N_MONTO AS MONTO_NETO,
       SAP.N_MLOCAL AS CentroCosto,
       SAP.A_DESCRIPCION AS TextoPosicion,
       --SAP.A_BP AS NumeroDeudor
        CASE sap.a_movimiento WHEN 'ECH' THEN NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP_NOM(0,SAP.A_MOVIMIENTO),'0') 
            else NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP_NOM(SAP.N_MLOCAL,SAP.A_MOVIMIENTO),'0') END AS NumeroDeudor
        from sap_enviados2 SAP
         WHERE SAP.a_id_guid=A_NUM_PAQ and rownum <= 1;

    MONTO_NETO        VARCHAR2(24);
    CentroCosto       VARCHAR2(10);
    TextoPosicion     VARCHAR2(50);
    NumeroDeudor      VARCHAR2(10);
    ITEM XMLTYPE;
    
BEGIN
  SELECT XMLElement("Detalle") into ITEM from dual;
  OPEN DETALLES_ITEM_UN_DETALLE;
  LOOP
    FETCH DETALLES_ITEM_UN_DETALLE
    INTO MONTO_NETO,
    CentroCosto,
    TextoPosicion,
    NumeroDeudor;
    EXIT

  WHEN DETALLES_ITEM_UN_DETALLE%NOTFOUND;
    --Query que crea la plantilla para el detalle generico 
    select XMLElement("item",
           XMLElement("ImporteMonedaDoc",MONTO_NETO),
           XMLElement("CentroCosto",CentroCosto),
           XMLElement("NumeroPosicionFI",1),
           XMLElement("TextoPosicion",TextoPosicion),
           XMLElement("NumeroDeudor",NumeroDeudor)) into ITEM
            FROM DUAL;

           XML_DETALLE_DOCUMENTO:= ITEM.getclobval();
  END LOOP;
END PRC_LOGDET_F8_REE;

  PROCEDURE PRC_LOG_DETALLE_F8(A_NUM_PAQ  IN VARCHAR2,
                        XML_DETALLE_DOCUMENTO OUT CLOB)
AS
     -- Author  : GCONA
     -- Created : 14-10-2018 18:26:28
     -- Purpose : Procedimiento que genera estructura Detalle xml para el envioa SAP.
     
    CURSOR DETALLES_ITEM_UN_DETALLE
  IS
     select SAP.N_MONTO AS MONTO_NETO,
       SAP.N_MLOCAL AS CentroCosto,
       SAP.A_DESCRIPCION AS TextoPosicion,
       --SAP.A_BP AS NumeroDeudor
        CASE sap.a_movimiento WHEN 'ECH' THEN NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP_NOM(0,SAP.A_MOVIMIENTO),'0') 
            else NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP_NOM(SAP.N_MLOCAL,SAP.A_MOVIMIENTO),'0') END AS NumeroDeudor
        from SAP_ENVIADOS_FACO SAP
         WHERE SAP.a_id_guid=A_NUM_PAQ and rownum <= 1;

    MONTO_NETO        VARCHAR2(24);
    CentroCosto       VARCHAR2(10);
    TextoPosicion     VARCHAR2(50);
    NumeroDeudor      VARCHAR2(10);
    ITEM XMLTYPE;
    
BEGIN
  SELECT XMLElement("Detalle") into ITEM from dual;
  OPEN DETALLES_ITEM_UN_DETALLE;
  LOOP
    FETCH DETALLES_ITEM_UN_DETALLE
    INTO MONTO_NETO,
    CentroCosto,
    TextoPosicion,
    NumeroDeudor;
    EXIT

  WHEN DETALLES_ITEM_UN_DETALLE%NOTFOUND;
    --Query que crea la plantilla para el detalle generico 
    select XMLElement("item",
           XMLElement("ImporteMonedaDoc",MONTO_NETO),
           XMLElement("CentroCosto",CentroCosto),
           XMLElement("NumeroPosicionFI",1),
           XMLElement("TextoPosicion",TextoPosicion),
           XMLElement("NumeroDeudor",NumeroDeudor)) into ITEM
            FROM DUAL;

           XML_DETALLE_DOCUMENTO:= ITEM.getclobval();
  END LOOP;
END PRC_LOG_DETALLE_F8;

  PROCEDURE PRC_ACTUALIZA_REC(V_FECHA_PROCESO VARCHAR2,
                            V_ESTADO_1 NUMBER,
                            V_ESTADO_2 NUMBER)
                            
     -- Author  : Carlos Cantillano
     -- Created : 22-12-2018 18:26:28
     -- Purpose : Procedimiento que actualiza vta_SFCLrecuentotesor y  vta_SFCLdepbanco.                 
  IS                           
     P_FECHA_PROCESO DATE; 
  BEGIN 
     P_FECHA_PROCESO := TO_DATE(V_FECHA_PROCESO,'DD/MM/YYYY');
         
 /*     DECLARE
        CURSOR C_CURSOR1 IS SELECT r.dep_techkey AS NUM1 FROM vta_SFCLrecuentotesor r,vta_SFCLdepbanco p 
        where R.VTA_IDPAREO <> 0         
              AND r.vta_dfechaventa BETWEEN P_FECHA_PROCESO  AND  P_FECHA_PROCESO
              AND r.vta_estadopareo=V_ESTADO_1 
              AND r.dep_techkey = p.dep_techkey;
              
              
        CURSOR C_CURSOR2 is Select p.dep_techkey as NUM2 
        from vta_depbanco p 
        inner join vta_recuentotesor r 
        on r.dep_techkey = p.dep_techkey 
        Where R.VTA_IDPAREO <> 0
        AND p.vta_estadopareo=V_ESTADO_1                  
        AND r.vta_dfechaventa BETWEEN P_FECHA_PROCESO  AND  P_FECHA_PROCESO;  
        
        
        CURSOR C_CURSOR3 is Select r.dep_techkey as NUM3 from vta_SFCLdepbanco p 
        inner join vta_recuentotesor r 
        on R.VTA_IDPAREO = p.VTA_IDPAREO 
        AND R.DEP_TECHKEY = P.VTA_IDREGISTRO 
        Where R.VTA_IDPAREO <> 0
        AND r.vta_estadopareo=V_ESTADO_1     
        AND r.vta_dfechaventa BETWEEN P_FECHA_PROCESO  AND  P_FECHA_PROCESO; 
        
        
        CURSOR C_CURSOR4 is Select p.dep_techkey as NUM4 from vta_depbanco p,vta_recuentotesor r
        Where R.VTA_IDPAREO = p.VTA_IDPAREO 
        AND R.DEP_TECHKEY = P.VTA_IDREGISTRO 
        AND R.VTA_IDPAREO <> 0
        AND p.vta_estadopareo=V_ESTADO_1   
        AND r.vta_dfechaventa BETWEEN P_FECHA_PROCESO  AND  P_FECHA_PROCESO;    
        
              
              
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
        END LOOP;*/
        
                         
      
  
  
  END PRC_ACTUALIZA_REC;

  PROCEDURE PRC_UPDATE_REC(V_GUID_SAP VARCHAR2)
                            
     -- Author  : Gonzalo Cona
     -- Created : 29-12-2018 18:26:28
     -- Purpose : Procedimiento que actualiza vta_SFCLrecuentotesor y  vta_SFCLdepbanco, segun GUID_SAP.                 
  is
  BEGIN 
          DELETE FROM SAP_ENVIADOS2 E
          WHERE E.A_ID_GUID = V_GUID_SAP;
          COMMIT;
           
          DELETE FROM VTA_SAP_ENVIALOG_FACO L
          WHERE L.A_GUID_SAP = V_GUID_SAP;
          COMMIT;
   
          UPDATE vta_SFCLdepbanco p
          SET p.vta_estadopareo = 2,p.vta_guidsap=0 
          WHERE p.vta_guidsap = V_GUID_SAP;
          COMMIT;
  
          UPDATE vta_SFCLrecuentotesor r
          SET r.vta_estadopareo = 2,r.vta_guidsap=0
          WHERE r.vta_guidsap = V_GUID_SAP;
          COMMIT;

  END PRC_UPDATE_REC;
  
  PROCEDURE PRC_UPDATE_COM(V_GUID_SAP VARCHAR2)
                            
     -- Author  : Gonzalo Cona
     -- Created : 29-12-2018 18:26:28
     -- Purpose : Procedimiento que actualiza vta_SFCLrecuentotesor y  vta_SFCLdepbanco, segun GUID_SAP.                 
  is
  BEGIN 
          DELETE FROM SAP_ENVIADOS2 E
          WHERE E.A_ID_GUID = V_GUID_SAP;
          COMMIT;
           
          DELETE FROM VTA_SAP_ENVIALOG_FACO L
          WHERE L.A_GUID_SAP = V_GUID_SAP;
          COMMIT;

  END PRC_UPDATE_COM;
  
  PROCEDURE PRC_UPDATE_F8(V_GUID_SAP VARCHAR2,NUM_OPERACION NUMBER)
                            
     -- Author  : Gonzalo Cona
     -- Created : 29-12-2018 18:26:28
     -- Purpose : Procedimiento que actualiza vta_SFCLrecuentotesor y  vta_SFCLdepbanco, segun GUID_SAP.                 
  is
  BEGIN 
            
          UPDATE SAP_ENVIADOS_FACO r
          SET r.a_estado = 'POR ENVIAR A SAP'
          WHERE r.a_id_guid = V_GUID_SAP;           
          COMMIT;         
  
          DELETE FROM VTA_SAP_ENVIALOG_FACO L
          WHERE L.A_GUID_SAP = V_GUID_SAP;
          COMMIT;
                      
  END PRC_UPDATE_F8;

  PROCEDURE PRC_ENVIO_SAP  as 
   

   QRY2           VARCHAR2(60);
   QRY5           VARCHAR2(60);
   QRY3           VARCHAR2(4000);
   V_FECHA_VENTA  DATE;
   V_IDPAREP      VARCHAR2(10);
   V_FECHA_SALIDA NUMBER;
   temp_cur_list  TYPES.ref_cursor;
   temp_cur_monto TYPES.ref_cursor;
   temp_cur_agrup TYPES.ref_cursor;
   QRY4            VARCHAR2(1000);
   IDPAREO        VARCHAR2(20);
   FECHA_VTA      DATE;
   VN_MONTO        NUMBER;
   QRY6           VARCHAR2(1000);
   VN_IDPAREO     VARCHAR2(20);
   VN_FECHA_VTA   DATE; 
       
   temp_cur_inicial types.ref_cursor;
   temp_cur_final types.ref_cursor;
   qry8                  varchar2(2000);
   qry9                  varchar2(1000);
   v_dep_mmontorecargos  number;
   v_dep_dfechapago      date;
   v_vta_dfechaventa     date;
   v_vta_idpareo         number;
   v_dep_mmontopagado    number;
   v_tipo_group          varchar2(2);
       
   v_idpareo2            varchar2(20);
   v_fecha_vta2          date;
   v_monto               number;
   v_tipogroup2          varchar2(2);                                          
   begin 
     --trunca_generico('vta_envioContab');
     --delete from vta_enviocontab
     --QRY1 := 'delete from vta_enviocontab';
     DBMS_OUTPUT.put_line (QRY2);                       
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
         FETCH temp_cur_inicial INTO v_dep_mmontorecargos,v_dep_dfechapago,v_vta_dfechaventa,v_vta_idpareo,v_dep_mmontopagado,v_tipo_group;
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
           NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (913) and tp.vta_ccodigo = '9'),'COP') AS MONEDA,
           NVL((select trim(tp.vta_xglosa) from vta_facoparam tp Where tp.vta_ccodtipo = (913) and tp.vta_ccodigo = '11'),'080') AS SOCIEDAD,
           p.dep_mmontopagado AS MONTO,
           v_vta_dfechaventa AS FECHA_VENTA,
           SYSDATE AS FECHA_CONTABLE,
           sys_guid() as ID_GUID,
           NVL(PKG_FACO_F8_INT_SAP.OBTIENE_RUTBP(0, 17), '0') AS BP,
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

PROCEDURE PRC_LOGDET_F8_D(
    V_CANT_ERRORES OUT NUMBER
) AS
BEGIN
  
  DELETE FROM VTA_SAP_ENVIALOG_FACO 
  WHERE (A_TIPO_OPERACION = 'REC.' OR A_TIPO_OPERACION = 'COMPENSA')
  AND A_ESTADO = 'CON ERROR EN SAP'
  AND a_guid_sap IN (SELECT A_ID_GUID FROM SAP_ENVIADOS_FACO WHERE (A_OPERACION = 'REC.' OR A_OPERACION = 'COMPENSA') AND A_ESTADO = 'CON ERROR EN SAP');
  COMMIT;
  
  UPDATE SAP_ENVIADOS_FACO 
         SET A_ESTADO ='POR ENVIAR A SAP'
  WHERE (A_OPERACION = 'REC.' OR A_OPERACION = 'COMPENSA')
  AND A_ESTADO = 'CON ERROR EN SAP';
  COMMIT;
  
   --Guardo cantidad de documentos con error que borré
  V_CANT_ERRORES := sql%rowcount;
  
END;

PROCEDURE PRC_LOGDET_F8_X(
    V_GUID_SAP VARCHAR2
) AS
BEGIN
  
  DELETE FROM VTA_SAP_ENVIALOG_FACO 
  WHERE A_GUID_SAP = V_GUID_SAP;
  COMMIT;
  
  UPDATE SAP_ENVIADOS_FACO 
         SET A_ESTADO ='POR ENVIAR A SAP'
  WHERE A_ID_GUID = V_GUID_SAP;
  COMMIT;
  
  
END;    
   
end PKG_FACO_F8_INT_SAP;
/
