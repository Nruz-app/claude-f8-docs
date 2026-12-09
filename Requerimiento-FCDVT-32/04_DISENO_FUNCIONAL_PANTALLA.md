# FCDVT-32 — Diseño funcional (Envío Contable, Colombia)

No hay pantalla nueva: se habilita el botón **Actualiza Fecha** que ya tenía `Form159`.

## 1. Cuándo se ve el botón

| Estado del combo | Perfil 9 o -14 | Otro perfil |
|---|---|---|
| POR ENVIAR | visible | oculto |
| CON ERROR EN SAP | visible | oculto |
| Otros estados | oculto | oculto |

Se evalúa en `cmbEstado_Click`, con o sin operación elegida.

## 2. Flujo POR ENVIAR

1. Elegir operación, local, tipo de fecha, rango y estado POR ENVIAR → **Buscar**.
2. Marcar filas (doble clic en la col 0 o clic en "Todos").
3. **Actualiza Fecha** → modal `FrmFechaContable` → Aceptar → confirmación "¿Está seguro de actualizar la Fecha Contable al … de los Registros seleccionados?".
4. Por cada fila marcada no `ENVIADO`: se guarda la corrección del paquete. La grilla se actualiza en memoria:
   - col 10 ("Fech Envío" en la 22, "Fech Con." en las demás) = fecha `dd/MM/yyyy`;
   - en la 22 (`RC.`), también col 4 ("Fech Con.") = `yyyymmdd`.
5. Aviso "Se actualizaron N Registros" (solo cuenta las que se grabaron). **No se vuelve a buscar.**
6. **Enviar**: para cada fila marcada se lee la corrección del paquete y se manda a SAP la fecha corregida (y, en la 22, el `N_IDPAREO` corregido).

## 3. Flujo CON ERROR EN SAP

1. Buscar con estado CON ERROR EN SAP (ahora también en la 22: se puede marcar y Enviar está habilitado).
2. Marcar → **Actualiza Fecha** → se actualiza `SAP_ENVIADOS_FACO` (en la 22 también `N_IDPAREO`).
3. Aviso y **nueva búsqueda** con el mismo filtro (comportamiento heredado).
4. **Enviar** → reenvío existente: el registro pasa a `POR ENVIAR A SAP` con la fecha nueva.

## 4. Mensajes

| Caso | Mensaje |
|---|---|
| Perfil sin permiso invoca el botón | "No tiene perfil autorizado para actualizar la fecha contable." (Acceso denegado) |
| Sin filas en la grilla | "No Existe Registros de Busqueda Para Actualizar" |
| Error de Oracle al grabar | `frmLogOraError` con el error (la fila no se cuenta) |
| El registro ya no está CON ERROR EN SAP | `frmLogOraError` con ORA-20001 "…ya no esta CON ERROR EN SAP; vuelva a buscar." |
| Falla la lectura del override al enviar | `frmLogOraError` "No se pudo leer la fecha corregida del paquete …" (la fila se envía con la fecha de la grilla) |

## 5. Comportamientos a tener en cuenta

- Volver a **Buscar** (o clic en "Todos") en POR ENVIAR recalcula la grilla: se ve la fecha original aunque el override esté guardado y se aplique al enviar.
- En CON ERROR, con tipo de fecha "Fecha Contable", la 22 se filtra por `N_IDPAREO`: si la fecha nueva queda fuera del rango, la fila desaparece al re-buscar y sigue con error hasta reenviarla.

## Fecha permitida (09-12-2026)

Criterio nuevo de Jira (actualización del 04-12-2026, igual en FCDVT-27 y FCDVT-32): *"solo puedo seleccionar una fecha dentro del mes actual, hasta fin de mes, y la fecha contable debe ser distinta a la fecha de venta"*.

- **Solo en POR ENVIAR.** En CON ERROR EN SAP el botón funciona como siempre: calendario sin límite con ayer por defecto y sin comparar con la fecha de venta.
- El modal de la fecha es `Form177` (reemplaza a `FrmFechaContable`). En POR ENVIAR el calendario solo deja elegir días del mes en curso, del día 1 al último, según la fecha del servidor. Propone ayer, o el día 1 si ayer cae en el mes anterior.
- Después de elegir la fecha y antes de la confirmación, `Form159` revisa las filas que va a actualizar. Si la "Fech Ven." (col 9, `D_FECHA_VENTA`) de alguna es igual a la fecha elegida, avisa "La fecha contable no puede ser igual a la fecha de venta" con los paquetes (hasta 10) y no actualiza ninguna.

## Fecha de venta y fecha contable (Colombia, 09-12-2026)

- Solo en Colombia y en **POR ENVIAR**. `Form177` muestra dos filas: casilla **Fecha Contable** + calendario (mes actual, como antes) y casilla **Fecha Venta** + calendario (ayer por defecto, hasta hoy). Viene marcada solo la contable; cada casilla habilita su calendario. Aceptar sin ninguna marcada avisa "Marque al menos una fecha…".
- Antes de confirmar, `Form159` revisa las filas marcadas: la contable final (la nueva o la de la grilla: "Fech Con." col 4 en la 22, col 10 en las demás) no puede ser igual a la venta final (la nueva o "Fech Ven." col 9). Si alguna coincide avisa con los paquetes y no actualiza ninguna.
- La confirmación nombra las fechas que se cambian. Al grabar, la grilla muestra la fecha nueva en "Fech Ven." (col 9) y/o en "Fech Con." (col 10; en la 22 también col 4). Al **Enviar**, SAP recibe la venta corregida en `D_FECHA_VENTA`.
- En CON ERROR EN SAP y en Chile el modal sigue con un solo calendario.
