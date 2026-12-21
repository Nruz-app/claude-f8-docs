# FCDVT-32 — Diseño técnico de base de datos

Scripts en `docs/sql/FCDVT-32-cambia-fecha-contable-faco/`. No se toca `PKG_FACO_F8_INT_SAP` ni ninguna tabla existente salvo el `UPDATE` de `SAP_ENVIADOS_FACO` en CON ERROR EN SAP.

## 1. Por qué una tabla de override

- En POR ENVIAR no existe un registro persistente: `VTA_ENVIOCONTAB_FACO` se llena en la búsqueda y se borra al terminar (`02` §2). En la 22 la fecha es `SYSDATE`.
- `A_ID_GUID` cambia en cada búsqueda; `A_NUMERO_PAQUETE` es determinístico (`REC-…` / `COM-…`).
- Por lo tanto la corrección se guarda por paquete y el exe la aplica al llamar a `PRC_INS_SAP_ENVIADOS`.
- Tabla propia de FACO (no `VTA_CAMBIO_FECHA_CONTABLE` de Chile): patrón de tablas por país y sin riesgo de que un número de paquete de Chile coincida con uno de Colombia.

## 2. Tabla `VTA_FACOCAMBIO_FECHA_CONTABLE`

| Columna | Tipo | Nulo | Uso |
|---|---|---|---|
| `A_NUMERO_PAQUETE` | VARCHAR2(100) | NOT NULL, PK `PK_FACOCAMBIO_FECHA_CONTABLE` | Clave (el largo de `VTA_ENVIOCONTAB_FACO`) |
| `D_FECHA_CONTABLE` | DATE | NULL | Fecha de envío corregida (col 10 en la 22; la contable en las demás) |
| `D_FECHA_IDPAREO` | DATE | NULL | Fecha contable corregida de la 22 (col 4, `N_IDPAREO`) |
| `D_FECHA_MODIFICACION` | DATE | NULL | `SYSDATE` del último cambio |

Las dos fechas admiten `NULL` (en la 22 se puede corregir una sola; al menos una debe venir informada). No se guarda `D_FECHA_VENTA`: la venta no se edita.

## 3. Package `PKG_F8_CAMBIA_FEC_CONT_FACO`

Nombre abreviado: `PKG_F8_CAMBIA_FECHA_CONTABLE_FACO` tiene 33 caracteres (límite 30 en Oracle 10.2).

### `prc_cambia_fechas(p_numero_paquete, p_fecha_contable, p_fecha_idpareo)`

- Las dos fechas viajan como texto `yyyymmdd` o `NULL` (`NULL` = no se cambia).
- Si las dos vienen `NULL` → `RAISE_APPLICATION_ERROR(-20002, ...)`.
- `MERGE` en la tabla por `a_numero_paquete`: `d_fecha_contable = NVL(to_date(p_fecha_contable,'yyyymmdd'), d_fecha_contable)`, `d_fecha_idpareo = NVL(...)`, `d_fecha_modificacion = sysdate`. Conserva la fecha ya guardada si el parámetro llega `NULL`.
- `COMMIT` al final (el proyecto no usa transacciones: cada llamada se confirma sola).

En `CON ERROR EN SAP` el exe sigue llamando a `prc_cambia_fecha_contable(p_estado, p_numero_paquete, p_id_guid, p_nueva_fecha)`: `UPDATE SAP_ENVIADOS_FACO` (`d_fecha_contable`, y `n_idpareo` si es la 22). Si no actualiza ninguna fila → ORA-20001. No cambia.

### `fnc_get_fecha_contable(p_numero_paquete)` y `fnc_get_fecha_idpareo(p_numero_paquete) RETURN DATE`

Devuelven la fecha guardada o `NULL` (`NO_DATA_FOUND`). Se llaman desde el exe con `select ... from dual`.

## 4. Permisos

`GRANT EXECUTE` al usuario del exe (como dueño) y sinónimo privado (como DBA). Sin el sinónimo, el exe da PLS-00201 porque llama al package sin esquema.

## 5. Compatibilidad

- Oracle 10.2: `MERGE` con las dos ramas (desde 9i), sin `LISTAGG`, sin compound triggers.
- No depende de FCDVT-27: se instala en cualquier orden.
