# FCDVT-27 — Diseño técnico de base de datos

Scripts en `docs/sql/FCDVT-27-cambia-fecha-contable-chi/`. No se toca `PKG_FR_F8_INT_SAP`.

## 1. Alternativas evaluadas

| Alternativa | Resultado |
|---|---|
| Reutilizar `PRC_UPDATE_F8_FECHA_CONTABLE` en POR ENVIAR | Descartada: actualiza `SAP_ENVIADOS_FR`, donde POR ENVIAR no existe (`02` §5) |
| Actualizar `VTA_ENVIOCONTAB_FR` | Descartada: es temporal (se borra al terminar la búsqueda) |
| Clave por `A_ID_GUID` | Descartada: `sys_guid()` cambia en cada búsqueda |
| **Override por `A_NUMERO_PAQUETE` + aplicarlo al enviar** | Elegida |

## 2. Tabla `VTA_CAMBIO_FECHA_CONTABLE`

| Columna | Tipo | Nulo |
|---|---|---|
| `A_NUMERO_PAQUETE` | VARCHAR2(100) | NOT NULL, PK `PK_CAMBIO_FECHA_CONTABLE` |
| `D_FECHA_CONTABLE` | DATE | NOT NULL |
| `D_FECHA_MODIFICACION` | DATE | NULL |

## 3. Package `PKG_F8_CAMBIA_FECHA_CONTABLE`

- `prc_cambia_fecha_contable(p_estado, p_numero_paquete, p_id_guid, p_nueva_fecha 'yyyymmdd')`:
  - `CON ERROR EN SAP` → `UPDATE sap_enviados_fr SET d_fecha_contable = to_date(..) WHERE a_id_guid AND a_numero_paquete AND a_operacion = 'COMPENSA' AND a_estado = 'CON ERROR EN SAP'`.
  - `POR ENVIAR` → `MERGE` en la tabla de override.
  - `COMMIT` al final.
- `fnc_get_fecha_contable(p_numero_paquete) RETURN DATE` → override o `NULL`.

Diferencia con el gemelo de Colombia (`PKG_F8_CAMBIA_FEC_CONT_FACO`): Chile no valida `SQL%ROWCOUNT` (un `UPDATE` sin filas se toma como éxito) y no toca `N_IDPAREO` (en Chile SAP no lo usa como fecha contable).

## 4. Permisos

Grant (como dueño) y sinónimo privado (como DBA) para el usuario del exe. El sinónimo se agregó en la revisión del 02-12-2026.
