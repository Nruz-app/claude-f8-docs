-- ============================================================================
-- FCDVT-32 - Paso 01: tabla de correccion de fecha contable (Falabella Colombia)
-- Objeto : VTA_FACOCAMBIO_FECHA_CONTABLE (tabla NUEVA)
-- Exe    : Form159.btnActFecha_Click -> cambiarFechaContableFaco
--          -> PKG_F8_CAMBIA_FEC_CONT_FACO.prc_cambia_fecha_contable
--          Form159.btnEnviar_Click -> obtenerFechaContableFaco
--          (Form159.frm, marcas 02-12-2026 FCDVT-32)
-- Pais   : solo Falabella Colombia (FACO), todas las operaciones
-- Uso    : guarda la fecha corregida de un paquete en estado POR ENVIAR. Al
--          enviar, Form159 la consulta (FNC_GET_FECHA_CONTABLE) y la manda a
--          SAP en lugar de la calculada:
--            - D_FECHA_CONTABLE ("Fech Envio" en la operacion 22, "Fech Con."
--              en las demas);
--            - en la operacion 22 (RC.) tambien N_IDPAREO = yyyymmdd de la
--              misma fecha ("Fech Con." de la 22).
--          Para CON ERROR EN SAP no hace falta: se actualiza SAP_ENVIADOS_FACO.
-- Clave  : A_NUMERO_PAQUETE (estable: REC-... / COM-...; el A_ID_GUID de POR
--          ENVIAR es sys_guid() y cambia en cada busqueda).
-- Gemelo : VTA_CAMBIO_FECHA_CONTABLE de FCDVT-27 (Chile). Tabla propia por pais
--          para que no choquen claves de paquete entre Chile y Colombia.
-- ============================================================================

CREATE TABLE VTA_FACOCAMBIO_FECHA_CONTABLE (
    A_NUMERO_PAQUETE     VARCHAR2(100) NOT NULL,
    D_FECHA_CONTABLE     DATE          NOT NULL,
    D_FECHA_MODIFICACION DATE,
    CONSTRAINT PK_FACOCAMBIO_FECHA_CONTABLE PRIMARY KEY (A_NUMERO_PAQUETE)
);
