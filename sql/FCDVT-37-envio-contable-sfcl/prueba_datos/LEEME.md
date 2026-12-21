# FCDVT-37 · Datos de prueba (Excel)

Carpeta de prueba de FCDVT-37 (**Vendedor/Cajero de Tottus Chile (`SFCL`) agrupado por fecha de venta y local**). No es un script de base: es un libro Excel de consulta, con datos ficticios y resultados esperados, para entender y validar el requerimiento antes/durante la prueba en test.

## Archivos

| Archivo | Qué es |
|---|---|
| `FCDVT-37_Datos_Prueba.xlsx` | Libro con 11 hojas; todas las grillas son **Tablas de Excel con autofiltro**, encabezado fijo, formato de moneda CLP, fechas y formato condicional por veredicto/estado. |
| `generar_excel_fcdvt37.py` | Generador reproducible del libro (`py -3 generar_excel_fcdvt37.py`, requiere `openpyxl`). |
| `LEEME.md` | Este archivo. |

## Cómo usarlo

1. Cada grilla es una tabla: use las flechas del encabezado para filtrar (incluye búsqueda de texto) o `Ctrl+F` / `Ctrl+B` para buscar.
2. En el exe: **Envío Contable → 1-Vendedor/Cajero → Fecha Venta → POR ENVIAR**, rango **01-07-2026 a 26-07-2026** (o 31-07-2026) y local **TODOS**. Debe mostrar las mismas filas de `P1_POR_ENVIAR` (N. Paquete, cantidad y monto).
3. Compare con las consultas del ticket:
   - `10_pruebas.sql` **P1** → hoja `P1_POR_ENVIAR`.
   - `10_pruebas.sql` **P2** → hoja `P2_CUADRATURA` (veredictos y cuadratura).
   - `00_prechecks.sql` **Q2** → hoja `Q2_RESUMEN_SAP`.
   - `00_prechecks.sql` **Q3** → hoja `Q3_A_MEDIAS`.
   - `00_prechecks.sql` **Q4** → hoja `Q4_COMPARATIVA`.
   - `10_pruebas.sql` **P3** → hoja `P3_AGRUPADOS_SAP` (sirve para copiar un `A_ID_GUID`).
   - `10_pruebas.sql` **P4** → hoja `P4_XML_EJEMPLO` (XML que arma el package para un paquete agrupado).
4. `LEEME` (primera hoja del libro) repite el alcance y el índice de hojas.

## Hojas del libro

| Hoja | Contenido |
|---|---|
| `LEEME` | Portada, uso, índice de hojas y notas/límites. |
| `Escenarios` | E01 a E14: datos, resultado esperado en `Form159` y en P2, consultas que lo validan. |
| `Movimientos` | Entrada: simula `VTA_SFCLDIFVEND` (41 movimientos). Incluye paquete por cajero, paquete por día/local y si ya existen en SAP. |
| `SAP_ENVIADOS2` | Paquetes ya existentes (12 filas): por cajero, agrupados, `ENVIADO` y `CON ERROR`; con `A_ID_GUID`. |
| `P1_POR_ENVIAR` | Esperado de `Form159` / P1: 6 paquetes agrupados con cantidad de movimientos, cajeros y monto. |
| `P2_CUADRATURA` | Esperado de P2 por día y local, con veredicto: `OK`, `PENDIENTE`, `CAMBIOS DESPUES`, `DUPLICADO`, `VARIOS PAQUETES`. |
| `Q3_A_MEDIAS` | Días y locales enviados a medias (transición). |
| `Q4_COMPARATIVA` | Filas y monto total POR ENVIAR: HOY (por cajero) vs FCDVT-37 (por día y local). |
| `Q2_RESUMEN_SAP` | Resumen de paquetes VC en `SAP_ENVIADOS2` por formato y estado. |
| `P3_AGRUPADOS_SAP` | Paquetes agrupados del dataset (la consulta real filtra `sysdate - 7`). |
| `P4_XML_EJEMPLO` | XML de ejemplo (`Cabecera` y `Detalle`) para `COM-VC-20260704-126`. |

## Escenarios incluidos (ficticios)

Rango: **01-07-2026 a 10-07-2026**; locales **126, 210 y 25**; sociedad **080**; moneda **CLP**.

| COD | Escenario | Esperado en Form159 (`POR ENVIAR`) | Veredicto P2 |
|---|---|---|---|
| E01 | Pendiente puro, varios cajeros (local 126, 01-07) | Sale `COM-VC-20260701-126` \| 5 mov \| 2 cajeros \| 72.500 | `PENDIENTE` |
| E02 | Día ya enviado por cajero, completo | No sale | `OK` |
| E03 | Enviado a medias: 1 cajero enviado, 2 pendientes | Sale `COM-VC-20260703-126` solo con lo pendiente \| 3 mov \| 2 cajeros \| 53.000 | `PENDIENTE` |
| E04 | Día ya enviado agrupado | No sale | `OK` |
| E05 | Día con suma total 0 (`+50.000` y `-50.000`) | No sale (HAVING) | `OK` |
| E06 | Cambios después del envío agrupado | No sale (riesgo documentado) | `CAMBIOS DESPUES` |
| E07 | Paquete por cajero grabado después del agrupado | No sale | `DUPLICADO` |
| E08 | Anómalo: dos filas del mismo paquete agrupado | No sale | `VARIOS PAQUETES` |
| E09 | Pendiente puro en local 210 el mismo 01-07 | Sale `COM-VC-20260701-210` \| 5 mov \| 3 cajeros \| 115.000 | `PENDIENTE` |
| E10 | Pendiente puro en local 210 el 02-07 | Sale `COM-VC-20260702-210` \| 2 mov \| 2 cajeros \| 75.000 | `PENDIENTE` |
| E11 | Cajero con neto 0 dentro del grupo (local 25) | Sale `COM-VC-20260702-25` \| 3 mov \| 2 cajeros \| 50.000 | `PENDIENTE` |
| E12 | Movimiento con `VEN_RUT` nulo | Sale `COM-VC-20260709-25` \| 2 mov \| 1 cajero \| 45.000 | `PENDIENTE` |
| E13 | Paquetes por cajero `CON ERROR EN SAP` | No sale (hallazgo 2: no se reenvían) | `OK` (quedan atascados) |
| E14 | Paquete agrupado `CON ERROR EN SAP` | No sale (hallazgo 2: no se reenvían) | `OK` (queda atascado) |

## Resultados esperados del dataset

- **P1 / `Form159` POR ENVIAR**: 6 paquetes → `COM-VC-20260701-126` 72.500; `COM-VC-20260703-126` 53.000; `COM-VC-20260701-210` 115.000; `COM-VC-20260702-210` 75.000; `COM-VC-20260702-25` 50.000; `COM-VC-20260709-25` 45.000 (total **410.500**).
- **Q4**: HOY (por cajero) **23 filas / 680.500**; FCDVT-37 (por día y local) **6 filas / 410.500**. En Oracle, si la fila FCDVT-37 no tuviera paquetes, el monto sería `NULL`; en el libro se muestra 0.
- **Q3**: `03-07-2026` local 126 (3 cajeros, 1 enviado, 53.000 pendiente) y `07-07-2026` local 126 (2 cajeros, 1 enviado, 15.000 pendiente).
- **Q2**: `POR CAJERO / ENVIADO` 4 paq. 140.000; `POR CAJERO / CON ERROR` 2 paq. 50.000; `POR DIA Y LOCAL / ENVIADO` 5 paq. 225.000; `POR DIA Y LOCAL / CON ERROR` 1 paq. 50.000.
- **P2**: 14 filas (por día y local) con veredictos: 6 `PENDIENTE`, 5 `OK`, 1 `CAMBIOS DESPUES`, 1 `DUPLICADO` y 1 `VARIOS PAQUETES`.
- **P3**: 6 paquetes agrupados en `SAP_ENVIADOS2`.
- **P4**: ejemplo con `COM-VC-20260704-126`: `<TextoCabecera>126/COMPENSA VC</TextoCabecera>` y `<TextoPosicion>COMPENSACION-VC-20260704-126</TextoPosicion>` (sin RUT), un solo `<item>`.

## Notas y límites

- **Datos ficticios**, no reales. El libro **no carga datos** en la base ni ejecuta SQL; el agente no ejecuta DDL/DML. Sirve como set de referencia/escenarios para la prueba.
- Cubre solo la rama que cambia: operación **1-Vendedor/Cajero**, **POR ENVIAR**, Tottus Chile (`SFCL`). El exe no cambia.
- `A_BP` se muestra como `0`: en la base lo calcula `PKG_F8_INT_SAP.OBTIENE_RUTBP(local, 1)`.
- E08 es un caso anómalo (requiere dos filas del mismo número de paquete agrupado). Sirve para validar la rama defensiva `VARIOS PAQUETES` de P2; no sería posible si la tabla restringe unicidad por número de paquete.
- E13 y E14 reproducen el **hallazgo 2**: `Form159.cambiarEstado` de Tottus llama a `PKG_FR_F8_INT_SAP.PRC_UPDATE_F8`, por lo que el reenvío `CON ERROR` de Tottus no funciona. P2 los cuenta como enviados; está documentado, no corregido (decisión del 16-12-2026).
- Para regenerar el libro después de editar datos o escenarios: `py -3 generar_excel_fcdvt37.py` desde esta carpeta. El resultado se escribe en `FCDVT-37_Datos_Prueba.xlsx`.
- Referencias: `../00_LEEME.md` (orden de los scripts), `../../README_FCDVT-37.md` (requerimiento y qué probar) y `../../MANIFIESTO_FCDVT-37.md5`.
