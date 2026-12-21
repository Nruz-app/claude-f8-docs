-- ============================================================================
-- FCDVT-37 - Paso 10: pruebas de SOLO LECTURA (Tottus Chile, SFCL)
-- Despues de INSTALAR.sql y de buscar/enviar Vendedor/Cajero en Envio Contable
-- (Form159, operacion 1-Vendedor/Cajero) con un usuario de Tottus.
-- PRC_LOGCAB_F8 y PRC_LOGDET_F8 solo hacen SELECT (no graban): se pueden llamar
-- para ver el XML que recibiria SAP.
-- P1 y P2 tienen un bloque -- EDITAR con el rango de fechas de venta.
-- Ejecutar conectado como el duenio de las tablas VTA_* (sin prefijo de esquema).
-- ============================================================================

set serveroutput on size 1000000

prompt === P1. Paquetes que tiene que mostrar POR ENVIAR (uno por dia y local) ===
prompt -- Comparar con la grilla de Form159: mismo N. Paquete, Monto y cantidad. --

with p as (
  -- EDITAR: rango de fechas de venta (como en Form159) y local (0 = TODOS)
  select date '2026-07-01' as desde,
         date '2026-07-26' as hasta,
         0 as id_local
    from dual
), pend as (
  select d.ven_fecha, d.ven_local, d.ven_rut, d.ven_monto
    from vta_sfcldifvend d, p
   where d.ven_fecha between p.desde and p.hasta
     and (p.id_local = 0 or d.ven_local = p.id_local)
     and not exists (select 1
                       from sap_enviados2 s
                      where s.a_numero_paquete = 'COM-VC-' || to_char(d.ven_fecha, 'YYYYMMDD')
                                                 || '-' || d.ven_local || '-' || d.ven_rut)
), agr as (
  select 'COM-VC-' || to_char(pend.ven_fecha, 'YYYYMMDD') || '-' || pend.ven_local as numero_paquete,
         pend.ven_fecha, pend.ven_local,
         count(*) as movimientos,
         count(distinct pend.ven_rut) as cajeros,
         sum(pend.ven_monto) as monto
    from pend
   group by pend.ven_fecha, pend.ven_local
  having sum(pend.ven_monto) <> 0
)
select agr.*
  from agr
 where not exists (select 1
                     from sap_enviados2 s
                    where s.a_numero_paquete = agr.numero_paquete)
 order by agr.ven_local, agr.ven_fecha;

prompt === P2. Cuadratura por dia y local: movimientos contra lo enviado =========
prompt -- TOTAL_MOV = ENVIADO_CAJERO (paquetes viejos) + ENVIADO_GRUPO (FCDVT-37) --
prompt --             + PENDIENTE.                                               --
prompt -- OK              : todo enviado.                                        --
prompt -- PENDIENTE       : sale en POR ENVIAR (no hay paquete del dia).         --
prompt -- DUPLICADO       : hay un paquete por cajero grabado DESPUES del        --
prompt --                   agrupado (solo pasa si se volvio al body anterior).  --
prompt -- CAMBIOS DESPUES : hay paquete del dia y despues se cargaron o          --
prompt --                   cambiaron movimientos; NO vuelven a salir            --
prompt --                   (ver 00_LEEME.md, riesgos).                          --
prompt -- VARIOS PAQUETES : mas de un paquete del dia y local (revisar).         --
prompt -- D_FECHA_INSERCION es solo el dia: un duplicado del mismo dia no se ve. --

with p as (
  -- EDITAR: rango de fechas de venta
  select date '2026-07-01' as desde,
         date '2026-07-31' as hasta
    from dual
), mov as (
  select d.ven_fecha, d.ven_local, sum(d.ven_monto) as total_mov
    from vta_sfcldifvend d, p
   where d.ven_fecha between p.desde and p.hasta
   group by d.ven_fecha, d.ven_local
), env as (
  select q.d_fecha_venta, q.n_mlocal,
         sum(case when q.guiones = 4 then q.n_monto else 0 end) as enviado_cajero,
         sum(case when q.guiones = 3 then q.n_monto else 0 end) as enviado_grupo,
         sum(case when q.guiones = 3 then 1 else 0 end) as paquetes_grupo,
         max(case when q.guiones = 4 then q.d_fecha_insercion end) as ult_ins_cajero,
         min(case when q.guiones = 3 then q.d_fecha_insercion end) as ins_grupo
    from (select e.d_fecha_venta, e.n_mlocal, e.n_monto, e.d_fecha_insercion,
                 length(e.a_numero_paquete)
                   - length(replace(e.a_numero_paquete, '-', '')) as guiones
            from sap_enviados2 e, p
           where e.a_movimiento = 'VC'
             and e.a_numero_paquete like 'COM-VC-%'
             and e.d_fecha_venta between p.desde and p.hasta) q
   group by q.d_fecha_venta, q.n_mlocal
), c as (
  select m.ven_fecha, m.ven_local, m.total_mov,
         nvl(v.enviado_cajero, 0) as enviado_cajero,
         nvl(v.enviado_grupo, 0) as enviado_grupo,
         nvl(v.paquetes_grupo, 0) as paquetes_grupo,
         m.total_mov - nvl(v.enviado_cajero, 0) - nvl(v.enviado_grupo, 0) as pendiente,
         case when v.ult_ins_cajero > v.ins_grupo then 1 else 0 end as cajero_despues_grupo
    from mov m, env v
   where v.d_fecha_venta (+) = m.ven_fecha
     and v.n_mlocal (+) = m.ven_local
)
select c.*,
       case
         when c.paquetes_grupo > 1 then 'VARIOS PAQUETES'
         when c.cajero_despues_grupo = 1 then 'DUPLICADO'
         when c.pendiente = 0 then 'OK'
         when c.paquetes_grupo = 0 then 'PENDIENTE'
         else 'CAMBIOS DESPUES'
       end as veredicto
  from c
 order by c.ven_local, c.ven_fecha;

prompt === P3. Ultimos envios VC agrupados (A_ID_GUID para el bloque P4) ========

select e.a_numero_paquete, e.a_id_guid, e.a_estado, e.n_monto,
       e.d_fecha_venta, e.d_fecha_contable, e.a_descripcion
  from sap_enviados2 e
 where e.a_movimiento = 'VC'
   and e.a_numero_paquete like 'COM-VC-%'
   and length(e.a_numero_paquete) - length(replace(e.a_numero_paquete, '-', '')) = 3
   and e.d_fecha_insercion >= trunc(sysdate) - 7
 order by e.d_fecha_insercion desc, e.a_numero_paquete;

prompt === P4. XML que recibiria SAP para un paquete agrupado =====================
prompt -- Esperado: <TextoCabecera> = <local>/COMPENSA VC y un solo <item> con    --
prompt -- <TextoPosicion>COMPENSACION-VC-<fecha>-<local></TextoPosicion> (sin RUT). --

declare
  -- EDITAR: A_ID_GUID de SAP_ENVIADOS2 (consulta P3)
  v_guid  varchar2(33) := 'PEGAR_AQUI_EL_A_ID_GUID';
  v_xml   clob;
  v_pos   number;

  procedure imprime(p_titulo varchar2, p_xml clob) is
  begin
    dbms_output.put_line('--- ' || p_titulo);
    if p_xml is null then
      dbms_output.put_line('Sin XML: revisar el GUID');
      return;
    end if;
    v_pos := 1;
    while v_pos <= dbms_lob.getlength(p_xml) loop
      dbms_output.put_line(dbms_lob.substr(p_xml, 250, v_pos));
      v_pos := v_pos + 250;
    end loop;
  end imprime;
begin
  pkg_f8_int_sap.prc_logcab_f8(v_guid, 'COMPENSACION', v_xml);
  imprime('Cabecera', v_xml);
  v_xml := null;
  pkg_f8_int_sap.prc_logdet_f8(v_guid, v_xml);
  imprime('Detalle', v_xml);
end;
/
