# FCDVT-1 — Riesgos y pendientes

Las decisiones de negocio están en `01_ALCANCE_Y_REGLAS_NEGOCIO.md` §5 (D-01…D-13). Aquí se repiten
solo las **sensibles para el diseño técnico** con su impacto de implementación, más los riesgos técnicos
y lo que **no** se debe tocar.

---

## 1. Decisiones abiertas que condicionan el diseño (confirmar antes de codificar)

| ID | Decisión | Propuesta | Impacto técnico si cambia |
|---|---|---|---|
| **D-01** | ¿MODIFICAR entra en Chile? | **Sí** (el `.doc` es el requerimiento de la HU) | Es la parte más costosa del diseño: `TIPO_CARGA=MODIFICAR`, update parcial (§7 de `05`), semántica "vacío = no cambia". Si se cae, el package queda solo INGRESAR como FCDVT-14 |
| **D-03** | ¿Dónde queda `C_MASIVA`? | `TERMSTAT.ter_cerradopor` **y** `LIBVTA.vta_traspasado_por` | Afecta la rama de grabado de `pr_graba_grupo` (dos `UPDATE`/`INSERT` con la marca). Si es solo TERMSTAT, no se toca `vta_traspasado_por` |
| **D-04** | ¿Un terminal ya cerrado (estado 1/2) sin Z se regulariza por carga? | **No** (como Form19) | Si cambia a "sí", hay que permitir `ter_estado` 1/2 y decidir qué pasa con el estado al grabar |
| **D-05** | ¿MODIFICAR puede cambiar identificación? | **No**: solo montos | Si cambia a "sí", MODIFICAR se convierte en un reemplazo (delete+insert) y pierde el update parcial |
| **D-06** | MODIFICAR de una Z inexistente | **Rechazo** | Si cambia a "crear", MODIFICAR ≈ INGRESAR |
| **D-11** | Tolerancia de cuadratura | **Cero** | Si hay tolerancia, el umbral entra en la fórmula y en el mensaje |
| **D-12** | Código de permiso | **462** | Si colisiona, cambiar el literal en `01_menu` **y** en `MDIForm1.SubBuscarOpcionMenu` (rama 462) |
| **D-13** | `Gversion` | subir (exe nuevo) | Valor final (`3.4.10`?) y `vta_ultversion` de todos los países |

Las demás (D-02, D-07, D-08, D-09, D-10) están en `01` §5 y no bloquean el diseño base.

---

## 2. Riesgos técnicos

1. **Cuadratura en base (nueva).** FCDVT-14/10 no tienen cuadratura por fórmulas `vta_validadorzzz`
   (usan "total Z = suma de Y"). Hay que escribir las 7 fórmulas de `Módulo1.bas:4105` en SQL y
   verificar que reproduzcan `FuncMontoValidaZZZ`. **Riesgo:** el AS-IS devuelve `"0"` si Oracle falla
   (`Módulo1.bas:4153`); la versión en base no debe tragarse el error en silencio.
2. **MODIFICAR = update parcial.** Hay que distinguir "viene vacío" de "viene 0" (ver `05` §7). Es la
   parte más delicada; definir el contrato del DET antes de codificar.
3. **Encabezado largo.** Declarar `c_encabezado varchar2(4000)` (lección ORA-06502 de FCDVT-10).
4. **`vta_vendedor NUMBER(10)` y montos `NUMBER(15,2)`.** Mantener los controles de rango de FCDVT-14
   (04-11) para que no falle recién en Cargar.
5. **Prefijo vacío.** `FN_R` reemplaza `{P}` por `''`; verificar que ningún nombre quede mal formado
   (p. ej. `VTA_TERMINALES` sin doble espacio). El `pr_config` solo admite `'CHI'`.
6. **Permiso 462 sin exe nuevo.** Si se instala el menú 462 antes del exe, `SubBuscarOpcionMenu` cae al
   `Else` y revienta el índice (corta permisos siguientes). Instalar menú **junto** con el exe.
7. **Duplicados propios de Chile** (`rec_mtotrecauda`/`rec_mtotrevrecauda`, `vta_recaudacion`/
   `vta_revrecauda`, `VTA_MONTOGUIA`). Si se calculan mal, la cuadratura y `vta_strecauda` quedan mal.
8. **`VTA_ESTATUS` Chile-específico.** `VerificaCuadraturaREC` usa el índice `IND_VTA_LIBVTA_ALT_05`;
   confirmar que existe (Q4/Q10).
9. **Form174 desfasado entre `FTEPROD\` y `Cambios\archivos\`** (AGENTS.md "Estado real"). FCDVT-1 no
   toca Form174, pero al copiarlo de molde hay que elegir cuál es la buena.
10. **Reutilizar vs. duplicar `Form175`.** La rama CHI de Form175 (o reusar `VTA_CARGA_YZ_LOG`) es un
    punto de decisión menor pero hay que fijarlo (ver `07` §4).

---

## 3. Lo que **no** se debe tocar

- **La llave de pareo de conciliación** (nota de negocio, AGENTS.md).
- `Form19.frm` (ingreso manual de Z) — incluye el bug conocido de `vcierrey` sin declarar en
  `GrabaZZZ`/`GrabaYprima` (`Form19.frm:395/:458`): **no "arreglarlo" sin pedido**.
- `Form174.frm` / `Form175.frm` (FACO/SFCL) salvo la rama CHI aislada de Form175 si se elige.
- Los packages `PKG_F8_CARGA_MASIVA_YZ` / `_SFCL` y `PKG_F8_GRABA_MASIVA_YZ` / `_SFCL` (FACO/SFCL):
  FCDVT-1 usa packages **nuevos** (`_Z`), no modifica los existentes.
- `Módulo1.bas` salvo la línea de `Gversion`.
- El árbol duplicado `FTEPROD\FTEPROD\` y `FTEPROD\REP\Módulo1.bas` (copias viejas).

---

## 4. Pendientes que se resuelven solo con BD (a confirmar por el usuario)

Listadas con la consulta correspondiente de `11_SELECTS_VERIFICACION.sql`:

1. Lista de conceptos `VTA_PAINT_Z` CHI (`vta_cmp_asoc`/`pop_up`/`validadorzzz`/`signo`/`order_z`) → Q1.
2. `VTA_PARAMETROS` CHI (`vta_prefijo`, `vta_ultversion`) → Q2.
3. Perfil del usuario de prueba CHILE (`u.vta_perfil`) → Q3.
4. Columnas reales de `VTA_LIBVTA`/`VTA_ZZZ`/`VTA_TERMSTAT`/`VTA_ESTATUS` → Q4.
5. Código 462 libre → Q5.
6. Perfiles CHI con permiso 15 (para copiar al 462) → Q6.
7. Configuración de cuadratura CHI (los 7 grupos `vta_validadorzzz`) → Q10.

Sin Q1 no se puede fijar el `c_encabezado` ni las columnas de `VTA_CARGA_Z_DET`; es el **primer** dato a
obtener.
