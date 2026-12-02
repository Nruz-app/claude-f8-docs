# FCDVT-32 — Handoff para Claude Code

Cómo retomar este requerimiento en otra sesión. **Ya está implementado** (02-12-2026): lo que queda es instalar, compilar, probar y atender lo que salga de las pruebas.

> Reglas de oro: el agente **no ejecuta** DDL/DML ni scripts en ninguna base (los instala el usuario) y **no compila** VB6. Respuestas en español.

## 1. Por dónde empezar

1. `docs/README_FCDVT-32.md` — estado, despliegue e historial.
2. Esta carpeta: `README_FCDVT-32.md` → `01` → `02` → `09`.
3. Si se toca código: `07_PLAN_FORMULARIOS_VB6.md` (mapa de bloques con línea) y `Requerimiento-FCDVT-27/` (el mismo formulario).

## 2. Reglas del repo que aplican

1. Editar `Form159.frm` solo con `python -I .claude/tools/f8.py editar FTEPROD/Form159.frm --ticket FCDVT-32 --etapa <etapa> --viejo v.txt --nuevo n.txt` (CP1252/CRLF). Ojo: la herramienta Write borra los espacios de las líneas en blanco de un fragmento; si el fragmento viejo tiene líneas en blanco con espacios, no coincide.
2. Todo cambio en `FTEPROD/` se lleva a `docs/Cambios/` en la misma tarea: `f8.py cambios sync FTEPROD/Form159.frm`, README §1/§2.8/§3 y `f8.py cambios manifiesto`.
3. Scripts en `docs/sql/FCDVT-32/`: ASCII, CRLF, `sql-lint`, sin prefijo de esquema, Oracle 10.2.
4. Antes de suponer columnas, verificar en el clon (`f8.py ddl cols`, `f8.py ddl obj`).
5. Marcas: `'xintec-nruz dd-mm-yyyy FCDVT-32: …'`, código anterior comentado.
6. Cualquier cambio en una rama genérica (`Else`) de `Form159` afecta a Perú: condicionar con `Flg_Pais$ = "FACO"`.

## 3. Checklist de aceptación

- [ ] `f8.py check FTEPROD/Form159.frm` OK.
- [ ] `md5sum FTEPROD/Form159.frm docs/Cambios/archivos/Form159.frm` iguales.
- [ ] `docs/Cambios/MANIFIESTO.md5` verificado.
- [ ] `sql-lint docs/sql/FCDVT-32/*.sql` sin errores.
- [ ] Casos P-01…P-14 y R-01…R-04 de `08_PLAN_PRUEBAS.md`.
- [ ] Historial actualizado en `docs/README_FCDVT-32.md`.
