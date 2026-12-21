# FCDVT-1: estado congelado antes de la v2.1 (16-12-2026)

Copia de los archivos que cambiaron en la v2.1 ("enfocado en producción", diferencias de `VTA_ZZZ`
entre test y producción), tal como estaban en la v2 del 15-12-2026. **No se ejecuta**; sirve para
comparar.

| Archivo | Qué cambió en la v2.1 |
|---|---|
| `00_homologa_zzz.sql` | La v1 agregaba `REC_APP` diciendo que existía en producción (no existe). Ahora crea en desa/test solo las columnas de `VTA_ZZZ` de producción que falten |
| `00_prechecks.sql` | Se agregan §13 a §15 (columnas que usa la carga, `NOT NULL` sin default, columnas que no están en producción) |
| `04c_pkg_f8_graba_masiva_z_body.sql` | Montos con `nvl(…, 0)` al insertar en `VTA_ZZZ` y `VTA_LIBVTA`; encabezado con la regla de producción |
| `traspaso_test/*` | Paso 2 `00_homologa_zzz.sql` |
| `INSTALAR.sql`, `99_rollback.sql`, `00_LEEME.md` | Notas |
| `02_tablas_carga_z.sql` | v2.2 (16-12-2026): los `create` pasaron de un bloque PL/SQL (`crea` + `execute immediate`, marca `{P}`) a DDL directo; mismas columnas, tipos y claves |

La versión v1 completa (23-11-2026) sigue en `../anterior_2026-12-15/`.
