# FCDVT-1 v2: traspaso a test

Deja **test igual a producción** en `VTA_PAINT_Z` (CHI) e instala la v2 de la carga masiva de cierres
Z de Falabella Chile. Requiere la v1 instalada en test (tablas `VTA_CARGA_Z_*` y packages del
23-11-2026). Si la base no tiene nada de FCDVT-1, usar `../00_homologa_paint_z.sql`, `../01_menu_ingreso_masivo_z.sql`
y `../INSTALAR.sql`.

## Ejecutar

Conectado como dueño de `VTA_*` (`INTRANETTS`), **desde esta carpeta**:

```
sqlplus <usuario>@<base> @TRASPASO_TEST_FCDVT-1_v2.sql
```

En DBeaver, ejecutar a mano con Alt+X y en este orden los scripts de la carpeta de arriba:

| Paso | Script | Qué hace |
|---|---|---|
| 1 | `../00_homologa_paint_z.sql` | Respaldo `VTA_PAINT_Z_CHI_BK1215` y `VTA_PAINT_Z` CHI = producción (100 filas) |
| 2 | `../00_homologa_zzz.sql` | v2.1 (16-12-2026): crea en `VTA_ZZZ` las columnas de producción que falten (hoy ninguna) e informa las 9 que sobran en test, que se ignoran |
| 3 | `../07_migra_det_92a84.sql` | `VTA_CARGA_Z_DET`: agrega `REC_MTOTEMPRESA`, `REC_MTOTMISCELANEO`, `REC_PAGOKIOSCO`, `REC_REVPAGOKIOSCO`; quita las 12 de test |
| 4 a 7 | `../03`, `../04`, `../04b`, `../04c` | Packages v2 (`04b` no cambia, se recompila por las dependencias) |
| 8 | — | `user_objects` (todo `VALID`), `user_errors` (0 filas), encabezado de 93 campos |

No hay que compilar ni instalar un exe nuevo: `Form174` y `Form19` no cambian.

## Verificar

1. Las verificaciones de `00_homologa_paint_z.sql`: V1 (0 → 84, 1 → 7, 3 → 9), V2 y V3 sin filas, V4 con
   las 48 filas de Form19 en `OK`.
2. `../00_homologa_zzz.sql`: V1 sin filas (no falta ninguna columna de producción) y V2 con las
   9 que sobran en test (`REC_MPAGOGIFTCORP`, `REC_JVALDEZ`, `REC_FAZZIL`, `REC_RAPPI`, `REC_PEDIDOSYA`, `REC_SODEXO`, `REC_UBEREATS`, `REC_CORNERSHOP`, `REC_APP`): se ignoran.
3. `../00_prechecks.sql` §11 a §14: 0 filas; §15: las mismas sobrantes de test.
4. **Form19** (Ingreso de Cierres de Terminal), usuario de Chile: ingresar una Z a mano (por ejemplo
   local 12, terminal 8100, 16-11-2026, el caso del error). Sin "Error 13: No coinciden los tipos";
   TOTALES, TOTAL TARJETAS, TELEFONIA y RECAUDACION se suman solos.
5. **Form174** (botón Z ▸ "Ingreso Z Masivo"): `../pruebas_cargar/` s01 a s10 (v2, 93 columnas) y
   `../06_pruebas.sql` con el número de carga:
   - §5: `vta_totalvta` = bol + ncr + fac + ndb + guía; `vta_recaudacion` y `vta_revrecauda` como Form19;
   - §7: `rec_mdiferenciaz` = 0;
   - §8: totales de ZZZ cargados y `rec_mgiftpercorp` no nulo;
   - §9: 0 filas.
6. Un CSV de la v1 (101 columnas) debe quedar en ERROR al Buscar ("El encabezado no es el de la plantilla").

## Rollback

```
sqlplus <usuario>@<base> @ROLLBACK_TEST_FCDVT-1_v2.sql
```

- **A:** `VTA_PAINT_Z` CHI vuelve al respaldo (el error 13 de Form19 vuelve).
- **B:** la DET vuelve a 92 montos (las 12 columnas vuelven vacías).
- **C:** packages v1 desde `../anterior_2026-12-15/`.

Antes, limpiar con `../98_limpia_prueba.sql` lo que haya grabado Cargar v2. El respaldo
`VTA_PAINT_Z_CHI_BK1215` se borra con `../99_rollback.sql` parte D, cuando ya no haga falta.

`00_homologa_zzz.sql` no tiene rollback: en test no agrega columnas. Si agregara alguna (lo informa con
"Agregada:"), se quita a mano solo si no tiene datos.

**Nunca en producción.** Producción no se modifica: ahí `VTA_PAINT_Z` y `VTA_ZZZ` ya son la fuente de
verdad y la DET se crea directamente con 84 montos (`../INSTALAR.sql`). Antes de instalar, correr
`../00_prechecks.sql` (solo lectura): §11 a §15 en 0 filas.
