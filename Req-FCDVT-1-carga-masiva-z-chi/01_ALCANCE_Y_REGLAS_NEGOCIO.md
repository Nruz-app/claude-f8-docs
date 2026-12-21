# FCDVT-1 — Alcance y reglas de negocio

Fuentes: `FCDVT-1.doc` (Jira), BPMN `Mapa BPMN – Carga masiva de cierres (2).html` (vistas
`HU02_tobe` y tabla `CMP["HU-02"]`) y DF `DF-SCC-vf_...xlsx` (hoja “Antecedentes generales”).

---

## 1. Alcance

**Dentro:**

- Carga masiva de **cierres Z** de **Falabella Chile** (`Flg_Pais$ = "CHI"`, tablas sin prefijo).
- **INGRESAR**: crear la Z de un terminal-día que no la tiene.
- **MODIFICAR**: corregir montos de una Z ya grabada sin volver a cargar el cierre completo
  (criterio de aceptación del ticket y subtarea FCDVT-5).
- Validación previa del archivo, vista previa con filas aceptadas/rechazadas y motivo por celda.
- Reporte de errores y log de cada carga (subtareas FCDVT-7 y FCDVT-8).
- Identificación de los cierres cargados en forma masiva (subtarea FCDVT-9, marca `C_MASIVA`).

**Fuera (explícito):**

- **Y** (cierres parciales): Chile no tiene Y. Esto es de HU-03 (Tottus Chile, FCDVT-10) y
  HU-04 (Colombia, FCDVT-14). No se crea `TERMSTATY` ni se valida suma de Y contra la Z.
- Cualquier otro país (`SFCL`, `FACO`, `ARG`, `SOAR`, `SOUY`, Perú…). La carga de FACO/SFCL ya existe
  y **no se debe tocar**.
- Reflejo en **LVTA** (Libro de Ventas) y **CMP**: el DF lo pide, pero el ingreso manual actual
  (`Form19`) **no lo hace** en este código; queda como decisión de negocio (ver §5, D-10).
- Importación desde el archivo a tablas de conciliación (`SCC` marcado “no impactado” en el DF).

---

## 2. Criterios de aceptación del ticket (texto del `.doc`)

1. **Ingreso masivo de los Z que faltan** — *“Dado un archivo con los Z de 10 terminales sin cierre de
   Falabella Chile / cuando el analista confirma el Ingreso / entonces se crean los 10 Z y se reflejan en
   el Libro de Ventas y en la cuadratura por medio de pago.”*
2. **Corrección de montos de Z existentes** — *“Dado Z ya grabados … cuando el analista carga una
   Modificación con algunos conceptos / entonces cambian solo los conceptos que vienen en el archivo, sin
   volver a cargar el cierre completo.”*
3. **Carga con un cierre descuadrado** — *“Dado un archivo con 10 cierres y uno descuadrado / cuando el
   analista confirma la carga / entonces se graban los 9 cuadrados y el descuadrado se informa con su
   alerta.”*
4. **Trazabilidad de la carga** — *“cuando se consulta el log de cargas y el informe de conceptos Z /
   entonces se ve quién, cuándo y con qué resultado, y los cierres quedan identificados con el usuario
   `C_MASIVA`.”*

Y del DF (hoja “Antecedentes generales”, criterios):

- *“Debe poseer un sistema de validación … que funcione de igual manera que lo hace en F8, alertando sobre
  la descuadratura, y **no debe generar la actualización o ingreso**.”*
- *“Debe contar con algún switch u opción habilitable que permite discernir si se carga solamente una Z, o
  si se requiere cargar además la Y para los negocios-países donde se necesite.”*
- *“Al final de cada carga se debe generar un log, para temas de auditoría y control interno.”*
- *“En el caso de Falabella Colombia y Tottus Chile debe permitir subir o actualizar Y, Z; en el caso de
  Falabella **solo Ingresar Z**.”* ← **contradice** el criterio 2 del Jira (MODIFICAR en Chile).
  Ver D-01.

---

## 3. Reglas que **ya** aplica el ingreso manual (y la carga debe respetar)

Verificadas en `Form19.frm` (detalle y líneas en `02_ESTADO_ACTUAL_CODIGO.md`):

| # | Regla | Fuente |
|---|---|---|
| R-01 | La **fecha** debe ser **anterior a la fecha del servidor** (`LeeFechaServidor`). No se puede generar un Z de hoy. | `Form19.frm:1407-1414`, `:1567` |
| R-02 | El **local/terminal** debe existir y estar **vigente** en `VTA_TERMINALES` (sin `ter_fechabaja` o con baja posterior a la fecha). | `Form19.frm:268-297` |
| R-03 | El **terminal no debe estar cerrado** ese día: `VTA_TERMSTAT.ter_estado` distinto de `1` y `2`. | `Modulo2.bas:1347-1411` |
| R-04 | **Obligatorios** de identificación: hora, secuencia, N° de boleta, vendedor y contador de reposición (además de fecha/local/terminal). | `Form19.frm:833-852` |
| R-05 | La Z se graba como `LIBVTA.vta_tiporeg = 'F8'`, `vta_secuencia = 99`, `vta_estado = 'A'`, `vta_tipof8 = 'N'`. | `Form19.frm:593-612` |
| R-06 | **Techkey** nuevo desde `VTA_TEC_SEC` (Chile). Es la llave que une `LIBVTA` con `ZZZ`. | `Form19.frm:353` |
| R-07 | Antes de insertar se **borra** la Z anterior del mismo terminal-día (`DELETE` en `LIBVTA` por fecha_venta/local/terminal/tiporeg `'F8'`). En Chile **no** se borran Y. | `Form19.frm:799-804` |
| R-08 | `vta_bolinicial`, `vta_nrollo` y `vta_crepo_inicial` salen del **Z del mismo día** que se está reemplazando; si no existe, `0`. `vta_cantbol = bolfinal − bolinicial + 1`. | `Form19.frm:299-342`, `:381` |
| R-09 | Los **montos** son una columna por concepto de `VTA_PAINT_Z` con `vta_localiz = 'CHI'`; solo se graban filas con `vta_pop_up` 0 o 3, y las columnas que empiezan con `VTA_` van a `LIBVTA` (no a `ZZZ`). | `Form19.frm:1498-1557`, `:1616-1694` |
| R-10 | La **cuadratura** se calcula con los grupos `vta_validadorzzz` / `vta_signo` de `VTA_PAINT_Z` (7 fórmulas) y se guarda en `ZZZ.rec_mdiferenciaz` (el valor anterior pasa a `rec_mprepclaro`). **No bloquea.** | `Módulo1.bas:4105-4158`, `Form19.frm:1454-1480` |
| R-11 | `VTA_ESTATUS.vta_strecauda` se actualiza comparando la recaudación del Z con la del Libro de Ventas del local-día (`1` cuadra, `0` no). | `Form19.frm:1293-1399` |
| R-12 | Si no existe la fila del día en `TERMSTAT`, se inserta con `ter_estado = -1`, nota `INGRESO MANUAL DE CIERRE` y `ter_cerradopor = usuario conectado`. **Es el único lugar donde queda el usuario.** | `Form19.frm:387-393`, `Modulo2.bas:1599-1631` |

Notas de Chile que la carga debe replicar (columnas especiales de `LIBVTA`):

- `vta_recaudacion = ZZZ(rec_mrecaudaciones) + ZZZ(rec_mrecauaciones_grupo_2)` → en `Form19` es
  `Grid1(58)+Grid1(96)` (`Form19.frm:628`) y en `ZZZ` se duplica en `rec_mtotrecauda` (`:1511-1519`).
- `vta_revrecauda` idem con `Grid1(59)+Grid1(97)` (`:629`).
- `vta_montondb` y `VTA_MONTOGUIA` también se llenan en Chile (`:634-639`).
- `VTA_MONTOGUIA` solo existe en Chile (`Flg_Pais$ = "" Or "CHI"`).

**Los índices de fila de la grilla (58, 96, 97, 53, 55, 56…) son posiciones de `VTA_PAINT_Z` ordenado por
`vta_order_z`.** La implementación masiva **no debe usarlos**: debe calcular por `vta_cmp_asoc` /
`vta_pop_up` (es la diferencia “Totales” de la tabla CMP del BPMN).

---

## 4. Lo que el ticket agrega respecto del ingreso manual

| Tema | Hoy (`Form19`) | Carga masiva |
|---|---|---|
| Descuadre | Se graba igual; la diferencia queda en `ZZZ.rec_mdiferenciaz` | **La fila descuadrada se rechaza sola y el resto se graba** (DEC-023) |
| Caudal | 1 Z por vez | Muchos Z en un archivo |
| Repetidos | — | Filas repetidas en el archivo (mismo fecha+local+terminal) se rechazan |
| Usuario | `ter_cerradopor = usuario` solo si se crea el estado del día | `C_MASIVA` en `TERMSTAT.ter_cerradopor` (y, a confirmar, en `LIBVTA.vta_traspasado_por`) |
| Consistencia | Sin transacción; la fila de `ZZZ` del cierre reemplazado **no se borra** | Transacción por grupo; al reemplazar se borra también su `ZZZ` |
| Trazabilidad | Ninguna para este ingreso | Log de la carga + archivo de rechazados |
| Totales | Calculados por **número de fila fijo** de la grilla | Calculados por **concepto** (`vta_pop_up = 3`) |

---

## 5. Decisiones de negocio (a confirmar antes de implementar)

Copiadas del BPMN (`var DEC`) y del análisis; cada una con la propuesta del que escribe.

| ID | Decisión | Propuesta | Impacto si no se confirma |
|---|---|---|---|
| **D-01** | ¿MODIFICAR entra en Chile? El Jira lo pide (criterio 2, FCDVT-5); el DF dice “Falabella solo Ingresar Z” | **Sí, incluir MODIFICAR** (el `.doc` es el requerimiento de la HU; el DF es genérico) | Si no, no se cumple FCDVT-5 |
| **D-02** | ¿La carga de una Z debe seguir borrando las Y ya grabadas del día? (DUD-039) | **No aplica en Chile** (no hay Y). Se documenta para HU-03/04 | — |
| **D-03** | ¿Dónde queda `C_MASIVA`? (DUD-047) | `TERMSTAT.ter_cerradopor = 'C_MASIVA'` **y** `LIBVTA.vta_traspasado_por = 'C_MASIVA'` (columna `VARCHAR2(10)`, hoy vacía), para que el Informe por Conceptos de Compensación pueda filtrar | Subtarea FCDVT-9 quedaría sin sustento en `LIBVTA` |
| **D-04** | ¿Un terminal **ya cerrado** (`ter_estado` 1 o 2) sin Z se puede regularizar por carga? | **No**, igual que `Form19` (R-03). Se informa el motivo “terminal cerrado” | Si un local cerró sin Z, la carga no lo puede arreglar y se sigue necesitando soporte |
| **D-05** | ¿MODIFICAR puede cambiar identificación (hora, secuencia, N° boleta, vendedor, contador de reposición)? | **No**: solo montos; el resto se conserva de la Z existente | Si se permite, hay que rehacer `LIBVTA` completo y decidir qué hacer con `vta_secuencia_srx` |
| **D-06** | ¿Qué se hace si **la Z no existe** y la fila dice MODIFICAR? | **Rechazo** con motivo explícito | Se podría confundir con INGRESAR |
| **D-07** | ¿El archivo permite varias filas del mismo terminal-día? | **No**: la segunda y siguientes se rechazan | Sumaría o pisaría montos sin control |
| **D-08** | ¿Se graba `VTA_LOG_ING_ZLV` (log existente de Chile, hoy usado por Form19_2/ZLV)? | **No**, se usan las tablas nuevas (`VTA_CARGA_YZ_*`); se deja anotado como alternativa si auditoría lo exige | Duplicidad de logs |
| **D-09** | Log de cargas: ¿tabla nueva o `VTA_LOG_ING_ZLV`? | Tabla nueva tipo FCDVT-14 (`_LOG` por fila/campo + `_RES` por grupo) | — |
| **D-10** | ¿Reflejo en LVTA/CMP? El DF lo pide; el ingreso manual no lo hace | **Fuera de alcance**, se documenta la brecha | Expectativa del DF incumplida |
| **D-11** | ¿Tolerancia de cuadratura? | **Cero** (como `FuncMontoValidaZZZ` = 0 para cuadrar) | — |
| **D-12** | Código de permiso del menú | **462** (460 y 461 ya están usados por FCDVT-14 y FCDVT-259) | Colisión con otro ticket futuro |
| **D-13** | ¿Se toca `Gversion`? | **Sí**: el exe cambia; hay que subir `Gversion` y `VTA_ULTVERSION` de **todos** los países | `LeeParametros` lanza `actuf8.exe` y bloquea el ingreso |

Las que son sensibles para el diseño técnico (D-01, D-03, D-04, D-05) están repetidas en
`05_DISENO_TECNICO_BD.md` §7 con el detalle de implementación de cada alternativa.

---

## 6. Glosario mínimo

| Término | Significado |
|---|---|
| **Z** | Cierre diario del terminal. En `LIBVTA`: `vta_tiporeg = 'F8'`, `vta_secuencia = 99`. |
| **Y** | Cierre parcial del día. `vta_tiporeg = 'Y'`, `vta_secuencia = N° de Y`. No existe en Chile. |
| **Techkey** | Llave técnica que une `LIBVTA` con `ZZZ` (`vta_techkey` / `rec_techkey`). |
| **PAINT_Z** | Única tabla de conceptos de cierre de todos los negocios, filtrada por `vta_localiz`. |
| **`vta_pop_up`** | `0` monto editable; `1`/`2` títulos sin monto; `3` total calculado. |
| **Cuadratura** | Diferencia entre formas de pago, recaudaciones y ventas; se calcula con `vta_validadorzzz` y `vta_signo`. |
| **Descuadre** | Resultado distinto de cero en la cuadratura. En el manual de Chile **no** bloquea. |
| **`C_MASIVA`** | Marca propuesta para identificar los cierres cargados en forma masiva. |
| **Grupo** | Un terminal-día: `fecha + local + terminal`. Es la unidad de validación y de grabado. |
