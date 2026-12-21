# FCDVT-1 — Plan de scripts SQL

Los scripts se crean en `sql/FCDVT-1-carga-masiva-z-chi/` (repo `claude-f8-docs`). **El agente no ejecuta DDL/DML**: los
instala el usuario (AGENTS.md). Cada script es espejo del correspondiente de `sql/FCDVT-14-carga-masiva-yz-faco/` (FACO) o
`sql/FCDVT-10-carga-masiva-yz-sfcl/` (SFCL), adaptado a **Falabella Chile: solo Z, prefijo de tabla vacío**.

Convenciones obligatorias (detalle en `sql/CLAUDE.md`): encabezado `-- ====` con ticket/paso/objeto y
referencia al exe con línea; sin prefijo de esquema; sin variables `&` (van en bloque `declare -- EDITAR`);
SQL dinámico multipaís con binds `DBMS_SQL`/`EXECUTE IMMEDIATE` y q-quote `q'[...]'`; marca `{P}` →
`FN_R` según `pr_config`. Para Chile el prefijo es `''`.

---

## 0. Precondición: correr `11_SELECTS_VERIFICACION.sql` primero

Antes de escribir los scripts, obtener de la BD (solo lectura):

| Dato | De `11_SELECTS...` | Para qué |
|---|---|---|
| Lista de conceptos `VTA_PAINT_Z` CHI (`vta_cmp_asoc`, `pop_up`, `validadorzzz`, `signo`, `order_z`) | Q1 | `c_encabezado`, columnas de `VTA_CARGA_Z_DET`, INSERT/UPDATE |
| `VTA_PARAMETROS` (`vta_prefijo`, `vta_ultversion`) CHI | Q2 | confirmar prefijo vacío y versión |
| Perfil del usuario de prueba CHILE | Q3 | `01_menu` (qué perfil ve la opción) |
| Columnas de `VTA_LIBVTA`/`VTA_ZZZ`/`VTA_TERMSTAT`/`VTA_ESTATUS` | Q4 | confirmar columnas de grabado (§6 de `05`) |
| Código 462 libre en `VTA_MENU`/`VTA_RELPERMEN` | Q5 | `01_menu` (sin colisión) |
| Perfiles CHI con permiso 15 | Q6 | `01_menu` (copiar el estado al 462) |
| `VTA_TEC_SEC` existe | Q7 | `fn_techkey` |
| Volumen de Z CHI del mes | Q8 | dimensión de pruebas |
| Terminales vigentes de prueba | Q9 | CSV de ejemplo |
| `vta_validadorzzz`/`vta_signo` CHI | Q10 | cuadratura (§5 de `05`) |

---

## 1. Lista ordenada de scripts (`sql/FCDVT-1-carga-masiva-z-chi/`)

| Orden | Script | Qué hace | Espejo de |
|---|---|---|---|
| 0 | `00_prechecks.sql` | Solo lectura: conceptos CHI, columnas, secuencia, log, menú 462 libre, perfiles con permiso 15, volumen | `FCDVT-14-carga-masiva-yz-faco/00_prechecks.sql` (ajustado a CHI) |
| 1 | `01_menu_ingreso_masivo_z.sql` | Permiso **462** "Ingreso masivo de cierres Z" (Chile): 1 INSERT en `VTA_MENU` + 1 en `VTA_RELPERMEN` por perfil. **No reejecutable** (PK) | `FCDVT-14-carga-masiva-yz-faco/01_menu_ingreso_masivo_y.sql` (sin prefijo FACO) |
| 2 | `02_tablas_carga_z.sql` | Crea `VTA_CARGA_Z_DET/_RES/_LOG` + `SEQ_VTA_CARGA_Z[_LOG]` (solo lo que no existe) | `FCDVT-14-carga-masiva-yz-faco/02_tablas_carga_yz.sql` (sin columnas de Y) |
| 3 | `03_pkg_carga_masiva_z_spec.sql` | Spec `PKG_F8_CARGA_MASIVA_Z` (`c_encabezado`, `fn_encabezado`, `prc_inicia`, `prc_inserta_linea`, `prc_procesa`) | `FCDVT-14/03` + `FCDVT-10/03` (`fn_encabezado`) |
| 4 | `04_pkg_carga_masiva_z_body.sql` | Body de Buscar: `pr_config` (solo CHI), validaciones de lectura/validación, cuadratura (§5 `05`), resumen | `FCDVT-14/04_...body.sql` |
| 4b | `04b_pkg_f8_graba_masiva_z_spec.sql` | Spec `PKG_F8_GRABA_MASIVA_Z` (`c_estado_grabado`, `prc_graba`) | `FCDVT-14/04b` |
| 4c | `04c_pkg_f8_graba_masiva_z_body.sql` | Body de Cargar: revalidación, INGRESAR (reemplazo) y MODIFICAR (update parcial), `C_MASIVA`, cuadratura, `vta_strecauda` | `FCDVT-14/04c_...body.sql` |
| 5 | `05_grants_sinonimos.sql` | Solo si el exe usa usuario ≠ dueño: execute de los 2 packages, select de las 3 tablas, sinónimos | `FCDVT-14/05` (prefijo vacío) |
| 6 | `06_pruebas.sql` | Solo lectura: últimas cargas, resumen, errores, detalle y qué grabó Cargar en libvta/zzz/termstat | `FCDVT-14-carga-masiva-yz-faco/06_pruebas.sql` |
| 98 | `98_limpia_prueba.sql` | **Solo test.** Borra lo que grabó Cargar en los grupos GRABADO y los deja en CARGADO | `FCDVT-14/98` |
| 99 | `99_rollback.sql` | Por partes: quita permiso 462; desinstala tablas/secuencias; drop de los 2 packages | `FCDVT-14/99` |
| — | `INSTALAR.sql` | Ejecuta 02, 03, 04, 04b, 04c y verifica `user_objects`/`user_errors` | `FCDVT-14-carga-masiva-yz-faco/INSTALAR.sql` |

Además (opcional, como en FCDVT-14/10):

| Archivo | Qué es |
|---|---|
| `FORMATO_CARGA_Z_CHI.md` | Formato del CSV de Chile (es el `04_DISENO_FUNCIONAL_PANTALLA.md` §5, en versión standalone) |
| `plantilla_carga_Z_CHI.csv` | Plantilla con el encabezado y 1-2 filas de ejemplo |
| `pruebas/` | CSV de prueba, uno por caso (espejo de `FCDVT-14-carga-masiva-yz-faco/pruebas/` y `FCDVT-14-carga-masiva-yz-faco/pruebas_cargar/`) |

---

## 2. Notas específicas de Chile (diferencias con el espejo FCDVT-14)

1. **Prefijo vacío.** `v_prefijo := ''` (no `'FACO'` ni `'SFCL'`). `FN_R` reemplaza `{P}` por `''`, así
   que `VTA_{P}CARGA_Z_DET` → `VTA_CARGA_Z_DET`, `VTA_{P}LIBVTA` → `VTA_LIBVTA`, etc. El `pr_config` de
   los dos packages solo admite `'CHI'` (lista blanca; otro valor → ORA-20001).
2. **Sin Y.** No hay `det_nro_y`, `det_tipo` (Y/Z), `res_cant_y`, `res_total_y`, ni `VTA_TERMSTATY`.
   La validación "repetido" es por `FECHA+LOCAL+TERMINAL` (la Z duplicada), no por `NRO_Y`.
3. **Cuadratura.** No es "total Z = suma de Y"; es la diferencia interna del Z (7 fórmulas
   `vta_validadorzzz`, §5 de `05`). Hay que escribirla en base desde cero (FCDVT-14/10 no la tienen).
4. **MODIFICAR.** Habilitado (D-01). `TIPO_CARGA` acepta `INGRESAR` y `MODIFICAR`. El update parcial
   es diseño nuevo (§7 de `05`); FCDVT-14/10 solo hacen INGRESAR/reemplazo.
5. **Techkey.** `VTA_TEC_SEC.nextval` (Chile), **no** `SEQ_VTA_<pfx>TEC`.
6. **`vta_recaudacion`/`vta_revrecauda` y `rec_mtotrecauda`/`rec_mtotrevrecauda`.** Duplicados propios
   de Chile; calcularlos en la carga (no pedirlos en el CSV).
7. **`VTA_MONTOGUIA`.** Solo existe en Chile; incluir la columna en `VTA_CARGA_Z_DET` si el concepto
   está en `VTA_PAINT_Z` CHI (Q1).
8. **Encabezado en `varchar2(4000)`** (lección ORA-06502 de FCDVT-10; ver `05` §3).
9. **Sin firmas de compatibilidad** sin país (el exe nace con la firma `(p_flg_pais, ...)`).

---

## 3. Orden de instalación y verificación

1. `00_prechecks.sql` (solo lectura) → confirma 462 libre y perfiles.
2. `INSTALAR.sql` (02 → 03 → 04 → 04b → 04c) como dueño de `VTA_*`; verifica `user_objects`/`user_errors`
   sin errores de compilación.
3. `01_menu_ingreso_masivo_z.sql` **solo cuando esté el exe nuevo** (ver nota de AGENTS.md sobre el
   `Else` de `SubBuscarOpcionMenu`).
4. `05_grants_sinonimos.sql` si el exe conecta con otro usuario.
5. Probar con los CSV de `pruebas/` y revisar con `06_pruebas.sql`; limpiar con `98_limpia_prueba.sql`.

> Revertir por partes con `99_rollback.sql`. El rollback de menú (permiso 462) es aparte de las tablas
> y de los packages (como en FCDVT-14).
