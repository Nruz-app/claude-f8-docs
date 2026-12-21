# FCDVT-27 — Scripts SQL

Carpeta `docs/sql/FCDVT-27-cambia-fecha-contable-chi/` (índice en su `00_LEEME.md`). ASCII con CRLF; `sql-lint` sin errores (02-12-2026). **Ninguno se ejecutó.**

| Orden | Archivo | Qué hace |
|---|---|---|
| 0 | `00_prechecks.sql` | Solo lectura: `SAP_ENVIADOS_FR`, `VTA_ENVIOCONTAB_FR`, columnas, `COMPENSA`, estados |
| 1-3 | `INSTALAR.sql` (`01` tabla, `02` spec, `03` body) | Instalación |
| 4 | `04_grants_sinonimos.sql` | Bloque A grant (dueño) y bloque B sinónimo (DBA); `-- EDITAR` |
| 5 | `05_pruebas.sql` | Solo lectura: `VALID`, overrides, candidatos, overrides ya enviados (Q7) |
| 99 | `99_rollback.sql` | Por partes: sinónimo + grant, package, tabla |

Independiente de `docs/sql/FCDVT-32-cambia-fecha-contable-faco/`; el exe nuevo necesita los dos.
