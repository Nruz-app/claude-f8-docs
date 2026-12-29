# FCDVT-45 · Llave de pareo de depósitos banco contra tienda (Tottus CL)

- **Ticket:** FCDVT-45, `[SCCFIN][F8] HU-12 · Llave de pareo depósitos banco vs tienda (Tottus CL)`, de la épica FSCC-13183.
- **Estado Jira:** Refining · FCDVT Sprint 6 · 5 SP · prioridad Medium.
- **Subtareas:** FCDVT-46 (HU-12.1, llave 1), FCDVT-47 (HU-12.2, llave 2) y FCDVT-48 (HU-12.3, resultado por llave).
- **Fuentes:** `Req-FCDVT-45-Llave-pareo-depósitos-tottus/` (`FCDVT-45.doc` y 5 imágenes).
- **País:** solo Tottus Chile (`SFCL`).
- **Pantalla:** Pantalla de proceso de pareo (`Form85`). Pareo Manual (`Form83`) y Despareo Manual (`Form86`) no cambian.
- **Base:** `PKG_VTA_F8LV.proc_pareobancorecauda`. Scripts en `docs/sql/FCDVT-45-llave-pareo-depositos-tottus/`.
- **Specs:** `docs/specs/FCDVT-45/`.
- **Sin** cambios en el exe y **sin** permiso nuevo.

Tesorería central pide que el pareo automático una solo depósitos que coinciden exactamente, para no tener que desparear después los pareos cruzados.

## Estado (29-12-2026)

- Análisis, specs (en `Borrador`) y scripts escritos. **Nada ejecutado ni compilado en Oracle.**
- La lógica se comprobó fuera de Oracle, con una simulación en SQLite: los 16 casos de `prueba_s1` dan lo esperado, y en 400 corridas con datos al azar el resultado no dependió del orden, no repitió recuentos y una segunda corrida no pareó nada más. No reemplaza la prueba en test.

## Criterios de aceptación (Jira)

| Escenario | Cómo se cumple | Caso de prueba |
|---|---|---|
| Coincidencia exacta → llave 1 | Primera pasada: misma fecha, sucursal, monto, tipo y 4 dígitos | E01, E02, E12, E14B |
| Desfase permitido → llave 2 | Segunda pasada sobre lo pendiente, con ±2 días | E03, E04 |
| Tipo distinto o fuera de rango → pendiente | Sin las 5 coincidencias no hay pareo | E05 a E09, E13, E15 |
| Cantidad pareada por llave | El texto que ya muestra `Form85` trae total, llave 1, llave 2 y duplicados | Mensaje de `Form85` |

## Cómo funciona hoy

`Form85.FuncDatoPareo` (`Form85.frm:200`) llama al procedimiento con la fecha y el usuario, y muestra el texto que devuelve. El procedimiento recorre los depósitos pendientes hasta esa fecha y prueba 4 búsquedas por cada uno:

| Pasada | Regla | Problema |
|---|---|---|
| 1 | Fecha exacta y 4, 3 o 2 dígitos | Acepta 2 dígitos |
| 2 | ±2 días y 4 o 3 dígitos | Acepta 3 dígitos |
| 3 | 4 o 3 dígitos, sin mirar la fecha | Une depósitos de cualquier fecha |
| 4 | Fecha y monto, sin mirar el número; tipos 1, 2 y 5 | Une depósitos distintos del mismo monto |

Además no compara el tipo (efectivo con cheque), toma un candidato cualquiera si hay varios (`rownum = 1`) y, como resuelve depósito por depósito, uno puede quitarle a otro su coincidencia exacta.

### De dónde sale cada campo de la llave

| Campo | Banco (`VTA_SFCLDEPBANCO`) | Recuento (`VTA_SFCLRECUENTOTESOR`) |
|---|---|---|
| Fecha | `DEP_DFECHAPAGO` | `VTA_DFECHADEPOSITO` |
| Sucursal | `VTA_LOCAL` | `VTA_CLOCAL`, por `VTA_SFCLCODPROSEGUR` (`VTA_LOCALSRX` → `VTA_CLIENTESIF`) |
| Monto | `DEP_MMONTORECAUD` | `VTA_MONTO` |
| Tipo | `DEP_FORMAPAGO`: `E`, `D` | `VTA_CTIPOPAGO`: 1, 2 |
| 4 dígitos | `DEP_MMONTORECARGOS` | `VTA_CNUMDEPOSITO` |

- **Jira no nombra la columna del número de depósito del banco.** Es `DEP_MMONTORECARGOS`, a pesar del nombre: `Form57.GrabarArchivo` guarda ahí las posiciones 42 a 48 del archivo. Es numérica y pierde los ceros a la izquierda.
- Los depósitos entran por dos pantallas: `Form57` (carga) y `Form95` (reproceso). Las dos usan las mismas posiciones del archivo y graban los mismos valores.
- Jira cita `DEP_CSUCURSAL` y `DEP_MMONTOPAGADO`; el código usa `VTA_LOCAL` y `DEP_MMONTORECAUD`. La carga de Tottus graba el mismo valor en cada par (`Form57.FuncInsertaMovsfcl`).
- Una sucursal agrupa varios locales: en la captura de `Form83`, la 223 reúne los locales 302, 131, 118 y otros.
- Jira nombra `VTA_SFCLCONCILIACION`, pero el pareo no la usa: es de `Form58` y `Form67`.

## Decisiones (29-12-2026)

1. **Alcance:** análisis, specs y scripts.
2. **Tipo 5:** los cheques depositados que carga `Form96` llevan número de depósito 0 y quedan para pareo manual. Antes los unía la pasada 4.
3. **Coincidencia duplicada:** si un depósito calza con dos recuentos, o un recuento con dos depósitos, no se parea y se informa cuántos quedaron así.
4. **Dónde:** en el mismo procedimiento, sin cambiar el exe. Quedó confirmado al aprobar el plan. La alternativa era un package nuevo más un cambio en `Form85`.

Definiciones técnicas de la implementación, por validar con negocio:

- Los 2 días son **corridos**, no hábiles (igual que hoy).
- El número se completa con ceros: `153` del banco es `0153` y calza con `8420153`, pero no con `8428153`.
- Un depósito o recuento sin número (0 o vacío) no se parea solo, y tampoco uno de monto 0 o negativo. La carga graba en negativo los registros `C` del banco, que antes podían parearse solos; `00_prechecks.sql` Q7 muestra si hay casos.

## Cambio

Solo `proc_pareobancorecauda`; la spec del package y su firma quedan igual, y el código anterior queda comentado.

- Resuelve la llave 1 para todos los depósitos y después la llave 2.
- Graba las mismas columnas y estados que antes, de los que dependen `Form83`, `Form86`, `Form90` y `PKG_F8_INT_SAP`.
- `VTA_DESCRIPCIONPAREO` pasa de `yyyymmdd` a `yyyymmdd-L1` o `yyyymmdd-L2`, para saber qué llave unió cada par.

## Riesgos

- **Login:** el package contiene `proc_cmp_acceso`. Si queda inválido, nadie entra a F8: instalar fuera de horario y con respaldo.
- **Más pareo manual:** es la consecuencia de una regla más estricta. `00_prechecks.sql` Q3 muestra cuántos pareos anteriores no habrían calzado y por qué. Conviene mostrarlo a tesorería antes de producción.
- **Body de producción sin confirmar:** el clon solo trae el de desa.
- **Despareo:** un par despareado que cumple la llave se vuelve a unir en el proceso siguiente. Ya pasaba antes; no se cambió.
- **Pareos anteriores:** no se revisan ni se deshacen.
- La nota "no modificar la llave de pareo" de FCDVT-14 y FCDVT-1 se refiere a esos tickets; este es el que la cambia.

## Pendientes

1. Releer las specs y pasarlas a `Aprobado`.
2. Ejecutar `00_prechecks.sql` en test y en producción, y revisar Q1, Q3 y Q4.
3. Validar con negocio las definiciones técnicas y el volumen que pasa a pareo manual.
4. Instalar en test, correr `prueba_s1` y comprobar el login.
5. Antes de producción, comparar el respaldo de `00b` con `anterior/`.

## Cómo retomar

Leer este archivo y `docs/sql/FCDVT-45-llave-pareo-depositos-tottus/00_LEEME.md`, que trae el orden de ejecución y la prueba paso a paso.

## Historial

| Fecha | Hito |
|---|---|
| 29-12-2026 | Análisis, decisiones, specs en `Borrador` y scripts escritos; sin ejecutar |
| 29-12-2026 | Revisión `/f8-revisar`: sin errores en la lógica. Se corrigió Q1 de los prechecks (ahora compara todo el body), se agregaron Q6 y Q7 y se documentó `Form95` |
| 29-12-2026 | Excel de datos de prueba en `docs/sql/FCDVT-45-llave-pareo-depositos-tottus/prueba_datos/`, con los 16 casos de `prueba_s1` y un simulador de la regla |
