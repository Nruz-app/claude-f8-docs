-- ============================================================================
-- FCDVT-32 - Paso 01: tabla de correccion de fecha antes del envio (Colombia)
-- Objeto : VTA_FACOCAMBIO_FECHA_CONTABLE (tabla NUEVA)
-- Exe    : Form159.btnActFecha_Click -> cambiarFechasFaco
--          -> PKG_F8_CAMBIA_FEC_CONT_FACO.prc_cambia_fechas
--          Form159.btnEnviar_Click -> obtenerFechaContableFaco / obtenerFechaIdPareoFaco
--          (Form159.frm y Form177.frm, marcas 11-12-2026 FCDVT-32)
-- Pais   : solo Falabella Colombia (FACO), estado POR ENVIAR
-- Uso    : guarda la fecha corregida de un paquete en estado POR ENVIAR. Al
--          enviar, Form159 la consulta y la manda a SAP en lugar de la calculada:
--            - D_FECHA_CONTABLE: col 10 "Fech Envio." en la operacion 22 y
--              "Fech Con." en las demas (FNC_GET_FECHA_CONTABLE);
--            - D_FECHA_IDPAREO : col 4 "Fech Con." de la operacion 22 (RC.),
--              yyyymmdd (FNC_GET_FECHA_IDPAREO).
--          NULL en una columna = esa fecha no se corrige (en la 22 el exe puede
--          cambiar una sola de las dos). La fecha de venta (D_FECHA_VENTA) no
--          se corrige.
--          Para CON ERROR EN SAP no hace falta: se actualiza SAP_ENVIADOS_FACO.
-- Clave  : A_NUMERO_PAQUETE (estable: REC-... / COM-...; el A_ID_GUID de POR
--          ENVIAR es sys_guid() y cambia en cada busqueda).
-- Gemelo : VTA_CAMBIO_FECHA_CONTABLE de FCDVT-27 (Chile). Tabla propia por pais
--          para que no choquen claves de paquete entre Chile y Colombia.
-- Hist.  09-12-2026: esta tabla se creo con D_FECHA_CONTABLE NOT NULL y el 01b
--          de esa fecha agrego D_FECHA_VENTA (Colombia corrigiendo la venta).
--          11-12-2026: la venta deja de corregirse; las dos columnas de la
--          correccion son D_FECHA_CONTABLE y D_FECHA_IDPAREO. Una base con la
--          version del 09-12 se actualiza con 01b_alter_fecha_idpareo.sql.
-- ============================================================================

CREATE TABLE VTA_FACOCAMBIO_FECHA_CONTABLE (
    A_NUMERO_PAQUETE     VARCHAR2(100) NOT NULL,
    D_FECHA_CONTABLE     DATE,
    D_FECHA_IDPAREO      DATE,
    D_FECHA_MODIFICACION DATE,
    CONSTRAINT PK_FACOCAMBIO_FECHA_CONTABLE PRIMARY KEY (A_NUMERO_PAQUETE)
);
