-- ============================================================================
-- FCDVT-27 - Paso 01: tabla de correccion de fecha contable (Falabella Chile)
-- Objeto : VTA_CAMBIO_FECHA_CONTABLE (tabla NUEVA)
-- Exe    : Form159.btnActFecha_Click -> PKG_F8_CAMBIA_FECHA_CONTABLE
--          (Form159.frm, marcas 01-12-2026 FCDVT-27)
-- Pais   : solo Falabella Chile (operacion COMPENSA)
-- Uso    : guarda la fecha contable corregida de un paquete en estado POR ENVIAR.
--          Al enviar, Form159 la consulta (FNC_GET_FECHA_CONTABLE) y la manda a
--          SAP en lugar de la fecha calculada (sysdate). Para CON ERROR EN SAP
--          no hace falta: se actualiza directo SAP_ENVIADOS_FR.
-- Clave  : A_NUMERO_PAQUETE (estable; el A_ID_GUID de POR ENVIAR es sys_guid() y
--          cambia en cada busqueda, por eso NO sirve de clave).
-- ============================================================================

CREATE TABLE VTA_CAMBIO_FECHA_CONTABLE (
    A_NUMERO_PAQUETE     VARCHAR2(100) NOT NULL,
    D_FECHA_CONTABLE     DATE          NOT NULL,
    D_FECHA_MODIFICACION DATE,
    CONSTRAINT PK_CAMBIO_FECHA_CONTABLE PRIMARY KEY (A_NUMERO_PAQUETE)
);
