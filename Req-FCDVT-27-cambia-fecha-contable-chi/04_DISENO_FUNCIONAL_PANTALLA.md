# FCDVT-27 — Diseño funcional (Envío Contable, Chile)

## 1. Cuándo se ve el botón

Chile, estado POR ENVIAR o CON ERROR EN SAP, perfil 9 o -14 (`cmbEstado_Click`, con o sin operación). En cualquier otro caso, oculto.

## 2. POR ENVIAR (compensaciones)

1. Buscar, marcar filas.
2. **Actualiza Fecha** → `FrmFechaContable` → confirmación.
3. Por cada fila `COMPENSA` marcada no `ENVIADO`: se guarda el override del paquete y la col 10 de la grilla muestra la fecha nueva (`dd/MM/yyyy`).
4. "Se actualizaron N Registros"; **no** se re-busca.
5. **Enviar**: cada fila `COMPENSA` toma la fecha del override (si existe) antes de `enviarSap`.

Con una operación que no es compensación, el botón se ve pero no hace nada ni avisa (límite conocido, `09`).

## 3. CON ERROR EN SAP

- `COMPENSA` marcada → `UPDATE SAP_ENVIADOS_FR.d_fecha_contable` con el package nuevo.
- Otras operaciones marcadas → camino de producción (`PRC_UPDATE_F8_FECHA_CONTABLE`, graba `N_IDPAREO`). En la práctica solo la 9830 se puede marcar (la 22 está bloqueada en la grilla).
- Aviso y re-búsqueda con el mismo filtro. Después, **Enviar** reenvía (`PRC_UPDATE_F8`).

## 4. Mensajes

| Caso | Mensaje |
|---|---|
| Perfil sin permiso | "No tiene perfil autorizado para actualizar la fecha contable." |
| Sin filas | "No Existe Registros de Busqueda Para Actualizar" |
| Error de Oracle al grabar | `frmLogOraError` (la fila **igual** se cuenta: límite conocido) |
| Error al leer el override al enviar | Ninguno: se envía la fecha de la grilla (límite conocido) |

## Fecha permitida (09-12-2026)

Criterio nuevo de Jira (actualización del 04-12-2026, igual en FCDVT-27 y FCDVT-32): *"solo puedo seleccionar una fecha dentro del mes actual, hasta fin de mes, y la fecha contable debe ser distinta a la fecha de venta"*.

- **Solo en POR ENVIAR.** En CON ERROR EN SAP el botón funciona como siempre: calendario sin límite con ayer por defecto y sin comparar con la fecha de venta.
- El modal de la fecha es `Form177` (reemplaza a `FrmFechaContable`). En POR ENVIAR el calendario solo deja elegir días del mes en curso, del día 1 al último, según la fecha del servidor. Propone ayer, o el día 1 si ayer cae en el mes anterior.
- Después de elegir la fecha y antes de la confirmación, `Form159` revisa las filas que va a actualizar. Si la "Fech Ven." (col 9, `D_FECHA_VENTA`) de alguna es igual a la fecha elegida, avisa "La fecha contable no puede ser igual a la fecha de venta" con los paquetes (hasta 10) y no actualiza ninguna.
