-- =====================================================================
-- FCDVT-1 - Paso 04c
-- Cuerpo de PKG_F8_GRABA_MASIVA_Z   (Oracle 10.2)
-- Falabella Chile (Flg_Pais$ = "CHI"), SOLO cierres Z.
-- xintec-nruz 23-11-2026
-- v2 xintec-nruz 15-12-2026 (VTA_PAINT_Z CHI de PRODUCCION, igual que Form19):
--   - ZZZ con los 80 conceptos REC_* de produccion (antes 88 de test) y los
--     totales de Form19 (REC_MTARJ, REC_MTICKETRESTAURANT, REC_MTOTATRF,
--     REC_MTOTALREVTRF, REC_MTELEFONIA, REC_MRECAUDACIONES = REC_MTOTRECAUDA,
--     REC_MREVRECAUDACION = REC_MTOTREVRECAUDA); antes no se grababan;
--   - LIBVTA: vta_recaudacion = PAGO KIOSCO + TICKET REGALO NOVIOS y
--     vta_revrecauda = REV PAGO KIOSCO + REV T. REGALO NOVIOS (filas 58+96 y
--     59+97 de Form19; antes la suma de las recaudaciones de terceros);
--   - MODIFICAR: vta_totalvta con N.DEBITO y GUIAS; recalcula los totales;
--   - cuadratura con los 7 grupos vta_validadorzzz de produccion.
-- v2.1 xintec-nruz 16-12-2026: ENFOCADO EN PRODUCCION. Las 95 columnas de VTA_ZZZ
--   que usa (insert, merge, cuadratura) estan en el VTA_ZZZ de produccion
--   (docs/Req-FCDVT-1-carga-masiva-z-chi/VTA_ZZZ_columnas_TEST_PROD_2026-12-16.txt);
--   las que sobran en test (REC_APP, REC_JVALDEZ, REC_MPAGOGIFTCORP, ...) se
--   ignoran. Montos con nvl(.., 0) al insertar en ZZZ y LIBVTA: un null
--   explicito falla en una columna NOT NULL aunque tenga default.
-- Patron tomado de PKG_F8_GRABA_MASIVA_YZ (FCDVT-14) y _SFCL (FCDVT-10).
--
-- Grabado (prc_graba, boton Cargar, etapa GRABADO del log), por grupo
-- CARGADO y con commit / rollback por grupo:
--   - toma el grupo con un update condicionado a CARGADO (evita doble Cargar);
--   - rechaza el grupo si la Z (termstat) del terminal-dia esta cerrada (1/2);
--   - INGRESAR: reemplaza como Form19, borrando ADEMAS la ZZZ (que Form19
--     deja huerfana): delete zzz por techkey, delete libvta 'F8'/99, insert
--     libvta (rama CHI de Form19.GrabarTerceraZZZ) + zzz (80 conceptos + totales),
--     termstat -1 si no existe con glosa 'CARGA MASIVA DE CIERRE Z - CARGA <n>';
--   - MODIFICAR: actualiza SOLO los montos informados (nvl) de la Z existente
--     y recalcula total/cuadratura; si descuadra, no se aplica;
--   - marca C_MASIVA en termstat.ter_cerradopor y libvta.vta_traspasado_por;
--   - actualiza la cuadratura (rec_mprepclaro / rec_mdiferenciaz) y el estado
--     de recaudacion del local (vta_estatus.vta_strecauda, como Form19);
--   - deja el grupo en GRABADO, o en ERROR con el motivo.
-- =====================================================================

create or replace package body PKG_F8_GRABA_MASIVA_Z as

  -- ------------------------------------------------------------------
  -- Configuracion del pais (lista blanca: solo CHI)
  -- ------------------------------------------------------------------
  type t_cfg is record (pais varchar2(10), prefijo varchar2(10));
  g_cfg t_cfg;

  procedure pr_config (p_flg_pais in varchar2) is
    v_pais varchar2(10) := upper(trim(p_flg_pais));
    v_cfg  t_cfg;
  begin
    if g_cfg.pais is not null and g_cfg.pais = v_pais then
      return;
    end if;
    if v_pais = 'CHI' or v_pais is null then
      v_cfg.pais    := 'CHI';
      v_cfg.prefijo := '';
    else
      raise_application_error(-20001,
        'PKG_F8_GRABA_MASIVA_Z: pais no habilitado (' || nvl(p_flg_pais, '(nulo)') || ')');
    end if;
    g_cfg := v_cfg;
  end pr_config;

  function fn_r (p_sql in varchar2) return varchar2 is
  begin
    return replace(p_sql, '{P}', g_cfg.prefijo);
  end fn_r;

  -- ------------------------------------------------------------------
  -- Log en VTA_CARGA_Z_LOG (transaccion autonoma)
  -- ------------------------------------------------------------------
  procedure prc_log (p_carga in number, p_linea in number, p_etapa in varchar2,
                     p_campo in varchar2, p_valor in varchar2, p_motivo in varchar2,
                     p_usuario in varchar2) is
    pragma autonomous_transaction;
  begin
    execute immediate fn_r(
      q'[insert into VTA_{P}CARGA_Z_LOG
           (log_id, log_carga, log_linea, log_etapa, log_campo, log_valor,
            log_motivo, log_usuario, log_fechahora)
         values
           (SEQ_VTA_{P}CARGA_Z_LOG.nextval, :1, :2, :3, :4, :5, :6, :7, sysdate)]')
      using p_carga, p_linea, p_etapa,
            substr(p_campo, 1, 30), substr(p_valor, 1, 200),
            substr(p_motivo, 1, 1000), p_usuario;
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

  -- Techkey de Chile: VTA_TEC_SEC
  function fn_techkey return number is
    v_tk number;
  begin
    select VTA_TEC_SEC.nextval into v_tk from dual;
    return v_tk;
  end fn_techkey;

  -- Cuadratura de la Z desde LIBVTA+ZZZ (para MODIFICAR): x7 - x6 - x5 - x4 - x3 - x2 - x1
  function fn_diferencia_z (p_tk in number) return number is
    v_dif number;
  begin
    select  ( nvl(z.REC_MEFECTIVOPOS,0) + nvl(z.REC_MCHKDIA,0) + nvl(z.REC_MCHKFECHA,0) + nvl(z.REC_MTRANSBANK,0) + nvl(z.REC_MAEXPRESS,0) + nvl(z.REC_MSODIMAC,0) + nvl(z.REC_MCMR,0) + nvl(z.REC_MRECTERCERO,0) + nvl(z.REC_MTREGALO,0) + nvl(z.REC_MTOTCONVENIO,0) + nvl(z.REC_MGIFTGEXT,0) + nvl(z.REC_MTOTFACXCOB,0) + nvl(z.REC_MTDE,0) + nvl(z.REC_MTICKETEDENRED,0) + nvl(z.REC_MTICKETSODEXO,0) + nvl(z.REC_MGUIACANJEPUNTOS,0) + nvl(z.REC_RECTERCEROLINIO,0) + nvl(z.REC_ECOM,0) + nvl(z.REC_DEVRECTERCEROLINIO,0) + nvl(z.REC_MRECTERCEROCONNECT,0) + nvl(z.REC_MQUICKPAYCMR,0) + nvl(z.REC_MQUICKPAYBCO,0) + nvl(z.REC_FPAY,0) ) - ( nvl(z.REC_MATRFEFEC,0) + nvl(z.REC_MATRFCHK,0) + nvl(z.REC_MATRFCMR,0) + nvl(z.REC_MATRFCRE,0) + nvl(z.REC_MATRFDEB,0) + nvl(z.REC_MREVATRFEFEC,0) + nvl(z.REC_MREVATRFCMR,0) + nvl(z.REC_MREVATRFCHK,0) + nvl(z.REC_MTOTMISCELANEO,0) ) - ( nvl(z.REC_MTRANSFERENCIA,0) + nvl(z.REC_MREVERSATRANS,0) + nvl(z.REC_MRETIROTRANS,0) + nvl(z.REC_MTRANSFERENCIAINT,0) + nvl(z.REC_MREVERSATRANSINT,0) + nvl(z.REC_MRETIROTRANSINT,0) ) - ( nvl(z.REC_MDOTACIONES,0) + nvl(z.REC_MATESORAMIENTO,0) ) - ( nvl(z.REC_REVPAGOKIOSCO,0) + nvl(z.REC_MEMPRELACION,0) + nvl(z.REC_MENTRADAS,0) + nvl(z.REC_MMOVISTAR,0) + nvl(z.REC_MENTEL,0) + nvl(z.REC_MCLARO,0) + nvl(z.REC_MBLUETEL,0) + nvl(z.REC_MWPLANNER,0) + nvl(z.REC_MDEVTDENOVIOS,0) + nvl(z.REC_MPATENTES,0) + nvl(z.REC_MSERVICIOS,0) + nvl(z.REC_MDONACIONESVUELTO,0) + nvl(z.REC_MREVEMPRELACION,0) + nvl(z.REC_MREVENTRADAS,0) + nvl(z.REC_MREVWPLANNER,0) + nvl(z.REC_MREVDEVTDENOV,0) + nvl(z.REC_MREVELITDENOV,0) + nvl(z.REC_MREVPATENTES,0) + nvl(z.REC_MREVSERVICIOS,0) + nvl(z.REC_MREVDONACVUELTO,0) + nvl(z.REC_MTICKETREGNOV,0) + nvl(z.REC_MREVTICKETREGNOV,0) ) - ( nvl(z.REC_MABONOCMR,0) + nvl(z.REC_MTOTSIF,0) + nvl(z.REC_MTOTEMPRESA,0) + nvl(z.REC_MAVANCECMR,0) + nvl(z.REC_PAGOKIOSCO,0) ) - ( nvl(l.VTA_MONTOBOL,0) + nvl(l.VTA_MONTONCR,0) + nvl(l.VTA_MONTOFAC,0) + nvl(l.VTA_MONTONDB,0) + nvl(z.REC_MTOTALGUIA,0) )
      into v_dif
      from vta_libvta l, vta_zzz z
     where l.vta_techkey = p_tk
       and z.rec_techkey = p_tk
       and l.vta_estado = 'A';
    return v_dif;
  exception
    when no_data_found then
      return null;
  end fn_diferencia_z;

  -- ------------------------------------------------------------------
  -- INGRESAR: inserta LIBVTA (rama CHI de Form19.GrabarTerceraZZZ)
  -- vta_totalvta = det_total (5 conceptos del grupo 1); recaudacion = filas
  -- 58+96 de Form19 (PAGO KIOSCO + TICKET REGALO NOVIOS), revrecauda = 59+97.
  -- ------------------------------------------------------------------
  procedure pr_ins_libvta (p_carga in number, p_linea in number,
                           p_boli in number, p_nrollo in number, p_tk in number) is
  begin
    execute immediate fn_r(
      q'[insert into VTA_{P}LIBVTA
           (vta_fecha, vta_local, vta_terminal, vta_tiporeg, vta_secuencia, vta_fecha_venta,
            vta_montobol, vta_montofac, vta_montoncr, vta_totalvta,
            vta_numbol, vta_numfac, vta_numncr, vta_monbol_iva, vta_monbol_ad,
            vta_monbol_ex, vta_moniva, vta_monadic,
            vta_bolinicial, vta_bolfinal, vta_cantbol, vta_nrollo,
            vta_crepo_inicial, vta_crepo_final, vta_estado, vta_tipof8,
            vta_secuencia_srx, vta_hora, vta_vendedor, vta_techkey,
            vta_mmontobolper, vta_mmontotkruc, vta_mmontondb, vta_mnetotkt,
            vta_recaudacion, vta_revrecauda, vta_montondb, vta_montoguia,
            vta_traspasado_por)
         select d.det_fecha, d.det_local, d.det_terminal, 'F8', 99, d.det_fecha,
                nvl(d.VTA_MONTOBOL,0), nvl(d.VTA_MONTOFAC,0), nvl(d.VTA_MONTONCR,0), nvl(d.det_total,0),
                0, 0, 0, 0, 0, 0, 0, 0,
                :1, d.det_num_boleta, d.det_num_boleta - :2 + 1, :3,
                d.det_cont_repo, d.det_cont_repo, 'A', 'N',
                d.det_secuencia, to_number(replace(d.det_hora, ':')), d.det_vendedor, :4,
                0, 0, nvl(d.VTA_MONTONDB,0), 0,
                nvl(d.REC_PAGOKIOSCO,0) + nvl(d.REC_MTICKETREGNOV,0), nvl(d.REC_REVPAGOKIOSCO,0) + nvl(d.REC_MREVTICKETREGNOV,0), nvl(d.VTA_MONTONDB,0), nvl(d.REC_MTOTALGUIA,0),
                'C_MASIVA'
           from VTA_{P}CARGA_Z_DET d
          where d.det_carga = :5 and d.det_linea = :6]')
      using p_boli, p_boli, p_nrollo, p_tk, p_carga, p_linea;
    if sql%rowcount <> 1 then
      raise_application_error(-20012, 'No se encontro la linea ' || p_linea || ' en el detalle');
    end if;
  end pr_ins_libvta;

  -- ------------------------------------------------------------------
  -- INGRESAR: inserta ZZZ (80 conceptos REC_* y los totales que Form19 graba
  -- con pop_up 3; REC_MEFECTIVO lo calcula el trigger TRG_VTA_ZZZ_I)
  -- ------------------------------------------------------------------
  procedure pr_ins_zzz (p_carga in number, p_linea in number, p_tk in number) is
  begin
    execute immediate fn_r(
      q'[insert into VTA_{P}ZZZ
           (rec_techkey, rec_fechaproceso,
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
            REC_MTARJ,
            REC_MTICKETRESTAURANT,
            REC_MTOTATRF,
            REC_MTOTALREVTRF,
            REC_MTELEFONIA,
            REC_MRECAUDACIONES,
            REC_MTOTRECAUDA,
            REC_MREVRECAUDACION,
            REC_MTOTREVRECAUDA)
         select :1, d.det_fecha,
                nvl(d.REC_MTOTALGUIA,0),
                nvl(d.REC_MEFECTIVOPOS,0),
                nvl(d.REC_MCHKDIA,0),
                nvl(d.REC_MCHKFECHA,0),
                nvl(d.REC_MTRANSBANK,0),
                nvl(d.REC_MAEXPRESS,0),
                nvl(d.REC_MSODIMAC,0),
                nvl(d.REC_MCMR,0),
                nvl(d.REC_MRECTERCERO,0),
                nvl(d.REC_MTREGALO,0),
                nvl(d.REC_MTOTCONVENIO,0),
                nvl(d.REC_MGIFTGEXT,0),
                nvl(d.REC_MTOTFACXCOB,0),
                nvl(d.REC_MTDE,0),
                nvl(d.REC_MTICKETEDENRED,0),
                nvl(d.REC_MTICKETSODEXO,0),
                nvl(d.REC_MGUIACANJEPUNTOS,0),
                nvl(d.REC_MDOTACIONES,0),
                nvl(d.REC_MRETIROS,0),
                nvl(d.REC_MATESORAMIENTO,0),
                nvl(d.REC_MABONOCMR,0),
                nvl(d.REC_MTOTSIF,0),
                nvl(d.REC_MTOTEMPRESA,0),
                nvl(d.REC_MAVANCECMR,0),
                nvl(d.REC_MRECAUDACION,0),
                nvl(d.REC_MTRANSFERENCIA,0),
                nvl(d.REC_MREVERSATRANS,0),
                nvl(d.REC_MRETIROTRANS,0),
                nvl(d.REC_MTRANSFERENCIAINT,0),
                nvl(d.REC_MREVERSATRANSINT,0),
                nvl(d.REC_MRETIROTRANSINT,0),
                nvl(d.REC_MATRFEFEC,0),
                nvl(d.REC_MATRFCHK,0),
                nvl(d.REC_MATRFCMR,0),
                nvl(d.REC_MATRFCRE,0),
                nvl(d.REC_MATRFDEB,0),
                nvl(d.REC_MREVATRFEFEC,0),
                nvl(d.REC_MREVATRFCMR,0),
                nvl(d.REC_MREVATRFCHK,0),
                nvl(d.REC_MTOTMISCELANEO,0),
                nvl(d.REC_MABONOTDE,0),
                nvl(d.REC_MREVABONOTDE,0),
                nvl(d.REC_MTRASPASOTDE,0),
                nvl(d.REC_PAGOKIOSCO,0),
                nvl(d.REC_REVPAGOKIOSCO,0),
                nvl(d.REC_MSELLOSVRD,0),
                nvl(d.REC_MEMPRELACION,0),
                nvl(d.REC_MENTRADAS,0),
                nvl(d.REC_MMOVISTAR,0),
                nvl(d.REC_MENTEL,0),
                nvl(d.REC_MCLARO,0),
                nvl(d.REC_MBLUETEL,0),
                nvl(d.REC_MWPLANNER,0),
                nvl(d.REC_MDEVTDENOVIOS,0),
                nvl(d.REC_MPATENTES,0),
                nvl(d.REC_MSERVICIOS,0),
                nvl(d.REC_MDONACIONESVUELTO,0),
                nvl(d.REC_MREVEMPRELACION,0),
                nvl(d.REC_MREVENTRADAS,0),
                nvl(d.REC_MREVWPLANNER,0),
                nvl(d.REC_MREVDEVTDENOV,0),
                nvl(d.REC_MREVELITDENOV,0),
                nvl(d.REC_MREVPATENTES,0),
                nvl(d.REC_MREVSERVICIOS,0),
                nvl(d.REC_MREVDONACVUELTO,0),
                nvl(d.REC_MCANJEPUNTOS,0),
                nvl(d.REC_MREVCANJEPUNTOS,0),
                nvl(d.REC_MCANJEPUNTOSPESOS,0),
                nvl(d.REC_MREVCANJEPUNTOSPESOS,0),
                nvl(d.REC_RECTERCEROLINIO,0),
                nvl(d.REC_ECOM,0),
                nvl(d.REC_DEVRECTERCEROLINIO,0),
                nvl(d.REC_MRECTERCEROCONNECT,0),
                nvl(d.REC_MCHKFALA,0),
                nvl(d.REC_MQUICKPAYCMR,0),
                nvl(d.REC_MQUICKPAYBCO,0),
                nvl(d.REC_MTICKETREGNOV,0),
                nvl(d.REC_MREVTICKETREGNOV,0),
                nvl(d.REC_MTOTALPESO,0),
                nvl(d.REC_FPAY,0),
                nvl(d.REC_MTRANSBANK,0) + nvl(d.REC_MAEXPRESS,0),
                nvl(d.REC_MTICKETEDENRED,0) + nvl(d.REC_MTICKETSODEXO,0),
                nvl(d.REC_MATRFEFEC,0) + nvl(d.REC_MATRFCHK,0) + nvl(d.REC_MATRFCMR,0) + nvl(d.REC_MATRFCRE,0) + nvl(d.REC_MATRFDEB,0),
                nvl(d.REC_MREVATRFEFEC,0) + nvl(d.REC_MREVATRFCMR,0) + nvl(d.REC_MREVATRFCHK,0),
                nvl(d.REC_MMOVISTAR,0) + nvl(d.REC_MENTEL,0) + nvl(d.REC_MCLARO,0) + nvl(d.REC_MBLUETEL,0),
                nvl(d.REC_MEMPRELACION,0) + nvl(d.REC_MENTRADAS,0) + nvl(d.REC_MMOVISTAR,0) + nvl(d.REC_MENTEL,0) + nvl(d.REC_MCLARO,0) + nvl(d.REC_MBLUETEL,0) + nvl(d.REC_MWPLANNER,0) + nvl(d.REC_MDEVTDENOVIOS,0) + nvl(d.REC_MPATENTES,0) + nvl(d.REC_MSERVICIOS,0) + nvl(d.REC_MDONACIONESVUELTO,0),
                nvl(d.REC_MEMPRELACION,0) + nvl(d.REC_MENTRADAS,0) + nvl(d.REC_MMOVISTAR,0) + nvl(d.REC_MENTEL,0) + nvl(d.REC_MCLARO,0) + nvl(d.REC_MBLUETEL,0) + nvl(d.REC_MWPLANNER,0) + nvl(d.REC_MDEVTDENOVIOS,0) + nvl(d.REC_MPATENTES,0) + nvl(d.REC_MSERVICIOS,0) + nvl(d.REC_MDONACIONESVUELTO,0),
                nvl(d.REC_MREVEMPRELACION,0) + nvl(d.REC_MREVENTRADAS,0) + nvl(d.REC_MREVWPLANNER,0) + nvl(d.REC_MREVDEVTDENOV,0) + nvl(d.REC_MREVELITDENOV,0) + nvl(d.REC_MREVPATENTES,0) + nvl(d.REC_MREVSERVICIOS,0) + nvl(d.REC_MREVDONACVUELTO,0),
                nvl(d.REC_MREVEMPRELACION,0) + nvl(d.REC_MREVENTRADAS,0) + nvl(d.REC_MREVWPLANNER,0) + nvl(d.REC_MREVDEVTDENOV,0) + nvl(d.REC_MREVELITDENOV,0) + nvl(d.REC_MREVPATENTES,0) + nvl(d.REC_MREVSERVICIOS,0) + nvl(d.REC_MREVDONACVUELTO,0)
           from VTA_{P}CARGA_Z_DET d
          where d.det_carga = :2 and d.det_linea = :3]')
      using p_tk, p_carga, p_linea;
  end pr_ins_zzz;

  -- ------------------------------------------------------------------
  -- MODIFICAR: actualiza solo los montos informados (nvl) y recalcula los
  -- totales de Form19, el total de venta y la recaudacion.
  -- Rechaza (ORA-20013) si la Z resultante descuadra.
  -- ------------------------------------------------------------------
  procedure pr_upd_modificar (p_carga in number, p_linea in number, p_tk in number) is
    v_dif number;
  begin
    merge into vta_zzz z
    using (select * from vta_carga_z_det where det_carga = p_carga and det_linea = p_linea) d
    on (z.rec_techkey = p_tk)
    when matched then update set
      REC_MTOTALGUIA = nvl(d.REC_MTOTALGUIA, z.REC_MTOTALGUIA),
      REC_MEFECTIVOPOS = nvl(d.REC_MEFECTIVOPOS, z.REC_MEFECTIVOPOS),
      REC_MCHKDIA = nvl(d.REC_MCHKDIA, z.REC_MCHKDIA),
      REC_MCHKFECHA = nvl(d.REC_MCHKFECHA, z.REC_MCHKFECHA),
      REC_MTRANSBANK = nvl(d.REC_MTRANSBANK, z.REC_MTRANSBANK),
      REC_MAEXPRESS = nvl(d.REC_MAEXPRESS, z.REC_MAEXPRESS),
      REC_MSODIMAC = nvl(d.REC_MSODIMAC, z.REC_MSODIMAC),
      REC_MCMR = nvl(d.REC_MCMR, z.REC_MCMR),
      REC_MRECTERCERO = nvl(d.REC_MRECTERCERO, z.REC_MRECTERCERO),
      REC_MTREGALO = nvl(d.REC_MTREGALO, z.REC_MTREGALO),
      REC_MTOTCONVENIO = nvl(d.REC_MTOTCONVENIO, z.REC_MTOTCONVENIO),
      REC_MGIFTGEXT = nvl(d.REC_MGIFTGEXT, z.REC_MGIFTGEXT),
      REC_MTOTFACXCOB = nvl(d.REC_MTOTFACXCOB, z.REC_MTOTFACXCOB),
      REC_MTDE = nvl(d.REC_MTDE, z.REC_MTDE),
      REC_MTICKETEDENRED = nvl(d.REC_MTICKETEDENRED, z.REC_MTICKETEDENRED),
      REC_MTICKETSODEXO = nvl(d.REC_MTICKETSODEXO, z.REC_MTICKETSODEXO),
      REC_MGUIACANJEPUNTOS = nvl(d.REC_MGUIACANJEPUNTOS, z.REC_MGUIACANJEPUNTOS),
      REC_MDOTACIONES = nvl(d.REC_MDOTACIONES, z.REC_MDOTACIONES),
      REC_MRETIROS = nvl(d.REC_MRETIROS, z.REC_MRETIROS),
      REC_MATESORAMIENTO = nvl(d.REC_MATESORAMIENTO, z.REC_MATESORAMIENTO),
      REC_MABONOCMR = nvl(d.REC_MABONOCMR, z.REC_MABONOCMR),
      REC_MTOTSIF = nvl(d.REC_MTOTSIF, z.REC_MTOTSIF),
      REC_MTOTEMPRESA = nvl(d.REC_MTOTEMPRESA, z.REC_MTOTEMPRESA),
      REC_MAVANCECMR = nvl(d.REC_MAVANCECMR, z.REC_MAVANCECMR),
      REC_MRECAUDACION = nvl(d.REC_MRECAUDACION, z.REC_MRECAUDACION),
      REC_MTRANSFERENCIA = nvl(d.REC_MTRANSFERENCIA, z.REC_MTRANSFERENCIA),
      REC_MREVERSATRANS = nvl(d.REC_MREVERSATRANS, z.REC_MREVERSATRANS),
      REC_MRETIROTRANS = nvl(d.REC_MRETIROTRANS, z.REC_MRETIROTRANS),
      REC_MTRANSFERENCIAINT = nvl(d.REC_MTRANSFERENCIAINT, z.REC_MTRANSFERENCIAINT),
      REC_MREVERSATRANSINT = nvl(d.REC_MREVERSATRANSINT, z.REC_MREVERSATRANSINT),
      REC_MRETIROTRANSINT = nvl(d.REC_MRETIROTRANSINT, z.REC_MRETIROTRANSINT),
      REC_MATRFEFEC = nvl(d.REC_MATRFEFEC, z.REC_MATRFEFEC),
      REC_MATRFCHK = nvl(d.REC_MATRFCHK, z.REC_MATRFCHK),
      REC_MATRFCMR = nvl(d.REC_MATRFCMR, z.REC_MATRFCMR),
      REC_MATRFCRE = nvl(d.REC_MATRFCRE, z.REC_MATRFCRE),
      REC_MATRFDEB = nvl(d.REC_MATRFDEB, z.REC_MATRFDEB),
      REC_MREVATRFEFEC = nvl(d.REC_MREVATRFEFEC, z.REC_MREVATRFEFEC),
      REC_MREVATRFCMR = nvl(d.REC_MREVATRFCMR, z.REC_MREVATRFCMR),
      REC_MREVATRFCHK = nvl(d.REC_MREVATRFCHK, z.REC_MREVATRFCHK),
      REC_MTOTMISCELANEO = nvl(d.REC_MTOTMISCELANEO, z.REC_MTOTMISCELANEO),
      REC_MABONOTDE = nvl(d.REC_MABONOTDE, z.REC_MABONOTDE),
      REC_MREVABONOTDE = nvl(d.REC_MREVABONOTDE, z.REC_MREVABONOTDE),
      REC_MTRASPASOTDE = nvl(d.REC_MTRASPASOTDE, z.REC_MTRASPASOTDE),
      REC_PAGOKIOSCO = nvl(d.REC_PAGOKIOSCO, z.REC_PAGOKIOSCO),
      REC_REVPAGOKIOSCO = nvl(d.REC_REVPAGOKIOSCO, z.REC_REVPAGOKIOSCO),
      REC_MSELLOSVRD = nvl(d.REC_MSELLOSVRD, z.REC_MSELLOSVRD),
      REC_MEMPRELACION = nvl(d.REC_MEMPRELACION, z.REC_MEMPRELACION),
      REC_MENTRADAS = nvl(d.REC_MENTRADAS, z.REC_MENTRADAS),
      REC_MMOVISTAR = nvl(d.REC_MMOVISTAR, z.REC_MMOVISTAR),
      REC_MENTEL = nvl(d.REC_MENTEL, z.REC_MENTEL),
      REC_MCLARO = nvl(d.REC_MCLARO, z.REC_MCLARO),
      REC_MBLUETEL = nvl(d.REC_MBLUETEL, z.REC_MBLUETEL),
      REC_MWPLANNER = nvl(d.REC_MWPLANNER, z.REC_MWPLANNER),
      REC_MDEVTDENOVIOS = nvl(d.REC_MDEVTDENOVIOS, z.REC_MDEVTDENOVIOS),
      REC_MPATENTES = nvl(d.REC_MPATENTES, z.REC_MPATENTES),
      REC_MSERVICIOS = nvl(d.REC_MSERVICIOS, z.REC_MSERVICIOS),
      REC_MDONACIONESVUELTO = nvl(d.REC_MDONACIONESVUELTO, z.REC_MDONACIONESVUELTO),
      REC_MREVEMPRELACION = nvl(d.REC_MREVEMPRELACION, z.REC_MREVEMPRELACION),
      REC_MREVENTRADAS = nvl(d.REC_MREVENTRADAS, z.REC_MREVENTRADAS),
      REC_MREVWPLANNER = nvl(d.REC_MREVWPLANNER, z.REC_MREVWPLANNER),
      REC_MREVDEVTDENOV = nvl(d.REC_MREVDEVTDENOV, z.REC_MREVDEVTDENOV),
      REC_MREVELITDENOV = nvl(d.REC_MREVELITDENOV, z.REC_MREVELITDENOV),
      REC_MREVPATENTES = nvl(d.REC_MREVPATENTES, z.REC_MREVPATENTES),
      REC_MREVSERVICIOS = nvl(d.REC_MREVSERVICIOS, z.REC_MREVSERVICIOS),
      REC_MREVDONACVUELTO = nvl(d.REC_MREVDONACVUELTO, z.REC_MREVDONACVUELTO),
      REC_MCANJEPUNTOS = nvl(d.REC_MCANJEPUNTOS, z.REC_MCANJEPUNTOS),
      REC_MREVCANJEPUNTOS = nvl(d.REC_MREVCANJEPUNTOS, z.REC_MREVCANJEPUNTOS),
      REC_MCANJEPUNTOSPESOS = nvl(d.REC_MCANJEPUNTOSPESOS, z.REC_MCANJEPUNTOSPESOS),
      REC_MREVCANJEPUNTOSPESOS = nvl(d.REC_MREVCANJEPUNTOSPESOS, z.REC_MREVCANJEPUNTOSPESOS),
      REC_RECTERCEROLINIO = nvl(d.REC_RECTERCEROLINIO, z.REC_RECTERCEROLINIO),
      REC_ECOM = nvl(d.REC_ECOM, z.REC_ECOM),
      REC_DEVRECTERCEROLINIO = nvl(d.REC_DEVRECTERCEROLINIO, z.REC_DEVRECTERCEROLINIO),
      REC_MRECTERCEROCONNECT = nvl(d.REC_MRECTERCEROCONNECT, z.REC_MRECTERCEROCONNECT),
      REC_MCHKFALA = nvl(d.REC_MCHKFALA, z.REC_MCHKFALA),
      REC_MQUICKPAYCMR = nvl(d.REC_MQUICKPAYCMR, z.REC_MQUICKPAYCMR),
      REC_MQUICKPAYBCO = nvl(d.REC_MQUICKPAYBCO, z.REC_MQUICKPAYBCO),
      REC_MTICKETREGNOV = nvl(d.REC_MTICKETREGNOV, z.REC_MTICKETREGNOV),
      REC_MREVTICKETREGNOV = nvl(d.REC_MREVTICKETREGNOV, z.REC_MREVTICKETREGNOV),
      REC_MTOTALPESO = nvl(d.REC_MTOTALPESO, z.REC_MTOTALPESO),
      REC_FPAY = nvl(d.REC_FPAY, z.REC_FPAY),
      REC_MTARJ = nvl(nvl(d.REC_MTRANSBANK, z.REC_MTRANSBANK),0) + nvl(nvl(d.REC_MAEXPRESS, z.REC_MAEXPRESS),0),
      REC_MTICKETRESTAURANT = nvl(nvl(d.REC_MTICKETEDENRED, z.REC_MTICKETEDENRED),0) + nvl(nvl(d.REC_MTICKETSODEXO, z.REC_MTICKETSODEXO),0),
      REC_MTOTATRF = nvl(nvl(d.REC_MATRFEFEC, z.REC_MATRFEFEC),0) + nvl(nvl(d.REC_MATRFCHK, z.REC_MATRFCHK),0) + nvl(nvl(d.REC_MATRFCMR, z.REC_MATRFCMR),0) + nvl(nvl(d.REC_MATRFCRE, z.REC_MATRFCRE),0) + nvl(nvl(d.REC_MATRFDEB, z.REC_MATRFDEB),0),
      REC_MTOTALREVTRF = nvl(nvl(d.REC_MREVATRFEFEC, z.REC_MREVATRFEFEC),0) + nvl(nvl(d.REC_MREVATRFCMR, z.REC_MREVATRFCMR),0) + nvl(nvl(d.REC_MREVATRFCHK, z.REC_MREVATRFCHK),0),
      REC_MTELEFONIA = nvl(nvl(d.REC_MMOVISTAR, z.REC_MMOVISTAR),0) + nvl(nvl(d.REC_MENTEL, z.REC_MENTEL),0) + nvl(nvl(d.REC_MCLARO, z.REC_MCLARO),0) + nvl(nvl(d.REC_MBLUETEL, z.REC_MBLUETEL),0),
      REC_MRECAUDACIONES = nvl(nvl(d.REC_MEMPRELACION, z.REC_MEMPRELACION),0) + nvl(nvl(d.REC_MENTRADAS, z.REC_MENTRADAS),0) + nvl(nvl(d.REC_MMOVISTAR, z.REC_MMOVISTAR),0) + nvl(nvl(d.REC_MENTEL, z.REC_MENTEL),0) + nvl(nvl(d.REC_MCLARO, z.REC_MCLARO),0) + nvl(nvl(d.REC_MBLUETEL, z.REC_MBLUETEL),0) + nvl(nvl(d.REC_MWPLANNER, z.REC_MWPLANNER),0) + nvl(nvl(d.REC_MDEVTDENOVIOS, z.REC_MDEVTDENOVIOS),0) + nvl(nvl(d.REC_MPATENTES, z.REC_MPATENTES),0) + nvl(nvl(d.REC_MSERVICIOS, z.REC_MSERVICIOS),0) + nvl(nvl(d.REC_MDONACIONESVUELTO, z.REC_MDONACIONESVUELTO),0),
      REC_MTOTRECAUDA = nvl(nvl(d.REC_MEMPRELACION, z.REC_MEMPRELACION),0) + nvl(nvl(d.REC_MENTRADAS, z.REC_MENTRADAS),0) + nvl(nvl(d.REC_MMOVISTAR, z.REC_MMOVISTAR),0) + nvl(nvl(d.REC_MENTEL, z.REC_MENTEL),0) + nvl(nvl(d.REC_MCLARO, z.REC_MCLARO),0) + nvl(nvl(d.REC_MBLUETEL, z.REC_MBLUETEL),0) + nvl(nvl(d.REC_MWPLANNER, z.REC_MWPLANNER),0) + nvl(nvl(d.REC_MDEVTDENOVIOS, z.REC_MDEVTDENOVIOS),0) + nvl(nvl(d.REC_MPATENTES, z.REC_MPATENTES),0) + nvl(nvl(d.REC_MSERVICIOS, z.REC_MSERVICIOS),0) + nvl(nvl(d.REC_MDONACIONESVUELTO, z.REC_MDONACIONESVUELTO),0),
      REC_MREVRECAUDACION = nvl(nvl(d.REC_MREVEMPRELACION, z.REC_MREVEMPRELACION),0) + nvl(nvl(d.REC_MREVENTRADAS, z.REC_MREVENTRADAS),0) + nvl(nvl(d.REC_MREVWPLANNER, z.REC_MREVWPLANNER),0) + nvl(nvl(d.REC_MREVDEVTDENOV, z.REC_MREVDEVTDENOV),0) + nvl(nvl(d.REC_MREVELITDENOV, z.REC_MREVELITDENOV),0) + nvl(nvl(d.REC_MREVPATENTES, z.REC_MREVPATENTES),0) + nvl(nvl(d.REC_MREVSERVICIOS, z.REC_MREVSERVICIOS),0) + nvl(nvl(d.REC_MREVDONACVUELTO, z.REC_MREVDONACVUELTO),0),
      REC_MTOTREVRECAUDA = nvl(nvl(d.REC_MREVEMPRELACION, z.REC_MREVEMPRELACION),0) + nvl(nvl(d.REC_MREVENTRADAS, z.REC_MREVENTRADAS),0) + nvl(nvl(d.REC_MREVWPLANNER, z.REC_MREVWPLANNER),0) + nvl(nvl(d.REC_MREVDEVTDENOV, z.REC_MREVDEVTDENOV),0) + nvl(nvl(d.REC_MREVELITDENOV, z.REC_MREVELITDENOV),0) + nvl(nvl(d.REC_MREVPATENTES, z.REC_MREVPATENTES),0) + nvl(nvl(d.REC_MREVSERVICIOS, z.REC_MREVSERVICIOS),0) + nvl(nvl(d.REC_MREVDONACVUELTO, z.REC_MREVDONACVUELTO),0);

    merge into vta_libvta l
    using (select * from vta_carga_z_det where det_carga = p_carga and det_linea = p_linea) d
    on (l.vta_techkey = p_tk)
    when matched then update set
      l.vta_montobol   = nvl(d.VTA_MONTOBOL,  l.vta_montobol),
      l.vta_montofac   = nvl(d.VTA_MONTOFAC,  l.vta_montofac),
      l.vta_montoncr   = nvl(d.VTA_MONTONCR,  l.vta_montoncr),
      l.vta_mmontondb  = nvl(d.VTA_MONTONDB,  l.vta_mmontondb),
      l.vta_montondb   = nvl(d.VTA_MONTONDB,  l.vta_montondb),
      l.vta_montoguia  = nvl(d.REC_MTOTALGUIA, l.vta_montoguia),
      l.vta_totalvta   = nvl(nvl(d.VTA_MONTOBOL, l.vta_montobol), 0)
                       + nvl(nvl(d.VTA_MONTONCR, l.vta_montoncr), 0)
                       + nvl(nvl(d.VTA_MONTOFAC, l.vta_montofac), 0)
                       + nvl(nvl(d.VTA_MONTONDB, l.vta_montondb), 0)
                       + nvl(nvl(d.REC_MTOTALGUIA, l.vta_montoguia), 0);

    -- recalcula recaudacion / revrecauda (filas 58+96 y 59+97 de Form19) desde la ZZZ ya actualizada
    update vta_libvta l
       set (l.vta_recaudacion, l.vta_revrecauda) = (
             select nvl(z.REC_PAGOKIOSCO,0) + nvl(z.REC_MTICKETREGNOV,0), nvl(z.REC_REVPAGOKIOSCO,0) + nvl(z.REC_MREVTICKETREGNOV,0)
               from vta_zzz z where z.rec_techkey = l.vta_techkey)
     where l.vta_techkey = p_tk;

    v_dif := fn_diferencia_z(p_tk);
    if v_dif <> 0 then
      raise_application_error(-20013, 'Z descuadrada tras la modificacion: diferencia ' || v_dif);
    end if;
  end pr_upd_modificar;

  -- ------------------------------------------------------------------
  -- Graba un grupo (fecha / local / terminal). No hace commit: lo hace prc_graba.
  -- ------------------------------------------------------------------
  procedure pr_graba_grupo (p_carga in number, p_fecha in date, p_local in number,
                            p_term in number, p_usuario in varchar2,
                            o_msg out varchar2) is
    v_n        number;
    v_tk       number;
    v_linea    number;
    v_tcarga   varchar2(20);
    v_boli     number := 0;
    v_nrollo   number := 0;
    v_glosa    varchar2(100);
  begin
    -- 1) Revalidacion: la Z no esta cerrada (termstat estado 1 o 2)
    select count(*) into v_n
      from vta_termstat
     where ter_local = p_local and ter_terminal = p_term and ter_fecha = p_fecha
       and ter_estado in (1, 2);
    if v_n > 0 then
      raise_application_error(-20010, 'La Z del terminal esta cerrada (termstat estado 1 o 2); no se reemplaza');
    end if;

    -- Linea Z del grupo
    select max(det_linea), max(det_tipo_carga)
      into v_linea, v_tcarga
      from vta_carga_z_det
     where det_carga = p_carga and det_fecha = p_fecha
       and det_local = p_local and det_terminal = p_term and det_estado = 'OK';
    if v_linea is null then
      raise_application_error(-20011, 'El grupo no tiene su Z en el detalle');
    end if;

    v_glosa := 'CARGA MASIVA DE CIERRE Z - CARGA ' || p_carga;

    if v_tcarga = 'MODIFICAR' then
      -- MODIFICAR: la Z debe existir
      begin
        select vta_techkey into v_tk
          from vta_libvta
         where vta_fecha_venta = p_fecha and vta_local = p_local and vta_terminal = p_term
           and vta_tiporeg = 'F8' and vta_secuencia = 99 and vta_estado = 'A';
      exception
        when no_data_found then
          raise_application_error(-20014, 'La Z no existe; no se puede MODIFICAR');
      end;
      pr_upd_modificar(p_carga, v_linea, v_tk);
      o_msg := 'Modificado: Z (solo montos informados)';

    else
      -- INGRESAR: reemplazo como Form19 + borrado de la ZZZ (huerfana en Form19)
      begin
        select nvl(vta_bolinicial, 0), nvl(vta_nrollo, 0)
          into v_boli, v_nrollo
          from vta_libvta
         where vta_fecha_venta = p_fecha and vta_local = p_local and vta_terminal = p_term
           and vta_tiporeg = 'F8' and vta_secuencia = 99 and vta_estado = 'A';
      exception
        when no_data_found then
          v_boli := 0; v_nrollo := 0;
      end;

      delete from vta_zzz
       where rec_techkey in (select l.vta_techkey from vta_libvta l
                              where l.vta_fecha_venta = p_fecha and l.vta_local = p_local
                                and l.vta_terminal = p_term and l.vta_tiporeg = 'F8'
                                and l.vta_techkey is not null);
      delete from vta_libvta
       where vta_fecha_venta = p_fecha and vta_local = p_local and vta_terminal = p_term
         and vta_tiporeg = 'F8';

      v_tk := fn_techkey;
      pr_ins_libvta(p_carga, v_linea, v_boli, v_nrollo, v_tk);
      pr_ins_zzz(p_carga, v_linea, v_tk);

      -- TERMSTAT -1 solo si no existe, con marca C_MASIVA
      insert into vta_termstat (ter_local, ter_terminal, ter_fecha, ter_estado, ter_notas, ter_cerradopor)
      select p_local, p_term, p_fecha, -1, v_glosa, 'C_MASIVA' from dual
       where not exists (select 1 from vta_termstat
                          where ter_local = p_local and ter_terminal = p_term and ter_fecha = p_fecha);

      o_msg := 'Grabado: Z';
    end if;

    -- Cuadratura: rec_mprepclaro = rec_mdiferenciaz anterior; rec_mdiferenciaz = 0 (grupo CARGADO = cuadrada)
    update vta_zzz z
       set z.rec_mprepclaro = z.rec_mdiferenciaz,
           z.rec_mdiferenciaz = 0
     where z.rec_techkey = v_tk;

    -- Estado de recaudacion del local (vta_strecauda), como Form19.VerificaCuadraturaREC
    update vta_estatus t
       set t.vta_strecauda = (
             select case when (
                   sum(decode(l.vta_tiporeg, 'F8', decode(l.vta_secuencia, 99, l.vta_recaudacion, 0), 0))
                 - sum(decode(l.vta_tiporeg, 'LV', l.vta_recaudacion, 0))
                 + sum(decode(l.vta_tiporeg, 'F8', decode(l.vta_secuencia, 99, l.vta_revrecauda, 0), 0))
                 - sum(decode(l.vta_tiporeg, 'LV', l.vta_revrecauda, 0)) ) = 0
                 then 1 else 0 end
               from vta_libvta l
              where l.vta_fecha_venta = p_fecha and l.vta_local = p_local)
     where t.vta_stfecha = p_fecha and t.vta_stlocal = p_local;
  end pr_graba_grupo;

  procedure prc_graba (p_flg_pais in varchar2, p_carga in number, p_usuario in varchar2,
                       o_grupos_ok out number, o_grupos_error out number) is
    type t_fec is table of date index by pls_integer;
    type t_num is table of number index by pls_integer;
    v_fechas  t_fec;
    v_locales t_num;
    v_terms   t_num;
    v_usuario varchar2(50);
    v_msg     varchar2(1000);
    v_grupo   varchar2(200);
    e_tomado  exception;
  begin
    o_grupos_ok := 0; o_grupos_error := 0;
    pr_config(p_flg_pais);
    v_usuario := nvl(p_usuario, fn_usuario(p_carga));
    commit;

    select res_fecha, res_local, res_terminal
      bulk collect into v_fechas, v_locales, v_terms
      from vta_carga_z_res
     where res_carga = p_carga
       and res_estado = PKG_F8_CARGA_MASIVA_Z.c_estado_ok
     order by res_fecha, res_local, res_terminal;

    prc_log(p_carga, null, 'GRABADO', 'INICIO', to_char(v_fechas.count),
            'Inicio de Cargar: ' || v_fechas.count || ' grupo(s) ' || PKG_F8_CARGA_MASIVA_Z.c_estado_ok, v_usuario);

    for g in 1 .. v_fechas.count loop
      v_grupo := to_char(v_fechas(g), 'dd-mm-yyyy') || ' L' || v_locales(g) || ' T' || v_terms(g);
      begin
        update vta_carga_z_res
           set res_fechahora = sysdate
         where res_carga = p_carga and res_fecha = v_fechas(g)
           and res_local = v_locales(g) and res_terminal = v_terms(g)
           and res_estado = PKG_F8_CARGA_MASIVA_Z.c_estado_ok;
        if sql%rowcount = 0 then
          raise e_tomado;
        end if;
        pr_graba_grupo(p_carga, v_fechas(g), v_locales(g), v_terms(g), v_usuario, v_msg);
        update vta_carga_z_res
           set res_estado = c_estado_grabado, res_mensaje = substr(v_msg, 1, 1000), res_fechahora = sysdate
         where res_carga = p_carga and res_fecha = v_fechas(g)
           and res_local = v_locales(g) and res_terminal = v_terms(g);
        commit;
        o_grupos_ok := o_grupos_ok + 1;
        prc_log(p_carga, null, 'GRABADO', 'GRUPO', v_grupo, v_msg, v_usuario);
      exception
        when e_tomado then
          rollback;
          prc_log(p_carga, null, 'GRABADO', 'GRUPO', v_grupo,
                  'Se omite: ya no estaba ' || PKG_F8_CARGA_MASIVA_Z.c_estado_ok || ' (lo grabo otra ejecucion de Cargar)', v_usuario);
        when others then
          if sqlcode between -20999 and -20000 then
            v_msg := 'No se grabo: ' || substr(sqlerrm, 12);
          else
            v_msg := 'No se grabo (error Oracle): ' || sqlerrm;
          end if;
          rollback;
          update vta_carga_z_res
             set res_estado = 'ERROR', res_mensaje = substr(v_msg, 1, 1000), res_fechahora = sysdate
           where res_carga = p_carga and res_fecha = v_fechas(g)
             and res_local = v_locales(g) and res_terminal = v_terms(g);
          commit;
          o_grupos_error := o_grupos_error + 1;
          prc_log(p_carga, null, 'GRABADO', 'GRUPO', v_grupo, v_msg, v_usuario);
      end;
    end loop;

    prc_log(p_carga, null, 'GRABADO', 'FIN', null,
            'Fin de Cargar. Grupos ' || c_estado_grabado || ': ' || o_grupos_ok
            || ', ERROR: ' || o_grupos_error, v_usuario);
  exception
    when others then
      rollback;
      if g_cfg.pais = upper(trim(p_flg_pais)) then
        prc_log(p_carga, null, 'ERROR', null, null, 'prc_graba: ' || sqlerrm, v_usuario);
      end if;
      raise;
  end prc_graba;

end PKG_F8_GRABA_MASIVA_Z;
/
