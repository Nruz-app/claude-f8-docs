# FCDVT-32 — Diseño técnico de base de datos

Scripts en `docs/sql/FCDVT-32/`. No se toca `PKG_FACO_F8_INT_SAP` ni ninguna tabla existente salvo el `UPDATE` de `SAP_ENVIADOS_FACO` en CON ERROR EN SAP.

## 1. Por qué una tabla de override

- En POR ENVIAR no existe un registro persistente: `VTA_ENVIOCONTAB_FACO` se llena en la búsqueda y se borra al terminar (`02` §2). En la 22 la fecha es `SYSDATE`.
- `A_ID_GUID` cambia en cada búsqueda; `A_NUMERO_PAQUETE` es determinístico (`REC-…` / `COM-…`).
- Por lo tanto la corrección se guarda por paquete y el exe la aplica al llamar a `PRC_INS_SAP_ENVIADOS`.
- Tabla propia de FACO (no `VTA_CAMBIO_FECHA_CONTABLE` de Chile): patrón de tablas por país y sin riesgo de que un número de paquete de Chile coincida con uno de Colombia.

## 2. Tabla `VTA_FACOCAMBIO_FECHA_CONTABLE`

| Columna | Tipo | Nulo | Uso |
|---|---|---|---|
| `A_NUMERO_PAQUETE` | VARCHAR2(100) | NOT NULL, PK `PK_FACOCAMBIO_FECHA_CONTABLE` | Clave (el largo de `VTA_ENVIOCONTAB_FACO`) |
| `D_FECHA_CONTABLE` | DATE | NOT NULL | Fecha corregida |
| `D_FECHA_MODIFICACION` | DATE | NULL | `SYSDATE` del último cambio |

No guarda `N_IDPAREO`: en la 22 se deriva de la misma fecha (`yyyymmdd`) en el exe.

## 3. Package `PKG_F8_CAMBIA_FEC_CONT_FACO`

Nombre abreviado: `PKG_F8_CAMBIA_FECHA_CONTABLE_FACO` tiene 33 caracteres (límite 30 en Oracle 10.2).

### `prc_cambia_fecha_contable(p_estado, p_numero_paquete, p_id_guid, p_nueva_fecha)`

| `p_estado` | Acción |
|---|---|
| `'POR ENVIAR'` | `MERGE` en la tabla de override (`to_date(p_nueva_fecha,'yyyymmdd')`, `d_fecha_modificacion = sysdate`) |
| `'CON ERROR EN SAP'` | `UPDATE SAP_ENVIADOS_FACO SET d_fecha_contable = to_date(...), n_idpareo = to_number(p_nueva_fecha) si es la 22, d_fecha_update = trunc(sysdate) WHERE a_id_guid AND a_numero_paquete AND a_estado = 'CON ERROR EN SAP'`. Si no actualiza ninguna fila → `RAISE_APPLICATION_ERROR(-20001, ...)` |
| otro | no hace nada |

- "Es la 22": `a_operacion IN ('RC.', 'REC.') OR a_movimiento = 'ECH'` (la búsqueda de la 22 filtra por `ECH` y el package conoce `REC.` en `PRC_LOGDET_F8_D`).
- `COMMIT` al final (el proyecto no usa transacciones: cada llamada se confirma sola).
- La fecha viaja como texto `yyyymmdd` para no depender del NLS.

### `fnc_get_fecha_contable(p_numero_paquete) RETURN DATE`

Devuelve el override o `NULL` (`NO_DATA_FOUND`). Se llama desde el exe con `select ... from dual`.

## 4. Permisos

`GRANT EXECUTE` al usuario del exe (como dueño) y sinónimo privado (como DBA). Sin el sinónimo, el exe da PLS-00201 porque llama al package sin esquema.

## 5. Compatibilidad

- Oracle 10.2: `MERGE` con las dos ramas (desde 9i), sin `LISTAGG`, sin compound triggers.
- No depende de FCDVT-27: se instala en cualquier orden.
