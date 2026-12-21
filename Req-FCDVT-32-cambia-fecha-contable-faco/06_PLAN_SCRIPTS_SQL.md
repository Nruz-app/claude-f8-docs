# FCDVT-32 — Scripts SQL

Carpeta `docs/sql/FCDVT-32-cambia-fecha-contable-faco/` (índice en su `00_LEEME.md`). Todos los `.sql` en ASCII con CRLF, revisados a mano (en esta copia no está `sql-lint`). **Ninguno se ejecutó.**

| Orden | Archivo | Qué hace | Quién / cómo |
|---|---|---|---|
| 0 | `00_prechecks.sql` | Solo lectura: existencia de `SAP_ENVIADOS_FACO` / `VTA_ENVIOCONTAB_FACO`, columnas, operaciones y estados, largo del paquete, que los objetos nuevos no existan | Dueño de las tablas |
| 1 | `INSTALAR.sql` → `01_tabla_faco_cambio_fecha_contable.sql` | Crea la tabla (`D_FECHA_CONTABLE` y `D_FECHA_IDPAREO`, las dos `NULL`, sin `D_FECHA_VENTA`) | Dueño |
| 1b | `01b_alter_fecha_idpareo.sql` | Solo para una base con la versión del 09-12: agrega `D_FECHA_IDPAREO` (y en los paquetes `REC-` ya corregidos le copia `D_FECHA_CONTABLE`, 14-12-2026), borra las correcciones de solo fecha de venta y quita `D_FECHA_VENTA` (lo invoca `ACTUALIZAR_20261211.sql`; no va en `INSTALAR.sql`) | Solo test |
| 2 | `INSTALAR.sql` → `02_pkg_f8_cambia_fec_cont_faco_spec.sql` | Spec | Dueño |
| 3 | `INSTALAR.sql` → `03_pkg_f8_cambia_fec_cont_faco_body.sql` | Body | Dueño |
| 4 | `04_grants_sinonimos.sql` | Bloque A grant (dueño), bloque B sinónimo (DBA); valores en `-- EDITAR` | Aparte |
| 5 | `05_pruebas.sql` | Solo lectura: `VALID`, overrides, paquetes enviados con la fecha nueva (Q4 `OK = S`), candidatos CON ERROR | Después de probar |
| — | `ACTUALIZAR_20261211.sql` | 11-12-2026: `01b` → `02` → `03` para una base que ya tiene la versión del 09-12-2026 (test) | Test |
| 99 | `99_rollback.sql` | Por partes: sinónimo + grant, package, tabla | Solo si hay que volver atrás |

- No son idempotentes (`CREATE TABLE` falla si ya existe): para reinstalar, primero `99`.
- El rollback no revierte las fechas ya cambiadas en `SAP_ENVIADOS_FACO`.
- Además, `11_SELECTS_VERIFICACION.sql` (en esta carpeta de análisis) confirma los supuestos antes de probar.
