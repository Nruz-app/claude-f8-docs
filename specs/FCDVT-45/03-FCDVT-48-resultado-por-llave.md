# SPEC 03 — FCDVT-48: ver el resultado del pareo por llave

> **Estado:** Borrador
> **Ticket:** FCDVT-48 (de FCDVT-45)
> **Depende de:** SPEC 01 y SPEC 02
> **Fecha:** 2026-12-29
> **Países / empresas:** SFCL
> **Objetivo:** Al terminar el proceso, `Form85` muestra cuántos depósitos se parearon por cada llave.

## Alcance

**Entra:**

- Texto de resultado con total, llave 1, llave 2 y pendientes por coincidencia duplicada.
- Guardar en cada par la llave que lo unió.

**No entra:**

- Grilla o Excel con el detalle por llave.
- Mostrar la llave en `Form83` o `Form86`.

## Archivos y objetos

**Fuentes VB (`FTEPROD/`):** ninguna. `Form85.frm` ya llama al procedimiento y muestra su texto.

**Base de datos (`docs/sql/FCDVT-45-llave-pareo-depositos-tottus/`):**

| Objeto | Tipo | Nuevo/Modifica | Prefijos de país |
|---|---|---|---|
| `PKG_VTA_F8LV.proc_pareobancorecauda` | PACKAGE BODY | Modifica | SFCL (tablas fijas en el código) |

**Documentos:** `docs/README_FCDVT-45.md`.

## Modelo de datos

- El cursor de salida conserva sus dos columnas: texto y total pareado (−1 si hay error).
- `Labelresultado` de `Form85` muestra 3 líneas.

## Plan de implementación

1. Se instala junto con las SPEC 01 y 02.
2. Procesar `prueba_s1` y comparar el mensaje.

## Criterios de aceptación

- [ ] Con `prueba_s1`, `Form85` muestra total 6, llave 1: 4, llave 2: 2 y duplicados: 3.
- [ ] El texto se lee completo en el recuadro Resultado.
- [ ] Los totales son iguales a los de `10_pruebas.sql` P1.

## Decisiones

- **Sí:** devolverlo en el texto que `Form85` ya muestra. No requiere compilar el exe.
- **Sí:** usar `VTA_DESCRIPCIONPAREO` para la llave. No agrega columnas, y no se encontró en Tottus quien lea ese valor.

## Riesgos

| Riesgo | Mitigación |
|---|---|
| El texto podría no caber en la etiqueta | Se limitó a 3 líneas; se comprueba en test |
