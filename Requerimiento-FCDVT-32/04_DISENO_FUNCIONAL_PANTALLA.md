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
