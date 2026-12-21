# FCDVT-27 — Handoff para Claude Code

**Ya implementado** (01-12-2026, revisado el 02-12-2026). Queda instalar, compilar, probar y resolver los pendientes de negocio de `09`.

> Reglas de oro: no ejecutar DDL/DML en ninguna base, no compilar. Respuestas en español.

## 1. Por dónde empezar

1. `docs/README_FCDVT-27.md` (estado, despliegue, historial).
2. Esta carpeta: `README_FCDVT-27.md` → `02` → `09`.
3. `Form159.frm` es compartido con FCDVT-32: leer también `Req-FCDVT-32-cambia-fecha-contable-faco/07_PLAN_FORMULARIOS_VB6.md`.

## 2. Reglas que aplican

- Editar `Form159.frm` solo con `f8.py editar --ticket FCDVT-27 --etapa <etapa>` (no pisar `.bak_FCDVT-27_pkg`).
- Sincronizar `docs/Cambios/` en la misma tarea (`f8.py cambios sync`, README §2.8, `cambios manifiesto`).
- Las ramas de Chile preguntan `Flg_Pais$ = ""`; no tocar las de Colombia ni Perú.
- Verificar columnas en el clon antes de escribir SQL.

## 3. Si se pide corregir H-3…H-6 de `09`

| Hallazgo | Dónde |
|---|---|
| H-3 | `obtenerFechaContable` (`:2657-2692`): mostrar `frmLogOraError` en `oraerror`, como `obtenerFechaContableFaco` |
| H-4 | `btnActFecha_Click` (`:611-632`): `If (resul = True) Then contador = contador + 1` |
| H-5 | `btnActFecha_Click`: avisar "solo compensaciones" o no mostrar el botón con operación no `COMPENSA` en POR ENVIAR |
| H-6 | `03_pkg_f8_cambia_fecha_contable_body.sql`: `IF SQL%ROWCOUNT = 0 THEN RAISE_APPLICATION_ERROR(...)` como en FCDVT-32 |
