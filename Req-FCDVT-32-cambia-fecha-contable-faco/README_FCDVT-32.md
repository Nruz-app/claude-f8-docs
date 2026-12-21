# FCDVT-32 — HU-09 Cambiar fecha contable previo al envío — Falabella Colombia

Análisis ("tren de pensamiento") del requerimiento: qué pide el ticket, qué hace hoy el código, qué se decidió, cómo se construyó y qué falta. El índice operativo del ticket (estado, despliegue, historial) es `docs/README_FCDVT-32.md`; esta carpeta guarda el **razonamiento** con la evidencia.

> **Estado de estos documentos (02-12-2026):** el requerimiento **ya está implementado** en `FTEPROD/Form159.frm` (sin compilar) y en `docs/sql/FCDVT-32-cambia-fecha-contable-faco/` (sin ejecutar). Los documentos describen lo construido ("AS-BUILT") y marcan como **SUPUESTO** lo que no se pudo verificar sin conexión. Toda la evidencia viene del fuente VB6 y del clon `docs/ddl/` (26-10-2026). No se ejecutó ninguna consulta en una base.

---

## 1. Qué pide el ticket

`FCDVT-32.doc` (export de Jira, creado 13-10-2026, actualizado 01-12-2026, *Ready for Dev*, 5 story points, FCDVT Sprint 4, informador `ext_lcalderonn`, asignado `ext_nruz`):

- **Padre:** `FSCC-13183` [SCCFIN] Mejoras Legado F8 y Control de Ventas. **Gemelo:** FCDVT-27 (HU-08, Falabella Chile).
- **Historia:** "Como contabilidad de tesorería de Falabella Colombia, quiero corregir la fecha de los registros antes de enviarlos a SAP, para que SAP no rechace en el cierre de mes lo que se envía el día 2 con fecha del mes anterior."
- **Subtareas:** FCDVT-33 (HU-09.1 habilitar el cambio de fecha para Colombia), FCDVT-34 (HU-09.2 cambiar la fecha de venta del envío), FCDVT-35 (HU-09.3 reenviar a SAP los registros con error de Colombia), FCDVT-36 ("ELIMINAR").
- **Pantalla:** Envío Contable (`Form159`).
- **Tablas citadas:** `VTA_ENVIOCONTAB_FACO` (`d_fecha_contable`, `a_estado`, `c_idbusqueda`). Paquetes SAP: "—".

### Adjuntos

| Archivo | Qué aporta |
|---|---|
| `FCDVT-32.doc` | Historia, criterios de aceptación, subtareas, tablas |
| `image-20261013-195940.png` | División de la historia padre en HU-09.1/09.2/09.3 |
| `image-20261013-200035.png` | Captura de Envío Contable Colombia: operación 22-Recaudaciones, POR ENVIAR, **columna "Fech Envío" resaltada** |
| `image-20261013-200105.png` | BPMN TO-BE: Envío Contable Colombia → Seleccionar POR ENVIAR → Actualiza Fecha → **Validación de período** → Envío a SAP |
| `image-20261013-200149.png` | BPMN AS-IS del cierre general y contabilización (mismo archivo que el de FCDVT-27) |

---

## 2. Documentos de esta carpeta

| # | Archivo | Para qué |
|---|---|---|
| 1 | `01_ALCANCE_Y_REGLAS_NEGOCIO.md` | Alcance, criterios, reglas y decisiones (con la ambigüedad del Jira y cómo se resolvió) |
| 2 | `02_ESTADO_ACTUAL_CODIGO.md` | AS-IS verificado con línea: Form159, `PKG_FACO_F8_INT_SAP` y qué fecha recibe SAP |
| 3 | `03_MAPA_PAIS_Y_PERFILES.md` | `Flg_Pais$ = "FACO"`, tablas `_FACO`, perfiles, menú |
| 4 | `04_DISENO_FUNCIONAL_PANTALLA.md` | Flujo de la pantalla por estado y operación |
| 5 | `05_DISENO_TECNICO_BD.md` | Tabla y package nuevos, contrato de cada procedimiento |
| 6 | `06_PLAN_SCRIPTS_SQL.md` | Scripts de `docs/sql/FCDVT-32-cambia-fecha-contable-faco/` y orden de instalación |
| 7 | `07_PLAN_FORMULARIOS_VB6.md` | Bloques editados en `Form159.frm`, marcas, respaldos, `Cambios/` |
| 8 | `08_PLAN_PRUEBAS.md` | Casos por subtarea, regresión y consultas de verificación |
| 9 | `09_RIESGOS_Y_PENDIENTES.md` | Decisiones abiertas, riesgos y qué no tocar |
| 10 | `10_HANDOFF_CLAUDE_CODE.md` | Traspaso: cómo retomar, reglas del repo, checklist |
| 11 | `11_SELECTS_VERIFICACION.sql` | Consultas de solo lectura para confirmar los supuestos (las corre el usuario) |

Orden recomendado: `01` → `02` → `09` (lo que sigue abierto) → el resto según la tarea. `01`–`03` son hechos y decisiones; `04`–`07` describen lo construido.

## 3. Resumen en cinco líneas

1. En POR ENVIAR, la grilla se arma en una tabla temporal y en la operación 22 la fecha de envío es `SYSDATE`: no hay dónde "guardar" una corrección, así que se guarda aparte (override por paquete) y se aplica al enviar.
2. En Colombia SAP toma la fecha contable de **`N_IDPAREO`** en la recaudación (22) y de **`D_FECHA_CONTABLE`** en las compensaciones: por eso en la 22 se cambian las dos columnas.
3. Aplica a **todas las operaciones** y a POR ENVIAR y CON ERROR EN SAP; en CON ERROR se actualiza `SAP_ENVIADOS_FACO` y se reenvía.
4. El reenvío de la 22 con error estaba bloqueado en cuatro lugares de `Form159`; se abrió solo para Colombia.
5. Falta: instalar y probar en test, y definir la validación de período cerrado que pide el BPMN.
