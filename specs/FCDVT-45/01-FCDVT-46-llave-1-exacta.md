# SPEC 01 — FCDVT-46: parear solo con coincidencia exacta (llave 1)

> **Estado:** Borrador
> **Ticket:** FCDVT-46 (de FCDVT-45)
> **Depende de:** ninguna
> **Fecha:** 2026-12-29
> **Países / empresas:** SFCL
> **Objetivo:** El pareo automático une primero los depósitos y recuentos que coinciden en fecha, sucursal, monto, tipo y 4 dígitos del número de depósito.

## Alcance

**Entra:**

- Primera pasada del procedimiento, sobre todos los depósitos pendientes hasta la fecha de proceso.
- Eliminar las búsquedas por 3 y 2 dígitos, sin fecha y sin número de depósito.
- No parear las coincidencias duplicadas.

**No entra:**

- Pareo Manual (`Form83`) y Despareo Manual (`Form86`).
- Revisar o deshacer pareos anteriores.
- Pareo automático de los recuentos tipo 5 (`Form96`).

## Archivos y objetos

**Fuentes VB (`FTEPROD/`):** ninguna. `Form85.frm` ya llama al procedimiento y muestra su texto.

**Base de datos (`docs/sql/FCDVT-45-llave-pareo-depositos-tottus/`):**

| Objeto | Tipo | Nuevo/Modifica | Prefijos de país |
|---|---|---|---|
| `PKG_VTA_F8LV.proc_pareobancorecauda` | PACKAGE BODY | Modifica | SFCL (tablas fijas en el código) |

**Documentos:** `docs/README_FCDVT-45.md`.

## Modelo de datos

- Fecha: `DEP_DFECHAPAGO` = `VTA_DFECHADEPOSITO`.
- Sucursal: `VTA_LOCAL` = `VTA_CLIENTESIF` de `VTA_SFCLCODPROSEGUR`, por `VTA_LOCALSRX` = `VTA_CLOCAL`.
- Monto: `DEP_MMONTORECAUD` = `VTA_MONTO`, mayor que 0.
- Tipo: `DEP_FORMAPAGO` `E` con `VTA_CTIPOPAGO` 1, y `D` con 2.
- Número: últimos 4 dígitos de `DEP_MMONTORECARGOS` y `VTA_CNUMDEPOSITO`, completados con ceros.
- Se graba igual que hoy: `VTA_ESTADOPAREO` = 2 en ambas tablas y `VTA_CESTADO` = 3 en el recuento. `VTA_DESCRIPCIONPAREO` = `yyyymmdd-L1`.

## Plan de implementación

1. Ejecutar `00_prechecks.sql`: Q1 dice si se usa `INSTALAR.sql` o el parche.
2. Respaldar con `00b_respaldo_body.sql`.
3. Instalar. Verificación: package VALID y login correcto.
4. Cargar `prueba_s1/ps1_carga.sql` y procesar en `Form85` con fecha 20-01-2001.

## Criterios de aceptación

- [ ] `ps2_verifica.sql` muestra `L1` en E01, E02, E12 y E14B.
- [ ] E06 (tipo distinto), E07 (3 dígitos), E08 (otro número), E09 (tipo 5), E13 y E15 (otra sucursal) quedan `PENDIENTE`.
- [ ] E10 y E11 (duplicados) quedan pendientes.
- [ ] `10_pruebas.sql` P2 y P3 no devuelven filas.

## Decisiones

- **Sí:** cambiar el mismo procedimiento. No obliga a publicar el exe.
- **Sí:** dejar pendientes las coincidencias duplicadas. Lo decidió el usuario (29-12).
- **Sí:** tipo 5 a pareo manual. Lo decidió el usuario (29-12).
- **No:** aceptar 3 o 2 dígitos. El ticket pide 4 idénticos.

## Riesgos

| Riesgo | Mitigación |
|---|---|
| El package también valida el login; inválido, nadie entra a F8 | Instalar fuera de horario, con `00b_respaldo_body.sql` hecho, y probar el login al terminar |
| Aumenta el pareo manual | `00_prechecks.sql` Q3 lo mide antes de instalar |
