# FCDVT-1 — Handoff para Claude Code

Este paquete es la **especificación** para que otro agente (Claude Code) implemente FCDVT-1:
scripts SQL en `sql/FCDVT-1-carga-masiva-z-chi/` y cambios VB6 en `FTEPROD/`. **Nada de esto se implementó todavía**: son
solo documentos de análisis y diseño + un `.sql` de solo lectura.

> Regla de oro: **el agente no ejecuta DDL/DML** (los instala el usuario) y **no compila** VB6 (entrega
> sin compilar). Respuestas **en español**.

---

## 1. Cómo leer este paquete

| Orden | Archivo | Qué es |
|---|---|---|
| 1 | `01_ALCANCE_Y_REGLAS_NEGOCIO.md` | Alcance, criterios de aceptación, reglas R-01…R-12, decisiones D-01…D-13 |
| 2 | `02_ESTADO_ACTUAL_CODIGO.md` | **AS-IS verificado línea por línea** de Form19 y lo reutilizable de Form174/175 |
| 3 | `03_MAPA_PAIS_PREFIJO_Y_PERFILES.md` | `Flg_Pais$`/prefijo, Chile = `CHI` sin prefijo, menú y perfil de prueba |
| 4 | `11_SELECTS_VERIFICACION.sql` | Consultas **solo lectura** para obtener los datos que faltan (correrlas primero) |
| 5 | `04_DISENO_FUNCIONAL_PANTALLA.md` | Pantalla propuesta (Form177), flujo, plantilla CSV, mensajes |
| 6 | `05_DISENO_TECNICO_BD.md` | Tablas, packages, firmas, transacción, reglas de grabado columna a columna |
| 7 | `06_PLAN_SCRIPTS_SQL.md` | Lista ordenada de scripts con precondiciones y convenciones |
| 8 | `07_PLAN_FORMULARIOS_VB6.md` | Archivos a tocar/crear, marcas, respaldos, `.vbp`, `.frx`, manifiestos, Gversion |
| 9 | `08_PLAN_PRUEBAS.md` | Casos por subtarea, datos, regresión, criterios de aceptación |
| 10 | `09_RIESGOS_Y_PENDIENTES.md` | Decisiones abiertas, riesgos, qué **no** tocar |

Regla: `01`, `02`, `03` son **hechos verificados**; lo marcado `PROPUESTA` en `04`/`05` es diseño a
confirmar.

---

## 2. Reglas del proyecto que Claude Code **debe** respetar (resumen de AGENTS.md)

1. **Fuente vivo = `FTEPROD\` raíz.** No editar `FTEPROD\FTEPROD\` (árbol duplicado viejo) ni
   `FTEPROD\REP\Módulo1.bas`.
2. **No ejecutar DDL/DML.** Entregar scripts en `sql\FCDVT-1-carga-masiva-z-chi\` con el esquema
   `00_prechecks.sql` (solo lectura) → `INSTALAR.sql` (`02`…`04c`) → aparte menú/grants/pruebas →
   `99_rollback.sql` por partes. No idempotentes.
3. **CRLF es crítico.** No usar `sed -i` (deja LF y rompe los manifiestos MD5). Preferir read/edit.
4. **Codificación:** `.frm/.bas/.vbp` en Windows-1252 con CRLF; `.sql` nuevos en ASCII puro (sin
   tildes: "duenio", "Instalacion").
5. **Un solo exe multipaís.** Todo cambio sin condición `Flg_Pais$` afecta a todos los países. FCDVT-1
   es **solo Chile** (`Flg_Pais$ = "CHI"` o `""`).
6. **Permiso 462 solo con el exe nuevo** (el exe anterior cae en el `Else` de `SubBuscarOpcionMenu`,
   revienta el índice y corta permisos siguientes).
7. **`Gversion`** (`Módulo1.bas:203`) sube junto con el exe y el `vta_ultversion` de todos los países.
8. **No tocar la llave de pareo de conciliación** (nota de negocio).
9. **No "arreglar" el bug de `vcierrey`** en Form19 (`GrabaZZZ :395`, `GrabaYprima :458`) sin pedido.
10. **`Form174.frm` está desfasado** entre `FTEPROD\` y `Cambios\archivos\` (AGENTS.md "Estado real").
    FCDVT-1 no modifica Form174, pero al usarlo de molde para Form177 hay que elegir cuál es la buena y
    confirmar con el usuario.
11. **Nombres:** `Módulo1.bas` (con tilde) y `Modulo2.bas` (sin tilde).

---

## 3. Orden de trabajo recomendado

1. Leer `01`, `02`, `03`.
2. Correr `11_SELECTS_VERIFICACION.sql` (o pedirle al usuario que lo corra) y capturar Q1…Q10. **Q1 es
   el dato que desbloquea el `c_encabezado` y las columnas de `VTA_CARGA_Z_DET`.**
3. Leer `04`, `05`, `06`, `07`, `08`, `09`.
4. Confirmar con el usuario las decisiones D-01, D-03, D-04, D-05, D-06, D-11, D-12, D-13 (en `09` §1).
5. Escribir los scripts de `sql/FCDVT-1-carga-masiva-z-chi/` (espejo de `sql/FCDVT-14-carga-masiva-yz-faco/` y `sql/FCDVT-10-carga-masiva-yz-sfcl/`, adaptados a
   solo Z). Usar `sql/FCDVT-10-carga-masiva-yz-sfcl/03_...spec.sql` y `sql/FCDVT-14-carga-masiva-yz-faco/04c_...body.sql` como molde literal.
6. Escribir los cambios VB6 (`07` §1-§9).
7. Replicar a `Cambios\`, regenerar manifiestos y respaldos (`07` §8).
8. Entregar sin compilar; el usuario compila y prueba.

---

## 4. Checklist de aceptación del paquete (antes de cerrar)

- [ ] Q1 capturado: lista de conceptos CHI (`vta_cmp_asoc`/`pop_up`/`validadorzzz`/`signo`/`order_z`).
- [ ] `c_encabezado` = identificación 9 col + conceptos CHI, declarado `varchar2(4000)`.
- [ ] `VTA_CARGA_Z_DET` con una columna por concepto CHI (sin `NRO_Y` ni `TIPO`).
- [ ] `PKG_F8_CARGA_MASIVA_Z` (Buscar) y `PKG_F8_GRABA_MASIVA_Z` (Cargar) compilan sin errores.
- [ ] Cuadratura = 7 fórmulas `vta_validadorzzz`, tolerancia cero, rechazo de descuadre.
- [ ] MODIFICAR = update parcial (solo montos informados); INGRESAR = reemplazo (borra también `ZZZ`).
- [ ] `C_MASIVA` en `TERMSTAT.ter_cerradopor` (+ `LIBVTA.vta_traspasado_por` si D-03).
- [ ] Permiso 462 + `ElseIf` antes del `Else` + `Case "INGZMA"` → Form177.
- [ ] `Form177.frm` + `.frx` copiado; `recaudacion.vbp` con `Form=Form177.frm`.
- [ ] `Gversion` subido y `vta_ultversion` actualizado (todos los países).
- [ ] Manifiestos regenerados (`Cambios\MANIFIESTO.md5`, `MANIFIESTO_FCDVT-1.md5`) y `README_FCDVT-1.md`
      Historial anotado.
- [ ] Regresión FACO/SFCL y Form19 intactas.

---

## 5. Referencias rápidas

| Recurso | Ruta |
|---|---|
| Package Buscar (molde, FACO) | `sql/FCDVT-14-carga-masiva-yz-faco/03_pkg_carga_masiva_yz_spec.sql`, `04_pkg_carga_masiva_yz_body.sql` |
| Package Cargar (molde, FACO) | `sql/FCDVT-14-carga-masiva-yz-faco/04b_pkg_f8_graba_masiva_yz_spec.sql`, `04c_pkg_f8_graba_masiva_yz_body.sql` |
| Tablas (molde) | `sql/FCDVT-14-carga-masiva-yz-faco/02_tablas_carga_yz.sql` |
| Menú (molde) | `sql/FCDVT-14-carga-masiva-yz-faco/01_menu_ingreso_masivo_y.sql` |
| Spec SFCL con `fn_encabezado` + encabezado `varchar2(4000)` | `sql/FCDVT-10-carga-masiva-yz-sfcl/03_pkg_carga_masiva_yz_sfcl_spec.sql` |
| Lista de conceptos SFCL (formato de referencia) | `sql/FCDVT-10-carga-masiva-yz-sfcl/pruebas_cargar/paint_z_sfcl.csv` |
| Pantalla (molde VB6) | `FTEPROD\Form174.frm` (y `Cambios\archivos\Form174.frm`) |
| Log por grupo (reutilizar) | `FTEPROD\Form175.frm` |
| Menú y permisos | `FTEPROD\MDIForm1.frm` (`SubBuscarOpcionMenu :1443`, `ButtonMenuClick :1939`) |
| Convenciones SQL | `sql/CLAUDE.md` |
