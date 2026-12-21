# FCDVT-27 — HU-08 Cambiar fecha contable previo al envío — Falabella Chile

Análisis ("tren de pensamiento") del requerimiento: qué pide el ticket, qué hace hoy el código, qué se decidió, cómo se construyó, qué se corrigió en la revisión y qué falta. El índice operativo (estado, despliegue, historial) es `docs/README_FCDVT-27.md`; esta carpeta guarda el **razonamiento** con la evidencia.

> **Estado de estos documentos (02-12-2026):** implementado en `FTEPROD/Form159.frm` (sin compilar) y en `docs/sql/FCDVT-27-cambia-fecha-contable-chi/` (sin ejecutar). Escritos después de implementar, a partir del fuente VB6, del clon `docs/ddl/` (26-10-2026) y de la revisión del 02-12-2026. Lo no verificable sin conexión se marca **SUPUESTO**. No se ejecutó ninguna consulta en una base.

---

## 1. Qué pide el ticket

`FCDVT-27.doc` (export de Jira, creado 13-10-2026, actualizado 01-12-2026, *Ready for Dev*, 5 story points, FCDVT Sprint 4, informador `ext_lcalderonn`, asignado `ext_nruz`):

- **Padre:** `FSCC-13183`. **Gemelo:** FCDVT-32 (HU-09, Falabella Colombia), en la misma pantalla.
- **Historia:** "Como contabilidad de tesorería de Falabella Chile, quiero corregir la fecha contable de los registros antes de enviarlos a SAP, para evitar el rechazo de SAP en el cierre de mes y no tener que esperar el error para corregir."
- **Subtareas:** FCDVT-28 (HU-08.1 cambiar la fecha contable de todo el envío filtrado), FCDVT-29 (HU-08.2 restringir a perfiles autorizados), FCDVT-30 (HU-08.3 impedir una fecha en un período cerrado), FCDVT-31 (HU-08.4 auditar los cambios).
- **Pantallas:** Envío Contable (`Form159`) y Selección Fecha Contable (`FrmFechaContable`).
- **Objetos citados:** `VTA_ENVIOCONTAB` (`d_fecha_contable`, `a_estado`, `a_operacion`, `a_numero_paquete`, `a_id_guid`) y `PKG_F8_INT_SAP` / `PKG_FR_F8_INT_SAP`. En Chile la tabla real de la grilla es `VTA_ENVIOCONTAB_FR` (`VTA_ENVIOCONTAB` es la de Tottus).

### Adjuntos

| Archivo | Qué aporta |
|---|---|
| `FCDVT-27.doc` | Historia, criterios, subtareas, objetos |
| `image-20261013-195000.png` | División de la historia padre en HU-08.1…08.4 |
| `image-20261013-195012.png` | Captura: Envío Contable, operación **Diferencia no Imputable**, estado POR ENVIAR |
| `image-20261013-195030.png` | BPMN TO-BE de la historia |
| `image-20261013-195134.png` | BPMN AS-IS del cierre general y contabilización |

---

## 2. Documentos de esta carpeta

| # | Archivo | Para qué |
|---|---|---|
| 1 | `01_ALCANCE_Y_REGLAS_NEGOCIO.md` | Alcance, criterios, reglas y decisiones D-01…D-09 |
| 2 | `02_ESTADO_ACTUAL_CODIGO.md` | AS-IS verificado con línea: Form159 en producción, `PKG_FR_F8_INT_SAP` y qué fecha recibe SAP |
| 3 | `03_MAPA_PAIS_Y_PERFILES.md` | Chile = `Flg_Pais$ = ""`, tablas `_FR`, perfiles |
| 4 | `04_DISENO_FUNCIONAL_PANTALLA.md` | Flujo por estado |
| 5 | `05_DISENO_TECNICO_BD.md` | Tabla y package nuevos y por qué no se reutilizó `PRC_UPDATE_F8_FECHA_CONTABLE` |
| 6 | `06_PLAN_SCRIPTS_SQL.md` | Scripts de `docs/sql/FCDVT-27-cambia-fecha-contable-chi/` |
| 7 | `07_PLAN_FORMULARIOS_VB6.md` | Bloques editados en `Form159.frm`, respaldos, `Cambios/` |
| 8 | `08_PLAN_PRUEBAS.md` | Casos por subtarea y regresión |
| 9 | `09_RIESGOS_Y_PENDIENTES.md` | Hallazgos de la revisión, riesgos y pendientes |
| 10 | `10_HANDOFF_CLAUDE_CODE.md` | Cómo retomar |
| 11 | `11_SELECTS_VERIFICACION.sql` | Consultas de solo lectura para confirmar supuestos |

## 3. Cómo evolucionó el diseño (resumen)

1. **01-12, primer intento:** reutilizar `PKG_FR_F8_INT_SAP.PRC_UPDATE_F8_FECHA_CONTABLE` también en POR ENVIAR. Se descartó: ese procedimiento actualiza `SAP_ENVIADOS_FR`, donde los registros POR ENVIAR todavía no existen.
2. **01-12, diseño final:** override por paquete en `VTA_CAMBIO_FECHA_CONTABLE` + package nuevo `PKG_F8_CAMBIA_FECHA_CONTABLE`; el exe lo aplica al enviar. Solo compensaciones, perfiles 9 y -14. Sin período cerrado ni auditoría (decisión).
3. **02-12, revisión:** se restauró el camino de producción para operaciones no `COMPENSA` en CON ERROR EN SAP (lo había quitado el cambio del 01-12) y se agregó el sinónimo del usuario del exe al script de permisos. Se documentaron los límites que no se corrigen.
4. **02-12, hallazgo:** en Chile SAP toma la fecha contable de `D_FECHA_CONTABLE` también para la recaudación; el camino restaurado (que graba `N_IDPAREO`) no cambia lo que recibe SAP (`09` §2).
