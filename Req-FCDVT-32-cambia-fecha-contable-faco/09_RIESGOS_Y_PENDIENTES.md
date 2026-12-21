# FCDVT-32 — Riesgos y pendientes

## 1. Decisiones abiertas

| ID | Tema | Propuesta | Impacto si cambia |
|---|---|---|---|
| D-04 | Perfiles autorizados en Colombia | 9 y -14 (igual que Chile) | Cambiar las condiciones de `cmbEstado_Click` (`:877`, `:907`) y la de `btnActFecha_Click` (`:572`, común a los dos países) |
| D-05 | Validación de período cerrado (BPMN) | No implementada | Hay que definir de dónde sale el período cerrado de Colombia y validar en el package antes del `MERGE`/`UPDATE` |

## 2. Riesgos técnicos

1. **Sinónimo faltante.** Si el `04` se ejecuta solo con el grant, el exe da PLS-00201 en test/producción (en desarrollo no se nota porque se conecta el dueño).
2. **El proceso que envía a SAP es externo.** Se verificó qué columnas usa `PRC_LOGCAB_F8`, pero no quién lo llama ni cómo decide `RECAUDACION`/`COMPENSACION` (**SUPUESTO**: por la operación). Si el llamador usara otra regla, la 22 podría tomar la fecha de otra columna. Se mitiga cambiando las dos.
3. **Valor de la operación en `SAP_ENVIADOS_FACO`.** La búsqueda muestra `'RC.'` como literal; si hay filas grabadas como `'REC.'`, el package igual las reconoce (`REC.` / `ECH`). Confirmar con `11_SELECTS_VERIFICACION.sql` Q2.
4. **Override "invisible".** Volver a Buscar muestra la fecha recalculada; el override se aplica igual al enviar. No hay forma de anular un override desde el exe (solo volver a actualizar con otra fecha o borrar a mano).
5. **Overrides huérfanos.** La tabla no se limpia sola. Si un paquete enviado se borrara de `SAP_ENVIADOS_FACO` y volviera a POR ENVIAR, tomaría el override viejo.
6. **Filtro al re-buscar en CON ERROR.** Con tipo "Fecha Contable", la 22 filtra por `N_IDPAREO`: la fila puede desaparecer si la fecha nueva queda fuera del rango.
7. **Sin transacción.** En CON ERROR, la fecha se cambia al confirmar; si el usuario no pulsa Enviar, el registro queda con error y con la fecha nueva (es lo esperado, pero conviene saberlo).

## 3. Qué no tocar

- `PKG_FACO_F8_INT_SAP` (equipo SAP, no versionado aquí).
- Las ramas de Perú en `cmbOpera_Click`, `listarAsociacion`, `Grid1_Click` y `Grid1_DblClick`.
- La lógica de Chile de FCDVT-27 (salvo la restauración ya hecha).

## 4. Pendientes

| # | Pendiente | Responsable |
|---|---|---|
| 1 | Ejecutar `00_prechecks`, `INSTALAR`, `04` (con sinónimo) en test | Usuario |
| 2 | Subir `Gversion` y compilar | Usuario |
| 3 | Pruebas de `08_PLAN_PRUEBAS.md` | Usuario / QA |
| 4 | Confirmar D-04 y D-05 con negocio | Usuario |
| 5 | Producción: los mismos scripts + exe (`docs/Cambios/README.md` §3) | Usuario |

## Riesgos de la regla de fecha (09-12-2026)

- El mes actual se calcula con la fecha del servidor (`LeeFechaServidor`). Si la consulta falla se usa la fecha del PC.
- La comparación con la fecha de venta usa el texto de la col 9 de la grilla (`CDate`), que depende de la configuración regional que fija `PonerConf2`. Una fila con "Fech Ven." no reconocible como fecha no se compara.
- La regla vive solo en el exe: un `UPDATE` o un `MERGE` directo en la base no la respeta. Los packages no reciben la fecha de venta.
- La regla es solo de POR ENVIAR; CON ERROR EN SAP no se restringe (aclaración del usuario del 09-12).
- Desde el 09-12, en POR ENVIAR, no se puede elegir una fecha del mes anterior. Si negocio necesita volver a fechar en el mes anterior al cierre (p. ej. el día 1 o 2), la regla lo impide.

## Riesgos del cambio del 11-12-2026

- La fecha de envío no tiene límite de mes: puede quedar fuera del mes de la contable y SAP recibe las dos tal cual.
- En una base con la versión del 09-12 (test), `01b` borra las correcciones de solo fecha de venta guardadas: no se pueden aplicar al nuevo modelo.
- En la 22, una fecha ya corregida no se puede "des-corregir" desde la pantalla: dejar la casilla sin marcar conserva lo guardado (`NVL` en el package).
- El modal con dos calendarios solo se pinta con `Flg_Pais$ = "FACO"` y operación 22; Chile y las demás operaciones siguen con un solo calendario.