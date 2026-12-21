# FCDVT-14 + FCDVT-259 + FSCC-12901: sesión de prueba 11 — carga masiva de Y, **exportar con Form176 y recargar el CSV exportado** (test)

Armada el 17-12-2026 sobre la fecha de venta **16-12-2026** (ayer; **no verificada en test**: la confirma `py0` antes de cargar): el local 5 no debe tener termstat, termstaty, libvta `F8`/`Y`, sobres (`prd`) ni movimientos para las terminales 1 a 6. Las demás sesiones usan el 29-10, 28-10, 06-11, 05-11, 09-11, 10-11, 11-11, 12-11, 20-11 y 27-11 (FCDVT-14), el 02, 03 y 04-11 (FSCC-12901), el 07-11 (estrés), el 24-11 (demo de presentación, T1 a T3 del local 5) y el 11-12 (FCDVT-61, T1 a T3 del local 5). Los scripts de todas filtran por fecha, así que no se pisan.

Es la sesión 10 con otra fecha (misma carga, mismos montos y escenarios) y **solo con `carga_Y_compensa_v1.csv`** (las 6 cajas, sin el `v2` de la recarga), más el flujo de **exportar** de FCDVT-259:

- **Pruebas 1 a 4**: los mismos escenarios, cajas, horas y montos de las sesiones 1 a 10. Solo cambian la fecha y los números de sobre.
- **Pruebas 5 y 6**: sin recarga. T5 queda con la Y del v1 (1.000.000) y los sobres de 1.199.500 (la diferencia real es **+199.500**: fuera del rango, no hay DI); T6 es el mismo caso de DI negativa de siempre (1.500.000 contra 1.500.800 → DI −800).
- **Exportación y recarga**: después de cargar el v1 se exporta con **Form176** (local 5, terminal 0, 16-12 al 16-12) y el CSV exportado se vuelve a cargar en `Form174` **sin abrirlo ni editarlo**. El CSV del export es la misma plantilla de 56 columnas (`PKG_F8_CARGA_MASIVA_YZ_FACO.c_encabezado`), así que sirve de ida y vuelta; `Cargar` **reemplaza** el terminal-día.

## Respuesta esperada

- `PKG_F8_EXPORTA_MASIVA_YZ_FACO.fn_lineas` (FCDVT-259) devuelve **12 líneas** (6 terminales, 6 Y y 6 Z): por terminal la Z y su Y, con `TIPO_CARGA = INGRESAR` y `NRO_Y` = la secuencia de la Y. La Z y la Y tienen identificación distinta (hora 21:00/21:02 contra 17:45/…), así que la Z sale como grabada y no como "armada".
- `form176` muestra **"Cierres exportados: 12 filas (6 terminales · 6 Y y 6 Z)"** y el archivo sugerido es `carga_Y_compensa_16122026_16122026.csv`.
- La recarga de ese archivo con `Form174` da **6 grupos `CARGADO` → `GRABADO`** con los mismos totales y el mensaje `Grabado: Z + 1 Y (numeros 1 a 1). Reemplazo lo anterior: 1 Z y 1 Y`. Queda **1 Z y 1 Y por caja** (no 4): la zzz, la libvta `F8`/`Y` y las termstaty de la v1 se borran y se graban las del archivo. La **termstat de la Z conserva la glosa de la carga v1** (solo se inserta si no existe).
- No cambia nada de la DI: la recarga es antes de los sobres y con los mismos montos, así que las 6 pruebas dan lo de la tabla.

## Modelo (igual que en las sesiones 1 a 10)

La Y se crea con la **carga masiva** (Form174, FCDVT-14) y después se **compensa con la DI automática** (Form133, FSCC-12901). La carga de sobres **no cierra la Y**. Por cada caja cargada:
- si la diferencia real (DR = sobres − efectivo de la Y) está entre **−1.000 y +20.000** (límites incluidos) y no es 0, se registra una **DI automática** por el valor exacto y con el mismo signo;
- la DI lleva la observación `COMPENSACION AUTOMATICA DI`;
- la caja queda **Pendiente**. El cierre diario o el cierre con CC cierran las que tienen Dif. Real 0.

En Form3Y, Dif. Real = Dif. de Caja − Compensación (`pr_cuadratura` de `PKG_F8_COMPENSA_DI_CARGA`).

## Requisitos

- En test, `PKG_F8_CARGA_MASIVA_YZ_FACO`, `PKG_F8_GRABA_MASIVA_YZ_FACO` (FCDVT-14), `PKG_F8_EXPORTA_MASIVA_YZ_FACO` (FCDVT-259) y `PKG_F8_COMPENSA_DI_CARGA` (FSCC-12901) instalados y VALID; `py0` valida los cuatro (consulta 1) y que el encabezado del export sea el de la carga (1c).
- Permiso **460** (carga masiva) y **461** (exportar) para el perfil del usuario de prueba. El exe ya tiene los cambios: no hay que recompilar.
- **`Form174` no se cambió**: el botón Salir sigue con `vFechaPrueba = "20261102"`. **No hay que presionar Salir** durante la prueba; el cierre se hace con CC.
- En `Form176` los calendarios abren en ayer y no dejan elegir hoy ni días posteriores; hacia atrás no tienen límite y el rango máximo es de 3 días incluidos. Con hoy 17-12-2026, el 16-12-2026 (ayer) se elige sin problema.
- **No ejecutar el cron de cierre diario** (FSCC-12901) sobre el 16-12-2026 durante la prueba.
- **Sin validar contra test** (armada el 17-12-2026): `py0`, `py2` y `py9` no se corrieron contra la base para esta fecha. Antes de empezar hay que correr `py0_prechecks.sql` y confirmar que las consultas 4 a 7, 9, 10 y 12 salen sin filas. El CSV pasa `sql/FCDVT-14-carga-masiva-yz-faco/valida_formato_carga_yz.py` (12 líneas, 6 grupos, OK); el encabezado es el mismo `c_encabezado` de la carga y el del export (`fn_encabezado`) es **IGUAL** (comprobado en la s10, 760 caracteres), así que el ida y vuelta es válido.

## Datos (fecha 16-12-2026, Y 1, local 5)

Antes de empezar hay que correr **`py0_prechecks.sql`**: las consultas 4 a 7, 9, 10 y 12 deben salir sin filas para las 6 cajas; la 8 debe mostrar las terminales 1 a 6 vigentes y de tipo 0. Si alguna no sirve, la consulta 11 lista las libres del local 5 (1 a 12): hay que cambiarla en el CSV, los Excel, el resumen y los scripts.

| # | Escenario | T | Excel de sobres | Sobres | Total | Y v1 | Esperado |
|---|---|---|---|---|---|---|---|
| 1 | OK: DI negativa | 1 | `Prueba-1-OK-DINegativa_L5T1.xlsx` | 501161201 (2.000.000), 501161202 (670.000) | 2.670.000 | 2.670.800 | `DI_REGISTRADA` −800; Dif. Real 0 |
| 2 | OK: DI positiva | 2 | `Prueba-2-OK-DIPositiva_L5T2.xlsx` | 502161201 (500.000), 502161202 (375.000) | 875.000 | 860.000 | `DI_REGISTRADA` +15.000; Dif. Real 0 |
| 3 | NO OK: sin DI | 3 | `Prueba-3-NoOK-SinDI_L5T3.xlsx` | 503161201 (2.000.000), 503161202 (670.000) | 2.670.000 | 2.675.000 | `FUERA_RANGO`; Dif. Real −5.000 |
| 4 | Caso normal | 4 | `Prueba-4-Normal-Cuadre_L5T4.xlsx` | 504161201 (2.000.000), 504161202 (342.000) | 2.342.000 | 2.342.000 | `DR_CERO`; Dif. Real 0 |
| 5 | **Sin recarga: fuera de rango** | 5 | `Prueba-5-SinRecarga-FueraRango_L5T5.xlsx` | 505161201 (1.000.000), 505161202 (199.500) | 1.199.500 | 1.000.000 | `FUERA_RANGO`; Dif. Real **+199.500** |
| 6 | OK: DI negativa | 6 | `Prueba-6-OK-DINegativa_L5T6.xlsx` | 506161201 (1.000.000), 506161202 (500.000) | 1.500.000 | 1.500.800 | `DI_REGISTRADA` −800; Dif. Real 0 |

Todas quedan **Pendientes**. En el CSV, por caja, hay una fila Y con `NRO_Y` 1 (`VTA_MONTOBOL` = `REC_MEFECTIVO` = el monto) y una fila Z = ΣY. Número de sobre: `<local><terminal en 2 dígitos><DDMM><n>` → `5TT1612nn` (DDMM `1612`, 16-12). Cada caja lleva 2 sobres porque `Form133` en FACO exige al menos 2 filas.

`Prueba-Y-DI_Exporta_Resumen.xlsx` tiene cuatro hojas:
- **Resumen**: un bloque por prueba, con la Y del CSV, los sobres, la DR y el resultado esperado;
- **Exportación y recarga**: el CSV del export (12 líneas), el ida y vuelta con Form174, la regla de reemplazo y la advertencia de la DI;
- **Pasos**: el paso a paso completo;
- **Sobres**: los 12 sobres.

## Orden

1. **`py0_prechecks.sql`** (solo lectura).
2. **Carga v1**: F8 con el **local 5** y fecha 16-12-2026 (dejarla abierta) ▸ botón Y ▸ "Ingreso del YYY Masivo" (`Form174`) ▸ **Buscar** `carga_Y_compensa_v1.csv` ▸ 6 grupos `CARGADO` (2.670.800, 860.000, 2.675.000, 2.342.000, 1.000.000 y 1.500.800) ▸ **Cargar** ▸ anotar el **número de carga v1**. Cada grupo responde `Grabado: Z + 1 Y (numeros 1 a 1)`.
3. **`py2_resultados.sql`** parte A: las 6 filas `GRABADO`, 2 filas por caja en `libvta` y en `zzz`, termstaty en −1 con la glosa `CARGA MASIVA DE CIERRE Y - CARGA <v1>`.
4. **Exportar**: `Form176` ▸ local **5**, terminal **0**, Fecha Inicio = Fecha Fin = **16-12-2026** ▸ **Exportar** ▸ guardar en esta carpeta como `carga_Y_compensa_16122026_16122026.csv` (es el nombre que propone el diálogo: `carga_Y_compensa_` + inicio + `_` + fin). Esperado: *"Cierres exportados: 12 filas (6 terminales · 6 Y y 6 Z)"* en la etiqueta y el aviso *"Archivo generado: <ruta>"*.
5. **Revisar el CSV exportado sin abrirlo ni editarlo**: 13 líneas (encabezado de 56 columnas + 12), fechas 16-12-2026, `TIPO_CARGA = INGRESAR`, `NRO_Y` 1 en las Y y vacío en las Z, y los mismos montos del v1. `py2` parte C1 (12 filas) y C2 (ninguna descuadrada).
6. **Recargar**: `Form174` ▸ **Buscar** con el CSV exportado ▸ 6 grupos `CARGADO` con los mismos totales ▸ **Cargar** ▸ anotar el **número de carga 2**. Cada grupo: `Grabado: Z + 1 Y (numeros 1 a 1). Reemplazo lo anterior: 1 Z y 1 Y`. **No debe dar ERROR**: las Y siguen abiertas.
7. **`py2` parte C3 a C6**: 1 Z y 1 Y por caja en el export; 2 filas por caja en `libvta` y en `zzz` (si hay 4, Cargar no reemplazó); las dos cargas lado a lado con el mismo total; la Z conserva el número de la carga v1 en su termstat.
8. **Sobres de las 6 cajas** (`Form133`, una caja por vez): Recaudador + el Excel de la prueba. Sale "Se Cargaron 2 Registros" y "Compensacion automatica de DI" donde corresponde:
   - T1 `DI_REGISTRADA` −800; T2 `DI_REGISTRADA` 15000; T3 `FUERA_RANGO`; T4 `DR_CERO`; **T5 `FUERA_RANGO`** (la Y es 1.000.000 y los sobres 1.199.500); T6 `DI_REGISTRADA` −800.
9. **`py2` parte B**: log, DR actual, DI en `movdet`, observación y sobres.
10. En pantalla:
    - `Form3Y`: doble clic en la Y 1. Dif. de Caja / Compensación / Dif. Real: T1 −800/−800/0; T2 15000/15000/0; T3 −5000/0/−5000; T4 0/0/0; T5 **199500/0/199500**; T6 −800/−800/0.
    - `Form4`: en las pruebas 1, 2 y 6, la fila "Diferencia no Imputable" con el monto (−800, 15.000 y −800) y la observación automática.
    - CC (`Form43`), del 16-12 al 16-12: las 6 cajas Pendientes.
11. **Cierre** (ver la sección siguiente).
12. Para repetir: **`py9_limpiar.sql`** (modifica datos y hace commit al final).

## Cierre de las Y (después de las 6 pruebas)

Solo se cierran las cajas Pendientes con **Dif. Real 0: 5/1, 5/2, 5/4 y 5/6**. Quedan Pendientes la 5/3 (−5.000) y la 5/5 (+199.500), para que las gestione la tienda.

Con CC, botón **"Cerrar Terminal"** (`Form43`), fecha del 16-12 al 16-12, **eligiendo el local 5** (con el local 5 no pregunta y cierra directamente). Con `0-TODOS` pregunta "¿Desea continuar?" con **No** marcado por defecto, y también cerraría otras Y del día con Dif. Real 0.

Para verificar: en CC, 5/1, 5/2, 5/4 y 5/6 `Cerrado` y 5/3 y 5/5 `Pendiente`; en `py2` consulta B2, `ter_estado = 1` en T1, T2, T4 y T6.

**Opcional, después de cerrar:** volver a cargar el CSV exportado (Buscar + Cargar). En T1, T2, T4 y T6 debe dar ERROR "El terminal tiene 1 cierre(s) Y cerrado(s) ... no se reemplaza", y el monto no cambia. T3 y T5, que siguen abiertas, se graban de nuevo con el mismo monto. Después de eso, `py9` limpia.

## Archivos

| Archivo | Qué es |
|---|---|
| `carga_Y_compensa_v1.csv` | Carga masiva (56 columnas, `;`, ASCII, CRLF): Z + Y 1 de las 6 cajas del 16-12-2026 (T1 2.670.800, T2 860.000, T3 2.675.000, T4 2.342.000, T5 1.000.000, T6 1.500.800). Es el v1 de la sesión 10 con la fecha cambiada |
| `Prueba-1..6-*_L5T<n>.xlsx` | Excel de sobres para `Form133` (formato de `../../FSCC-12901-compensa-di-co/prueba_test9/`), fecha `20261216`, sobres `5TT1612nn` |
| `Prueba-Y-DI_Exporta_Resumen.xlsx` | Resumen por bloques, exportación y recarga, pasos y sobres |
| `py0_prechecks.sql` | Verificaciones previas (solo lectura): objetos (incluye el export), encabezado, permisos 460/461, cajas limpias, terminales y lo que exportaría Form176 |
| `py2_resultados.sql` | Resultados (solo lectura); parte C: exportación (12 líneas, cuadre, 1 Z y 1 Y por caja) y recarga (2 filas por caja) |
| `py9_limpiar.sql` | Deshacer la prueba (modifica datos, commit al final), T1 a T6, deja los grupos de las dos cargas en `CARGADO` y verifica que el export quede en 0 líneas |
| `arma_sesion.py` | Generador: arma el CSV, los 6 Excel de sobres y el resumen desde la sesión 10 (`py arma_sesion.py`, necesita `openpyxl`). No se ejecuta en la prueba |

## Si algo falla

- **El export devuelve 0 filas o "No existen cierres Y/Z para los filtros seleccionados":** la carga v1 no se hizo, o se hizo en otra fecha/local, o `vta_estado` no quedó en `A`. Revisar `py2` parte A. También puede ser que la fecha de la F8 abierta no sea la 16-12-2026: `Form174` y `Form176` trabajan con la fecha de la pantalla principal.
- **El export devuelve más de 12 líneas:** en esa fecha/local hay otros cierres (de otra prueba o de operación). Revisar con `py0` consulta 12 antes de empezar: tiene que salir sin filas.
- **Recargar da ERROR "tiene cierre(s) Y cerrado(s)" o "La Z del terminal esta cerrada":** alguien cerró la caja entre la carga y la recarga (CC, cron o Salir de Form174). Es el comportamiento correcto: una caja cerrada no se reemplaza. Para seguir hay que reabrirla o limpiar con `py9` y empezar de nuevo.
- **`py2` C4 muestra 4 filas por caja:** la recarga no reemplazó. Revisar el mensaje del grupo en `Form175` y la parte A (deben estar los dos números de carga).
- **T5 da `FUERA_RANGO` por 199.500:** es lo esperado en esta sesión (sin el v2). Si se quería el caso de la sesión 9 (DI −500), hay que cargar también `carga_Y_compensa_v2.csv` de la s9 con esta fecha.
- **Los sobres de T1 a T4 y T6 no dan lo esperado:** revisar en `Form133` que el local de la F8 sea el 5 y que la fecha sea la 16-12-2026; `Form133` valida con la pantalla principal.
- **Para repetir:** `py9` deja en `CARGADO` los grupos de las dos cargas y borra lo grabado. Lo más simple es volver a hacer Buscar + Cargar con el v1, exportar de nuevo y recargar, en ese orden.
