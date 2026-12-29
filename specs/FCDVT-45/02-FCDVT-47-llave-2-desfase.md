# SPEC 02 — FCDVT-47: parear lo pendiente con hasta 2 días de desfase (llave 2)

> **Estado:** Borrador
> **Ticket:** FCDVT-47 (de FCDVT-45)
> **Depende de:** SPEC 01
> **Fecha:** 2026-12-29
> **Países / empresas:** SFCL
> **Objetivo:** Lo que la llave 1 dejó pendiente se une si coincide en todo y la fecha difiere como máximo en 2 días.

## Alcance

**Entra:**

- Segunda pasada, después de terminar la llave 1 para todos los depósitos.
- Rango de 2 días corridos hacia atrás y hacia adelante.

**No entra:**

- Días hábiles o feriados.
- Un rango configurable por parámetro.

## Archivos y objetos

**Fuentes VB (`FTEPROD/`):** ninguna. `Form85.frm` ya llama al procedimiento y muestra su texto.

**Base de datos (`docs/sql/FCDVT-45-llave-pareo-depositos-tottus/`):**

| Objeto | Tipo | Nuevo/Modifica | Prefijos de país |
|---|---|---|---|
| `PKG_VTA_F8LV.proc_pareobancorecauda` | PACKAGE BODY | Modifica | SFCL (tablas fijas en el código) |

**Documentos:** `docs/README_FCDVT-45.md`.

## Modelo de datos

- Mismos campos de la SPEC 01, salvo la fecha: `VTA_DFECHADEPOSITO` entre `DEP_DFECHAPAGO` − 2 y + 2.
- `VTA_DESCRIPCIONPAREO` = `yyyymmdd-L2`.

## Plan de implementación

1. Se instala junto con la SPEC 01.
2. Procesar `prueba_s1` y revisar los casos de llave 2.

## Criterios de aceptación

- [ ] E03 (−2 días) y E04 (+2 días) quedan con `L2`.
- [ ] E05 (+3 días) queda `PENDIENTE`.
- [ ] E14B conserva su llave 1, aunque E14A calce con el mismo recuento por la llave 2.
- [ ] Una segunda corrida no parea nada más.

## Decisiones

- **Sí:** dos pasadas completas. Si se resolviera depósito por depósito, una llave 2 podría quitarle a otro su llave 1.
- **Sí:** días corridos, como el código actual. Falta validarlo con negocio.
- **No:** elegir el más cercano si hay varios. Se aplica la regla de duplicados de la SPEC 01.

## Riesgos

| Riesgo | Mitigación |
|---|---|
| Un fin de semana largo puede superar los 2 días | Queda para pareo manual; Q3 cuenta los casos de `MAS DE 2 DIAS` |
