# FCDVT-32 — Handoff para Claude Code

Cómo retomar este requerimiento en otra sesión. **Ya está implementado** (02-12-2026; actualizado el 11-12-2026 con la fecha de envío en la 22): lo que queda es instalar, compilar, probar y atender lo que salga de las pruebas.

> Reglas de oro: el agente **no ejecuta** DDL/DML ni scripts en ninguna base (los instala el usuario) y **no compila** VB6. Respuestas en español.

## 1. Por dónde empezar

1. `docs/README_FCDVT-32.md` — estado, despliegue e historial.
2. Esta carpeta: `README_FCDVT-32.md` → `01` → `02` → `09`.
3. Si se toca código: `07_PLAN_FORMULARIOS_VB6.md` (mapa de bloques con línea) y `Req-FCDVT-27-cambia-fecha-contable-chi/` (el mismo formulario).

## 2. Reglas del repo que aplican

1. Editar `Form159.frm`/`Form177.frm` preservando CP1252 y CRLF. En esta copia no está `.claude/tools/f8.py`: usar Python (`py -3`) leyendo y escribiendo en cp1252.
2. Todo cambio en `FTEPROD/` se lleva a `docs/Cambios/` en la misma tarea (`archivos/`, `diffs/`, README §1/§2.8/§3 y manifiestos); en esta copia no hay `f8.py cambios`: hacerlo a mano.
3. Scripts en `docs/sql/FCDVT-32-cambia-fecha-contable-faco/`: ASCII, CRLF, sin prefijo de esquema, Oracle 10.2. En esta copia no hay `sql-lint`: revisarlos a mano.
4. Antes de suponer columnas, verificar en el clon (DDL de solo lectura en `docs/sql/FSCC-12948-rematch-prosegur/ddl_actual_desarrollo/`).
5. Marcas: `'xintec-nruz dd-mm-yyyy FCDVT-32: …'`, código anterior comentado.
6. Cualquier cambio en una rama genérica (`Else`) de `Form159` afecta a Perú: condicionar con `Flg_Pais$ = "FACO"`.

## 3. Checklist de aceptación

- [ ] `Form159.frm` y `Form177.frm` en CP1252/CRLF (y `Form177` en el `.vbp`).
- [ ] `md5sum FTEPROD/Form159.frm docs/Cambios/archivos/Form159.frm` y lo mismo con `Form177.frm` iguales.
- [ ] `docs/Cambios/MANIFIESTO.md5` verificado.
- [ ] Scripts de `docs/sql/FCDVT-32-cambia-fecha-contable-faco/` revisados a mano (sin `sql-lint` en esta copia).
- [ ] Casos P-01…P-20 y R-01…R-04 de `08_PLAN_PRUEBAS.md`.
- [ ] Historial actualizado en `docs/README_FCDVT-32.md`.
