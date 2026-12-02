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
