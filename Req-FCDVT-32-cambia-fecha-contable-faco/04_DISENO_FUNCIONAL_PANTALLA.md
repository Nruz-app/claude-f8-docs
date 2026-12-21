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
3. **Actualiza Fecha** → modal `Form177` (desde el 11-12-2026, en la 22, muestra dos casillas: Fecha Contable y Fecha Envío) → Aceptar → confirmación con las fechas que se cambian.
4. Por cada fila marcada no `ENVIADO`: se guarda la corrección del paquete. La grilla se actualiza en memoria:
   - col 10 ("Fech Envío" en la 22, "Fech Con." en las demás) = fecha `dd/MM/yyyy`;
   - en la 22 (`RC.`), además col 4 ("Fech Con.") = `yyyymmdd`, solo si se cambió la fecha contable; y col 10 solo si se cambió la de envío. La col 9 ("Fech Ven.") no se toca nunca.
5. Aviso "Se actualizaron N Registros" (solo cuenta las que se grabaron). **No se vuelve a buscar.**
6. **Enviar**: para cada fila marcada se lee la corrección del paquete y se manda a SAP la fecha contable corregida (y, en la 22, el `N_IDPAREO` corregido) y la fecha de envío corregida.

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
| Falla la lectura del override al enviar | `frmLogOraError` "No se pudo leer la fecha contable corregida del paquete ..." (o "... la fecha contable (N_IDPAREO) ..." en la 22); **esa fila no se envia** y se avisa al final (desde el 09-12-2026) |

## 5. Comportamientos a tener en cuenta

- Volver a **Buscar** (o clic en "Todos") en POR ENVIAR recalcula la grilla: se ve la fecha original aunque el override esté guardado y se aplique al enviar.
- En CON ERROR, con tipo de fecha "Fecha Contable", la 22 se filtra por `N_IDPAREO`: si la fecha nueva queda fuera del rango, la fila desaparece al re-buscar y sigue con error hasta reenviarla.

## Fecha permitida (09-12-2026)

Criterio nuevo de Jira (actualización del 04-12-2026, igual en FCDVT-27 y FCDVT-32): *"solo puedo seleccionar una fecha dentro del mes actual, hasta fin de mes, y la fecha contable debe ser distinta a la fecha de venta"*.

- **Solo en POR ENVIAR.** En CON ERROR EN SAP el botón funciona como siempre: calendario sin límite con ayer por defecto y sin comparar con la fecha de venta.
- El modal de la fecha es `Form177` (reemplaza a `FrmFechaContable`). En POR ENVIAR el calendario de la fecha contable solo deja elegir días del mes en curso, del día 1 al último, según la fecha del servidor; desde el 11-12-2026 el de la fecha de envío de la 22 no tiene límite de mes, solo tope hoy. Propone ayer, o el día 1 si ayer cae en el mes anterior.
- Después de elegir la fecha y antes de la confirmación, `Form159` revisa las filas que va a actualizar. Si la "Fech Ven." (col 9, `D_FECHA_VENTA`) de alguna es igual a la fecha contable final, avisa "La fecha contable no puede ser igual a la fecha de venta" con los paquetes (hasta 10) y no actualiza ninguna.

## Fecha contable y fecha de envío (Colombia, 11-12-2026)

- Solo en Colombia y en **POR ENVIAR**. En la **operación 22 (Recaudaciones)** `Form177` muestra dos filas: casilla **Fecha Contable** + calendario (col 4 "Fech Con." = `N_IDPAREO`; mes actual, como antes) y casilla **Fecha Envío** + calendario (col 10 "Fech Envío." = `D_FECHA_CONTABLE`; ayer por defecto, tope hoy, sin límite de mes). Viene marcada solo la contable; cada casilla habilita su calendario. Aceptar sin ninguna marcada avisa "Marque al menos una fecha…". En las demás operaciones hay un solo calendario (Fecha Contable → col 10). La fecha de venta **no se edita**.
- Antes de confirmar, `Form159` revisa las filas marcadas: la contable final (la nueva o la de la grilla: col 4 en la 22, col 10 en las demás) no puede ser igual a la "Fech Ven." (col 9). Si alguna coincide avisa con los paquetes y no actualiza ninguna. La fecha de envío no se compara.
- Al grabar, la grilla muestra la fecha nueva en "Fech Con." (col 10; en la 22 también col 4) y en "Fech Envío." (col 10 de la 22); la col 9 no se toca. Al **Enviar**, en la 22 SAP recibe la fecha contable corregida por `N_IDPAREO` y la fecha de envío corregida por `D_FECHA_CONTABLE`; en las demás, `D_FECHA_CONTABLE`.
- En CON ERROR EN SAP y en Chile el modal sigue con un solo calendario.
- **Sin compilar** (11-12-2026). Detalle en `docs/Cambios/README.md` §2.8 y `README_FCDVT-32.md`.
