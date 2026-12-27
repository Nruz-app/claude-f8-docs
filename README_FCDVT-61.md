# FCDVT-61 · ECOMPAY no queda en la Y (Falabella CO)

- **Ticket:** FCDVT-61 — `[SCCFIN][F8] HU-16 · ECOMPAY no queda en la Y (Falabella CO)`, de la épica FSCC-13183 ("[SCCFIN] Mejoras Legado F8 y Control de Ventas").
- **Estado Jira:** Refining · FCDVT Sprint 5 · 3 SP · prioridad High.
- **Subtareas:** FCDVT-62 (HU-16.1, investigación: trazar ECOMPAY y confirmar su origen) y FCDVT-63 (HU-16.2, registrar ECOMPAY en el cierre Y).
- **Fuentes:**
  - `Req-FCDVT-61-ecompay-y-faco/FCDVT-61.doc` (export de Jira) y 6 imágenes: división de la historia, capturas de la Z y de la Y, y 3 BPMN;
  - DF-SCC, fila 34 (`Req-FSCC-12901-compensa-di-cierre-diario-co/DF-SCC-vf_Falabella CO (MEJORAS F8 y COMPENSACIONES MENORES).xlsx`, hoja F8-LV-CMP-TES).
- **Relacionada:** FSCC-12523 (otro tablero).
- **País:** solo FACO. **Pantallas:** `Form3Y` (cuadratura de la Y) y `Form19Y` (ingreso de la Y). En HU-16.1 no hay permiso nuevo ni package.

En algunos terminales de Falabella Colombia la Z del día trae el monto ECOMPAY y los cierres Y del mismo terminal lo traen en 0. En las capturas del ticket, el local 6, terminal 95, del 08-04-2025 tiene ECOMPAY −1.769.800 en la Z y 0 en la Y 1. El auxiliar de tesorería ingresa el monto a mano, y mientras tanto la suma de las Y no cuadra con la Z.

## Estado (14-12-2026)

- **HU-16.1:** spec 01 en implementación. Los pasos 1 (este README) y 2 (script) están hechos. Por la tarde se agregaron el **veredicto** (`02_veredicto_app_o_data.sql`) y la **sesión de prueba** `prueba_ecompay_s1/`. Falta el paso 3: la ejecución en test, que hace el usuario.
- **HU-16.2:** spec 02 en Borrador, con cuatro caminos. Se decide cuál con los hallazgos de la 01.
- **Exe:** sin cambios.
- **Aviso:** la carpeta `docs/specs/FCDVT-61/` que citan las tablas de abajo **no está en disco** (revisado el 14-12-2026 por la tarde; tampoco existe `specs/` en la raíz). Hay que reponerla desde un respaldo o volver a escribir las specs.

## Actualizacion (27-12-2026)

- Se preparo `prueba_ecompay_s2/` para 26-12-2026, local 5, terminales 1 a 3. La fecha es distinta de s1 y permite repetir el control con el mismo exe y los mismos montos.
- Consulta de solo lectura en test: el local esta vigente; cajas 1-3 vigentes y tipo 0; sin resultados de carga para local/fecha, sin TERMSTATY, sin LIBVTA F8/Y y sin Z cerradas. Especificaciones visibles de los paquetes FCDVT-14 VALID (los bodies no son visibles con UINTRANETTS), columna `REC_ECOMPAY` presente, la pantalla lee ECOMPAY y perfiles 10/11 tienen permiso 460 (`rel_estado = -1`).
- El CSV pasa `valida_formato_carga_yz.py` (7 filas de datos, 3 grupos, 0 problemas). No se ejecuto Form174 ni los scripts `pe2`/`pe9`; la carga y la evidencia visual quedan pendientes para el usuario. Repetir `pe0_prechecks.sql` antes de cargar.

## Criterios de aceptación (Jira)

1. **ECOMPAY en el cierre Y:** dado un terminal FACO con ECOMPAY en la Z, cuando se carga la Y desde el POS, la Y muestra el mismo monto ECOMPAY.
2. **Suma de las Y igual a la Z:** dados varios cierres Y en el día, cuando se cuadra el terminal, la suma de ECOMPAY de las Y es igual a la de la Z.
3. **Origen identificado:** dado un monto ECOMPAY trazado desde el POS hasta la Y en pruebas, cuando se confirma en qué paso se pierde, queda definido si la corrección va en el origen o en la carga de F8. Lo cubre HU-16.1.

## Specs — `docs/specs/FCDVT-61/`

| Spec | Etapa | Estado |
|---|---|---|
| `README.md` | Índice de la carpeta y cómo aprobar | — |
| `01-FCDVT-62-investigacion-ecompay.md` | HU-16.1: investigación | En implementación |
| `02-FCDVT-63-registrar-ecompay-y.md` | HU-16.2: corrección, caminos A a D | Borrador |

## Lo que ya se sabe (análisis de código y clon, 14-12-2026)

Detalle en la spec 01, §1.1.

- **Dónde se guarda:** ECOMPAY está en `VTA_FACOZZZ.REC_ECOMPAY`, para la Z y para cada Y (`VTA_FACOLIBVTA` unida por `vta_techkey`; `vta_tiporeg` es `'F8'` para la Z y `'Y'` para la Y).
- **Cómo se muestra:** `Form3Y.LeeZ` y `Form3.LeeZ` dibujan igual: leen `VTA_PAINT_Z` con `vta_localiz = 'FACO'` y usan `ifin = ires - 1`. Si la Y tuviera el monto, la pantalla lo mostraría. **La causa probable es que la Y llega sin el monto.**
- **Quién carga las Y:** en el clon no hay PL/SQL que cargue las Y de FACO desde el POS. El cargador es externo y hay que identificarlo.
- **Qué tabla usa el exe:** el Jira nombra `VTA_FACOPAINT_Z`, pero el exe usa `VTA_PAINT_Z`.
- **Qué valida el exe:** en FACO, al cerrar la Y no compara la venta con el pago (`ValidarCuadraturaZY` solo se llama para Perú, `Form3Y.frm:2940`). Por eso una Y sin ECOMPAY se puede cerrar igual.

## Decisiones (14-12-2026)

- Primero se investiga (HU-16.1). HU-16.2 se decide con los hallazgos.
- El usuario ejecuta las consultas y entrega los resultados; Claude no se conecta a la base.
- El caso de prueba se busca con una consulta. Si test no tiene casos, el mismo script se corre en producción.
- Los scripts van en `docs/sql/FCDVT-61-ecompay-y-faco/`, una carpeta para toda la historia.
- Las specs van en `docs/specs/FCDVT-61/` (pedido del usuario).

## Artefactos

### Specs — `docs/specs/FCDVT-61/`

Ver la tabla de arriba.

### Base — `docs/sql/FCDVT-61-ecompay-y-faco/`

Escrito el 14-12-2026 (paso 2); sin ejecutar.

| Archivo | Qué hace |
|---|---|
| `00_LEEME.md` | Cómo ejecutarlo (bloques `-- EDITAR` de periodo y caso), qué responde cada bloque y cómo se lee contra H1 a H4 |
| `01_traza_ecompay_y.sql` | 17 consultas de solo lectura: R1 paint FACO y si el exe lee ECOMPAY; R2 y R3 terminal-días con ECOMPAY en la Z contra la suma de las Y; R4 a R6 detalle de un caso (cuadratura, columnas, estado y notas); R7 origen de las Y; R8 quién escribe en las tablas |
| `02_veredicto_app_o_data.sql` | **¿Aplicación o carga de datos?** V1: si la pantalla lee ECOMPAY y si Form19Y deja grabarlo (`pop_up`). V2: por terminal-día, la suma de las Y, el origen de las Y (`INTERFAZ` / `CARGA_MASIVA` / `MANUAL_F8`) y el veredicto. V3a: resumen. V3b: conclusión (`CARGA_DE_DATA`, `APLICACION`, `OPERATIVO`, `SIN_CASOS`…) |
| `prueba_ecompay_s1/` | Sesión de prueba en test (11-12-2026, local 5, T1 a T3), cargada con `Form174`. T1: Z e Y con ECOMPAY −1.769.800. T2: la Y sin ECOMPAY (reproduce el ticket). T3: dos Y que suman la Z. Incluye el CSV, `pe0`/`pe2`/`pe9`, el Excel de evidencia por pantalla, `LEEME.md` y el generador |
| `prueba_ecompay_s2/` | Sesion 2 en test (26-12-2026, local 5, T1 a T3), mismos tres escenarios de ECOMPAY. Prechecks de disponibilidad y prerrequisitos verificados solo lectura el 27-12; incluye `pe0`/`pe2`/`pe9`, CSV validado, Excel y generador. Sin ejecutar la carga |

`01` y `02` son de lectura, así que no hay `00_prechecks`, `INSTALAR` ni `99_rollback`. La sesión graba en test con `Form174`, y `pe9` lo borra. `sql-lint` da 0 errores y 2 avisos esperados.

**Cómo se decide** (detalle en `docs/sql/FCDVT-61-ecompay-y-faco/00_LEEME.md`): la sesión cambia solo los datos con el mismo exe. Si `Form3Y` muestra ECOMPAY en T1 y T3, y 0 en T2, la pantalla dibuja lo grabado y el problema es de **carga de datos**. `02` en el periodo real (o en producción) dice de dónde vienen las Y sin ECOMPAY, y con eso se elige el camino de HU-16.2.

### Documentos — `docs/Req-FCDVT-61-ecompay-y-faco/`

Pendiente, paso 4: `HALLAZGOS_ECOMPAY_Y.md`.

### Exe — `FTEPROD/`

Sin cambios en HU-16.1.

## Pendientes

- **Paso 3:** el usuario hace tres cosas, en este orden:
  1. la sesión `docs/sql/FCDVT-61-ecompay-y-faco/prueba_ecompay_s1/` en test, siguiendo su `LEEME.md`, y completa el Excel de evidencia;
  2. `02_veredicto_app_o_data.sql` y `01_traza_ecompay_y.sql` en test, o en producción si no hay casos;
  3. deja los resultados en `docs/sql/FCDVT-61-ecompay-y-faco/resultados/`.
- **Retest s2:** ejecutar `prueba_ecompay_s2/LEEME.md`, completar el Excel y guardar resultados despues de correr Form174 y `pe2`; usar `pe9` solo si se decide limpiar la prueba.
- **Paso 4:** escribir los hallazgos, confirmar la causa (H1 a H4) e identificar el proceso que carga las Y de FACO.
- **HU-16.2:** elegir el camino en la spec 02.
- **Aparte, no es de este ticket (resuelto el 15-12-2026):** `docs/Cambios/` no cuadraba por `Módulo1.bas`. El usuario confirmó que ese archivo es el de producción; se movió de `archivos/` a `PROD/` y `cambios check` da OK. Ver el párrafo del 15-12 en `docs/Cambios/README.md`.

## Historial

- **27-12-2026:** consulta de solo lectura en test para preparar `prueba_ecompay_s2/` (26-12-2026, local 5, terminales 1-3); disponibilidad y prerrequisitos confirmados. Se genero el CSV y Excel, y el validador reporta 0 problemas. No se cargaron ni borraron datos.

- **14-12-2026:**
  - Análisis del Jira, el DF-SCC, el código y el clon.
  - Specs 01 y 02 en `docs/specs/FCDVT-61/`.
  - La spec 01 se aprobó y pasó a "En implementación".
  - Paso 1: este README y la línea en `REQUERIMIENTOS.md`.
  - Paso 2: script `docs/sql/FCDVT-61-ecompay-y-faco/01_traza_ecompay_y.sql` (R1 a R8) y `00_LEEME.md`; `sql-lint` sin errores.
  - Por la tarde, a pedido del usuario:
    - `02_veredicto_app_o_data.sql`, que da el veredicto: aplicación o carga de datos;
    - la sesión de prueba `prueba_ecompay_s1/` (11-12-2026, local 5): CSV validado (3 grupos, 0 problemas), `pe0`/`pe2`/`pe9`, Excel y `LEEME.md`.

    Se confirmó en el código lo siguiente: la pantalla no aplica `vta_signo`, `Form3Y` lee la Y por `vta_secuencia`, y `Form19Y` solo graba las filas de la paint con `pop_up` 0 o 3 (`Form19Y.frm:238`). Se detectó que falta en disco la carpeta `docs/specs/FCDVT-61/`. Nada se ejecutó en la base.
