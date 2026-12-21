# FCDVT-1: versión v1 congelada (15-12-2026)

Copia de la v1 de la carga masiva de cierres Z de Chile (23-11-2026 al 01-12-2026), tal como estaba
antes de alinearla con el `VTA_PAINT_Z` CHI de producción (v2, 15-12-2026).

**No se ejecuta** salvo desde `../traspaso_test/ROLLBACK_TEST_FCDVT-1_v2.sql` (parte C reinstala
`03`, `04`, `04b` y `04c` de esta carpeta). Sirve para comparar y para el rollback de test.

| Archivo | Qué era |
|---|---|
| `00_homologa_paint_z.sql` | v1: premisa equivocada ("REV PAGO KIOSCO" y "ECOMPAY" no existirían en producción; sí existen) |
| `00_prechecks.sql`, `06_pruebas.sql` | v1 (`06` usaba variables `&`) |
| `02` a `04c` | Tablas y packages con los 92 conceptos del `VTA_PAINT_Z` de test (CSV de 101 columnas) |
| `FORMATO_CARGA_Z_CHI.md`, `plantilla_carga_Z_CHI.csv` | Formato de 101 columnas |
| `pruebas_cargar/`, `demo_presentacion/` | CSV de 101 columnas y sus generadores |
| `00_LEEME.md` | Índice de la v1 |

`04b_pkg_f8_graba_masiva_z_spec.sql` no cambió en la v2; está aquí para que el rollback sea completo.
